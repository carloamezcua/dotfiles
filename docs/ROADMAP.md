# Genesis Plan & Incremental Build Roadmap

> **Started:** 2026-12-22  
> **Origin OS:** Clean Fedora Linux 45 (Workstation Edition, GNOME/Wayland, Btrfs)  
> **Methodology:** Atomic, block-by-block implementation — never install everything at once.

---

## 1. Why This Repository Was Started From Scratch

An earlier Fedora installation on the primary laptop accumulated configurations, duplicated tools (multiple terminals, overlapping container runtimes, mixed color themes, unused framework plugins, and `.bak` backups), and tweaks whose original rationale had been forgotten.

This repository was initialized on a **completely clean Fedora 45 installation** with a single non-negotiable rule:

> **Every piece of configuration must be understood, tested in isolation, and documented before adding the next one.**

---

## 2. Target Hardware & Profile Baselines

These two real machines define the initial `desktop` and `laptop` profiles in `home/.chezmoi.toml.tmpl`:

| Profile | Hardware | CPU / GPU | Display & Input | Key Constraints |
| :--- | :--- | :--- | :--- | :--- |
| **`desktop`** *(build host)* | Custom Desktop (`chassis_type: 3`) | Intel Core i5-9400 / **NVIDIA GTX 1050 Ti (Pascal)** | Fixed desktop display, no battery, `es` keyboard | Stay on **`nouveau`** — RPM Fusion `akmod-nvidia` 620.x drops Pascal GPUs |
| **`laptop`** *(secondary target)* | HUAWEI `MCLG-XX` (`chassis_type: 10`) | Intel Core i5-13420H / **Intel UHD Graphics** | `eDP-1` 1920×1200 @ `1.25×` + `HDMI-A-1` 1920×1080 @ `1.25×`, I2C touchpad, `BAT0` | Fractional scale `1.25`, Mesa Intel driver |

---

## 3. Architectural Commitments Made on Day 0

- **Dotfiles Manager:** `chezmoi` with `.chezmoiroot` set to `home/` so docs, manifests, and scripts stay cleanly separated from `$HOME`.
- **Portability:** First-class Fedora 45 support with clean extension points for **multi-distro** (`packages/arch/` contract) and modular desktop layers.
- **Desktop Philosophy (Stay on GNOME Workstation):** Keep GNOME as the out-of-the-box desktop environment instead of maintaining a separate tiling WM stack, focusing dotfiles complexity strictly on the terminal, shell, editor, core developer apps, and live themes.
- **Cohesive Multi-Theme Identity:** Curated **Orbital Amber** (default), **EVA-01**, **Tokyo Night**, and light **Tokyo Night Day** palettes with instant live switching (`theme-switch` / `Super+Shift+T`), paired with **JetBrainsMono Nerd Font** across every layer.
- **Public-Safe Policy:** Personal Git identity, machine profile, and module toggles live strictly in local `~/.config/chezmoi/chezmoi.toml` (outside Git).
- **Documentation Language & Layers:** English throughout the repository, organized in 3 layers:
  1. `README.md`, `docs/ROADMAP.md`, `docs/INSTALL.md`, `docs/QUIRKS.md`, and `CHEATSHEET.md`
  2. Numbered ADRs in `docs/decisions/`
  3. Inline section comments inside every config file.

---

## 4. Incremental Execution & Commit Protocol

Every block follows the exact same 4-step gate:

1. **Propose:** Review exact packages to install and files to create/modify before executing.
2. **Apply:** Implement *only* the scoped block.
3. **Document:** Add its ADR in `docs/decisions/`, update `packages/fedora/`, and append shortcuts to `CHEATSHEET.md`.
4. **Verify & Commit Atomically:** Run automated checks + manual user test → mark the block complete below → split changes into **atomic Conventional Commits in English** (one focused logical concern per commit, e.g. `chore(packages): ...`, `feat(kitty): ...`, `docs(adr): ...`, `docs(roadmap): ...`).

---

## 5. Build Roadmap

- [x] **Block 0 — Foundation & Repository Architecture** *(completed 2026-12-22)*
  - Packages: `chezmoi`, `gh`
  - Deliverables: `.chezmoiroot`, `README.md`, `docs/ROADMAP.md`, `CHEATSHEET.md`, `packages/` layout, `home/.chezmoi.toml.tmpl`, `home/.chezmoiignore`, `home/dot_gitconfig.tmpl`, `ADR-0001`, GitHub remote setup.
