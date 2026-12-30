-- =============================================================================
-- Live Multi-Theme Controller (~/.config/nvim/lua/config/theme.lua)
-- =============================================================================
-- Reads the active theme from `~/.local/state/theme/current` and loads any
-- theme-specific overrides from `~/.local/state/theme/nvim.lua` (managed by
-- `theme-switch`). Supports live hot-reload via SIGUSR1 or `:ThemeReload`.

local M = {}

local state_dir = (vim.env.XDG_STATE_HOME or (vim.env.HOME .. "/.local/state")) .. "/theme"
local state_file = state_dir .. "/current"
local override_file = state_dir .. "/nvim.lua"
local signal_handle = nil

local function read_active_theme()
  local ok, lines = pcall(vim.fn.readfile, state_file)
  if ok and lines and lines[1] then
    local name = vim.trim(lines[1])
    if name ~= "" then
      return name
    end
  end
  return "orbital-amber"
end

local function load_theme_spec()
  if vim.fn.filereadable(override_file) == 1 then
    local ok, spec = pcall(dofile, override_file)
    if ok and type(spec) == "table" then
      return spec
    end
  end
  return {}
end

function M.apply()
  local active = read_active_theme()
  local spec = load_theme_spec()
  local style = spec.style or "night"
  local scheme = "tokyonight-" .. style

  vim.g.dotfiles_theme = active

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

  if type(spec.on_colors) == "function" then
    opts.on_colors = spec.on_colors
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
    vim.notify("Neovim theme reloaded: " .. (vim.g.dotfiles_theme or "orbital-amber"), vim.log.levels.INFO)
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
