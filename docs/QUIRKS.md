# System Quirks & Optional Workarounds

This document tracks **conditional OS, driver, and hardware workarounds** that are intentionally **not** enforced globally by `chezmoi` or bundled into core Architecture Decision Records (ADRs).

Apply a workaround here **only** if a specific machine or peripheral exhibits the described symptom. Every entry records how to apply, verify, and cleanly revert it.

---

## 1. Bluetooth Headset Volume Jumps or Stuck Volume (WirePlumber 0.5+)

- **Applies to:** Machines using PipeWire + WirePlumber 0.5+ (`wireplumber --version`) with Bluetooth headsets/earbuds that misbehave with AVRCP absolute hardware volume.
- **Symptom:** Changing volume on Bluetooth headphones causes sudden jumps (0% → 100%), unresponsive desktop volume sliders, or volume resetting upon reconnect.
- **Cause:** PipeWire's `bluez5` SPA plugin enables hardware/absolute volume (`bluez5.enable-hw-volume`) by default, which some Bluetooth devices implement inconsistently.

### Optional Fix (Per-User, Reversible)

Create `~/.config/wireplumber/wireplumber.conf.d/80-bluez-volume.conf` using WirePlumber 0.5 SPA-JSON syntax:

```bash
mkdir -p ~/.config/wireplumber/wireplumber.conf.d
cat <<'EOF' > ~/.config/wireplumber/wireplumber.conf.d/80-bluez-volume.conf
monitor.bluez.properties = {
  bluez5.enable-hw-volume = false
}
EOF
systemctl --user restart wireplumber
```

### Verify
```bash
systemctl --user status wireplumber --no-pager
wpctl status
```
Reconnect your Bluetooth headset and confirm smooth, linear volume adjustments from the desktop slider or media keys.

### Revert
```bash
rm -f ~/.config/wireplumber/wireplumber.conf.d/80-bluez-volume.conf
systemctl --user restart wireplumber
```

---

## 2. NVIDIA GTX 1050 Ti (Pascal) on Fedora 45 (`nouveau` vs `akmod-nvidia`)

- **Applies to:** `desktop` profile (`NVIDIA GeForce GTX 1050 Ti`, Pascal architecture).
- **Symptom:** Installing RPM Fusion's `akmod-nvidia` (620.x branch on Fedora 45) fails to drive the GPU or falls back to software rendering.
- **Cause:** NVIDIA's 620.x driver series drops support for Pascal-generation GPUs.

### Guidance
- **Do not install `akmod-nvidia`** on this machine; remain on the in-kernel **`nouveau`** + Mesa stack (works out of the box with Wayland/GNOME and Hyprland).

### Verify
```bash
lspci -k | grep -A 3 -iE 'vga|3d'
```
Expected: `Kernel driver in use: nouveau`.

---

## 3. Expected Fedora 45 & Shell Transition Behaviors

- **`Warning: Pending offline transaction has been invalidated` during `dnf install`:** Harmless on Fedora Workstation. GNOME Software had staged an offline update in the background, and `dnf5` invalidated it to avoid transaction conflicts.
- **New terminals still open `bash` immediately after `chsh -s /usr/bin/zsh`:** Expected until you log out and back in (or reboot), because the active desktop session caches `SHELL=/bin/bash` at login. Verify the account shell changed with `getent passwd "$USER"`.
