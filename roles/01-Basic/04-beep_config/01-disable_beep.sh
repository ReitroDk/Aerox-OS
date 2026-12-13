#!/usr/bin/env bash

#OBS NÃO TESTADO

set -euo pipefail

# 1) Kernel: PC Speaker
CONF_FILE="/etc/modprobe.d/nobeep.conf"
CONF_LINE="blacklist pcspkr"

# 2) Readline: bell global (Bash e outros)
INPUTRC="/etc/inputrc"
BELL_LINE="set bell-style none"

echo "==> 1) Kernel: bloqueando pcspkr"
install -m 0644 /dev/null "$CONF_FILE" 2>/dev/null || true
grep -qxF "$CONF_LINE" "$CONF_FILE" || echo "$CONF_LINE" >> "$CONF_FILE"

# opcional: endurecer (impede carregar mesmo se tentarem)
# grep -qxF "install pcspkr /bin/false" "$CONF_FILE" || echo "install pcspkr /bin/false" >> "$CONF_FILE"

echo "==> 2) Kernel: tentando remover o módulo (sem reiniciar)"
if lsmod | grep -q '^pcspkr'; then
  modprobe -r pcspkr 2>/dev/null || true
fi

echo "==> 3) Readline: desativando bell global em /etc/inputrc"
touch "$INPUTRC"
grep -qxF "$BELL_LINE" "$INPUTRC" || printf "\n# Disable terminal bell (readline)\n%s\n" "$BELL_LINE" >> "$INPUTRC"

echo
echo "Pronto."
echo "- Beep do PC speaker: aplicado (reinicie se ainda apitar)."
echo "- Bell do terminal/readline: pega em novos terminais."

