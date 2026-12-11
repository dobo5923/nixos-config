-- ============================================================================
--  Hyprland — конфиг для dobo
--  Lua API: https://wiki.hypr.land/
--  Стиль/хоткеи вдохновлены niri-конфигом.
-- ============================================================================

----------------------
----  ПЕРЕМЕННЫЕ  ----
----------------------

local mod      = "SUPER"
local terminal = "kitty"
local menu     = "fuzzel"
local browser  = "firefox"
local fileman  = "dolphin"

------------------
----  МОНИТОР  ----
------------------

hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "auto",
})

---------------------
----  ОКРУЖЕНИЕ  ----
---------------------

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("XCURSOR_THEME", "Bibata-Modern-Classic")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("GDK_BACKEND", "wayland,x11")
hl.env("MOZ_ENABLE_WAYLAND", "1")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")

------------------
----  AUTOSTART  ----
------------------

hl.on("hyprland.start", function()
    hl.exec_cmd("waybar")
    hl.exec_cmd("awww-daemon")
    hl.exec_cmd([[sh -c 'sleep 1; awww img "$(find ~/Pictures/Wallpapers -type f | shuf -n1)" --transition-type any --transition-duration 1.2 --transition-fps 60']])
    hl.exec_cmd("mako")
    hl.exec_cmd("sh -c 'wl-paste --type text  --watch cliphist store'")
    hl.exec_cmd("sh -c 'wl-paste --type image --watch cliphist store'")
end)

-----------------------
----  LOOK AND FEEL  ----
-----------------------

hl.config({
    general = {
        -- как в niri: 16px между окнами = 8px на каждое
        gaps_in  = 8,
        gaps_out = 16,

        border_size = 2,

        col = {
            active_border   = { colors = { "rgba(7fc8ffee)", "rgba(7aa2f7ee)" }, angle = 45 },
            inactive_border = "rgba(505050aa)",
        },

        resize_on_border = true,
        allow_tearing    = false,
        layout           = "dwindle",
    },

    decoration = {
        rounding       = 12,
        rounding_power = 2,

        active_opacity   = 1.0,
        inactive_opacity = 0.97,

        shadow = {
            enabled      = true,
            range        = 24,
            render_power = 3,
            color        = 0x66000000,
        },

        blur = {
            enabled  = true,
            size     = 6,
            passes   = 2,
            vibrancy = 0.1696,
            popups   = true,
        },
    },

    animations = {
        enabled = true,
    },

    dwindle = {
        preserve_split = true,
        smart_split    = false,
        force_split    = 2,
    },

    misc = {
        force_default_wallpaper   = -1,
        disable_hyprland_logo     = true,
        disable_splash_rendering  = true,
    },

    binds = {
        workspace_back_and_forth = true,
        allow_workspace_cycles    = true,
    },

    input = {
        kb_layout  = "us,ru",
        kb_variant = "",
        kb_model   = "",
        kb_options = "grp:alt_shift_toggle,super_space_toggle",
        kb_rules   = "",

        follow_mouse = 1,
        sensitivity  = 0,

        numlock_by_default = true,

        touchpad = {
            natural_scroll        = true,
            tap_to_click          = true,
            disable_while_typing  = true,
            clickfinger_behavior  = true,
        },
    },

    cursor = {
        sync_gsettings_theme = true,
    },

    xwayland = {
        force_zero_scaling = true,
    },
})

-- Плавные анимации ---------------------------------------------------------

hl.curve("easeOutQuint",   { type = "bezier", points = { {0.23, 1},    {0.32, 1}    } })
hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0.05}, {0.36, 1}    } })
hl.curve("linear",         { type = "bezier", points = { {0, 0},       {1, 1}       } })
hl.curve("almostLinear",   { type = "bezier", points = { {0.5, 0.5},   {0.75, 1}    } })
hl.curve("quick",          { type = "bezier", points = { {0.15, 0},    {0.1, 1}     } })
hl.curve("easy",           { type = "spring", mass = 1, stiffness = 238.1191, damping = 24.21279333 })

