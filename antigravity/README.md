# Antigravity

Generates dark and light custom theme seeds for Antigravity Desktop.

Enable **Antigravity** in **Noctalia Settings -> Templates**. The generated file is `~/.gemini/config/theme.json`.

## Setup and hook

Install `jq`, which the Bash post-hook uses to merge the generated `userSettings.customThemeSeedsDark` and `userSettings.customThemeSeedsLight` (with `preset` cleared so custom seeds take effect) into `~/.gemini/config/config.json`. Other settings, including an existing `themeMode`, are retained. If the config does not exist, the hook creates it with `themeMode` set to `THEME_MODE_INHERIT`.

When `$XDG_CONFIG_HOME/Antigravity/app_storage.json` exists, the hook also updates `hubSurfaceBackgroundColor` to match the active Noctalia surface colour so the Electron window startup background matches the theme.

Back up `config.json` before enabling: the hook writes it without making a backup. Restart Antigravity Desktop if a running window does not pick up the updated palette immediately.
