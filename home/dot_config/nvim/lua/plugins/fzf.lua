-- =============================================================================
-- Fuzzy Finder: fzf-lua
-- =============================================================================
-- Reuses `fzf`, `ripgrep` (`rg`), and `fd-find` (`fd`) installed in Block 2.
-- Requires no C compiler or native extension builds.

return {
  "ibhagwan/fzf-lua",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  cmd = "FzfLua",
  keys = {
    { "<leader>ff", "<cmd>FzfLua files<CR>", desc = "Find files" },
    { "<leader>fg", "<cmd>FzfLua live_grep<CR>", desc = "Live grep (ripgrep)" },
    { "<leader>fb", "<cmd>FzfLua buffers<CR>", desc = "Open buffers" },
    { "<leader>fr", "<cmd>FzfLua oldfiles<CR>", desc = "Recent files" },
    { "<leader>fk", "<cmd>FzfLua keymaps<CR>", desc = "Search all keymaps" },
    { "<leader>fh", "<cmd>FzfLua help_tags<CR>", desc = "Help tags" },
    {
      "<leader>fc",
      function()
        require("fzf-lua").files({ cwd = vim.fn.stdpath("config") })
      end,
      desc = "Find Neovim config files",
    },
    { "<leader>/", "<cmd>FzfLua blines<CR>", desc = "Search in current buffer" },
  },
  opts = {
    winopts = {
      border = "rounded",
      preview = {
        layout = "flex",
        flip_columns = 120,
      },
    },
  },
}
