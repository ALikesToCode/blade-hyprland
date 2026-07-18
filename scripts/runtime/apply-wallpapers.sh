#!/usr/bin/env bash
set -Eeuo pipefail

data_home=${XDG_DATA_HOME:-$HOME/.local/share}
standard="$data_home/blade-hyprland/wallpapers/desktop-16x10-3840x2400.png"
ultrawide="$data_home/blade-hyprland/wallpapers/desktop-ultrawide-3440x1440.png"

for _ in {1..50}; do
    hyprctl hyprpaper listloaded >/dev/null 2>&1 && break
    sleep 0.1
done

monitors=$(hyprctl monitors -j 2>/dev/null || printf '[]')
while IFS=$'\t' read -r name width height; do
    [[ -n "$name" && "$width" -gt 0 && "$height" -gt 0 ]] || continue
    if ((width * 10 > height * 21)); then
        wallpaper=$ultrawide
    else
        wallpaper=$standard
    fi
    [[ -r "$wallpaper" ]] || continue
    hyprctl hyprpaper preload "$wallpaper" >/dev/null 2>&1 || true
    hyprctl hyprpaper wallpaper "$name,$wallpaper" >/dev/null 2>&1 || true
done < <(jq -r '.[] | [.name, .width, .height] | @tsv' <<<"$monitors")

