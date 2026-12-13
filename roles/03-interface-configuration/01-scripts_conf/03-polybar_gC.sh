#!/bin/bash

set -e

#criação de var
RIGHT_MODULES="pulseaudio"
MODULE_CONFIGS=""

####exporta de utils###

#xdpi
source $UTILS_DIR/detect/values/*-XDPI_type/value
#bateria 
source $UTILS_DIR/detect/values/*-battery_type/value
#brilho
source $UTILS_DIR/detect/values/*-brightness_type/value

###sources de código###

echo "generating polybar config..."

#xdpi
source "./sub_scripts/sources/polybar/XDPI.sh"
#brilho
source "./sub_scripts/sources/polybar/brightness.sh"
#bateria 
source "./sub_scripts/sources/polybar/battery.sh"

#escreve as var no config

RIGHT_MODULES="${RIGHT_MODULES} memory cpu date"

cat <<EOF >> ./arquiv/temp_conf/polybar/config.ini

modules-left = bspwm xwindow
modules-right = $RIGHT_MODULES

$MODULE_CONFIGS

EOF

source "./sub_scripts/sources/polybar/other.sh"

