# Element

Adds a **Noctalia** custom theme to [Element Desktop](https://element.io) that follows the Noctalia palette.

## What is themed

The theme sets Element's legacy custom-theme colors (room list, timeline, accent) and overrides
[Compound](https://compound.element.io) semantic design tokens, so buttons, menus, dialogs, icons, borders and
text in the newer parts of the UI follow the palette as well. `is_dark` follows Noctalia's current mode, so Element
picks its dark or light base styles to match.

Not themed: username and avatar colors, success/info/warning accents, and any part of Element that uses Compound
base palette tokens directly rather than semantic ones.

## Prerequisites

- Element Desktop, installed natively (`~/.config/Element`), as Element Nightly (`~/.config/Element-Nightly`) or
  as the `im.riot.Riot` Flatpak. The template does nothing for the Element web app.
- `jq` and GNU coreutils, used by the hooks to edit `config.json`.

## Setup

1. Enable **Element** in Noctalia Settings → Templates.
2. Restart Element. It reads `config.json` only at startup.
3. In Element's **Appearance** settings, turn off **Match system theme** and select **Noctalia**.

After a palette or mode change, restart Element to pick up the new colors. Element has no way to reload its config
while running, and the template does not restart it for you.

## Files and hook side effects

- The theme is rendered to `$XDG_CACHE_HOME/noctalia/element/noctalia.json`.
- `apply.sh` adds that theme to `setting_defaults.custom_themes` in `config.json` in every Element config directory
  listed above that exists, and tags the entry with `"noctalia_template": "element"` (Element ignores the extra key).
  On later runs it replaces only the tagged entry. Other keys and other custom themes are left alone.
- If `config.json` already has a custom theme named `Noctalia` without that tag, `apply.sh` leaves that file unchanged
  and exits with a warning. Rename or remove your own theme to use this template.
- If a config directory has no `config.json`, `apply.sh` creates one and records its path in
  `$XDG_STATE_HOME/noctalia/element/created-configs`.
- `config.json` is rewritten atomically (temporary file in the same directory, then rename), keeping its permissions
  and following a symlinked `config.json`. It is re-serialized by `jq` with 4-space indentation.
- `undo.sh` (run when the template is disabled) removes only the tagged entry, removes `custom_themes` and
  `setting_defaults` if that leaves them empty, deletes `config.json` only if `apply.sh` created it and nothing else
  remains in it, and removes the rendered theme. Files without the tagged entry are not touched.

## Caveats

- Element Desktop merges `config.json` over its packaged config **one level deep**. A `setting_defaults` object in
  your `config.json` replaces the packaged `setting_defaults` entirely. If your Element build ships defaults you rely
  on, copy them into your `config.json`; the hook keeps them.
- Custom themes added through Element's `/devtools` are stored in your account and take precedence over the ones in
  `config.json`. If you have any, Noctalia won't appear in the theme list until you remove them there.
