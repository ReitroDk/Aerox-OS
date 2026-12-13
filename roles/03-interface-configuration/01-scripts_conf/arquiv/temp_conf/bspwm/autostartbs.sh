#!/usr/bin/env bash


# Checks what is already running and starts the rest (called by bspwmrc)

# ===== Helper: open kitty windows, waiting for each to appear =====

kitty_exists() {
    local class="$1"
    local esc
    esc=$(printf '%s' "$class" | sed 's/[][(){}.^$*+?|\\/]/\\&/g')
    pgrep -f "kitty.*--class([=[:space:]]$esc)([[:space:]]|$)" >/dev/null
}

start_kitty() {
    local title="$1"
    local class="$2"
    local cmd="$3"
    local conf="${4:-}"

    if ! kitty_exists "$class"; then
        if [ -n "$conf" ]; then
            kitty --config "$conf" --title "$title" --class "$class" bash -lc "$cmd" &
        else
            kitty --title "$title" --class "$class" bash -lc "$cmd" &
        fi

        # short wait (tweak if needed)
        for i in {1..40}; do
            kitty_exists "$class" && break
            sleep 0.1
        done
    fi
}

SYS_KITTY_CONF="/usr/share/aerox/configs/kitty/sysKitty.conf"

start_kitty_windows() {

    start_kitty "nfech1"      "nfech1"      "/usr/share/aerox/configs/fastfetch/fast.sh" "$SYS_KITTY_CONF"
    start_kitty "status_sys1" "status_sys1" "/usr/share/aerox/configs/sysstatus/sysstatus.sh" "$SYS_KITTY_CONF"

    start_kitty "mpv_2" "mpv_2" "cava; exec bash"
    start_kitty "mpv_1" "mpv_1" "cava; exec bash"
    start_kitty "kitty-term1" "kitty-term1" "ls; exec bash"
    start_kitty "kitty-term2" "kitty-term2" "exec bash"
# newer ones ->
    start_kitty "kitty-nvim1" "kitty-nvim1" "cd ~/text && nvim; exec bash"
    start_kitty "kitty-ranger1" "kitty-ranger1" "ranger; exec bash"
    start_kitty "kitty-mp31" "kitty-mp31" "cd ~/; exec bash"
    start_kitty "kitty-pipes1" "kitty-pipes1" "pipes; exec bash"
  }

  # ===== BSPWM autostart =====
start_services() {
    # Load Xresources
    xrdb -merge "/usr/share/aerox/configs/xresources/Xconf"

    # Set the wallpaper
    pgrep -x feh >/dev/null || feh --bg-scale "/usr/share/aerox/img/AIwallpaper.png" &
    sleep 0.5
    
    # Keybindings (always restarted when bspwm reloads)
    #
    # Syntax: sxhkd [OPTIONS] [EXTRA_CONFIG ...]
    # -c sets the main config and the positional arguments after it are
    # additional configs. Do NOT use "-c" twice: sxhkd parses options
    # with getopt into a single destination, so a second -c would replace
    # the first and the system config would be lost.
    pkill -x sxhkd 2>/dev/null || true
    sxhkd -c /usr/share/aerox/configs/sxhkd/sxhkdrc "$HOME/.config/sxhkd/sxhkdrc" &


    # Notifications
    pgrep -x dunst >/dev/null || dunst &

    # Compositor
    pgrep -x picom >/dev/null || picom &

    # Polybar
    pgrep -x polybar >/dev/null || polybar &

    # Hide polybar when a window goes fullscreen
    pgrep -f "/usr/share/aerox/configs/polybar/scripts/hide-on-fullscreen2.sh" >/dev/null || "/usr/share/aerox/configs/polybar/scripts/hide-on-fullscreen2.sh" &

    # Disable screen blanking / DPMS (X11)
    xset s off -dpms s noblank &

    # Fixes the /, ? and degree key.
    # NOTE: keycode 105 is ABNT2-specific. On other layouts this remaps
    # the wrong key -- comment it out if you are not on a BR layout.
    xmodmap -e "keycode 105 = slash question degree"

    # Fix cursor (needed?)
    #xsetroot -cursor_name left_ptr &

    # Open the kitty windows
    start_kitty_windows

    # LibreWolf
    pgrep -x librewolf >/dev/null || librewolf --class librewolf-1 &
    sleep 0.2

    # Discord (Flatpak)
    pgrep -f com.discordapp.Discord >/dev/null || flatpak run com.discordapp.Discord &
    sleep 0.2

    # Steam
    pgrep -x steam >/dev/null || steam &
    sleep 0.2

    # Session
    pgrep -f network.loki.Session >/dev/null || flatpak run network.loki.Session &
}  # <-- end of start_services


restart_service() {
    service="$1"
    case "$service" in
        picom|polybar|dunst|sxhkd|feh)
            echo "Restarting $service..."
            pkill -x "$service"
            sleep 0.3
            eval "$service &"
            ;;
        hidepolybar)
            echo "Restarting hide-on-fullscreen script..."
            pkill -f "/usr/share/aerox/configs/polybar/scripts/hide-on-fullscreen2.sh"
            sleep 0.3
            "/usr/share/aerox/configs/polybar/scripts/hide-on-fullscreen2.sh" &
            ;;
        *)
            echo "Unknown service: $service"
            echo "Options: picom, polybar, dunst, sxhkd, feh, hidepolybar"
            ;;
    esac
}

if [ "$1" = "restart" ] && [ -n "${2:-}" ]; then
    restart_service "$2"
else
    start_services
fi

