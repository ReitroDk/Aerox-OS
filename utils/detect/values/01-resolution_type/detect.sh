#!/usr/bin/env bash

# Detecta a resolucao da tela e grava RESOLUTION="LARGURAxALTURA" em ./value.
#
# Ordem das tentativas: xrandr -> xdpyinfo -> framebuffer -> fbset.
# Na pratica o instalador roda num TTY (sem DISPLAY), entao quem responde
# e' o framebuffer; os dois primeiros existem para quando este script for
# reexecutado dentro de uma sessao grafica.
#
# Toda tentativa passa por accept(), que so aceita algo no formato NNNxNN.
# Antes, a atribuicao era direta:
#
#     RESOLUTION="$(xrandr --current | awk '/\*/ {print $1; exit}')"
#
# Se o xrandr rodasse mas o awk nao casasse nada, RESOLUTION virava ""
# em vez de continuar "unknown" -- e como os fallbacks testavam
# == "unknown", todos eram pulados e o arquivo saia com RESOLUTION="".
# Dai em diante cada consumidor montava um awk sem operando
# ("BEGIN {print  / 1366}"), derrubando PPI, escala, DPI, tamanho de
# fonte, os retangulos do bspwm e a geometria do dunst de uma vez.

set -euo pipefail

OUT="./value"
RESOLUTION=""

have_cmd() { command -v "$1" >/dev/null 2>&1; }

# So aceita a leitura se ela tiver mesmo cara de resolucao.
accept() {
    local candidate="${1:-}"
    [[ "$candidate" =~ ^[0-9]{3,5}x[0-9]{3,5}$ ]] || return 1
    RESOLUTION="$candidate"
}

# 1) xrandr: modo ativo do monitor primario (marcado com *)
if [[ -z "$RESOLUTION" ]] && [[ -n "${DISPLAY:-}" ]] && have_cmd xrandr; then
    accept "$(xrandr --current 2>/dev/null \
        | awk '/ connected primary / {p=1} p && /\*/ {print $1; exit}')" || true
    # sem monitor marcado como primario, aceita o primeiro modo ativo
    [[ -z "$RESOLUTION" ]] && accept "$(xrandr --current 2>/dev/null \
        | awk '/\*/ {print $1; exit}')" || true
fi

# 2) xdpyinfo: "dimensions: 1366x768 pixels (...)"
if [[ -z "$RESOLUTION" ]] && [[ -n "${DISPLAY:-}" ]] && have_cmd xdpyinfo; then
    accept "$(xdpyinfo 2>/dev/null | awk '/dimensions:/ {print $2; exit}')" || true
fi

# 3) framebuffer: "1366,768"
if [[ -z "$RESOLUTION" ]] && [[ -f /sys/class/graphics/fb0/virtual_size ]]; then
    read -r W H < <(tr ',' ' ' </sys/class/graphics/fb0/virtual_size)
    accept "${W}x${H}" || true
fi

# 4) fbset: "geometry 1366 768 ..."
if [[ -z "$RESOLUTION" ]] && have_cmd fbset; then
    accept "$(fbset -s 2>/dev/null | awk '/geometry/ {print $2 "x" $3; exit}')" || true
fi

# Sem resolucao nao ha nada a calcular: melhor parar aqui, com uma
# mensagem clara, do que gerar dez configs quebrados em silencio.
if [[ -z "$RESOLUTION" ]]; then
    cat >&2 <<'ERR'
ERRO: nao foi possivel detectar a resolucao da tela.
      Tentativas: xrandr, xdpyinfo, /sys/class/graphics/fb0/virtual_size, fbset.
      Defina manualmente em utils/detect/values/01-resolution_type/value, ex.:
          RESOLUTION="1920x1080"
      e rode o instalador novamente.
ERR
    exit 1
fi

echo "RESOLUTION=\"$RESOLUTION\"" > "$OUT"
echo "  resolucao detectada: $RESOLUTION"
