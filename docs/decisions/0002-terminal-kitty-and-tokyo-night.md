# 0002: Standardize on `kitty`, `JetBrainsMono Nerd Font`, and Tokyo Night

- **Status:** Accepted
- **Date:** 2026-12-22
- **Block:** Block 1

## Context

The previous laptop installation accumulated three separate terminal emulators (`kitty`, `warp-terminal`, `ptyxis`) and four inconsistent color themes (Catppuccin Mocha in Starship, Tokyo Night in Kitty/Antigravity IDE/OpenCode, Dracula in Warp, and Halloween in VS Code).

We need a single, fast, Wayland-native terminal emulator that:
1. Lives in the official Fedora 45 repositories (and Arch `extra`), avoiding unnecessary third-party repos.
2. Uses plain-text, version-controllable configuration with minimal visual clutter.
3. Pairs cleanly with a Nerd Font for prompt/status icons across both GNOME and Hyprland.
4. Establishes one unified visual identity for the entire environment.

## Decision

1. **Adopt `kitty`** (Fedora 45 `0.48.2`) as the sole primary terminal emulator, managed via `home/dot_config/kitty/kitty.conf.tmpl` and `home/dot_config/kitty/current-theme.conf`.
2. **Standardize on the Tokyo Night palette** across all upcoming blocks (Kitty, Starship, Neovim, Hyprland, Waybar, Fuzzel, Mako) to match existing editor/IDE preferences without visual fragmentation.
3. **Install `JetBrainsMono Nerd Font` via an idempotent user-space script (`scripts/install-fonts.sh`)** into `~/.local/share/fonts/JetBrainsMonoNerdFont/`.
4. **Adapt font size by `chezmoi` profile** (`11.0 pt` on `desktop`, `11.5 pt` on `laptop`) while preserving proven ergonomics (`copy_on_select`, right-click paste, `10000` scrollback, powerline tabs, `cwd`-preserving splits, and `Alt+Shift+Arrows` pane focus).

## Alternatives Considered

- **Warp Terminal:** Feature-rich, but proprietary, heavier, required an external repository (`warpdotdev`), and duplicated `kitty`.
- **Ghostty:** Modern and clean, but not packaged in official Fedora 45 repositories (requires COPR).
- **Alacritty / Foot:** Excellent minimalist alternatives, but lack built-in tabs/splits and Kitty's native image/kitten protocol, and `kitty` was already the preferred daily terminal.
- **Fedora's `jetbrains-mono-fonts` RPM:** Does not include Nerd Font icon glyphs needed for Starship, Waybar, and Neovim.
- **Catppuccin Mocha palette:** Strong ecosystem support, but Tokyo Night was chosen to maintain consistency with Antigravity IDE and OpenCode.

## Consequences

### Positive
- One consistent, distraction-free terminal across GNOME and Hyprland on both desktop and laptop.
- Distro-independent font installation that requires no `sudo` and works identically on Fedora and Arch.
- All color values are isolated in `current-theme.conf`, making future palette experiments trivial.

### Trade-offs / Risks
- `scripts/install-fonts.sh` requires internet access to GitHub releases on first run (cached thereafter).
- `kitty` sets `TERM=xterm-kitty`; SSHing into older remote servers without `kitty` terminfo may require `kitten ssh` or `TERM=xterm-256color`.

## Verification

- `fc-list : family | grep -i "JetBrainsMono Nerd Font"` confirms the Nerd Font is indexed by fontconfig.
- `chezmoi diff` outputs nothing after `chezmoi apply`.
- Launching `kitty` renders Tokyo Night colors, ligatures/icons, powerline tabs (`Ctrl+Shift+T`), splits (`Ctrl+Shift+D`/`S`), and clipboard ergonomics cleanly.
