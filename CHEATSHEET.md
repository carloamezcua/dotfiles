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

---

## Git & GitHub CLI (`gh`)

| Command | Description |
| :--- | :--- |
| `gh auth login` | Authenticate GitHub CLI and configure Git credentials |
| `gh auth status` | Verify active GitHub authentication |
| `gh repo view --web` | Open the current repository in the browser |
| `git status -sb` | Compact branch and working-tree status |
| `git log --oneline --graph -n 15` | Clean visual history of recent commits |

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

**Quick visual test (Nerd Font glyphs + ligatures):**
```bash
printf '\ue0b0 \ue0a0 \uf015 \uf120  -> != ===\n'
```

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

**Quick verification test:**
```bash
which agy && fastfetch && ll ~/Proyectos/dotfiles
```

---

*(Neovim and Hyprland sections will be appended here as Blocks 3–7 are completed.)*
