# neovim-noctalia

Themes Neovim with [noctalia.nvim](https://github.com/hosaka/noctalia.nvim), a colorscheme that follows [Noctalia](https://github.com/noctalia-dev/noctalia): Neovim switches between palettes and dark/light modes along with Noctalia, live.

It is built on [tokyonight.nvim](https://github.com/folke/tokyonight.nvim) highlight groups, so it covers the same editor UI, Treesitter, LSP and plugin integrations (mini.nvim, blink.cmp, snacks, telescope, dap, render-markdown and many more). With Noctalia **Tokyo-Night** palette you get tokyonight.nvim night and day styles. Any other palette, including ones generated from a wallpaper, keeps tokyonight structure in that palette colors.

<table width="100%">
  <tr>
    <th>Noctalia (dark)</th>
    <th>Noctalia (light)</th>
  </tr>
  <tr>
    <td width="50%"><img alt="noctalia-dark" src="https://github.com/user-attachments/assets/a87d4f41-df42-417f-a5a4-793d881a3c24" /></td>
    <td width="50%"><img alt="noctalia-light" src="https://github.com/user-attachments/assets/cbf72228-f7b0-4c5c-bd43-42f7cd9b5351" /></td>
  </tr>
  <tr>
    <th>Tokyo-Night (dark)</th>
    <th>Tokyo-Night (light)</th>
  </tr>
  <tr>
    <td width="50%"><img alt="tokyo-night-dark" src="https://github.com/user-attachments/assets/1c0580c0-1610-4c2b-bcbb-60ed971c98a6" /></td>
    <td width="50%"><img alt="tokyo-night-light" src="https://github.com/user-attachments/assets/27ef1ced-bc9c-438d-bb77-2a5af70286cf" /></td>
  </tr>
</table>

<details>
<summary>More Noctalia palettes</summary>

<table width="100%">
  <tr>
    <th>Catppuccin (dark)</th>
    <th>Catppuccin (light)</th>
  </tr>
  <tr>
    <td width="50%"><img alt="catppuccin-dark" src="https://github.com/user-attachments/assets/4466db7f-f1b8-4d9b-a8f2-8d03ecec4ee5" /></td>
    <td width="50%"><img alt="catppuccin-light" src="https://github.com/user-attachments/assets/3a22c395-af57-4b0d-8641-827b023e2090" /></td>
  </tr>
  <tr>
    <th>Gruvbox (dark)</th>
    <th>Gruvbox (light)</th>
  </tr>
  <tr>
    <td width="50%"><img alt="gruvbox-dark" src="https://github.com/user-attachments/assets/05ce229b-a5a2-4cb4-834b-ac17850bb4e6" /></td>
    <td width="50%"><img alt="gruvbox-light" src="https://github.com/user-attachments/assets/ed3c5368-54f8-4ec9-ad48-624c7a345c83" /></td>
  </tr>
  <tr>
    <th>Kanagawa (dark)</th>
    <th>Kanagawa (light)</th>
  </tr>
  <tr>
    <td width="50%"><img alt="kanagawa-dark" src="https://github.com/user-attachments/assets/8982435c-36e5-47c4-af53-f0f6e79e2260" /></td>
    <td width="50%"><img alt="kanagawa-light" src="https://github.com/user-attachments/assets/e3bb3f68-498a-46cd-bb93-61b579cffb41" /></td>
  </tr>
  <tr>
    <th>Nord (dark)</th>
    <th>Nord (light)</th>
  </tr>
  <tr>
    <td width="50%"><img alt="nord-dark" src="https://github.com/user-attachments/assets/0a932b97-14ae-4fda-8bc2-6a8cd0594697" /></td>
    <td width="50%"><img alt="nord-light" src="https://github.com/user-attachments/assets/e70636b6-a9e1-4c67-8ca6-cbf2ee4efbc0" /></td>
  </tr>
</table>

</details>

## Prerequisites

- Neovim 0.10 or newer
- The [noctalia.nvim](https://github.com/hosaka/noctalia.nvim) plugin: this template only renders the palette, the plugin turns it into a colorscheme
- `pkill` (procps), for live reload

## Setup

1. Install the plugin and load the colorscheme, as early as possible in your config.

   With `vim.pack`:

   ```lua
   vim.pack.add({ "https://github.com/hosaka/noctalia.nvim" })
   require("noctalia").setup({}) -- optional, see the plugin Configuration
   vim.cmd.colorscheme("noctalia")
   ```

   With lazy.nvim, in `lua/plugins/noctalia.lua`:

   ```lua
   return {
   	"hosaka/noctalia.nvim",
   	lazy = false,
   	priority = 1000,
   	opts = {},
   	config = function(_, opts)
   		require("noctalia").setup(opts)
   		vim.cmd.colorscheme("noctalia")
   	end,
   }
   ```

2. Enable **neovim-noctalia** in Noctalia **Settings -> Templates -> Community Templates**. Noctalia renders the palette and signals Neovim, which switches over. From then on, every palette or mode change in Noctalia reaches all running Neovim sessions.

3. Check the setup with `:checkhealth noctalia`.

Options are described in the plugin [Configuration](https://github.com/hosaka/noctalia.nvim#configuration).

Don't enable the `lazyvim` community template alongside `noctalia.nvim`: it writes its own `colors/noctalia.lua` into your config, which shadows this plugin. The `neovim` community template (using `RRethy/base16-nvim`) would also fight over the same highlights.

## Output

`$XDG_STATE_HOME/nvim/noctalia/palette.lua`: a Lua table with every Noctalia color token for both modes, plus the current mode.

With `NVIM_APPNAME` set, Neovim state directory differs: point the plugin at this file with `require("noctalia").setup({ palette_path = vim.fn.expand("~/.local/state/nvim/noctalia/palette.lua") })`.

## How changes take effect

After each render, the hook runs `pkill -SIGUSR1 -x nvim || true`. noctalia.nvim reloads the palette on SIGUSR1 in every Neovim session where it is the active colorscheme, and sets `'background'` to match Noctalia mode. Sessions with another colorscheme ignore the signal.

The hook edits no files and installs nothing. Disabling the template leaves the last palette in place.

## Wallpaper palettes

Syntax colors come mostly from the palette's 16 ANSI colors. For palettes generated from a wallpaper, Noctalia default `terminal_colors = "palette"` takes those from the wallpapers accents, so "red" or "green" may not be red or green. Set this in your Noctalia config for recognisable hues:

```toml
[theme]
terminal_colors = "standard"
```
