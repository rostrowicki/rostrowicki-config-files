local wezterm = require 'wezterm'
local config = wezterm.config_builder()

-- 1. Shell & Font (Using Fallback to prevent the "Unable to load" error)
config.default_prog = { 'powershell.exe' } 
config.font = wezterm.font_with_fallback({
  'Hack',
  'Symbols Nerd Font Mono',
})
config.font_size = 14.0
config.color_scheme = 'Gruvbox Dark (Grit)'

-- 2. Background (Fixed Alignments & Solid Window)
config.window_background_opacity = 1.0 
config.background = {
  {
    source = { File = 'C:/Users/Robert/path/to/image.jpg' },
    hsb = { brightness = 0.01 },
    repeat_x = 'NoRepeat',
    repeat_y = 'NoRepeat',
    vertical_align = 'Middle',
    horizontal_align = 'Center',
  },
}

-- 3. Startup Layout
wezterm.on('gui-startup', function(cmd)
  local tab, pane, window = wezterm.mux.spawn_window(cmd or {})
  local right_pane = pane:split { direction = 'Right', size = 0.5 }
  right_pane:activate()
end)

-- 4. Keybindings (ALT + Arrows to switch between Angular and Work)
config.keys = {
  { key = 'LeftArrow',  mods = 'ALT', action = wezterm.action.ActivatePaneDirection 'Left' },
  { key = 'RightArrow', mods = 'ALT', action = wezterm.action.ActivatePaneDirection 'Right' },
}

return config