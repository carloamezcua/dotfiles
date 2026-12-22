# Cheatsheet & Self-Contained Field Guide

Living hands-on reference covering how this repository works, daily workflows, keyboard shortcuts, and quick verification tests. Updated incrementally with every block.

---

## Mental Model: The 3 Key Locations

| Location | Role | Tracked in Git? |
| :--- | :--- | :--- |
| `~/.local/share/chezmoi` *(symlinked at `~/Proyectos/dotfiles`)* | **Source repository** (templates, docs, ADRs, package manifests) | **Yes** (public GitHub repo) |
| `~/.config/chezmoi/chezmoi.toml` | **Machine-local data** (`profile`, `distro`, personal `git.name` / `git.email`, active modules) | **No** (private & local only) |
| `$HOME` (`~/.gitconfig`, `~/.zshrc`, `~/.config/...`) | **Live active files** read by your programs, rendered by `chezmoi apply` | **No** (generated target) |

### Daily Edit Workflow
```bash
# 1. Edit a managed config (either via chezmoi or directly under ~/Proyectos/dotfiles/home/)
chezmoi edit ~/.zshrc

# 2. Preview exact changes before touching $HOME
chezmoi diff

# 3. Apply changes to $HOME
chezmoi apply --verbose

# 4. Commit atomically from the repo
cd ~/Proyectos/dotfiles && git status -sb
```

---

## chezmoi (Dotfiles Management)

| Command | Description |
| :--- | :--- |
| `chezmoi status` | Show files whose target state in `$HOME` differs from the source repo |
| `chezmoi diff` | Preview exact line-by-line changes before applying |
| `chezmoi apply --verbose` | Apply templates and source files to `$HOME` |
| `chezmoi edit <target>` | Edit the source file corresponding to a target path (e.g. `chezmoi edit ~/.gitconfig`) |
| `chezmoi re-add` | Pull live edits made directly in `$HOME` back into the source repo |
| `chezmoi cd` | Open a subshell inside the source repository (`~/.local/share/chezmoi`) |
| `chezmoi data` | Inspect active template variables (`profile`, `distro`, `modules`, etc.) |
| `chezmoi init` | Re-evaluate `.chezmoi.toml.tmpl` to refresh local machine configuration |
| `chezmoi doctor` | Run diagnostics on `chezmoi` setup and dependencies |

**Quick verification test (Block 0 — Foundation):**
```bash
chezmoi doctor && chezmoi data && chezmoi diff
```
Expected: no doctor errors, `profile`/`distro`/`modules` populated in `chezmoi data`, and empty `chezmoi diff`.

---

## Git & GitHub CLI (`gh`)

| Command | Description |
| :--- | :--- |
| `gh auth login` | Authenticate GitHub CLI and configure Git credentials |
| `gh auth status` | Verify active GitHub authentication |
| `gh repo view --web` | Open the current repository in the browser |
| `git status -sb` | Compact branch and working-tree status |
| `git log --oneline --graph -n 15` | Clean visual history of recent commits |

**Quick verification test (Block 0 — Git & GitHub CLI):**
```bash
gh auth status && git config --list --show-origin | grep -E 'user\.|credential'
```
Expected: authenticated `github.com` account and Git identity/credential helper loaded from `~/.gitconfig`.

### Commit Convention (Atomic Conventional Commits — English)

Every commit must represent **one atomic, focused change** using `<type>(<scope>): <imperative description>`:

| Prefix | When to use |
| :--- | :--- |
| `feat(<tool>):` | Add a new configuration, keybind, or capability (e.g. `feat(kitty): ...`) |
| `fix(<tool>):` | Fix a broken setting, template, or hardware quirk |
| `chore(packages):` / `chore(chezmoi):` | Update package manifests, `chezmoi` scaffolding, or ignore rules |
| `refactor(<tool>):` | Restructure existing config without changing behavior |
| `docs(adr):` / `docs(roadmap):` / `docs(cheatsheet):` | Add ADRs, update roadmap status, or document shortcuts |

