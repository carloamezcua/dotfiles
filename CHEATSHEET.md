# Cheatsheet

Living quick reference for daily commands and keybindings. Updated incrementally as each block is added.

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

---

*(Zsh, Neovim, and Hyprland sections will be appended here as Blocks 2–7 are completed.)*
