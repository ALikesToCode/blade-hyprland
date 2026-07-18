#!/usr/bin/env bash
set -uo pipefail

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
failures=0
warnings=0

ok() { printf '✓ %s\n' "$*"; }
warn() { printf '! %s\n' "$*"; warnings=$((warnings + 1)); }
fail() { printf '✗ %s\n' "$*"; failures=$((failures + 1)); }

while IFS= read -r package; do
    [[ -n "$package" && "$package" != \#* ]] || continue
    if pacman -Qq "$package" >/dev/null 2>&1; then
        ok "package: $package"
    else
        fail "missing package: $package"
    fi
done < "$ROOT/packages/pacman.txt"

for file in \
    "$HOME/.config/blade-hyprland/hyprland.conf" \
    "$HOME/.config/quickshell/blade/Shell.qml" \
    "$HOME/.local/lib/blade-hyprland/session-start.sh" \
    "$HOME/.local/share/blade-hyprland/wallpapers/desktop-16x10-3840x2400.png" \
    /usr/local/share/wayland-sessions/blade-hyprland.desktop \
    /usr/local/bin/blade-hyprland-session; do
    if [[ -e "$file" ]]; then
        ok "file: $file"
    else
        fail "missing file: $file"
    fi
done

if modeset=$(cat /sys/module/nvidia_drm/parameters/modeset 2>/dev/null) && [[ "$modeset" == Y ]]; then
    ok "NVIDIA DRM modesetting is enabled"
elif grep -qE '(^| )nvidia_drm\.modeset=1( |$)' /proc/cmdline; then
    ok "NVIDIA DRM modesetting is enabled"
else
    warn "NVIDIA DRM modesetting is not visible in the running kernel"
fi

running_kernel=$(uname -r)
if [[ ! -d "/usr/lib/modules/$running_kernel" ]]; then
    warn "the old $running_kernel kernel is still running; reboot before testing Hyprland"
else
    ok "running kernel: $running_kernel"
fi

module_version=$(awk '/NVRM version:/ { for (i=1; i<=NF; i++) if ($i ~ /^[0-9]+\.[0-9]+\.[0-9]+$/) { print $i; exit } }' /proc/driver/nvidia/version 2>/dev/null || true)
userspace_version=$(pacman -Q nvidia-utils 2>/dev/null | awk '{print $2}' | sed -E 's/-[0-9]+$//' || true)
if [[ -n "$module_version" && -n "$userspace_version" && "$module_version" != "$userspace_version" ]]; then
    warn "NVIDIA kernel module $module_version and userspace $userspace_version differ; reboot required"
elif [[ -n "$module_version" ]]; then
    ok "NVIDIA module/userspace versions are aligned: $module_version"
fi

for connector in DP-3 eDP-1; do
    if find /sys/class/drm -maxdepth 1 -name "card*-$connector" -exec test -e '{}/status' \; -print | rg -q .; then
        ok "DRM connector detected: $connector"
    else
        warn "DRM connector not currently detected: $connector"
    fi
done

"$ROOT/tests/smoke.sh" || failures=$((failures + 1))

printf '\n%d failure(s), %d warning(s)\n' "$failures" "$warnings"
((failures == 0))
