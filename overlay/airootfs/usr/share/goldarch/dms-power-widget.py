"""Match the GoldArch energy indicator to the selected hardware profile."""

import json
import os
import shutil
from pathlib import Path
from tempfile import TemporaryDirectory

PROFILE = Path("/etc/goldarch/perfil")
CONFIG_DIR = Path(os.environ.get("XDG_CONFIG_HOME") or Path.home() / ".config")
SETTINGS = CONFIG_DIR / "dms/settings.json"


def main():
    if not PROFILE.is_file() or not SETTINGS.is_file():
        return
    profile = PROFILE.read_text().strip()
    if profile not in ("desktop", "laptop"):
        return
    with SETTINGS.open() as config:
        settings = json.load(config)

    for bar in settings.get("barConfigs", []):
        if bar.get("id") != "default":
            continue
        for widget in bar.get("rightWidgets", []):
            if isinstance(widget, dict) and widget.get("id") == "battery":
                enabled = profile == "laptop"
                if widget.get("enabled") == enabled:
                    return
                widget["enabled"] = enabled
                with TemporaryDirectory(dir=SETTINGS.parent) as temp_dir:
                    updated = Path(temp_dir) / SETTINGS.name
                    with updated.open("w") as config:
                        json.dump(settings, config, ensure_ascii=False, indent=2)
                        config.write("\n")
                    # Conserva el modo y la ACL que permiten a Dux Greeter leer los ajustes.
                    shutil.copystat(SETTINGS, updated)
                    os.replace(updated, SETTINGS)
                return


if __name__ == "__main__":
    main()
