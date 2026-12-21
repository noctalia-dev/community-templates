# Super Productivity

Overrides the accent and brand colors of the Super Productivity desktop app's
built-in **liquid-glass** theme.

## What it themes

- `--lg-accent`, `--lg-accent-hover`, `--lg-accent-active`
- `--brand`
- `--palette-primary-500` and `--palette-primary-contrast-500`
- `--c-primary`, `--c-info`, `--focus-ring`

Surfaces and semantic colors stay as the upstream theme defines them. The file
contains both the light and dark variants; the app selects one with its own
`body.isDarkTheme` state.

## Prerequisites

- Super Productivity desktop (tested with 20.1.0)
- The built-in **liquid-glass** theme selected in Super Productivity

## Setup

Enable **Super Productivity** in **Noctalia Settings -> Templates** (or add
`super-productivity` to `community_ids`). The rendered file is:

```text
$XDG_CONFIG_HOME/superProductivity/styles.css
```

Super Productivity reads `styles.css` from its userData directory at startup.
Restart the app after enabling or after changing the palette.

## Caveats

- This is not a full app theme; it only overrides identity colors on top of
  liquid-glass.
- The output replaces any existing `styles.css`. Back up custom styles before
  enabling.
- The app's own light/dark setting drives the `body.isDarkTheme` block; the
  template renders both variants into the same file, so a Noctalia mode switch
  does not require a re-render.
- The template does not edit Super Productivity's data or settings.
