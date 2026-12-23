#!/usr/bin/env python3
"""Seleciona o tema Noctalia no kritarc (nativo e Flatpak)."""

import os
import re
import subprocess
import sys
from pathlib import Path

HOME = Path.home()
FLATPAK = HOME / ".var/app/org.kde.krita"
# (kritarc, pasta de dados)
INSTALLS = (
    (
        Path(os.environ.get("XDG_CONFIG_HOME") or HOME / ".config") / "kritarc",
        Path(os.environ.get("XDG_DATA_HOME") or HOME / ".local/share"),
    ),
    (FLATPAK / "config/kritarc", FLATPAK / "data"),
)


def select_theme(text):
    """Devolve o kritarc com Theme=Noctalia no grupo [theme], sem tocar no resto."""
    group = re.search(r"^\[theme\][ \t]*\n(?:(?!\[).*(?:\n|$))*", text, re.M)
    if not group:
        return text.rstrip("\n") + "\n\n[theme]\nTheme=Noctalia\n"
    body, found = re.subn(r"^Theme=.*$", "Theme=Noctalia", group[0], flags=re.M)
    if not found:
        body = body.replace("\n", "\nTheme=Noctalia\n", 1)
    return text[: group.start()] + body + text[group.end() :]


def main():
    pending = []
    for rc, data in INSTALLS:
        if rc.exists() and (data / "krita/color-schemes/Noctalia.colors").exists():
            old = rc.read_text()
            new = select_theme(old)
            if new != old:
                pending.append((rc, old, new))

    # Já selecionado: as cores novas entram na próxima abertura do Krita.
    if not pending:
        return

    # O Krita regrava o tema ao fechar e desfaria a mudança.
    if subprocess.run(["pgrep", "-x", "krita"], stdout=subprocess.DEVNULL).returncode == 0:
        sys.exit("Warning: feche o Krita e rode apply.py de novo para selecionar o tema.")

    for rc, old, new in pending:
        backup = rc.with_name("kritarc.noctalia.bak")
        if not backup.exists():
            backup.write_text(old)
        tmp = rc.with_name("kritarc.tmp")
        tmp.write_text(new)
        tmp.replace(rc)


if __name__ == "__main__":
    main()
