local MAIN_MOD = "SUPER"

local BINDS = {
    -- Apps
    {MAIN_MOD .. " + Q",          hl.dsp.exec_cmd("kitty")},
    {MAIN_MOD .. " + E",          hl.dsp.exec_cmd("dolphin")},
    {MAIN_MOD .. " + B",          hl.dsp.exec_cmd("~/.tarball-installations/zen/zen")},
    {MAIN_MOD .. " + D",          hl.dsp.exec_cmd("discord-canary")},
    {MAIN_MOD .. " + I",          hl.dsp.exec_cmd("code")},
    {MAIN_MOD .. " + L",          hl.dsp.exec_cmd("ulauncher-toggle --hide-window --no-window-shadow")},
    {MAIN_MOD .. " + SHIFT + S",  hl.dsp.exec_cmd("~/.config/hypr/screenshot.sh")},
    {MAIN_MOD .. " + SHIFT + D",  hl.dsp.exec_cmd("~/.config/hypr/screenshot.sh -o")},

    -- Window
    {MAIN_MOD .. " + C",          hl.dsp.window.close()},
    {MAIN_MOD .. " + F",          hl.dsp.window.float({ action = "toggle" })},
    {MAIN_MOD .. " + V",          hl.dsp.window.fullscreen()},    
    {MAIN_MOD .. " + tab",        function()
        hl.dispatch(hl.dsp.focus({ last = true }))
        hl.dispatch(hl.dsp.window.alter_zorder({ mode = "top" }))
    end},

    -- Focus
    {MAIN_MOD .. " + left",       hl.dsp.focus({ direction = "left"  })},
    {MAIN_MOD .. " + right",      hl.dsp.focus({ direction = "right" })},
    {MAIN_MOD .. " + up",         hl.dsp.focus({ direction = "up"    })},
    {MAIN_MOD .. " + down",       hl.dsp.focus({ direction = "down"  })},

    -- Workspaces
    {MAIN_MOD .. " + Period",         hl.dsp.focus({ workspace = 100 })},
    {MAIN_MOD .. " + SHIFT + Period", hl.dsp.window.move({ workspace = 100 })},
    {MAIN_MOD .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" })},
    {MAIN_MOD .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" })},

    -- Mouse
    {MAIN_MOD .. " + mouse:272",  hl.dsp.window.drag(),   { mouse = true }},
    {MAIN_MOD .. " + mouse:273",  hl.dsp.window.resize(), { mouse = true }},

    -- Laptop keys
    {"XF86AudioLowerVolume",  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-")},
    {"XF86AudioRaiseVolume",  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+")},
    {"XF86AudioMute",         hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle")},

    {"XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 5%-")},
    {"XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl set 5%+")},

    {"XF86KbdBrightnessDown", hl.dsp.exec_cmd("brightnessctl -d *::kbd_backlight set 5%-")},
    {"XF86KbdBrightnessUp",   hl.dsp.exec_cmd("brightnessctl -d *::kbd_backlight set 5%+")},

    {"XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous")},
    {"XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause")},
    {"XF86AudioNext", hl.dsp.exec_cmd("playerctl next")},

    -- Utils
    {MAIN_MOD .. " + SHIFT + K", hl.dsp.exec_cmd("systemctl reboot")},
    {MAIN_MOD .. " + SHIFT + L", hl.dsp.exec_cmd("systemctl reboot --firmware-setup")},

    -- Pass Ctrl+` to active window (prevents Discord Canary's global Soundboard shortcut from hijacking it)
    {"CTRL + grave",              hl.dsp.pass({ window = "activewindow" })}
}

for _, bind in ipairs(BINDS) do
    hl.bind(bind[1], bind[2], bind[3])
end

-- Workspaces 1-10
for i = 1, 10 do
    local key = i % 10
    
    hl.bind(MAIN_MOD .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(MAIN_MOD .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end