---

## Kitty (Terminal)

| Shortcut / Action | Description |
| :--- | :--- |
| `Ctrl+Shift+T` | Open a new tab in the current working directory |
| `Ctrl+Shift+Enter` | Open a new OS window in the current working directory |
| `Ctrl+Shift+D` / `Ctrl+Shift+S` | Split pane horizontally / vertically (same directory) |
| `Ctrl+Shift+M` | Toggle maximize/restore for the active pane (`stack` layout) |
| `Alt+Shift+Arrows` | Move focus between split panes |
| `Alt+1` .. `Alt+5` | Jump directly to tab 1–5 |
| `Ctrl+Shift+A` then `m` / `l` / `1` / `d` | Increase, decrease, set opaque (`1`), or reset background opacity |
| Select text / Right-click | Copy selection to clipboard automatically / Paste from clipboard |

**Quick verification test (Block 1 — Font & Kitty):**
```bash
fc-list : family | grep -i "JetBrainsMono Nerd Font" | head -n 3 && kitty --version
printf '\ue0b0 \ue0a0 \uf015 \uf120  -> != ===\n'
```
Interactive checks in **Kitty**: confirm Tokyo Night colors, Nerd Font icons and ligatures (`-> != ===`), select text to auto-copy and right-click to paste, open a tab (`Ctrl+Shift+T`), and split a pane (`Ctrl+Shift+D`).

---

## Zsh & Modern CLI

| Shortcut / Command | Description |
| :--- | :--- |
| `Right arrow` | Accept inline autosuggestion from history |
| `Up` / `Down` | Search history matching what you already typed |
| `Ctrl+R` | Fuzzy-search command history with `fzf` |
| `Ctrl+T` / `Alt+C` | Fuzzy-find file to insert / Fuzzy-`cd` into subdirectory (`fzf`) |
| `z <name>` / `zi` | Jump to a frequent directory (`zoxide`) / interactive picker |
| `ls` / `ll` / `la` / `lt` | Modern listing & tree view with Nerd Font icons and Git status (`eza`) |
| `bat <file>` | View file with syntax highlighting and paging |
| `rg <pattern>` / `fd <name>` | Fast recursive content search (`ripgrep`) / file search (`fd-find`) |
| `btop` / `fastfetch` | Interactive system monitor / quick system summary |
| `gs` / `gd` / `gl` | Short Git aliases (`status -sb`, `diff`, `log --oneline --graph`) |
| `czs` / `czd` / `cza` / `czcd` | Short `chezmoi` aliases (`status`, `diff`, `apply --verbose`, `cd`) |

**Quick verification test (Block 2 — Zsh, Starship & Modern CLI):**
```bash
zsh --version && starship --version && which agy && fastfetch && ll ~/Proyectos/dotfiles
```
Interactive checks in **Zsh**: confirm the 2-line Tokyo Night Starship prompt, inline autosuggestions (`Right arrow`), live syntax highlighting, `Ctrl+R` fuzzy history search (`fzf`), and directory jumping (`z dotfiles`).

---

## Neovim (Modular Lua Editor)

> **Built-in help inside Neovim:** press `<Space>?` (or run `:Cheatsheet`) anytime to open a floating quick reference right inside the editor. Press `<Space>` and pause ~300 ms for `which-key`, or `<Space>fk` to fuzzy-search all keymaps.

### Survival Basics (First-Time Quickstart)

