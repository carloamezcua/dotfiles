-- =============================================================================
-- Live Multi-Theme Controller (~/.config/nvim/lua/config/theme.lua)
-- =============================================================================
-- Reads the active theme from `~/.local/state/theme/current` (managed by
-- `theme-switch`) and supports live hot-reload via SIGUSR1 or `:ThemeReload`.
-- Supported themes:
--   - `tokyo-night` (default): Official Tokyo Night (Night variant)
--   - `eva-01`: Soft dark Evangelion Unit-01 palette tuned to Tokyo Night luminance

local M = {}

local state_file = (vim.env.XDG_STATE_HOME or (vim.env.HOME .. "/.local/state")) .. "/theme/current"
local signal_handle = nil

local function read_active_theme()
  local ok, lines = pcall(vim.fn.readfile, state_file)
  if ok and lines and lines[1] then
    local name = vim.trim(lines[1])
    if name ~= "" then
      return name
    end
  end
  return "tokyo-night"
end

-- Soft dark Neon Genesis Evangelion Unit-01 overrides on top of tokyonight.nvim.
-- Preserves full plugin highlight coverage (lualine, fzf-lua, gitsigns, which-key).
local function apply_eva_01_colors(c)
  c.bg = "#171522"
  c.bg_dark = "#12101b"
  c.bg_dark1 = "#100e18"
  c.bg_float = "#1b1829"
  c.bg_highlight = "#231f34"
  c.bg_popup = "#1b1829"
  c.bg_search = "#32294c"
  c.bg_sidebar = "#171522"
  c.bg_statusline = "#12101b"
  c.bg_visual = "#32294c"

  c.border = "#231f34"
  c.border_highlight = "#a782f5"

  c.fg = "#ded9f2"
  c.fg_dark = "#b7afd4"
  c.fg_float = "#ded9f2"
  c.fg_gutter = "#4a4268"
  c.fg_sidebar = "#b7afd4"
  c.comment = "#6d648c"
  c.dark3 = "#5e567d"
  c.dark5 = "#8a82a6"

  -- EVA-01 signature accents (softened for long coding sessions)
  c.blue = "#a782f5"      -- Primary EVA-01 violet
  c.blue0 = "#32294c"
  c.blue1 = "#6bd6e0"     -- MAGI cyan
  c.blue2 = "#6bd6e0"
  c.blue5 = "#95e3eb"
  c.blue6 = "#c2f2f7"
  c.blue7 = "#383052"
  c.cyan = "#6bd6e0"      -- MAGI cyan
  c.green = "#86e06c"     -- EVA-01 / NERV soft neon green
  c.green1 = "#74d996"
  c.green2 = "#5cc283"
  c.magenta = "#c88cf5"   -- Soft orchid
  c.magenta2 = "#f26b7a"
  c.purple = "#a782f5"    -- Primary EVA-01 violet
  c.orange = "#f59e56"    -- LCL / A.T. Field amber-orange
  c.yellow = "#ebd071"    -- Warm highlight yellow
  c.red = "#f26b7a"       -- NERV alert coral-red
  c.red1 = "#e05368"
  c.teal = "#6bd6e0"

  c.git = {
    add = "#86e06c",
    change = "#a782f5",
    delete = "#f26b7a",
  }
end

function M.apply()
  local active = read_active_theme()
  vim.g.dotfiles_theme = active

  local style = (active == "tokyo-night-day") and "day" or "night"
  local scheme = "tokyonight-" .. style

  local opts = {
    style = style,
    transparent = true,
    terminal_colors = true,
    styles = {
      comments = { italic = true },
      keywords = { italic = true },
      sidebars = "transparent",
      floats = "dark",
    },
  }

  if active == "eva-01" then
    opts.on_colors = apply_eva_01_colors
  end

  require("tokyonight").setup(opts)
  vim.cmd.colorscheme(scheme)

  -- Re-apply lualine if already loaded so its colors reflect the live switch.
  if package.loaded["lualine"] then
    package.loaded["lualine.themes.tokyonight"] = nil
    package.loaded["lualine.themes." .. scheme] = nil
    local lualine = require("lualine")
    lualine.setup(lualine.get_config())
  end
end

function M.setup()
  M.apply()

  vim.api.nvim_create_user_command("ThemeReload", function()
    M.apply()
    vim.notify("Neovim theme reloaded: " .. (vim.g.dotfiles_theme or "tokyo-night"), vim.log.levels.INFO)
  end, { desc = "Reload active dotfiles theme" })

  -- Listen for SIGUSR1 from `theme-switch` to hot-reload open Neovim windows.
  local uv = vim.uv or vim.loop
  if not signal_handle and uv and uv.new_signal then
    signal_handle = uv.new_signal()
    if signal_handle then
      signal_handle:start("sigusr1", vim.schedule_wrap(function()
        M.apply()
      end))
    end
  end
end

return M
