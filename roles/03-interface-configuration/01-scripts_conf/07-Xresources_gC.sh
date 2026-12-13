#!/bin/bash
set -euo pipefail

source "$UTILS_DIR/detect/values/"*-XDPI_type/value

# o diretorio de saida pode nao existir num clone limpo do git
# (git nao versiona diretorio vazio)
mkdir -p "./arquiv/temp_conf/xresources"

BASE_DPI=96
BASE_CURSOR=24

CURSOR_SIZE=$(awk -v dpi="$DPI" -v base="$BASE_DPI" -v cur="$BASE_CURSOR" \
  'BEGIN { printf "%.0f", cur * (dpi / base) }')


cat > ./arquiv/temp_conf/xresources/Xconf <<EOF

Xcursor.theme: ArcStarry-cursors
Xcursor.size: $CURSOR_SIZE

Xft.dpi: $DPI

EOF

