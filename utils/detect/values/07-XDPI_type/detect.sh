#!/bin/bash
set -euo pipefail

# Source
source "$UTILS_DIR/detect/values/"01-resolution_type/value
source "$UTILS_DIR/detect/values/"05-PPI_type/value

# RESOLUTION="1366x768" -> ALTURA=768
ALTURA="${RESOLUTION#*x}"

dpi="$(
  awk -v ppi="$PPI" -v h="$ALTURA" '
    BEGIN {
      if (ppi <= 0 || h <= 0) exit 2
      dpi = (0.056 * h) + (5 * sqrt(ppi))
      printf "%d", int(dpi + 0.5)   
    }'
)"

printf 'DPI="%s"\n' "$dpi" > value

