#!/bin/bash

# Source resolution

source $UTILS_DIR/detect/values/*-resolution_type/value

WIDTH=${RESOLUTION%x*}

# Source DPI

source $UTILS_DIR/detect/values/*-XDPI_type/value

# Calculeta using Base fonte 
case $WIDTH in
    1920) BASE_F=19 ;;
    1366|1368) BASE_F=14 ;;
    1280)      BASE_F=13 ;;
    1024)      BASE_F=10 ;;
    800)       BASE_F=9  ;;
    640)       BASE_F=6  ;;
    *)         # Calc
               BASE_F=$(echo "scale=0; ($WIDTH * 0.01)/1" | bc -l) ;;
esac

RAW_SIZE=$(echo "scale=2; $BASE_F * (96 / $DPI)" | bc -l)

# --- safety margin ---
FONT_SIZE=$(echo "$RAW_SIZE - 1" | bc -l)

# Rouding
FONT_INT=$(printf "%.0f" "$FONT_SIZE")

# Minimal validation
if [ "$FONT_INT" -lt 1 ]; then 
    FONT_INT=1
fi

echo "----------------------------------------"
echo "Resolution : ${WIDTH}px"
echo "DPI        : ${DPI}"
echo "Base (DPI)       : ${BASE_F}"
echo "Calc (Raw)     : ${RAW_SIZE}"
echo "with margin (-1)     : ${FONT_SIZE}"
echo "----------------------------------------"
echo "TAMANHO FINAL (INT) : $FONT_INT"
echo "FONT_SIZE=\"$FONT_INT\"" > ./value

