#!/usr/bin/env bash

# Instala os stubs de configuracao em /etc/skel (para usuarios futuros) e
# no ~/.config dos usuarios que ja existem.
#
# Os stubs sao arquivos de uma linha que apontam para
# /usr/share/aerox/configs. E' o que torna a atualizacao facil: o config
# pesado fica em /usr, e o usuario so tem o ponteiro.
#
# Duas correcoes em relacao a versao anterior:
#
# 1) ~/.config nascia pertencendo ao root. Num Debian 13 recem-instalado
#    com apenas "standard system utilities", /etc/skel nao tem .config
#    (so .bashrc, .profile e .bash_logout), e sem ambiente grafico nada
#    cria esse diretorio -- entao quem criava era o `mkdir -p "$cfg"`
#    daqui, rodando como root. O chown seguinte cobria as 11 subpastas
#    mas nunca o $cfg em si, e o usuario ficava sem poder criar nada novo
#    em ~/.config. Nao era caso de borda: era o caminho padrao.
#
# 2) `chown "$user:$user"` assume que o grupo primario tem o mesmo nome
#    do usuario. Isso vale com USERGROUPS=yes (o padrao do Debian), mas
#    quebra com `adduser --ingroup users`, LDAP, ou `useradd -g`. Como o
#    script roda com `set -e`, o chown falhando derrubava a instalacao
#    no ultimo passo, depois de / ja ter sido todo modificado.

set -euo pipefail

SRC_DIR=./arquiv/temp_skel

# --- 1) /etc/skel: vale para usuarios criados daqui pra frente ---
install -d -m 0755 /etc/skel/.config
cp -aT "$SRC_DIR" /etc/skel/.config
echo "==> /etc/skel/.config preenchido"

# --- 2) usuarios que ja existem ---
for home in /home/*; do
    [ -d "$home" ] || continue

    user="$(basename "$home")"
    id "$user" >/dev/null 2>&1 || continue

    # Grupo primario real, em vez de assumir que e' igual ao login.
    group="$(id -gn "$user")"
    cfg="$home/.config"

    # install -d ja cria com o dono certo, entao ~/.config nunca fica
    # pertencendo ao root.
    install -d -o "$user" -g "$group" -m 0755 "$cfg"

    # --backup=numbered: se o usuario ja tinha um config proprio, ele
    # vira arquivo.~1~ em vez de desaparecer.
    cp -aT --backup=numbered "$SRC_DIR" "$cfg"

    # chown apenas no que veio do skel. Percorrer o proprio SRC_DIR evita
    # a lista fixa de 11 nomes que havia aqui -- que era preciso lembrar
    # de atualizar toda vez que uma pasta nova entrasse em temp_skel.
    for d in "$SRC_DIR"/*/; do
        sub="$(basename "$d")"
        [ -e "$cfg/$sub" ] && chown -R "$user:$group" "$cfg/$sub"
    done

    echo "==> $user ($group): ~/.config atualizado"
done
