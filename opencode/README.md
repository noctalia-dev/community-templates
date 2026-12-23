# OpenCode

Generates an OpenCode CLI TUI theme from the Noctalia palette, including UI, syntax, Markdown and diff colors.

Install OpenCode and enable **Opencode** in **Noctalia Settings -> Templates**. The output is `$XDG_CONFIG_HOME/opencode/themes/matugen.json`. Select the custom **matugen** theme in OpenCode; this template does not change your selected theme.

## Live reload hook

`apply.sh` sends `SIGUSR2` to running interactive `opencode` TUI processes (skipping background `serve` / `--service` processes and headless PIDs) so open terminals pick up palette changes without restarting.

The generated file is replaced on palette updates, so back up any existing customizations there.
