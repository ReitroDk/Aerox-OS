#!/usr/bin/env bash

# Installs the brightness tool matching the detected method.
#
# Must run AFTER utils/.../03-brightness_type/detect.sh, which in turn
# needs ddcutil already installed to probe DDC/CI -- that is why ddcutil
# is part of the base set in 02-install.
#
# The previous version installed brightnessctl AND ddcutil and then
# removed whichever went unused:
#
#     apt -y remove ddcutil          # or brightnessctl, or both
#
# `apt remove` takes any package depending on the removed one with it,
# without confirmation, on someone else's machine. The 01-Basic README
# already pointed at the right approach: "em vez de remover so n poe o
# outro e no dependenci vc instala oq precisa". That is what this script
# does now -- additive operations only, nothing is uninstalled.

set -euo pipefail

export DEBIAN_FRONTEND=noninteractive

. "$UTILS_DIR/detect/values/03-brightness_type/value"

echo "==> Detected brightness method: $BRIGHTNESS_METHOD"

case "$BRIGHTNESS_METHOD" in
    sysfs)
        # Laptop / AIO: /sys/class/backlight
        echo "    using sysfs -> installing brightnessctl"
        apt install -y brightnessctl
        ;;
    ddcutil)
        # Desktop with an external monitor that speaks DDC/CI.
        # ddcutil came with 02-install; it just needs the i2c-dev module
        # loaded at boot to work without root.
        echo "    using ddcutil (already installed)"
        if [ ! -f /etc/modules-load.d/i2c-dev.conf ]; then
            echo "i2c-dev" > /etc/modules-load.d/i2c-dev.conf
            echo "    i2c-dev set to load at boot"
        fi
        modprobe i2c-dev 2>/dev/null || true
        ;;
    none)
        echo "    no brightness control available; nothing to install"
        ;;
    *)
        echo "ERROR: unknown brightness method: '$BRIGHTNESS_METHOD'" >&2
        exit 1
        ;;
esac
