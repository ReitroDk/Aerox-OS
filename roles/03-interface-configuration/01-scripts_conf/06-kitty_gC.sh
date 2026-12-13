#!/bin/bash
set -euo pipefail

source $UTILS_DIR/detect/values/*-font_type/value

# o diretorio de saida pode nao existir num clone limpo do git
# (git nao versiona diretorio vazio)
mkdir -p "./arquiv/temp_conf/kitty"

cat <<EOF > ./arquiv/temp_conf/kitty/sysKitty.conf
include /usr/share/aerox/configs/kitty/kitty.conf

font_size $FONT_SIZE

EOF

chmod +x ./arquiv/temp_conf/kitty/sysKitty.conf


