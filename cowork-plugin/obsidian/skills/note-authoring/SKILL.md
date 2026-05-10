---
name: note-authoring
description: >
  Create new well-structured notes in the Obsidian vault, or restructure existing ones.
  Use when the user wants to draft a new note, capture an idea, write up a meeting,
  or turn a conversation into a permanent note with proper frontmatter, headings, and
  wikilinks back into the rest of the vault.
---

# Note Authoring

Most notes in a personal vault are quick captures. The valuable ones are well-structured: a clear title, frontmatter for retrieval, headings the future-you can scan, and wikilinks that connect the note into the graph.

## Common triggers

- "Create a new note about <topic>"
- "Turn this conversation into a note"
- "Draft a writeup of <meeting / idea / project>"
- "Capture this as a permanent note"

## Before writing: confirm placement

Always confirm two things before creating a note:

1. **Where it goes** (folder path)
2. **What it's called** (filename)

If the user hasn't been explicit, look at the vault structure first. List the vault root with `obsidian_list_files_in_vault` to understand the top-level folders. Common conventions:

- `Inbox/` or `00 Inbox/` for unsorted captures
- `Projects/` for active projects
- `People/` for person-notes
- `Areas/` or `Topics/` for evergreen knowledge
- `Daily Notes/` for daily journal

Suggest a placement based on the topic, then confirm with the user.

## Filename conventions

Use the note's title as the filename, with these rules:

- Spaces are fine (Obsidian handles them).
- Avoid characters that break paths: `/`, `\`, `:`, `*`, `?`, `"`, `<`, `>`, `|`.
- Keep it under ~60 characters where possible.
- Use sentence case unless the user clearly uses a different convention in the vault.

Always end the filename with `.md`.

## Standard note template

For a fresh note, use this structure:

```markdown
---
title: <Note Title>
created: <YYYY-MM-DD>
tags: [<tag1>, <tag2>]
---

# <Note Title>

<Opening sentence or two summarizing what this note is about.>

## <Section heading>

<Body content.>

## Related

- [[<Related Note 1>]]
- [[<Related Note 2>]]
```

The `Related` section at the bottom is a cheap way to grow the graph. Even one or two wikilinks is enough.

## Linking into the existing vault

Before finalizing the note, search the vault for closely related notes the user already has:

1. Pick 2 to 4 key terms from the new note.
2. Run `obsidian_simple_search` for each.
3. From the results, pick the notes that are genuinely related and add them to the `Related` section as wikilinks.

This step is what turns notes from a pile of files into a knowledge graph. Skip it only when the user asks for a quick capture.

## Creating the file

Use `obsidian_append_content` with the chosen path. If the file doesn't exist, the tool creates it. Pass the full markdown content (frontmatter and body) as the content argument.

After creation, confirm with the user using a short summary:

> Created `Areas/Knowledge Management.md` with sections on capture, retrieval, and review. Linked to [[Daily Notes Workflow]] and [[Zettelkasten]].

## Restructuring an existing note

If the user wants to rewrite or restructure an existing note:

1. Read the current note with `obsidian_get_file_contents`.
2. Show the user the proposed restructure as a diff or side-by-side summary.
3. Wait for confirmation before writing.
4. Replace content using `obsidian_patch_content` for surgical edits, or fall back to deleting and recreating only if the user explicitly approves a full rewrite.

Preserve the original frontmatter unless the user asks to change it. Update the `modified` field if one exists.

## Permanent notes vs. fleeting notes

If the source material is a quick thought, log it in the daily note instead of creating a new file. Reserve standalone notes for content that has standalone value: a complete idea, a meeting summary, a person, a project, a reusable concept. The threshold is roughly: would future-you search for this by title? If yes, it's a note. If no, it's a daily-note entry.
