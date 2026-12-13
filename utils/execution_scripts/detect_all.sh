#!/bin/bash

# What this do? this goes into the ../detect/values folder andexecute every "detect.sh" 

# This is a very simple script (and I know that i have the Utils_dir but I use Values_dir here, I going to correct this in the future)

set -e

BASE_DIR="$(cd "$(dirname "$0")" && pwd)"
VALUES_DIR="$BASE_DIR/../detect/values"

for dir in "$VALUES_DIR"/*; do
    [ -d "$dir" ] || continue

    DETECT_SCRIPT="$dir/detect.sh"

    if [ -x "$DETECT_SCRIPT" ]; then
        echo "[detect] $(basename "$dir")"
        (
            cd "$dir"
            ./detect.sh
        )
    fi
done

