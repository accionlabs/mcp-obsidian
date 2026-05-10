---
name: obsidian-recent
description: >
  Summarize what has changed in the Obsidian vault recently. Invoke as the slash
  command /obsidian-recent, optionally with a count (e.g. "/obsidian-recent 15").
argument-hint: "[optional: number of recent notes to consider, default 10]"
allowed-tools:
  - mcp__mcp-obsidian__obsidian_get_recent_changes
  - mcp__mcp-obsidian__obsidian_batch_get_file_contents
---

# Obsidian Recent Changes

## What this command does

Catch the user up on recent vault activity.

1. Call `obsidian_get_recent_changes` with `limit: 10` (or the number passed in $ARGUMENTS).
2. From the returned list, pick the 5 to 8 notes most likely to be substantive (skip files that are clearly auto-updated or trivial).
3. Read them in one batch with `obsidian_batch_get_file_contents`.
4. Group by theme and produce a brief catch-up summary. Lead with what's new, not the full content of each note.

End with a one-line invitation: "Want me to dig deeper into any of these?"

## Known issue

`obsidian_get_recent_changes` requires the Dataview community plugin to be installed and enabled in Obsidian. If you see `Error 40070` mentioning `tryQuery`, the Dataview plugin is missing or disabled. In that case, surface the error to the user with the fix: install Dataview from Community Plugins and enable JavaScript Queries in its settings.
