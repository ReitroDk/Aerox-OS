#!/bin/bash

# Detect battery device via upower
BAT=$(upower -e | grep battery | head -n 1)
[ -z "$BAT" ] && exit 0

warned=false
shutdown_triggered=false

# Function to send notifications to the user logged into X11

notify_user() {
    local MESSAGE="$1"
    # Detects the logged-in user on the screen :0
    USER=$(who | awk '/:0/ {print $1; exit}')
    [ -z "$USER" ] && return
    sudo -u "$USER" \
        DISPLAY=:0 \
        DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/$(id -u "$USER")/bus \
        notify-send -u critical "Battery Monitor" "$MESSAGE"
}

# Listen for battery change events
upower --monitor | while read -r _; do
    INFO=$(upower -i "$BAT")
    CAP=$(echo "$INFO" | awk '/percentage/ {gsub("%",""); print $2}')
    STATE=$(echo "$INFO" | awk '/state/ {print $2}')

    # The estate will reset if the battery level rises above 30%
    if (( CAP > 30 )); then
        warned=false
        shutdown_triggered=false
        continue
    fi

    # Low battery warning (30% - 11%)
    if (( CAP <= 30 && CAP > 10 )) && [ "$STATE" = "discharging" ] && [ "$warned" = false ]; then
        notify_user "Warning low battery, please recharge"
        logger -t BATTEST "WARNING: Low battery CAP=$CAP"
        warned=true
        continue
    fi

    # Critical Battery (10% ou menos)
    if (( CAP <= 10 )) && [ "$STATE" = "discharging" ] && [ "$shutdown_triggered" = false ]; then
        shutdown_triggered=true
        notify_user "Low Battery. System will power off in 30 seconds"
        logger -t BATTEST "CRITICAL: CAP=$CAP, Initiating shutdown"
        sleep 30
        systemctl --no-block poweroff
    fi
done

