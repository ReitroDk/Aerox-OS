#!/usr/bin/env bash

# Habilita o flathub (flatpak) e o repositorio do LibreWolf (via extrepo).
#
# Sobre o LibreWolf: ele e' MPL-2.0, e usar o extrepo satisfaz a
# obrigacao de deixar a fonte acessivel -- o repositorio fornece pacotes
# fonte, entao `apt source librewolf` funciona. Isso esta documentado no
# README, como a licenca exige.

set -euo pipefail

export DEBIAN_FRONTEND=noninteractive

apt install -y flatpak extrepo

extrepo update

flatpak remote-add --if-not-exists flathub \
    https://flathub.org/repo/flathub.flatpakrepo

extrepo enable librewolf

# O `apt update` logo apos o `extrepo enable` as vezes nao enxergava o
# repositorio recem-habilitado; o workaround original era um `sleep 0.2`
# com o comentario "For some reason this doesn't work on my PC, But it
# works when adding a sleep". A causa provavel e' o arquivo .sources
# ainda nao ter sido liberado em disco. Esperar o arquivo aparecer e
# sincronizar resolve de forma deterministica, sem depender do tempo.
for _ in $(seq 1 50); do
    compgen -G "/etc/apt/sources.list.d/extrepo_librewolf.*" >/dev/null && break
    sleep 0.1
done
sync

if ! compgen -G "/etc/apt/sources.list.d/extrepo_librewolf.*" >/dev/null; then
    echo "ERRO: o extrepo nao criou o arquivo de repositorio do librewolf." >&2
    exit 1
fi

apt update
