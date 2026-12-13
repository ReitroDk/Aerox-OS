# --- Brightness logic ---
#
# MUST be sourced (by 03-polybar_gC.sh). Nothing here may use "exit":
# that would end the whole generator. See the comment in
# sub_scripts/brightnessSys.sh.
#
# Order matters: first we try to GENERATE the brightness scripts, and
# only declare [module/brightness] if that succeeded. Otherwise polybar
# would be left running a custom/script whose executable does not exist.
#
# The sub-scripts signal success through this variable.
BRIGHTNESS_SCRIPTS_OK=0

if [ -n "$BRIGHTNESS_METHOD" ] && [ "$BRIGHTNESS_METHOD" != "none" ]; then

    if [[ "$BRIGHTNESS_METHOD" == "ddcutil" ]]; then
        source "./sub_scripts/sources/polybar/sub_scripts/brightnessDu.sh"
    elif [[ "$BRIGHTNESS_METHOD" == "sysfs" ]]; then
        source "./sub_scripts/sources/polybar/sub_scripts/brightnessSys.sh"
    else
        echo "  warning: unknown BRIGHTNESS_METHOD: '$BRIGHTNESS_METHOD'" >&2
    fi

fi

if [ "$BRIGHTNESS_SCRIPTS_OK" -eq 1 ]; then
    # Add it to the bar's module list
    RIGHT_MODULES="${RIGHT_MODULES} brightness"

    # Accumulate the INI block in this variable
    MODULE_CONFIGS+="$(cat <<EOF

[module/brightness]
type = custom/script
exec = "/usr/share/aerox/configs/polybar/scripts/brightness.sh"
tail = true
label = %{F#84a4f8}BRI%{F-} %output%
click-left = /usr/share/aerox/configs/polybar/scripts/brightness-up.sh
click-right = /usr/share/aerox/configs/polybar/scripts/brightness-down.sh
scroll-up = /usr/share/aerox/configs/polybar/scripts/brightness-up.sh
scroll-down = /usr/share/aerox/configs/polybar/scripts/brightness-down.sh

EOF
)"
fi
