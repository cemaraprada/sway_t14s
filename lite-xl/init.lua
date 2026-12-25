-- Lite XL user configuration
-- Loaded after core; the app reloads this file when saved.

local core = require "core"
local config = require "core.config"
local style = require "core.style"

-- Theme
core.reload_module("colors.tokyonight")

-- Font: Sway's default font family (JetBrainsMono Nerd Font Mono)
local font_path = os.getenv("HOME")
  .. "/.local/share/fonts/JetBrainsMonoNerdFont/JetBrainsMonoNerdFontMono-Regular.ttf"

local font_opts = { antialiasing = "grayscale", hinting = "full" }
style.code_font = renderer.font.load(font_path, 14 * SCALE, font_opts)
style.font = renderer.font.load(font_path, 13 * SCALE, font_opts)
style.big_font = style.font:copy(46 * SCALE)

-- Editor defaults (matching the previous 4-space setup)
config.indent_size = 4
config.tab_type = "soft"
