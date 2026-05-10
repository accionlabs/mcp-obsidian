---
name: obsidian-daily
description: >
  Open today's Obsidian daily note, summarize it, surface open action items, or
  quickly append text to it. Invoke as the slash command /obsidian-daily, optionally
  with text to capture (e.g. "/obsidian-daily Just shipped the kickoff doc").
argument-hint: "[optional: a note to append, e.g. 'finished the kickoff doc']"
allowed-tools:
  - mcp__mcp-obsidian__obsidian_get_periodic_note
  - mcp__mcp-obsidian__obsidian_get_file_contents
  - mcp__mcp-obsidian__obsidian_append_content
  - mcp__mcp-obsidian__obsidian_list_files_in_dir
---

# Obsidian Daily Note

Use the `daily-note-curator` skill for the underlying workflow patterns.

## What this command does

Fetch today's daily note using `obsidian_get_periodic_note` with `period: "daily"`. If that fails (periodic notes not configured), fall back to constructing the path from today's date in formats like `Daily Notes/YYYY-MM-DD.md` or `Journal/YYYY-MM-DD.md`.

## Behaviour by argument

If no argument was passed, produce a brief summary of what's in today's note (top themes, any open `- [ ]` checkbox items), then ask if the user wants to capture anything new.

If an argument was passed, append it to today's daily note as a new timestamped section using `obsidian_append_content`. Use this format:

```
## HH:MM Quick capture

$ARGUMENTS
```

Confirm what was appended in one short sentence. Do not echo the full note back.
