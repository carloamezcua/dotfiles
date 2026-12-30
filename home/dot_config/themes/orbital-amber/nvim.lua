-- Orbital Amber overrides matching spacestation01/02 wallpapers.
-- Loaded dynamically by ~/.config/nvim/lua/config/theme.lua via ~/.local/state/theme/nvim.lua.
return {
  style = "night",
  on_colors = function(c)
    c.bg = "#14191d"
    c.bg_dark = "#101417"
    c.bg_dark1 = "#0d1013"
    c.bg_float = "#181e23"
    c.bg_highlight = "#1d242a"
    c.bg_popup = "#181e23"
    c.bg_search = "#2a343c"
    c.bg_sidebar = "#14191d"
    c.bg_statusline = "#101417"
    c.bg_visual = "#2a343c"

    c.border = "#1d242a"
    c.border_highlight = "#f08a38"

    c.fg = "#dad6ce"
    c.fg_dark = "#a8a39b"
    c.fg_float = "#dad6ce"
    c.fg_gutter = "#4f5b63"
    c.fg_sidebar = "#a8a39b"
    c.comment = "#6f7a82"
    c.dark3 = "#5e6a73"
    c.dark5 = "#8a857e"

    c.blue = "#6fa0c7"
    c.blue0 = "#2a343c"
    c.blue1 = "#59b2b8"
    c.blue2 = "#59b2b8"
    c.blue5 = "#70c7cd"
    c.blue6 = "#9adadd"
    c.blue7 = "#2e3d47"
    c.cyan = "#59b2b8"
    c.green = "#8cc970"
    c.green1 = "#74b87e"
    c.green2 = "#5ea16a"
    c.magenta = "#c28a9e"
    c.magenta2 = "#d96f5d"
    c.purple = "#f0bd5e"
    c.orange = "#f08a38"
    c.yellow = "#f0bd5e"
    c.red = "#d96f5d"
    c.red1 = "#c25546"
    c.teal = "#59b2b8"

    c.git = {
      add = "#8cc970",
      change = "#f08a38",
      delete = "#d96f5d",
    }
  end,
}
