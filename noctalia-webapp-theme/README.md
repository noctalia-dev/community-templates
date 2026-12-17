# Noctalia Web App Theme

Exports the active Noctalia palette in an envelope consumed by the
**Noctalia Web App Theme** browser extension. The palette JSON is written to:

```
$XDG_CACHE_HOME/noctalia/webapp-theme/theme.json
```

The extension listens for this file through a small native-messaging host and
applies the palette (surfaces, text, accent, and light/dark polarity) to
supported web apps:

- Slack, WhatsApp Web, GitHub, Linear, Discord, Outlook, Notion, HEY
- YouTube and DuckDuckGo (homepage + search results)

![Dark palette applied to DuckDuckGo](screenshots/dark.png)
![Light palette applied to DuckDuckGo](screenshots/light.png)

## What it themes

The template renders `theme.json` with the active Noctalia colors, including
the full 16-color terminal palette. The extension turns those values into CSS
for each supported site. When you change palette or switch light/dark mode:

1. Noctalia re-renders `theme.json`.
2. The template `post_hook` runs `apply.sh notify`, which sends `SIGUSR1` to
   every running native host.
3. The host re-reads `theme.json` and pushes it to the browser extension.
4. Open supported web-app tabs repaint immediately.

The template itself writes no app config. It only renders the palette file and
signals the local host.

## Requirements

- Noctalia v5.7.0 (tested with 5.7.0)
- Linux desktop with Chromium-family browser or Firefox/Zen
- The Noctalia Web App Theme extension, version 0.4.10 or newer:
  - Source / releases: <https://github.com/Kushal0924/noctalia-webapp-theme>
  - Signed Chromium CRX: `crx/noctalia-webapp-theme.crx` in the repository
  - Firefox/Zen XPI: `xpi/noctalia-webapp-theme.xpi`
- `bash` + coreutils (no extra runtime dependencies)

The extension and host are desktop-only; native messaging is not available in
Firefox for Android.

## Setup

1. Install the extension in your browser(s).
   - For a local self-signed build, follow the repository README to load the
     CRX/XPI or unpacked extension.
2. Register the native-messaging host. Enable this community template in
   Noctalia first so its files are downloaded to
   `$XDG_STATE_HOME/noctalia/community-templates/noctalia-webapp-theme`, then
   run install (the Chromium ID is the browser-assigned extension ID; the
   optional second argument defaults to the XPI's Gecko ID):

   ```bash
   bash "${XDG_STATE_HOME:-$HOME/.local/state}/noctalia/community-templates/noctalia-webapp-theme/apply.sh" \
     install akladjadkeobifolmfpgpliidmlhmjid noctalia-webapp-theme@noctalia.local
   ```

   If you install the extension from the Chrome Web Store, pass the store
   item ID instead of the self-signed ID. For Firefox/Zen only, the Gecko ID
   `noctalia-webapp-theme@noctalia.local` is kept across builds.

   The host registers:
   - Chromium-family: `<profile>/NativeMessagingHosts/com.noctalia.webapp_theme.json`
   - Firefox/Zen: `~/.mozilla/native-messaging-hosts/com.noctalia.webapp_theme.json`

   Re-run `apply.sh install ...` after moving the template directory or
   changing extension IDs. `apply.sh uninstall` removes the manifests.

3. Restart the browser fully, then open a supported site. On Firefox/Zen,
   open the extension options and click **Grant site access** if prompted
   (Firefox treats host permissions as optional).

## Per-site setup

Some sites have their own light/dark setting that must be set to follow the
system:

| Site | Setting | Where |
| --- | --- | --- |
| WhatsApp Web | **System default** | Settings → Theme |
| GitHub | **Sync with system** | Settings → Appearance → Theme |
| Linear | **System preference** | `Ctrl+K` → "Change interface theme" |
| Discord | **Sync with computer** | Settings → Appearance → Theme |
| Notion | **Use system setting** | Settings → My settings → Appearance |

YouTube and DuckDuckGo need no extra setup. DuckDuckGo's homepage and SERP use
two style systems; the extension pins its light/dark classes and remaps the
SERP's literal runtime colors onto the active palette.

## How it was tested

- App/browser versions tested: Noctalia 5.7.0, Chromium 158.0.8127.88, Zen 1.25.1b
- Applied the active dark palette and confirmed DuckDuckGo picked it up.
- Applied a light palette and confirmed DuckDuckGo flipped to light mode.
- Re-applied the template twice and confirmed `theme.json` stayed valid and
  the host remained responsive (`apply.sh notify` is idempotent; installing
  manifests overwrites the same files in place).

## Hook behavior / caveats

- `post_hook` only runs `apply.sh notify`: sends `SIGUSR1` to PID files under
  `${XDG_RUNTIME_DIR:-/tmp}/noctalia-webapp-theme/`. It writes no app config and
  is idempotent.
- `apply.sh install` is a manual setup command, not a hook. It writes only
  the browser native-messaging needs.
- The extension derives light/dark mode from the luminance of the rendered
  `bg` color, so no separate mode variable is required.
- The native host is push-only: it streams local palette JSON to the extension
  over stdio and makes no network requests.

## License

MIT. The extension and native-host sources are forked from
[`scottjones/omarchy-webapp-theme`](https://github.com/scottjones/omarchy-webapp-theme)
(MIT); see `LICENSE`.
