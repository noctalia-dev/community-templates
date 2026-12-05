# Paseo

Themes [Paseo](https://paseo.sh), the desktop app for running coding agents,
with the Noctalia palette in dark and light mode. Colors and mode update live
while Paseo is open.

Tested with Paseo 0.18.1 and Noctalia 5.6.0 on Linux.

## Screenshots

![Paseo with the Noctalia theme in dark mode](screenshot-dark.png)

![Paseo with the Noctalia theme in light mode](screenshot-light.png)

## What it themes

Paseo has no theme file of its own. The template writes the active palette
and mode to a JSON file, and the
[Noctalia Sync for Paseo](https://github.com/wlecki/paseo-noctalia-sync)
plugin turns it into a Paseo theme called **Noctalia**. It covers the
background, text, sidebar, panels, controls, borders, focus ring and accent
color.

## Prerequisites

- Paseo, with its daemon data in the default `~/.paseo` folder. The template
  is skipped until that folder exists. If you moved it with `PASEO_HOME`, use
  a user template with the same input and output paths instead.
- The Noctalia Sync for Paseo plugin, on the same machine and user account
  as Noctalia:

  ```sh
  paseo plugin install git:wlecki/paseo-noctalia-sync --ref v1.0.0
  ```

  You can also install it from Paseo's plugin registry.

## Setup

1. Enable **Paseo** in Noctalia under **Settings → Templates → Browse
   Templates**.
2. In Paseo, open **Settings → Appearance** and select **Noctalia**.

If you already have a user template that writes the same file, remove it so
the two don't overwrite each other.

## Output

`$XDG_STATE_HOME/noctalia-paseo/palette.json` (by default
`~/.local/state/noctalia-paseo/palette.json`). The plugin only reads this file.

## Applying changes

The plugin watches the file, so Paseo repaints as soon as Noctalia's palette
or mode changes. No restart is needed. If the file is missing or invalid,
Paseo keeps the last good colors and falls back to a built-in palette on
first start.

No hooks run, and nothing in Paseo's own config is changed.
