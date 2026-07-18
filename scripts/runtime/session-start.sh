#!/usr/bin/env bash
set -Eeuo pipefail

config_home=${XDG_CONFIG_HOME:-$HOME/.config}
state_home=${XDG_STATE_HOME:-$HOME/.local/state}
runtime_home="$HOME/.local/lib/blade-hyprland"
log_dir="$state_home/blade-hyprland"
mkdir -p "$log_dir"

systemctl --user import-environment DISPLAY WAYLAND_DISPLAY HYPRLAND_INSTANCE_SIGNATURE XDG_CURRENT_DESKTOP XDG_SESSION_DESKTOP XDG_SESSION_TYPE >/dev/null 2>&1 || true
dbus-update-activation-environment --systemd DISPLAY WAYLAND_DISPLAY HYPRLAND_INSTANCE_SIGNATURE XDG_CURRENT_DESKTOP XDG_SESSION_DESKTOP XDG_SESSION_TYPE >/dev/null 2>&1 || true

if ! pgrep -u "$UID" -x polkit-kde-authentication-agent-1 >/dev/null; then
    /usr/lib/polkit-kde-authentication-agent-1 >>"$log_dir/polkit.log" 2>&1 &
fi

if ! pgrep -u "$UID" -x hyprpaper >/dev/null; then
    hyprpaper -c "$config_home/blade-hyprland/hyprpaper.conf" >>"$log_dir/hyprpaper.log" 2>&1 &
fi

if ! pgrep -u "$UID" -x hypridle >/dev/null; then
    hypridle -c "$config_home/blade-hyprland/hypridle.conf" >>"$log_dir/hypridle.log" 2>&1 &
fi

if ! pgrep -u "$UID" -x swaync >/dev/null; then
    swaync \
        -c "$config_home/swaync/blade-hyprland/config.json" \
        -s "$config_home/swaync/blade-hyprland/style.css" \
        >>"$log_dir/swaync.log" 2>&1 &
fi

if ! pgrep -u "$UID" -x nm-applet >/dev/null; then
    nm-applet --indicator >>"$log_dir/network-agent.log" 2>&1 &
fi

playerctld daemon >/dev/null 2>&1 || true
wl-paste --type text --watch cliphist store >>"$log_dir/clipboard-text.log" 2>&1 &
wl-paste --type image --watch cliphist store >>"$log_dir/clipboard-image.log" 2>&1 &

"$runtime_home/apply-wallpapers.sh" >>"$log_dir/wallpaper.log" 2>&1 &
"$runtime_home/shell-supervisor.sh" >>"$log_dir/shell.log" 2>&1 &

