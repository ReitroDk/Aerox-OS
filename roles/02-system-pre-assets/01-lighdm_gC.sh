#!/bin/bash
set -euo pipefail

source "$UTILS_DIR/detect/values/"*-XDPI_type/value

# o diretorio de saida pode nao existir num clone limpo do git
# (git nao versiona diretorio vazio)
mkdir -p "./arquiv/etc/lightdm"

BASE_DPI=96
BASE_CURSOR=24

CURSOR_SIZE=$(awk -v dpi="$DPI" -v base="$BASE_DPI" -v cur="$BASE_CURSOR" \
  'BEGIN { printf "%.0f", cur * (dpi / base) }')


cat > ./arquiv/etc/lightdm/lightdm-gtk-greeter.conf <<EOF

[greeter]
background = /usr/share/aerox/img/AIwallpaper.png
theme-name = loginT
cursor-theme-name = ArcStarry-cursors
font-name = JetBrainsMonoNL Nerd Font 12
hide-user-image = true
indicators = 
xft-dpi=$DPI
cursor-theme-size=$CURSOR_SIZE

EOF

