#!/bin/bash

# this use the size and your resolution to calculate your PPI 

source $UTILS_DIR/detect/values/*-resolution_type/value
source $UTILS_DIR/detect/values/*-screen_type/value


IFS='x' read -r PX_W PX_H <<< "$RESOLUTION"

IN_W=$(awk "BEGIN {print $SCREEN_MM_W / 25.4}")
IN_H=$(awk "BEGIN {print $SCREEN_MM_H / 25.4}")

PPI_X=$(awk "BEGIN {print $PX_W / $IN_W}")
PPI_Y=$(awk "BEGIN {print $PX_H / $IN_H}")
PPI=$(awk "BEGIN {print ($PPI_X + $PPI_Y) / 2}")

printf "# generated with calc-ppi.sh\nPPI=%.2f\n" "$PPI" > value

