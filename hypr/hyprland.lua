-- bbh Hyprland config (Hyprland >= 0.57, Lua). Shared by every machine.
-- Machine-specific settings (monitors, touchpad, per-device input) go in
-- local.lua next to this file, which git ignores. See hosts/local.lua.example.
-- Full option list: /usr/share/hypr/hyprland.lua and https://wiki.hypr.land

local terminal = "ghostty"
local files    = terminal .. " -e yazi"
local menu     = "rofi -show drun"
local mainMod  = "SUPER"

---- MONITORS: sane default for any screen; local.lua overrides per machine
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })
-- Known panels, matched by description so they only apply where that screen exists.
hl.monitor({ output = "desc:Samsung Display Corp. 0x434B", mode = "preferred", position = "auto", scale = 2 }) -- i7-7500U laptop, 4K

---- AUTOSTART
-- mako (notifications) is D-Bus activated and needs no entry here.
hl.on("hyprland.start", function()
    hl.exec_cmd("waybar")
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
    -- tray applets (show up in waybar's tray); skipped if not installed
    hl.exec_cmd("command -v nm-applet >/dev/null && nm-applet --indicator")
    hl.exec_cmd("command -v blueman-applet >/dev/null && blueman-applet")
end)

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

---- LOOK AND FEEL
hl.config({
    general = {
        gaps_in = 5,
        gaps_out = 10,
        border_size = 2,
        col = {
            active_border   = { colors = { "rgba(228B22ff)", "rgba(475f5fff)" }, angle = 45 },
            inactive_border = "rgba(595959aa)",
        },
        layout = "dwindle",
    },
    decoration = {
        rounding_power = 2,
        inactive_opacity = 0.95,
        shadow = { enabled = true, range = 4, render_power = 3, color = "rgba(1a1a1aee)" },
        blur   = { enabled = true, size = 3, passes = 1, vibrancy = 0.1696 },
    },
    animations = { enabled = true }, -- built-in default curves
    dwindle = { preserve_split = true },
    misc = { force_default_wallpaper = 0, disable_hyprland_logo = true },
    input = {
        kb_layout = "us",
        follow_mouse = 1,
        repeat_delay = 300,
        repeat_rate = 50,
        touchpad = { natural_scroll = false },
    },
    cursor = { no_hardware_cursors = true },
})

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

---- KEYBINDINGS
local function run(cmd) return hl.dsp.exec_cmd(cmd) end

hl.bind(mainMod .. " + N",      run(terminal))
hl.bind(mainMod .. " + E",      run(files))
hl.bind(mainMod .. " + SPACE",  run(menu))
hl.bind(mainMod .. " + Q",      hl.dsp.window.close())
hl.bind(mainMod .. " + F",      hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + M",      hl.dsp.window.pseudo())
hl.bind(mainMod .. " + J",      hl.dsp.layout("togglesplit"))
hl.bind(mainMod .. " + ESCAPE", run("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))

-- bar: hide/show, and restart bar + wallpaper after editing their configs
hl.bind(mainMod .. " + H", run("pkill waybar || waybar"))
hl.bind(mainMod .. " + R", run("pkill waybar; pkill hyprpaper; waybar & hyprpaper &"))

-- screenshot a region to the clipboard
hl.bind("Print",                run("grim -g \"$(slurp)\" - | wl-copy"))
hl.bind(mainMod .. " + SHIFT + P", run("grim -g \"$(slurp)\" - | wl-copy"))

-- arrows: focus / +SHIFT move / +CTRL resize
local dirs = { left = { -40, 0 }, right = { 40, 0 }, up = { 0, -40 }, down = { 0, 40 } }
for dir, d in pairs(dirs) do
    hl.bind(mainMod .. " + " .. dir,              hl.dsp.focus({ direction = dir }))
    hl.bind(mainMod .. " + SHIFT + " .. dir,      hl.dsp.window.move({ direction = dir }))
    hl.bind(mainMod .. " + CTRL + " .. dir,       hl.dsp.window.resize({ x = d[1], y = d[2], relative = true }), { repeating = true })
end

-- workspaces 1-10 (key 0 = 10)
for i = 1, 10 do
    local key = i % 10
    hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- scratchpad
hl.bind(mainMod .. " + S",         hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- mouse drag / resize
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- media + brightness keys (work on the lock screen too)
local media = { locked = true, repeating = true }
hl.bind("XF86AudioRaiseVolume",  run("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), media)
hl.bind("XF86AudioLowerVolume",  run("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      media)
hl.bind("XF86AudioMute",         run("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     media)
hl.bind("XF86AudioMicMute",      run("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   media)
hl.bind("XF86MonBrightnessUp",   run("brightnessctl -e4 -n2 set 5%+"),                  media)
hl.bind("XF86MonBrightnessDown", run("brightnessctl -e4 -n2 set 5%-"),                  media)
hl.bind("XF86AudioNext",  run("playerctl next"),       { locked = true })
hl.bind("XF86AudioPrev",  run("playerctl previous"),   { locked = true })
hl.bind("XF86AudioPlay",  run("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPause", run("playerctl play-pause"), { locked = true })

---- WINDOW RULES
hl.window_rule({ name = "suppress-maximize", match = { class = ".*" }, suppress_event = "maximize" })
hl.window_rule({
    name  = "fix-xwayland-drags",
    match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
    no_focus = true,
})

---- PER-MACHINE OVERRIDES (optional; loaded last so it wins)
-- A missing local.lua is fine; a broken one should still show Hyprland's error bar.
local ok, err = pcall(require, "local")
if not ok and not tostring(err):find("module 'local' not found", 1, true) then error(err) end
