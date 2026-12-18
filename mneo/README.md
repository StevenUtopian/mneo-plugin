# Mneo plugin for Claude Code

[Mneo](https://usemneo.com) is a versioned context store for agents. This plugin:

- **connects Mneo**: the MCP server `mneo` at `https://app.usemneo.com/mcp`. In a session it is named `plugin:mneo:mneo`.
- **on every prompt** (`UserPromptSubmit`), calls that server's `context` tool on every vault you gave the connection and hands the agent the files the prompt may bear on: about 8 short peek lines and a few paths. The prompt goes only to the plugin's own server; Mneo reads it in memory and drops it (never stored, logged or echoed).
- **in a cloud session, checks it can reach Mneo** at the start (`SessionStart`) and tells the agent when the environment's network doesn't allow `app.usemneo.com`; silent otherwise.
- **can ask for a session note** at the end of a session (`Stop`), **off by default**.

## Install

In a terminal:

```sh
claude plugin marketplace add StevenUtopian/mneo-plugin
claude plugin install mneo@mneo
```

Then in Claude Code:

`/mcp` → `plugin:mneo:mneo` → **Authenticate**, sign in to Mneo and choose the vaults it may use. The prompt hook looks in each of those vaults and takes their best files in turn.

If you connected Mneo before with `claude mcp add … mneo …`, the plugin replaces that connection: remove the old one with `claude mcp remove mneo` (the consent page may also offer to replace it: leave that ticked). Two connections would give the agent every Mneo tool twice.

**Claude Code on the web and the app:** enable the plugin at claude.ai/customize/plugins (verify claude-code-plugin-cloud), and see [Cloud sessions](#cloud-sessions).

## Options

| Option | Type | Default | What it does |
|---|---|---|---|
| `session_note` (Session note) | boolean | `false` | Ask for a session note at the first stop of each session. |

The session note can also be turned on for one shell with `MNEO_SESSION_NOTE=1`. There is no vault option: Claude Code fills only the prompt into a hook that calls an MCP tool, so the hook passes no `path` and Mneo looks in every vault of the connection.

## The session note (Stop hook)

When on, the hook blocks the **first stop** of each session once and asks the agent to write a session note (Lessons, Surprises, Where it should go) where the project's instructions say session notes go, or one line if the session taught nothing. The first stop is the end of the first turn: right for sessions whose first turn is the work (a kick-off prompt), early for a chat that starts with a question.

It reads only the session id and `stop_hook_active` from the hook's input, never the transcript or any message, and writes only an empty marker file named after the session id under `$TMPDIR/mneo-session-note/`. If the marker can't be written it doesn't ask. Needs a POSIX `sh` (not Windows `cmd`).

## Cloud sessions

In Claude Code on the web and in the app, a session runs in a cloud environment whose network proxy reaches only the hosts the environment allows. The plugin's server needs `app.usemneo.com`: allow it in the environment's network settings (Network access → Allowed domains), then start a new session. Allowed domains are set per environment, so do this in each environment you use the plugin in. Mneo reached through a claude.ai connector doesn't need it.

At the start of a new or resumed cloud session (`SessionStart`, matcher `startup|resume`; only where `CLAUDE_CODE_REMOTE=true`), the plugin sends one HEAD request to `https://app.usemneo.com/`. Only when the proxy refuses the connection (`CONNECT` 403) does it tell the agent: the host, that the plugin's server can't connect, and the fix above. In every other case it is silent, and it always lets the session start. It reads nothing from the session, sends nothing from it and writes no file (verify claude-code-cloud-host-check). To stop the check, disable the plugin (at claude.ai/customize/plugins it is then off in every cloud session); the check is meant to show you the environments still missing the host.

## Release

The source lives in the Mneo repo's `plugins/` folder; `StevenUtopian/mneo-plugin` is a copy of it at its root, changed only by pull request.

1. Bump `version` in `mneo/.claude-plugin/plugin.json` and `.claude-plugin/marketplace.json`.
2. Copy the whole `plugins/` folder to the public repo's root and open a pull request there.
3. After it merges, tag the release with `claude plugin tag`.
