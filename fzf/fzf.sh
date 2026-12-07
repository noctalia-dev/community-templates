fzf_theme_opts="\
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
fzf_base=""
fzf_nl='
'
if [ -n "${FZF_DEFAULT_OPTS:-}" ]; then
    while IFS= read -r fzf_line; do
        case "$fzf_line" in
            --color=*|'') ;;
            *) fzf_base="${fzf_base:+$fzf_base$fzf_nl}$fzf_line" ;;
        esac
    done <<__FZF_OPTS_EOF__
$FZF_DEFAULT_OPTS
__FZF_OPTS_EOF__
fi

if [ -n "$fzf_base" ]; then
    export FZF_DEFAULT_OPTS="$fzf_base
$fzf_theme_opts"
else
    export FZF_DEFAULT_OPTS="$fzf_theme_opts"
fi
