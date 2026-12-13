#!/usr/bin/env bash
set -euo pipefail

# origem garantida pelo orquestrador
SRC_DIR=./arquiv/temp_skel

# 1) /etc/skel
mkdir -p /etc/skel/.config
cp -aT "$SRC_DIR" /etc/skel/.config

# 2) usuários já existentes
for home in /home/*; do
  [ -d "$home" ] || continue

  user="$(basename "$home")"
  id "$user" >/dev/null 2>&1 || continue

  cfg="$home/.config"
  mkdir -p "$cfg"

  cp -aT "$SRC_DIR" "$cfg"

  # chown SOMENTE no que foi copiado
  chown -R "$user:$user" \
    "$cfg/alacritty" \
    "$cfg/bspwm" \
    "$cfg/dunst" \
    "$cfg/fastfetch" \
    "$cfg/kitty" \
    "$cfg/nvim" \
    "$cfg/picom" \
    "$cfg/polybar" \
    "$cfg/rofi" \
    "$cfg/sxhkd" \
    "$cfg/sysstatus" 
done

