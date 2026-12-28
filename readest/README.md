# Readest

Adds a **Noctalia** theme to Readest’s Theme Color picker. Its light and dark
variants use the palette’s surface for the page, on-surface for the text,
and primary for the accent.

Launch the native Linux CEF build of Readest once, then enable **Readest** in
Noctalia’s template settings. The hook requires Python 3. If Readest is open,
fully quit it. On the next launch, choose **Noctalia** under **Theme Color**.

Noctalia renders both variants into
`$XDG_CONFIG_HOME/com.bilingify.readest/noctalia-theme.json`. The hook waits
for an open reader to release its CEF profile, then merges the latest colors
into the custom theme named `noctalia` in the adjacent `settings.json`. It
saves a one-time copy in `settings.before-noctalia.json` before the first
change. Palette changes during a reading session appear on the next launch.
Disabling the template stops future updates. The saved theme can be removed
in Readest.
