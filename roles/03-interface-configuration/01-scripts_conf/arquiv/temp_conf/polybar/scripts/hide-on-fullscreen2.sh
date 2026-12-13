#!/bin/bash

# Escutar eventos relevantes:
# - node_state: janela mudou de estado (fullscreen, etc)
# - desktop_focus: trocou de desktop
# - node_focus: foco mudou para outra janela
# - node_transfer: janela foi movida entre desktops
# - node_remove: janela foi fechada
bspc subscribe node_state desktop_focus node_focus node_transfer node_remove | while read -r _; do
    # Pega todas as janelas do desktop atual
    windows_on_desktop=$(bspc query -N -d focused)

    hide_polybar=false

    for win in $windows_on_desktop; do
        if xprop -id "$win" 2>/dev/null | grep -q "_NET_WM_STATE_FULLSCREEN"; then
            hide_polybar=true
            break
        fi
    done

    if $hide_polybar; then
        polybar-msg cmd hide
    else
        polybar-msg cmd show
    fi
done

