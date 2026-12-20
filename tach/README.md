# tach

Themes [tach](https://github.com/l1a/tach), a pure-Rust terminal system monitor with braille wave graphs, mirrored
I/O horizons, and animated glow bars, with colors from the Noctalia palette.

![tach with the Noctalia theme, dark palette](screenshot-dark.png)

![tach with the Noctalia theme, light palette](screenshot-light.png)

## What it themes

Noctalia renders a theme fragment at `$XDG_CONFIG_HOME/tach/themes/noctalia.toml` (`~/.config/tach/themes/noctalia.toml`
by default) setting `theme = "custom"` and all semantic `[colors]` slots:

| `tach` key | Role | Noctalia token |
| --- | --- | --- |
| `bg` | background surface | `surface` |
| `surface` | elevated surface (tab bar, modals, headers) | `surface_container` |
| `fg` | primary text | `on_surface` |
| `fg_muted` | secondary labels and metadata | `on_surface_variant` |
| `fg_dim` | dimmed text and inactive items | `outline` |
| `rule` | borders, rules, and recessed bar tracks | `outline_variant` |
| `accent` | active tabs, highlights, and accents | `primary` |
| `cpu` | CPU total wave and core bars | `primary` |
| `cpu_sys` | CPU kernel/system series | `error` |
| `cpu_iowait` | CPU I/O wait series | `terminal_normal_yellow` |
| `mem_active` | active memory segment | `secondary` |
| `mem_cached` | cached memory segment | `terminal_normal_yellow` |
| `mem_buffers` | buffer memory segment | `terminal_normal_cyan` |
| `mem_slab` | slab memory segment | `tertiary` |
| `mem_zram` | ZRAM / swap bar and legend | `terminal_normal_cyan` |
| `gpu` | GPU utilization wave | `tertiary` |
| `vram` | VRAM bar and wave | `terminal_normal_magenta` |
| `net_rx` | network receive wave | `terminal_normal_cyan` |
| `net_tx` | network transmit wave | `tertiary` |
| `disk_r` | disk read wave | `primary` |
| `disk_w` | disk write wave | `terminal_normal_magenta` |
| `good` | healthy status and PSI `< 5%` | `terminal_normal_green` |
| `warn` | warning status and PSI `>= 5%` | `terminal_normal_yellow` |
| `crit` | critical status and PSI `>= 25%` | `error` |
| `selection_bg` | selected row background | `surface_container_high` |
| `selection_fg` | selected row text | `on_surface` |

`tach`'s `derive_glow_ramp` automatically computes matching 5-stop HSL glow ramps for all waves and bars, lightening
toward white on dark backgrounds and deepening on light backgrounds.

## Prerequisites

- **tach 0.3.6 or newer** (for `--write-config` and `include_optional` support).
- **Python 3.11 or newer** (`tomllib`, used by `apply.sh` and `undo.sh` to validate `config.toml` before replacing it).
- A tach config file at `$XDG_CONFIG_HOME/tach/config.toml` (`~/.config/tach/config.toml`). Generate the stock
  annotated config once if you do not have one yet:

  ```sh
  tach --write-config
  ```

## Setup

1. Enable **tach** in Noctalia under **Settings -> Templates** (community templates), or in `settings.toml` /
   `config.toml`:

   ```toml
   [theme.templates]
   community_ids = ["tach"]
   ```

2. Apply a theme (change wallpaper/palette, toggle dark/light mode, or run `noctalia msg templates-apply`).

3. Run `tach` — subsequent launches load `themes/noctalia.toml` automatically, so colors update immediately on every
   theme change.

> [!NOTE]
> Any top-level `theme` or `[colors]` keys set directly in `config.toml` take precedence over included files. To
> temporarily preview a built-in preset while keeping the Noctalia include enabled, pass `tach --theme <name>` on the
> command line (e.g., `tach --theme tokyo-night`).

## What the hooks do

- **`apply.sh`** checks `$XDG_CONFIG_HOME/tach/config.toml` (failing loudly without creating a file if `config.toml` is
  missing) and ensures top-level `include_optional` references `"themes/noctalia.toml"`:
  - Inserts `include_optional = "themes/noctalia.toml"` before the first `[table]` header if unset.
  - Upgrades an existing scalar `include_optional = "other.toml"` into `["other.toml", "themes/noctalia.toml"]`, or
    appends `"themes/noctalia.toml"` to an existing array.
  - Leaves `config.toml` untouched (byte-identical no-op) if top-level `include_optional` already loads
    `"themes/noctalia.toml"`.
  - Parses and validates the rewritten TOML with `python3` (`tomllib`) before updating `config.toml`, leaving the live
    config untouched on any parse or validation error.
- **`undo.sh`** removes `"themes/noctalia.toml"` from top-level `include_optional` (preserving any other included files,
  or dropping `include_optional` if nothing remains), validates the rewritten TOML before modifying `config.toml`, and
  deletes `$XDG_CONFIG_HOME/tach/themes/noctalia.toml`.

## Tested against

- tach `0.3.12`
