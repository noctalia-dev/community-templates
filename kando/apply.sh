#!/usr/bin/env bash
set -euo pipefail

flatpak_id="menu.kando.Kando"

reload_native() {
    # Ask a running Kando to re-read its menu theme. When Kando is not running the
    # freshly rendered theme is picked up on its next launch, so do nothing.
    pgrep -f 'kando\.js' >/dev/null 2>&1 || return 0
    kando --reload-menu-theme >/dev/null 2>&1 || true
}

reload_flatpak() {
    command -v flatpak >/dev/null 2>&1 || return 0
    flatpak ps --columns=application 2>/dev/null | grep -qx "$flatpak_id" || return 0
    flatpak run "$flatpak_id" --reload-menu-theme >/dev/null 2>&1 || true
}

case "${1:-}" in
    native)
        reload_native
        ;;
    flatpak)
        reload_flatpak
        ;;
    *)
        echo "Usage: $0 {native|flatpak}" >&2
        exit 2
        ;;
esac
