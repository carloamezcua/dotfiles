-- =============================================================================
-- Keybinding Guide: which-key.nvim
-- =============================================================================
-- Discreet popup showing available keybindings after pressing <Space> or a prefix.

return {
  "folke/which-key.nvim",
  event = "VeryLazy",
  opts = {
    preset = "modern",
    delay = 300,
    spec = {
      { "<leader>b", group = "Buffer" },
      { "<leader>c", group = "Code / Diagnostics" },
      { "<leader>f", group = "Find (fzf)" },
      { "<leader>g", group = "Git" },
      { "<leader>s", group = "Splits" },
    },
  },
}
