# Tide Prompt

Theme the [Tide](https://github.com/IlanCosman/tide) Fish prompt with the active Noctalia palette.

## Requirements

- [Fish](https://fishshell.com/)
- [Tide](https://github.com/IlanCosman/tide) 6.x

Tested with Tide 6.2.1 and Fish 4.9.3.

## What is themed

The template maps Noctalia's Material palette tokens to Tide's prompt, directory, git, status, tool, and vi-mode color variables. It uses `.default` tokens, so it follows the active Noctalia theme mode in both dark and light variants.

## Generated config

Noctalia renders the palette into:

```text
$XDG_CONFIG_HOME/fish/conf.d/noctalia-tide.fish
```

The file sets exported global Tide color variables with `set -gx`, so Tide's background prompt renderer inherits the same colors as the interactive shell.

## Setup and updates

No manual setup is required beyond enabling the template in **Settings → Templates**; Fish automatically sources `conf.d` files.

Open a new Fish shell to apply new colors. To refresh an already-running shell after a theme change, run:

```fish
source ~/.config/fish/conf.d/noctalia-tide.fish
tide reload
```

Tide's layout and icons are left under the user's Tide configuration; only colors are managed by this template.
