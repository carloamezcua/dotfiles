-- EVA-01 (Soft Dark) overrides on top of tokyonight.nvim.
-- Loaded dynamically by ~/.config/nvim/lua/config/theme.lua via ~/.local/state/theme/nvim.lua.
return {
  style = "night",
  on_colors = function(c)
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

    c.blue = "#a782f5"
    c.blue0 = "#32294c"
    c.blue1 = "#6bd6e0"
    c.blue2 = "#6bd6e0"
    c.blue5 = "#95e3eb"
    c.blue6 = "#c2f2f7"
    c.blue7 = "#383052"
    c.cyan = "#6bd6e0"
    c.green = "#86e06c"
    c.green1 = "#74d996"
    c.green2 = "#5cc283"
    c.magenta = "#c88cf5"
    c.magenta2 = "#f26b7a"
    c.purple = "#a782f5"
    c.orange = "#f59e56"
    c.yellow = "#ebd071"
    c.red = "#f26b7a"
    c.red1 = "#e05368"
    c.teal = "#6bd6e0"

    c.git = {
      add = "#86e06c",
      change = "#a782f5",
      delete = "#f26b7a",
    }
  end,
}
