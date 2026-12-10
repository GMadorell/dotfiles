#!/usr/bin/env bash
set -euo pipefail

herdr="$1"
jq="$2"
pane_id="$3"
if [[ -n "${4:-}" ]]; then
  export HERDR_SOCKET_PATH="$4"
fi
wezterm_socket="${5:-}"
wezterm_pane="${6:-}"

if [[ "${wezterm_socket##*/}" =~ ^gui-sock-[0-9]+$ && "$wezterm_pane" =~ ^[0-9]+$ ]]; then
  gui_pid="${wezterm_socket##*-}"
  queue="$HOME/.local/state/herdr-wezterm"
  umask 077
  mkdir -p "$queue"
  request=$(mktemp "$queue/.focus.XXXXXX")
  trap 'rm -f "$request"' EXIT
  "$jq" -n --argjson pane_id "$wezterm_pane" '{pane_id: $pane_id, time: now}' >"$request"
  mv -f "$request" "$queue/$gui_pid.json"
fi
/usr/bin/osascript -l JavaScript "$HOME/bin/herdr-activate-wezterm.js" "${gui_pid:-}"

# A server can outlive the CLI installed at its original executable path.
server_status=$("$herdr" status server 2>/dev/null || true)
if [[ "$server_status" == *"private_protocol_compatible: no"* ]]; then
  version=$(sed -n 's/^version: //p' <<<"$server_status")
  if [[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ && -x "$herdr.$version" ]]; then
    herdr="$herdr.$version"
  fi
fi

before=$("$herdr" pane layout --pane "$pane_id")
was_zoomed=$("$jq" -r '.result.layout.zoomed' <<<"$before")
prev_focused=$("$jq" -r '.result.layout.focused_pane_id' <<<"$before")

"$herdr" agent focus "$pane_id" >/dev/null

if [[ "$was_zoomed" == "true" && "$prev_focused" != "$pane_id" ]]; then
  "$herdr" pane zoom --pane "$pane_id" --off >/dev/null
fi
