#!/usr/bin/env bash

# Instala todos os pacotes de que o aerox precisa.
#
# A lista esta agrupada por funcao para quem for contribuir conseguir
# achar as coisas. Nada de versoes fixadas: o alvo e' o Debian 13
# (trixie) e queremos as atualizacoes de seguranca do apt.

set -euo pipefail

# Sem isto, qualquer pergunta do debconf (conffile, reinicio de servico)
# trava a instalacao esperando input que ninguem vai digitar.
export DEBIAN_FRONTEND=noninteractive

apt install -y \
  `# --- servidor grafico e janelas ---` \
  xorg x11-xserver-utils x11-utils \
  bspwm sxhkd picom feh \
  `# --- barra, menu, notificacoes, bloqueio ---` \
  polybar rofi dunst libnotify-bin i3lock-fancy \
  `# --- terminais e editores ---` \
  alacritty kitty neovim ranger \
  `# --- audio ---` \
  pipewire pipewire-pulse wireplumber alsa-utils pavucontrol cava \
  `# --- login grafico ---` \
  lightdm lightdm-gtk-greeter \
  `# --- tema GTK (dconf-cli e' o que libadwaita realmente le) ---` \
  dconf-cli libadwaita-1-0 gsettings-desktop-schemas \
  adwaita-icon-theme libglib2.0-bin libgtk-3-bin \
  `# --- caches de fonte/icone/mime, usados por 02-copy_pre_assents.sh ---` \
  fontconfig desktop-file-utils shared-mime-info \
  `# --- rede (sem isto, um notebook instalado do ISO minimo fica sem wi-fi) ---` \
  network-manager wpasupplicant \
  `# --- montagem de midia removivel e pastas do usuario ---` \
  udisks2 gvfs xdg-user-dirs \
  `# --- hardware: sensores, bateria, brilho ---` \
  lm-sensors upower ddcutil mesa-utils \
  `# --- utilitarios usados pelos scripts ---` \
  bc inotify-tools unzip 7zip \
  `# --- aplicativos ---` \
  librewolf steam wine mpv flameshot fastfetch pipes-sh

# Flatpaks
flatpak install -y flathub com.discordapp.Discord
flatpak install -y flathub network.loki.Session
