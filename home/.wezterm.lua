local wezterm = require("wezterm")
local config = wezterm.config_builder()

-- 1. Remove window decorations (Title bar, close/min/max buttons)
--config.window_decorations = "TITLE"
config.enable_wayland = true
config.font = wezterm.font_with_fallback({
	"SF Mono",
	"JetBrains Mono",
})
config.font_size = 12

-- 2. Hide the tab bar entirely
config.hide_tab_bar_if_only_one_tab = true -- Only shows if you have 2+ tabs
-- OR: Use this to NEVER show the tab bar:
-- config.show_tabs_in_tab_bar = false
-- config.show_new_tab_button_in_tab_bar = false

-- 3. Optional: Add some padding so text isn't touching the screen edge
config.window_padding = {
	left = 10,
	right = 10,
	top = 10,
	bottom = 10,
}

--config.color_scheme = 'Tomorrow Night Bright'
--config.color_scheme = "HemisuDark (Gogh)"
config.color_scheme = "Epiphany (terminal.sexy)"
--config.color_scheme = 'Bitmute (terminal.sexy)'
config.window_close_confirmation = "NeverPrompt"
config.front_end = "WebGpu"

config.colors = {
	cursor_bg = "#ffffff",
	cursor_fg = "#000000",
	cursor_border = "#ffffff",
}

return config