| Key / Command | What it does |
| :--- | :--- |
| `i` / `a` / `o` | Enter **Insert mode** (before cursor / after cursor / new line below) |
| `<Esc>` | Return to **Normal mode** (and clear search highlight) |
| `v` / `V` | Enter **Visual mode** (select characters / select whole lines) |
| `<Space>w` (or `:w`) | Save current file |
| `<Space>q` (or `:q`) | Quit current window (`:q!` quits **without** saving) |
| `u` / `Ctrl+r` | Undo / Redo |
| `h` `j` `k` `l` *(or arrows)* | Move Left / Down / Up / Right |
| `w` / `b` | Jump to next word / previous word |
| `0` / `$` | Jump to start of line / end of line |
| `gg` / `G` | Jump to top of file / bottom of file |
| `/text` then `n` / `N` | Search forward, then jump to next / previous match |
| `yy` / `dd` / `p` | Copy (yank) line / Cut (delete) line / Paste below |
| `x` / `ciw` | Delete single character / Change whole word under cursor |

### Custom Dotfiles Shortcuts (`<Space>` = Leader)

| Shortcut / Command | Description |
| :--- | :--- |
| `<Space>?` / `:Cheatsheet` | Open the built-in floating Neovim cheatsheet (`q` or `Esc` to close) |
| `<Space>w` / `<Space>q` | Save current file / Quit current window |
| `<Space>e` | Open built-in file explorer (`netrw`: `Enter` opens, `-` goes up) |
| `<Esc>` | Clear active search highlight |
| `Ctrl+h` / `j` / `k` / `l` | Move focus between split windows |
| `Ctrl+Arrows` | Resize active split window |
| `<Space>sv` / `<Space>sh` / `<Space>se` / `<Space>sx` | Split vertically / horizontally / equalize / close split |
| `Shift+h` / `Shift+l` / `<Space>bd` | Previous buffer / Next buffer / Close current buffer |
| `<` / `>` *(Visual)* | Indent left / right while keeping selection |
| `J` / `K` *(Visual)* | Move selected lines down / up |
| `<Space>ff` / `<Space>fg` | Fuzzy find files (`fd`) / Live grep across project (`rg`) |
| `<Space>fb` / `<Space>fr` / `<Space>fc` | Open buffers / Recent files / Neovim config files |
| `<Space>fk` / `<Space>/` / `<Space>fh` | Search all keymaps / Search current buffer / Help tags |
| `]h` / `[h` | Jump to next / previous Git hunk (`gitsigns`) |
| `<Space>gp` / `<Space>gr` / `<Space>gb` | Preview hunk / Reset hunk / Blame current line |
| `<Space>cd` | Show line diagnostics in a floating window |
| `:Lazy` / `:Lazy sync` | Inspect or update plugins on demand |

**Quick verification test (Block 3 — Neovim):**
```bash
nvim --version | head -n 1
zsh -lc 'echo "EDITOR=$EDITOR VISUAL=$VISUAL"'
nvim --headless "+lua assert(vim.g.colors_name == 'tokyonight-night'); assert(vim.o.clipboard == 'unnamedplus'); print('OK: plugins=' .. #require('lazy').plugins())" +qa
```
Interactive checks (`nvim ~/Proyectos/dotfiles/README.md`):
1. Confirm Tokyo Night transparent background (matching Kitty) and the `lualine` bar at the bottom.
2. Press `<Space>` → confirm `which-key` pops up with your groups (`Find`, `Git`, `Buffer`, `Splits`).
3. Press `<Space>ff` (find files) and `<Space>fg` (live grep) → press `<Esc>` to close.
4. Press `yy` on a line → confirm brief yank highlight and run `wl-paste` in another tab to verify Wayland clipboard sync.
5. Make a temporary edit → confirm a `gitsigns` bar appears in the left gutter, then press `u` to undo and `:q` to exit.

---

## Core Applications (`Obsidian` & `Docker Engine`)

| Command / Alias | Description |
| :--- | :--- |
| `flatpak run md.obsidian.Obsidian` | Launch Obsidian from terminal |
| `flatpak update` | Update Obsidian and all installed Flatpak apps |
| `dps` | Compact running containers table (`docker ps --format ...`) |
| `dc` / `dcu` / `dcd` / `dcl` | `docker compose` / `up -d` / `down` / `logs -f` |
| `docker system df` | Check disk space used by images, containers, and volumes |
| `docker system prune` | Clean up stopped containers, unused networks, and dangling images |
| `sudo systemctl status docker` | Check Docker daemon service health |

