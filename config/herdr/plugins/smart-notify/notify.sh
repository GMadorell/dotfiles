#!/usr/bin/env bash
# Herdr hook: pane.agent_status_changed.
set -euo pipefail

herdr="${HERDR_BIN_PATH:-$(command -v herdr)}"
jq_bin="$(command -v jq)"
state_dir="${HERDR_PLUGIN_STATE_DIR:-${TMPDIR:-/tmp}}"
plugin_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

status=$("$jq_bin" -r '.data.agent_status // empty' <<<"$HERDR_PLUGIN_EVENT_JSON")
pane_id=$("$jq_bin" -r '.data.pane_id // empty' <<<"$HERDR_PLUGIN_EVENT_JSON")

# pane_id lands in a shell command line (-execute) and an AppleScript string.
# Herdr mints ids like "w8:pR"; reject anything else.
[[ "$pane_id" =~ ^[A-Za-z0-9:_-]+$ ]] || exit 0

case "$status" in
  blocked) title="Agent needs input"; icon="$plugin_dir/icons/blocked.png" ;;
  done)    title="Agent finished"; icon="$plugin_dir/icons/done.png" ;;
  *)       exit 0 ;;
esac
title="$title — $pane_id"

socket="${HERDR_SOCKET_PATH:-}"
wezterm_socket="${WEZTERM_UNIX_SOCKET:-}"
wezterm_pane="${WEZTERM_PANE:-}"

# -execute runs under a shell with launchd's minimal PATH: absolute, %q-quoted.
execute=$(printf '%q %q %q %q %q %q %q' \
  "$plugin_dir/focus-pane.sh" "$herdr" "$jq_bin" "$pane_id" \
  "$socket" "$wezterm_socket" "$wezterm_pane")
session_key=$(printf '%s' "$socket" | cksum | cut -d ' ' -f 1)

# No -sound: herdr's ui.sound already plays the cue.
notify() {
  local -a args=(
    -title "$title"
    -message "Open agent in WezTerm"
    -group "herdr-$session_key-$pane_id"
    -execute "$execute"
  )
  [[ -f "$icon" ]] && args+=(-contentImage "$icon")
  terminal-notifier "${args[@]}" >/dev/null
}

lsregister=/System/Library/Frameworks/CoreServices.framework/Versions/A/Frameworks/LaunchServices.framework/Versions/A/Support/lsregister

# macOS keys notification auth on bundle id + code identity. Two ways it breaks,
# both silent (no prompt, no error):
#   1. Bad ad-hoc signature in the bottle -> UNUserNotificationCenter denies.
#   2. `brew upgrade` moves the app to a new Cellar path; the old one stays
#      registered and usernoted honors that ghost, refusing the live binary.
# Runs after a failed send except when the notifier rejected its arguments.
repair() {
  local tn_bin tn_app path
  tn_bin="$(command -v terminal-notifier)" || return 0
  # brew's bin/terminal-notifier is a wrapper exec'ing into the .app.
  tn_app="$(grep -m1 -oE '/[^"[:space:]]*terminal-notifier\.app' "$tn_bin" 2>/dev/null || true)"
  [[ -n "$tn_app" && -d "$tn_app" ]] || return 0

  if ! codesign --verify --deep "$tn_app" >/dev/null 2>&1; then
    codesign --force --deep --sign - "$tn_app" >/dev/null 2>&1 || true
  fi

  # Drop ghosts, re-register the live bundle.
  while read -r path; do
    [[ -d "$path" ]] || "$lsregister" -u "$path" >/dev/null 2>&1 || true
  done < <("$lsregister" -dump 2>/dev/null |
    sed -n 's|^path: *\(/.*terminal-notifier\.app\).*|\1|p')
  "$lsregister" -f "$tn_app" >/dev/null 2>&1 || true

  # usernoted caches the auth record; launchd respawns it.
  killall usernoted >/dev/null 2>&1 || true
  sleep 1
}

if err=$(notify 2>&1); then
  exit 0
else
  notify_status=$?
fi
if [[ "$notify_status" -ne 2 ]]; then
  repair
  if err=$(notify 2>&1); then
    exit 0
  fi
fi

# AppleScript notifications carry no click action.
osascript -e "display notification \"$pane_id\" with title \"$title\"" \
  >/dev/null 2>&1 || true
# Truncate: keep only the latest failure.
printf '%s %s\n' "$(date -Iseconds)" "$err" >"$state_dir/last-error"
