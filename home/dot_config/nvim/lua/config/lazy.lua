-- =============================================================================
-- Plugin Manager Bootstrap (`lazy.nvim`) (~/.config/nvim/lua/config/lazy.lua)
-- =============================================================================
-- Auto-installs `lazy.nvim` into ~/.local/share/nvim/lazy/lazy.nvim on first
-- launch and loads curated single-purpose specs from `lua/plugins/`.

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
local uv = vim.uv or vim.loop

if not uv.fs_stat(lazypath) then
  local out = vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "--branch=stable",
    "https://github.com/folke/lazy.nvim.git",
    lazypath,
  })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
    }, true, {})
    return
  end
end

vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  spec = {
    { import = "plugins" },
  },
  -- Keep ~/.config/nvim free of generated lockfiles (managed cleanly by chezmoi).
  lockfile = vim.fn.stdpath("data") .. "/lazy-lock.json",
  install = {
    colorscheme = { "tokyonight-night", "habamax" },
  },
  -- Keep startup quiet and predictable; update plugins manually via `:Lazy`.
  checker = { enabled = false },
  change_detection = { notify = false },
  ui = {
    border = "rounded",
  },
})
