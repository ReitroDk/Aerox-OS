#!/bin/bash

# ATENCAO: este arquivo e' SOURCEADO por brightness.sh, que por sua vez e'
# sourceado por 03-polybar_gC.sh. Um "exit" aqui encerraria o gerador
# inteiro -- e com status 0, entao o main.sh registraria sucesso enquanto
# o config.ini ficaria sem modules-left/right e sem nenhum [module/*].
# Por isso tudo abaixo vive dentro de um "if" em vez de usar exit/return.

OUT_DIR="./arquiv/temp_conf/polybar/scripts"
BL_PATH="/sys/class/backlight"
BL_NAME="$(ls "$BL_PATH" 2>/dev/null | head -n1)"

if [ -z "$BL_NAME" ]; then
  echo "  aviso: BRIGHTNESS_METHOD=sysfs mas $BL_PATH esta vazio;" >&2
  echo "         os scripts de brilho do polybar nao serao gerados." >&2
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

# sinaliza para brightness.sh que o [module/brightness] pode ser declarado
BRIGHTNESS_SCRIPTS_OK=1

fi

