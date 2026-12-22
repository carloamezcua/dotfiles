# 0007: Adopt Hyprland 0.57+ Native Lua Config in Dual-Session Mode (GNOME Fallback + `nouveau`)

- **Status:** Accepted
- **Date:** 2026-12-22
- **Block:** Block 6

## Context

We want a fast, keyboard-driven Wayland tiling window manager (**Hyprland**) that:

1. Runs alongside **GNOME Workstation** in **dual-session mode** (GDM lets you choose `GNOME` or `Hyprland` at login without removing or altering GNOME).
2. Works reliably on **Fedora 45** across both hardware baselines:
   - `desktop`: Intel i5-9400 + **NVIDIA GeForce GTX 1050 Ti (Pascal)** running on the in-kernel **`nouveau`** driver (because RPM Fusion `akmod-nvidia` 620.x drops Pascal GPUs; see `docs/QUIRKS.md`).
   - `laptop`: HUAWEI `MCLG-XX` (Intel UHD, `eDP-1` 1920×1200 @ `1.25×`, `HDMI-A-1` 1920×1080 @ `1.25×`, I2C touchpad with `tap-to-click` and 3-finger swipe).
3. Integrates natively with our **live multi-theme engine** (`theme-switch` from Block 5) so switching between `tokyo-night` and `eva-01` updates Hyprland window borders and shadows live without `chezmoi` drift.

## Decision

1. **Install Hyprland from the actively maintained `lionheartp/Hyprland` COPR** (recorded in `packages/fedora/copr.txt`), installing `hyprland` (`0.57.2`), `xdg-desktop-portal-hyprland` (`1.5.0`), and `hyprpolkitagent` (`0.2.0`), plus `xdg-desktop-portal-gtk` (`1.15.3`, recorded in `packages/fedora/desktop.txt`) from official Fedora repos for Flatpak/GTK dialogs.
2. **Use Hyprland 0.57's native Lua configuration (`home/dot_config/hypr/hyprland.lua.tmpl`)**:
   - Aligns directly with the repository's Lua stack (alongside Neovim) and enables offline config validation via `Hyprland --verify-config`.
   - Adapts monitors, fractional scaling (`1.25×`), and touchpad/gesture settings automatically using `chezmoi`'s `.profile` (`desktop` vs `laptop`) and `.keyboard_layout` (`es`).
   - Leaves proprietary NVIDIA environment overrides (`LIBVA_DRIVER_NAME=nvidia`, `GBM_BACKEND=nvidia-drm`, etc.) **unset**, since the GTX 1050 Ti runs on `nouveau` + Mesa.
   - Starts `hyprpolkitagent` cleanly via `systemctl --user start hyprpolkitagent.service || /usr/libexec/hyprpolkitagent`.
3. **Connect Hyprland directly to `theme-switch`**:
   - Add `home/dot_config/themes/tokyo-night/hyprland.lua` and `home/dot_config/themes/eva-01/hyprland.lua`.
   - `hyprland.lua` loads `~/.local/state/theme/hyprland.lua` via `dofile()`, and `Super + T` invokes `theme-switch --toggle` (which reloads Hyprland borders, Kitty, Starship, Zsh, and Neovim simultaneously).

## Alternatives Considered

- **`solopasha/hyprland` COPR:** Historically the default Fedora COPR, but stalled on newer Fedora releases (43–45) with `libdisplay-info` / soname mismatches. `lionheartp/Hyprland` actively targets Fedora 44/45 and Rawhide.
- **Legacy `hyprland.conf` INI syntax:** Still familiar from older tutorials, but Hyprland 0.57 ships native Lua (`hyprland.lua`) as its canonical format, which also makes dynamic `dofile()` theme loading trivial and type-checked against `/usr/share/hypr/stubs/hl.meta.lua`.
- **Replacing GNOME entirely:** Unnecessary risk; keeping GNOME intact in GDM guarantees an immediate fallback session if any future Fedora update temporarily breaks a COPR package.

## Consequences

### Positive
- Zero-risk dual-session transition: switch freely between `GNOME` and `Hyprland` from the GDM gear icon at login.
- Offline configuration verification (`Hyprland --verify-config`) catches syntax or API errors before ever leaving GNOME.
- One-keypress live theme toggling (`Super + T`) across Hyprland borders, Kitty, Starship, Zsh, and Neovim.

### Trade-offs / Risks
- Depends on a curated COPR (`lionheartp/Hyprland`) until Fedora packages Hyprland officially; mitigated by keeping GNOME as a permanent fallback.
- Block 6 intentionally ships only the core compositor + Kitty (`Super + Enter`) without a status bar or GUI launcher yet; Waybar, Fuzzel, and Mako follow cleanly in Block 7.

## Verification

- `hyprland --version` reports `Hyprland 0.57.2`.
- `ls /usr/share/wayland-sessions/` lists both `gnome.desktop` and `hyprland.desktop`.
- `Hyprland --verify-config -c ~/.config/hypr/hyprland.lua` prints `config ok` under both `tokyo-night` and `eva-01` themes.
- `chezmoi diff` is empty.
- Log out of GNOME → select **Hyprland** in GDM → test `Super + Enter` (Kitty), `Super + Arrows` (focus), `Super + T` (live theme toggle), `Super + Q` (close), and `Super + Shift + E` (return cleanly to GDM).
