#!/usr/bin/env bash

# Turns PPI + screen height into the DPI the X server will use
# (Xft.dpi), and writes DPI to ./value.
#
# The curve below is NOT physical density: it was fitted empirically
# (Lagrange interpolation over roughly ten points that felt comfortable),
# which is why DPI and real PPI do not match -- and are not meant to.
# Do not "fix" the coefficients thinking this is a bug.
#
# DPI feeds polybar, rofi, dunst, the LightDM greeter, the cursor size
# and the global Xft.dpi.
#
# The only change here was to stop aborting: the awk used to `exit 2` on
# invalid input which, under `set -e`, took down the whole install with
# no message. It now falls back to the default DPI.

set -uo pipefail

OUT="./value"
DPI_DEFAULT=96

. "$UTILS_DIR/detect/values/01-resolution_type/value"
. "$UTILS_DIR/detect/values/05-PPI_type/value"

use_default() {
    echo "  warning: $1; using DPI=$DPI_DEFAULT" >&2
    printf 'DPI="%s"\n' "$DPI_DEFAULT" > "$OUT"
    exit 0
}

# RESOLUTION="1366x768" -> HEIGHT=768
HEIGHT="${RESOLUTION##*x}"

[[ "$HEIGHT" =~ ^[0-9]+$ ]] && [ "$HEIGHT" -gt 0 ] \
    || use_default "invalid screen height ('$HEIGHT')"
awk -v p="${PPI:-0}" 'BEGIN { exit !(p > 0) }' \
    || use_default "invalid PPI ('${PPI:-}')"

dpi="$(
  awk -v ppi="$PPI" -v h="$HEIGHT" '
    BEGIN {
      dpi = (0.056 * h) + (5 * sqrt(ppi))
      printf "%d", int(dpi + 0.5)
    }'
)"

[[ "$dpi" =~ ^[0-9]+$ ]] && [ "$dpi" -ge 48 ] && [ "$dpi" -le 480 ] \
    || use_default "computed DPI outside the plausible range ('$dpi')"

printf 'DPI="%s"\n' "$dpi" > "$OUT"
echo "  DPI: $dpi"
