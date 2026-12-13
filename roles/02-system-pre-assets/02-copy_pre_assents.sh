#!/usr/bin/env bash

# Copies the asset tree (arquiv/) into / and refreshes the system caches.
#
# Fonts are now versioned already extracted under
# arquiv/usr/share/fonts/JetBrainsMono/ -- only the 8 faces the configs
# actually ask for. Only the cursor theme is still shipped compressed.

set -euo pipefail

ARQUIV_DIR="./arquiv"
TARGET_ROOT="/"
LIGHTDM_SERVICE="lightdm.service"

# --- cursors: extract into a temporary directory ---
# This used to extract inside arquiv/ itself, which dirtied the
# repository tree (git status full of new files) and made a second
# install copy everything twice.
CURSOR_7Z="$ARQUIV_DIR/usr/share/icons/ArcStarry-cursors.7z"

if [[ -f "$CURSOR_7Z" ]]; then
  TMP_CURSOR="$(mktemp -d)"
  trap 'rm -rf "$TMP_CURSOR"' EXIT

  if command -v 7z >/dev/null 2>&1; then
    7z x -y -bd -o"$TMP_CURSOR" "$CURSOR_7Z" >/dev/null
  elif command -v 7zr >/dev/null 2>&1; then
    7zr x -y -bd -o"$TMP_CURSOR" "$CURSOR_7Z" >/dev/null
  else
    echo "ERROR: neither 7z nor 7zr found (package '7zip')." >&2
    exit 1
  fi

  mkdir -p "$TARGET_ROOT/usr/share/icons"
  cp -a "$TMP_CURSOR/." "$TARGET_ROOT/usr/share/icons/"
  echo "==> cursor theme installed"
fi

# --- copy the assets into / ---
chown -R root:root "$ARQUIV_DIR/etc" "$ARQUIV_DIR/usr" 2>/dev/null || true
cp -a --no-preserve=ownership "$ARQUIV_DIR/." "$TARGET_ROOT"

# the .7z does not need to stay at the destination (only the extracted
# version matters)
rm -f "$TARGET_ROOT/usr/share/icons/ArcStarry-cursors.7z"
echo "==> assets copied to /"

# --- refresh the caches ---
# Without this, nothing we just installed can be found by name.
# The most visible case was the font: the LightDM greeter starts BEFORE
# any login asking for "JetBrainsMonoNL Nerd Font 12" and silently fell
# back, because fontconfig's cache did not know the font yet.
# kitty-cd.desktop and the inode/directory association never worked
# either: the desktop database does not rebuild on its own.

if command -v fc-cache >/dev/null 2>&1; then
    fc-cache -f >/dev/null 2>&1 && echo "==> font cache refreshed"
fi

if command -v gtk-update-icon-cache >/dev/null 2>&1; then
    for theme in /usr/share/icons/*/; do
        [ -f "$theme/index.theme" ] || continue
        gtk-update-icon-cache -f -q "$theme" 2>/dev/null || true
    done
    echo "==> icon cache refreshed"
fi

if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database /usr/local/share/applications 2>/dev/null || true
    update-desktop-database /usr/share/applications 2>/dev/null || true
    echo "==> desktop database refreshed"
fi

if command -v update-mime-database >/dev/null 2>&1; then
    update-mime-database /usr/share/mime >/dev/null 2>&1 || true
    echo "==> mime database refreshed"
fi

# --- services ---
systemctl enable "$LIGHTDM_SERVICE"

# On a minimal install systemd's default target is multi-user.target;
# enabling lightdm alone does not make the system boot graphically.
systemctl set-default graphical.target >/dev/null
echo "==> lightdm enabled, booting to graphical target"
