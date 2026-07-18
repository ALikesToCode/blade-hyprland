#!/usr/bin/env bash
set -Eeuo pipefail

config_home=${XDG_CONFIG_HOME:-$HOME/.config}
state_home=${XDG_STATE_HOME:-$HOME/.local/state}
log_dir="$state_home/blade-hyprland"
mkdir -p "$log_dir"

set +e
quickshell -p "$config_home/quickshell/blade/Shell.qml" >>"$log_dir/quickshell.log" 2>&1
status=$?
set -e

if hyprctl version >/dev/null 2>&1; then
    printf 'Quickshell exited with status %d; starting Waybar fallback.\n' "$status" >>"$log_dir/quickshell.log"
    exec waybar \
        -c "$config_home/waybar/blade-hyprland/config.json" \
        -s "$config_home/waybar/blade-hyprland/style.css"
fi

exit "$status"
