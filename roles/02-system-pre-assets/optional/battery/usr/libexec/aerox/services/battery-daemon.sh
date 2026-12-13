#!/bin/bash

# Warns the user when the battery gets low and powers the machine off
# when it reaches critical. Runs as root, via battery-daemon.service.

# Detect battery device via upower
BAT=$(upower -e | grep battery | head -n 1)
[ -z "$BAT" ] && exit 0

warned=false
shutdown_triggered=false

# Function to send notifications to the user logged into X11
#
# This used to call `sudo -u "$USER" DISPLAY=:0 ... notify-send`, which
# had three problems:
#
#  1. sudo may not be installed at all. On a minimal Debian install
#     where you set a root password, the installer does NOT pull sudo in
#     (it is Priority: optional). Since this function is the only
#     warning before the `systemctl poweroff` 30 seconds later, the
#     machine powered itself off with no warning whatsoever.
#  2. `sudo VAR=value command` only forwards those variables if sudoers
#     allows it; with env_reset (Debian's default) they are dropped, and
#     without DISPLAY/DBUS notify-send reaches nobody.
#  3. The service already runs as root, so sudo was never needed.
#
# runuser does the same without any of that, and comes from util-linux,
# which is Essential -- it cannot be missing.
notify_user() {
    local message="$1"
    local target_user uid

    # Detects the logged-in user on the screen :0
    target_user=$(who | awk '/:0/ {print $1; exit}')
    [ -z "$target_user" ] && return 0

    uid=$(id -u "$target_user" 2>/dev/null) || return 0

    runuser -u "$target_user" -- env \
        DISPLAY=:0 \
        DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$uid/bus" \
        notify-send -u critical "Battery Monitor" "$message" 2>/dev/null

    # Safety net: if the graphical notification fails (no session, dunst
    # dead, dbus down), wall still reaches any open terminal. This
    # matters because the next step powers the machine off.
    echo "Battery Monitor: $message" | wall 2>/dev/null
}

# Listen for battery change events
upower --monitor | while read -r _; do
    INFO=$(upower -i "$BAT")
    CAP=$(echo "$INFO" | awk '/percentage/ {gsub("%",""); print $2}')
    STATE=$(echo "$INFO" | awk '/state/ {print $2}')

    # CAP comes back empty if the battery drops off the bus (happens on
    # suspend/resume). Without this guard, `(( CAP > 30 ))` becomes a
    # syntax error on every event and floods the journal.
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

    # Critical battery (10% or less)
    if (( CAP <= 10 )) && [ "$STATE" = "discharging" ] && [ "$shutdown_triggered" = false ]; then
        shutdown_triggered=true
        notify_user "Low Battery. System will power off in 30 seconds"
        logger -t aerox-battery "CRITICAL: CAP=$CAP, Initiating shutdown"
        sleep 30
        systemctl --no-block poweroff
    fi
done
