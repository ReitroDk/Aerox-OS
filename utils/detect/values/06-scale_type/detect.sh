#!/bin/bash

# Calculate SCALE_X and SCALE_Y using your RESOLUTION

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

source $UTILS_DIR/detect/values/*-resolution_type/value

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


