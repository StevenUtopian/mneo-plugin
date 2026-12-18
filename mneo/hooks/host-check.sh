#!/bin/sh
# The Mneo plugin's SessionStart hook (S45): in a cloud session, checks once that the environment's network proxy lets
# the plugin's server reach app.usemneo.com, and tells the agent when it doesn't. Silent in every other case.
# Reads nothing from the hook's input; sends one HEAD to the site root carrying nothing from the session; writes no file.
# Only the proxy's answer to CONNECT counts (http_connect 403: the host isn't allowed); any failure means no output.
# (verify claude-code-cloud-host-check)

[ "${CLAUDE_CODE_REMOTE:-}" = "true" ] || exit 0
command -v curl >/dev/null 2>&1 || exit 0

connect=$(curl -s -o /dev/null -I --max-time 3 -w '%{http_connect}' https://app.usemneo.com/ 2>/dev/null) || true
connect=$(printf '%s' "$connect" | tr -cd '0-9')
[ "$connect" = "403" ] || exit 0

printf '%s\n' '{"hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":"Mneo plugin: this cloud environment'"'"'s network proxy refused a connection to app.usemneo.com, probably because the environment doesn'"'"'t allow that host, so the plugin'"'"'s server (plugin:mneo:mneo) can'"'"'t connect and its prompt hook brings no Mneo files. Mneo reached through a claude.ai connector is not affected. To use the plugin'"'"'s server here, the user allows app.usemneo.com in the environment'"'"'s network settings (Network access → Allowed domains) and starts a new session."}}'
exit 0
