#!/bin/bash
set -euo pipefail

source "./sub_scripts/sources/dunst/dunst_calc.sh"

# the output directory may not exist in a clean git clone
# (git does not track empty directories)
mkdir -p "./arquiv/temp_conf/dunst"

cat <<EOF > ./arquiv/temp_conf/dunst/dunstrc
[global]
# scale = 1 disables dunst's own HiDPI scaling. REQUIRED here, because
# dunst_calc.sh has already scaled every number below for the detected
# resolution -- leaving dunst to scale again multiplies the geometry
# twice.
#
# Measured on a 2560x1440 display with Xft.dpi=133:
#   base offset 500 -> dunst_calc 878 -> dunst drew it at y=1692
# on a screen 1440 tall, i.e. 252px below the bottom edge. The window
# was 1102px wide instead of the configured 560. Notifications were
# being delivered correctly (they showed up in dunstctl history) and
# simply painted off-screen, which is why they never appeared.
scale = 1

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


