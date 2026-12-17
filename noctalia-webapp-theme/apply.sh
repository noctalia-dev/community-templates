#!/usr/bin/env bash
# Noctalia Web App Theme — template post-hook and host registration helper.
#
# Usage:
#   apply.sh notify
#       Signal every running native-messaging host (SIGUSR1) so the extension
#       repaints immediately. Called by the Noctalia template post_hook on
#       every palette/mode change.
#
#   apply.sh install <extension-id> [firefox-addon-id]
#       Register the native-messaging manifest in every Chromium-family browser
#       profile directory that exists on this machine plus Firefox/Zen's
#       ~/.mozilla/native-messaging-hosts directory, make the host script
#       executable, and notify running hosts. The Chromium ID is the 32-char
#       id assigned by the browser (chrome://extensions) — or the pinned ID of
#       the extension fork. The Firefox add-on ID defaults to the one in the
#       Zen XPI (noctalia-webapp-theme@noctalia.local).
#
#   apply.sh uninstall
#       Remove the per-user native-messaging manifests written by install.

set -euo pipefail
HOST_NAME="com.noctalia.webapp_theme"
RUNDIR="${XDG_RUNTIME_DIR:-/tmp}/noctalia-webapp-theme"
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
HOST_SCRIPT="$SCRIPT_DIR/native-host/noctalia-webapp-theme-host"
HOST_TEMPLATE="$SCRIPT_DIR/native-host/com.noctalia.webapp_theme.json.template"
FIREFOX_HOST_TEMPLATE="$SCRIPT_DIR/native-host/com.noctalia.webapp_theme.firefox.json.template"
FIREFOX_HOST_DIR="$HOME/.mozilla/native-messaging-hosts"
FIREFOX_ID_DEFAULT="noctalia-webapp-theme@noctalia.local"

# Chromium-family profile roots that support per-user native-messaging hosts.
PROFILE_DIRS=(
  "$HOME/.config/chromium"
  "$HOME/.config/google-chrome"
  "$HOME/.config/google-chrome-beta"
  "$HOME/.config/google-chrome-unstable"
  "$HOME/.config/BraveSoftware/Brave-Browser"
  "$HOME/.config/BraveSoftware/Brave-Browser-Beta"
  "$HOME/.config/BraveSoftware/Brave-Browser-Nightly"
  "$HOME/.config/BraveSoftware/Brave-Origin"
  "$HOME/.config/BraveSoftware/Brave-Origin-Beta"
  "$HOME/.config/BraveSoftware/Brave-Origin-Nightly"
  "$HOME/.config/microsoft-edge"
  "$HOME/.config/microsoft-edge-dev"
  "$HOME/.config/net.imput.helium"
)

notify_hosts() {
  [[ -d $RUNDIR ]] || return 0
  local pidfile pid
  for pidfile in "$RUNDIR"/*.pid; do
    [[ -f $pidfile ]] || continue
    pid=$(<"$pidfile") || continue
    if ! kill -USR1 "$pid" 2>/dev/null; then
      rm -f "$pidfile"
    fi
  done
  return 0
}

json_escape() {
  local s="$1"
  s="${s//\\/\\\\}"
  s="${s//\"/\\\"}"
  printf '%s' "$s"
}

install_manifests() {
  local ext_id="${1:-}" gecko_id="${2:-$FIREFOX_ID_DEFAULT}"
  if [[ ! $ext_id =~ ^[a-p]{32}$ ]]; then
    echo "Usage: $0 install <32-character-extension-id> [firefox-addon-id]" >&2
    echo "Find the Chromium ID on chrome://extensions after loading the extension." >&2
    exit 2
  fi
  if [[ -z $gecko_id || $gecko_id == *'"'* || $gecko_id == *\\* ]]; then
    echo "Error: invalid Firefox add-on id: $gecko_id" >&2
    exit 2
  fi
  [[ -f $HOST_TEMPLATE && -f $FIREFOX_HOST_TEMPLATE && -f $HOST_SCRIPT ]] || {
    echo "Error: native-host files not found next to $0" >&2
    exit 1
  }
  chmod +x "$HOST_SCRIPT"
  chmod +x "$0"

  local manifest firefox_manifest escaped_host dir count=0 firefox_count=0
  escaped_host=$(json_escape "$HOST_SCRIPT")
  manifest=$(<"$HOST_TEMPLATE")
  manifest="${manifest//__HOST_PATH__/$escaped_host}"
  manifest="${manifest//__EXTENSION_ID__/$ext_id}"
  firefox_manifest=$(<"$FIREFOX_HOST_TEMPLATE")
  firefox_manifest="${firefox_manifest//__HOST_PATH__/$escaped_host}"
  firefox_manifest="${firefox_manifest//__EXTENSION_ID__/$gecko_id}"

  for dir in "${PROFILE_DIRS[@]}"; do
    # Only touch browsers that actually exist (have a profile root), so we
    # don't litter NativeMessagingHosts directories for unused browsers.
    [[ -d $dir ]] || continue
    mkdir -p "$dir/NativeMessagingHosts"
    printf '%s\n' "$manifest" >"$dir/NativeMessagingHosts/$HOST_NAME.json"
    count=$((count + 1))
  done

  # Firefox/Zen reads per-user native-messaging hosts from a single location.
  if [[ -d $FIREFOX_HOST_DIR || -d $HOME/.mozilla ]]; then
    mkdir -p "$FIREFOX_HOST_DIR"
    printf '%s\n' "$firefox_manifest" >"$FIREFOX_HOST_DIR/$HOST_NAME.json"
    firefox_count=1
  fi

  echo "Registered $HOST_NAME in $count Chromium-family profile(s) and $firefox_count Firefox/Zen profile(s)."
  notify_hosts
}

uninstall_manifests() {
  local dir count=0 firefox_count=0
  for dir in "${PROFILE_DIRS[@]}"; do
    if [[ -f $dir/NativeMessagingHosts/$HOST_NAME.json ]]; then
      rm -f "$dir/NativeMessagingHosts/$HOST_NAME.json"
      count=$((count + 1))
    fi
  done
  if [[ -f $FIREFOX_HOST_DIR/$HOST_NAME.json ]]; then
    rm -f "$FIREFOX_HOST_DIR/$HOST_NAME.json"
    firefox_count=1
  fi
  echo "Removed $HOST_NAME manifest(s) from $count Chromium-family profile(s) and $firefox_count Firefox/Zen profile(s)."
}

case "${1:-notify}" in
notify | update)
  notify_hosts
  ;;
install)
  install_manifests "${2:-}"
  ;;
uninstall)
  uninstall_manifests
  ;;
-h | --help)
  sed -n '2,25p' "$0"
  ;;
*)
  echo "Unknown command: $1" >&2
  exit 2
  ;;
esac
