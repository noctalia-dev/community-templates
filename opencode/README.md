# OpenCode

Generates OpenCode themes from the Noctalia palette, including UI, syntax, Markdown, and diff colors.

Install OpenCode and enable **Opencode** in **Noctalia Settings -> Templates**. This writes two files:

- `$XDG_CONFIG_HOME/opencode/themes/matugen.json` for the OpenCode CLI/TUI
- `$XDG_CONFIG_HOME/opencode/themes/matugen-desktop.json` for OpenCode Desktop (Rune 2.6+)

Select the **matugen** theme in OpenCode. In OpenCode Desktop, open **Settings -> Appearance -> Theme** after a palette change so Desktop picks up the updated file. This template does not change your selected theme.

The generated files are replaced on palette updates, so back up any existing customizations there. No hook or reload command is supplied.
