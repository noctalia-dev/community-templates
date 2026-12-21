#!/usr/bin/env bash
set -euo pipefail

config_home="${XDG_CONFIG_HOME:-$HOME/.config}"
theme_file="$config_home/delta/noctalia.gitconfig"

start_marker="# >>> noctalia delta theme >>>"
end_marker="# <<< noctalia delta theme <<<"

if [ -f "$HOME/.gitconfig" ]; then
    git_config="$HOME/.gitconfig"
elif [ -f "$config_home/git/config" ]; then
    git_config="$config_home/git/config"
else
    git_config=""
fi

if [ -n "$git_config" ]; then
    tmp_file="$(mktemp "${git_config}.tmp.XXXXXX")"
    trap 'rm -f "$tmp_file"' EXIT

    # Only the marked block is removed; everything else is left untouched.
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

    if ! cmp -s "$git_config" "$tmp_file"; then
        cat "$tmp_file" > "$git_config"
    fi
fi

rm -f -- "$theme_file"
