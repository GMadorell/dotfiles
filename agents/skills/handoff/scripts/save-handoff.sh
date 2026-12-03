#!/bin/sh
set -eu

umask 077
temp_root=$(cd "${TMPDIR:-/tmp}" && pwd -P)
handoff_dir=$(mktemp -d "$temp_root/agent-handoff.XXXXXX")
handoff_file=$handoff_dir/session-handoff.md

cat > "$handoff_file"
if [ ! -s "$handoff_file" ]; then
    rm "$handoff_file"
    rmdir "$handoff_dir"
    printf '%s\n' 'Handoff Markdown is empty.' >&2
    exit 1
fi

printf '%s\n' "$handoff_file"
if ! command -v pbcopy >/dev/null 2>&1 || ! printf '%s' "$handoff_file" | pbcopy; then
    printf '%s\n' 'Could not copy the handoff path. Copy the printed path manually.' >&2
    exit 2
fi
