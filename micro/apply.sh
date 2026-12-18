#!/usr/bin/env bash
set -euo pipefail

config_home="${XDG_CONFIG_HOME:-$HOME/.config}"
json_file="$config_home/micro/settings.json"

mkdir -p "$(dirname "$json_file")"

if [ ! -f "$json_file" ] || [ ! -s "$json_file" ]; then
    echo '{"colorscheme": "noctalia"}' > "$json_file"
    exit 0
fi

tmp_file="$(mktemp "${json_file}.tmp.XXXXXX")"
trap 'rm -f "$tmp_file"' EXIT

# Micro reads settings.json as JSON5, so edit in place; jq would reject comments.
if grep -qE '^[[:space:]]*"colorscheme"[[:space:]]*:[[:space:]]*"[^"]*"' "$json_file"; then
    sed 's/^\([[:space:]]*"colorscheme"[[:space:]]*:[[:space:]]*\)"[^"]*"/\1"noctalia"/' "$json_file" > "$tmp_file"
elif grep -qF '{' "$json_file"; then
    sed '0,/[{]/s/{/{\n  "colorscheme": "noctalia",/' "$json_file" > "$tmp_file"
else
    echo "Error: no '{' found in $json_file; leaving it unchanged" >&2
    exit 1
fi

if ! cmp -s "$json_file" "$tmp_file"; then
    cat "$tmp_file" > "$json_file"
fi
