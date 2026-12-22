# Fresh-Machine Installation Guide (Fedora 45)

This guide records **every exact command executed in chronological order** to reproduce this setup from a clean Fedora Workstation installation—no hidden steps, no guesswork, and nothing left out of order.

Updated incrementally as each block in [`docs/ROADMAP.md`](ROADMAP.md) is completed and verified.

---

## Prerequisites

- Fresh **Fedora Linux 45 (Workstation Edition)** installation updated with `sudo dnf upgrade --refresh`.
- Working internet connection and a user account with `sudo` privileges.

---

## Step 1 — Foundation (`chezmoi` + `gh`) *(Block 0)*

1. Install `chezmoi` and the GitHub CLI:
   ```bash
   sudo dnf install -y chezmoi gh
   ```
2. Authenticate GitHub CLI (select `GitHub.com` → `HTTPS` → `Yes` to authenticate Git → `Login with a web browser`):
   ```bash
   gh auth login
   ```
3. Initialize `chezmoi` from this repository (prompts once for machine profile `desktop`/`laptop`, local `git.name`, `git.email`, and active desktop modules; stored locally in `~/.config/chezmoi/chezmoi.toml`, outside Git):
   ```bash
   chezmoi init carloamezcua
   ```
4. *(Optional convenience)* Create a symlink inside `~/Proyectos` pointing to the canonical `chezmoi` source directory:
   ```bash
   mkdir -p ~/Proyectos
   ln -sfn ~/.local/share/chezmoi ~/Proyectos/dotfiles
   ```
5. Preview and apply managed files (`~/.gitconfig`):
   ```bash
   chezmoi diff
   chezmoi apply --verbose
   ```
6. **Verify:**
   ```bash
   chezmoi doctor
   git config --list --show-origin
   ```

---

## Step 2 — Typography & Terminal (`JetBrainsMono Nerd Font` + `Kitty`) *(Block 1)*

1. Install `kitty` from official Fedora repositories:
   ```bash
   sudo dnf install -y kitty
   ```
2. Install **JetBrainsMono Nerd Font** into `~/.local/share/fonts/JetBrainsMonoNerdFont/` using the idempotent helper script:
   ```bash
   ~/.local/share/chezmoi/scripts/install-fonts.sh
   ```
3. Apply `kitty` configuration (if not already applied in Step 1):
   ```bash
   chezmoi diff
   chezmoi apply --verbose
   ```
4. **Verify:**
   ```bash
   fc-list : family | grep -i "JetBrainsMono Nerd Font"
   kitty --version
   ```
   Launch **Kitty** and confirm Tokyo Night colors, Nerd Font glyphs (`printf '\ue0b0 \ue0a0 \uf015 \uf120  -> != ===\n'`), copy-on-select, right-click paste, and tabs (`Ctrl+Shift+T`).

---

## Step 3 — Modular Shell, Prompt & Modern CLI (`Zsh` + `Starship`) *(Block 2)*

1. Install `zsh`, native Fedora Zsh plugins, and modern CLI utilities:
   ```bash
   sudo dnf install -y \
     zsh zsh-autosuggestions zsh-syntax-highlighting \
     fzf zoxide eza bat ripgrep fd-find btop fastfetch
   ```
2. Enable the curated COPR repository for `starship` and install it:
   ```bash
   sudo dnf copr enable -y atim/starship
   sudo dnf install -y starship
   ```
3. Set `zsh` as the default login shell:
   ```bash
   chsh -s /usr/bin/zsh
   ```
4. Apply Zsh and Starship configs (`~/.zshenv`, `~/.zshrc`, `~/.config/zsh/aliases.zsh`, `~/.config/starship.toml`):
   ```bash
   chezmoi diff
   chezmoi apply --verbose
   ```
5. **Verify:**
   Open **Kitty** (log out and back in for `chsh` to apply automatically, or run `zsh` immediately) and confirm:
   - Two-line Tokyo Night Starship prompt
   - Inline autosuggestions (`Right arrow`) and live syntax highlighting
   - `Ctrl+R` fuzzy history search (`fzf`), `ll` (`eza`), `z` (`zoxide`), `fastfetch`, `btop`, and `which agy`

---

## Step 4 — Modular Terminal Editor (`Neovim` in Lua) *(Block 3)*

1. Install `neovim` from official Fedora repositories:
   ```bash
   sudo dnf install -y neovim
   ```
2. Apply the modular Neovim configuration (`~/.config/nvim/init.lua` and `lua/` modules):
   ```bash
   chezmoi diff
   chezmoi apply --verbose
   ```
3. Bootstrap `lazy.nvim` and install the curated plugins non-interactively (or simply launch `nvim` once):
   ```bash
   nvim --headless "+Lazy! sync" +qa
   ```
4. **Verify:**
   Run the automated CLI verification:
   ```bash
   nvim --version | head -n 1
   zsh -lc 'echo "EDITOR=$EDITOR VISUAL=$VISUAL"'
   nvim --headless "+lua assert(vim.g.colors_name == 'tokyonight-night'); assert(vim.o.clipboard == 'unnamedplus'); print('OK: plugins=' .. #require('lazy').plugins())" +qa
   chezmoi diff
   ```
   Then run a quick interactive test inside **Kitty** (`nvim ~/Proyectos/dotfiles/README.md`):
   - Confirm Tokyo Night transparent background (matching Kitty) and the `lualine` status bar at the bottom.
   - Press `Space` and pause ~300 ms → confirm the `which-key` popup lists your shortcut groups (`Find`, `Git`, `Buffer`, `Splits`).
   - Press `Space` then `f` `f` (find files via `fd`) and `Space` then `f` `g` (live grep via `rg`).
   - Press `yy` on any line → confirm brief yank highlight and verify Wayland clipboard sync in another terminal tab with `wl-paste`.
   - Edit a line inside a Git repo → confirm `gitsigns` shows a marker in the left gutter, then undo with `u` and quit with `:q`.

