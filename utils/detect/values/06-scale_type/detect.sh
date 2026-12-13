#!/usr/bin/env bash

# Computes SCALE_X and SCALE_Y relative to the base layout and writes
# them to ./value.
#
# KNOWN ISSUE: nothing reads this file. bsp_calc.sh and dunst_calc.sh each
# recompute the same two numbers themselves, so the 1366x768 base is
# currently repeated in three places. bsp_calc.sh.bak shows this detector
# used to be sourced as "05-scale_type/value" -- the wrong numeric prefix,
# the directory is 06 -- which is presumably why it was abandoned.
# Worth unifying: see utils/detect/values/note.

set -euo pipefail

#############################
# BASE CONFIG
#############################

BASE_W=1366
BASE_H=768
OUT_FILE="value"

#############################
# SOURCE RESOLUTION
#############################

. "$UTILS_DIR"/detect/values/*-resolution_type/value

#############################
# PARSE RESOLUTION
#############################

SW=${RESOLUTION%x*}
SH=${RESOLUTION#*x}

#############################
# CALC
#############################

SCALE_X=$(awk "BEGIN { printf \"%.6f\", $SW / $BASE_W }")
SCALE_Y=$(awk "BEGIN { printf \"%.6f\", $SH / $BASE_H }")

#############################
# SAVE
#############################

cat > "$OUT_FILE" <<EOF
SCALE_X=$SCALE_X
SCALE_Y=$SCALE_Y
EOF
