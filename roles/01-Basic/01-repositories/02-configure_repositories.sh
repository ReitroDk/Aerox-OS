#!/bin/bash

# Stop if an error occur
set -e

# install flatpack
apt install flatpak -y

# install extrepo
apt install extrepo -y
extrepo update

# Add librewolf repo and flathub repo
flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
extrepo enable librewolf
sleep 0.2 # For some reason this doesn't work on my PC,
	  # But it works when adding a sleep.
apt update


