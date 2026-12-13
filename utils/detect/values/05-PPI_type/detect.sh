#!/usr/bin/env bash

# Computes PPI (pixels per inch) from the resolution and the physical
# screen size, and writes PPI to ./value.
#
# 04-screen_type may have failed to find the physical size and written
# only ERRO=1. Nothing used to check that: SCREEN_MM_W stayed undefined,
# awk received "BEGIN {print  / 25.4}" -- a syntax error -- PPI came out
# empty, and 07-XDPI_type then died with exit 2, killing the install with
# no explanation at all. ERRO=1 now falls back to PPI_DEFAULT.

set -uo pipefail

OUT="./value"
PPI_DEFAULT=96      # classic X11 density; a safe guess

. "$UTILS_DIR/detect/values/01-resolution_type/value"
. "$UTILS_DIR/detect/values/04-screen_type/value"

use_default() {
    echo "  warning: $1; using PPI=$PPI_DEFAULT" >&2
    printf '# fallback: %s\nPPI=%.2f\n' "$1" "$PPI_DEFAULT" > "$OUT"
    exit 0
}

[ "${ERRO:-1}" -eq 0 ] || use_default "physical screen size unknown"

IFS='x' read -r PX_W PX_H <<< "${RESOLUTION:-}"

# Every input to the calculation must be a positive number.
for v in "${PX_W:-0}" "${PX_H:-0}" "${SCREEN_MM_W:-0}" "${SCREEN_MM_H:-0}"; do
    [[ "$v" =~ ^[0-9]+$ ]] && [ "$v" -gt 0 ] || use_default "invalid measurement ('$v')"
done

PPI=$(awk -v pw="$PX_W" -v ph="$PX_H" -v mw="$SCREEN_MM_W" -v mh="$SCREEN_MM_H" '
    BEGIN {
        ppi_x = pw / (mw / 25.4)
        ppi_y = ph / (mh / 25.4)
        printf "%.2f", (ppi_x + ppi_y) / 2
    }')

# A plausible display sits somewhere between ~50 and ~600 PPI.
# Outside that range, the EDID lied.
awk -v p="$PPI" 'BEGIN { exit !(p >= 50 && p <= 600) }' \
    || use_default "computed PPI outside the plausible range ($PPI)"

printf '# computed from %s and %smm x %smm\nPPI=%s\n' \
    "$RESOLUTION" "$SCREEN_MM_W" "$SCREEN_MM_H" "$PPI" > "$OUT"
echo "  PPI: $PPI"
