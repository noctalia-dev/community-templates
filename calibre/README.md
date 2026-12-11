# calibre

Themes the interface of [calibre](https://calibre-ebook.com/), the e-book manager: window and dialog backgrounds, the
book list, buttons, tooltips, selected items and links. Both of calibre's palettes, dark and light, are set, and
calibre's color mode follows Noctalia's.

![calibre, dark](screenshots/dark.jpg)

![calibre, light](screenshots/light.jpg)

The same, with the Rosé Pine scheme:

![calibre, dark, Rosé Pine](screenshots/dark-rose-pine.jpg)

![calibre, light, Rosé Pine](screenshots/light-rose-pine.jpg)

Tested with calibre 9.17.0, native build. Needs calibre 7.5 or newer and `jq`. Also supports the Flatpak build
(`com.calibre_ebook.calibre`).

## Setup

1. Launch calibre once, so it creates its settings file, then quit it.
2. Enable **calibre** in *Settings -> Templates*.

Nothing else is needed. In calibre, the palette shows up under *Preferences -> Look & feel -> Main interface -> Adjust
colors* as **noctalia**.

## How it works

calibre has no theme file. It keeps its palettes in `gui.json`, together with all its other interface settings. So the
template renders the palette to Noctalia's cache, and `apply.sh` merges it into `gui.json` with `jq`:

- adds a palette named `noctalia` to `dark_palettes` and `light_palettes`
- selects it as the dark and the light palette (`dark_palette_name`, `light_palette_name`)
- sets the color mode (`color_palette`) to Noctalia's current mode, `dark` or `light`

Nothing else in `gui.json` changes, and the file is only rewritten when the result differs.

| Build   | Rendered palette                         | calibre settings                                               |
| ------- | ---------------------------------------- | -------------------------------------------------------------- |
| native  | `~/.cache/noctalia/calibre/native.json`  | `~/.config/calibre/gui.json`                                   |
| Flatpak | `~/.cache/noctalia/calibre/flatpak.json` | `~/.var/app/com.calibre_ebook.calibre/config/calibre/gui.json` |

Each entry is skipped when its build of calibre is not installed. The Flatpak settings folder is ordinary storage on the
host, and the hook writes it from outside the sandbox, so no `flatpak override` is needed.

Colors used:

| calibre color                             | Used for                   | Noctalia color              |
| ----------------------------------------- | -------------------------- | --------------------------- |
| Window                                    | General background         | `surface_container`         |
| Base                                      | Text inputs, book list     | `surface`                   |
| AlternateBase                             | Alternating table rows     | `surface_container_low`     |
| Button                                    | Buttons                    | `surface_container_high`    |
| ToolTipBase                               | Tooltips                   | `surface_container_highest` |
| WindowText, Text, ButtonText, ToolTipText | Main text                  | `on_surface`                |
| PlaceholderText                           | Placeholder text in inputs | `on_surface_variant`        |
| Highlight                                 | Selected items             | `primary_container`         |
| HighlightedText                           | Text on selected items     | `on_primary_container`      |
| Accent, Link                              | Emphasis, links            | `primary`                   |
| LinkVisited                               | Visited links              | `tertiary`                  |
| BrightText                                | Warning-style text         | `error`                     |
| Disabled text (every `*-disabled` color)  | Greyed-out text            | `outline`                   |

## When changes take effect

calibre reads its colors only at startup, so restart calibre after a theme change.

The hook also writes `gui.json` while calibre is open. But calibre keeps its own copy of these settings in memory and
writes it back when it quits, which can put the previous palette back. If that happens, apply the theme again with
calibre closed: change the theme, or run `noctalia msg templates-apply`.

## Disabling

Disabling the template removes the `noctalia` palettes, switches calibre back to its built-in palettes, and sets the
color mode to calibre's default, *System default*. If you had chosen *Light* or *Dark* before, pick it again under
*Adjust colors*. Quit calibre before disabling the template, for the same reason as above: when it quits, calibre can
write the `noctalia` palette back. If it does, pick another palette under *Adjust colors*.

## Limitations

- The page colors in calibre's e-book viewer are set in the viewer's own preferences and are not themed.
- While the template is on, calibre's *System default* color mode is replaced by Noctalia's mode.
- With `CALIBRE_USE_SYSTEM_THEME=1` set, calibre uses the system Qt style and ignores its own palettes.
