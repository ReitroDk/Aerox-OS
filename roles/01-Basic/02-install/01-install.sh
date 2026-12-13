#!/usr/bin/env bash

# Installs every package aerox needs.
#
# The list is grouped by purpose so contributors can find things. No
# pinned versions: the target is Debian 13 (trixie) and we want apt's
# security updates.

set -euo pipefail

# Without this, any debconf prompt (conffile, service restart) hangs the
# install waiting for input nobody is going to type.
export DEBIAN_FRONTEND=noninteractive

apt install -y \
  `# --- display server and window manager ---` \
  xorg x11-xserver-utils x11-utils \
  bspwm sxhkd picom feh \
  `# --- bar, launcher, notifications, screen lock ---` \
  polybar rofi dunst libnotify-bin i3lock-fancy \
  `# --- terminals and editors ---` \
  alacritty kitty neovim ranger \
  `# --- audio ---` \
  pipewire pipewire-pulse wireplumber alsa-utils pavucontrol cava \
  `# --- graphical login ---` \
  `#     accountsservice: without it the greeter logs "The name` \
  `#     org.freedesktop.Accounts was not provided by any .service files"` \
  `#     and shows a plain username field instead of the user list.` \
  lightdm lightdm-gtk-greeter accountsservice \
  `# --- GTK theming (dconf-cli is what libadwaita actually reads) ---` \
  dconf-cli libadwaita-1-0 gsettings-desktop-schemas \
  adwaita-icon-theme libglib2.0-bin libgtk-3-bin \
  `# --- font/icon/mime cache tools, used by 02-copy_pre_assents.sh ---` \
  fontconfig desktop-file-utils shared-mime-info \
  `# --- networking (without this a laptop from the minimal ISO has no wi-fi) ---` \
  network-manager wpasupplicant \
  `# --- removable media mounting and standard home folders ---` \
  udisks2 gvfs xdg-user-dirs \
  `# --- hardware: sensors, battery, brightness ---` \
  lm-sensors upower ddcutil mesa-utils \
  `# --- utilities used by the scripts ---` \
  bc inotify-tools unzip 7zip \
  `# --- applications ---` \
  librewolf steam wine mpv flameshot fastfetch pipes-sh

# Flatpaks
flatpak install -y flathub com.discordapp.Discord
flatpak install -y flathub network.loki.Session
