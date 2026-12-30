# Pi Agent

Generates a **noctalia** theme for Pi Agent's interactive UI, Markdown, syntax highlighting and tool output.

Enable **Pi Agent** in **Noctalia Settings -> Templates**. The theme is written to `themes/noctalia.json` under `PI_CODING_AGENT_DIR` (default: `~/.pi/agent`). A custom directory must be an absolute path. Set `PI_CODING_AGENT_DIR` to a value such as `"$HOME/.config/pi"` and pass the same resolved path to both Noctalia and Pi. The template also expands a literal `~/` prefix, but rejects other relative paths.

The Bash post-hook selects the theme in `settings.json` in the same directory, creating the directory and a minimal settings file if absent. For an existing file it uses `grep` and `sed` to replace a string-valued `theme` entry or insert one after the first line's opening brace. Keep settings in a conventional JSON-object layout: this is a text edit, not a JSON-aware merge.

Back up existing settings and theme customizations first; no backup is made. Changed settings are written through existing symlinks. The hook uses standard shell utilities and does not invoke Pi Agent or send a reload command.
