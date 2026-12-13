#!/bin/bash
set -euo pipefail


# Basic apt
apt install -y \
  alacritty kitty polybar rofi dunst \
  bspwm sxhkd feh picom xorg brightnessctl \
  libnotify-bin inotify-tools pipewire \
  pipewire-pulse wireplumber alsa-utils \
  pavucontrol mesa-utils lm-sensors unzip \
  7zip steam neovim flameshot wine mpv \
  librewolf cava pipes-sh lightdm lightdm-gtk-greeter \
  i3lock-fancy upower ddcutil bc  libadwaita-1-0 \
  gsettings-desktop-schemas adwaita-icon-theme \
  libglib2.0-bin gsettings-desktop-schemas

# Fastfetch install
dpkg -i ./arquiv/fastfetch-linux-amd64.deb || true 
apt install -f -y

# Basic flatpack
flatpak install -y flathub com.discordapp.Discord
flatpak install -y flathub network.loki.Session


