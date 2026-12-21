#!/usr/bin/env python3
"""Merge Noctalia colors into elio's theme.toml, preserving icons and everything else.

elio keeps colors and icons in the same theme.toml and has no theme selector, so a
plain file write would clobber the user's icon overrides. Instead this hook replaces
only the color keys listed in the rendered noctalia-colors.toml, leaving every other
line (icons, class, comments, unrelated sections) untouched. The original theme.toml
is backed up once so `--undo` can restore it exactly.

Run with `--undo` to revert: a non-empty backup is the user's original file and is
restored verbatim; an empty backup means this script created theme.toml from scratch,
so it is removed instead. With no backup there is nothing to revert. The rendered
colors file is removed too.
"""

import os
import re
import shutil
import sys
import tempfile

CONFIG_HOME = os.environ.get("XDG_CONFIG_HOME") or os.path.join(os.path.expanduser("~"), ".config")
ELIO_DIR = os.path.join(CONFIG_HOME, "elio")
COLORS_FILE = os.path.join(ELIO_DIR, "noctalia-colors.toml")
THEME_FILE = os.path.join(ELIO_DIR, "theme.toml")
# Empty backup means "theme.toml did not exist; we created it", so undo removes it.
BACKUP_FILE = THEME_FILE + ".noctalia-backup"

HEADER_RE = re.compile(r"^\[([^\]]+)\]")


def section_id(line):
    m = HEADER_RE.match(line.strip())
    if not m:
        return None
    return m.group(1).replace('"', "").replace("'", "").replace(" ", "")


def key_of(line):
    s = line.strip()
    if not s or s.startswith("#") or s.startswith("[") or "=" not in s:
        return None
    return s.split("=", 1)[0].strip().replace('"', "").replace("'", "").replace(" ", "")


def parse_colors(lines):
    """Ordered map: section_id -> {header, keys: {key: raw_line}}."""
    managed = {}
    cur = None
    for ln in lines:
        sid = section_id(ln)
        if sid is not None:
            cur = managed.setdefault(sid, {"header": ln.strip(), "keys": {}})
            continue
        if cur is None:
            continue
        k = key_of(ln)
        if k is not None:
            cur["keys"][k] = ln.rstrip()
    return managed


def merge(user_lines, managed):
    out = []
    seen_sections = set()
    cur_sid = None
    seen_keys = set()

    def flush_missing():
        if cur_sid in managed:
            for k, raw in managed[cur_sid]["keys"].items():
                if k not in seen_keys:
                    out.append(raw)

    for ln in user_lines:
        sid = section_id(ln)
        if sid is not None:
            flush_missing()
            cur_sid = sid
            seen_keys = set()
            seen_sections.add(sid)
            out.append(ln.rstrip())
            continue
        k = key_of(ln)
        if k is not None and cur_sid in managed and k in managed[cur_sid]["keys"]:
            out.append(managed[cur_sid]["keys"][k])
            seen_keys.add(k)
            continue
        out.append(ln.rstrip())
    flush_missing()

    for sid, data in managed.items():
        if sid not in seen_sections:
            out.append("")
            out.append(data["header"])
            out.extend(data["keys"].values())

    return "\n".join(out).rstrip() + "\n"


def write_through(path, content):
    """Atomic replace, but write through a symlink instead of replacing it."""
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


def write_backup(src):
    """Copy src to BACKUP_FILE atomically; src=None creates an empty backup."""
    directory = os.path.dirname(BACKUP_FILE)
    os.makedirs(directory, exist_ok=True)
    fd, tmp = tempfile.mkstemp(dir=directory, prefix=".backup.tmp.")
    try:
        with os.fdopen(fd, "wb") as out:
            if src is not None:
                with open(src, "rb") as f:
                    shutil.copyfileobj(f, out)
        os.replace(tmp, BACKUP_FILE)
    except BaseException:
        os.unlink(tmp)
        raise


def apply():
    if not os.path.isfile(COLORS_FILE):
        sys.stderr.write(f"Error: rendered elio colors not found at {COLORS_FILE}\n")
        return 1

    with open(COLORS_FILE, encoding="utf-8") as f:
        managed = parse_colors(f.read().splitlines())

    theme_exists = os.path.exists(THEME_FILE)
    backup_exists = os.path.exists(BACKUP_FILE)

    if theme_exists:
        with open(THEME_FILE, encoding="utf-8") as f:
            user_lines = f.read().splitlines()
        if not backup_exists:
            write_backup(THEME_FILE)
    else:
        user_lines = []
        if not backup_exists:
            write_backup(None)

    content = merge(user_lines, managed)

    current = None
    if theme_exists:
        with open(THEME_FILE, encoding="utf-8") as f:
            current = f.read()
    if current != content:
        write_through(THEME_FILE, content)
    return 0


def undo():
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


def main():
    if "--undo" in sys.argv[1:]:
        return undo()
    return apply()


if __name__ == "__main__":
    raise SystemExit(main())
