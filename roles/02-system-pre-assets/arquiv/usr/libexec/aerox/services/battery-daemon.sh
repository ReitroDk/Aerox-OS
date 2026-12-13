#!/bin/bash

# Avisa o usuario quando a bateria fica baixa e desliga a maquina quando
# chega ao critico. Roda como root, via battery-daemon.service.

# Detect battery device via upower
BAT=$(upower -e | grep battery | head -n 1)
[ -z "$BAT" ] && exit 0

warned=false
shutdown_triggered=false

# Function to send notifications to the user logged into X11
#
# Antes isto usava `sudo -u "$USER" DISPLAY=:0 ... notify-send`, o que
# tinha tres problemas:
#
#  1. O sudo pode nem estar instalado. Numa instalacao minima do Debian
#     em que se define uma senha de root, o instalador NAO instala sudo
#     (ele e' Priority: optional). Como esta funcao e' o unico aviso
#     antes do `systemctl poweroff` 30 segundos depois, a maquina
#     desligava sozinha sem avisar nada.
#  2. `sudo VAR=valor comando` so repassa as variaveis se o sudoers
#     permitir; com env_reset (padrao no Debian) elas sao descartadas, e
#     sem DISPLAY/DBUS o notify-send nao chega em ninguem.
#  3. O servico ja roda como root, entao o sudo nunca foi necessario.
#
# runuser faz o mesmo sem nada disso e vem do util-linux, que e'
# Essential -- impossivel faltar.
notify_user() {
    local mensagem="$1"
    local usuario uid

    # Detects the logged-in user on the screen :0
    usuario=$(who | awk '/:0/ {print $1; exit}')
    [ -z "$usuario" ] && return 0

    uid=$(id -u "$usuario" 2>/dev/null) || return 0

    runuser -u "$usuario" -- env \
        DISPLAY=:0 \
        DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$uid/bus" \
        notify-send -u critical "Battery Monitor" "$mensagem" 2>/dev/null

    # Rede de seguranca: se a notificacao grafica falhar (sem sessao,
    # dunst morto, dbus fora do ar), o wall ainda alcanca qualquer
    # terminal aberto. Importa porque o passo seguinte desliga a maquina.
    echo "Battery Monitor: $mensagem" | wall 2>/dev/null
}

# Listen for battery change events
upower --monitor | while read -r _; do
    INFO=$(upower -i "$BAT")
    CAP=$(echo "$INFO" | awk '/percentage/ {gsub("%",""); print $2}')
    STATE=$(echo "$INFO" | awk '/state/ {print $2}')

    # CAP vem vazio se a bateria sumir do barramento (acontece em
    # suspend/resume). Sem esta guarda, `(( CAP > 30 ))` vira erro de
    # sintaxe a cada evento e enche o journal.
    [[ "$CAP" =~ ^[0-9]+$ ]] || continue

    # The estate will reset if the battery level rises above 30%
    if (( CAP > 30 )); then
        warned=false
        shutdown_triggered=false
        continue
    fi

    # Low battery warning (30% - 11%)
    if (( CAP <= 30 && CAP > 10 )) && [ "$STATE" = "discharging" ] && [ "$warned" = false ]; then
        notify_user "Warning low battery, please recharge"
        logger -t aerox-battery "WARNING: Low battery CAP=$CAP"
        warned=true
        continue
    fi

    # Critical Battery (10% ou menos)
    if (( CAP <= 10 )) && [ "$STATE" = "discharging" ] && [ "$shutdown_triggered" = false ]; then
        shutdown_triggered=true
        notify_user "Low Battery. System will power off in 30 seconds"
        logger -t aerox-battery "CRITICAL: CAP=$CAP, Initiating shutdown"
        sleep 30
        systemctl --no-block poweroff
    fi
done
