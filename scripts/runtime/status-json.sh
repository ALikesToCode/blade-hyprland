#!/usr/bin/env bash
set -Eeuo pipefail
export LC_ALL=C

number_or_zero() {
    local value=${1:-0}
    [[ "$value" =~ ^[0-9]+([.][0-9]+)?$ ]] && printf '%s' "$value" || printf '0'
}

cpu_percent() {
    local _ user nice system idle iowait irq softirq steal total_one idle_one
    local user_two nice_two system_two idle_two iowait_two irq_two softirq_two steal_two total_two idle_total_two
    read -r _ user nice system idle iowait irq softirq steal _ < /proc/stat
    total_one=$((user + nice + system + idle + iowait + irq + softirq + steal))
    idle_one=$((idle + iowait))
    sleep 0.12
    read -r _ user_two nice_two system_two idle_two iowait_two irq_two softirq_two steal_two _ < /proc/stat
    total_two=$((user_two + nice_two + system_two + idle_two + iowait_two + irq_two + softirq_two + steal_two))
    idle_total_two=$((idle_two + iowait_two))
    awk -v dt=$((total_two - total_one)) -v di=$((idle_total_two - idle_one)) \
        'BEGIN { if (dt <= 0) print 0; else printf "%.0f", (dt-di)*100/dt }'
}

cpu=$(cpu_percent)
memory=$(awk '/MemTotal:/ { total=$2 } /MemAvailable:/ { available=$2 } END { if (total > 0) printf "%.0f", (total-available)*100/total; else print 0 }' /proc/meminfo)

gpu=0
if command -v nvidia-smi >/dev/null; then
    gpu=$(timeout 2 nvidia-smi --query-gpu=utilization.gpu --format=csv,noheader,nounits 2>/dev/null | head -n1 | tr -dc '0-9.' || true)
fi
gpu=$(number_or_zero "$gpu")

volume=0
muted=false
if command -v wpctl >/dev/null; then
    volume_line=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null || true)
    volume=$(awk '{ printf "%.0f", $2 * 100 }' <<<"$volume_line" 2>/dev/null || printf 0)
    [[ "$volume_line" == *MUTED* ]] && muted=true
fi
volume=$(number_or_zero "$volume")

wifi_enabled=false
wifi=Offline
if command -v nmcli >/dev/null; then
    [[ $(nmcli -t -f WIFI general 2>/dev/null || true) == enabled ]] && wifi_enabled=true
    active_ssid=$(nmcli -t -f ACTIVE,SSID device wifi 2>/dev/null | awk -F: '$1 == "yes" { sub(/^yes:/, ""); print; exit }' || true)
    if [[ -n "$active_ssid" ]]; then
        wifi=$active_ssid
    elif nmcli -t -f TYPE,STATE device status 2>/dev/null | grep -q '^ethernet:connected$'; then
        wifi=Ethernet
    fi
fi

bluetooth_enabled=false
bluetooth_connections=0
if command -v bluetoothctl >/dev/null; then
    bluetoothctl show 2>/dev/null | grep -q '^[[:space:]]*Powered: yes' && bluetooth_enabled=true
    bluetooth_connections=$(bluetoothctl devices Connected 2>/dev/null | awk 'NF { count++ } END { print count+0 }' || true)
fi

battery=-1
battery_state=
battery_found=false
for battery_dir in /sys/class/power_supply/BAT*; do
    [[ -d "$battery_dir" ]] || continue
    battery_found=true
    [[ -r "$battery_dir/capacity" ]] && battery=$(<"$battery_dir/capacity")
    [[ -r "$battery_dir/status" ]] && battery_state=$(<"$battery_dir/status")
    break
done
if $battery_found; then
    battery=$(number_or_zero "$battery")
fi

music_title=
music_artist=
music_status=Stopped
if command -v playerctl >/dev/null; then
    music_title=$(playerctl metadata --format '{{title}}' 2>/dev/null | head -n1 || true)
    music_artist=$(playerctl metadata --format '{{artist}}' 2>/dev/null | head -n1 || true)
    music_status=$(playerctl status 2>/dev/null | head -n1 || printf 'Stopped')
fi

notifications=0
if command -v swaync-client >/dev/null; then
    notifications=$(timeout 1 swaync-client -c -sw 2>/dev/null | tr -dc '0-9' || true)
fi
notifications=$(number_or_zero "$notifications")

workspace=1
active_title=Desktop
if command -v hyprctl >/dev/null; then
    workspace=$(hyprctl -j activeworkspace 2>/dev/null | jq -r '.id // 1' 2>/dev/null || printf 1)
    active_title=$(hyprctl -j activewindow 2>/dev/null | jq -r '.title // "Desktop"' 2>/dev/null || printf Desktop)
fi
workspace=$(number_or_zero "$workspace")

jq -n \
    --argjson cpu "$(number_or_zero "$cpu")" \
    --argjson memory "$(number_or_zero "$memory")" \
    --argjson gpu "$gpu" \
    --argjson volume "$volume" \
    --argjson muted "$muted" \
    --arg wifi "$wifi" \
    --argjson wifi_enabled "$wifi_enabled" \
    --argjson bluetooth_enabled "$bluetooth_enabled" \
    --argjson bluetooth_connections "$(number_or_zero "$bluetooth_connections")" \
    --argjson battery "$battery" \
    --arg battery_state "$battery_state" \
    --arg music_title "$music_title" \
    --arg music_artist "$music_artist" \
    --arg music_status "$music_status" \
    --argjson notifications "$notifications" \
    --argjson workspace "$workspace" \
    --arg active_title "$active_title" \
    '{cpu:$cpu,memory:$memory,gpu:$gpu,volume:$volume,muted:$muted,wifi:$wifi,wifi_enabled:$wifi_enabled,bluetooth_enabled:$bluetooth_enabled,bluetooth_connections:$bluetooth_connections,battery:$battery,battery_state:$battery_state,music_title:$music_title,music_artist:$music_artist,music_status:$music_status,notifications:$notifications,workspace:$workspace,active_title:$active_title}'
