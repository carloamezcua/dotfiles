# 0004: Adopt Modular Lua Neovim Configuration with Curated Minimal Plugins

- **Status:** Accepted
- **Date:** 2026-12-22
- **Block:** Block 3

## Context

We need a fast, dependable terminal editor for dotfiles, configuration files, Git commits, and daily editing that:

1. Matches the repository's **Zero Black Boxes** principle—every single line of configuration and every plugin must be understood and easy to maintain.
2. Shares the unified **Tokyo Night (Night)** palette and **JetBrainsMono Nerd Font** aesthetics established in Kitty and Starship.
3. Integrates seamlessly with Wayland clipboard (`wl-clipboard`) and the modern CLI tools installed in Block 2 (`fzf`, `ripgrep`, `fd-find`) without pulling in heavy compiler toolchains (`gcc`, `make`) or IDE-scale LSP stacks prematurely.
4. Keeps `~/.config/nvim/` strictly clean under `chezmoi` management without generated lockfiles polluting the managed config directory.

## Decision

1. **Install `neovim` from official Fedora 45 repositories** (`v0.13.0`), recorded in `packages/fedora/core.txt`. `home/dot_zshenv` automatically exports `EDITOR=nvim` and `VISUAL=nvim` once `nvim` is present in `$PATH`.
2. **Build a hand-crafted modular Lua configuration** under `home/dot_config/nvim/`:
   - `init.lua`: minimal entry point setting `<Space>` as `<leader>` and loading core modules.
   - `lua/config/options.lua`: sensible defaults (relative line numbers, 2-space indentation, smart search, `termguicolors`, `unnamedplus` clipboard via `wl-clipboard`, persistent undo under `~/.local/state/nvim/undo/`, clean `netrw`).
   - `lua/config/keymaps.lua`: ergonomic, self-documented mappings (window navigation `Ctrl+h/j/k/l`, split helpers, buffer navigation, centered scrolling, visual line moving).
   - `lua/config/autocmds.lua`: lightweight native hooks (yank highlight, restore last cursor position, close utility panels with `q`, equalize splits on resize, prose soft-wrap).
   - `lua/config/cheatsheet.lua`: zero-dependency floating quick-reference (`<Space>?` / `:Cheatsheet`) covering Vim survival basics and custom shortcuts directly inside Neovim.
   - `lua/config/lazy.lua`: auto-bootstraps `lazy.nvim` into `~/.local/share/nvim/lazy/lazy.nvim` and places `lazy-lock.json` in `~/.local/share/nvim/lazy-lock.json` so `~/.config/nvim/` stays 100% pure `chezmoi`-managed source.
3. **Adopt 5 single-purpose curated plugins** (plus `nvim-web-devicons` as a pure-Lua Nerd Font icon table dependency) requiring **zero C compilation**:
   - `folke/tokyonight.nvim` (`style = "night"`, `transparent = true` to inherit Kitty's background and live opacity).
   - `ibhagwan/fzf-lua` (reuses `fzf`, `rg`, and `fd` from Block 2 for instant file search and live grep).
   - `lewis6991/gitsigns.nvim` (clean gutter diff signs and hunk navigation/preview/blame).
   - `nvim-lualine/lualine.nvim` (minimalist Tokyo Night statusline).
   - `folke/which-key.nvim` (discoverable keybinding guide on `<Space>`).

## Alternatives Considered

- **Neovim distributions (`LazyVim`, `NvChad`, `AstroNvim`):** Feature-rich out of the box, but introduce dozens of opaque plugins, hidden keymaps, and breaking upstream updates—directly contradicting the repository's Zero Black Boxes rule.
- **Full Treesitter + Mason/LSP stack upfront:** Requires installing `gcc` and managing language servers inside Neovim immediately, which adds unnecessary weight when primary coding is handled in a dedicated IDE/CLI and Neovim serves as a fast terminal editor. Because the configuration is modular, Treesitter/LSP can be added cleanly later as new files in `lua/plugins/`.
- **Zero-plugin native Neovim only:** Zero external clones, but gives up fuzzy file/grep navigation (`fzf-lua`), inline Git gutter feedback (`gitsigns`), and keymap discoverability (`which-key`), all of which deliver high daily value with minimal footprint.

## Consequences

### Positive
- Sub-50ms interactive feel with 100% readable, line-commented Lua files.
- No `gcc` or native build toolchain required on clean machines.
- `~/.config/nvim/` remains completely free of auto-generated files (`lazy-lock.json` lives in `~/.local/share/nvim/`).
- Extensible by design: adding Treesitter or LSP later means dropping one focused spec file into `lua/plugins/`.

### Trade-offs / Risks
- First-time bootstrap requires internet access to clone `lazy.nvim` and the curated plugins from GitHub (cached under `~/.local/share/nvim/lazy/` thereafter).
- Automatic plugin update checks are intentionally disabled (`checker.enabled = false`) for deterministic startup; updates are run explicitly via `:Lazy sync`.

## Verification

- `nvim --version` confirms Neovim is installed (`v0.13.0`).
- `zsh -lc 'echo "$EDITOR $VISUAL"'` outputs `nvim nvim`.
- `chezmoi diff` outputs nothing after `chezmoi apply --verbose`.
- `nvim --headless "+lua assert(vim.g.colors_name == 'tokyonight-night')" +qa` exits `0` with zero warnings.
- Opening `nvim ~/Proyectos/dotfiles/README.md` in Kitty displays Tokyo Night transparency, `lualine`, `which-key` on `<Space>`, `fzf-lua` on `<Space>ff` / `<Space>fg`, `gitsigns` in the gutter, and Wayland clipboard sync (`yy` → `wl-paste`).
