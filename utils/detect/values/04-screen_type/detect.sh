#!/usr/bin/env bash

# Descobre o tamanho FISICO da tela (em milimetros) e grava em ./value:
#     SCREEN_MM_W, SCREEN_MM_H, ERRO
#
# Quem consome isso e' o 05-PPI_type, que divide a resolucao pelo tamanho
# fisico. Para a conta fazer sentido, os dois precisam estar falando do
# MESMO monitor -- por isso este script casa o EDID com a RESOLUTION ja
# detectada, em vez de pegar o primeiro conector conectado que aparecer.
#
# Numa maquina com dois monitores (ex.: DisplayPort 2560x1440 + HDMI
# 1600x900), pegar o primeiro da lista era sorte de ordem alfabetica do
# glob: casar 2560x1440 com os 432mm do HDMI daria PPI 150 em vez de 109.
#
# ERRO=1 nao aborta a instalacao: o 05-PPI_type cai para um PPI padrao.

set -uo pipefail

OUT_FILE="./value"
: > "$OUT_FILE"

# Resolucao ja detectada pelo 01-resolution_type (pode nao existir se este
# script for rodado isolado).
RES_FILE="${UTILS_DIR:-../../..}/detect/values/01-resolution_type/value"
RESOLUTION=""
[ -f "$RES_FILE" ] && . "$RES_FILE"

# Le os bytes 21/22 do EDID (tamanho em cm) e, quando disponivel, refina
# com o Detailed Timing Descriptor (bytes 66-68, em mm).
ler_edid() {
    local edid_path="$1"
    local hex_cm w_cm h_cm width_mm height_mm hex_dtd b66 b67 b68 w_dtd h_dtd diff_w

    hex_cm=$(od -An -j 21 -N 2 -t x1 "$edid_path" 2>/dev/null | tr -d '[:space:]')
    [ ${#hex_cm} -eq 4 ] || return 1

    w_cm=$((16#${hex_cm:0:2}))
    h_cm=$((16#${hex_cm:2:2}))

    # Valida AS DUAS dimensoes. Antes so a largura era checada, entao um
    # EDID com altura 0 (acontece em TV/projetor) passava e virava
    # divisao por zero la no calculo do PPI.
    [ "$w_cm" -gt 10 ] && [ "$w_cm" -lt 250 ] || return 1
    [ "$h_cm" -gt  5 ] && [ "$h_cm" -lt 250 ] || return 1

    width_mm=$((w_cm * 10))
    height_mm=$((h_cm * 10))

    # O DTD traz o tamanho em mm (mais preciso que os cm arredondados).
    hex_dtd=$(od -An -j 66 -N 3 -t x1 "$edid_path" 2>/dev/null | tr -d '[:space:]')
    if [ ${#hex_dtd} -eq 6 ]; then
        b66=$((16#${hex_dtd:0:2}))
        b67=$((16#${hex_dtd:2:2}))
        b68=$((16#${hex_dtd:4:2}))
        w_dtd=$(( ((b68 & 0xF0) << 4) | b66 ))
        h_dtd=$(( ((b68 & 0x0F) << 8) | b67 ))
        diff_w=$(( w_dtd - width_mm ))
        if [ "${diff_w#-}" -le 15 ] && [ "$w_dtd" -gt 0 ] && [ "$h_dtd" -gt 0 ]; then
            width_mm=$w_dtd
            height_mm=$h_dtd
        fi
    fi

    SCREEN_MM_W=$width_mm
    SCREEN_MM_H=$height_mm
    return 0
}

gravar() {
    cat >> "$OUT_FILE" <<EOF
SCREEN_MM_W=$SCREEN_MM_W
SCREEN_MM_H=$SCREEN_MM_H
ERRO=0
EOF
    echo "  tela fisica: ${SCREEN_MM_W}mm x ${SCREEN_MM_H}mm  (${1})"
    exit 0
}

# --- 1a passada: o conector cujo modo nativo bate com a RESOLUTION ---
if [ -n "$RESOLUTION" ]; then
    for edid_path in /sys/class/drm/*/edid; do
        [ -f "$edid_path" ] || continue
        dir="$(dirname "$edid_path")"
        [ "$(cat "$dir/status" 2>/dev/null)" = "connected" ] || continue
        [ "$(head -n1 "$dir/modes" 2>/dev/null)" = "$RESOLUTION" ] || continue
        ler_edid "$edid_path" && gravar "EDID de $(basename "$dir"), modo $RESOLUTION"
    done
fi

# --- 2a passada: qualquer conector conectado ---
for edid_path in /sys/class/drm/*/edid; do
    [ -f "$edid_path" ] || continue
    dir="$(dirname "$edid_path")"
    [ "$(cat "$dir/status" 2>/dev/null)" = "connected" ] || continue
    ler_edid "$edid_path" && gravar "EDID de $(basename "$dir")"
done

# --- 3a passada: xrandr, se ja houver uma sessao grafica ---
# (a versao antiga subia um "Xorg :99" aqui, com sleep de 2s e um trap que
#  disparava antes de X_PID existir; num instalador em TTY isso e' frágil
#  demais para valer o risco, entao so usamos o X que ja estiver de pe)
if [ -n "${DISPLAY:-}" ] && command -v xrandr >/dev/null 2>&1; then
    LINE=$(xrandr --query 2>/dev/null | grep ' connected' \
           | grep -Eo '[0-9]+mm x [0-9]+mm' | head -n1)
    if [ -n "$LINE" ]; then
        SCREEN_MM_W=$(echo "$LINE" | grep -oE '^[0-9]+')
        SCREEN_MM_H=$(echo "$LINE" | grep -oE '[0-9]+mm$' | grep -oE '[0-9]+')
        if [ "${SCREEN_MM_W:-0}" -gt 0 ] && [ "${SCREEN_MM_H:-0}" -gt 0 ]; then
            gravar "xrandr"
        fi
    fi
fi

echo "ERRO=1" >> "$OUT_FILE"
echo "  aviso: tamanho fisico da tela desconhecido; o PPI usara um padrao." >&2
exit 0
