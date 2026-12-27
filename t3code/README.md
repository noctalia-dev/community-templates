# T3 Code

Generates a **Noctalia** environment theme for [T3 Code](https://github.com/pingdotgg/t3code) with both dark and light palettes, covering the interface surfaces, text, accents, status colors, search highlights, sidebar, terminal and scrollbars.

Tested with T3 Code 0.1.16 and Noctalia 5.8.0 on Linux.

## Screenshots

Both screenshots use Noctalia's built-in **Noctalia** color palette:

![T3 Code with the Noctalia dark palette](screenshot-dark.png)

![T3 Code with the Noctalia light palette](screenshot-light.png)

## Setup

1. Enable **T3 Code** under **Noctalia Settings → Templates**.
2. In T3 Code, open **Settings → Appearance** and select **Noctalia**. Keep **Use for both light and dark** (or select the Noctalia light/dark variant for each mode) so T3 Code follows the palette in both modes.
3. Apply or change your Noctalia theme. T3 Code watches its themes directory and picks up changes without a restart.

No hooks run, and the template does not edit T3 Code's settings or select the theme for you.

## Output path

`~/.t3/userdata/themes/noctalia.json` (the default T3 Code themes directory). T3 Code reads this directory as its published environment themes; the filename sets the theme id (`noctalia`) and the file's `name` field sets the label shown in Settings. If T3 Code's data directory was relocated with `T3CODE_HOME`, use a user template with the matching output path instead.

Noctalia replaces the generated file whenever the palette changes. Back up any hand-written file at that path before enabling the template. T3 Code's environment theme files support color roles only; syntax highlighting keeps T3 Code's built-in syntax colors. If T3 Code was already running when the file was first created, it should appear automatically in Appearance settings; restart T3 Code if it does not.
