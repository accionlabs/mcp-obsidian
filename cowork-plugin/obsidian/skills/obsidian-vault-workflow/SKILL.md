---
name: obsidian-vault-workflow
description: >
  Master reference for working with an Obsidian vault through the mcp-obsidian server.
  Use whenever the user mentions Obsidian, their vault, notes, daily notes, or asks to
  read, search, write, or organize markdown notes. Explains which MCP tool to pick for
  each task, conventions for paths and frontmatter, and how to safely edit notes.
---

# Obsidian Vault Workflow

This is the entry-point skill for any task involving the user's Obsidian vault. The vault is reached through the `mcp-obsidian` MCP server, which talks to Obsidian's Local REST API plugin running inside the Obsidian desktop app.

## When to use this skill

Trigger this skill whenever the user:

- Mentions "Obsidian", "my vault", "my notes", "daily note", or a specific note name
- Asks to read, search, summarize, or synthesize across notes
- Asks to create a new note, append to a note, or modify an existing one
- Asks about recent activity in the vault

## Available MCP tools

All Obsidian operations go through tools prefixed with `mcp__mcp-obsidian__`. Pick the right tool for the job:

| Goal | Tool | Notes |
|---|---|---|
| List the vault root | `obsidian_list_files_in_vault` | No args. Use first if you don't know the layout. |
| List a specific folder | `obsidian_list_files_in_dir` | Requires `dirpath` relative to vault root. Empty dirs are not returned. |
| Read one note | `obsidian_get_file_contents` | Requires `filepath`. Always vault-relative, with `.md` extension. |
| Read several notes at once | `obsidian_batch_get_file_contents` | Use this rather than looping `get_file_contents` when reading 2+ notes. |
| Quick text search | `obsidian_simple_search` | Substring search across the whole vault. Cheap and fast. |
| Structured / advanced search | `obsidian_complex_search` | Uses Dataview-style JsonLogic queries against frontmatter, tags, paths. |
| Get today's daily note | `obsidian_get_periodic_note` | Period values: `daily`, `weekly`, `monthly`, `quarterly`, `yearly`. |
| Get recent daily/weekly notes | `obsidian_get_recent_periodic_notes` | Returns the last N periodic notes. |
| List recently modified notes | `obsidian_get_recent_changes` | Use this to "catch up" on what changed. |
| Append to a note | `obsidian_append_content` | Creates the file if it doesn't exist. Safe default for adding content. |
| Targeted edit at a heading or block | `obsidian_patch_content` | Insert/replace relative to a heading, block ref, or frontmatter field. |
| Delete a note | `obsidian_delete_file` | Always confirm with the user before calling this. |

## Decision rules

Read before write. Before modifying a note, read it first so you can preserve formatting, frontmatter, and existing structure.

Prefer `append_content` over `patch_content` when adding fresh content at the bottom of a note. Use `patch_content` only when you need to insert under a specific heading or update a specific frontmatter field.

Use `simple_search` first, escalate to `complex_search` only when filtering by frontmatter, tags, or path is required. Simple search is faster and matches how the user thinks about their notes.

Batch reads. If you need 3+ notes to answer a question, call `batch_get_file_contents` once instead of calling `get_file_contents` repeatedly.

Never delete without explicit confirmation. The `delete_file` tool is destructive. Always show the user the file you're about to delete and ask before calling it.

## Path conventions

All paths are relative to the vault root. Examples:

- `Daily Notes/2026-05-10.md`
- `Projects/Acme/kickoff.md`
- `Inbox/quick capture.md`

Do not include leading slashes. Do not include the absolute filesystem path. Always include the `.md` extension when reading or writing files.

If the user mentions a note by title without a path, search for it first with `obsidian_simple_search` before assuming where it lives.

## Frontmatter conventions

Notes commonly use YAML frontmatter at the top:

```markdown
---
title: Project Kickoff
created: 2026-05-10
tags: [project, acme]
status: active
---

# Project Kickoff
```

When creating a new note, include sensible frontmatter: `created` (today's date in ISO format), `tags` if the topic is clear, and a `title` that matches the H1.

When editing a note, preserve any existing frontmatter exactly. Use `patch_content` with `targetType: frontmatter` if you need to update a specific field rather than rewriting the whole note.

## Daily notes

Daily notes are special. The `obsidian_get_periodic_note` tool fetches the current period's note (today's daily, this week's weekly, etc). The tool will return an error if periodic notes are not configured for that period in Obsidian. If that happens, fall back to constructing the path manually using the user's daily note folder convention (commonly `Daily Notes/YYYY-MM-DD.md` or `Journal/YYYY/YYYY-MM-DD.md`).

## Linking conventions

Obsidian uses wikilinks: `[[Note Name]]` or `[[Note Name|display text]]`. When suggesting links between notes, use the actual note title (no extension, no path) inside the brackets. Obsidian resolves the path automatically.

For block references use `[[Note Name#^block-id]]`. For heading references use `[[Note Name#Heading]]`.

## Error handling

If a tool call fails:

- 404 / file not found: the path is wrong. Re-search or list the parent directory.
- 401 / unauthorized: the OBSIDIAN_API_KEY is missing or wrong. Tell the user to check the Local REST API plugin in Obsidian and copy the key into their plugin settings.
- Connection refused: Obsidian isn't running, or the Local REST API plugin is disabled. Ask the user to open Obsidian and verify the plugin is enabled.

## Related skills

- `daily-note-curator`: workflows specifically for daily notes
- `vault-research`: multi-step search and synthesis across notes
- `note-authoring`: creating new well-structured notes
