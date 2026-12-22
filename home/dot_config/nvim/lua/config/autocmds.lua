-- =============================================================================
-- Core Autocommands (~/.config/nvim/lua/config/autocmds.lua)
-- =============================================================================
-- Lightweight native quality-of-life hooks requiring zero plugins.

local augroup = vim.api.nvim_create_augroup("dotfiles_core", { clear = true })

-- Briefly highlight yanked text for immediate visual feedback.
vim.api.nvim_create_autocmd("TextYankPost", {
  group = augroup,
  desc = "Highlight text on yank",
  callback = function()
    local hl = vim.hl or vim.highlight
    hl.on_yank({ timeout = 150 })
  end,
})

-- Restore the last known cursor position when reopening a file.
vim.api.nvim_create_autocmd("BufReadPost", {
  group = augroup,
  desc = "Restore last cursor position",
  callback = function(event)
    local exclude = { gitcommit = true, gitrebase = true, help = true }
    if exclude[vim.bo[event.buf].filetype] then
      return
    end
    local mark = vim.api.nvim_buf_get_mark(event.buf, '"')
    local line_count = vim.api.nvim_buf_line_count(event.buf)
    if mark[1] > 0 and mark[1] <= line_count then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- Close auxiliary/read-only panels cleanly with `q`.
vim.api.nvim_create_autocmd("FileType", {
  group = augroup,
  desc = "Close utility buffers with q",
  pattern = { "help", "man", "qf", "checkhealth", "notify", "lspinfo" },
  callback = function(event)
    vim.bo[event.buf].buflisted = false
    vim.keymap.set("n", "q", "<cmd>close<CR>", { buffer = event.buf, silent = true, desc = "Close panel" })
  end,
})

-- Automatically rebalance splits when the terminal window is resized.
vim.api.nvim_create_autocmd("VimResized", {
  group = augroup,
  desc = "Equalize splits on terminal resize",
  callback = function()
    vim.cmd("tabdo wincmd =")
  end,
})

-- Enable clean word-level wrapping for prose and commit messages.
vim.api.nvim_create_autocmd("FileType", {
  group = augroup,
  desc = "Enable soft wrap for prose filetypes",
  pattern = { "markdown", "text", "gitcommit" },
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.linebreak = true
  end,
})