hl.animation({ leaf = "global",        enabled = true, speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",        enabled = true, speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",       enabled = true, speed = 4.79, spring = "easy" })
hl.animation({ leaf = "windowsIn",     enabled = true, speed = 4.1,  spring = "easy",         style = "popin 87%" })
hl.animation({ leaf = "windowsOut",    enabled = true, speed = 1.49, bezier = "linear",       style = "popin 87%" })
hl.animation({ leaf = "fadeIn",        enabled = true, speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true, speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade",          enabled = true, speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true, speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",      enabled = true, speed = 4,    bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true, speed = 1.5,  bezier = "linear",       style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true, speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",    enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesIn",  enabled = true, speed = 1.21, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "zoomFactor",    enabled = true, speed = 7,    bezier = "quick" })

--------------------
----  GESTURES  ----
--------------------

hl.gesture({
    fingers   = 3,
    direction = "horizontal",
    action    = "workspace",
})

---------------------
----  KEYBINDS  ----
---------------------

-- Запуск приложений
hl.bind(mod .. " + T",      hl.dsp.exec_cmd(terminal))
hl.bind(mod .. " + Return", hl.dsp.exec_cmd(terminal))
hl.bind(mod .. " + D",      hl.dsp.exec_cmd(menu))
hl.bind(mod .. " + B",      hl.dsp.exec_cmd(browser))
hl.bind(mod .. " + E",      hl.dsp.exec_cmd(fileman))

