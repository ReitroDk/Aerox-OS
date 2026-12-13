#!/usr/bin/env bash

# Detects the screen resolution and writes RESOLUTION="WIDTHxHEIGHT" to ./value.
#
# Order of attempts: xrandr -> xdpyinfo -> framebuffer -> fbset.
# In practice the installer runs on a TTY (no DISPLAY), so the framebuffer
# is what answers; the first two exist for when this script is re-run from
# inside a graphical session.
#
# Every attempt goes through accept(), which only takes something shaped
# like NNNxNN. Previously the assignment was direct:
#
#     RESOLUTION="$(xrandr --current | awk '/\*/ {print $1; exit}')"
#
# If xrandr ran but the awk matched nothing, RESOLUTION became "" instead
# of staying "unknown" -- and since the fallbacks tested == "unknown",
# all of them were skipped and the file was written as RESOLUTION="".
# From there every consumer built an awk expression with a missing
# operand ("BEGIN {print  / 1366}"), taking out PPI, scale, DPI, font
# size, the bspwm rectangles and dunst's geometry in one go.

set -euo pipefail

OUT="./value"
RESOLUTION=""

have_cmd() { command -v "$1" >/dev/null 2>&1; }

# Only accept a reading that actually looks like a resolution.
accept() {
    local candidate="${1:-}"
    [[ "$candidate" =~ ^[0-9]{3,5}x[0-9]{3,5}$ ]] || return 1
    RESOLUTION="$candidate"
}

# 1) xrandr: active mode of the primary monitor (marked with *)
if [[ -z "$RESOLUTION" ]] && [[ -n "${DISPLAY:-}" ]] && have_cmd xrandr; then
    accept "$(xrandr --current 2>/dev/null \
        | awk '/ connected primary / {p=1} p && /\*/ {print $1; exit}')" || true
    # with no monitor flagged primary, take the first active mode
    [[ -z "$RESOLUTION" ]] && accept "$(xrandr --current 2>/dev/null \
        | awk '/\*/ {print $1; exit}')" || true
fi

# 2) xdpyinfo: "dimensions: 1366x768 pixels (...)"
if [[ -z "$RESOLUTION" ]] && [[ -n "${DISPLAY:-}" ]] && have_cmd xdpyinfo; then
    accept "$(xdpyinfo 2>/dev/null | awk '/dimensions:/ {print $2; exit}')" || true
fi

# 3) framebuffer: "1366,768"
if [[ -z "$RESOLUTION" ]] && [[ -f /sys/class/graphics/fb0/virtual_size ]]; then
    read -r W H < <(tr ',' ' ' </sys/class/graphics/fb0/virtual_size)
    accept "${W}x${H}" || true
fi

# 4) fbset: "geometry 1366 768 ..."
if [[ -z "$RESOLUTION" ]] && have_cmd fbset; then
    accept "$(fbset -s 2>/dev/null | awk '/geometry/ {print $2 "x" $3; exit}')" || true
fi

# Without a resolution there is nothing to compute: better to stop here
# with a clear message than to silently emit ten broken configs.
if [[ -z "$RESOLUTION" ]]; then
    cat >&2 <<'ERR'
ERROR: could not detect the screen resolution.
       Tried: xrandr, xdpyinfo, /sys/class/graphics/fb0/virtual_size, fbset.
       Set it by hand in utils/detect/values/01-resolution_type/value, e.g.:
           RESOLUTION="1920x1080"
       then run the installer again.
ERR
    exit 1
fi

echo "RESOLUTION=\"$RESOLUTION\"" > "$OUT"
echo "  detected resolution: $RESOLUTION"
