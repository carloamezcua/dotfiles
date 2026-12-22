# 0006: Live Multi-Theme Engine (`Tokyo Night` ↔ Soft Dark `EVA-01`)

- **Status:** Accepted
- **Date:** 2026-12-22
- **Block:** Block 5

## Context

While **Tokyo Night (Night)** remains the default baseline palette, we also want a curated **Neon Genesis Evangelion Unit-01 (`eva-01`)** dark theme that preserves Tokyo Night's soft, low-glare luminance for long work sessions—and the ability to switch themes instantaneously across the entire environment without logging out or causing `chezmoi` drift.

Building this theme engine *before* Hyprland (Blocks 6–8) lets every upcoming Wayland layer (`hyprland`, `waybar`, `fuzzel`, `mako`, `hyprpaper`) plug directly into the same state directory from day one with zero rework.

## Decision

1. **Separate immutable theme definitions from mutable runtime state (zero `chezmoi` drift):**
   - **Source catalog (managed by `chezmoi`):** `home/dot_config/themes/<name>/` (`tokyo-night/`, `eva-01/`), each containing per-tool palette files (`kitty.conf`, `zsh.theme`, and future Wayland component files).
   - **Runtime state (XDG state, outside Git & `chezmoi`):** `~/.local/state/theme/` stores `current`, active symlinks (`kitty.conf`, `zsh.theme`, ...), and the generated `starship.toml`.
   - `home/run_onchange_after_init-theme.sh.tmpl` initializes `~/.local/state/theme/` on fresh machines to `{{ .theme }}` and preserves the user's currently selected theme on subsequent `chezmoi apply` runs.
2. **Design a curated soft-dark `eva-01` palette** tuned to match Tokyo Night's ~13% background lightness (`#171522` deep violet-charcoal background, `#ded9f2` soft lavender-white text, `#a782f5` EVA-01 violet, `#86e06c` soft NERV green, `#f59e56` LCL amber-orange, `#f26b7a` NERV coral-red, `#6bd6e0` MAGI cyan).
3. **Provide a zero-dependency switcher CLI (`~/.local/bin/theme-switch`, aliased as `theme`):**
   - Interactive `fzf` picker (`theme`), `--gui` mode ready for `fuzzel` in Hyprland, direct switch (`theme eva-01`), and one-shot toggle (`theme --toggle`).
   - **Live hot-reload across all active layers:**
     - **Kitty:** includes `~/.local/state/theme/kitty.conf`; reloaded live via `pkill -USR1 -x kitty`.
     - **Starship:** single `starship.toml` holds both `[palettes.tokyo_night]` and `[palettes.eva_01]`; `theme-switch` renders `~/.local/state/theme/starship.toml` with the active palette key (`STARSHIP_CONFIG`), taking effect on the very next prompt.
     - **Zsh (`fzf` + autosuggestions):** lightweight `precmd` hook (`_sync_shell_theme`) re-sources `~/.local/state/theme/zsh.theme` only when `~/.local/state/theme/current` changes.
     - **Neovim:** `lua/config/theme.lua` applies `eva-01` overrides via `tokyonight.nvim`'s `on_colors` callback (preserving full plugin highlight coverage), reloads `lualine`, exposes `:ThemeReload`, and listens on `SIGUSR1` for instant hot-reload of already-open editor windows.
     - **Future Hyprland hooks:** pre-wired (guarded) for `hyprctl reload`, `waybar` (`SIGUSR2`), and `makoctl reload`.

## Alternatives Considered

- **Wallpaper-driven automatic generators (`pywal`, `wallust`, `matugen`):** Great for arbitrary wallpapers, but extracted palettes frequently produce low-contrast or muddy terminal/syntax colors compared to hand-tuned palettes.
- **Re-running `chezmoi apply` with edited `chezmoi.toml` to switch themes:** Slower, mutates machine configuration files, and does not live-reload open Kitty/Neovim/Wayland windows smoothly.
- **Standalone Neovim colorscheme plugin for Evangelion:** Requires maintaining separate highlight groups for every plugin (`lualine`, `fzf-lua`, `gitsigns`, `which-key`), whereas overriding `tokyonight.nvim`'s `on_colors` guarantees 100% consistent highlight coverage with ~45 lines of transparent Lua.

## Consequences

### Positive
- Zero new system packages required.
- Sub-second live theme switching across open terminals, prompts, `fzf`, and open Neovim windows.
- `chezmoi diff` remains completely empty regardless of which theme is active.
- Adding a new theme later (e.g. `eva-02`) only requires adding one folder under `home/dot_config/themes/` and one palette block.

### Trade-offs / Risks
- Requires `chezmoi apply` once on a fresh machine so `run_onchange_after_init-theme.sh.tmpl` creates `~/.local/state/theme/` before Kitty opens.
- `pkill -USR1 -x nvim` assumes no conflicting `SIGUSR1` handlers are installed by future Neovim plugins.

## Verification

- `theme --list` outputs `eva-01` and `tokyo-night`.
- `theme eva-01` updates Kitty, next Starship prompt, `fzf`, and open Neovim windows immediately; `theme --toggle` returns to `tokyo-night`.
- `chezmoi diff` outputs nothing after switching themes back and forth.
