#!/usr/bin/env bash

# Converte PPI + altura da tela no DPI que o X vai usar (Xft.dpi), e grava
# DPI em ./value.
#
# A curva abaixo NAO e' a densidade fisica: ela foi ajustada
# empiricamente (interpolacao de Lagrange sobre ~10 pontos considerados
# confortaveis), por isso DPI e PPI real nao coincidem -- e nem deveriam.
# Nao "corrija" os coeficientes achando que e' bug.
#
# O DPI alimenta polybar, rofi, dunst, o greeter do LightDM, o tamanho do
# cursor e o Xft.dpi global.
#
# A unica mudanca aqui foi deixar de abortar: antes o awk fazia `exit 2`
# com entrada invalida e, sob `set -e`, isso derrubava a instalacao
# inteira sem mensagem. Agora cai para o DPI padrao.

set -uo pipefail

OUT="./value"
DPI_PADRAO=96

. "$UTILS_DIR/detect/values/01-resolution_type/value"
. "$UTILS_DIR/detect/values/05-PPI_type/value"

usar_padrao() {
    echo "  aviso: $1; usando DPI=$DPI_PADRAO" >&2
    printf 'DPI="%s"\n' "$DPI_PADRAO" > "$OUT"
    exit 0
}

# RESOLUTION="1366x768" -> ALTURA=768
ALTURA="${RESOLUTION##*x}"

[[ "$ALTURA" =~ ^[0-9]+$ ]] && [ "$ALTURA" -gt 0 ] \
    || usar_padrao "altura da tela invalida ('$ALTURA')"
awk -v p="${PPI:-0}" 'BEGIN { exit !(p > 0) }' \
    || usar_padrao "PPI invalido ('${PPI:-}')"

dpi="$(
  awk -v ppi="$PPI" -v h="$ALTURA" '
    BEGIN {
      dpi = (0.056 * h) + (5 * sqrt(ppi))
      printf "%d", int(dpi + 0.5)
    }'
)"

[[ "$dpi" =~ ^[0-9]+$ ]] && [ "$dpi" -ge 48 ] && [ "$dpi" -le 480 ] \
    || usar_padrao "DPI calculado fora da faixa plausivel ('$dpi')"

printf 'DPI="%s"\n' "$dpi" > "$OUT"
echo "  DPI: $dpi"
