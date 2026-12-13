#!/bin/bash
set -euo pipefail

source "./sub_scripts/sources/dunst/dunst_calc.sh"

# o diretorio de saida pode nao existir num clone limpo do git
# (git nao versiona diretorio vazio)
mkdir -p "./arquiv/temp_conf/dunst"

cat <<EOF > ./arquiv/temp_conf/dunst/dunstrc
[global]
font = ${DUNST_FONT}

# se quiser largura “flexível” até um máximo:
# width = (0, ${DUNST_WIDTH})
# se quiser largura fixa:
width = ${DUNST_WIDTH}

# equivalente ao “height antigo” (altura máxima):
height = (0, ${DUNST_HEIGHT})

origin = top-right
offset = (${DUNST_OFFSET_X}, ${DUNST_OFFSET_Y})

notification_limit = 5
indicate_hidden = yes

frame_color = "#285577"
separator_color = frame
background = "#1e1e2edd"
foreground = "#ffffff"
frame_width = ${DUNST_FRAME_WIDTH}
corner_radius = ${DUNST_CORNER_RADIUS}
timeout = 8

[urgency_low]
background = "#1e1e2edd"
foreground = "#ffffff"
frame_color = "#285577"
timeout = 8

[urgency_normal]
background = "#1e1e2edd"
foreground = "#ffffff"
frame_color = "#285577"
timeout = 8

[urgency_critical]
background = "#1e1e2edd"
foreground = "#ffffff"
frame_color = "#285577"
timeout = 8
# NÃO coloque "font" aqui (dunst reclama). :contentReference[oaicite:3]{index=3}
EOF

chmod +x ./arquiv/temp_conf/dunst/dunstrc

