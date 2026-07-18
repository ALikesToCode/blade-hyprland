# NVIDIA and hybrid graphics

This Blade uses two DRM devices: NVIDIA renders the `DP-3` ultrawide and Intel
renders the internal `eDP-1` panel. The SDDM session wrapper discovers cards
from `/sys/class/drm`, places the NVIDIA device first in `AQ_DRM_DEVICES`, then
retains every other card so Hyprland can drive both outputs.

The wrapper also exports the NVIDIA GLX and VA-API selectors. It intentionally
does not set the older `GBM_BACKEND` or disable explicit synchronization;
driver 610 and Hyprland 0.55 use the current GBM and explicit-sync paths.
Software cursors remain enabled in `30-appearance.conf` because they are the
more reliable choice when a pointer crosses GPUs.

The boot command line already contains:

```text
nvidia_drm.modeset=1
```

No bootloader or initramfs files are changed by this repository. Run the doctor
after kernel or driver updates:

```bash
./scripts/doctor.sh
```

If it reports different NVIDIA kernel-module and userspace versions, reboot
before selecting Blade Hyprland in SDDM.
