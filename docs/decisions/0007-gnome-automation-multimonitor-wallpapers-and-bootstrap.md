# 0007: GNOME Workstation Automation, Multi-Monitor Wallpapers, Avatar & One-Command Bootstrap

- **Status:** Accepted
- **Date:** 2026-12-29
- **Block:** Block 6

## Context

After refocusing this repository strictly on **Fedora Workstation (GNOME)**, two remaining workflows were still manual:

1. **GNOME desktop appearance & identity:** setting dark mode, typography, profile avatar (GNOME Shell + GDM login screen), accent color synchronization with `theme-switch`, and displaying **different wallpapers per monitor** when 2+ displays are connected.
2. **Fresh-machine reproduction & daily sync:** `docs/INSTALL.md` recorded every command chronologically, but running all steps on a fresh machine (or syncing newly added packages/assets) still required copying multiple commands manually.

## Decision

1. **Native multi-monitor GNOME wallpapers without Shell extensions (`~/.local/bin/wallpaper-apply`):**
   - Vanilla GNOME's `org.gnome.desktop.background` schema exposes a single `picture-uri` / `picture-uri-dark` pair, with `picture-options = 'spanned'` stretching one image across the combined display bounding box.
   - `wallpaper-apply` queries GNOME Mutter's live logical display layout over session D-Bus (`org.gnome.Mutter.DisplayConfig.GetCurrentState`), handles mixed resolutions, rotations, and fractional scaling (e.g., `1.25×`), and:
     - **1 monitor (or 1 wallpaper):** sets `picture-options = 'zoom'` pointing directly at the primary wallpaper.
     - **2+ monitors with 2+ wallpapers:** composites one center-cropped (`ImageOps.fit`, `LANCZOS`) wallpaper per monitor (sorted left-to-right) using `python3-pillow` into a cache-busted JPEG under `~/.local/state/theme/wallpaper-spanned-<hash>.jpg` and sets `picture-options = 'spanned'`.
   - A lightweight user systemd unit (`gnome-wallpaper-watcher.service`) runs `wallpaper-apply --watch`, subscribing to Mutter's `MonitorsChanged` D-Bus signal (zero polling, 800 ms debounce) so plugging or unplugging a monitor re-applies the right layout automatically.

2. **Rootless GNOME & GDM user avatar automation (`~/.local/bin/avatar-apply`):**
   - Stores a square 512×512 center-cropped avatar at `~/.local/share/avatars/tetsuo.jpg`.
   - Updates AccountsService via system D-Bus (`org.freedesktop.Accounts.User.SetIconFile`), which copies the icon into `/var/lib/AccountsService/icons/$USER` with proper permissions and SELinux context **without requiring `sudo`**, plus refreshes `~/.face` as a fallback.

3. **Live theme integration (`theme-switch` ↔ GNOME):**
   - Each theme under `home/dot_config/themes/<name>/` defines `gnome.conf` (`GNOME_COLOR_SCHEME`, `GNOME_ACCENT_COLOR`, and `GNOME_WALLPAPERS`).
   - Switching themes (`theme tokyo-night` ↔ `theme eva-01`) now updates GNOME's accent color (`blue` ↔ `purple`), dark mode, and single/multi-monitor wallpapers live alongside Kitty, Starship, Zsh, and Neovim — with zero `chezmoi diff` drift.

4. **Declarative GNOME settings & `chezmoi` `run_onchange_` automation:**
   - `home/dot_config/gnome/executable_settings.sh.tmpl` applies idempotent `gsettings` tailored to `{{ .profile }}` (`desktop` vs `laptop`) and `{{ .keyboard_layout }}`.
   - `home/run_onchange_after_apply-gnome.sh.tmpl` (guarded by `{{ if .modules.gnome }}`) automatically re-applies settings, avatar, watcher service, and active wallpapers whenever any tracked GNOME asset or script changes.

5. **Single-command idempotent bootstrap (`scripts/bootstrap-fedora.sh`):**
   - Reads directly from `packages/fedora/{core,copr,flatpak,external}.txt` (zero duplicated package lists), installs Nerd Fonts, initializes/applies `chezmoi`, enables Docker, switches default shell to `zsh`, and headlessly syncs Neovim plugins (`lazy.nvim`).
   - Daily updates require only `chezmoi update --verbose` (`czu`) or `dotfiles-sync`.

## Alternatives Considered

- **GNOME Shell extensions (e.g. Multi Monitors / Walkpaper) or HydraPaper Flatpak:** GNOME Shell extensions frequently break across major Fedora releases (e.g. GNOME 51 on Fedora 45), and HydraPaper requires an extra GUI dependency. A ~220-line Python script using built-in Mutter D-Bus + `python3-pillow` has zero Shell extension fragility and integrates directly with `theme-switch`.
- **Copying directly to `/var/lib/AccountsService/icons/$USER` via `sudo`:** Requires root privileges during `chezmoi apply` and manual SELinux relabeling (`restorecon`). AccountsService D-Bus handles both cleanly as the unprivileged user.
- **Hardcoding package names inside `bootstrap-fedora.sh`:** Would drift from `packages/fedora/*.txt`; parsing the manifests directly keeps them the single source of truth.

## Consequences

### Positive
- Full fresh-machine setup or full system sync runs in a single idempotent command.
- Connecting or disconnecting a second monitor dynamically adapts between single-monitor `zoom` and dual-monitor `spanned` wallpapers with zero manual intervention.
- `theme eva-01` / `theme tokyo-night` unify terminal, editor, prompt, GNOME accent color, and wallpapers in under a second.
- All generated spanned images live in `~/.local/state/theme/`, keeping `chezmoi diff` completely clean.

### Trade-offs / Risks
- Adds `python3-pillow` to `packages/fedora/core.txt` (already widely available on Fedora and Arch) and ~1.45 MB of curated JPEG assets under `home/dot_local/share/`.
- If personal/private photos are later added, the repository should either be switched to private or those paths moved to local `chezmoi.toml` data outside Git.

## Verification

- `chezmoi apply --verbose` deploys GNOME scripts, assets, watcher unit, and executes `run_onchange_after_apply-gnome.sh` cleanly.
- `theme eva-01` switches GNOME `accent-color` to `purple` and updates wallpaper; `theme tokyo-night` restores `blue` and primary wallpaper.
- `systemctl --user is-active gnome-wallpaper-watcher.service` returns `active`.
- `chezmoi diff` remains empty after switching themes.
