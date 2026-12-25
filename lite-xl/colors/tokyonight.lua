-- Tokyo Night theme for Lite XL (matches the Sway / i3status-rust palette)

local style = require "core.style"
local common = require "core.common"

-- Backgrounds
style.background = { common.color "#1a1b26" }  -- editor
style.background2 = { common.color "#16161e" } -- treeview
style.background3 = { common.color "#16161e" } -- command view

-- Text and UI accents
style.text = { common.color "#c0caf5" }
style.caret = { common.color "#7aa2f7" }
style.accent = { common.color "#7aa2f7" }
style.dim = { common.color "#565f89" }
style.divider = { common.color "#292e42" }
style.selection = { common.color "#33467c" }
style.line_number = { common.color "#3b4261" }
style.line_number2 = { common.color "#7aa2f7" }
style.line_highlight = { common.color "#292e42" }
style.scrollbar = { common.color "#414868" }
style.scrollbar2 = { common.color "#565f89" }
style.scrollbar_track = { common.color "#16161e" }

-- Status messages
style.nagbar = { common.color "#f7768e" }
style.nagbar_text = { common.color "#1a1b26" }
style.nagbar_dim = { common.color "rgba(0, 0, 0, 0.45)" }
style.drag_overlay = { common.color "rgba(192, 202, 245, 0.1)" }
style.drag_overlay_tab = { common.color "#7aa2f7" }
style.good = { common.color "#9ece6a" }
style.warn = { common.color "#e0af68" }
style.error = { common.color "#f7768e" }
style.modified = { common.color "#7dcfff" }

-- Syntax highlighting
style.syntax["normal"] = { common.color "#c0caf5" }
style.syntax["symbol"] = { common.color "#c0caf5" }
style.syntax["comment"] = { common.color "#565f89" }
style.syntax["keyword"] = { common.color "#bb9af7" }
style.syntax["keyword2"] = { common.color "#f7768e" }
style.syntax["number"] = { common.color "#ff9e64" }
style.syntax["literal"] = { common.color "#ff9e64" }
style.syntax["string"] = { common.color "#9ece6a" }
style.syntax["operator"] = { common.color "#89ddff" }
style.syntax["function"] = { common.color "#7aa2f7" }

style.log["INFO"] = { icon = "i", color = style.text }
style.log["WARN"] = { icon = "!", color = style.warn }
style.log["ERROR"] = { icon = "!", color = style.error }

return style
