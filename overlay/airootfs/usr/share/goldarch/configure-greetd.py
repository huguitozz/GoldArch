"""Configure the upstream Dux greeter for the installed Hyprland session."""

import configparser
import json
import shutil
from pathlib import Path

sddm = configparser.ConfigParser(interpolation=None)
sddm.read("/etc/sddm.conf")
autologin = sddm.get("Autologin", "User", fallback="")

config = """[terminal]
vt = 1

[default_session]
user = "greeter"
command = "/usr/bin/dms-greeter --command hyprland -C /usr/share/goldarch/greeter-hyprland.lua"
"""
if autologin:
    config += (
        "\n[initial_session]\n"
        f"user = {json.dumps(autologin, ensure_ascii=False)}\n"
        'command = "/usr/bin/start-hyprland"\n'
    )

Path("/etc/greetd/config.toml").write_text(config)


# Desbloquea el llavero con la contraseña de greetd si se inicia sesión manualmente.
pam = Path("/etc/pam.d/greetd")
lines = pam.read_text().splitlines()
for phase in ("auth", "session"):
    for index, line in enumerate(lines):
        fields = line.partition("#")[0].split()
        if fields[:1] == [phase] and "pam_gnome_keyring.so" in fields:
            if phase == "session" and "auto_start" not in fields:
                lines[index] = line.replace("pam_gnome_keyring.so", "pam_gnome_keyring.so auto_start", 1)
            break
    else:
        options = " auto_start" if phase == "session" else ""
        lines.append(f"{phase} optional pam_gnome_keyring.so{options}")
pam.write_text("\n".join(lines) + "\n")

# El login arranca como greeter, antes de que exista una sesión de usuario.
# Inicializa la caché que lee Dux sin enlazarla al directorio personal.
cache = Path("/var/cache/dms-greeter")
cache.mkdir(mode=0o750, parents=True, exist_ok=True)
shutil.chown(cache, user="greeter", group="greeter")
defaults = Path("/etc/skel")
for filename, source in (
    ("settings.json", defaults / ".config/dms/settings.json"),
    ("session.json", defaults / ".local/state/dms/session.json"),
):
    data = source.read_bytes()
    try:
        with (cache / filename).open("xb") as target:
            target.write(data)
    except FileExistsError:
        # Conserva una configuración ya sincronizada por el usuario.
        pass
