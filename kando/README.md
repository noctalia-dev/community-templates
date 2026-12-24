# Kando

Keeps the [Kando](https://kando.menu) pie menu in sync with the active Noctalia palette.

![Kando with the Noctalia theme, dark palette](screenshot.jpg)

![Kando with the Noctalia theme, light palette](light-screenshot.jpg)

## What it themes

The template generates a complete Kando menu theme named **Noctalia** in
`menu-themes/noctalia/`:

- center, parent, child and grandchild item backgrounds, borders and shadows
- menu item icons, including the inverted color used while an item is hovered or active
- connector lines between menu items
- quick-select key badges
- center label text
- selection wedges

Palette roles used:

| Element | Noctalia token |
| --- | --- |
| Item background | `surface_container_high` |
| Item text and icons | `on_surface` |
| Borders, grandchild items, connectors | `outline_variant` |
| Hovered / active highlight | `primary` |
| Icons on highlighted items | `on_primary` |
| Selection wedges | `primary` at 35% / 18% |

Colors are rendered into `kando.css` by Noctalia, so the theme follows the active dark
or light palette automatically: dark palettes produce dark circles with light icons,
light palettes produce light circles with dark icons. No colors are user-editable in
Kando's Menu Themes dialog for this theme.

## Requirements

- [Kando](https://kando.menu) (tested with 3.0.1)
- Noctalia (tested with 5.8.0)

## Setup

1. Install Kando, start it once and create or keep a menu. This creates
   `$XDG_CONFIG_HOME/kando` (or `~/.var/app/menu.kando.Kando/config/kando` for the
   Flatpak build).
2. Enable **Kando** in **Noctalia Settings -> Templates** (community templates), or in
   `settings.toml`:

   ```toml
   [theme.templates]
   community_ids = ["kando"]
   ```

3. Apply the current theme once (change wallpaper/palette, or re-apply the current
   theme with `noctalia msg templates-apply`) so the theme files are generated.
4. Open Kando's **Menu Themes** dialog (from the Kando settings window) and select
   **Noctalia** as the menu theme. If *Enable light/dark mode* is turned on in Kando,
   select **Noctalia** for both the light and dark slots — the generated theme already
   contains the current Noctalia palette for the active mode.

From then on every palette change re-renders the theme. While Kando is running the
post-hook asks it to reload the theme (`kando --reload-menu-theme`); if Kando is closed
the new colors are picked up on its next launch.

## Generated files

Native package:

- `$XDG_CONFIG_HOME/kando/menu-themes/noctalia/theme.css`
- `$XDG_CONFIG_HOME/kando/menu-themes/noctalia/theme.json5`

Flatpak (`menu.kando.Kando`):

- `~/.var/app/menu.kando.Kando/config/kando/menu-themes/noctalia/theme.css`
- `~/.var/app/menu.kando.Kando/config/kando/menu-themes/noctalia/theme.json5`

The Flatpak entries are skipped unless `~/.var/app/menu.kando.Kando` exists.

## Notes

- The generated files are overwritten on every palette change; keep customizations out
  of them.
- Kando caches a loaded menu theme's CSS in its renderer process, so it does not notice
  a rewritten `theme.css` by itself. The post-hook reloads a running Kando; if you
  render the template by hand without the hook, run `kando --reload-menu-theme` (or
  `flatpak run menu.kando.Kando --reload-menu-theme` for the Flatpak build).
- The hook only triggers the reload. It does not edit Kando's configuration or select
  the theme for you; selecting **Noctalia** once in Kando's Menu Themes dialog is
  required.
- Two template entries per installation write `theme.css` and `theme.json5`. The
  `theme.json5` entry is processed first (`index = 0`); the `theme.css` entry carries the
  reload hook (`index = 1`, `hook_async = false`). Noctalia only runs a post-hook when
  that template's output changed, and only `theme.css` changes with the palette, so the
  hook must live on the CSS entry.
