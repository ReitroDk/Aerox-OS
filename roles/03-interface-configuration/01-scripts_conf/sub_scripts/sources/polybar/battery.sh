if [ "$BATTERY_TYPE" != "none" ] && [ -n "$BATTERY_TYPE" ]; then
    RIGHT_MODULES="${RIGHT_MODULES} battery"

    # Accumulate the battery module config
    MODULE_CONFIGS+="$(cat <<EOF

[module/battery]
type = internal/battery
battery = $BATTERY_NAMES
adapter = $ADAPTER_NAME
interval = 10
format-charging = <label-charging>
format-discharging = <label-discharging>
format-full = <label-full>
label-charging = %{F#84a4f8}BAT %{F-}%percentage%%
label-discharging = %{F#84a4f8}BAT %{F-}%percentage%%
label-full = %{F#84a4f8}BAT %{F-}%percentage%%

EOF
)"
fi

