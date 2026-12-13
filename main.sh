#!/bin/bash
set -euo pipefail

# This script installs packages, rewrites files under /etc and copies a
# whole tree into /. Without root it used to fail much later, inside the
# first `apt update`, with a message that did not say what was wrong.
if [[ "${EUID:-$(id -u)}" -ne 0 ]]; then
    echo "ERROR: aerox must be run as root." >&2
    echo "       Use:  sudo ./main.sh     (or run as root)" >&2
    exit 1
fi

# Any debconf prompt during apt would hang the install waiting for input
# nobody is going to type. Exported once here, it applies to every child
# script.
export DEBIAN_FRONTEND=noninteractive

# Project base directories ->
BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# Roles is the directory where the others scripts to configure the system are located
ROLES_DIR="$BASE_DIR/roles"
# Utils is the folder where the scripts that detect variables like your monitor size/resolution are located 
UTILS_DIR="$BASE_DIR/utils"

# Base directory of directory
LOGFILE="/var/log/system_installer.log"

# - Log directory fallback (if can't use base dierectory)
_init_log() {
    if ! { mkdir -p "$(dirname "$LOGFILE")" 2>/dev/null && : >"$LOGFILE" 2>/dev/null; }; then
        LOGFILE="$BASE_DIR/system_installer.log"
        : >"$LOGFILE"
    fi
}

# Log function
log() {
    local msg="${1:-}"
    local ts
    ts="$(date '+%F %T')"

    echo "[$ts] [SYSTEM] $msg"
    { echo "[$ts] [SYSTEM] $msg" >>"$LOGFILE"; } 2>/dev/null || true
}

# Errors logs
trap 'rc=$?; log "FATAL (rc=$rc) at line ${BASH_LINENO[0]}: ${BASH_COMMAND}"; exit "$rc"' ERR

# Run script function
run_script() {
    local script_path="$1"

    [[ -f "$script_path" ]] || {
        log "ERROR: Script not found: $script_path"
        exit 1
    }

    [[ -x "$script_path" ]] || chmod +x "$script_path"

    local script_dir script_name
    script_dir="$(dirname "$script_path")"
    script_name="$(basename "$script_path")"

    log "→ Entering: $script_dir"
    log "Running: $script_path"

    # Running in a subshell avoids pushd/popd and stops set -e from
    # killing us before we can capture the return code
    if ( cd "$script_dir" && "./$script_name" ); then
        log "Completed successfully: $script_path"
    else
        local rc=$?
        log "ERROR: Script returned code $rc -> $script_path"
        exit "$rc"
    fi
}

_init_log

log "==== exporting global constants ===="

export LC_ALL=C
export UTILS_DIR="$UTILS_DIR"

log "==== Starting script execution ===="

# this is the order of all scripts execution

# 1) Basic system setup
run_script "$ROLES_DIR/01-Basic/01-repositories/01-add_repositories.sh"
run_script "$ROLES_DIR/01-Basic/01-repositories/02-configure_repositories.sh"
run_script "$ROLES_DIR/01-Basic/02-install/01-install.sh"

# detect scripts
run_script "$UTILS_DIR/execution_scripts/detect_all.sh"

# 1) Basic system setup
run_script "$ROLES_DIR/01-Basic/03-dependency_configuration/01-brightness_C.sh"
run_script "$ROLES_DIR/01-Basic/04-beep_config/01-disable_beep.sh"

# 2) System-pre assents (basic is a copy paste of the arquiv folder, but we generate some configs here too)
run_script "$ROLES_DIR/02-system-pre-assets/01-lighdm_gC.sh"
run_script "$ROLES_DIR/02-system-pre-assets/02-copy_pre_assents.sh"
run_script "$ROLES_DIR/02-system-pre-assets/03-config_battery.sh"

# 3) Interface-configuration (here we generate all types of config using the variables on Utils)
run_script "$ROLES_DIR/03-interface-configuration/01-scripts_conf/01-bspwm_gC.sh"
run_script "$ROLES_DIR/03-interface-configuration/01-scripts_conf/02-sysstatus_gC.sh"
run_script "$ROLES_DIR/03-interface-configuration/01-scripts_conf/03-polybar_gC.sh"
run_script "$ROLES_DIR/03-interface-configuration/01-scripts_conf/04-rofi_gC.sh"
run_script "$ROLES_DIR/03-interface-configuration/01-scripts_conf/05-dunst_gC.sh"
run_script "$ROLES_DIR/03-interface-configuration/01-scripts_conf/06-kitty_gC.sh"
run_script "$ROLES_DIR/03-interface-configuration/01-scripts_conf/07-Xresources_gC.sh"
run_script "$ROLES_DIR/03-interface-configuration/01-scripts_conf/08-copy_tempconf"
run_script "$ROLES_DIR/03-interface-configuration/01-scripts_conf/09-gtk_C.sh"

run_script "$ROLES_DIR/03-interface-configuration/02-user_conf/01-copy_skel_user.sh"

log "==== All scripts were executed successfully! ===="

