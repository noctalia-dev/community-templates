set -l fzf_theme_opts "\
--color=bg+:{{colors.surface_variant.default.hex}}
--color=bg:{{colors.surface.default.hex}}
--color=spinner:{{colors.terminal_cursor.default.hex}}
--color=hl:{{colors.error.default.hex}}
--color=fg:{{colors.terminal_foreground.default.hex}}
--color=header:{{colors.error.default.hex}}
--color=info:{{colors.primary.default.hex}}
--color=pointer:{{colors.terminal_cursor.default.hex}}
--color=marker:{{colors.on_surface_variant.default.hex}}
--color=fg+:{{colors.on_surface.default.hex}}
--color=prompt:{{colors.primary.default.hex}}
--color=hl+:{{colors.error.default.hex}}
--color=selected-bg:{{colors.terminal_normal_black.default.hex}}
--color=border:{{colors.terminal_selection_bg.default.hex}}
--color=label:{{colors.on_surface.default.hex}}"

# Drop previous --color=* options, keep other user options, then
# append the current palette. This keeps FZF_DEFAULT_OPTS bounded when the
# file is sourced again or inherited from a long-lived shell.
set -l nl '
'
set -l fzf_base
if set -q FZF_DEFAULT_OPTS[1]
    set -l current (string join $nl -- $FZF_DEFAULT_OPTS | string collect -N)
    set fzf_base (string split $nl -- $current | string match -v -- '--color=*' | string match -v -r -- '^$')
end

if test (count $fzf_base) -gt 0
    set -l base (string join $nl -- $fzf_base | string collect -N)
    set -gx FZF_DEFAULT_OPTS "$base$nl$fzf_theme_opts"
else
    set -gx FZF_DEFAULT_OPTS "$fzf_theme_opts"
end
