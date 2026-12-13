#!/usr/bin/env bash

# Installs the config stubs into /etc/skel (for future users) and into
# the ~/.config of users that already exist.
#
# The stubs are one-line files pointing at /usr/share/aerox/configs.
# That is what makes updating easy: the heavy config lives in /usr and
# the user only holds a pointer.
#
# Two fixes over the previous version:
#
# 1) ~/.config was created owned by root. On a freshly installed Debian
#    13 with only "standard system utilities", /etc/skel has no .config
#    (just .bashrc, .profile and .bash_logout), and with no desktop
#    environment nothing else creates it -- so the `mkdir -p "$cfg"`
#    here, running as root, was always what created it. The chown that
#    followed covered the 11 subdirectories but never $cfg itself, and
#    the user was left unable to create anything new in ~/.config. Not
#    an edge case: the default path.
#
# 2) `chown "$user:$user"` assumes the primary group shares the user's
#    name. True under USERGROUPS=yes (Debian's default), but broken with
#    `adduser --ingroup users`, LDAP, or `useradd -g`. Since the script
#    runs with `set -e`, a failing chown aborted the install at the very
#    last step, after / had already been modified.

set -euo pipefail

SRC_DIR=./arquiv/temp_skel

# --- 1) /etc/skel: applies to users created from now on ---
install -d -m 0755 /etc/skel/.config
cp -aT "$SRC_DIR" /etc/skel/.config
echo "==> /etc/skel/.config populated"

# --- 2) users that already exist ---
for home in /home/*; do
    [ -d "$home" ] || continue

    user="$(basename "$home")"
    id "$user" >/dev/null 2>&1 || continue

    # Real primary group, instead of assuming it matches the login name.
    group="$(id -gn "$user")"
    cfg="$home/.config"

    # install -d creates it with the right owner, so ~/.config never
    # ends up belonging to root.
    install -d -o "$user" -g "$group" -m 0755 "$cfg"

    # --backup=numbered: if the user already had their own config, it
    # becomes file.~1~ instead of disappearing.
    cp -aT --backup=numbered "$SRC_DIR" "$cfg"

    # chown only what came from the skel. Walking SRC_DIR avoids the
    # hardcoded list of 11 names that used to be here -- which had to be
    # updated by hand every time a new directory entered temp_skel.
    for d in "$SRC_DIR"/*/; do
        sub="$(basename "$d")"
        [ -e "$cfg/$sub" ] && chown -R "$user:$group" "$cfg/$sub"
    done

    echo "==> $user ($group): ~/.config updated"
done
