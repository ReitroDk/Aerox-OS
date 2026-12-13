#!/usr/bin/env bash

# Finds the PHYSICAL screen size (in millimetres) and writes to ./value:
#     SCREEN_MM_W, SCREEN_MM_H, ERRO
#
# 05-PPI_type consumes this, dividing the resolution by the physical
# size. For that to mean anything, both have to describe the SAME
# monitor -- which is why this script matches the EDID against the
# already-detected RESOLUTION instead of taking the first connected
# connector it finds.
#
# On a two-head machine (e.g. DisplayPort 2560x1440 + HDMI 1600x900),
# taking the first in the list was down to glob ordering luck: pairing
# 2560x1440 with the HDMI's 432mm gives PPI 150 instead of 109.
#
# ERRO=1 does not abort the install: 05-PPI_type falls back to a default.

set -uo pipefail

OUT_FILE="./value"
: > "$OUT_FILE"

# Resolution already found by 01-resolution_type (may be absent if this
# script is run on its own).
RES_FILE="${UTILS_DIR:-../../..}/detect/values/01-resolution_type/value"
RESOLUTION=""
[ -f "$RES_FILE" ] && . "$RES_FILE"

# Reads EDID bytes 21/22 (size in cm) and, when available, refines with
# the Detailed Timing Descriptor (bytes 66-68, in mm).
read_edid() {
    local edid_path="$1"
    local hex_cm w_cm h_cm width_mm height_mm hex_dtd b66 b67 b68 w_dtd h_dtd diff_w

    hex_cm=$(od -An -j 21 -N 2 -t x1 "$edid_path" 2>/dev/null | tr -d '[:space:]')
    [ ${#hex_cm} -eq 4 ] || return 1

    w_cm=$((16#${hex_cm:0:2}))
    h_cm=$((16#${hex_cm:2:2}))

    # Validate BOTH dimensions. Only the width used to be checked, so an
    # EDID reporting zero height (happens on TVs and projectors) passed
    # through and became a division by zero in the PPI calculation.
    [ "$w_cm" -gt 10 ] && [ "$w_cm" -lt 250 ] || return 1
    [ "$h_cm" -gt  5 ] && [ "$h_cm" -lt 250 ] || return 1

    width_mm=$((w_cm * 10))
    height_mm=$((h_cm * 10))

    # The DTD carries the size in mm, finer than the rounded centimetres.
    hex_dtd=$(od -An -j 66 -N 3 -t x1 "$edid_path" 2>/dev/null | tr -d '[:space:]')
    if [ ${#hex_dtd} -eq 6 ]; then
        b66=$((16#${hex_dtd:0:2}))
        b67=$((16#${hex_dtd:2:2}))
        b68=$((16#${hex_dtd:4:2}))
        w_dtd=$(( ((b68 & 0xF0) << 4) | b66 ))
        h_dtd=$(( ((b68 & 0x0F) << 8) | b67 ))
        diff_w=$(( w_dtd - width_mm ))
        if [ "${diff_w#-}" -le 15 ] && [ "$w_dtd" -gt 0 ] && [ "$h_dtd" -gt 0 ]; then
            width_mm=$w_dtd
            height_mm=$h_dtd
        fi
    fi

    SCREEN_MM_W=$width_mm
    SCREEN_MM_H=$height_mm
    return 0
}

save() {
    cat >> "$OUT_FILE" <<EOF
SCREEN_MM_W=$SCREEN_MM_W
SCREEN_MM_H=$SCREEN_MM_H
ERRO=0
EOF
    echo "  physical screen: ${SCREEN_MM_W}mm x ${SCREEN_MM_H}mm  (${1})"
    exit 0
}

# --- 1st pass: the connector whose native mode matches RESOLUTION ---
if [ -n "$RESOLUTION" ]; then
    for edid_path in /sys/class/drm/*/edid; do
        [ -f "$edid_path" ] || continue
        dir="$(dirname "$edid_path")"
        [ "$(cat "$dir/status" 2>/dev/null)" = "connected" ] || continue
        [ "$(head -n1 "$dir/modes" 2>/dev/null)" = "$RESOLUTION" ] || continue
        read_edid "$edid_path" && save "EDID of $(basename "$dir"), mode $RESOLUTION"
    done
fi

# --- 2nd pass: any connected connector ---
for edid_path in /sys/class/drm/*/edid; do
    [ -f "$edid_path" ] || continue
    dir="$(dirname "$edid_path")"
    [ "$(cat "$dir/status" 2>/dev/null)" = "connected" ] || continue
    read_edid "$edid_path" && save "EDID of $(basename "$dir")"
done

# --- 3rd pass: xrandr, if a graphical session is already running ---
# (the old version spawned "Xorg :99" here, with a 2s sleep race and a
#  trap that fired before X_PID was assigned; far too fragile for an
#  installer on a TTY, so we only use an X server that already exists)
if [ -n "${DISPLAY:-}" ] && command -v xrandr >/dev/null 2>&1; then
    LINE=$(xrandr --query 2>/dev/null | grep ' connected' \
           | grep -Eo '[0-9]+mm x [0-9]+mm' | head -n1)
    if [ -n "$LINE" ]; then
        SCREEN_MM_W=$(echo "$LINE" | grep -oE '^[0-9]+')
        SCREEN_MM_H=$(echo "$LINE" | grep -oE '[0-9]+mm$' | grep -oE '[0-9]+')
        if [ "${SCREEN_MM_W:-0}" -gt 0 ] && [ "${SCREEN_MM_H:-0}" -gt 0 ]; then
            save "xrandr"
        fi
    fi
fi

echo "ERRO=1" >> "$OUT_FILE"
echo "  warning: physical screen size unknown; PPI will use a default." >&2
exit 0
