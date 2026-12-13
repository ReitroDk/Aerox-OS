#!/bin/bash

# WARNING: this file is SOURCED by brightness.sh, which is itself sourced
# by 03-polybar_gC.sh. An "exit" here would end the whole generator -- and
# with status 0, so main.sh would log success while config.ini was left
# without modules-left/right and without a single [module/*] section.
# That is why everything below lives inside an "if" instead of exit/return.

OUT_DIR="./arquiv/temp_conf/polybar/scripts"
BL_PATH="/sys/class/backlight"
BL_NAME="$(ls "$BL_PATH" 2>/dev/null | head -n1)"

if [ -z "$BL_NAME" ]; then
  echo "  warning: BRIGHTNESS_METHOD=sysfs but $BL_PATH is empty;" >&2
  echo "           polybar brightness scripts will not be generated." >&2
else

mkdir -p "$OUT_DIR"
FILE="$BL_PATH/$BL_NAME/actual_brightness"

# brightness-down.sh
cat > "${OUT_DIR}/brightness-down.sh" <<EOF
#!/bin/bash

get_percent() {
  current=\$(brightnessctl get)
  max=\$(brightnessctl max)
  awk "BEGIN {printf \\"%d\\", \$current * 100 / \$max}"
}

percent=\$(get_percent)

if [ "\$percent" -le 5 ]; then
  exit 0
fi

brightnessctl set 5%-

sleep 0.05
percent=\$(get_percent)

if [ "\$percent" -lt 5 ]; then
  brightnessctl set 5%
fi
EOF

# brightness.sh (watcher)
cat > "${OUT_DIR}/brightness.sh" <<EOF
#!/bin/bash

FILE="$FILE"

get_brightness() {
  brightnessctl | awk '/Current/ {gsub(/[()%]/, "", \$4); print \$4 "%"}'
}

get_brightness

inotifywait -m -e modify "\$FILE" 2>/dev/null | while read -r; do
  get_brightness
done
EOF

# brightness-up.sh
cat > "${OUT_DIR}/brightness-up.sh" <<EOF
#!/bin/bash
brightnessctl set 5%+
EOF

chmod +x \
  "${OUT_DIR}/brightness.sh" \
  "${OUT_DIR}/brightness-up.sh" \
  "${OUT_DIR}/brightness-down.sh"

# tell brightness.sh that [module/brightness] may be declared
BRIGHTNESS_SCRIPTS_OK=1

fi

