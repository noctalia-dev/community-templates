# Tide Prompt

Theme the [Tide](https://github.com/IlanCosman/tide) Fish prompt with the active Noctalia palette.

> **AI disclosure:** This template was created entirely by AI and verified working on the author's computer.

## Screenshots

### Dark mode

![Tide prompt with the dark Noctalia theme](https://github.com/user-attachments/assets/1a790158-2e17-49ea-bd12-f6b7e18f6666)

### Light mode

![Tide prompt with the light Noctalia theme](https://github.com/user-attachments/assets/c90e9e92-d8ed-4411-b22e-7212c0ac7403)

## Requirements

- [Fish](https://fishshell.com/)
- [Tide](https://github.com/IlanCosman/tide) 6.x

Tested with Tide 6.2.1 and Fish 4.9.3.

## What is themed

The template maps Noctalia's Material palette tokens to Tide's prompt, directory, git, status, command duration, context, jobs, time, private mode, direnv, tool/language, and vi-mode color variables. It uses `.default` tokens, so it follows the active Noctalia theme mode in both dark and light variants.

Tide's layout and icons are left under the user's Tide configuration; only colors are managed by this template.

## Generated config

Noctalia renders the palette into:

```text
$XDG_CONFIG_HOME/fish/conf.d/noctalia-tide.fish
```

The file sets exported global Tide color variables with `set -gx`, so Tide's background prompt renderer inherits the same colors as the interactive shell. It also defines a Fish signal handler used to refresh existing interactive shells when the palette changes.

## Setup and updates

No manual setup is required beyond enabling the template in **Settings → Templates**; Fish automatically sources `conf.d` files.

When the palette changes, Noctalia renders `noctalia-tide.fish` and runs `apply.sh` asynchronously (`hook_async` uses Noctalia's default `true` behavior). `apply.sh` verifies the generated file exists, then sends `SIGURG` to the current user's interactive Fish processes, skipping non-terminal processes and `fish -c` invocations. The generated handler re-sources the new colors from `$__fish_config_dir/conf.d/noctalia-tide.fish`, runs `tide reload`, and repaints the prompt. Shells started before the template was enabled must be restarted once so they load the handler (or source the file manually). Shells without the handler ignore `SIGURG`.

The template has no configuration-editing hooks and needs no undo hook. It only writes the generated `noctalia-tide.fish` file shown above; existing contents at that output path are overwritten when the template renders. `apply.sh` only signals running Fish processes, writes no files, requires `pgrep` (procps), and does not modify Fish, Tide, or other application configuration files.

To refresh an already-running shell manually after a theme change, run:

```fish
source ~/.config/fish/conf.d/noctalia-tide.fish
tide reload
```
