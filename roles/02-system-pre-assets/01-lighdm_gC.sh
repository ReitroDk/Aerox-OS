#!/usr/bin/env bash

# Generates the LightDM GTK greeter config, scaling the cursor with the
# detected DPI.
#
# Runs BEFORE 02-copy_pre_assents.sh, which copies arquiv/ into /, so the
# file written here is the one that ends up installed.

set -euo pipefail

. "$UTILS_DIR/detect/values/"*-XDPI_type/value

# the output directory may not exist in a clean git clone
# (git does not track empty directories)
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
