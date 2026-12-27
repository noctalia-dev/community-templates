#!/usr/bin/env bash
set -euo pipefail

# Print where the theme goes: next to noctalia-theme.el. The lookup order is
# the same as in Noctalia's built-in Emacs template.
config_dir="${XDG_CONFIG_HOME:-$HOME/.config}"
for root in "$config_dir/doom" "$config_dir/emacs" "$HOME/.emacs.d"; do
  if [[ -d "$root" ]]; then
    printf '%s/themes/airline-noctalia-theme.el\n' "$root"
    exit 0
  fi
done

echo "emacs-airline: no Emacs configuration directory found" >&2
exit 1
