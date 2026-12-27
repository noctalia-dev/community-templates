# omp (oh-my-pi)

Noctalia palette theme for **omp**, the oh-my-pi coding agent (not oh-my-posh). The rendered theme follows the active Noctalia palette and updates while omp is running.

Tested with omp 19.8.4 and Noctalia 5.7.0 on Arch Linux.

## Screenshots

![omp with the Noctalia dark palette](screenshots/dark.png)

![omp with the Noctalia light palette](screenshots/light.png)

## What it themes

- UI text, accents, borders, muted text, and dim text
- Markdown headings, links, code blocks, quotes, and lists
- syntax highlighting
- tool output, diffs, and thinking-level colors
- status line segments
- terminal ANSI palette, used by omp's colorful Markdown and status colors

## Prerequisites

- omp 19.8.4 or newer (tested with 19.8.4)
- default agent directory `~/.omp/agent`
- Noctalia 5.7 or newer (tested with 5.7.0)

## Setup

1. Enable **omp (oh-my-pi)** in **Noctalia Settings -> Templates** (or add `omp` to `community_ids`).
2. Select the generated theme in `~/.omp/agent/config.yml`:

   ```yaml
   theme:
     dark: noctalia
     light: noctalia
   ```

The template writes only:

`~/.omp/agent/themes/noctalia.json`

No hooks run and no other application config is modified. If the theme file did not exist when omp started, restart omp once so it loads the custom theme.

## Applying changes

Noctalia renders the active palette (dark or light) into the same file whenever the theme or wallpaper changes. Both omp theme slots point at that file, so omp follows Noctalia's current mode. omp polls the current custom theme file and reloads it live; no restart is needed after the first load.

## Caveats

- The output file is overwritten on every palette change. Back up local edits to `~/.omp/agent/themes/noctalia.json`.
- Only the default agent directory (`~/.omp/agent`) is targeted. Named profiles (`omp --profile`) and a custom `PI_CODING_AGENT_DIR` use a different themes directory and need a user template pointing there.
- No hooks, no network access, and no omp settings are edited by the template.
