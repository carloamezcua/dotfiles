# 0008: Cross-App Theme Expansion (`Orbital Amber`, Light Mode, IDE & GTK Sync)

- **Status:** Accepted
- **Date:** 2026-12-29
- **Block:** Block 7

## Context

After Block 6, live theme switching covered Kitty, Starship, Zsh (`fzf`), Neovim, and GNOME (`accent-color` + multi-monitor wallpapers), leaving four gaps:
1. **Wallpaper cohesion:** `spacestation01.jpg` and `spacestation02.jpg` have a deep petrol-charcoal and solar-amber palette rather than Tokyo Night's cool blue or EVA-01's violet.
2. **Presentation / bright-room legibility:** No light theme existed for screen sharing or bright lighting.
3. **IDE & desktop surface drift:** VS Code, Antigravity IDE, Antigravity (standalone app), and GTK3/GTK4 windows did not follow `theme-switch`, and Neovim's `theme.lua` had to be edited every time a theme was added.
4. **Hook scalability:** `run_onchange_after_init-theme.sh.tmpl` hashed only two hardcoded theme files, and `theme-switch` could leave stale symlinks when switching to a theme that omits an optional component.

## Decision

1. **Add two curated themes and set `orbital-amber` as default:**
   - `orbital-amber` (dark default): sampled directly from `spacestation01/02.jpg` (`#14191d` background, `#f08a38` solar amber accent, GNOME `'orange'`).
   - `tokyo-night-day` (light): official Tokyo Night Day palette with GNOME `'prefer-light'`.
2. **Self-contained per-theme Neovim overrides (`nvim.lua`):** Move theme color overrides out of `home/dot_config/nvim/lua/config/theme.lua` into `themes/<name>/nvim.lua`, loaded dynamically from `~/.local/state/theme/nvim.lua`. Clear stale symlinks in `~/.local/state/theme/` on every switch.
3. **Non-destructive IDE sync (`~/.local/bin/ide-sync`):** Use stdlib Python (zero extensions, zero `chezmoi` drift) to merge Kitty-aligned terminal preferences, built-in `workbench.colorTheme` (`Default Dark Modern` / `Default Light Modern`), and `workbench.colorCustomizations` from `themes/<name>/vscode.json` into existing VS Code and Antigravity IDE `settings.json` files without clobbering unrelated user settings.
4. **Lightweight GTK3/GTK4 overrides (`gtk.css`):** Symlink `~/.config/gtk-{3,4}.0/gtk.css` to `~/.local/state/theme/gtk.css` using standard libadwaita `@define-color` variables — no external GTK theme packs required.
5. **Global GNOME shortcut & Antigravity UI plugin:**
   - Register `<Super><Shift>t` in `home/dot_config/gnome/executable_settings.sh.tmpl` to run `theme-switch --toggle`.
   - Version the Antigravity UI theme plugin (`Orbital Amber`, `EVA-01`, `Tokyo Night Day`) in `home/dot_gemini/config/plugins/dotfiles-themes/`.
6. **Dynamic `chezmoi` re-run triggers:** Use `glob` over `dot_config/themes/*/*` plus `executable_ide-sync` in `home/run_onchange_after_init-theme.sh.tmpl`.

## Alternatives Considered

- **Manage IDE `settings.json` directly with `chezmoi`:** Rejected because IDEs mutate `settings.json` frequently (extensions, window state), causing constant `chezmoi diff` noise.
- **Install VS Code / GTK third-party theme packages:** Rejected to avoid external marketplace/theme-pack dependencies and keep fresh installs zero-dependency.
- **Custom GNOME Shell top-bar indicator extension:** Rejected in favor of a native `gsettings` keyboard shortcut (`Super+Shift+T`) to stay extension-free.
- **Generate all theme files from a central `palette.json`:** Deferred — with 4 themes, plain files stay transparent ("zero black boxes") and easy to tweak per app.

## Consequences

### Positive
- Every theme folder under `home/dot_config/themes/<name>/` is self-contained (Kitty, Zsh, GNOME, GTK, IDE, Neovim).
- Switching themes via `theme` or `Super+Shift+T` updates terminal, editor, GNOME, GTK, VS Code, and Antigravity IDE with zero `chezmoi diff`.
- Fresh machines automatically receive the Antigravity UI theme plugin and `orbital-amber` default.

### Trade-offs / Risks
- Already-open GTK3/GTK4 apps require a restart to pick up updated `gtk.css` overrides.
- Antigravity (standalone app) does not allow external scripts to switch its active preset; users select the plugin preset manually under **Settings > Appearance > Preset**.

## Verification

```bash
theme --list
theme orbital-amber && gsettings get org.gnome.desktop.interface accent-color
ls -la ~/.config/gtk-3.0/gtk.css ~/.config/gtk-4.0/gtk.css
nvim --headless "+lua assert(vim.g.dotfiles_theme == 'orbital-amber'); print('OK')" +qa
chezmoi diff
```
