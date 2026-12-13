#!/usr/bin/env bash

# Walks ../detect/values and runs each subdirectory's "detect.sh".
#
# Order matters and comes from the numeric prefix on the directories
# (the glob is alphabetical): 01-resolution and 04-screen feed 05-PPI,
# which feeds 07-XDPI, which feeds 08-font.

set -euo pipefail

BASE_DIR="$(cd "$(dirname "$0")" && pwd)"
VALUES_DIR="$BASE_DIR/../detect/values"

# Detectors 05 through 08 source "$UTILS_DIR/...". That variable only
# existed because main.sh exported it, so running this script on its own
# to test broke the last four. It now sets it itself. The original
# comment here already acknowledged the problem: "I know that i have the
# Utils_dir but I use Values_dir here".
export UTILS_DIR="${UTILS_DIR:-$(cd "$BASE_DIR/.." && pwd)}"

failures=0

for dir in "$VALUES_DIR"/*; do
    [ -d "$dir" ] || continue

    DETECT_SCRIPT="$dir/detect.sh"
    name="$(basename "$dir")"

    [ -f "$DETECT_SCRIPT" ] || continue

    # A detect.sh without the execute bit used to be skipped in silence,
    # leaving a stale "value" behind -- easy to lose hours debugging.
    # Now we fix it and say so.
    if [ ! -x "$DETECT_SCRIPT" ]; then
        echo "[detect] $name: not executable, fixing" >&2
        chmod +x "$DETECT_SCRIPT"
    fi

    echo "[detect] $name"
    if ! ( cd "$dir" && ./detect.sh ); then
        echo "[detect] $name FAILED" >&2
        failures=$((failures + 1))
    fi
done

if [ "$failures" -gt 0 ]; then
    echo "[detect] $failures detector(s) failed." >&2
    exit 1
fi
