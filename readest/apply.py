#!/usr/bin/env python3
"""Merge Noctalia's latest palette when Readest has released its profile."""
import fcntl
import json
import os
from pathlib import Path
import re
import shutil
import tempfile
import time

config = Path(os.getenv("XDG_CONFIG_HOME") or Path.home() / ".config")
cache = Path(os.getenv("XDG_CACHE_HOME") or Path.home() / ".cache")
settings = config / "com.bilingify.readest/settings.json"
palette = config / "com.bilingify.readest/noctalia-theme.json"
cef = cache / "com.bilingify.readest/cef"


def reader_open():
    # CEF holds an exclusive POSIX lock on the profile's local storage.
    for path in cef.glob("Profile-*/Local Storage/leveldb/LOCK"):
        try:
            with path.open("rb") as handle:
                fcntl.lockf(handle, fcntl.LOCK_SH | fcntl.LOCK_NB)
        except BlockingIOError:
            return True
        except FileNotFoundError:
            continue
    return False


def sync():
    theme = json.loads(palette.read_text())
    if theme["name"] != "noctalia" or not all(
        re.fullmatch(r"#[0-9a-fA-F]{6}", theme["colors"][mode][key])
        for mode in ("light", "dark") for key in ("bg", "fg", "primary")
    ):
        raise ValueError("Invalid Noctalia palette")
    original = settings.read_bytes()
    data = json.loads(original)
    themes = data["globalReadSettings"].setdefault("customThemes", [])
    for i, item in enumerate(themes):
        if item["name"] == "noctalia":
            if item == theme:
                return
            themes[i] = theme
            break
    else:
        themes.append(theme)
    backup = settings.with_name("settings.before-noctalia.json")
    if not backup.exists():
        shutil.copy2(settings, backup)
    with tempfile.NamedTemporaryFile(dir=settings.parent, delete=False) as tmp:
        tmp.write(json.dumps(data, ensure_ascii=False, separators=(",", ":")).encode())
    try:
        if not reader_open() and settings.read_bytes() == original:
            os.replace(tmp.name, settings)
    finally:
        Path(tmp.name).unlink(missing_ok=True)


if __name__ == "__main__" and settings.exists():
    with palette.with_suffix(".lock").open("a") as lock:
        try:
            fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except BlockingIOError:
            raise SystemExit
        while reader_open():
            time.sleep(1)
        sync()
