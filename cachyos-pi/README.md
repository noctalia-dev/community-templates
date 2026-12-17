# CachyOS Package Installer

Requires [CachyOS Package Installer](https://github.com/CachyOS/packageinstaller#custom-themes)
(`cachyos-pi`) 2.1.0 or later with custom theme support.

1. Enable **CachyOS Package Installer** in **Noctalia Settings → Templates**.
2. In the installer, open **Settings → Colours**, click **Reload themes** and select **Noctalia**.
3. Under **Appearance**, choose **Follow the desktop**, **Light** or **Dark**.

The theme includes both palettes for the window, sidebar, cards, buttons and status
badges. The home banner and dialog overlay are shared between modes.

Noctalia overwrites `$XDG_CONFIG_HOME/CachyOS/cachyos-pi/noctalia/theme.json`
(`~/.config/CachyOS/cachyos-pi/noctalia/theme.json` by default) on palette changes.
It leaves the installer's settings untouched.

The installer reads the file at startup. If it is already open when the palette
changes, click **Reload themes** again. The installer has no external reload
command, so the template runs no hook.
