#!/bin/sh
# The Mneo plugin's Stop hook (B0.4): asks for the session note once, at the first stop of a session.
# Off unless the plugin option session_note is on or MNEO_SESSION_NOTE=1 is set.
# Reads only session_id and stop_hook_active from the hook's input; never the transcript or any message text.
# Writes only an empty marker file named after the session id. Any failure means no block.

case "${CLAUDE_PLUGIN_OPTION_SESSION_NOTE:-}:${MNEO_SESSION_NOTE:-}" in
  true:* | 1:* | *:1) ;;
  *) exit 0 ;;
esac

input=$(cat) || exit 0

# A Stop hook that already blocked once in this stop: never block again.
if printf '%s\n' "$input" | grep -q '"stop_hook_active"[[:space:]]*:[[:space:]]*true'; then
  exit 0
fi

id=$(printf '%s\n' "$input" | sed -n 's/.*"session_id"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1 | tr -cd 'A-Za-z0-9_-')
[ -n "$id" ] || exit 0

dir="${TMPDIR:-/tmp}/mneo-session-note"
mkdir -p "$dir" 2>/dev/null || exit 0
# noclobber: creating the marker fails if it exists (asked already) or can't be written (no block).
(set -C; : > "$dir/$id") 2>/dev/null || exit 0

printf '%s\n' '{"decision":"block","reason":"Before you stop: write this session'"'"'s session note (Lessons, Surprises, Where it should go) where the project'"'"'s instructions say session notes go; one line if the session taught nothing. Then stop."}'
