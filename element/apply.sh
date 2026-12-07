#!/usr/bin/env bash
set -euo pipefail

# Adds (or refreshes) the rendered "Noctalia" theme in setting_defaults.custom_themes
# of each installed Element Desktop's config.json. Other keys and other custom themes
# are kept; config.json is created only inside an existing Element config directory.

theme_file="${XDG_CACHE_HOME:-$HOME/.cache}/noctalia/element/noctalia.json"
config_home="${XDG_CONFIG_HOME:-$HOME/.config}"

if ! command -v jq >/dev/null 2>&1; then
    echo "Error: jq is required to update Element's config.json" >&2
    exit 1
fi

found=false
for dir in \
    "$config_home/Element" \
    "$config_home/Element-Nightly" \
    "$HOME/.var/app/im.riot.Riot/config/Element"; do
    [ -d "$dir" ] || continue
    found=true

    config_file="$dir/config.json"
    [ -f "$config_file" ] || echo '{}' >"$config_file"

    tmp_file="$(mktemp "${config_file}.tmp.XXXXXX")"
    jq --indent 4 --slurpfile theme "$theme_file" '
        .setting_defaults.custom_themes = (
            [(.setting_defaults.custom_themes // [])[] | select(.name != $theme[0].name)]
            + $theme
        )
    ' "$config_file" >"$tmp_file"
    if ! cmp -s "$config_file" "$tmp_file"; then
        cat "$tmp_file" >"$config_file"
    fi
    rm -f "$tmp_file"
done

if [ "$found" != true ]; then
    echo "Error: no Element Desktop config directory found" >&2
    exit 1
fi
