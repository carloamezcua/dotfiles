-- =============================================================================
-- Neovim Entry Point (managed by chezmoi -> ~/.config/nvim/init.lua)
-- =============================================================================
-- Modular, transparent Lua configuration with zero black-box distros.
-- Every module below has a single, clear responsibility.
-- See: docs/decisions/0004-modular-neovim-lua.md

-- Leader keys MUST be set before loading keymaps or plugins.
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Core editor configuration (no external dependencies).
require("config.options")
require("config.keymaps")
require("config.autocmds")
require("config.cheatsheet")

-- Curated, lightweight plugin manager (`lazy.nvim`) and plugin specs.
require("config.lazy")
