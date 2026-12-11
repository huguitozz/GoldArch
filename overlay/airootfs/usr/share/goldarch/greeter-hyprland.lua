-- El compositor del login se ejecuta antes de cargar el escritorio del usuario.
local is_vm = os.execute("systemd-detect-virt --vm --quiet") == true

hl.monitor({ output = "", mode = "preferred", position = "auto", scale = is_vm and "1" or "auto" })
hl.env("DMS_RUN_GREETER", "1")
hl.config({ misc = { disable_hyprland_logo = true } })

if is_vm then
    hl.env("QT_SCALE_FACTOR", "1")
    hl.env("QT_SCREEN_SCALE_FACTORS", "")
end
