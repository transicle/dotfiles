local XDG_PORTAL         = "~/.config/hypr/xdg-portal-hyprland"
local DBUS_ENV           = "dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP"
local SYSTEMCTL_ENV      = "systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP"
local POLKIT             = "/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1"
-- GTK 4.24+ claims background blur for itself, which makes Hyprland ignore the swaync blur layer rules
local SWAYNC             = "env GDK_WAYLAND_DISABLE=ext_background_effect_manager_v1 swaync"
local SWAYNC_MONITOR     = "sh -c 'for _ in $(seq 1 20); do swaync-client -c >/dev/null 2>&1 && break; sleep 0.25; done; swaync-client --change-noti-monitor HDMI-A-1 >/dev/null 2>&1 || true'"
local ULAUNCHER          = "ulauncher --hide-window --no-window-shadow"
local MOUNT_GDRIVE       = "~/.scripts/mount_gdrive.sh"
local KWALLET            = "/usr/lib/pam_kwallet_init"
local COPYQ              = "copyq"
local EASYEFFECTS        = "easyeffects --hide-window"
local XRANDR_PRIMARY     = "xrandr --output HDMI-A-1 --primary"
local WALLPAPER          = "hyprpaper -c ~/.config/hyprpaper/hyprpaper.conf"
local WALLPAPER_CYCLE    = "bash ~/.config/hyprpaper/wallpaper-cycle.sh"
local WALLPAPER_INSTANT  = "bash ~/.config/hyprpaper/instant-update.sh"
local WAYBAR             = "waybar"
local DRAGBOX            = "qs -c dragbox"

local DISCORD = "discord-canary"

local startup_discord_target
local startup_apps_started = false

local function file_exists(path)
    local expanded = path:gsub("^~", os.getenv("HOME") or "")
    local f = io.open(expanded, "r")
    if f then
        f:close()
        return true
    end
    return false
end

local function exec(name, cmd, rules)
    local ok, err = pcall(hl.exec_cmd, cmd, rules)
    if not ok then
        io.stderr:write(("[autostart] failed to run %s (%s): %s\n"):format(name, cmd, err))
    end
end

hl.on("hyprland.start", function()
    if startup_apps_started then
        return
    end
    startup_apps_started = true

    if file_exists(XDG_PORTAL) then
        exec("XDG_PORTAL", XDG_PORTAL)
    end
    exec("DBUS_ENV", DBUS_ENV)
    exec("SYSTEMCTL_ENV", SYSTEMCTL_ENV)
    exec("POLKIT", POLKIT)
    exec("SWAYNC", SWAYNC)
    exec("SWAYNC_MONITOR", SWAYNC_MONITOR)
    exec("ULAUNCHER", ULAUNCHER)
    if file_exists(MOUNT_GDRIVE) then
        exec("MOUNT_GDRIVE", MOUNT_GDRIVE)
    end
    exec("KWALLET", KWALLET)
    exec("COPYQ", COPYQ)
    exec("EASYEFFECTS", EASYEFFECTS)
    exec("XRANDR_PRIMARY", XRANDR_PRIMARY)
    exec("WALLPAPER", WALLPAPER)
    exec("WALLPAPER_CYCLE", WALLPAPER_CYCLE)
    exec("WALLPAPER_INSTANT", WALLPAPER_INSTANT)
    exec("WAYBAR", WAYBAR)
    exec("DRAGBOX", DRAGBOX)

    -- Optional Apps

    startup_discord_target = {
        workspace = "2",
        expires = os.time() + 60,
    }
    exec("DISCORD", DISCORD)
end)

hl.on("window.open", function(window)
    local class = (window.initial_class or window.class or ""):lower()
    local is_discord = class == "discord-canary" or class == "discord"
    local target = startup_discord_target
    if is_discord and target and os.time() <= target.expires then
        hl.dispatch(hl.dsp.window.move({
            workspace = target.workspace,
            follow = false,
            window = window,
        }))
        if target.saw_close or (target.window and target.window ~= window) then
            startup_discord_target = nil
        else
            target.window = window
        end
    elseif target and os.time() > target.expires then
        startup_discord_target = nil
    end
end)

hl.on("window.close", function(window)
    local target = startup_discord_target
    if target and target.window == window then
        target.window = nil
        target.saw_close = true
    end
end)
