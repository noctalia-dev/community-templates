# Tern

Keeps [Tern](https://stencil.so/tern)'s terminal colors, cursor, 16 ANSI colors, and interface accents in sync with Noctalia. Tested with Tern 0.9.44 on Linux.

![Tern with the Noctalia dark palette](screenshot.png)

![Tern with the Noctalia light palette](light-screenshot.png)

## Setup

1. Enable **Tern** under **Settings → Templates → Community** and apply your Noctalia theme.
2. In Tern's **Settings → Appearance**, select dark appearance and choose `noctalia-dark` under **Theme**. Switch to light appearance and choose `noctalia-light`.
3. Set Tern's appearance to **System** to follow the desktop's light/dark preference.

Noctalia writes `noctalia-dark.css` and `noctalia-light.css` to `$XDG_CONFIG_HOME/tern/themes/` (normally `~/.config/tern/themes/`). This requires Tern's default config location, without a `TERN_CONFIG_DIR` override. Noctalia replaces these two generated files when the palette changes; Tern reloads them without a restart. No hooks run, and the template does not edit Tern's settings.
