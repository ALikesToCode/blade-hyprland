#!/usr/bin/env bash
set -Eeuo pipefail

case ${1:-} in
    wifi-toggle)
        if [[ $(nmcli -t -f WIFI general) == enabled ]]; then
            nmcli radio wifi off
        else
            nmcli radio wifi on
        fi
        ;;
    bluetooth-toggle)
        if bluetoothctl show | grep -q '^[[:space:]]*Powered: yes'; then
            bluetoothctl power off
        else
            bluetoothctl power on
        fi
        ;;
    *)
        printf 'Usage: %s {wifi-toggle|bluetooth-toggle}\n' "${0##*/}" >&2
        exit 2
        ;;
esac
