#!/bin/bash
# sysstatus-create-config.sh

set -e

OUT="./arquiv/temp_conf/sysstatus/sysstatus.sh"
mkdir -p "$(dirname "$OUT")"

################################
# battery source               #
################################

source "$UTILS_DIR/detect/values/02-battery_type/value"

BAT_PATH="/sys/class/power_supply/$BATTERY_NAMES"
AC_PATH="/sys/class/power_supply/$ADAPTER_NAME"

################################
# Write script header
################################

cat > "$OUT" <<EOF
#!/bin/bash
set -e

img_width=40
img_height=15
text_col=42
#42 ou 40
width=50
text_start_line=1

kitten icat --align=left --scale-up --place=\${img_width}x\${img_height}@0x0 /usr/share/aerox/img/sysstatusICO.png

cursor_pos() {
    printf "\\033[%d;%dH" "\$1" "\$2"
}

clear_line() {
    cursor_pos "\$1" "\$text_col"
    printf "%-\${width}s" " "
}

get_oldest_log_days() {
    dir="\$1"
    if [[ -d "\$dir" ]]; then
        file=\$(find "\$dir" -type f -printf "%T@ %p\\n" 2>/dev/null | sort -n | head -n 1 | cut -d" " -f2-)
        if [[ -n "\$file" ]]; then
            mod=\$(stat -c %Y "\$file")
            now=\$(date +%s)
            echo "\$(( (now - mod) / 86400 ))D"
            return
        fi
    fi
    echo "N/A"
}

text_lines=12

for ((i=0;i<=text_lines;i++)); do
    clear_line \$((text_start_line+i))
done

# ----- TITLE -----
cursor_pos \$text_start_line "\$text_col"
printf "     \\e[1;34m-System status-\\e[0m"

while true; do
EOF

################################
# Battery block (ONLY if exists)
################################
if [[ -n "${BATTERY_NAMES:-}" && -d "$BAT_PATH" ]]; then
cat >> "$OUT" << EOF 
    AC_PATH=$AC_PATH

    if [[ -f "\$AC_PATH/online" ]]; then
        ac_state=\$(cat "\$AC_PATH/online")
        case "\$ac_state" in
            1) power_msg="with/charger (ok)" ;;
            0) power_msg="No/charger (!)" ;;
            *) power_msg="Status ???" ;;
        esac
    else
        power_msg="Status ???"
    fi

    clear_line \$((text_start_line+1))
    cursor_pos \$((text_start_line+1)) "\$text_col"
    printf "\\e[1;34mI- Battery:\\e[0m"

    clear_line \$((text_start_line+2))
    cursor_pos \$((text_start_line+2)) "\$text_col"
    printf "  %s" "\$power_msg"
EOF

LOG_I="II"
DISK_I="III"
TEMP_I="IV"
UP_I="V"
IP_I="VI"
START=3

else

LOG_I="I"
DISK_I="II"
TEMP_I="III"
UP_I="IV"
IP_I="V"
START=1

fi

################################
# Common blocks (HARDCODED)
################################

cat >> "$OUT" <<EOF

    journal_days=\$(get_oldest_log_days "/var/log/journal/")
    disk_usage=\$(df -h / | awk 'NR==2 {print \$5 " used"}')
    cpu_temp="+\$(sensors | awk '/Package id 0/ {print \$4}' | tr -d '+°C')°C"
    uptime_sys=\$(uptime -p | sed 's/up //')
    ip_local=\$(hostname -I | awk '{print \$1}')

    clear_line \$((text_start_line+$START))
    cursor_pos \$((text_start_line+$START)) "\$text_col"
    printf "\\e[1;34m$LOG_I- Logs:\\e[0m"

    clear_line \$((text_start_line+$START+1))
    cursor_pos \$((text_start_line+$START+1)) "\$text_col"
    printf "  /var/log/journal/ | %s" "\$journal_days"

    clear_line \$((text_start_line+$START+2))
    cursor_pos \$((text_start_line+$START+2)) "\$text_col"
    printf "\\e[1;34m$DISK_I- Disk:\\e[0m"

    clear_line \$((text_start_line+$START+3))
    cursor_pos \$((text_start_line+$START+3)) "\$text_col"
    printf "  / usage: %s" "\$disk_usage" #parei aq

    clear_line \$((text_start_line+$START+4))
    cursor_pos \$((text_start_line+$START+4)) "\$text_col"
    printf "\\e[1;34m$TEMP_I- Temps:\\e[0m"

    clear_line \$((text_start_line+$START+5))
    cursor_pos \$((text_start_line+$START+5)) "\$text_col"
    printf "  CPU: %s" "\$cpu_temp"

    clear_line \$((text_start_line+$START+6))
    cursor_pos \$((text_start_line+$START+6)) "\$text_col"
    printf "\\e[1;34m$UP_I- Uptime:\\e[0m"

    clear_line \$((text_start_line+$START+7))
    cursor_pos \$((text_start_line+$START+7)) "\$text_col"
    printf "  %s" "\$uptime_sys"

    clear_line \$((text_start_line+$START+8))
    cursor_pos \$((text_start_line+$START+8)) "\$text_col"
    printf "\\e[1;34m$IP_I- Local IP:\\e[0m"

    clear_line \$((text_start_line+$START+9))
    cursor_pos \$((text_start_line+$START+9)) "\$text_col"
    printf "  %s" "\$ip_local"

    read -t 2 -n 1 && break
done
EOF

chmod +x "$OUT"
echo "✔ sysstatus script generated at: $OUT"

