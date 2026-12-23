#!/usr/bin/env bash
set -euo pipefail

codex_home="${CODEX_HOME:-$HOME/.codex}"
config_file="$codex_home/config.toml"
fragment_file="${XDG_CACHE_HOME:-$HOME/.cache}/noctalia/codex-desktop/chrome-theme.toml"

if [ ! -f "$config_file" ]; then
    echo "Error: Codex config not found at $config_file" >&2
    exit 1
fi

if [ ! -f "$fragment_file" ]; then
    echo "Error: rendered fragment not found at $fragment_file" >&2
    exit 1
fi

# A managed region starts at one of the theme table headers and runs until the
# next header that is not one of them, so the .fonts and .semanticColors
# sub-tables are replaced along with their parent.
#
# Caveat: this is line oriented, so a multi-line array added under one of the
# managed tables later would not be skipped correctly.
tmp_file="$(mktemp "${config_file}.tmp.XXXXXX")"
trap 'rm -f "$tmp_file"' EXIT

awk '
    BEGIN {
        # Assigned here rather than via -v because -v reprocesses backslash
        # escapes and would turn an escaped dot into a plain dot.
        managed_re = "^desktop\\.appearance(Light|Dark)ChromeTheme(\\.(fonts|semanticColors))?$"
        # The rendered fragment leads with a banner comment that sits above the
        # first table header, so it has to count as managed too. Otherwise the
        # old banner is printed as ordinary text and a new one is inserted above
        # it, and the comment grows by one line on every run.
        banner_re = "^#[[:space:]]*Managed by the Noctalia \"codex-desktop\" template"
    }

    # Returns the table name for a header line, or "" for anything else.
    # Handles bare and quoted table names.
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

    function emit(   i) {
        # Keep one blank line before the block, but do not stack them up.
        if (prev != "") print ""
        for (i = 1; i <= frag_lines; i++) {
            print frag[i]
            prev = frag[i]
        }
        emitted = 1
    }

    FILENAME == ARGV[1] { frag[++frag_lines] = $0; next }

    {
        name = table_name($0)
        is_banner = ($0 ~ banner_re)

        if (name != "" || is_banner) {
            if (name ~ managed_re || is_banner) {
                if (!emitted) emit()
                skipping = 1
                next
            }
            skipping = 0
        }

        if (!skipping) {
            print
            prev = $0
        }
    }

    END {
        if (frag_lines == 0) exit 3
        if (!emitted) emit()
    }
' "$fragment_file" "$config_file" >"$tmp_file" || {
    echo "Error: fragment merge failed, leaving $config_file untouched" >&2
    exit 1
}

# Safety net: never install a config that does not parse, or that lost the
# tables we are supposed to manage. On failure the original is left alone.
if command -v python3 >/dev/null 2>&1; then
    if ! python3 - "$tmp_file" <<'PY'
import sys, tomllib

with open(sys.argv[1], "rb") as fh:
    cfg = tomllib.load(fh)

desktop = cfg.get("desktop", {})
if not isinstance(desktop, dict):
    sys.exit("desktop is not a table")

for variant in ("Dark", "Light"):
    name = f"appearance{variant}ChromeTheme"
    table = desktop.get(name)
    if not isinstance(table, dict):
        sys.exit(f"missing desktop.{name}")
    for key in ("accent", "ink", "surface", "contrast", "opaqueWindows", "accentSource"):
        if key not in table:
            sys.exit(f"missing {key} in desktop.{name}")
    for key in ("accent", "ink", "surface"):
        value = table[key]
        if not (isinstance(value, str) and len(value) == 7 and value[0] == "#"):
            sys.exit(f"{key}={value!r} in desktop.{name} is not a 6-digit hex colour")
    for sub in ("fonts", "semanticColors"):
        if not isinstance(table.get(sub), dict):
            sys.exit(f"missing desktop.{name}.{sub}")
PY
    then
        echo "Error: merged config failed validation, leaving $config_file untouched" >&2
        exit 1
    fi
fi

if cmp -s "$config_file" "$tmp_file"; then
    exit 0
fi

# Rewrite in place rather than mv, so the inode, owner and mode are preserved.
cat "$tmp_file" >"$config_file"
echo "codex-desktop: applied chrome theme to $config_file (restart the app to see it)"