- [x] **Block 1 — Typography & Terminal (`JetBrainsMono Nerd Font` + `Kitty`)** *(completed 2026-12-22)*
  - Deliverables: Nerd Font install, Tokyo Night `kitty.conf` (`copy_on_select`, powerline tabs, cwd-preserving splits, scrollback 10000), `ADR-0002`.
- [x] **Block 2 — Modular Shell, Prompt & Modern CLI (`Zsh` + `Starship`)** *(completed 2026-12-22)*
  - Packages: `zsh`, `zsh-autosuggestions`, `zsh-syntax-highlighting`, `starship` (COPR), `fzf`, `zoxide`, `eza`, `bat`, `ripgrep`, `fd-find`, `btop`, `fastfetch`.
  - Deliverables: `.zshenv`, clean modular `.zshrc` (replacing Oh My Zsh), Tokyo Night `starship.toml`, `ADR-0003`.
- [x] **Block 3 — Modular Terminal Editor (`Neovim` in Lua)** *(completed 2026-12-22)*
  - Packages: `neovim`.
  - Deliverables: Clean, line-commented modular Lua config (`options`, `keymaps`, `autocmds`, built-in `<Space>?` cheatsheet, `lazy.nvim` + 5 curated Tokyo Night plugins), `ADR-0004`.
- [x] **Block 4 — Core Applications (`Obsidian` + `Docker Engine`)** *(completed 2026-12-22)*
  - Deliverables: `Obsidian` (unfiltered Flathub Flatpak + `packages/fedora/flatpak.txt`), `Docker Engine` (`docker-ce` + `docker-compose-plugin`, no Docker Desktop + `packages/fedora/external.txt`), `ADR-0005`. *(Optional OS/hardware workarounds such as the WirePlumber Bluetooth volume fix live separately in `docs/QUIRKS.md`.)*
- [x] **Block 5 — Live Multi-Theme Engine (`Tokyo Night` ↔ `EVA-01`)** *(completed 2026-12-22)*
  - Packages: *(none — zero external dependencies)*
  - Deliverables: Theme catalog (`home/dot_config/themes/{tokyo-night,eva-01}/`), `~/.local/bin/theme-switch` (`theme` alias) with zero `chezmoi` drift via `~/.local/state/theme/`, live hot-reload for Kitty, Starship, Zsh (`fzf`), and Neovim (`SIGUSR1` + `:ThemeReload`), `ADR-0006`.
- [x] **Block 6 — GNOME Automation, Multi-Monitor Wallpapers, Avatar & One-Command Bootstrap** *(completed 2026-12-29)*
  - Packages: `python3-pillow` (added to `packages/fedora/core.txt`).
  - Deliverables: `wallpaper-apply` (native Mutter D-Bus multi-monitor compositor + `--watch` hotplug systemd unit), `avatar-apply` (rootless AccountsService D-Bus + `~/.face`), `gnome.conf` per theme (live accent color + wallpaper sync in `theme-switch`), declarative `gnome/settings.sh.tmpl` + `run_onchange_after_apply-gnome.sh.tmpl`, one-command `scripts/bootstrap-fedora.sh`, `ADR-0007`.
- [x] **Block 7 — Cross-App Theme Expansion (`Orbital Amber`, Light Mode, IDE & GTK Sync)** *(completed 2026-12-29)*
  - Packages: *(none — zero external dependencies)*
  - Deliverables: Self-contained per-theme `nvim.lua`, `vscode.json`, and `gtk.css`; new `orbital-amber` (default) and `tokyo-night-day` (light) themes; `ide-sync` for VS Code & Antigravity IDE; global `Super+Shift+T` GNOME shortcut; Antigravity UI theme plugin under `home/dot_gemini/config/plugins/dotfiles-themes/`; dynamic glob triggers in `run_onchange_after_init-theme.sh.tmpl`, `ADR-0008`.

> **Scope Note (2026-12-22):** A standalone Hyprland/Wayland WM stack was evaluated and intentionally removed to avoid unnecessary maintenance overhead; this repository intentionally stays focused on **Fedora Workstation (GNOME)** + the terminal/editor/theme stack above.
