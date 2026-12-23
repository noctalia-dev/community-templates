# OpenCode Desktop

Generates a local OpenCode Desktop (Rune) GUI theme plugin (`Noctalia`) with both light and dark palettes from Noctalia.

The OpenCode terminal TUI is themed separately by the `opencode` community template.

## Setup

1. Enable **OpenCode Desktop** in **Noctalia Settings -> Templates**. Noctalia writes the Psychoscript plugin to:
   - `$XDG_CONFIG_HOME/opencode/plugins/noctalia-theme/package.json`
   - `$XDG_CONFIG_HOME/opencode/plugins/noctalia-theme/gui-experimental/plugin.toml`
   - `$XDG_CONFIG_HOME/opencode/plugins/noctalia-theme/gui-experimental/init.js`
2. Register the plugin directory in `$XDG_CONFIG_HOME/opencode/opencode.json` (using the expanded path to your config directory):

```json
{
  "plugins": [
    "/home/<you>/.config/opencode/plugins/noctalia-theme"
  ]
}
```

3. Open OpenCode Desktop, click **Enable** in the **Enable plugin "Noctalia Theme"?** prompt, and select **Noctalia** in **Settings -> Appearance -> Theme**.

## Live updates and caveats

OpenCode Desktop watches the `gui-experimental` plugin directory via `inotify` and hot-reloads palette changes automatically; no post-hook or restart is needed. The generated `package.json`, `plugin.toml`, and `init.js` files are overwritten on every palette change. Requires OpenCode Desktop 2.6+ (Rune / Psychoscript plugin runtime).
