# Codex Desktop

Themes the **Codex / ChatGPT desktop app** (Electron) from the Noctalia palette by merging dark and light chrome theme tables into `$CODEX_HOME/config.toml` (default `~/.codex/config.toml`).

The CLI TUI theme is handled separately by the `codex` community template.

## Setup

1. Launch the Codex desktop app at least once so `~/.codex/config.toml` exists.
2. Enable **Codex Desktop** in **Noctalia Settings -> Templates**.
3. Restart the Codex desktop app to pick up palette changes (it reads `config.toml` at startup).

## Managed keys and hook behaviour

`chrome-theme.toml` renders to `$XDG_CACHE_HOME/noctalia/codex-desktop/chrome-theme.toml` using Noctalia's dark and light palette tokens (`surface`, `on_surface`, `primary`, `secondary`, `tertiary`, `error`).

- `apply.sh` merges only `[desktop.appearanceDarkChromeTheme]` and `[desktop.appearanceLightChromeTheme]` (and their `.fonts` and `.semanticColors` sub-tables) into `$CODEX_HOME/config.toml`, leaving all other lines untouched.
- If `python3` is available, `apply.sh` validates the merged TOML with `tomllib` and checks hex colour formats (`#rrggbb`) before writing; on validation failure, `config.toml` is left unchanged.
- Writes are performed in place to preserve symlinks, inode, owner, and permissions.
- `undo.sh` removes the managed chrome theme tables when the template is disabled.

Back up `~/.codex/config.toml` before enabling if you maintain custom `[desktop.appearance*ChromeTheme]` tables there.
