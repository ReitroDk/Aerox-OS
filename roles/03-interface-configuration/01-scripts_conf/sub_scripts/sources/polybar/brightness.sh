# --- Lógica do Brilho ---
#
# MUST be sourced (por 03-polybar_gC.sh). Nada aqui pode usar "exit":
# isso encerraria o gerador inteiro. Ver o comentario em
# sub_scripts/brightnessSys.sh.
#
# Ordem importa: primeiro tentamos GERAR os scripts de brilho, e so
# declaramos o [module/brightness] se a geracao deu certo. Caso
# contrario o polybar ficaria com um custom/script apontando para um
# executavel que nao existe.

# Os sub-scripts sinalizam sucesso aqui.
BRIGHTNESS_SCRIPTS_OK=0

if [ -n "$BRIGHTNESS_METHOD" ] && [ "$BRIGHTNESS_METHOD" != "none" ]; then

    if [[ "$BRIGHTNESS_METHOD" == "ddcutil" ]]; then
        source "./sub_scripts/sources/polybar/sub_scripts/brightnessDu.sh"
    elif [[ "$BRIGHTNESS_METHOD" == "sysfs" ]]; then
        source "./sub_scripts/sources/polybar/sub_scripts/brightnessSys.sh"
    else
        echo "  aviso: BRIGHTNESS_METHOD desconhecido: '$BRIGHTNESS_METHOD'" >&2
    fi

fi

if [ "$BRIGHTNESS_SCRIPTS_OK" -eq 1 ]; then
    # Adiciona na lista da barra
    RIGHT_MODULES="${RIGHT_MODULES} brightness"

    # Acumula a configuração do bloco INI nesta variável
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
