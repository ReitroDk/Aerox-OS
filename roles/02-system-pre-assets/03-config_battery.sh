#!/usr/bin/env bash
set -e

source "$UTILS_DIR/detect/values/02-battery_type/value"

BATTERY_SERVICE="battery-daemon.service"
LIGHTDM_SERVICE="lightdm.service"

SERVICE_PATH="/etc/systemd/system/$BATTERY_SERVICE"
SCRIPT_PATH="/usr/libexec/aerox/services/battery-daemon.sh"

if [ "$BATTERY_COUNT" -gt 0 ]; then
  # notebook → ativa serviço de bateria
  systemctl enable "$BATTERY_SERVICE"
else
  # desktop → remove serviço de bateria
  systemctl disable "$BATTERY_SERVICE" 2>/dev/null || true
  rm -f "$SERVICE_PATH" "$SCRIPT_PATH"
fi

