#!/usr/bin/env bash
set -euo pipefail

# Remove the rendered theme. A running Emacs notices that, disables the theme
# and restores its old mode line.
script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
theme_file="$(bash "$script_dir/output-path.sh" 2>/dev/null || true)"
[[ -z "$theme_file" ]] || rm -f -- "$theme_file"
