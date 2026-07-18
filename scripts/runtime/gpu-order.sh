#!/usr/bin/env bash
set -Eeuo pipefail

nvidia_card=
other_cards=()

for sys_card in /sys/class/drm/card[0-9]*; do
    [[ -e "$sys_card/device/vendor" ]] || continue
    card=${sys_card##*/}
    device="/dev/dri/$card"
    [[ -e "$device" ]] || continue
    vendor=$(<"$sys_card/device/vendor")
    if [[ "$vendor" == 0x10de && -z "$nvidia_card" ]]; then
        nvidia_card=$device
    else
        other_cards+=("$device")
    fi
done

order=()
[[ -n "$nvidia_card" ]] && order+=("$nvidia_card")
order+=("${other_cards[@]}")

if ((${#order[@]})); then
    printf '%s' "${order[0]}"
    for device in "${order[@]:1}"; do
        printf ':%s' "$device"
    done
    printf '\n'
fi

