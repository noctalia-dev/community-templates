#!/usr/bin/env python3
"""Grava o tema Noctalia nas configurações do editor do Redot (com o editor fechado)."""

import configparser
import os
import re
import subprocess
import sys
from pathlib import Path

XDG_CONFIG = Path(os.environ.get("XDG_CONFIG_HOME") or Path.home() / ".config")
CONFIG_DIRS = (
    XDG_CONFIG / "redot",  # nativo
    Path.home() / ".var/app/org.redotengine.Redot/config/redot",  # Flatpak
)


def version(path):
    return tuple(int(n) for n in re.findall(r"\d+", path.stem))


def color(value):
    r, g, b = (int(value[i : i + 2], 16) / 255 for i in (1, 3, 5))
    return f"Color({r:.6f}, {g:.6f}, {b:.6f}, 1)"


def apply(config):
    """Aplica o tema em uma instalação. Devolve False se ela não estiver pronta."""
    files = sorted(config.glob("editor_settings-*.tres"), key=version)
    ini_path = config / "noctalia-editor.ini"
    if not files or not ini_path.exists():
        return False

    ini = configparser.ConfigParser()
    ini.read(ini_path)
    settings = {
        "interface/theme/follow_system_theme": "false",
        "interface/theme/use_system_accent_color": "false",
        "interface/theme/preset": '"Custom"',
        "interface/theme/base_color": color(ini["editor"]["base_color"]),
        "interface/theme/accent_color": color(ini["editor"]["accent_color"]),
        "text_editor/theme/color_theme": '"noctalia"',
    }

    target = files[-1]
    text = target.read_text()
    if "[resource]\n" not in text:
        sys.exit(f"Warning: formato inesperado em {target}.")
    for key, value in settings.items():
        line = f"{key} = {value}"
        text, found = re.subn(rf"^{re.escape(key)} = .*$", lambda _: line, text, flags=re.M)
        if not found:
            text = text.replace("[resource]\n", f"[resource]\n{line}\n", 1)

    backup = target.with_name(target.name + ".bak")
    if not backup.exists():
        backup.write_bytes(target.read_bytes())
    tmp = target.with_name(target.name + ".tmp")
    tmp.write_text(text)
    tmp.replace(target)
    return True


def main():
    # O Redot regrava o arquivo de configurações e apagaria a mudança.
    if subprocess.run(["pgrep", "-i", "^redot"], stdout=subprocess.DEVNULL).returncode == 0:
        sys.exit("Warning: feche o Redot e rode apply.py de novo para aplicar o tema.")

    # Lista, e não gerador: todas as instalações precisam ser processadas.
    if not any([apply(config) for config in CONFIG_DIRS]):
        sys.exit("Warning: abra e feche o Redot uma vez e reaplique o tema no Noctalia.")


if __name__ == "__main__":
    main()
