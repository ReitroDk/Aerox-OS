#!/bin/bash
# Geometry + Layout Helpers
# MUST be sourced

set -euo pipefail

################################
# 1) RESOLUTION/SCALE SETUP    #
################################

source $UTILS_DIR/detect/values/*-resolution_type/value

SW=${RESOLUTION%x*}
SH=${RESOLUTION#*x}

# BASE DEFINITION (original layout drawn at 1366x768)
BASE_W=1366
BASE_H=768

# Compute the scale factor in floating point via awk.
# This replaces reading an external file, so the maths always lines up.
# (see utils/detect/values/note: 06-scale_type is unused because of this)
SCALE_X=$(awk "BEGIN {print $SW / $BASE_W}")
SCALE_Y=$(awk "BEGIN {print $SH / $BASE_H}")

# NOTE: each axis is scaled by its own factor, on purpose. The layout
# was drawn for 16:9 and that is what it is tuned for.
#
# On screens that are not 16:9, SCALE_X and SCALE_Y diverge and the
# floating windows stretch along one axis (16:10 is ~11% taller than
# designed, 4:3 ~33%). It is cosmetic up to a point, but on ultrawide
# (21:9) the sysstatus panel actually loses rows. See "Known issues" in
# the README for the one-line change that trades this for a different
# trade-off.

################################
# 2) SCALE HELPERS             #
################################

scale_w () {
    # Round to the nearest integer
    awk "BEGIN {printf \"%.0f\", $1 * $SCALE_X}"
}

scale_h () {
    # Round to the nearest integer
    awk "BEGIN {printf \"%.0f\", $1 * $SCALE_Y}"
}

################################
# 3) CLAMP & RECT HELPERS      #
################################

# Clamp a value to a maximum
clamp_val () {
    local v=$1 max=$2
    if [ "$v" -gt "$max" ]; then
        echo "$max"
    elif [ "$v" -lt 0 ]; then
        echo "0"
    else
        echo "$v"
    fi
}

clamp_rect () {
    local w_in=$1 h_in=$2 x_in=$3 y_in=$4

    # 1. Scale the base values to the current resolution
    local w=$(scale_w "$w_in")
    local h=$(scale_h "$h_in")
    local x=$(scale_w "$x_in")
    local y=$(scale_h "$y_in")

    # 2. SAFETY CLAMP (crucial at 960x540)
    # Make sure width/height are never larger than the screen itself.
    if [ "$w" -gt "$SW" ]; then w=$SW; fi
    if [ "$h" -gt "$SH" ]; then h=$SH; fi

    # 3. POSITION CLAMP
    # If (x + width) > screen width, push x back.
    local max_x=$((SW - w))
    local max_y=$((SH - h))

    x=$(clamp_val "$x" "$max_x")
    y=$(clamp_val "$y" "$max_y")

    # Return X11 geometry format
    echo "${w}x${h}+${x}+${y}"
}

################################
# 4) BASE LAYOUT (1366x768)    #
################################

# Scaled global settings
BORDER=$(scale_w 2)
# On very small resolutions, keep a minimum gap
GAP=$(scale_w 10)
if [ "$GAP" -lt 2 ]; then GAP=2; fi

SPLIT_RATIO=0.5

# --- RECTANGLE DEFINITIONS (based on the 1366x768 layout) ---
# clamp_rect takes the base values and scales them internally

# Desktop 10
STATUS_RECT=$(clamp_rect 746 350 602 40)
NFECH_RECT=$(clamp_rect  681 337 14  410)
MPV1_RECT=$(clamp_rect   604 124 729 587)
MPV2_RECT=$(clamp_rect   604 124 729 443)
TERM10_RECT=$(clamp_rect 532 337 32  46)

# Desktop 9
NVIM_RECT=$(clamp_rect   933 674 30  62)
RANGER_RECT=$(clamp_rect 365 312 983 75)
PIPES_RECT=$(clamp_rect  365 70  983 615)
MP3_RECT=$(clamp_rect    365 205 983 398)

