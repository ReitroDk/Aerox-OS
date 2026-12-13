#!/bin/bash
set -euo pipefail

source "./sub_scripts/sources/dunst/dunst_calc.sh"

# the output directory may not exist in a clean git clone
# (git does not track empty directories)
mkdir -p "./arquiv/temp_conf/dunst"

cat <<EOF > ./arquiv/temp_conf/dunst/dunstrc
[global]
font = ${DUNST_FONT}

# for a flexible width up to a maximum:
# width = (0, ${DUNST_WIDTH})
# for a fixed width:
width = ${DUNST_WIDTH}

# equivalent to the old "height" (maximum height):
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
# Do NOT put "font" here: dunst only accepts "font" in [global].
EOF


