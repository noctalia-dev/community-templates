#!/usr/bin/env bash
# Signal interactive Fish shells after Noctalia rewrites noctalia-tide.fish.
set -euo pipefail

output="${XDG_CONFIG_HOME:-$HOME/.config}/fish/conf.d/noctalia-tide.fish"
if [[ ! -f $output ]]; then
  echo "Error: generated Tide colors not found at $output" >&2
  exit 1
fi

if ! command -v pgrep >/dev/null 2>&1; then
  echo "Error: pgrep (procps) is required to refresh running Fish shells" >&2
  exit 1
fi

while IFS= read -r pid; do
  [[ -c "/proc/$pid/fd/0" ]] 2>/dev/null || continue
  cmdline="$(tr '\0' ' ' < "/proc/$pid/cmdline" 2>/dev/null)" || continue
  [[ $cmdline == *" -c "* ]] && continue
  kill -s URG "$pid" 2>/dev/null || true
done < <(pgrep -u "$(id -u)" -x fish 2>/dev/null || true)
