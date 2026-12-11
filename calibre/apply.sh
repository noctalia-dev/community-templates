#!/usr/bin/env bash
# shellcheck disable=SC2016 # $name and $p in the filters are jq variables
#
# Merge the rendered palette into calibre's gui.json and select it, or take it
# out again.
#
# calibre keeps its interface palettes in gui.json together with all its other
# GUI settings, so the palette cannot be a file of its own.
#
# Usage: apply.sh {native|flatpak} [undo]
set -euo pipefail

flatpak_id="com.calibre_ebook.calibre"
name="noctalia"
install="${1:-}"
action="${2:-apply}"

case "$install" in
    native) gui="${XDG_CONFIG_HOME:-$HOME/.config}/calibre/gui.json" ;;
    flatpak) gui="$HOME/.var/app/$flatpak_id/config/calibre/gui.json" ;;
    *)
        echo "Usage: $0 {native|flatpak} [undo]" >&2
        exit 2
        ;;
esac
palette="${XDG_CACHE_HOME:-$HOME/.cache}/noctalia/calibre/$install.json"

tmp=""
trap 'rm -f -- "$tmp"' EXIT

# Run jq over gui.json and replace the file only when the result differs.
# calibre writes sorted keys, two-space indent and no final newline.
update_gui() {
    tmp="$(mktemp "$gui.tmp.XXXXXX")"
    jq -jS --indent 2 --arg name "$name" "$@" "$gui" >"$tmp"
    if cmp -s "$gui" "$tmp"; then
        rm -f -- "$tmp"
    else
        chmod --reference="$gui" "$tmp"
        mv -- "$tmp" "$gui"
    fi
}

if ! command -v jq >/dev/null 2>&1; then
    echo "Warning: the calibre template needs jq." >&2
    exit 1
fi

if [ "$action" = undo ]; then
    rm -f -- "$palette"
    [ -f "$gui" ] || exit 0
    jq -e --arg name "$name" '
        .dark_palettes[$name] or .light_palettes[$name]
        or .dark_palette_name == $name or .light_palette_name == $name
    ' "$gui" >/dev/null || exit 0
    # "system" is calibre's default color_palette.
    update_gui '
        del(.dark_palettes[$name], .light_palettes[$name])
        | if .dark_palette_name == $name or .light_palette_name == $name
          then .color_palette = "system" else . end
        | if .dark_palette_name == $name then .dark_palette_name = "" else . end
        | if .light_palette_name == $name then .light_palette_name = "" else . end
    '
    exit 0
fi

# This build of calibre is not installed. requires_path skips only the render,
# so a forced re-apply still runs this hook.
[ -d "${gui%/*}" ] || exit 0

# Noctalia shows a failed hook's "Warning:" line in Settings.
if [ ! -f "$gui" ]; then
    echo "Warning: $gui not found. Launch calibre once, then apply the theme again." >&2
    exit 1
fi

update_gui --slurpfile p "$palette" '
    .dark_palettes[$name] = $p[0].dark
    | .light_palettes[$name] = $p[0].light
    | .dark_palette_name = $name
    | .light_palette_name = $name
    | .color_palette = $p[0].mode
'
