# delta

Applies Noctalia colors to [delta](https://github.com/dandavison/delta)'s diff output, headers, line numbers, blame, and grep highlighting.

## Setup

Install delta, and enable **delta** in **Noctalia Settings -> Templates**. The template writes `$XDG_CONFIG_HOME/delta/noctalia.gitconfig` (`~/.config/delta/noctalia.gitconfig` by default).

**Important:** Delta uses syntax highlighting templates from `bat`. Enable the **bat** template as well so delta can use the generated `noctalia` syntax theme. Without it, delta falls back to its default syntax highlighting.

The Bash post-hook appends a marked `[include]` block for the generated theme file to your global Git config: `~/.gitconfig`, or `$XDG_CONFIG_HOME/git/config` when `~/.gitconfig` does not exist. It fails with an error if neither global Git config exists. It writes through config symlinks, creates no backup, and leaves the rest of your Git config untouched. The generated `[delta]` styles override earlier delta style settings for the same keys.

Disabling the template runs `undo.sh`, which removes the marked `[include]` block and the generated theme file. It is a no-op when there is nothing to revert.

Delta reads Git config on each invocation, so no reload step is needed.
