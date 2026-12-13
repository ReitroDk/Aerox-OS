#!/bin/bash

# this get the size of your screen 

OUT_FILE="./value"
: > "$OUT_FILE"

# ==============================================================================
# First try: USE EDID 
# ==============================================================================

for edid_path in /sys/class/drm/*/edid; do
    [ -f "$edid_path" ] || continue

    # Verify if there is a conection
    status_path="$(dirname "$edid_path")/status"
    [ -f "$status_path" ] && [ "$(cat "$status_path")" != "connected" ] && continue

    # Read bytes 21 and 22
    hex_cm=$(od -An -j 21 -N 2 -t x1 "$edid_path" 2>/dev/null | tr -d '[:space:]')
    
    if [ ${#hex_cm} -eq 4 ]; then
        w_cm=$((16#${hex_cm:0:2}))
        h_cm=$((16#${hex_cm:2:2}))
        
        # Validation
        if [ "$w_cm" -gt 10 ] && [ "$w_cm" -lt 250 ]; then
            width_mm=$((w_cm * 10))
            height_mm=$((h_cm * 10))
            
            # Try a more actuare with DTD (Bytes 66-68)
            hex_dtd=$(od -An -j 66 -N 3 -t x1 "$edid_path" 2>/dev/null | tr -d '[:space:]')
            if [ ${#hex_dtd} -eq 6 ]; then
                b66=$((16#${hex_dtd:0:2}))
                b67=$((16#${hex_dtd:2:2}))
                b68=$((16#${hex_dtd:4:2}))
                
                w_dtd=$(( ((b68 & 0xF0) << 4) | b66 ))
                h_dtd=$(( ((b68 & 0x0F) << 8) | b67 ))
                
                # test (<15mm), if yes trust DTD
                diff_w=$(( w_dtd - width_mm ))
                [ ${diff_w#-} -le 15 ] && width_mm=$w_dtd && height_mm=$h_dtd
            fi

            # Save
            cat >> "$OUT_FILE" <<EOF
SCREEN_MM_W=$width_mm
SCREEN_MM_H=$height_mm
ERRO=0
EOF
            exit 0
        fi
    fi
done

# ==============================================================================
# second try: FALLBACK WITH XORG/XRANDR
# ==============================================================================

cleanup() {
    [ -n "$X_PID" ] && kill "$X_PID" 2>/dev/null || true
}
trap cleanup EXIT

Xorg :99 -nolisten tcp -noreset >/dev/null 2>&1 &
X_PID=$!

sleep 2
export DISPLAY=:99

command -v xrandr >/dev/null 2>&1 || {
    echo "ERRO=1" >> "$OUT_FILE"
    exit 1
}

LINE=$(xrandr --query | grep ' connected ' | grep -Eo '[0-9]+mm x [0-9]+mm' | head -n1)

if [ -z "$LINE" ]; then
    echo "ERRO=1" >> "$OUT_FILE"
    exit 1
fi

SCREEN_MM_W=${LINE%%mm*}
SCREEN_MM_W=${SCREEN_MM_W##* }

SCREEN_MM_H=${LINE##*x }
SCREEN_MM_H=${SCREEN_MM_H%%mm}

if [ -z "$SCREEN_MM_W" ] || [ -z "$SCREEN_MM_H" ] || [ "$SCREEN_MM_H" -eq 0 ]; then
    echo "ERRO=1" >> "$OUT_FILE"
    exit 1
fi

cat >> "$OUT_FILE" <<EOF
SCREEN_MM_W=$SCREEN_MM_W
SCREEN_MM_H=$SCREEN_MM_H
ERRO=0
EOF

exit 0
