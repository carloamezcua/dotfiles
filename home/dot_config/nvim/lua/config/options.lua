-- =============================================================================
-- Core Editor Options (~/.config/nvim/lua/config/options.lua)
-- =============================================================================
-- Sensible defaults for terminal editing, dotfiles, and Wayland integration.

local opt = vim.opt

-- --- Line Numbers ------------------------------------------------------------
opt.number = true          -- Show absolute number on the current line
opt.relativenumber = true  -- Show relative numbers for fast vertical jumps

-- --- Indentation (2 spaces by default; filetypes may override) ---------------
opt.expandtab = true       -- Insert spaces instead of literal tabs
opt.tabstop = 2            -- Visual width of a tab character
opt.shiftwidth = 2         -- Width used by >>, <<, and auto-indent
opt.softtabstop = 2        -- Spaces inserted/deleted when pressing Tab/BS
opt.smartindent = true     -- Auto-indent new lines intelligently

-- --- Search ------------------------------------------------------------------
opt.ignorecase = true      -- Case-insensitive search by default...
opt.smartcase = true       -- ...unless the query contains uppercase letters
opt.incsearch = true       -- Highlight matches incrementally as you type
opt.hlsearch = true        -- Keep matches highlighted until cleared (<Esc>)

-- --- Appearance & Layout -----------------------------------------------------
opt.termguicolors = true   -- 24-bit RGB colors (required for Tokyo Night)
opt.signcolumn = "yes"     -- Keep sign column open to avoid text shifting
opt.cursorline = true      -- Subtle highlight on the active line
opt.scrolloff = 8          -- Keep at least 8 lines visible above/below cursor
opt.sidescrolloff = 8      -- Keep at least 8 columns visible horizontally
opt.wrap = false           -- Do not soft-wrap code by default
opt.showmode = false       -- Mode indicator is rendered by lualine
opt.list = true            -- Make invisible whitespace characters subtle
opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

-- Open new splits where the eye naturally expects them.
opt.splitright = true
opt.splitbelow = true

-- --- System Clipboard, Undo & Ergonomics -------------------------------------
-- Uses `wl-copy` / `wl-paste` automatically on Wayland (`wl-clipboard`).
opt.clipboard = "unnamedplus"

-- Persistent undo history stored cleanly under ~/.local/state/nvim/undo/.
opt.undofile = true
opt.swapfile = false

opt.mouse = "a"            -- Enable mouse support in all modes
opt.confirm = true         -- Prompt to save instead of erroring on :q
opt.updatetime = 250       -- Faster CursorHold / GitSigns updates (ms)
opt.timeoutlen = 300       -- Wait time for mapped key sequences (which-key)

-- --- Built-in File Explorer (`netrw`) ----------------------------------------
vim.g.netrw_banner = 0     -- Hide verbose top help banner
vim.g.netrw_winsize = 25   -- Reasonable width when opened as a split
