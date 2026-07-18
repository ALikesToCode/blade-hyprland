#!/usr/bin/env bash
set -Eeuo pipefail

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)

find "$ROOT" -type f -name '*.sh' -print0 | while IFS= read -r -d '' script; do
    bash -n "$script"
done

jq empty "$ROOT/config/waybar/config.json"
jq empty "$ROOT/config/swaync/config.json"

required=(
    config/hypr/hyprland.conf
    config/hypr/conf.d/10-monitors.conf
    config/quickshell/blade/Shell.qml
    config/quickshell/blade/BladeBar.qml
    config/quickshell/blade/BladeDashboard.qml
    system/blade-hyprland.desktop
    system/blade-hyprland-session
)
for path in "${required[@]}"; do
    [[ -s "$ROOT/$path" ]] || { printf 'missing required file: %s\n' "$path" >&2; exit 1; }
done

if rg -n -i 'telemetry|curl[^\n]*\|[[:space:]]*(ba)?sh|#(cba6f7|cdd6f4|f5c2e7|b4befe)' \
    "$ROOT/config" "$ROOT/scripts" "$ROOT/system"; then
    printf 'disallowed telemetry, remote-shell, or purple palette content found\n' >&2
    exit 1
fi

printf 'smoke checks passed\n'
