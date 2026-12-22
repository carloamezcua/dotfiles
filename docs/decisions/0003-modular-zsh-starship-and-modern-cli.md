# 0003: Adopt Modular Zsh (No Oh My Zsh), Starship via COPR, and Modern CLI Tools

- **Status:** Accepted
- **Date:** 2026-12-22
- **Block:** Block 2

## Context

On the previous laptop installation, **Oh My Zsh** was installed in full solely to load `zsh-autosuggestions`, `zsh-syntax-highlighting`, and a handful of Git/Docker aliases—with `ZSH_THEME=""` because **Starship** already managed the prompt. Meanwhile, Fedora 45 ships both Zsh plugins natively in its official repositories, and modern Rust/Go CLI tools (`fzf`, `zoxide`, `eza`, `bat`, `ripgrep`, `fd-find`, `btop`, `fastfetch`) are also available in official repos.

## Decision

1. **Replace Oh My Zsh with a lean, modular Zsh setup** (`home/dot_zshenv`, `home/dot_zshrc`, `home/dot_config/zsh/aliases.zsh`):
   - Keep `$HOME` clean by storing Zsh history under `~/.local/state/zsh/history` and completion cache under `~/.cache/zsh/zcompdump`.
   - Load `zsh-autosuggestions` and `zsh-syntax-highlighting` from system package paths, checking both **Fedora** (`/usr/share/zsh-*/`) and **Arch Linux** (`/usr/share/zsh/plugins/*/`) paths automatically.
   - Guard all optional tool initializers (`fzf`, `zoxide`, `starship`) with `command -v` so the shell degrades gracefully on minimal machines.
2. **Install `starship` via the curated COPR `atim/starship`** (recorded in `packages/fedora/copr.txt`) and configure a minimalist 2-line **Tokyo Night** prompt in `home/dot_config/starship.toml`.
3. **Adopt a curated, minimalist set of modern CLI utilities** from official Fedora repositories (`fzf`, `zoxide`, `eza`, `bat`, `ripgrep`, `fd-find`, `btop`, `fastfetch`), theming `fzf` and `bat` to match Tokyo Night.

## Alternatives Considered

- **Keep Oh My Zsh:** Familiar, but adds hundreds of unused plugin files, slower startup, hidden magic, and an extra git-cloned dependency outside the package manager.
- **Fish Shell:** Great out-of-the-box UX, but non-POSIX interactive syntax creates friction when copy-pasting standard Bash/POSIX snippets and Zsh was already familiar.
- **Native Zsh prompt without Starship:** Avoids a COPR dependency, but requires maintaining manual Git/language prompt logic that Starship handles faster and cleanly across shells.

## Consequences

### Positive
- Instant shell startup and 100% transparent configuration (every single line is visible and documented).
- Zero `~/.zsh_history` or `~/.zcompdump` clutter in `$HOME`.
- Multi-distro plugin path detection works seamlessly on both Fedora and Arch.

### Trade-offs / Risks
- Depends on one curated COPR (`atim/starship`) on Fedora; if COPR lags behind a new Fedora release, Starship can be installed directly from its official release binary into `~/.local/bin`.
- Changing login shell (`chsh -s /usr/bin/zsh`) takes full effect on new terminal/login sessions.

## Verification

- `zsh --version`, `starship --version`, and `chezmoi diff` (empty after `chezmoi apply`).
- Open a new Kitty window: prompt renders in Tokyo Night, autosuggestions and syntax highlighting work, `Ctrl+R` launches themed `fzf` history search, `ll` displays Nerd Font icons via `eza`, `z` jumps via `zoxide`, and `agy` remains reachable in `$PATH`.
