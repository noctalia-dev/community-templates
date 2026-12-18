# Papirus Icons — Noctalia Community Template

Paints the Papirus folder icons with the Noctalia theme's exact colors.

Papirus draws each folder color with three shades (front, back and glyph). This template clones Papirus's `blue` folder
set into a new `noctalia` color set:

| Part of the folder               | Noctalia token                                                    |
| -------------------------------- | ----------------------------------------------------------------- |
| Front                            | `colors.primary`                                                  |
| Glyph (video, download, home, …) | `colors.surface`                                                  |
| Back                             | `colors.primary`, darkened the way Papirus darkens its own colors |

The MIT licensed
[papirus-folders](https://github.com/PapirusDevelopmentTeam/papirus-folders) script then switches the folders to that
set. The icon theme also follows dark/light mode (`Papirus-Dark` / `Papirus-Light`) through `gsettings`.

Papirus Icons installed via your package manager are currently required.

> **Note on system-wide installations:** the system Papirus themes are copied once to `~/.local/share/icons` (or
> `$XDG_DATA_HOME/icons`) and recolored there. The copy does not receive later package updates. Delete it and change the
> theme once to refresh it.
