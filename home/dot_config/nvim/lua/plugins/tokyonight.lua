-- =============================================================================
-- Colorscheme: Tokyo Night + Live Theme Controller (`tokyo-night` / `eva-01`)
-- =============================================================================
-- Delegates theme selection and live SIGUSR1 reload to `lua/config/theme.lua`.

return {
  "folke/tokyonight.nvim",
  lazy = false,
  priority = 1000,
  config = function()
    require("config.theme").setup()
  end,
}
