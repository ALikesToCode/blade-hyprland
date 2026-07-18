# Architecture

The SDDM entry launches `/usr/local/bin/blade-hyprland-session`. That wrapper
sets Wayland and dual-GPU environment variables, then points Hyprland at
`~/.config/blade-hyprland/hyprland.conf` instead of the conventional
`~/.config/hypr/hyprland.conf`. This isolation is what keeps KDE and any other
Hyprland configuration untouched.

Hyprland sources small files from `conf.d/`. Session startup is delegated to
`~/.local/lib/blade-hyprland/session-start.sh`. Quickshell reads status through
one JSON-producing script and owns only the bar/dashboard UI; network,
Bluetooth, audio, and media actions remain ordinary system utilities.

The shell supervisor falls back to the included Waybar profile after a failed
Quickshell start. SwayNotificationCenter owns the notification protocol and can
therefore survive a shell reload.
