# Papirus Icons — Noctalia Community Template

Applies the closest color from the MIT licensed [papirus-folders](https://github.com/PapirusDevelopmentTeam/papirus-folders) script

Papirus Icons installed via your package manager are currently required.

Note: If anyone finds a way to enforce the exact matugen colors without the appearance pitfalls other implementations had, feel free to replace this theme.

## What the hook changes

- **Icon theme:** sets `org.gnome.desktop.interface icon-theme` to `Papirus-Dark` or `Papirus-Light`, depending on how light the palette's surface color is.
- **Folder colors:** recolors folders in a thin overlay at `~/.local/share/icons/Papirus`, `Papirus-Dark` and `Papirus-Light`. The system install is never modified, so no root is needed.

The overlay holds only the `places/` icon dirs (about 45 MB instead of a ~390 MB full copy). Its `index.theme` links to the system theme, and every other icon is looked up in the system install. Papirus updates from your package manager therefore keep applying. The overlay is rebuilt on every theme change, so folder icons added by an update show up too.

Earlier versions of this template made a full copy of each Papirus variant in `~/.local/share/icons`. That copy was never refreshed, so it hid every later Papirus update. The hook replaces those copies with the overlay on its next run.

To go back to stock Papirus, disable the template and delete `~/.local/share/icons/Papirus{,-Dark,-Light}`.
