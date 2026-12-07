#!/usr/bin/env bash
set -euo pipefail

# Removes the "Noctalia" entry that apply.sh added to setting_defaults.custom_themes,
# drops custom_themes and setting_defaults if that leaves them empty, deletes
# config.json if nothing else is left in it, and removes the rendered theme.
# Safe to run repeatedly.

config_home="${XDG_CONFIG_HOME:-$HOME/.config}"

if ! command -v jq >/dev/null 2>&1; then
    echo "Error: jq is required to update Element's config.json" >&2
    exit 1
fi

for dir in \
    "$config_home/Element" \
    "$config_home/Element-Nightly" \
    "$HOME/.var/app/im.riot.Riot/config/Element"; do
    config_file="$dir/config.json"
    [ -f "$config_file" ] || continue

    tmp_file="$(mktemp "${config_file}.tmp.XXXXXX")"
    jq --indent 4 '
        if (.setting_defaults.custom_themes | type) == "array" then
            .setting_defaults.custom_themes |= map(select(.name != "Noctalia"))
            | if .setting_defaults.custom_themes == [] then del(.setting_defaults.custom_themes) else . end
            | if .setting_defaults == {} then del(.setting_defaults) else . end
        else . end
    ' "$config_file" >"$tmp_file"

    if [ "$(jq -c . "$tmp_file")" = "{}" ]; then
        rm -f "$tmp_file" "$config_file"
    else
        cmp -s "$config_file" "$tmp_file" || cat "$tmp_file" >"$config_file"
        rm -f "$tmp_file"
    fi
done

rm -rf "${XDG_CACHE_HOME:-$HOME/.cache}/noctalia/element"
