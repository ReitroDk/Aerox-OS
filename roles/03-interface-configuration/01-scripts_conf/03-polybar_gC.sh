#!/bin/bash

set -e

# accumulators filled in by the sourced sub-scripts below
RIGHT_MODULES="pulseaudio"
MODULE_CONFIGS=""

#### values from utils ###

# dpi
source $UTILS_DIR/detect/values/*-XDPI_type/value
# battery
source $UTILS_DIR/detect/values/*-battery_type/value
# brightness
source $UTILS_DIR/detect/values/*-brightness_type/value

### sourced code ###

echo "generating polybar config..."

# dpi
source "./sub_scripts/sources/polybar/XDPI.sh"
# brightness
source "./sub_scripts/sources/polybar/brightness.sh"
# battery
source "./sub_scripts/sources/polybar/battery.sh"

# write the accumulated values into the config

RIGHT_MODULES="${RIGHT_MODULES} memory cpu date"

cat <<EOF >> ./arquiv/temp_conf/polybar/config.ini

modules-left = bspwm xwindow
modules-right = $RIGHT_MODULES

$MODULE_CONFIGS

EOF

source "./sub_scripts/sources/polybar/other.sh"

