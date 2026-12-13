#!/bin/bash

# Listen for the relevant events:
# - node_state: a window changed state (fullscreen, etc)
# - desktop_focus: switched desktop
# - node_focus: focus moved to another window
# - node_transfer: a window moved between desktops
# - node_remove: a window was closed
bspc subscribe node_state desktop_focus node_focus node_transfer node_remove | while read -r _; do
    # Every window on the focused desktop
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

