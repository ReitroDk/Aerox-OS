#!/bin/bash
set -e

# Source geometry + layouts

source "./sub_scripts/sources/bspwm/bsp_calc.sh"

# o diretorio de saida pode nao existir num clone limpo do git
# (git nao versiona diretorio vazio)
mkdir -p "./arquiv/temp_conf/bspwm"

########################
# 1) DEBUG             #
########################

echo "DEBUG:"
echo "BASE=1366x768  RES=${SW}x${SH}"
echo "SCALE_X=$SCALE_X SCALE_Y=$SCALE_Y"
echo "STATUS $STATUS_RECT"
echo "NFECH  $NFECH_RECT"

########################
# 2) GENERATE BSPWMRC  #
########################

cat <<EOF > ./arquiv/temp_conf/bspwm/bspwmrc
#!/bin/sh

bspc monitor -d 1 2 3 4 5 6 7 8 9 10

bspc config border_width $BORDER
bspc config window_gap  $GAP
bspc config split_ratio $SPLIT_RATIO

bspc config focused_border_color "#397aac"
bspc config normal_border_color  "#285577"

bspc config borderless_monocle true
bspc config gapless_monocle true

# desktop 10
bspc rule -a status_sys1 desktop="^10" state=floating follow=off rectangle=$STATUS_RECT
bspc rule -a nfech1      desktop="^10" state=floating follow=off rectangle=$NFECH_RECT
bspc rule -a mpv_1       desktop="^10" state=floating follow=off rectangle=$MPV1_RECT
bspc rule -a mpv_2       desktop="^10" state=floating follow=off rectangle=$MPV2_RECT
bspc rule -a kitty-term1 desktop="^10" state=floating follow=on  rectangle=$TERM10_RECT

# desktops fixos
bspc rule -a librewolf-1 desktop='^1' follow=off
bspc rule -a steam       desktop='^3' follow=off
bspc rule -a discord     desktop='^3' follow=off
bspc rule -a kitty-term2 desktop='^2' follow=off
bspc rule -a Session     desktop='^4' follow=off

bspc rule -a "zenity:*:Steam installer" desktop='^3' follow=off

# desktop 9
bspc rule -a kitty-nvim1   desktop='^9' state=floating follow=off rectangle=$NVIM_RECT
bspc rule -a kitty-ranger1 desktop='^9' state=floating follow=off rectangle=$RANGER_RECT
bspc rule -a kitty-pipes1  desktop='^9' state=floating follow=off rectangle=$PIPES_RECT
bspc rule -a kitty-mp31    desktop='^9' state=floating follow=off rectangle=$MP3_RECT

/usr/share/aerox/configs/bspwm/autostartbs.sh &
EOF

chmod +x ./arquiv/temp_conf/bspwm/bspwmrc

