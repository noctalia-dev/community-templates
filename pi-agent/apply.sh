#!/usr/bin/env bash
set -euo pipefail

agent_dir="${PI_CODING_AGENT_DIR:-$HOME/.pi/agent}"
case "$agent_dir" in
    \~/*) agent_dir="$HOME/${agent_dir#\~/}" ;;
esac
if [[ "$agent_dir" != /* ]]; then
    printf '%s\n' 'PI_CODING_AGENT_DIR must be an absolute path or start with ~/.' >&2
    exit 1
fi

if [ "${1:-}" = output ]; then
    printf '%s/themes/noctalia.json\n' "$agent_dir"
    exit 0
fi

config_file="$agent_dir/settings.json"

mkdir -p "$(dirname "$config_file")"

write_if_changed() {
    local target="$1" tmp="$2"
    if [ ! -e "$target" ] && [ ! -L "$target" ]; then
        mv "$tmp" "$target"
        return
    fi
    if ! cmp -s "$target" "$tmp"; then
        cat "$tmp" >"$target"
    fi
    rm -f "$tmp"
}

if [ ! -f "$config_file" ]; then
    echo '{"theme": "noctalia"}' >"$config_file"
    exit 0
fi

tmp_file="$(mktemp "${config_file}.tmp.XXXXXX")"
if grep -q '"theme"' "$config_file"; then
    sed 's/"theme"[[:space:]]*:[[:space:]]*"[^"]*"/"theme": "noctalia"/' "$config_file" >"$tmp_file"
else
    sed '1s/{/{\n  "theme": "noctalia",/' "$config_file" >"$tmp_file"
fi
write_if_changed "$config_file" "$tmp_file"
