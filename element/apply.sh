#!/usr/bin/env bash
set -euo pipefail

# Adds (or refreshes) the rendered "Noctalia" theme in setting_defaults.custom_themes
# of each installed Element Desktop's config.json. Other keys and other custom themes
# are kept; config.json is created only inside an existing Element config directory.
#
# The entry is tagged with "noctalia_template": "element" so that later runs and
# undo.sh only ever touch the entry this script wrote. A "Noctalia" theme the user
# added themselves is never replaced: that config is skipped with a warning.

theme_file="${XDG_CACHE_HOME:-$HOME/.cache}/noctalia/element/noctalia.json"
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
    if [ -e "$target" ]; then
        if cmp -s "$target" "$tmp"; then
            rm -f "$tmp"
            return 0
        fi
        chmod --reference="$target" "$tmp"
    else
        chmod 644 "$tmp"
    fi
    mv -f "$tmp" "$target"
}

if [ ! -s "$theme_file" ]; then
    echo "Error: rendered theme not found at $theme_file" >&2
    exit 1
fi

found=false
conflict=false
for dir in \
    "$config_home/Element" \
    "$config_home/Element-Nightly" \
    "$HOME/.var/app/im.riot.Riot/config/Element"; do
    [ -d "$dir" ] || continue
    found=true
    config_file="$dir/config.json"

    if [ -f "$config_file" ]; then
        if jq -e '(.setting_defaults.custom_themes // [])
                  | any(.name == "Noctalia" and .noctalia_template != "element")' \
            "$config_file" >/dev/null; then
            echo "Warning: $config_file already has a custom theme named \"Noctalia\" that Noctalia did not add; leaving it unchanged" >&2
            conflict=true
            continue
        fi
        source_json="$(cat "$config_file")"
    else
        source_json='{}'
        mkdir -p "$(dirname "$created_list")"
        grep -qxF "$config_file" "$created_list" 2>/dev/null || echo "$config_file" >>"$created_list"
    fi

    # Render into a variable first, so a jq failure stops the script before
    # anything is written.
    result="$(jq --indent 4 --slurpfile theme "$theme_file" '
        .setting_defaults.custom_themes = (
            [(.setting_defaults.custom_themes // [])[] | select(.noctalia_template != "element")]
            + [$theme[0] + {noctalia_template: "element"}]
        )
    ' <<<"$source_json")"
    printf '%s\n' "$result" | replace_atomically "$config_file"
done

if [ "$found" != true ]; then
    echo "Error: no Element Desktop config directory found" >&2
    exit 1
fi
if [ "$conflict" = true ]; then
    exit 1
fi
