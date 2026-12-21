#!/usr/bin/env bash
set -euo pipefail

config_home="${XDG_CONFIG_HOME:-$HOME/.config}"
theme_file="$config_home/delta/noctalia.gitconfig"

if [ ! -f "$theme_file" ]; then
    echo "Error: rendered delta theme not found at $theme_file" >&2
    exit 1
fi

if [ -f "$HOME/.gitconfig" ]; then
    git_config="$HOME/.gitconfig"
elif [ -f "$config_home/git/config" ]; then
    git_config="$config_home/git/config"
else
    echo "Error: no global Git config found at ~/.gitconfig or $config_home/git/config" >&2
    exit 1
fi

start_marker="# >>> noctalia delta theme >>>"
end_marker="# <<< noctalia delta theme <<<"

tmp_file="$(mktemp "${git_config}.tmp.XXXXXX")"
trap 'rm -f "$tmp_file"' EXIT

# Drop any previous managed block so reruns update it without duplicating it.
awk -v start_marker="$start_marker" -v end_marker="$end_marker" '
    $0 == start_marker { skipping = 1; next }
    skipping {
        if ($0 == end_marker) {
            skipping = 0
        }
        next
    }
    { print }
' "$git_config" > "$tmp_file"

if [ -s "$tmp_file" ] && [ -n "$(tail -c1 "$tmp_file")" ]; then
    echo >> "$tmp_file"
fi

printf '%s\n' "$start_marker" "[include]" "    path = $theme_file" "$end_marker" >> "$tmp_file"

if ! cmp -s "$git_config" "$tmp_file"; then
    cat "$tmp_file" > "$git_config"
fi
