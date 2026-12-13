#!/usr/bin/env bash

# Installs the battery daemon ONLY on machines that have a battery.
#
# The service and its script used to live in arquiv/, so
# 02-copy_pre_assents.sh copied them to EVERY machine and this script
# deleted them afterwards on desktops:
#
#     systemctl disable battery-daemon.service
#     rm -f "$SERVICE_PATH" "$SCRIPT_PATH"
#
# The readme that sat in arquiv/etc/systemd/system raised exactly this:
# "n sei se e uma boa deixar esse service aqui talvez seja melhor
# armazenar ele na pasta utils e fazer o script por ele aqui se
# necessario pois isso vai mandar ele p todos mesmo se n tiver bateria".
#
# It was right. Both files now live in optional/battery/ and are only
# copied when a battery exists -- install-then-delete was the same
# anti-pattern as the `apt remove` that left the brightness step.

set -euo pipefail

. "$UTILS_DIR/detect/values/02-battery_type/value"

SOURCE="./optional/battery"
BATTERY_SERVICE="battery-daemon.service"
SERVICE_PATH="/etc/systemd/system/$BATTERY_SERVICE"
SCRIPT_PATH="/usr/libexec/aerox/services/battery-daemon.sh"

if [ "${BATTERY_COUNT:-0}" -gt 0 ]; then
    echo "==> battery detected ($BATTERY_COUNT); installing the daemon"

    install -D -m 0755 "$SOURCE/usr/libexec/aerox/services/battery-daemon.sh" "$SCRIPT_PATH"
    install -D -m 0644 "$SOURCE/etc/systemd/system/$BATTERY_SERVICE" "$SERVICE_PATH"

    systemctl daemon-reload
    systemctl enable "$BATTERY_SERVICE"
    echo "    $BATTERY_SERVICE enabled"
else
    echo "==> no battery; daemon will not be installed"

    # If a previous run (or an older version) left the service behind,
    # clean it up.
    if [ -f "$SERVICE_PATH" ]; then
        systemctl disable "$BATTERY_SERVICE" 2>/dev/null || true
        rm -f "$SERVICE_PATH" "$SCRIPT_PATH"
        systemctl daemon-reload
        echo "    leftover from a previous install removed"
    fi
fi