---

## Step 5 — Core Applications (`Obsidian` + `Docker Engine`) *(Block 4)*

1. Enable full (unfiltered) Flathub and install **Obsidian**:
   ```bash
   sudo flatpak remote-modify --enable --no-filter flathub
   flatpak install -y flathub md.obsidian.Obsidian
   ```
2. Add Docker's official Fedora repository and install native **Docker Engine** (no Docker Desktop):
   ```bash
   sudo dnf config-manager addrepo \
     --from-repofile=https://download.docker.com/linux/fedora/docker-ce.repo
   sudo dnf install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
   ```
3. Enable the Docker daemon and add your user to the `docker` group:
   ```bash
   sudo systemctl enable --now docker
   sudo usermod -aG docker "$USER"
   ```
4. **Verify:**
   ```bash
   flatpak list --app | grep -i obsidian
   docker --version && docker compose version
   systemctl is-active docker && systemctl is-enabled docker
   getent group docker
   ```
   To test Docker without `sudo` before logging out and back in, open a subshell with the new group:
   ```bash
   newgrp docker
   docker run --rm hello-world
   ```
   Launch **Obsidian** from the application launcher (or `flatpak run md.obsidian.Obsidian`) and confirm it opens cleanly under Wayland.

---

## Step 6 — Live Multi-Theme Engine (`Tokyo Night` ↔ `EVA-01`) *(Block 5)*

No extra packages are required — this block uses `chezmoi`, Bash, `fzf`, Kitty, Starship, and Neovim already installed in previous steps.

1. Apply the theme catalog, `theme-switch` CLI, and live hooks (`chezmoi` automatically runs `run_onchange_after_init-theme.sh` to initialize `~/.local/state/theme/`):
   ```bash
   chezmoi diff
   chezmoi apply --verbose
   ```
2. **Verify:**
   ```bash
   theme-switch --list
   theme-switch eva-01
   grep '^palette =' ~/.local/state/theme/starship.toml
   nvim --headless "+lua assert(vim.g.dotfiles_theme == 'eva-01'); print('OK: ' .. vim.g.dotfiles_theme)" +qa
   theme-switch --toggle
   chezmoi diff
   ```
   Interactive check in **Kitty**: open `nvim ~/Proyectos/dotfiles/README.md` in one Kitty split, and run `theme eva-01` (or `theme` for the interactive `fzf` picker) in a second split — confirm Kitty, Starship, `fzf` (`Ctrl+R`), and the open Neovim window all switch colors live in under a second with empty `chezmoi diff`.

---

## Step 7 — Hyprland Core (Dual Session alongside GNOME) *(Block 6)*

GNOME remains untouched as a permanent fallback session in GDM.

1. Enable the curated Fedora 45 Hyprland COPR and install core Hyprland + portals + polkit agent:
   ```bash
   sudo dnf copr enable -y lionheartp/Hyprland
   sudo dnf install -y hyprland xdg-desktop-portal-hyprland hyprpolkitagent xdg-desktop-portal-gtk
   ```
2. Apply the native Lua Hyprland config and theme palettes (`~/.config/hypr/hyprland.lua` + `themes/*/hyprland.lua`):
   ```bash
   chezmoi diff
   chezmoi apply --verbose
   ```
3. **Verify (offline before logging out of GNOME):**
   ```bash
   hyprland --version | head -n 1
   ls /usr/share/wayland-sessions/
   Hyprland --verify-config -c ~/.config/hypr/hyprland.lua
   chezmoi diff
   ```
   Expected: `Hyprland 0.57.x`, both `gnome.desktop` and `hyprland.desktop` present, `config ok`, and empty `chezmoi diff`.
4. **Live Dual-Session Test:**
   Log out of GNOME → click your user → select **Hyprland** from the bottom-right gear icon → log in:
   - Press `Super + Enter` → **Kitty** opens with active theme colors.
   - Open a second Kitty (`Super + Enter`) → move focus with `Super + Arrows`, move window with `Super + Shift + Arrows`, toggle fullscreen with `Super + F`, toggle float with `Super + V`.
   - Press `Super + T` → confirm window borders, Kitty, and prompt toggle live between `tokyo-night` and `eva-01`.
   - Close windows with `Super + Q`, and exit back to GDM cleanly with `Super + Shift + E`.

---

*(Steps for Blocks 7–8 — Waybar/Fuzzel/Mako and Wayland Session Essentials — will be appended here in exact order as each block is verified.)*

---

## Expected Behavior & Troubleshooting Notes

- **`Warning: Pending offline transaction has been invalidated` during `dnf install`:** Normal and harmless on Fedora Workstation. It simply means GNOME Software had staged an offline update in the background, and `dnf5` invalidated it to avoid conflicting with your CLI transaction.
- **New terminal windows still open `bash` right after `chsh -s /usr/bin/zsh`:** Normal until you log out and log back in (or reboot), because your current desktop session cached `SHELL=/bin/bash` at login. Until then, run `zsh` to test immediately. Verify the change took effect with `getent passwd "$USER"`.
