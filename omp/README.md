# omp (oh-my-pi)

Generates dark and light themes for **omp**, the oh-my-pi coding agent (a Pi
fork; not oh-my-posh).

## What it themes

- text, accent, borders, and muted/dim text
- Markdown headings, links, code, quotes, and lists
- syntax highlighting
- tool output, diffs, and thinking levels
- the status line

## Prerequisites

- omp (tested with 19.4.0)
- Theme files are read from `~/.omp/agent/themes/`

## Setup

Enable **omp (oh-my-pi)** in **Noctalia Settings -> Templates** (or add `omp`
to `community_ids`). The rendered files are:

```text
~/.omp/agent/themes/noctalia-dark.json
~/.omp/agent/themes/noctalia-light.json
```

Select them in omp. In `~/.omp/agent/config.yml`:

```yaml
theme:
  dark: noctalia-dark
  light: noctalia-light
```

You can also pick them from omp's theme picker. Restart omp after a palette
change.

## Caveats

- The two files are explicit dark and light themes; a Noctalia mode switch does
  not change their contents. omp chooses the slot.
- Background colors are intentionally empty so the terminal background and
  transparency show through.
- Success and warning use fixed green/yellow values because the Noctalia
  palette has no semantic green/yellow roles.
- The theme files are replaced on palette changes; back up custom themes.
- This template writes only theme JSON files; it does not edit omp settings.
