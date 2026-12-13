#!/usr/bin/env bash

# Habilita os componentes contrib / non-free / non-free-firmware (steam,
# wine, firmware de wifi e placa de video) e a arquitetura i386.
#
# O Debian 13 pode ter as fontes em dois formatos, dependendo da midia de
# instalacao usada:
#
#   deb822   -> /etc/apt/sources.list.d/debian.sources   (formato novo)
#   classico -> /etc/apt/sources.list                     (uma linha por repo)
#
# A versao anterior simplesmente sobrescrevia o sources.list classico com
# um heredoc. Num sistema que usa deb822, isso deixa OS DOIS ativos e todo
# `apt update` passa a avisar "Target Packages is configured multiple
# times". Aqui detectamos qual formato esta em uso e mexemos so nele.
#
# O codename tambem era fixo ("trixie") em seis lugares; agora sai do
# /etc/os-release, entao o script nao aponta para a release errada quando
# o Debian 14 sair.

set -euo pipefail

export DEBIAN_FRONTEND=noninteractive

COMPONENTES="main contrib non-free non-free-firmware"
DEB822="/etc/apt/sources.list.d/debian.sources"
CLASSICO="/etc/apt/sources.list"

. /etc/os-release
CODENAME="${VERSION_CODENAME:-}"
if [ -z "$CODENAME" ]; then
    echo "ERRO: nao foi possivel descobrir o codename em /etc/os-release." >&2
    exit 1
fi
echo "==> Debian detectado: $CODENAME"

# Backup antes de qualquer alteracao: o usuario pode ter mirror local,
# proxy ou repositorio proprio configurado.
BACKUP_SUFIXO=".aerox.bak"
fazer_backup() {
    [ -f "$1" ] && [ ! -f "$1$BACKUP_SUFIXO" ] && cp -a "$1" "$1$BACKUP_SUFIXO" \
        && echo "    backup: $1$BACKUP_SUFIXO"
    return 0
}

if [ -f "$DEB822" ]; then
    # --- formato deb822: so acrescentamos os componentes que faltam ---
    echo "==> fontes em deb822 ($DEB822)"
    fazer_backup "$DEB822"
    python3 - "$DEB822" "$COMPONENTES" <<'PY'
import sys
caminho, componentes = sys.argv[1], sys.argv[2].split()
linhas = open(caminho).read().splitlines()
saida, mudou = [], False
for linha in linhas:
    if linha.lower().startswith("components:"):
        atuais = linha.split(":", 1)[1].split()
        novos = atuais + [c for c in componentes if c not in atuais]
        if novos != atuais:
            mudou = True
        linha = "Components: " + " ".join(novos)
    saida.append(linha)
open(caminho, "w").write("\n".join(saida) + "\n")
print("    componentes atualizados" if mudou else "    componentes ja estavam completos")
PY
else
    # --- formato classico ---
    echo "==> fontes no formato classico ($CLASSICO)"
    fazer_backup "$CLASSICO"
    cat > "$CLASSICO" <<EOF
# Gerado pelo instalador do aerox. O arquivo anterior foi preservado em
# ${CLASSICO}${BACKUP_SUFIXO}
deb http://deb.debian.org/debian/ $CODENAME $COMPONENTES
deb-src http://deb.debian.org/debian/ $CODENAME $COMPONENTES

deb http://deb.debian.org/debian-security ${CODENAME}-security $COMPONENTES
deb-src http://deb.debian.org/debian-security ${CODENAME}-security $COMPONENTES

deb http://deb.debian.org/debian/ ${CODENAME}-updates $COMPONENTES
deb-src http://deb.debian.org/debian/ ${CODENAME}-updates $COMPONENTES
EOF
fi

# 32 bits, necessario para o steam e parte do wine
dpkg --add-architecture i386

apt update
apt upgrade -y
