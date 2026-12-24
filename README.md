# Blade Hyprland

Blade Hyprland adds a separate, NVIDIA-aware Hyprland session beside KDE
Plasma. SDDM lists both sessions, so Plasma remains available at every login.

The visual system is Artix dark: near-black surfaces, restrained glass, blue as
the primary accent, and green for healthy/active state. The original Quickshell
bar combines workspaces, the active application, music, calendar/time, Wi-Fi,
Bluetooth, battery, notifications, and CPU/memory/GPU rings in a single solid
surface. Waybar is installed as a recovery fallback if Quickshell exits.

## This machine's profile

- Intel Arrow Lake-S graphics for the internal `eDP-1` display
- NVIDIA RTX 5090 Mobile for the `DP-3` ultrawide
- `eDP-1`: 3840×2400 at 120 Hz and 2× scale
- `DP-3`: 3440×1440 at 120 Hz and 1× scale
- NVIDIA Open DKMS 610 with DRM modesetting and the Zen kernel headers

The session launcher detects DRM cards at login and places NVIDIA first in
`AQ_DRM_DEVICES`, while retaining Intel for the internal panel. Software
cursors are enabled for reliable movement across the two GPUs.

## Install

```bash
cd ~/storage/github/blade-hyprland
./install.sh --all
./scripts/doctor.sh
```

The installer uses only official Arch repositories. Existing destination files
are backed up under `~/.local/state/blade-hyprland-backups/` before replacement.
It does not remove packages, alter Plasma, change the SDDM theme, or restart the
display manager.

After installation, perform a full reboot. In SDDM, open the session selector
and choose **Blade Hyprland**. Choose **Plasma (Wayland)** any time you want to
return to KDE.

## Essential shortcuts

| Shortcut | Action |
|---|---|
| `Super` + `Space` | Application launcher |
| `Super` + `Return` | Konsole |
| `Super` + `E` | Dolphin |
| `Super` + `B` | Zen Browser |
| `Super` + `Q` | Close the focused window |
| `Super` + `L` | Lock |
| `Super` + `1`…`0` | Switch workspace |
| `Super` + `Shift` + `1`…`0` | Move window to workspace |
| `Super` + `V` | Clipboard history |
| `Print` | Select an area and annotate it |
| `Super` + `Shift` + `M` | Exit the Hyprland session |

## Recovery

If the Quickshell bar fails, the session supervisor starts the matching Waybar
fallback. `Super` + `Space`, `Super` + `Return`, and the other compositor
bindings work independently of either bar.

To inspect the setup without changing it:

```bash
./install.sh --all --dry-run
./tests/smoke.sh
```

The hybrid-GPU decisions are documented in [docs/NVIDIA.md](docs/NVIDIA.md).

## License

Source-available, not open source: free for noncommercial use, no AI training, and no rights for Anthropic, OpenAI, Google or Meta. See [LICENSE](LICENSE). Versions published before this change stay under the MIT License.
