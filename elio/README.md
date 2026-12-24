# elio

Applies Noctalia's active color palette to [elio](https://github.com/elio-fm/elio), a terminal file
manager. elio keeps colors and icons together in `theme.toml` and has no theme selector, so this
template **merges only the color keys** into your existing `theme.toml` — your icons, file classes,
comments and any other settings are left untouched.

## What is themed

- **Interface palette:** borders, text, muted text, accent, selection, the status bars (selection /
  yank / cut / progress / trash / restore), sidebar and buttons. Background surfaces (page, panels,
  chrome, path bar, code preview) are **transparent** (`none`), so elio inherits the terminal
  background — which Noctalia already themes and which respects your terminal's transparency setting.
- **Code previews:** syntax colors for the built-in code preview (comments, strings, keywords,
  functions, types, and the rest), plus gutter, caret and selection.
- **File entries:** the `color` of every file class, and of the per-extension, per-filename and
  per-directory rules shipped with elio's default theme.

Only colors are changed. Icons and the rule structure are not modified. Every color uses the
`.default` mode, which resolves to the active palette, so the colors follow both **dark and light**
themes automatically.

## Setup

Install elio, then enable **elio** in **Noctalia Settings -> Templates**. No manual configuration is
required. If you do not have a `theme.toml` yet, one is created for you.

## Output paths

- `$XDG_CONFIG_HOME/elio/noctalia-colors.toml` — the rendered colors (input to the hook).
- `$XDG_CONFIG_HOME/elio/theme.toml` — your theme, with the color keys merged in.
- `$XDG_CONFIG_HOME/elio/theme.toml.noctalia-backup` — a one-time copy of your original `theme.toml`.

## Configuration changes

The post-hook (`apply.py`) replaces the managed `color` keys in `theme.toml` and adds any missing
ones; it never touches `icon`, `class`, or unrelated settings. Before the first merge it backs up
your original `theme.toml` to `theme.toml.noctalia-backup`. The backup is written once and kept across
theme changes, so it always reflects your pre-Noctalia theme. If `theme.toml` did not exist, the hook
creates a colors-only one and records an empty backup.

The undo-hook (`apply.py --undo`) runs when you disable the template: it restores `theme.toml` from the backup
(or removes it if the hook created it), then deletes the backup and the rendered colors file. With no
backup it does nothing.

> **Note:** The backup captures your theme at the moment you first enable the template. If you edit
> `theme.toml` afterwards, disabling the template restores that earlier snapshot, not your later
> edits. Both hooks write through symlinks and only rewrite the file when its content changes.

## Prerequisites

- elio (tested against 1.16.0).
- `python3` (standard library only) for the merge/undo hooks.
- A Nerd Font in your terminal so the file and directory icons render correctly.

## How changes take effect

elio reads `theme.toml` at startup and has no live theme reload. After a theme change, restart elio
(or open a new instance) to see the updated colors.