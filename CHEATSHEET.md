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
| `czs` / `czd` / `cza` / `czu` / `czcd` | Short `chezmoi` aliases (`status`, `diff`, `apply`, `update`, `cd`) |
| `dotfiles-sync` | Run full idempotent Fedora sync (packages + fonts + `chezmoi` + GNOME) |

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

## Live Theme Switcher (`Orbital Amber` / `EVA-01` / `Tokyo Night` / `Tokyo Night Day`)

| Command / Action | Description |
| :--- | :--- |
| `Super+Shift+T` *(GNOME global)* | Cycle to the next theme from any window (`theme-switch --toggle`) |
| `theme` (or `theme-switch`) | Open interactive `fzf` theme picker |
| `theme orbital-amber` | Switch live to **Orbital Amber** (default, tailored for `spacestation01/02`) |
| `theme eva-01` | Switch live to soft-dark **EVA-01** palette |
| `theme tokyo-night` / `theme tokyo-night-day` | Switch live to **Tokyo Night** (dark) or **Tokyo Night Day** (light) |
| `theme --toggle` (`-t`) | Toggle to the next available theme in one shot |
| `theme --refresh` (`-r`) | Re-apply the active theme (GNOME accent, wallpapers, GTK, IDE sync) |
| `theme --list` / `theme --current` | List installed themes / Show currently active theme |
| `ide-sync` | Manually sync VS Code & Antigravity IDE terminal/UI settings with active theme |
| `wp` (`wallpaper-apply --from-theme`) | Manually reapply single/multi-monitor wallpapers for the active theme |
| `avatar-apply [path]` | Apply profile avatar to GNOME & GDM via AccountsService (no `sudo`) |
| `systemctl --user status gnome-wallpaper-watcher` | Inspect the background monitor-hotplug wallpaper watcher |
| `:ThemeReload` *(inside Neovim)* | Manually reload the active theme (open Neovim windows also hot-reload via `SIGUSR1`) |

**Quick verification test (Block 5 & 6 — Live Theme Engine, IDE & GNOME Automation):**
```bash
theme --list
theme orbital-amber && grep '^palette =' ~/.local/state/theme/starship.toml && gsettings get org.gnome.desktop.interface accent-color
nvim --headless "+lua assert(vim.g.dotfiles_theme == 'orbital-amber'); print('OK: ' .. vim.g.dotfiles_theme)" +qa
systemctl --user is-active gnome-wallpaper-watcher.service
chezmoi diff
```
Interactive check: press `Super+Shift+T` (or run `theme <name>` in Kitty) — Kitty, Starship, `fzf`, open Neovim windows, GNOME `accent-color`, wallpapers, GTK3/GTK4 (`gtk.css`), and VS Code / Antigravity IDE all sync cleanly with zero `chezmoi diff`.
