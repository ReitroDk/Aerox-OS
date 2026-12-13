# --- Lógica do Brilho ---
if [ "$BRIGHTNESS_METHOD" != "none" ] && [ -n "$BRIGHTNESS_METHOD" ]; then
    # Adiciona na lista da barra
    RIGHT_MODULES="${RIGHT_MODULES} brightness"
    
    # Acumula a configuração do bloco INI nesta variável
    # Dica: Use append (+=)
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

if [[ "$BRIGHTNESS_METHOD" == "ddcutil" ]]; then
    source "./sub_scripts/sources/polybar/sub_scripts/brightnessDu.sh"
elif [[ "$BRIGHTNESS_METHOD" == "sysfs" ]]; then
    source "./sub_scripts/sources/polybar/sub_scripts/brightnessSys.sh"
fi
fi

