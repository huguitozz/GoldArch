-- GoldArch: mosaico, acentos dorados y atajos de escritorio.
-- Las pantallas virtuales pueden anunciar un tamaño físico que infla la escala automática.
local is_vm = os.execute("systemd-detect-virt --vm --quiet") == true
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = is_vm and "1" or "auto" })

if is_vm then
    -- Evita multiplicadores adicionales del toolkit en la sesión virtual.
    hl.env("QT_SCALE_FACTOR", "1")
    hl.env("QT_SCREEN_SCALE_FACTORS", "")
    hl.env("GDK_SCALE", "1")
    hl.env("GDK_DPI_SCALE", "1")
end
hl.env("XCURSOR_THEME", "breeze_cursors")
hl.env("XCURSOR_SIZE", "24")

-- Reutiliza el mapa XKB que guarda el instalador para el sistema.
local keyboard_config = ""
local keyboard_file = io.open("/etc/X11/xorg.conf.d/00-keyboard.conf", "r")
if keyboard_file then
    keyboard_config = keyboard_file:read("*a")
    keyboard_file:close()
end

local function xkb(option, fallback)
    return keyboard_config:match('Option%s+"' .. option .. '"%s+"([^"]*)"') or fallback
end

hl.config({
    -- Evita cambios de modo HDR al entrar en pantalla completa (p. ej. en Brave).
    render = { cm_auto_hdr = 0 },
    general = {
        gaps_in = 6,
        gaps_out = 12,
        border_size = 2,
        col = {
            active_border = { colors = { "rgba(e9b84aff)", "rgba(a66830ff)" }, angle = 45 },
            inactive_border = "rgba(41414dcc)",
        },
        resize_on_border = true,
        layout = "dwindle",
    },
    decoration = {
        rounding = 8,
        blur = { enabled = true, size = 5, passes = 2 },
        shadow = { enabled = true, range = 10, render_power = 3, color = 0xbb0b0910 },
    },
    animations = { enabled = true },
    dwindle = { preserve_split = true },
    misc = { disable_hyprland_logo = true, force_default_wallpaper = 0 },
    input = {
        kb_layout = xkb("XkbLayout", "us"),
        kb_variant = xkb("XkbVariant", ""),
        kb_model = xkb("XkbModel", ""),
        kb_options = xkb("XkbOptions", ""),
        touchpad = { tap_to_click = true, natural_scroll = true },
    },
})
hl.curve("goldarch", { type = "bezier", points = { {0.22, 1}, {0.36, 1} } })
hl.curve("goldarchSpring", { type = "spring", mass = 1, stiffness = 238, damping = 24 })
hl.animation({ leaf = "windows", enabled = true, speed = 5, spring = "goldarchSpring" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 4, bezier = "goldarch", style = "popin 93%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 3, bezier = "goldarch", style = "popin 94%" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 4, bezier = "goldarch", style = "slide" })
hl.animation({ leaf = "layersIn", enabled = true, speed = 3, bezier = "goldarch", style = "fade" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 2, bezier = "goldarch", style = "fade" })
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

hl.on("hyprland.start", function()
    hl.exec_cmd("python /usr/share/goldarch/dms-power-widget.py; exec dms run")
    hl.exec_cmd("/usr/local/bin/goldarch-primer-inicio")
end)

local function launch(keys, command)
    hl.bind(keys, hl.dsp.exec_cmd(command))
end

launch("SUPER + Return", "foot")
launch("SUPER + E", "nautilus")
launch("SUPER + B", "brave")
launch("SUPER + Space", "dms ipc call spotlight toggle")
launch("SUPER + M", "dms ipc call control-center toggle")
launch("SUPER + Slash", "foot -e less /usr/share/goldarch/hyprland-shortcuts.txt")
launch("SUPER + SHIFT + S", "bash /usr/share/goldarch/hyprland-screenshot")
launch("SUPER + SHIFT + L", "dms ipc call lock lock")
hl.bind("SUPER + Q", hl.dsp.window.close())
hl.bind("SUPER + F", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }))
hl.bind("SUPER + SHIFT + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
hl.bind("SUPER + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind("SUPER + SHIFT + M", hl.dsp.exit())
hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })

for _, direction in ipairs({ "left", "right", "up", "down" }) do
    hl.bind("SUPER + " .. direction, hl.dsp.focus({ direction = direction }))
end
for workspace = 1, 10 do
    local key = workspace % 10
    hl.bind("SUPER + " .. key, hl.dsp.focus({ workspace = workspace }))
    hl.bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({ workspace = workspace }))
end

local repeatable = { locked = true, repeating = true }
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), repeatable)
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), repeatable)
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl set 5%+"), repeatable)
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -n1 set 5%-"), repeatable)
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })
