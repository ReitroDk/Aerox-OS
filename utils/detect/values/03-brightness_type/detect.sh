#!/usr/bin/env bash

# Detects how this machine can control screen brightness and writes
# BRIGHTNESS_METHOD to ./value. Consumed by the polybar generator and by
# 01-brightness_C.sh, which installs the matching tool.
#
#   sysfs   -> laptop/AIO with /sys/class/backlight (uses brightnessctl)
#   ddcutil -> desktop whose external monitor speaks DDC/CI
#   none    -> no brightness control available

set -uo pipefail

OUT="./value"
BRIGHTNESS_METHOD="none"

################################
# 1) SYSFS (laptop / AIO)
################################
if [ -d /sys/class/backlight ] && [ -n "$(ls -A /sys/class/backlight 2>/dev/null)" ]; then
    BRIGHTNESS_METHOD="sysfs"
fi

################################
# 2) DDC/CI (desktop + monitor)
################################
# ddcutil has to be installed already for this probe to work, which is
# why it is part of the base package set in 02-install.
if [ "$BRIGHTNESS_METHOD" = "none" ] && command -v ddcutil >/dev/null 2>&1; then
    if ddcutil detect 2>/dev/null | grep -q "Display"; then
        BRIGHTNESS_METHOD="ddcutil"
    fi
fi

echo "BRIGHTNESS_METHOD=\"$BRIGHTNESS_METHOD\"" > "$OUT"
echo "  brightness method: $BRIGHTNESS_METHOD"
