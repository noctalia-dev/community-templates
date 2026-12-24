#!/usr/bin/env bash
set -euo pipefail

config_file="${HOME}/.gemini/config/config.json"
theme_file="${HOME}/.gemini/config/theme.json"
app_storage="${XDG_CONFIG_HOME:-$HOME/.config}/Antigravity/app_storage.json"

if [ -f "$config_file" ]; then
    tmp_file="$(mktemp "${config_file}.tmp.XXXXXX")"
    trap 'rm -f "$tmp_file"' EXIT
    jq -s '
        .[0].userSettings.customThemeSeedsDark = .[1].userSettings.customThemeSeedsDark
        | .[0].userSettings.customThemeSeedsLight = .[1].userSettings.customThemeSeedsLight
        | .[0]
    ' "$config_file" "$theme_file" >"$tmp_file"
    if ! cmp -s "$config_file" "$tmp_file"; then
        cat "$tmp_file" >"$config_file"
    fi
    rm -f "$tmp_file"
else
    jq '{userSettings: .userSettings}' "$theme_file" >"$config_file"
fi

if [ -f "$app_storage" ]; then
    tmp_storage="$(mktemp "${app_storage}.tmp.XXXXXX")"
    trap 'rm -f "${tmp_file:-}" "$tmp_storage"' EXIT
    jq -s '
        .[0].hubSurfaceBackgroundColor = .[1].hubSurfaceBackgroundColor
        | .[0]
    ' "$app_storage" "$theme_file" >"$tmp_storage"
    if ! cmp -s "$app_storage" "$tmp_storage"; then
        cat "$tmp_storage" >"$app_storage"
    fi
    rm -f "$tmp_storage"
fi
