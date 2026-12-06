-- ~/.config/hypr/hyprland.lua — Twilight Frosted Glass (Hyprland 0.57+)
local home = os.getenv("HOME")
local wall = home .. "/.local/share/wallpapers/twilight-desktop.png"
local bin  = home .. "/.local/bin"

-- ── Monitor (puedes ajustar salida/escala o dejar automático) ─
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = 1,
})

-- ── Variables de entorno ──────────────────────────────────────
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("XCURSOR_THEME", "Vimix-cursors")
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

-- ── Arranque de sesión ────────────────────────────────────────
hl.on("hyprland.start", function()
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd('sleep 2 && hyprctl hyprpaper wallpaper ",' .. wall .. '"')
    hl.exec_cmd("waybar")
    hl.exec_cmd("nm-applet")
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
    hl.exec_cmd("copyq --start-server")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("hyprctl setcursor Vimix-cursors 24")
    hl.exec_cmd("kitty --class kitty-scratch", { workspace = "special:term silent" })
end)

-- ── Entrada: teclado y touchpad (install.sh ajusta kb_layout) ─
hl.config({
    input = {
        kb_layout    = "us",
        kb_options   = "keypad:pointerkeys",
        follow_mouse = 1,
        repeat_rate  = 38,
        repeat_delay = 300,
        touchpad = {
            natural_scroll       = true,
            tap_to_click         = true,
            disable_while_typing = false,
        },
    },
})

hl.gesture({
    fingers   = 3,
    direction = "horizontal",
    action    = "workspace",
})

-- ── Apariencia Twilight Glass ─────────────────────────────────
hl.config({
    general = {
        gaps_in          = 5,
        gaps_out         = 8,
        border_size      = 1,
        layout           = "dwindle",
        resize_on_border = true,
        col = {
            active_border   = { colors = { "rgba(e2e8f066)", "rgba(7aa2f755)" }, angle = 45 },
            inactive_border = "rgba(ffffff14)",
        },
    },

    decoration = {
        rounding         = 10,
        active_opacity   = 1.0,
        inactive_opacity = 0.94,
        blur = {
            enabled           = true,
            size              = 5,
            passes            = 1,
            vibrancy          = 0.16,
            ignore_opacity    = true,
            new_optimizations = true,
        },
        shadow = {
            enabled      = true,
            range        = 20,
            render_power = 3,
            color        = "rgba(00000066)",
        },
    },

    animations = {
        enabled = true,
    },

    dwindle = {
        preserve_split = true,
    },

    misc = {
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
        force_default_wallpaper  = 0,
        background_color         = "rgb(0b0d12)",
        focus_on_activate        = true,
    },
})

hl.curve("exec_out", { type = "bezier", points = { { 0.16, 1.0 }, { 0.3, 1.0 } } })
hl.curve("suave",    { type = "bezier", points = { { 0.25, 0.9 }, { 0.25, 1.0 } } })

hl.animation({ leaf = "windows",          enabled = true, speed = 3, bezier = "exec_out", style = "popin 92%" })
hl.animation({ leaf = "windowsOut",       enabled = true, speed = 3, bezier = "suave",    style = "popin 92%" })
hl.animation({ leaf = "fade",             enabled = true, speed = 4, bezier = "suave" })
hl.animation({ leaf = "workspaces",       enabled = true, speed = 3, bezier = "exec_out", style = "slide" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 3, bezier = "exec_out", style = "slidevert" })
hl.animation({ leaf = "border",           enabled = true, speed = 6, bezier = "suave" })

-- ── Atajos ────────────────────────────────────────────────────
local mod = "SUPER"

