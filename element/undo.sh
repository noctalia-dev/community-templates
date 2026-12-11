#!/usr/bin/env bash
set -euo pipefail

# Removes the theme entry that apply.sh added (tagged "noctalia_template": "element")
# from setting_defaults.custom_themes, drops custom_themes and setting_defaults if that
# leaves them empty, and deletes config.json only if apply.sh created it and nothing
# else is left in it. Custom themes the user added, including one named "Noctalia",
# are never touched. Safe to run repeatedly.

config_home="${XDG_CONFIG_HOME:-$HOME/.config}"
created_list="${XDG_STATE_HOME:-$HOME/.local/state}/noctalia/element/created-configs"

if ! command -v jq >/dev/null 2>&1; then
    echo "Error: jq is required to update Element's config.json" >&2
    exit 1
fi

# Write stdin to $1 atomically: temp file in the same directory, then rename.
# Follows a symlinked config.json and keeps the existing file's permissions.
replace_atomically() {
    local target tmp
    target="$(readlink -f -- "$1")"
    tmp="$(mktemp "${target}.tmp.XXXXXX")"
    if ! cat >"$tmp"; then
        rm -f "$tmp"
        return 1
    fi
    if cmp -s "$target" "$tmp"; then
        rm -f "$tmp"
        return 0
    fi
    chmod --reference="$target" "$tmp"
    mv -f "$tmp" "$target"
}

for dir in \
    "$config_home/Element" \
    "$config_home/Element-Nightly" \
    "$HOME/.var/app/im.riot.Riot/config/Element"; do
    config_file="$dir/config.json"
    [ -f "$config_file" ] || continue
    # Leave files without our entry byte-for-byte alone.
    jq -e '(.setting_defaults.custom_themes // []) | any(.noctalia_template == "element")' \
        "$config_file" >/dev/null || continue

    result="$(jq --indent 4 '
        .setting_defaults.custom_themes |= map(select(.noctalia_template != "element"))
        | if .setting_defaults.custom_themes == [] then del(.setting_defaults.custom_themes) else . end
        | if .setting_defaults == {} then del(.setting_defaults) else . end
    ' "$config_file")"

    if [ "$(jq -c . <<<"$result")" = "{}" ] && grep -qxF "$config_file" "$created_list" 2>/dev/null; then
        rm -f "$config_file"
    else
        printf '%s\n' "$result" | replace_atomically "$config_file"
    fi
done

rm -f "$created_list"
rm -rf "${XDG_CACHE_HOME:-$HOME/.cache}/noctalia/element"
