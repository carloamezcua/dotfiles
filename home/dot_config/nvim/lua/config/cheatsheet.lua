-- =============================================================================
-- Built-in Floating Cheatsheet (~/.config/nvim/lua/config/cheatsheet.lua)
-- =============================================================================
-- Zero-dependency quick reference opened anytime with `<Space>?` or `:Cheatsheet`.
-- Press `q` or `<Esc>` to close the floating window.

local lines = {
  " Neovim Quick Cheatsheet  (press `q` or `Esc` to close)",
  " =======================================================================",
  "",
  " 1. MODES & SURVIVAL (START HERE)",
  "   i / a / o       Insert before cursor / after cursor / new line below",
  "   Esc             Return to Normal mode (and clear search highlight)",
  "   v / V           Visual select (characters / whole lines)",
  "   Space w  (:w)   Save current file",
  "   Space q  (:q)   Quit current window   |   :q!   Quit WITHOUT saving",
  "   u / Ctrl+r      Undo / Redo",
  "",
  " 2. MOVING & BASIC EDITING (Normal mode)",
  "   h j k l         Move Left / Down / Up / Right (arrows also work)",
  "   w / b           Jump next word / previous word",
  "   0 / $           Start of line / End of line",
  "   gg / G          Top of file / Bottom of file",
  "   Ctrl+d / Ctrl+u Half-page down / up (stays centered)",
  "   /text           Search forward  (n = next, N = previous, Esc = clear)",
  "   yy / dd / p     Copy (yank) line / Cut (delete) line / Paste below",
  "   x / ciw         Delete character / Change entire word under cursor",
  "   < / >  (Visual) Indent left / right while keeping selection",
  "   J / K  (Visual) Move selected lines down / up",
  "",
  " 3. FILES, SEARCH & EXPLORER (Leader = Space)",
  "   Space           Pause ~0.3s to open `which-key` shortcut menu",
  "   Space ?         Open this built-in cheatsheet (`:Cheatsheet`)",
  "   Space e         Open file explorer (`netrw`: Enter opens, - goes up)",
  "   Space f f       Find files in project (`fzf` + `fd`)",
  "   Space f g       Search text across project (`fzf` + `rg`)",
  "   Space f b       Switch between open buffers",
  "   Space f r       Recently opened files",
  "   Space f k       Fuzzy-search ALL keymaps",
  "   Space /         Fuzzy-search inside the current file",
  "",
  " 4. SPLITS, BUFFERS & GIT",
  "   Space s v / s h Split vertically / horizontally",
  "   Space s e / s x Equalize splits / Close current split",
  "   Ctrl+h/j/k/l    Move focus between splits   |   Ctrl+Arrows  Resize",
  "   Shift+h / l     Previous / Next buffer      |   Space b d    Close buf",
  "   ]h / [h         Next / Previous Git change (`gitsigns`)",
  "   Space g p/r/b   Preview Git hunk / Reset hunk / Blame line",
  "   :Lazy           Manage or update Neovim plugins",
}

local function open_cheatsheet()
  -- Create a scratch, unlisted buffer populated with the cheatsheet text.
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].modifiable = false
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].filetype = "cheatsheet"

  -- Size the floating window cleanly relative to the current terminal.
  local max_width = 76
  local width = math.min(max_width, vim.o.columns - 6)
  local height = math.min(#lines, vim.o.lines - 6)
  local row = math.max(1, math.floor((vim.o.lines - height) / 2) - 1)
  local col = math.max(1, math.floor((vim.o.columns - width) / 2))

  local win = vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = width,
    height = height,
    row = row,
    col = col,
    style = "minimal",
    border = "rounded",
    title = " Neovim Cheatsheet ",
    title_pos = "center",
  })

  vim.wo[win].wrap = false
  vim.wo[win].cursorline = true

  -- Close cleanly with `q` or `<Esc>`.
  local close = function()
    if vim.api.nvim_win_is_valid(win) then
      vim.api.nvim_win_close(win, true)
    end
  end
  vim.keymap.set("n", "q", close, { buffer = buf, silent = true, desc = "Close cheatsheet" })
  vim.keymap.set("n", "<Esc>", close, { buffer = buf, silent = true, desc = "Close cheatsheet" })
end

vim.api.nvim_create_user_command("Cheatsheet", open_cheatsheet, {
  desc = "Open built-in Neovim quick cheatsheet",
})

vim.keymap.set("n", "<leader>?", open_cheatsheet, {
  desc = "Open built-in Neovim cheatsheet",
})
