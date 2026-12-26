-- Load colors from ~/.config/hypr/colors.lua (convert colors.conf to Lua)
require("colors")

-- Monitors
hl.monitor({ output = "DP-3", mode = "1920x1080@180", position = "0x0", scale = 1 })
hl.monitor({ output = "DP-1", mode = "1920x1080@180", position = "1920x0", scale = 1 })

-- Workspace rules
hl.workspace_rule({ workspace = "1", monitor = "DP-3", default = true })

-- Autostart
hl.on("hyprland.start", function()
    hl.exec_cmd("~/.config/hypr/launch")
end)

-- Config options
hl.config({
    input = {
        kb_layout = "us",
        kb_options = "caps:escape",
        follow_mouse = 1,
        sensitivity = -0.5, -- -1.0 to 1.0, 0 means no modification
        touchpad = {
            natural_scroll = true,
        },
    },

    general = {
        gaps_in = 5,
        gaps_out = 20,
        border_size = 3,
        layout = "dwindle",
        allow_tearing = false,
    },

    decoration = {
        rounding = 10,
        -- shadow = {
        --     enabled = true,
        --     range = 4,
        --     render_power = 3,
        --     color = "rgba(1a1a1aee)",
        -- },
    },

    animations = {
        enabled = true,
    },

    dwindle = {
        preserve_split = true,
    },

    render = {
        direct_scanout = 0,
    },
})

-- Curves and animations
-- hl.bezier("overshot", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.1 } } })
hl.curve("overshot", { type = "bezier", points = { { 0.13, 0.99 }, { 0.29, 1.1 } } })
hl.curve("linear", { type = "bezier", points = { { 0.0, 0.0 }, { 1.0, 1.0 } } })

hl.animation({ leaf = "windows", enabled = true, speed = 4, bezier = "overshot", style = "slide" })
hl.animation({ leaf = "fade", enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 6, bezier = "overshot", style = "slide" })
hl.animation({ leaf = "borderangle", enabled = true, speed = 100, bezier = "linear", style = "loop" })

-- Keybinds
local mainMod = "SUPER"

hl.bind(mainMod .. " + RETURN", hl.dsp.exec_cmd("foot"))
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + SPACE", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + P", hl.dsp.exec_cmd("wofi --show drun"))
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
hl.bind(mainMod .. " + TAB", hl.dsp.window.pseudo())

hl.bind(mainMod .. " + SHIFT + E", hl.dsp.exec_cmd("wlogout -b 1 -p layer-shell"))
hl.bind(mainMod .. " + SHIFT + Q", hl.dsp.exec_cmd("gtklock"))
hl.bind(mainMod .. " + SHIFT + C", hl.dsp.exec_cmd("wallpaper"))

hl.bind("code:107", hl.dsp.exec_cmd("screenshot"))
hl.bind(mainMod .. " + code:107", hl.dsp.exec_cmd("screenshot-edit"))

-- hl.bind("code:127", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_SOURCE@ 100%"), { locked = true })
-- hl.bind("code:127", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_SOURCE@ 0%"), { release = true, locked = true })
hl.bind("code:127", function()
    local mon = hl.get_active_monitor()
    if mon then
        hl.exec_cmd("pidof woomer || woomer --monitor " .. mon.name)
    end
end)

-- Move focus with mainMod + vim keys
hl.bind(mainMod .. " + h", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + l", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + k", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + j", hl.dsp.focus({ direction = "down" }))

-- Move window with mainMod + SHIFT + vim keys
hl.bind(mainMod .. " + SHIFT + h", hl.dsp.window.move({ direction = "left" }))
hl.bind(mainMod .. " + SHIFT + l", hl.dsp.window.move({ direction = "right" }))
hl.bind(mainMod .. " + SHIFT + k", hl.dsp.window.move({ direction = "up" }))
hl.bind(mainMod .. " + SHIFT + j", hl.dsp.window.move({ direction = "down" }))

-- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Audio binds
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("pactl set-sink-volume @DEFAULT_SINK@ +5%"), { repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("pactl set-sink-volume @DEFAULT_SINK@ -5%"), { repeating = true })

-- Per-device settings
-- hl.device({
--     name = "elan-touchpad",
--     accel_profile = "adaptive",
--     sensitivity = -0.3,
-- })

-- Window rules
hl.window_rule({
    match = {
        title = "^(woomer)$",
        class = "^$",
    },
    no_anim = true,
    no_blur = true,
    no_shadow = true,
    border_size = 0,
    rounding = 0,
})
