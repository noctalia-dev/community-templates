# qBittorrent

Themes the [qBittorrent](https://www.qbittorrent.org/) desktop client: the window palette, transfer-list states, log
and RSS colors. Colors only; the layout is unchanged.

![qBittorrent, dark](screenshot.png)

![qBittorrent, light](light-screenshot.png)

Tested with qBittorrent 5.2.4 (Qt 6.11). Requires qBittorrent 4.6 or newer. Works with the native and Flatpak builds.

## Setup

1. Enable **qBittorrent** in *Settings -> Templates*.
2. In qBittorrent, open *Tools -> Options -> Behavior*, tick **Use custom UI Theme** and select the rendered
   `config.json`:
   - native: `~/.local/share/noctalia/qbittorrent/config.json`
   - Flatpak: `~/.var/app/org.qbittorrent.qBittorrent/data/noctalia/qbittorrent/config.json`
3. Restart qBittorrent.

This is a one-time step. Noctalia re-renders the theme on every palette change, and qBittorrent picks it up the next
time it starts.