hl.bind(mod .. " + RETURN",         hl.dsp.exec_cmd("kitty"))
hl.bind(mod .. " + Q",              hl.dsp.window.close())
hl.bind(mod .. " + SHIFT + Q",      hl.dsp.exec_cmd(bin .. "/kill-active-tree"))
hl.bind(mod .. " + D",              hl.dsp.exec_cmd("rofi -show drun"))
hl.bind(mod .. " + R",              hl.dsp.exec_cmd("rofi -show run"))
hl.bind(mod .. " + K",              hl.dsp.exec_cmd(bin .. "/rofi-kill"))
hl.bind(mod .. " + TAB",            hl.dsp.exec_cmd("rofi -show window"))
hl.bind(mod .. " + E",              hl.dsp.exec_cmd("thunar"))
hl.bind(mod .. " + B",              hl.dsp.exec_cmd("firefox"))
hl.bind(mod .. " + F",              hl.dsp.window.fullscreen())
hl.bind(mod .. " + SPACE",          hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + J",              hl.dsp.layout("togglesplit"))
hl.bind(mod .. " + L",              hl.dsp.exec_cmd("hyprlock"))
hl.bind(mod .. " + N",              hl.dsp.exec_cmd("swaync-client -t -sw"))
hl.bind(mod .. " + SHIFT + N",      hl.dsp.exec_cmd('swaync-client -C && notify-send -u low "Notifications" "Cleared"'))
hl.bind(mod .. " + X",              hl.dsp.exec_cmd(bin .. "/power-menu"))
hl.bind(mod .. " + SHIFT + E",      hl.dsp.exit())

-- Portapapeles CopyQ (Super+V · Super+Shift+V)
hl.bind(mod .. " + V",         hl.dsp.exec_cmd("copyq toggle"))
hl.bind(mod .. " + SHIFT + V", hl.dsp.exec_cmd('copyq removeall && notify-send "Clipboard" "History cleared"'))

-- Terminal desplegable estilo quake (Super+S)
hl.bind(mod .. " + S", hl.dsp.workspace.toggle_special("term"))

-- Foco con flechas
hl.bind(mod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mod .. " + down",  hl.dsp.focus({ direction = "down" }))

-- Mover ventana con flechas
hl.bind(mod .. " + SHIFT + left",  hl.dsp.window.move({ direction = "left" }))
hl.bind(mod .. " + SHIFT + right", hl.dsp.window.move({ direction = "right" }))
hl.bind(mod .. " + SHIFT + up",    hl.dsp.window.move({ direction = "up" }))
hl.bind(mod .. " + SHIFT + down",  hl.dsp.window.move({ direction = "down" }))

-- Workspaces 1-9
for i = 1, 9 do
    hl.bind(mod .. " + " .. i,         hl.dsp.focus({ workspace = i }))
    hl.bind(mod .. " + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
end

-- Ventanas con mouse
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Control de puntero por teclado numérico (opcional, requiere uinput)
local pt = bin .. "/ptmouse.py"
hl.bind("KP_8",     hl.dsp.exec_cmd("python3 " .. pt .. " nudge 0 -18"),  { repeating = true, locked = true })
hl.bind("KP_Up",    hl.dsp.exec_cmd("python3 " .. pt .. " nudge 0 -18"),  { repeating = true, locked = true })
hl.bind("KP_2",     hl.dsp.exec_cmd("python3 " .. pt .. " nudge 0 18"),   { repeating = true, locked = true })
hl.bind("KP_Down",  hl.dsp.exec_cmd("python3 " .. pt .. " nudge 0 18"),   { repeating = true, locked = true })
hl.bind("KP_4",     hl.dsp.exec_cmd("python3 " .. pt .. " nudge -18 0"),  { repeating = true, locked = true })
hl.bind("KP_Left",  hl.dsp.exec_cmd("python3 " .. pt .. " nudge -18 0"),  { repeating = true, locked = true })
hl.bind("KP_6",     hl.dsp.exec_cmd("python3 " .. pt .. " nudge 18 0"),   { repeating = true, locked = true })
hl.bind("KP_Right", hl.dsp.exec_cmd("python3 " .. pt .. " nudge 18 0"),   { repeating = true, locked = true })
hl.bind("KP_5",     hl.dsp.exec_cmd("python3 " .. pt .. " clickhere"))
hl.bind("KP_Begin", hl.dsp.exec_cmd("python3 " .. pt .. " clickhere"))
hl.bind("KP_0",     hl.dsp.exec_cmd("python3 " .. pt .. " rclickhere"))
hl.bind("KP_Insert",hl.dsp.exec_cmd("python3 " .. pt .. " rclickhere"))
hl.bind("KP_Add",   hl.dsp.exec_cmd("python3 " .. pt .. " dclickhere"))
hl.bind("KP_9",     hl.dsp.exec_cmd("python3 " .. pt .. " scroll 2"),     { repeating = true, locked = true })
hl.bind("KP_Prior", hl.dsp.exec_cmd("python3 " .. pt .. " scroll 2"),     { repeating = true, locked = true })
hl.bind("KP_3",     hl.dsp.exec_cmd("python3 " .. pt .. " scroll -2"),    { repeating = true, locked = true })
hl.bind("KP_Next",  hl.dsp.exec_cmd("python3 " .. pt .. " scroll -2"),    { repeating = true, locked = true })

-- Capturas: Print = región al portapapeles + archivo | Shift+Print = pantalla completa
hl.bind("Print",         hl.dsp.exec_cmd('mkdir -p ~/Pictures/screenshots && grim -g "$(slurp)" - | tee ~/Pictures/screenshots/clip-$(date +%Y%m%d-%H%M%S).png | wl-copy'))
hl.bind("SHIFT + Print", hl.dsp.exec_cmd('mkdir -p ~/Pictures/screenshots && grim ~/Pictures/screenshots/screen-$(date +%Y%m%d-%H%M%S).png'))

-- Multimedia y brillo
hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+"), { repeating = true, locked = true })
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),        { repeating = true, locked = true })
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true })
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl set 5%+"),                          { repeating = true, locked = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -n 5% set 5%-"),                    { repeating = true, locked = true })
hl.bind("XF86AudioPlay",         hl.dsp.exec_cmd("playerctl play-pause"),                           { locked = true })
hl.bind("XF86AudioNext",         hl.dsp.exec_cmd("playerctl next"),                                 { locked = true })
hl.bind("XF86AudioPrev",         hl.dsp.exec_cmd("playerctl previous"),                             { locked = true })

