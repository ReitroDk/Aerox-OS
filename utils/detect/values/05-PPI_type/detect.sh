#!/usr/bin/env bash

# Calcula o PPI (pixels por polegada) a partir da resolucao e do tamanho
# fisico da tela, e grava PPI em ./value.
#
# O 04-screen_type pode nao ter conseguido descobrir o tamanho fisico e
# gravar apenas ERRO=1. Antes nada checava isso: SCREEN_MM_W ficava sem
# definicao, o awk recebia "BEGIN {print  / 25.4}" -- erro de sintaxe --,
# PPI saia vazio e o 07-XDPI_type morria com exit 2, derrubando a
# instalacao sem explicacao nenhuma. Agora ERRO=1 cai para PPI_PADRAO.

set -uo pipefail

OUT="./value"
PPI_PADRAO=96      # densidade classica do X11; serve de chute seguro

. "$UTILS_DIR/detect/values/01-resolution_type/value"
. "$UTILS_DIR/detect/values/04-screen_type/value"

usar_padrao() {
    echo "  aviso: $1; usando PPI=$PPI_PADRAO" >&2
    printf '# fallback: %s\nPPI=%.2f\n' "$1" "$PPI_PADRAO" > "$OUT"
    exit 0
}

[ "${ERRO:-1}" -eq 0 ] || usar_padrao "tamanho fisico da tela desconhecido"

IFS='x' read -r PX_W PX_H <<< "${RESOLUTION:-}"

# Toda entrada da conta precisa ser um numero positivo.
for v in "${PX_W:-0}" "${PX_H:-0}" "${SCREEN_MM_W:-0}" "${SCREEN_MM_H:-0}"; do
    [[ "$v" =~ ^[0-9]+$ ]] && [ "$v" -gt 0 ] || usar_padrao "medida invalida ('$v')"
done

PPI=$(awk -v pw="$PX_W" -v ph="$PX_H" -v mw="$SCREEN_MM_W" -v mh="$SCREEN_MM_H" '
    BEGIN {
        ppi_x = pw / (mw / 25.4)
        ppi_y = ph / (mh / 25.4)
        printf "%.2f", (ppi_x + ppi_y) / 2
    }')

# Uma tela plausivel fica entre ~50 e ~600 PPI. Fora disso o EDID mentiu.
awk -v p="$PPI" 'BEGIN { exit !(p >= 50 && p <= 600) }' \
    || usar_padrao "PPI calculado fora da faixa plausivel ($PPI)"

printf '# calculado a partir de %s e %smm x %smm\nPPI=%s\n' \
    "$RESOLUTION" "$SCREEN_MM_W" "$SCREEN_MM_H" "$PPI" > "$OUT"
echo "  PPI: $PPI"
