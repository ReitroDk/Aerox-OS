#!/usr/bin/env bash

# Derives the kitty font size from the screen width and the DPI, writing
# FONT_SIZE to ./value.
#
# Two things here are DELIBERATE and should not be "fixed":
#
#  - BASE_F comes from the screen WIDTH. The windows that matter here
#    (sysstatus, fastfetch) are laid out in text columns, so keeping the
#    column count stable across resolutions is the goal -- it lands
#    between 71 and 75 columns from 1024x768 up to 3840x2160.
#
#  - The result is rounded DOWN (the -1 margin, and bc's truncation).
#    sysstatus needs ~14 rows and only ~15 fit at the base resolution,
#    so erring small is what keeps the content inside its window.
#
# KNOWN LIMITATION: on ultrawide (21:9) the width-derived font grows
# while the window height does not, and sysstatus gets clipped. See the
# README.

set -uo pipefail

# Source resolution
. "$UTILS_DIR"/detect/values/*-resolution_type/value

WIDTH=${RESOLUTION%x*}

# Source DPI
. "$UTILS_DIR"/detect/values/*-XDPI_type/value

# Base size per known width, falling back to roughly 1% of the width
case $WIDTH in
    1920) BASE_F=19 ;;
    1366|1368) BASE_F=14 ;;
    1280)      BASE_F=13 ;;
    1024)      BASE_F=10 ;;
    800)       BASE_F=9  ;;
    640)       BASE_F=6  ;;
    *)         BASE_F=$(echo "scale=0; ($WIDTH * 0.01)/1" | bc -l) ;;
esac

RAW_SIZE=$(echo "scale=2; $BASE_F * (96 / $DPI)" | bc -l)

# --- safety margin ---
FONT_SIZE=$(echo "$RAW_SIZE - 1" | bc -l)

# Rounding
FONT_INT=$(printf "%.0f" "$FONT_SIZE")

# Minimal validation
if [ "$FONT_INT" -lt 1 ]; then
    FONT_INT=1
fi

echo "----------------------------------------"
echo "Resolution   : ${WIDTH}px"
echo "DPI          : ${DPI}"
echo "Base         : ${BASE_F}"
echo "Raw          : ${RAW_SIZE}"
echo "With margin  : ${FONT_SIZE}"
echo "----------------------------------------"
echo "FINAL SIZE   : $FONT_INT"
echo "FONT_SIZE=\"$FONT_INT\"" > ./value