-- Окна
hl.bind(mod .. " + Q",       hl.dsp.window.close())
hl.bind(mod .. " + SHIFT + Q", hl.dsp.window.kill())
hl.bind(mod .. " + V",       hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + P",       hl.dsp.window.pseudo())
hl.bind(mod .. " + F",       hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }))
hl.bind(mod .. " + SHIFT + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
hl.bind(mod .. " + M",       hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
hl.bind(mod .. " + W",       hl.dsp.layout("togglesplit"))
hl.bind(mod .. " + C",       hl.dsp.window.center())

-- Перемещение фокуса (HJKL как в niri + стрелки)
hl.bind(mod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mod .. " + down",  hl.dsp.focus({ direction = "down" }))
hl.bind(mod .. " + H",     hl.dsp.focus({ direction = "left" }))
hl.bind(mod .. " + J",     hl.dsp.focus({ direction = "down" }))
hl.bind(mod .. " + K",     hl.dsp.focus({ direction = "up" }))
hl.bind(mod .. " + L",     hl.dsp.focus({ direction = "right" }))

-- Перемещение окон (Ctrl, как move-column в niri)
hl.bind(mod .. " + CTRL + left",  hl.dsp.window.move({ direction = "left" }))
hl.bind(mod .. " + CTRL + right", hl.dsp.window.move({ direction = "right" }))
hl.bind(mod .. " + CTRL + up",    hl.dsp.window.move({ direction = "up" }))
hl.bind(mod .. " + CTRL + down",  hl.dsp.window.move({ direction = "down" }))
hl.bind(mod .. " + CTRL + H",     hl.dsp.window.move({ direction = "left" }))
hl.bind(mod .. " + CTRL + J",     hl.dsp.window.move({ direction = "down" }))
hl.bind(mod .. " + CTRL + K",     hl.dsp.window.move({ direction = "up" }))
hl.bind(mod .. " + CTRL + L",     hl.dsp.window.move({ direction = "right" }))

-- Фокус/перенос на соседний монитор
hl.bind(mod .. " + SHIFT + left",  hl.dsp.focus({ monitor = "l" }))
hl.bind(mod .. " + SHIFT + right", hl.dsp.focus({ monitor = "r" }))
hl.bind(mod .. " + SHIFT + up",    hl.dsp.focus({ monitor = "u" }))
hl.bind(mod .. " + SHIFT + down",  hl.dsp.focus({ monitor = "d" }))
hl.bind(mod .. " + SHIFT + H",     hl.dsp.focus({ monitor = "l" }))
hl.bind(mod .. " + SHIFT + J",     hl.dsp.focus({ monitor = "d" }))
hl.bind(mod .. " + SHIFT + K",     hl.dsp.focus({ monitor = "u" }))
hl.bind(mod .. " + SHIFT + L",     hl.dsp.focus({ monitor = "r" }))
hl.bind(mod .. " + SHIFT + CTRL + left",  hl.dsp.window.move({ monitor = "l" }))
hl.bind(mod .. " + SHIFT + CTRL + right", hl.dsp.window.move({ monitor = "r" }))
hl.bind(mod .. " + SHIFT + CTRL + up",    hl.dsp.window.move({ monitor = "u" }))
hl.bind(mod .. " + SHIFT + CTRL + down",  hl.dsp.window.move({ monitor = "d" }))

-- Рабочие столы 1..9
for i = 1, 9 do
    hl.bind(mod .. " + " .. i,         hl.dsp.focus({ workspace = tostring(i) }))
    hl.bind(mod .. " + CTRL + " .. i,  hl.dsp.window.move({ workspace = tostring(i) }))
end

-- Рабочие столы вперёд/назад (U/I как в niri)
hl.bind(mod .. " + U", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mod .. " + I", hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mod .. " + CTRL + U", hl.dsp.window.move({ workspace = "e+1" }))
hl.bind(mod .. " + CTRL + I", hl.dsp.window.move({ workspace = "e-1" }))
hl.bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Скрэтчпад
hl.bind(mod .. " + S",         hl.dsp.workspace.toggle_special("magic"))
hl.bind(mod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Ширина окна: 1/3, 1/2, 2/3 (как пресеты niri)
hl.bind(mod .. " + R",         hl.dsp.exec_cmd("hyprctl dispatch resizeactive exact 50% 100%"))
hl.bind(mod .. " + SHIFT + R", hl.dsp.exec_cmd("hyprctl dispatch resizeactive exact 33% 100%"))
hl.bind(mod .. " + CTRL + R",  hl.dsp.exec_cmd("hyprctl dispatch resizeactive exact 66% 100%"))
hl.bind(mod .. " + minus",         hl.dsp.window.resize({ x = -40, y = 0,  relative = true }))
hl.bind(mod .. " + equal",         hl.dsp.window.resize({ x = 40,  y = 0,  relative = true }))
hl.bind(mod .. " + SHIFT + minus", hl.dsp.window.resize({ x = 0, y = -40, relative = true }))
hl.bind(mod .. " + SHIFT + equal", hl.dsp.window.resize({ x = 0, y = 40,  relative = true }))

-- Перетаскивание/ресайз мышью
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Скриншоты (hyprshot)
hl.bind(mod .. " + SHIFT + S", hl.dsp.exec_cmd("hyprshot -m region"))
hl.bind(mod .. " + CTRL + S",  hl.dsp.exec_cmd("hyprshot -m output"))
hl.bind(mod .. " + ALT + S",   hl.dsp.exec_cmd("hyprshot -m window"))

-- Блокировка / выход / мониторы
hl.bind(mod .. " + ALT + L",      hl.dsp.exec_cmd("hyprlock"))
hl.bind(mod .. " + SHIFT + E",    hl.dsp.exit())
hl.bind("CTRL + ALT + Delete",     hl.dsp.exit())
hl.bind(mod .. " + SHIFT + P",    hl.dsp.dpms({ action = "toggle" }))

-- Мультимедиа и яркость
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true, repeating = true })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp",  hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"),                  { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown",hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"),                  { locked = true, repeating = true })

hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })

--------------------------------
----  WINDOWS AND WORKSPACES  ----
--------------------------------

-- Не даём приложениям самим разворачиваться
hl.window_rule({
    name  = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

-- Пип-плеер Firefox — плавающий
hl.window_rule({
    name  = "firefox-pip",
    match = { class = "firefox", title = "^Picture-in-Picture$" },
    float = true,
})

-- Диалоги и утилиты — плавающими
hl.window_rule({
    name  = "float-dialogs",
    match = { class = "^(pavucontrol|blueman-manager|nm-connection-editor|xdg-desktop-portal-gtk)$" },
    float  = true,
    size   = "900 600",
    center = true,
})

-- Фикс перетаскивания в XWayland
hl.window_rule({
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },
    no_focus = true,
})

-- Размытие для waybar и уведомлений
hl.layer_rule({
    name  = "waybar-blur",
    match = { namespace = "waybar" },
    blur  = true,
    ignore_alpha = 0.5,
})

hl.layer_rule({
    name  = "notifications-blur",
    match = { namespace = "notifications" },
    blur  = true,
})
