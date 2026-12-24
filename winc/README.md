# Winc

Generates two themes for [Winc](https://github.com/DEEIX-AI/Winc), covering the interface, editor,
syntax, Git and diff colors, and the built-in terminal:

- `Noctalia Dark`
- `Noctalia Light`

## Setup

1. Enable **Winc** in **Noctalia Settings -> Templates**.
2. In Winc's settings, choose **Noctalia Dark** under **Dark Theme** and **Noctalia Light** under
   **Light Theme**.
3. Set **Color Mode** to **Auto** to follow the system, or choose a fixed mode.

Winc watches its themes directory, so palette changes apply to open windows without a restart.

## Output paths

- `$XDG_CONFIG_HOME/winc/themes/noctalia-dark.json`
- `$XDG_CONFIG_HOME/winc/themes/noctalia-light.json`

Both files are overwritten on every palette change. No hooks run, and Winc's own settings are left
untouched.

## Notes

- Winc always draws white text on filled buttons and checkboxes, so their background is a darker
  tone of the primary color.
- Syntax, Git and warning colors in the light theme are darkened to stay readable on light surfaces.
