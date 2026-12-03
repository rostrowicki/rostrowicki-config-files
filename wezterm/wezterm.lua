local wezterm = require 'wezterm'
local config = wezterm.config_builder()

-- Shell & font (fallback list avoids "Unable to load font" when a Nerd Font is missing)
config.default_prog = { 'powershell.exe' }
config.font = wezterm.font_with_fallback({
  'Hack Nerd Font',
  'FiraCode Nerd Font',
  'FiraMono Nerd Font',
  'Consolas',
})
config.font_size = 14.0
config.color_scheme = 'Gruvbox Dark (Gogh)'

-- Optional wallpaper: drop any image at ~/.config/wezterm/wallpaper.png
config.window_background_opacity = 1.0
local wallpaper = wezterm.home_dir .. '/.config/wezterm/wallpaper.png'
local f = io.open(wallpaper, 'r')
if f then
  f:close()
  config.background = {
    {
      source = { File = wallpaper },
      hsb = { brightness = 0.04 },
      repeat_x = 'NoRepeat',
      repeat_y = 'NoRepeat',
      vertical_align = 'Middle',
      horizontal_align = 'Center',
    },
  }
end

-- Startup layout: two panes side by side
wezterm.on('gui-startup', function(cmd)
  local _, pane, _ = wezterm.mux.spawn_window(cmd or {})
  local right_pane = pane:split { direction = 'Right', size = 0.5 }
  right_pane:activate()
end)

-- ALT + Left/Right switches panes
config.keys = {
  { key = 'LeftArrow',  mods = 'ALT', action = wezterm.action.ActivatePaneDirection 'Left' },
  { key = 'RightArrow', mods = 'ALT', action = wezterm.action.ActivatePaneDirection 'Right' },
}

return config
