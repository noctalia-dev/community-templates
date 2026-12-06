#!/usr/bin/env bash
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
COLOR_FILE="$HERE/colors-final"
DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
NAME=noctalia
SIZES=(22x22 24x24 32x32 48x48 64x64)
BASE=blue BASE_FRONT=5294e2 BASE_BACK=4877b1 BASE_GLYPH=1d344f
STAMP_VERSION=4

msg() { printf 'papirus-icons: %s\n' "$*" >&2; }

[[ -f "$COLOR_FILE" ]] || exit 0
mapfile -t lines <"$COLOR_FILE"
((${#lines[@]} >= 2)) || exit 0

FRONT="${lines[0]//[# ]/}"
GLYPH="${lines[1]//[# ]/}"
for c in "$FRONT" "$GLYPH"; do
  [[ "$c" =~ ^[0-9a-fA-F]{6}$ ]] || exit 0
done
FRONT="${FRONT,,}" GLYPH="${GLYPH,,}"

# Papirus' own back shade: front x 0.85
BACK=$(printf '%02x%02x%02x' \
  $(((0x${FRONT:0:2} * 85 + 50) / 100)) \
  $(((0x${FRONT:2:2} * 85 + 50) / 100)) \
  $(((0x${FRONT:4:2} * 85 + 50) / 100)))

find_dir() {
  local variant="$1" d
  shift
  for d; do
    [[ -n "$d" && -f "$d/icons/$variant/index.theme" ]] && { printf '%s' "$d/icons/$variant"; return 0; }
  done
  return 1
}

IFS=: read -ra SYS_DIRS <<<"${XDG_DATA_DIRS:-}"
SYS_DIRS+=(/usr/local/share /usr/share)

variants=()
for variant in Papirus Papirus-Dark Papirus-Light; do
  dest="$DATA_HOME/icons/$variant"
  if [[ ! -f "$dest/index.theme" ]]; then
    src="$(find_dir "$variant" "${SYS_DIRS[@]}")" || continue
    src="$(readlink -f "$src")" # NixOS: copy the store path, not the link
    mkdir -p "$DATA_HOME/icons"
    cp -r "$src" "$dest"
    chmod -R u+w "$dest"
  fi
  variants+=("$variant")
done

if ((${#variants[@]} == 0)); then
  msg "Papirus icon theme is not installed"
  exit 1
fi

luma=$(((0x${GLYPH:0:2} * 299 + 0x${GLYPH:2:2} * 587 + 0x${GLYPH:4:2} * 114) / 1000))
want=Papirus-Dark
((luma >= 128)) && want=Papirus-Light
if command -v gsettings >/dev/null 2>&1 && [[ " ${variants[*]} " == *" $want "* ]]; then
  gsettings set org.gnome.desktop.interface icon-theme "$want" 2>/dev/null || true
fi

# Papirus-Dark and Papirus-Light link their folder icons to Papirus
THEME="$DATA_HOME/icons/Papirus"
if [[ ! -f "$THEME/48x48/places/folder-$BASE.svg" ]]; then
  msg "folder-$BASE.svg not found in $THEME"
  exit 1
fi

stamp="$THEME/.noctalia-folders"
want_stamp="$STAMP_VERSION $FRONT $BACK $GLYPH"
current="$(readlink "$THEME/48x48/places/folder.svg" 2>/dev/null || true)"

if [[ "$(cat "$stamp" 2>/dev/null || true)" == "$want_stamp" &&
  -f "$THEME/48x48/places/folder-$NAME-documents.svg" &&
  "$current" == "folder-$NAME.svg" ]]; then
  exit 0
fi

files=()
for size in "${SIZES[@]}"; do
  for f in "$THEME/$size/places/"{folder,user}-"$BASE"{,-*}.svg; do
    [[ -f "$f" && ! -L "$f" ]] && files+=("$f")
  done
done

awk -v base="$BASE" -v name="$NAME" \
  -v bf="#$BASE_FRONT" -v bb="#$BASE_BACK" -v bg="#$BASE_GLYPH" \
  -v nf="#$FRONT" -v nb="#$BACK" -v ng="#$GLYPH" '
  FNR == 1 {
    if (out != "") close(out)
    dir = FILENAME; sub(/[^\/]*$/, "", dir)
    file = substr(FILENAME, length(dir) + 1)
    sub("-" base, "-" name, file)
    out = dir file
  }
  {
    gsub(bf, "\001F"); gsub(toupper(bf), "\001F")
    gsub(bb, "\001B"); gsub(toupper(bb), "\001B")
    gsub(bg, "\001G"); gsub(toupper(bg), "\001G")
    gsub(/\001F/, nf); gsub(/\001B/, nb); gsub(/\001G/, ng)
    print > out
  }' "${files[@]}"

printf '%s\n' "$want_stamp" >|"$stamp"

# Outside USER_HOME, papirus-folders assumes a system install and wants root
user_home="$HOME"
[[ "$THEME" == "$HOME"/* ]] || user_home="$DATA_HOME"

USER_HOME="$user_home" DISABLE_UPDATE_ICON_CACHE=1 "$HERE/papirus-folders" -o -t "$THEME" -C "$NAME" >/dev/null || {
  msg "papirus-folders failed"
  exit 1
}

rm -f "$HOME/.cache/icon-cache.kcache" "/var/tmp/kdecache-$(id -nu)/icon-cache.kcache"
if command -v gtk-update-icon-cache >/dev/null 2>&1; then
  for variant in "${variants[@]}"; do
    gtk-update-icon-cache -qf "$DATA_HOME/icons/$variant" 2>/dev/null || true
  done
fi

exit 0
