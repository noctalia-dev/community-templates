# mpv (uosc)

Applies Noctalia's palette to [uosc](https://github.com/tomasklaen/uosc), mpv's
on-screen controller.

## What it themes

- timeline and volume bar
- menu background and text
- window border and curtain

It does not recolor video output, subtitles, or mpv's built-in OSD.

## Prerequisites

- mpv
- uosc, installed as an mpv script

The template writes uosc's script-opts file, not mpv's main `mpv.conf`.

## Setup

Enable **mpv (uosc)** in **Noctalia Settings -> Templates** (or add `mpv` to
`community_ids`). The rendered file is:

```text
$XDG_CONFIG_HOME/mpv/script-opts/uosc.conf
```

Restart mpv, or reopen the video, so uosc reads the new configuration. The
template also sets `timeline_style`, the timeline/volume sizes, and
`menu_type_to_search`; it does not set a language or a custom `controls` list.

## Caveats

- The rendered file replaces the whole `uosc.conf`. Back up or merge any
  custom `controls`, `languages`, or script-specific settings before enabling.
- uosc must be installed; stock mpv ignores this file.
- The template follows the current Noctalia mode through uosc's `default`
  color tokens.

Tested with mpv 0.42.0 and uosc from nixpkgs (`mpv-with-scripts`).
