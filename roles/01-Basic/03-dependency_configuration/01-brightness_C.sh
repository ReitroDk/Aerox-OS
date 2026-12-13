#!/usr/bin/env bash

# Instala a ferramenta de brilho correspondente ao metodo detectado.
#
# Precisa rodar DEPOIS de utils/.../03-brightness_type/detect.sh, que por
# sua vez precisa do ddcutil ja instalado para conseguir sondar DDC/CI --
# por isso o ddcutil entra na leva base do 02-install.
#
# A versao anterior instalava brightnessctl E ddcutil e depois removia o
# que nao fosse usado:
#
#     apt -y remove ddcutil          # ou brightnessctl, ou os dois
#
# `apt remove` leva junto qualquer pacote que dependa do removido, sem
# confirmacao, na maquina de outra pessoa. O proprio README de 01-Basic
# ja apontava o caminho certo: "em vez de remover, so nao poe o outro, e
# no dependenci vc instala oq precisa". E' o que este script faz agora --
# so operacoes aditivas, nada e' desinstalado.

set -euo pipefail

export DEBIAN_FRONTEND=noninteractive

. "$UTILS_DIR/detect/values/03-brightness_type/value"

echo "==> Metodo de brilho detectado: $BRIGHTNESS_METHOD"

case "$BRIGHTNESS_METHOD" in
    sysfs)
        # Notebook / AIO: /sys/class/backlight
        echo "    usando sysfs -> instalando brightnessctl"
        apt install -y brightnessctl
        ;;
    ddcutil)
        # Desktop com monitor externo que fala DDC/CI.
        # O ddcutil ja veio do 02-install; so precisa do modulo i2c-dev
        # carregado no boot para funcionar sem root.
        echo "    usando ddcutil (ja instalado)"
        if [ ! -f /etc/modules-load.d/i2c-dev.conf ]; then
            echo "i2c-dev" > /etc/modules-load.d/i2c-dev.conf
            echo "    i2c-dev marcado para carregar no boot"
        fi
        modprobe i2c-dev 2>/dev/null || true
        ;;
    none)
        echo "    nenhum controle de brilho disponivel; nada a instalar"
        ;;
    *)
        echo "ERRO: metodo de brilho desconhecido: '$BRIGHTNESS_METHOD'" >&2
        exit 1
        ;;
esac
