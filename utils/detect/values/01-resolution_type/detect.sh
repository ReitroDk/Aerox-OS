#!/usr/bin/env bash

#this try to get your resolution using xorg (and yes I know that dosent work and then it uses fallback, but in the future this will be used in case you change your resolution) well it gets your resolution with framebuffer/fbset

set -euo pipefail



OUT="./value"
RESOLUTION="unknown"

have_cmd() { command -v "$1" >/dev/null 2>&1; }

# First try to pick the resolution using xrandr
if [[ -n "${DISPLAY:-}" ]] && have_cmd xrandr; then
    RESOLUTION="$(xrandr --current \
        | awk '/\*/ {print $1; exit}')"
fi

# - Fallback try use xdpyinfo instead of xrandr
if [[ "$RESOLUTION" == "unknown" ]] && [[ -n "${DISPLAY:-}" ]] && have_cmd xdpyinfo; then
    RESOLUTION="$(xdpyinfo \
        | awk '/dimensions:/ {print $2; exit}')"
fi

# 3) -- Fallback: framebuffer
if [[ "$RESOLUTION" == "unknown" ]] && [[ -f /sys/class/graphics/fb0/virtual_size ]]; then
    read -r W H < <(tr ',' ' ' </sys/class/graphics/fb0/virtual_size)
    RESOLUTION="${W}x${H}"
fi

# 4) --- Fallback: fbset
if [[ "$RESOLUTION" == "unknown" ]] && have_cmd fbset; then
    RESOLUTION="$(fbset -s | awk '/geometry/ {print $2 "x" $3; exit}')"
fi

# if everything fail 
if [[ "$RESOLUTION" == "unknown" ]]; then
    echo "Can't detect resolution" >&2
fi

echo "RESOLUTION=\"$RESOLUTION\"" > "$OUT"

