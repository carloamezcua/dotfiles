# 0001: Use `chezmoi` with `.chezmoiroot` and a Public-Safe, Multi-Profile Architecture

- **Status:** Accepted
- **Date:** 2026-12-22
- **Block:** Block 0

## Context

This dotfiles repository must satisfy four simultaneous requirements:

1. **Multi-machine portability:** Serve both a desktop PC (`NVIDIA GTX 1050 Ti`, no battery, fixed display) and a laptop (`HUAWEI MCLG-XX`, Intel UHD, `BAT0`, touchpad, `1.25×` display scaling) from a single Git branch without duplicating config files.
2. **Multi-distro & multi-DE/WM extensibility:** Implement cleanly on **Fedora Linux 45** first, while preserving a clean structure for future **Arch Linux** adoption and toggleable **Hyprland** / **GNOME** modules.
3. **Public-safe repository:** Host publicly on GitHub as a clean, self-documented reference without ever committing personal Git identity, SSH keys, or tokens.
4. **Long-term maintainability:** Avoid ad-hoc `.bak` files and undocumented shell scripts that become hard to understand months later.

## Decision

1. **Adopt `chezmoi`** (available natively in Fedora 45 `updates` as `2.75.0`) as the dotfiles manager.
2. **Use `.chezmoiroot` pointing to `home/`** so repository-level documentation (`README.md`, `CHEATSHEET.md`, `docs/`), declarative package manifests (`packages/`), and helper scripts (`scripts/`) live cleanly at the repo root without ever being deployed into `$HOME`.
3. **Store machine-specific and personal data locally in `~/.config/chezmoi/chezmoi.toml`** (generated once via `home/.chezmoi.toml.tmpl`, never committed to Git). The template auto-detects `desktop` vs `laptop` via `/sys/class/power_supply/BAT*` and reads `.chezmoi.osRelease.id` for distro-aware templates.
4. **Use `home/.chezmoiignore`** to conditionally skip desktop/WM configuration trees when a module (`modules.hyprland`, `modules.gnome`) is disabled on a given machine.
5. **Standardize on 3-layer English documentation:**
   - Top-level guides (`README.md`, `docs/ROADMAP.md`, `CHEATSHEET.md`)
   - Numbered ADRs under `docs/decisions/`
   - Inline comments explaining every section inside config files.

## Alternatives Considered

- **GNU Stow + custom bootstrap script:** Simple and transparent symlink layout, with source filenames matching `$HOME` directly. Rejected because managing desktop-vs-laptop differences (Waybar battery, Hyprland monitor scale, touchpad config) and Fedora-vs-Arch nuances requires either separate Git branches or reinventing a custom templating engine in Bash.
- **Bare Git repository (`--git-dir=$HOME/.cfg`) + Bash `install.sh`:** Zero external dependencies, but lacks built-in templating, dry-run diffs (`chezmoi diff`), and clean separation between repo documentation and `$HOME`.

## Consequences

### Positive
- One-command provisioning on new machines (`chezmoi init --apply <user>`).
- Safe, auditable previews before modifying `$HOME` via `chezmoi diff`.
- Clean separation between public templates (in Git) and personal/machine variables (in local `chezmoi.toml`).
- Repository root reads like a standard, well-organized software project on GitHub.

### Trade-offs / Risks
- `chezmoi` introduces light naming conventions inside `home/` (`dot_`, `.tmpl` suffixes) and requires knowing a small set of CLI commands (`apply`, `diff`, `edit`, `re-add`), mitigated by `CHEATSHEET.md`.
- Editing a rendered file directly in `$HOME` without running `chezmoi re-add` or `chezmoi edit` can cause drift; `chezmoi status` makes any drift immediately visible.

## Verification

- `chezmoi doctor` reports no errors.
- `chezmoi data` displays `profile = "desktop"`, `distro = "fedora"`, and the expected `git` and `modules` sections.
- `chezmoi apply --verbose` renders `~/.gitconfig` accurately and subsequent `chezmoi diff` outputs nothing.
- `git grep` inside the repository finds no personal email address or secrets.
