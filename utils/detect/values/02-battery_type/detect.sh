#!/bin/bash

# This will get your baterry and if  you dont have one (laptop) it leaves BATTERY_TYPE="none"

OUT="./value"

# Defaults
BATTERY_TYPE="none"
BATTERY_COUNT="0"
BATTERY_NAMES=""
ADAPTER_NAME=""

################################
# 1. Detect Baterry 
################################
# Try found BAT*
if ls /sys/class/power_supply/BAT* 1> /dev/null 2>&1; then
    # Get the directory to the first baterry (ignore others baterries if there is others)
    FIRST_BAT_PATH=$(ls -d /sys/class/power_supply/BAT* | head -n 1)
    
    # Extract the name (ex: BAT0)
    BATTERY_NAMES=$(basename "$FIRST_BAT_PATH")
    
    # Adapts the variables
    BATTERY_TYPE="single"
    BATTERY_COUNT="1"
fi

################################
# 2. Detect Adapter AC 
################################
# Search for names: AC, AD or Mains
ADAPTER_MATCH=$(ls /sys/class/power_supply/ | grep -E '^(AC|ADP|Mains)' | head -n 1)

if [ -n "$ADAPTER_MATCH" ]; then
    ADAPTER_NAME="$ADAPTER_MATCH"
fi

################################
# 3. Save variables 
################################
cat > "$OUT" <<EOF
BATTERY_TYPE="$BATTERY_TYPE"
BATTERY_COUNT="$BATTERY_COUNT"
BATTERY_NAMES="$BATTERY_NAMES"
ADAPTER_NAME="$ADAPTER_NAME"
EOF
