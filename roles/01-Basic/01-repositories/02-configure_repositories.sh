#!/usr/bin/env bash

# Enables flathub (flatpak) and the LibreWolf repository (via extrepo).
#
# On LibreWolf: it is MPL-2.0, and using extrepo satisfies the obligation
# to keep the source reachable -- the repository ships source packages,
# so `apt source librewolf` works. This is documented in the README, as
# the licence requires.

set -euo pipefail

export DEBIAN_FRONTEND=noninteractive

apt install -y flatpak extrepo

extrepo update

flatpak remote-add --if-not-exists flathub \
    https://flathub.org/repo/flathub.flatpakrepo

extrepo enable librewolf

# `apt update` right after `extrepo enable` sometimes did not see the
# freshly enabled repository; the original workaround was a `sleep 0.2`
# with the comment "For some reason this doesn't work on my PC, But it
# works when adding a sleep". The likely cause is the .sources file not
# being flushed to disk yet. Waiting for the file to appear and syncing
# fixes it deterministically, without depending on timing.
for _ in $(seq 1 50); do
    compgen -G "/etc/apt/sources.list.d/extrepo_librewolf.*" >/dev/null && break
    sleep 0.1
done
sync

if ! compgen -G "/etc/apt/sources.list.d/extrepo_librewolf.*" >/dev/null; then
    echo "ERROR: extrepo did not create the librewolf repository file." >&2
    exit 1
fi

apt update
