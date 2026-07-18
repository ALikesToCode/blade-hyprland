#!/usr/bin/env bash
set -Eeuo pipefail

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
STAMP=$(date +%Y%m%d-%H%M%S)
BACKUP_ROOT="${XDG_STATE_HOME:-$HOME/.local/state}/blade-hyprland-backups/$STAMP"
DRY_RUN=false
DO_PACKAGES=false
DO_USER=false
DO_SYSTEM=false

usage() {
    cat <<'EOF'
Usage: ./install.sh [OPTIONS]

  --all       Install packages, user files, and the SDDM session entry
  --packages  Install official Arch packages with pacman
  --user      Install isolated user configuration and artwork
  --system    Register Blade Hyprland in SDDM
  --dry-run   Print intended operations without changing files
  --help      Show this help

No option defaults to --user. Plasma and its configuration are never removed.
EOF
}

log() {
    printf 'blade-hyprland: %s\n' "$*"
}

run() {
    printf '  +'
    printf ' %q' "$@"
    printf '\n'
    if ! $DRY_RUN; then
        "$@"
    fi
}

backup_user_file() {
    local destination=$1 relative
    [[ -e "$destination" || -L "$destination" ]] || return 0
    relative=${destination#"$HOME"/}
    run mkdir -p "$BACKUP_ROOT/home/$(dirname -- "$relative")"
    run cp -a -- "$destination" "$BACKUP_ROOT/home/$relative"
}

install_user_file() {
    local source=$1 destination=$2 mode=${3:-0644}
    if [[ -e "$destination" ]] && cmp -s -- "$source" "$destination"; then
        return 0
    fi
    backup_user_file "$destination"
    run install -Dm"$mode" -- "$source" "$destination"
}

install_tree() {
    local source_root=$1 destination_root=$2 mode=${3:-0644} source relative
    while IFS= read -r -d '' source; do
        relative=${source#"$source_root"/}
        install_user_file "$source" "$destination_root/$relative" "$mode"
    done < <(find "$source_root" -type f -print0 | sort -z)
}

install_packages() {
    local -a packages=()
    mapfile -t packages < <(sed -E '/^[[:space:]]*(#|$)/d' "$ROOT/packages/pacman.txt")
    log "installing ${#packages[@]} official Arch packages"
    run sudo pacman -S --needed --noconfirm "${packages[@]}"
}

install_user() {
    local config_home=${XDG_CONFIG_HOME:-$HOME/.config}
    local data_home=${XDG_DATA_HOME:-$HOME/.local/share}

    log "installing the isolated user session"
    install_tree "$ROOT/config/hypr" "$config_home/blade-hyprland"
    install_tree "$ROOT/config/quickshell/blade" "$config_home/quickshell/blade"
    install_tree "$ROOT/config/waybar" "$config_home/waybar/blade-hyprland"
    install_tree "$ROOT/config/swaync" "$config_home/swaync/blade-hyprland"
    install_tree "$ROOT/config/rofi" "$config_home/rofi/blade-hyprland"
    install_tree "$ROOT/scripts/runtime" "$HOME/.local/lib/blade-hyprland" 0755
    install_tree "$ROOT/assets/wallpapers" "$data_home/blade-hyprland/wallpapers"
    install_user_file "$ROOT/assets/a-candy-icon.png" "$data_home/blade-hyprland/branding/a-candy-icon.png"
}

install_system_file() {
    local source=$1 destination=$2 mode=$3 adjacent_backup
    if [[ -e "$destination" ]] && cmp -s -- "$source" "$destination"; then
        return 0
    fi
    if [[ -e "$destination" ]]; then
        adjacent_backup="${destination}.backup-${STAMP}"
        run sudo cp -a -- "$destination" "$adjacent_backup"
    fi
    run sudo install -Dm"$mode" -- "$source" "$destination"
}

install_system() {
    log "registering Blade Hyprland without restarting SDDM"
    install_system_file "$ROOT/system/blade-hyprland-session" /usr/local/bin/blade-hyprland-session 0755
    install_system_file "$ROOT/system/blade-hyprland.desktop" /usr/local/share/wayland-sessions/blade-hyprland.desktop 0644
}

if (($# == 0)); then
    DO_USER=true
fi

while (($#)); do
    case $1 in
        --all) DO_PACKAGES=true; DO_USER=true; DO_SYSTEM=true ;;
        --packages) DO_PACKAGES=true ;;
        --user) DO_USER=true ;;
        --system) DO_SYSTEM=true ;;
        --dry-run) DRY_RUN=true ;;
        --help|-h) usage; exit 0 ;;
        *) printf 'Unknown option: %s\n' "$1" >&2; usage >&2; exit 2 ;;
    esac
    shift
done

if $DRY_RUN; then
    log "dry run"
elif $DO_PACKAGES || $DO_SYSTEM; then
    sudo -v
fi

$DO_PACKAGES && install_packages
$DO_USER && install_user
$DO_SYSTEM && install_system

if [[ -d "$BACKUP_ROOT" ]]; then
    log "backups: $BACKUP_ROOT"
fi
log "installation complete; use a full reboot before the first Hyprland login"
