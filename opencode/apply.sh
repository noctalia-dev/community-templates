#!/usr/bin/env bash
# Noctalia post-hook for the OpenCode CLI TUI template.
#
# OpenCode discovers theme JSON files once at startup and caches the result.
# SIGUSR2 tells a running interactive TUI to rediscover themes and repaint so
# matugen.json updates live instead of on next launch.
#
# Skip background services ("serve" / "--service") and processes without a
# controlling terminal so only interactive TUI clients are signalled.
set -u

refreshed=0
while IFS= read -r pid; do
    [ -n "$pid" ] || continue
    args=$(tr '\0' ' ' <"/proc/$pid/cmdline" 2>/dev/null) || continue
    case " $args " in
        *" serve "*|*" --service "*) continue ;;
    esac
    tty=$(ps -o tty= -p "$pid" 2>/dev/null | tr -d '[:space:]')
    [ -n "$tty" ] && [ "$tty" != "?" ] || continue
    if kill -USR2 "$pid" 2>/dev/null; then
        refreshed=$((refreshed + 1))
    fi
done < <(pgrep -u "$(id -u)" -x opencode 2>/dev/null || true)

printf 'opencode: sent SIGUSR2 to %d TUI process(es)\n' "$refreshed" >&2
exit 0
