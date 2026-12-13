#!/usr/bin/env bash

# Instala o daemon de bateria APENAS em maquinas que tem bateria.
#
# Antes, o service e o script viviam em arquiv/, entao o
# 02-copy_pre_assents.sh os copiava para TODA maquina e este script
# apagava depois nos desktops:
#
#     systemctl disable battery-daemon.service
#     rm -f "$SERVICE_PATH" "$SCRIPT_PATH"
#
# O proprio readme que ficava em arquiv/etc/systemd/system levantava a
# questao: "n sei se e uma boa deixar esse service aqui talvez seja
# melhor armazenar ele na pasta utils e fazer o script por ele aqui se
# necessario pois isso vai mandar ele p todos mesmo se n tiver bateria".
#
# Estava certo. Agora os dois arquivos vivem em optional/battery/ e so
# sao copiados quando ha bateria -- instalar-para-depois-apagar era o
# mesmo anti-padrao do `apt remove` que saiu do passo de brilho.

set -euo pipefail

. "$UTILS_DIR/detect/values/02-battery_type/value"

ORIGEM="./optional/battery"
BATTERY_SERVICE="battery-daemon.service"
SERVICE_PATH="/etc/systemd/system/$BATTERY_SERVICE"
SCRIPT_PATH="/usr/libexec/aerox/services/battery-daemon.sh"

if [ "${BATTERY_COUNT:-0}" -gt 0 ]; then
    echo "==> bateria detectada ($BATTERY_COUNT); instalando o daemon"

    install -D -m 0755 "$ORIGEM/usr/libexec/aerox/services/battery-daemon.sh" "$SCRIPT_PATH"
    install -D -m 0644 "$ORIGEM/etc/systemd/system/$BATTERY_SERVICE" "$SERVICE_PATH"

    systemctl daemon-reload
    systemctl enable "$BATTERY_SERVICE"
    echo "    $BATTERY_SERVICE habilitado"
else
    echo "==> sem bateria; daemon nao sera instalado"

    # Se uma execucao anterior (ou uma versao antiga) tiver deixado o
    # servico para tras, limpamos.
    if [ -f "$SERVICE_PATH" ]; then
        systemctl disable "$BATTERY_SERVICE" 2>/dev/null || true
        rm -f "$SERVICE_PATH" "$SCRIPT_PATH"
        systemctl daemon-reload
        echo "    resquicio de instalacao anterior removido"
    fi
fi
