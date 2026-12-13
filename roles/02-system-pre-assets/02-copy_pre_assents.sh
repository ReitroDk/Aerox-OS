#!/usr/bin/env bash

# Copia a arvore de assets (arquiv/) para / e atualiza os caches do
# sistema.
#
# As fontes agora sao versionadas ja extraidas em
# arquiv/usr/share/fonts/JetBrainsMono/ -- apenas as 8 faces que os
# configs realmente pedem. So o tema de cursor continua compactado.

set -euo pipefail

ARQUIV_DIR="./arquiv"
TARGET_ROOT="/"
LIGHTDM_SERVICE="lightdm.service"

# --- cursores: extrair num diretorio temporario ---
# Antes a extracao era feita dentro do proprio arquiv/, o que sujava a
# arvore do repositorio (git status cheio de arquivos novos) e fazia uma
# segunda execucao do instalador copiar tudo em dobro.
CURSOR_7Z="$ARQUIV_DIR/usr/share/icons/ArcStarry-cursors.7z"

if [[ -f "$CURSOR_7Z" ]]; then
  TMP_CURSOR="$(mktemp -d)"
  trap 'rm -rf "$TMP_CURSOR"' EXIT

  if command -v 7z >/dev/null 2>&1; then
    7z x -y -bd -o"$TMP_CURSOR" "$CURSOR_7Z" >/dev/null
  elif command -v 7zr >/dev/null 2>&1; then
    7zr x -y -bd -o"$TMP_CURSOR" "$CURSOR_7Z" >/dev/null
  else
    echo "ERRO: nem 7z nem 7zr encontrados (pacote '7zip')." >&2
    exit 1
  fi

  mkdir -p "$TARGET_ROOT/usr/share/icons"
  cp -a "$TMP_CURSOR/." "$TARGET_ROOT/usr/share/icons/"
  echo "==> tema de cursor instalado"
fi

# --- copiar os assets para / ---
chown -R root:root "$ARQUIV_DIR/etc" "$ARQUIV_DIR/usr" 2>/dev/null || true
cp -a --no-preserve=ownership "$ARQUIV_DIR/." "$TARGET_ROOT"

# o .7z nao precisa ficar no destino (so a versao extraida interessa)
rm -f "$TARGET_ROOT/usr/share/icons/ArcStarry-cursors.7z"
echo "==> assets copiados para /"

# --- atualizar os caches ---
# Sem isto, nada do que acabamos de instalar e' encontrado por nome.
# O caso mais visivel era a fonte: o greeter do LightDM sobe ANTES de
# qualquer login pedindo "JetBrainsMonoNL Nerd Font 12" e caia no
# fallback, porque o cache do fontconfig ainda nao conhecia a fonte.
# O kitty-cd.desktop + a associacao inode/directory tambem nunca
# funcionaram: o banco de .desktop nao se reconstroi sozinho.

if command -v fc-cache >/dev/null 2>&1; then
    fc-cache -f >/dev/null 2>&1 && echo "==> cache de fontes atualizado"
fi

if command -v gtk-update-icon-cache >/dev/null 2>&1; then
    for tema in /usr/share/icons/*/; do
        [ -f "$tema/index.theme" ] || continue
        gtk-update-icon-cache -f -q "$tema" 2>/dev/null || true
    done
    echo "==> cache de icones atualizado"
fi

if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database /usr/local/share/applications 2>/dev/null || true
    update-desktop-database /usr/share/applications 2>/dev/null || true
    echo "==> banco de .desktop atualizado"
fi

if command -v update-mime-database >/dev/null 2>&1; then
    update-mime-database /usr/share/mime >/dev/null 2>&1 || true
    echo "==> banco de mime atualizado"
fi

# --- servicos ---
systemctl enable "$LIGHTDM_SERVICE"

# Numa instalacao minima o alvo padrao do systemd e' multi-user.target;
# habilitar o lightdm sozinho nao faz o sistema bootar no modo grafico.
systemctl set-default graphical.target >/dev/null
echo "==> lightdm habilitado, boot em modo grafico"
