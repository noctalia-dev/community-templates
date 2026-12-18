# Papirus Icons — Noctalia Community Template

Applies the closest color from the MIT licensed [papirus-folders](https://github.com/PapirusDevelopmentTeam/papirus-folders) script

Papirus Icons installed via your package manager are currently required.

Note: If anyone finds a way to enforce the exact matugen colors without the appearance pitfalls other implementations had, feel free to replace this theme.

## What the hook changes

- **Icon theme:** sets `org.gnome.desktop.interface icon-theme` to `Papirus-Dark` or `Papirus-Light`, depending on how light the palette's surface color is.
- **Folder colors:** recolors folders in a thin overlay at `~/.local/share/icons/Papirus`, `Papirus-Dark` and `Papirus-Light`. The system install is never modified, so no root is needed.

The overlay holds only the `places/` icon dirs (about 45 MB instead of a ~390 MB full copy). Its `index.theme` links to the system theme, and every other icon is looked up in the system install. Papirus updates from your package manager therefore keep applying. The overlay is rebuilt on every theme change, so folder icons added by an update show up too.

The hook only replaces overlays it built itself, which it marks with a `.noctalia-papirus-icons` file. Anything else at those paths, such as a Papirus you installed or customized by hand, is moved to `~/.local/state/noctalia/papirus-icons-backup/` (named after the variant and the time), never deleted. To restore one, disable the template and move it back.

Earlier versions of this template made a full copy of each Papirus variant in `~/.local/share/icons`. That copy was never refreshed, so it hid every later Papirus update. Those copies carry no marker, so the first run of this version moves them to the backup folder too. They are about 390 MB each: once the overlay works for you, you can delete the backup folder.

To go back to stock Papirus, disable the template and delete `~/.local/share/icons/Papirus{,-Dark,-Light}`.
