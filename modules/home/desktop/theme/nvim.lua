-- Rendered by noctalia from the active palette (template: modules/home/desktop/theme/nvim.lua
-- in the NixOS config). Overwritten on every palette or wallpaper change.
require("mini.base16").setup({
  palette = {
    base00 = "{{colors.surface.default.hex}}", -- background (cleared for transparency)
    base01 = "{{colors.surface_container.default.hex}}", -- cursorline, floats, menus
    base02 = "{{colors.surface_container_highest.default.hex}}", -- selection, statusline
    base03 = "{{colors.terminal_bright_black.default.hex}}", -- comments, line numbers
    base04 = "{{colors.on_surface_variant.default.hex}}", -- muted text
    base05 = "{{colors.terminal_foreground.default.hex}}", -- text, variables, operators
    base06 = "{{colors.on_surface.default.hex}}",
    base07 = "{{colors.terminal_bright_white.default.hex}}",
    base08 = "{{colors.terminal_normal_red.default.hex}}", -- identifiers, tags
    base09 = "{{colors.terminal_normal_yellow.default.hex | rotate_hue: -25}}", -- constants, numbers
    base0A = "{{colors.terminal_normal_yellow.default.hex}}", -- types
    base0B = "{{colors.terminal_normal_green.default.hex}}", -- strings
    base0C = "{{colors.terminal_normal_cyan.default.hex}}", -- specials, escapes
    base0D = "{{colors.terminal_normal_blue.default.hex}}", -- functions
    base0E = "{{colors.terminal_normal_magenta.default.hex}}", -- keywords
    base0F = "{{colors.tertiary.default.hex}}", -- delimiters
  },
})
vim.g.colors_name = "noctalia"
