---
name: daily-note-curator
description: >
  Workflows for the user's Obsidian daily notes. Use when the user wants to open, review,
  append to, or summarize today's note, yesterday's note, or a recent stretch of daily
  notes. Also handles "catch me up on this week" style requests and end-of-day reviews.
---

# Daily Note Curator

Daily notes are the heartbeat of a personal knowledge management vault. This skill handles the recurring workflows around them.

## Common triggers

- "What's in my daily note today?"
- "Add this to today's note"
- "Summarize what I did this week"
- "What was I working on yesterday?"
- "Help me close out the day"

## Reading today's note

Use `obsidian_get_periodic_note` with `period: "daily"`. If that returns an error (periodic notes not configured), fall back to:

1. Compute today's date in ISO format (use the `currentDate` from environment context).
2. Try the common paths in order: `Daily Notes/YYYY-MM-DD.md`, `Journal/YYYY-MM-DD.md`, `YYYY-MM-DD.md`.
3. If none exist, ask the user where their daily notes live, or offer to create one.

## Reviewing the past week

Use `obsidian_get_recent_periodic_notes` with `period: "daily"` and `limit: 7`. This returns the most recent daily notes.

When summarizing a week, look for patterns:

- Recurring themes, projects, or people mentioned across multiple days
- Action items still marked incomplete (`- [ ]`)
- Decisions, insights, or learnings worth promoting to a permanent note

Present the summary as a brief narrative grouped by theme, then a short bullet list of open action items. Avoid just dumping each day's content back at the user.

## Appending to today's note

For quick captures (a thought, a link, a meeting note) use `obsidian_append_content` with the daily note path. Format the appended block clearly so it stands out from earlier entries:

```markdown
## HH:MM Topic

Content goes here.
```

Use a heading-2 with a timestamp when adding multiple entries throughout the day. This makes the daily note skimmable later.

## End-of-day review

When the user asks for an end-of-day review or "close out the day":

1. Read today's daily note.
2. Identify any unfinished checkbox items (`- [ ]`).
3. Identify any captured ideas that look like they should become their own note.
4. Offer a short summary plus a concrete suggestion: roll forward unfinished items to tomorrow, or promote ideas to standalone notes.

Do not automatically modify the note without asking. Suggest, then act on confirmation.

## Rolling forward incomplete tasks

If the user wants to roll unfinished tasks to tomorrow:

1. Read today's note, extract all `- [ ]` lines.
2. Build a "Carried over from YYYY-MM-DD" section.
3. Append it to tomorrow's daily note (create if it doesn't exist) with `obsidian_append_content`.
4. Optionally update today's note to mark those items as moved (use `obsidian_patch_content` carefully or just leave them).

## Linking and tagging

Daily notes work best as a hub. When adding content that mentions a project, person, or topic that has its own note, use wikilinks (`[[Project Name]]`, `[[Person Name]]`). This builds the graph automatically.

If the user mentions a name or topic that doesn't yet have a note, suggest creating one rather than burying the content in the daily note alone.
