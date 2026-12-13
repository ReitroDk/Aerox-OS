#!/usr/bin/env bash
# dunst_calc.sh - Geometry helpers for dunstrc
# MUST be sourced (like your bsp_calc.sh)

set -euo pipefail

################################
# 1) RESOLUTION/SCALE SETUP    #
################################

# Expects RESOLUTION like "1920x1080" from your value file.
source "$UTILS_DIR/detect/values/"*-resolution_type/value

SW=${RESOLUTION%x*}
SH=${RESOLUTION#*x}

# Base layout designed at 1366x768
BASE_W=1366
BASE_H=768

SCALE_X=$(awk "BEGIN {print $SW / $BASE_W}")
SCALE_Y=$(awk "BEGIN {print $SH / $BASE_H}")

# Use single scale for UI geometry: min(SCALE_X, SCALE_Y)
SCALE_UI=$(awk -v ax="$SCALE_X" -v ay="$SCALE_Y" 'BEGIN{print (ax<ay)?ax:ay}')

################################
# 2) HELPERS                   #
################################

scale_ui() { awk -v v="$1" -v s="$SCALE_UI" 'BEGIN{printf "%.0f", v*s}'; }

clamp_int() {
  local v="$1" min="$2" max="$3"
  if [ "$v" -lt "$min" ]; then echo "$min"
  elif [ "$v" -gt "$max" ]; then echo "$max"
  else echo "$v"
  fi
}

################################
# 3) BASE DUNST VALUES         #
################################

# Base config (1366x768)
BASE_WIDTH=300
BASE_HEIGHT=300
BASE_OFFSET_Y=500
BASE_FRAME=2
BASE_RADIUS=8
BASE_GAP=10

# Font (DO NOT SCALE HERE; let Xft.dpi/Pango handle DPI if applicable)
BASE_FONT_FAMILY="JetBrainsMono Nerd Font"
BASE_FONT_SIZE=13

################################
# 4) COMPUTE SCALED VALUES     #
################################

# Width/Height
DUNST_WIDTH=$(scale_ui "$BASE_WIDTH")
DUNST_HEIGHT=$(scale_ui "$BASE_HEIGHT")

# Safety clamps
DUNST_WIDTH=$(clamp_int "$DUNST_WIDTH" 220 560)
DUNST_HEIGHT=$(clamp_int "$DUNST_HEIGHT" 180 700)

# Frame/radius
DUNST_FRAME_WIDTH=$(scale_ui "$BASE_FRAME")
DUNST_FRAME_WIDTH=$(clamp_int "$DUNST_FRAME_WIDTH" 1 6)

DUNST_CORNER_RADIUS=$(scale_ui "$BASE_RADIUS")
DUNST_CORNER_RADIUS=$(clamp_int "$DUNST_CORNER_RADIUS" 0 18)

# Font (fixed size; relies on DPI elsewhere if present)
DUNST_FONT="${BASE_FONT_FAMILY} ${BASE_FONT_SIZE}"

# Offset X aligned with window GAP (bspwm-like)
DUNST_OFFSET_X=$(scale_ui "$BASE_GAP")
if [ "$DUNST_OFFSET_X" -lt 2 ]; then DUNST_OFFSET_X=2; fi

# Offset Y stays free (vertical stack)
DUNST_OFFSET_Y=$(scale_ui "$BASE_OFFSET_Y")

# Clamp offsets so the stack stays on-screen (origin=top-right)
max_off_x=$(( SW - DUNST_WIDTH ))
max_off_y=$(( SH - DUNST_HEIGHT ))
if [ "$max_off_x" -lt 0 ]; then max_off_x=0; fi
if [ "$max_off_y" -lt 0 ]; then max_off_y=0; fi

DUNST_OFFSET_X=$(clamp_int "$DUNST_OFFSET_X" 0 "$max_off_x")
DUNST_OFFSET_Y=$(clamp_int "$DUNST_OFFSET_Y" 0 "$max_off_y")

DUNST_OFFSET="${DUNST_OFFSET_X}x${DUNST_OFFSET_Y}"

