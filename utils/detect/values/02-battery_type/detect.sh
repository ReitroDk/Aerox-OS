#!/usr/bin/env bash

# Detects batteries and the AC adapter, writing to ./value:
#     BATTERY_TYPE, BATTERY_COUNT, BATTERY_NAMES, ADAPTER_NAME
#
# BATTERY_NAMES holds the FIRST battery (that is what polybar and
# sysstatus consume); BATTERY_COUNT now reflects how many actually exist
# instead of being hardcoded to 1 -- the project's own `note` asked for
# this ("adicionar caso de 2 baterias").

set -uo pipefail

OUT="./value"
PS="/sys/class/power_supply"

BATTERY_TYPE="none"
BATTERY_COUNT="0"
BATTERY_NAMES=""
ADAPTER_NAME=""

################################
# 1. Batteries
################################
# Walk the directory instead of parsing `ls` output, and confirm with the
# sysfs "type" field rather than trusting the name prefix.
batteries=()
for dir in "$PS"/*; do
    [ -d "$dir" ] || continue
    [ -r "$dir/type" ] || continue
    [ "$(cat "$dir/type" 2>/dev/null)" = "Battery" ] || continue
    batteries+=("$(basename "$dir")")
done

if [ "${#batteries[@]}" -gt 0 ]; then
    BATTERY_COUNT="${#batteries[@]}"
    BATTERY_NAMES="${batteries[0]}"
    if [ "${#batteries[@]}" -eq 1 ]; then
        BATTERY_TYPE="single"
    else
        BATTERY_TYPE="multiple"
        echo "  warning: found ${#batteries[@]} batteries (${batteries[*]});" >&2
        echo "           polybar and sysstatus will only show ${batteries[0]}." >&2
    fi
fi

################################
# 2. AC adapter
################################
# Also by the "type" field. The previous regex was '^(AC|ADP|Mains)',
# which misses names like ACAD (common on Lenovo/HP) and relied on
# parsing `ls`.
for dir in "$PS"/*; do
    [ -d "$dir" ] || continue
    [ -r "$dir/type" ] || continue
    [ "$(cat "$dir/type" 2>/dev/null)" = "Mains" ] || continue
    ADAPTER_NAME="$(basename "$dir")"
    break
done

################################
# 3. Save
################################
cat > "$OUT" <<EOF
BATTERY_TYPE="$BATTERY_TYPE"
BATTERY_COUNT="$BATTERY_COUNT"
BATTERY_NAMES="$BATTERY_NAMES"
ADAPTER_NAME="$ADAPTER_NAME"
EOF

echo "  battery: $BATTERY_TYPE (${BATTERY_COUNT})  adapter: ${ADAPTER_NAME:-none}"
