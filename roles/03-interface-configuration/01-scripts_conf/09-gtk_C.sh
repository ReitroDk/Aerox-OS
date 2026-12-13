#!/usr/bin/env bash

# Applies the dark theme to GTK applications, for every user.
#
# This file used to be three comments saying the theme still had to be
# done and that you should run `gsettings set ... color-scheme
# prefer-dark` by hand. A script containing only comments exits 0, so it
# sat in main.sh's list and was logged as "Completed successfully"
# without doing anything -- the dark theme was never applied.
#
# Three layers, because each GTK generation reads from a different place:
#
#   GTK2  -> /etc/gtk-2.0/gtkrc           (older apps, e.g. some wine ones)
#   GTK3  -> /etc/gtk-3.0/settings.ini    (shipped by 02-system-pre-assets)
#   GTK4  -> /etc/gtk-4.0/settings.ini  + dconf
#
# libadwaita (GTK4) ignores settings.ini and only honours dconf's
# color-scheme key. Running `gsettings set` here would not work: the
# installer runs as root and would write to root's dconf, not the end
# user's. So we install a system-wide default under /etc/dconf, which
# applies to every user -- including ones created later -- and which the
# user can still override.

set -euo pipefail

GTK_THEME="Adwaita-dark"
ICON_THEME="Adwaita"
CURSOR_THEME="ArcStarry-cursors"

echo "==> GTK dark theme"

# --- GTK4: settings.ini ---
mkdir -p /etc/gtk-4.0
cat > /etc/gtk-4.0/settings.ini <<EOF
[Settings]
gtk-theme-name=$GTK_THEME
gtk-icon-theme-name=$ICON_THEME
gtk-cursor-theme-name=$CURSOR_THEME
gtk-application-prefer-dark-theme=true
EOF
echo "    /etc/gtk-4.0/settings.ini"

# --- GTK2: gtkrc ---
mkdir -p /etc/gtk-2.0
cat > /etc/gtk-2.0/gtkrc <<EOF
gtk-theme-name="$GTK_THEME"
gtk-icon-theme-name="$ICON_THEME"
gtk-cursor-theme-name="$CURSOR_THEME"
EOF
echo "    /etc/gtk-2.0/gtkrc"

# --- dconf: system-wide default (what libadwaita actually reads) ---
if command -v dconf >/dev/null 2>&1; then
    mkdir -p /etc/dconf/profile /etc/dconf/db/local.d

    # Without this profile the "local" database is never consulted.
    if [ ! -f /etc/dconf/profile/user ]; then
        printf 'user-db:user\nsystem-db:local\n' > /etc/dconf/profile/user
        echo "    /etc/dconf/profile/user"
    elif ! grep -q '^system-db:local$' /etc/dconf/profile/user; then
        printf 'system-db:local\n' >> /etc/dconf/profile/user
        echo "    /etc/dconf/profile/user (system-db:local appended)"
    fi

    cat > /etc/dconf/db/local.d/01-aerox-dark <<EOF
[org/gnome/desktop/interface]
color-scheme='prefer-dark'
gtk-theme='$GTK_THEME'
icon-theme='$ICON_THEME'
cursor-theme='$CURSOR_THEME'
EOF
    echo "    /etc/dconf/db/local.d/01-aerox-dark"

    dconf update
    echo "    dconf update ok"
else
    echo "    warning: dconf not found; GTK4/libadwaita apps may ignore the" >&2
    echo "             dark theme. Install the dconf-cli package." >&2
fi

echo "==> dark theme applied."
