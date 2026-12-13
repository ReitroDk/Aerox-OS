#!/usr/bin/env bash

# Aplica o tema escuro para aplicacoes GTK, para todos os usuarios.
#
# Antes este arquivo tinha apenas tres comentarios dizendo "ainda falta
# fazer, por enquanto rode `gsettings set ... color-scheme prefer-dark`".
# Como um script so de comentarios sai com status 0, ele constava na
# lista do main.sh e era registrado como "Completed successfully" sem ter
# feito nada -- o tema escuro nunca era aplicado.
#
# Sao tres camadas, porque cada geracao do GTK le de um lugar diferente:
#
#   GTK2  -> /etc/gtk-2.0/gtkrc           (apps antigos, ex. alguns do wine)
#   GTK3  -> /etc/gtk-3.0/settings.ini    (ja vem em 02-system-pre-assets)
#   GTK4  -> /etc/gtk-4.0/settings.ini  + dconf
#
# libadwaita (GTK4) ignora settings.ini e so obedece a chave color-scheme
# do dconf. Rodar `gsettings set` aqui nao serviria: o instalador roda
# como root e gravaria no dconf do root, nao no do usuario final. Por isso
# usamos um default de sistema em /etc/dconf, que vale para todo usuario
# -- inclusive os criados depois -- e que o usuario ainda pode sobrescrever.

set -euo pipefail

TEMA_GTK="Adwaita-dark"
TEMA_ICONES="Adwaita"
TEMA_CURSOR="ArcStarry-cursors"

echo "==> Tema escuro GTK"

# --- GTK4: settings.ini ---
mkdir -p /etc/gtk-4.0
cat > /etc/gtk-4.0/settings.ini <<EOF
[Settings]
gtk-theme-name=$TEMA_GTK
gtk-icon-theme-name=$TEMA_ICONES
gtk-cursor-theme-name=$TEMA_CURSOR
gtk-application-prefer-dark-theme=true
EOF
echo "    /etc/gtk-4.0/settings.ini"

# --- GTK2: gtkrc ---
mkdir -p /etc/gtk-2.0
cat > /etc/gtk-2.0/gtkrc <<EOF
gtk-theme-name="$TEMA_GTK"
gtk-icon-theme-name="$TEMA_ICONES"
gtk-cursor-theme-name="$TEMA_CURSOR"
EOF
echo "    /etc/gtk-2.0/gtkrc"

# --- dconf: default de sistema (o que libadwaita realmente le) ---
if command -v dconf >/dev/null 2>&1; then
    mkdir -p /etc/dconf/profile /etc/dconf/db/local.d

    # Sem este profile o banco "local" nem e' consultado.
    if [ ! -f /etc/dconf/profile/user ]; then
        printf 'user-db:user\nsystem-db:local\n' > /etc/dconf/profile/user
        echo "    /etc/dconf/profile/user"
    elif ! grep -q '^system-db:local$' /etc/dconf/profile/user; then
        printf 'system-db:local\n' >> /etc/dconf/profile/user
        echo "    /etc/dconf/profile/user (system-db:local adicionado)"
    fi

    cat > /etc/dconf/db/local.d/01-aerox-dark <<EOF
[org/gnome/desktop/interface]
color-scheme='prefer-dark'
gtk-theme='$TEMA_GTK'
icon-theme='$TEMA_ICONES'
cursor-theme='$TEMA_CURSOR'
EOF
    echo "    /etc/dconf/db/local.d/01-aerox-dark"

    dconf update
    echo "    dconf update ok"
else
    echo "    aviso: dconf nao encontrado; apps GTK4/libadwaita podem ignorar" >&2
    echo "           o tema escuro. Instale o pacote dconf-cli." >&2
fi

echo "==> Tema escuro aplicado."
