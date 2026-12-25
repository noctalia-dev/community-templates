# Pace

Themes [Pace](https://github.com/fahadshahbaz/pace) using your active Noctalia palette.

## What is themed

Generates Pace's optional `colors.ini` override file covering:

- Background, surfaces, and borders (`bg`, `surface`, `sub_surface`, `border`, `border_alpha`)
- Foreground typography (`text`, `text_muted`, `text_subtle`)
- Accent, error, and overflow states (`accent`, `error`, `overflow`)

Both dark and light palettes are supported automatically.

## Prerequisites

- Pace `v0.3.0` or newer (tested against `v0.4.0`)

## Setup

No manual setup is needed. Enable **Pace** in Noctalia under **Settings -> Templates**, and Noctalia will write the generated palette directly to Pace's config directory.

No hooks are used and `config.ini` is never modified.

## Generated file

- `$XDG_CONFIG_HOME/pace/colors.ini` (defaults to `~/.config/pace/colors.ini`)

## Applying changes

- On Pace `v0.4.0`, `colors.ini` is loaded at startup, so restart Pace after changing your Noctalia theme.
- Disabling the template stops future updates; remove `~/.config/pace/colors.ini` if you want to revert to your built-in Pace theme.

## Overwrite notice

This template overwrites `$XDG_CONFIG_HOME/pace/colors.ini` whenever your Noctalia theme changes.