**Quick verification test (Block 4 — Obsidian & Docker Engine):**
```bash
flatpak list --app | grep -i obsidian
docker --version && docker compose version
systemctl is-active docker && getent group docker
```
Test container execution without `sudo` (if you just ran `usermod -aG docker`, run `newgrp docker` once or log out and back in first):
```bash
docker run --rm hello-world && dps
```
Expected: Obsidian listed in Flatpak, Docker daemon `active`, your user listed in group `docker`, and `hello-world` runs cleanly without `sudo`.

---

## Live Theme Switcher (`Tokyo Night` ↔ `EVA-01`)

| Command / Action | Description |
| :--- | :--- |
| `theme` (or `theme-switch`) | Open interactive `fzf` theme picker |
| `theme eva-01` | Switch live to soft-dark **Neon Genesis Evangelion Unit-01** palette |
| `theme tokyo-night` | Switch live back to **Tokyo Night (Night)** palette |
| `theme --toggle` (`-t`) | Toggle to the next available theme in one shot |
| `theme --list` / `theme --current` | List installed themes / Show currently active theme |
| `:ThemeReload` *(inside Neovim)* | Manually reload the active theme (open Neovim windows also hot-reload via `SIGUSR1`) |

**Quick verification test (Block 5 — Live Theme Engine):**
```bash
theme --list
theme eva-01 && grep '^palette =' ~/.local/state/theme/starship.toml
nvim --headless "+lua assert(vim.g.dotfiles_theme == 'eva-01'); print('OK: ' .. vim.g.dotfiles_theme)" +qa
theme --toggle && chezmoi diff
```
Interactive check in **Kitty**: open `nvim ~/Proyectos/dotfiles/README.md` in one pane (`Ctrl+Shift+S` to split), then run `theme eva-01` in the other pane — both Kitty, the next Starship prompt, `Ctrl+R` (`fzf`), and the already-open Neovim window switch live immediately with zero `chezmoi diff`.

---

## Hyprland (Tiling Wayland Window Manager)

> **Dual-session safety:** GNOME stays untouched in GDM (bottom-right gear icon at login). Press **`Super + Shift + E`** anytime to exit Hyprland back to GDM.

| Shortcut | Action |
| :--- | :--- |
| `Super + Enter` | Open **Kitty** terminal |
| `Super + Q` | Close active window |
| `Super + Arrows` | Move focus between tiled windows |
| `Super + Shift + Arrows` | Move active window in direction |
| `Super + 1` .. `9`, `0` | Switch to workspace `1`–`10` |
| `Super + Shift + 1` .. `9`, `0` | Move active window to workspace `1`–`10` |
| `Super + F` | Toggle fullscreen |
| `Super + V` | Toggle floating mode |
| `Super + J` | Toggle horizontal/vertical split orientation |
| `Super + S` / `Super + Shift + S` | Toggle scratchpad / send active window to scratchpad |
| `Super + T` | Toggle active theme live (`Tokyo Night` ↔ `EVA-01`) |
| `Super + Left-Drag` / `Right-Drag` | Move / resize window with mouse |
| `Super + Shift + E` | Exit Hyprland cleanly back to GDM login screen |

**Quick verification test (Block 6 — Hyprland Core):**
```bash
hyprland --version | head -n 1
ls /usr/share/wayland-sessions/
Hyprland --verify-config -c ~/.config/hypr/hyprland.lua
chezmoi diff
```
Expected: both `gnome.desktop` and `hyprland.desktop` exist, `Hyprland --verify-config` prints `config ok`, and `chezmoi diff` is empty. Then log out → pick **Hyprland** in GDM → test `Super + Enter`, `Super + Arrows`, `Super + T`, `Super + Q`, and `Super + Shift + E`.

---

*(Waybar, Fuzzel, Mako, and Wayland session sections will be appended here as Blocks 7–8 are completed.)*
