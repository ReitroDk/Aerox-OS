#!/usr/bin/env bash

# Activates the dark theme for GTK applications, system-wide.
#
# The theme files themselves are NOT written here -- they are static, so
# they live in the asset tree and 02-system-pre-assets copies them to /
# like everything else:
#
#   arquiv/etc/gtk-2.0/gtkrc                   GTK2 apps (some wine ones)
#   arquiv/etc/gtk-3.0/settings.ini            GTK3 apps
#   arquiv/etc/gtk-4.0/settings.ini            GTK4 apps
#   arquiv/etc/dconf/db/local.d/01-aerox-dark  libadwaita, via dconf
#
# What is left for this script is the part that cannot be a static file:
# registering the dconf profile (which may already exist and must not be
# clobbered) and compiling the database with `dconf update`.
#
# Why dconf at all: libadwaita (GTK4) ignores settings.ini completely and
# only honours the color-scheme key in dconf. Running `gsettings set`
# from the installer would not help either -- it runs as root, so it
# would write to root's dconf and not the user's. A system-wide default
# under /etc/dconf applies to every user, including ones created later,
# and the user can still override it.
#
# This file used to be three comments saying the theme still had to be
# done. A script containing only comments exits 0, so main.sh logged it
# as "Completed successfully" while the dark theme was never applied.

set -euo pipefail

PROFILE="/etc/dconf/profile/user"

echo "==> GTK dark theme"

if ! command -v dconf >/dev/null 2>&1; then
    echo "    warning: dconf not found; GTK4/libadwaita apps will ignore the" >&2
    echo "             dark theme. Install the dconf-cli package." >&2
    exit 0
fi

# Without a profile naming it, the "local" database is never consulted.
# Append rather than overwrite: the file may already exist with other
# databases listed in it.
mkdir -p "$(dirname "$PROFILE")"
if [ ! -f "$PROFILE" ]; then
    printf 'user-db:user\nsystem-db:local\n' > "$PROFILE"
    echo "    created $PROFILE"
elif ! grep -q '^system-db:local$' "$PROFILE"; then
    printf 'system-db:local\n' >> "$PROFILE"
    echo "    appended system-db:local to $PROFILE"
else
    echo "    $PROFILE already references system-db:local"
fi

# Compiles /etc/dconf/db/local.d/* into the binary database.
dconf update

echo "==> dark theme applied"
