# Emacs Airline

Themes the Emacs mode line with the Noctalia palette, using
[airline-themes](https://github.com/AnthonyDiGirolamo/airline-themes). It is a companion to Noctalia's built-in
**Emacs** template, which themes everything else.

![Emacs with the airline mode line, dark palette](screenshot.png)

![Emacs with the airline mode line, light palette](light-screenshot.png)

Normal, insert, visual, replace and Emacs state each get their own accent color. If you don't use Evil, you will only
see the first one.

## Requirements

- Emacs with the `airline-themes` package. Tested with Emacs 29.3, 30.2 and 31.2, and airline-themes 1.7.
- A font with Powerline symbols, such as a Nerd Font, for the arrows.

`airline-themes` is available from [MELPA](https://melpa.org). If you don't use MELPA yet, add this to your `init.el`
and restart Emacs or evaluate it:

```elisp
(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
```

Then install the package. Its dependency `powerline` is installed along with it.

```
M-x package-refresh-contents RET
M-x package-install RET airline-themes RET
```

With Doom Emacs, add `(package! airline-themes)` to `packages.el` and run `doom sync` instead. Doom has its own mode
line, which has to be disabled first. This setup is untested.

## Setup

1. Enable **Emacs** and **Emacs Airline** in **Noctalia Settings -> Templates**.
2. Load both themes from your `init.el`, so that they are also there after a restart:

```elisp
(add-to-list 'custom-theme-load-path (expand-file-name "themes" user-emacs-directory))
(dolist (theme '(noctalia airline-noctalia))
  (with-demoted-errors "%S" (load-theme theme t)))
```

`with-demoted-errors` keeps the rest of your `init.el` running when one of the files is missing, for example because you
disabled its template. The order of the two doesn't matter. To start right away, evaluate these lines or restart Emacs once. The airline theme
also works without the built-in template.

## Generated file

`themes/airline-noctalia-theme.el`, in the first of these directories that exists:

1. `$XDG_CONFIG_HOME/doom`
2. `$XDG_CONFIG_HOME/emacs`
3. `~/.emacs.d`

The file is overwritten on every palette update, so don't edit it.

## Updates

Once loaded, the theme watches the `themes` directory. When Noctalia writes new colors, every running Emacs reloads the
airline theme and Noctalia's Emacs theme by itself, as far as they are enabled. This works without an Emacs server.

It needs an Emacs with file notification support, which is the default on Linux
(`M-: (require 'filenotify) RET`, then `M-: file-notify--library RET` shows `inotify` or `gfilenotify`). Without it, the
new colors appear the next time Emacs starts.

The template doesn't install anything or touch your `init.el`. If `airline-themes` is missing, the theme shows a message
and does nothing, so your `init.el` still loads.

## Disabling

Disabling the template deletes the generated file. A running Emacs notices that, disables the theme and restores the
mode line from before the theme was loaded. You can then remove
`airline-noctalia` from your `init.el`. If you enable the template again later, load the theme again as described under Setup.
