"""Configure the upstream Dux greeter for the installed Hyprland session."""

import configparser
import json
from pathlib import Path

sddm = configparser.ConfigParser(interpolation=None)
sddm.read("/etc/sddm.conf")
autologin = sddm.get("Autologin", "User", fallback="")

config = """[terminal]
vt = 1

[default_session]
user = "greeter"
command = "/usr/bin/dms-greeter --command hyprland"
"""
if autologin:
    config += (
        "\n[initial_session]\n"
        f"user = {json.dumps(autologin, ensure_ascii=False)}\n"
        'command = "/usr/bin/start-hyprland"\n'
    )

Path("/etc/greetd/config.toml").write_text(config)
