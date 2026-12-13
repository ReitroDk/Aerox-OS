#!/bin/bash

# Detect the type of brightness control (in the future there will be a control fallback using a mask) 

OUT="./value"

BRIGHTNESS_METHOD="none"

################################
# 1) SYSFS (notebook / AIO)
################################
if [ -d /sys/class/backlight ] && ls /sys/class/backlight/* &>/dev/null; then
    BRIGHTNESS_METHOD="sysfs"
fi

################################
# 2) DDC/CI (desktop + monitor)
################################
if [ "$BRIGHTNESS_METHOD" = "none" ] && command -v ddcutil &>/dev/null; then
    if ddcutil detect 2>/dev/null | grep -q "Display"; then
        BRIGHTNESS_METHOD="ddcutil"
    fi
fi

################################
# Save the variable
################################
echo "BRIGHTNESS_METHOD=\"$BRIGHTNESS_METHOD\"" > "$OUT"