-- ── Reglas de ventanas y capas (cristal esmerilado) ───────────
hl.layer_rule({
    name         = "waybar-glass",
    match        = { namespace = "^waybar$" },
    blur         = true,
    blur_popups  = true,
    ignore_alpha = 0.25,
})

hl.layer_rule({
    name         = "rofi-glass",
    match        = { namespace = "^rofi$" },
    blur         = true,
    ignore_alpha = 0.25,
})

hl.layer_rule({
    name         = "swaync-cc-glass",
    match        = { namespace = "^swaync-control-center$" },
    blur         = true,
    blur_popups  = true,
    ignore_alpha = 0.25,
})

hl.layer_rule({
    name         = "swaync-notif-glass",
    match        = { namespace = "^swaync-notification-window$" },
    blur         = true,
    ignore_alpha = 0.25,
})

hl.window_rule({
    name   = "pavucontrol-float",
    match  = { class = "^(org\\.pulseaudio\\.pavucontrol|pavucontrol)$" },
    float  = true,
    size   = "650 450",
    center = true,
})

hl.window_rule({
    name  = "nm-connection-editor-float",
    match = { class = "^nm-connection-editor$" },
    float = true,
})

hl.window_rule({
    name  = "pip-pin",
    match = { title = "^Picture-in-Picture$" },
    float = true,
    pin   = true,
    size  = "480 270",
    move  = "(monitor_w-500) (monitor_h-320)",
})

hl.window_rule({
    name   = "copyq-float",
    match  = { class = "^com\\.github\\.hluk\\.copyq$" },
    float  = true,
    size   = "58% 72%",
    center = true,
})

hl.window_rule({
    name   = "share-picker-float",
    match  = { class = "^(org\\.hyprland\\.xdg-desktop-portal-hyprland|hyprland-share-picker)$" },
    float  = true,
    pin    = true,
    center = true,
})

hl.window_rule({
    name    = "media-full-opacity",
    match   = { class = "^(firefox|chromium|mpv|vlc)$" },
    opacity = "1.0 override 1.0 override",
})

hl.window_rule({
    name      = "kitty-scratch",
    match     = { class = "^kitty-scratch$" },
    float     = true,
    size      = "70% 55%",
    center    = true,
    workspace = "special:term",
})
