#!/usr/bin/env bash
set -euo pipefail

ARQUIV_DIR="./arquiv"
TARGET_ROOT="/"
LIGHTDM_SERVICE="lightdm.service"

# As fontes agora sao versionadas ja extraidas em
# arquiv/usr/share/fonts/JetBrainsMono/ (apenas as 8 faces que os
# configs realmente pedem), entao nao ha zip para descompactar aqui.

# --- extrair cursores (7z) dentro do staging (arquiv) ---
CURSOR_7Z="$ARQUIV_DIR/usr/share/icons/ArcStarry-cursors.7z"
CURSOR_OUT_DIR="$ARQUIV_DIR/usr/share/icons/"

if [[ -f "$CURSOR_7Z" ]]; then
  mkdir -p "$CURSOR_OUT_DIR"

  if command -v 7z >/dev/null 2>&1; then
    7z x -y -bd -o"$CURSOR_OUT_DIR" "$CURSOR_7Z" >/dev/null
  else
    7zr x -y -bd -o"$CURSOR_OUT_DIR" "$CURSOR_7Z" >/dev/null
  fi
fi

# --- copiar tudo para / ---
#cp -a "$ARQUIV_DIR/." "$TARGET_ROOT"

chown -R root:root "$ARQUIV_DIR/etc" "$ARQUIV_DIR/usr" 2>/dev/null || true
cp -a --no-preserve=ownership "$ARQUIV_DIR/." "$TARGET_ROOT"

# --- remover compactados no destino ---
rm -f "$TARGET_ROOT/usr/share/icons/ArcStarry-cursors.7z"

# --- habilitar serviços ---
systemctl enable "$LIGHTDM_SERVICE"

