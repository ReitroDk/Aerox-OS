#!/bin/bash

#note: it is really important that this is executeded after the execution of detect.sh (brightness_type)
#because to detect if it can use ddcutil for example it needs the ddcutil apt (this is more like a note to myself than a comentaryexplanaing somthing)

set -e

source "$UTILS_DIR/detect/values/03-brightness_type/value"

echo "Método de brilho detectado: $BRIGHTNESS_METHOD"

case "$BRIGHTNESS_METHOD" in
    sysfs)
        echo "→ Usando sysfs (brightnessctl)"
        echo "→ Removendo ddcutil"
        apt -y remove ddcutil
        ;;
    ddcutil)
        echo "→ Usando ddcutil"
        echo "→ Removendo brightnessctl"
        apt -y remove brightnessctl
        ;;
    none)
        echo "→ Nenhum controle de brilho disponível"
        echo "→ Removendo brightnessctl e ddcutil"
        apt -y remove brightnessctl ddcutil
        ;;
    *)
        echo "Método desconhecido: $BRIGHTNESS_METHOD"
        exit 1
        ;;
esac

