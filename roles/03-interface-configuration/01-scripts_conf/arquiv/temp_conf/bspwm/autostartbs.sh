#!/usr/bin/env bash


#verifica se já tem / inicializa (chamado pelo bsp)

# ===== Função para abrir janelas kitty com espera ativa =====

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

        # espera curta (ajusta se quiser)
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
#novos ->
    start_kitty "kitty-nvim1" "kitty-nvim1" "cd ~/text && nvim; exec bash"
    start_kitty "kitty-ranger1" "kitty-ranger1" "ranger; exec bash"
    start_kitty "kitty-mp31" "kitty-mp31" "cd ~/; exec bash"
    start_kitty "kitty-pipes1" "kitty-pipes1" "pipes; exec bash"
  }

  # ===== Autostart do BSPWM =====
start_services() {
    # Carrega Xresources
    xrdb -merge "/usr/share/aerox/configs/xresources/Xconf"

    # Define o wallpaper
    pgrep -x feh >/dev/null || feh --bg-scale "/usr/share/aerox/img/AIwallpaper.png" &
    sleep 0.5
    
    # Atalhos de teclado (reinicia sempre ao recarregar o bspwm) overwrite ok
    #
    # Sintaxe: sxhkd [OPTIONS] [EXTRA_CONFIG ...]
    # O -c define o config principal e os argumentos posicionais seguintes
    # sao configs adicionais. Nao use "-c" duas vezes: o getopt do sxhkd
    # guarda um unico destino, entao o segundo -c sobrescreveria o
    # primeiro e o config do sistema seria perdido.
    pkill -x sxhkd 2>/dev/null || true
    sxhkd -c /usr/share/aerox/configs/sxhkd/sxhkdrc "$HOME/.config/sxhkd/sxhkdrc" &


    # Notificações
    pgrep -x dunst >/dev/null || dunst &

    # Compositor
    pgrep -x picom >/dev/null || picom &

    # Polybar
    pgrep -x polybar >/dev/null || polybar &

    # Ocultar polybar em fullscreen
    pgrep -f "/usr/share/aerox/configs/polybar/scripts/hide-on-fullscreen2.sh" >/dev/null || "/usr/share/aerox/configs/polybar/scripts/hide-on-fullscreen2.sh" &

    # Desativar suspensão/energia (X11)
    xset s off -dpms s noblank &

    # Corrige a tecla /°?
    xmodmap -e "keycode 105 = slash question degree"

    # Corrigir cursor (necessario?)
    #xsetroot -cursor_name left_ptr &

    # Abrir janelas kitty com espera ativa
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
}  # <-- FECHA start_services AQUI


restart_service() {
    service="$1"
    case "$service" in
        picom|polybar|dunst|sxhkd|feh)
            echo "Reiniciando $service..."
            pkill -x "$service"
            sleep 0.3
            eval "$service &"
            ;;
        hidepolybar)
            echo "Reiniciando script hide-on-fullscreen..."
            pkill -f "/usr/share/aerox/configs/polybar/scripts/hide-on-fullscreen2.sh"
            sleep 0.3
            "/usr/share/aerox/configs/polybar/scripts/hide-on-fullscreen2.sh" &
            ;;
        *)
            echo "Serviço não reconhecido: $service"
            echo "Opções: picom, polybar, dunst, sxhkd, feh, hidepolybar"
            ;;
    esac
}

if [ "$1" = "restart" ] && [ -n "${2:-}" ]; then
    restart_service "$2"
else
    start_services
fi

