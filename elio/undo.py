#!/usr/bin/env python3
"""Revert apply.py: restore the pre-Noctalia theme.toml from the backup.

A non-empty backup is the user's original file and is restored verbatim. An empty
backup means apply.py created theme.toml from scratch, so it is removed instead.
With no backup there is nothing to revert. The rendered colors file is removed too.
"""

import os
import sys
import tempfile

CONFIG_HOME = os.environ.get("XDG_CONFIG_HOME") or os.path.join(os.path.expanduser("~"), ".config")
ELIO_DIR = os.path.join(CONFIG_HOME, "elio")
COLORS_FILE = os.path.join(ELIO_DIR, "noctalia-colors.toml")
THEME_FILE = os.path.join(ELIO_DIR, "theme.toml")
BACKUP_FILE = THEME_FILE + ".noctalia-backup"


def write_through(path, content):
    if os.path.islink(path):
        with open(path, "w", encoding="utf-8") as f:
            f.write(content)
        return
    directory = os.path.dirname(path)
    os.makedirs(directory, exist_ok=True)
    fd, tmp = tempfile.mkstemp(dir=directory, prefix=".theme.tmp.")
    try:
        with os.fdopen(fd, "w", encoding="utf-8") as f:
            f.write(content)
        os.replace(tmp, path)
    except BaseException:
        os.unlink(tmp)
        raise


def main():
    if os.path.exists(BACKUP_FILE):
        if os.path.getsize(BACKUP_FILE) == 0:
            if os.path.lexists(THEME_FILE):
                os.remove(THEME_FILE)
        else:
            with open(BACKUP_FILE, encoding="utf-8") as f:
                write_through(THEME_FILE, f.read())
        os.remove(BACKUP_FILE)

    if os.path.lexists(COLORS_FILE):
        os.remove(COLORS_FILE)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())