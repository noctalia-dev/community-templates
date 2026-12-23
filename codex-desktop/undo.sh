#!/usr/bin/env bash
# Noctalia undo hook for the "codex-desktop" template.
# Removes only the managed [desktop.appearance*ChromeTheme] tables from
# $CODEX_HOME/config.toml, preserving all other settings and file inode/mode.
set -euo pipefail

codex_home="${CODEX_HOME:-$HOME/.codex}"
config_file="$codex_home/config.toml"

if [ ! -f "$config_file" ]; then
    exit 0
fi

tmp_file="$(mktemp "${config_file}.tmp.XXXXXX")"
trap 'rm -f "$tmp_file"' EXIT

awk '
    BEGIN {
        managed_re = "^desktop\\.appearance(Light|Dark)ChromeTheme(\\.(fonts|semanticColors))?$"
        banner_re = "^#[[:space:]]*Managed by the Noctalia \"codex-desktop\" template"
    }

    function table_name(line,   v) {
        v = line
        sub(/[[:space:]]*#.*/, "", v)
        gsub(/[[:space:]]/, "", v)
        if (substr(v, 1, 1) != "[") return ""
        sub(/^\[/, "", v)
        sub(/\]$/, "", v)
        gsub(/["\047]/, "", v)
        return v
    }

    {
        name = table_name($0)
        is_banner = ($0 ~ banner_re)

        if (name != "" || is_banner) {
            if (name ~ managed_re || is_banner) {
                skipping = 1
                next
            }
            skipping = 0
        }

        if (!skipping) {
            print
        }
    }
' "$config_file" >"$tmp_file"

if command -v python3 >/dev/null 2>&1; then
    python3 - "$tmp_file" <<'PY'
import sys, tomllib
with open(sys.argv[1], "rb") as fh:
    tomllib.load(fh)
PY
fi

if cmp -s "$config_file" "$tmp_file"; then
    exit 0
fi

cat "$tmp_file" >"$config_file"
