#!/usr/bin/env bash
set -Eeuo pipefail

directory=${XDG_PICTURES_DIR:-$HOME/Pictures}/Screenshots
mkdir -p "$directory"
geometry=$(slurp) || exit 0
file="$directory/$(date +%Y-%m-%d_%H-%M-%S).png"
grim -g "$geometry" "$file"
swappy -f "$file"

