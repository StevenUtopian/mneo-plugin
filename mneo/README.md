# Mneo plugin for Claude Code

[Mneo](https://usemneo.com) is a versioned context store for agents. This plugin:

- **connects Mneo**: the MCP server `mneo` at `https://app.usemneo.com/mcp`. In a session it is named `plugin:mneo:mneo`.
- **on every prompt** (`UserPromptSubmit`), calls that server's `context` tool on your vault and hands the agent the files the prompt may bear on: about 8 short peek lines and a few paths. The prompt goes only to the plugin's own server; Mneo reads it in memory and drops it (never stored, logged or echoed).
- **can ask for a session note** at the end of a session (`Stop`), **off by default**.

## Install

In a terminal:

```sh
claude plugin marketplace add StevenUtopian/mneo-plugin
claude plugin install mneo@mneo
```

Then in Claude Code:

1. `/mcp` → `plugin:mneo:mneo` → **Authenticate**, sign in to Mneo and choose the vaults it may use.
2. `/plugin` → **Installed** → `mneo` → **Configure**, and set **Vault**.

If you connected Mneo before with `claude mcp add … mneo …`, the plugin replaces that connection: remove the old one with `claude mcp remove mneo` (the consent page may also offer to replace it: leave that ticked). Two connections would give the agent every Mneo tool twice.

**Claude Code on the web and the app:** enable the plugin at claude.ai/customize/plugins and set its options there (verify claude-code-plugin-cloud).

## Options

| Option | Type | Default | What it does |
|---|---|---|---|
| `vault` (Vault) | string, required | none | The vault the prompt hook ranks, as `/<vault>` with the leading slash, e.g. `/notes`. Without the slash, or with a vault the connection wasn't given, `context` refuses and the prompt goes on without peek lines. |
| `session_note` (Session note) | boolean | `false` | Ask for a session note at the first stop of each session. |

The session note can also be turned on for one shell with `MNEO_SESSION_NOTE=1`.

## The session note (Stop hook)

When on, the hook blocks the **first stop** of each session once and asks the agent to write a session note (Lessons, Surprises, Where it should go) where the project's instructions say session notes go, or one line if the session taught nothing. The first stop is the end of the first turn: right for sessions whose first turn is the work (a kick-off prompt), early for a chat that starts with a question.

It reads only the session id and `stop_hook_active` from the hook's input, never the transcript or any message, and writes only an empty marker file named after the session id under `$TMPDIR/mneo-session-note/`. If the marker can't be written it doesn't ask. Needs a POSIX `sh` (not Windows `cmd`).

## Release

The source lives in the Mneo repo's `plugins/` folder; `StevenUtopian/mneo-plugin` is a copy of it at its root, changed only by pull request.

1. Bump `version` in `mneo/.claude-plugin/plugin.json` and `.claude-plugin/marketplace.json`.
2. Copy the whole `plugins/` folder to the public repo's root and open a pull request there.
3. After it merges, tag the release with `claude plugin tag`.
