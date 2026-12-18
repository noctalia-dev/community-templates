#!/usr/bin/env bash
set -euo pipefail

{
  COLOR_FILE="$(dirname "$0")/colors-final"
  [[ -f "$COLOR_FILE" ]] || exit 0

  # 1. Read the file instantly into RAM
  mapfile -t lines < "$COLOR_FILE"

  # 2. Extract and clean the target color
  TARGET="${lines[0]//[# ]/}"
  [[ ${#TARGET} -ge 6 ]] || exit 0
  TARGET=${TARGET:0:6}

  TR=$((16#${TARGET:0:2}))
  TG=$((16#${TARGET:2:2}))
  TB=$((16#${TARGET:4:2}))

  # 3. Extract the mapping array
  MAPPING="${lines[${#lines[@]}-1]}"

  # 3b. Derive dark/light from the surface (background) color's luminance, and point GTK's icon theme at the matching Papirus variant.
  SURFACE="${lines[1]//[# ]/}"
  if [[ ${#SURFACE} -ge 6 ]]; then
    SURFACE=${SURFACE:0:6}
    SR=$((16#${SURFACE:0:2})); SG=$((16#${SURFACE:2:2})); SB=$((16#${SURFACE:4:2}))
    LUMA=$(( (SR*299 + SG*587 + SB*114) / 1000 ))
    ICON_VARIANT="Papirus-Dark"; (( LUMA >= 128 )) && ICON_VARIANT="Papirus-Light"
    command -v gsettings >/dev/null 2>&1 && \
      gsettings set org.gnome.desktop.interface icon-theme "$ICON_VARIANT" 2>/dev/null || true
  fi

  # 4. Math calculation (HSV-based)
  closest=$(
    awk -v r="$TR" -v g="$TG" -v b="$TB" -v m="$MAPPING" '
    function rgb2hsv(r,g,b, mx,mn,d,h,s,v,t) {
      r/=255; g/=255; b/=255
      mx = (r>g)?(r>b?r:b):(g>b?g:b)
      mn = (r<g)?(r<b?r:b):(g<b?g:b)
      v = mx
      d = mx - mn
      if (d == 0) { s = 0; h = 0 }
      else {
        s = d / mx
        if (mx == r) {
          t = (g - b) / d
          if (t < 0) t += 6
          h = 60 * t
        } else if (mx == g) {
          h = 60 * (((b - r) / d) + 2)
        } else {
          h = 60 * (((r - g) / d) + 4)
        }
      }
      return h SUBSEP s SUBSEP v
    }
    BEGIN {
      # weights: hue dominates, saturation moderate, value (brightness) least
      WH = 10
      WS = 1
      WV = 0.3

      split(rgb2hsv(r,g,b), tgt, SUBSEP)
      th = tgt[1]; ts = tgt[2]; tv = tgt[3]

      n = split(m, arr)
      for (i = 1; i <= n; i++) {
        split(arr[i], p, ":")
        cr = strtonum("0x" substr(p[2],1,2))
        cg = strtonum("0x" substr(p[2],3,2))
        cb = strtonum("0x" substr(p[2],5,2))

        split(rgb2hsv(cr,cg,cb), c, SUBSEP)
        ch = c[1]; cs = c[2]; cv = c[3]

        dh = th - ch
        if (dh < 0) dh = -dh
        if (dh > 180) dh = 360 - dh
        dh /= 180

        ds = ts - cs
        dv = tv - cv

        # scale hue term by saturation product so greys/low-sat colors
        # do not get distorted by an undefined/meaningless hue
        d = WH * (ts*cs) * dh*dh + WS * ds*ds + WV * dv*dv

        if (min == "" || d < min) {
          min = d
          name = p[1]
        }
      }
      print name
    }
  ')

  # 5/6. Recolor every installed Papirus variant, not just the base one so Papirus-Dark and Papirus-Light stay in sync too
  [[ -n "$closest" ]] || { echo "Error: no matching folder color found" 1>&2; exit 0; }

  # Locate the system Papirus install via XDG_DATA_DIRS (covers NixOS, Guix
  # and custom prefixes), falling back to the classic FHS locations.
  dirs=()
  IFS=: read -ra dirs <<< "${XDG_DATA_DIRS:-}"
  dirs+=(/usr/local/share /usr/share)

  # papirus-folders recolors by relinking icons in */places, so it needs a
  # writable copy of those dirs. Build a thin overlay in ~/.local/share/icons
  # holding only them: index.theme links back to the system theme, and icon
  # lookups fall through to the system install for everything else, so
  # package updates and fixes keep applying. It is rebuilt on every run, so
  # folder icons added by an update show up too.
  #
  # Only an overlay carrying $marker is ours to replace. Anything else at that
  # path (a manual install, a customized theme, or a full copy made by an
  # earlier version of this template) is moved to $backups, never deleted.
  icons="$HOME/.local/share/icons"
  marker=".noctalia-papirus-icons"
  backups="${XDG_STATE_HOME:-$HOME/.local/state}/noctalia/papirus-icons-backup"
  tmp="" old=""
  trap 'rm -rf ${tmp:+"$tmp"} ${old:+"$old"}' EXIT
  variants=()

  for variant in Papirus Papirus-Dark Papirus-Light; do
    src=""
    for dir in "${dirs[@]}"; do
      if [[ -n "$dir" && -f "$dir/icons/$variant/index.theme" ]]; then
        src="$dir/icons/$variant"
        break
      fi
    done
    [[ -n "$src" ]] || continue

    mkdir -p "$icons"
    tmp="$(mktemp -d "$icons/.$variant.XXXXXX")"
    ln -s "$src/index.theme" "$tmp/index.theme"
    for entry in "$src"/*/; do
      entry="${entry%/}"
      name="${entry##*/}"
      if [[ -L "$entry" && "$(readlink "$entry")" != /* ]]; then
        # Relative links, i.e. size aliases (16x16@2x -> 16x16) and variant
        # links (Papirus-Dark/48x48 -> ../Papirus/48x48), resolve inside the
        # overlay. Absolute ones (into /nix/store) are copied like dirs.
        cp -P "$entry" "$tmp/$name"
      elif [[ -d "$entry/places" ]]; then
        mkdir "$tmp/$name"
        if [[ -L "$entry/places" && "$(readlink "$entry/places")" != /* ]]; then
          cp -P "$entry/places" "$tmp/$name/places"
        else
          cp -a "$(readlink -f "$entry/places")" "$tmp/$name/places"
        fi
      fi
    done
    # mktemp -d makes the dir 0700, and files copied from a read-only store
    # (e.g. /nix/store) keep their read-only mode.
    chmod -R u+w,go+rX "$tmp"
    printf '%s\n' "Folder-color overlay managed by the Noctalia papirus-icons template." \
      "It is rebuilt on every theme change: local edits here are lost." > "$tmp/$marker"

    dest="$icons/$variant"
    if [[ -e "$dest" || -L "$dest" ]] && [[ -L "$dest" || ! -f "$dest/$marker" ]]; then
      mkdir -p "$backups"
      backup="$backups/$variant.$(date +%Y%m%d-%H%M%S)"
      n=0
      while [[ -e "$backup" || -L "$backup" ]]; do backup="${backup%.~*}.~$((++n))"; done
      mv "$dest" "$backup"
      echo "papirus-icons: moved $dest, which this template did not create, to $backup" 1>&2
    fi
    # What is left at $dest is an overlay of ours: swap it for the new one.
    # The old one is staged in a fresh mktemp dir, so nothing is ever
    # deleted from a path that existed before this run.
    if [[ -e "$dest" ]]; then
      old="$(mktemp -d "$icons/.$variant.old.XXXXXX")"
      mv "$dest" "$old/"
    fi
    mv "$tmp" "$dest"
    tmp=""
    [[ -z "$old" ]] || rm -rf "$old"
    old=""
    variants+=("$variant")
  done

  # Pass papirus-folders the overlay's path, not the theme name: by name it
  # searches ~/.icons first and could recolor a theme there instead. It only
  # falls back to sudo when the theme's folder.svg is not writable, so check
  # that first and never let it get there.
  for variant in "${variants[@]}"; do
    if [[ ! -w "$icons/$variant/48x48/places/folder.svg" ]]; then
      echo "Error: $icons/$variant is not writable, skipping it" 1>&2
      continue
    fi
    "$(dirname "$0")/papirus-folders" -t "$icons/$variant" -C "$closest" \
      || echo "Error: papirus-folders failed for $variant" 1>&2
  done
}
