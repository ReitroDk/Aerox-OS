#!/bin/bash
set -euo pipefail

source $UTILS_DIR/detect/values/*-font_type/value

# the output directory may not exist in a clean git clone
# (git does not track empty directories)
mkdir -p "./arquiv/temp_conf/kitty"

cat <<EOF > ./arquiv/temp_conf/kitty/sysKitty.conf
include /usr/share/aerox/configs/kitty/kitty.conf

font_size $FONT_SIZE

EOF



