#!/bin/bash

# This will add the repositories that are necessary for the instalation

# Stops if an error occur
set -e

# First update and 32bit repo for steam and others
apt update
apt upgrade -y
dpkg --add-architecture i386

# Add nom free repositories
cat <<EOF | tee /etc/apt/sources.list
deb http://deb.debian.org/debian/ trixie main contrib non-free non-free-firmware
deb-src http://deb.debian.org/debian/ trixie main contrib non-free non-free-firmware

deb http://deb.debian.org/debian-security trixie-security main contrib non-free non-free-firmware
deb-src http://deb.debian.org/debian-security trixie-security main contrib non-free non-free-firmware

deb http://deb.debian.org/debian/ trixie-updates main contrib non-free non-free-firmware
deb-src http://deb.debian.org/debian/ trixie-updates main contrib non-free non-free-firmware
EOF

# Update the repositories
apt update

