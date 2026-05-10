---
name: obsidian-search
description: >
  Smart search across the Obsidian vault with synthesis across the matched notes.
  Invoke as the slash command /obsidian-search followed by a query
  (e.g. "/obsidian-search zettelkasten").
argument-hint: "<topic or query>"
allowed-tools:
  - mcp__mcp-obsidian__obsidian_simple_search
  - mcp__mcp-obsidian__obsidian_complex_search
  - mcp__mcp-obsidian__obsidian_batch_get_file_contents
  - mcp__mcp-obsidian__obsidian_get_file_contents
  - mcp__mcp-obsidian__obsidian_list_files_in_dir
---

# Obsidian Search

Use the `vault-research` skill for the multi-pass search workflow.

## What this command does

Run a multi-pass search for: $ARGUMENTS

1. Start with `obsidian_simple_search` for the query.
2. If the result count looks very large (substring is common across many notes), narrow by listing the most relevant folder via `obsidian_list_files_in_dir` first instead of reading every hit.
3. Pick the 3 to 8 most relevant notes based on path and match count.
4. Read them in one batch with `obsidian_batch_get_file_contents`.
5. Produce a short synthesized answer (2 to 4 paragraphs), citing source notes inline as wikilinks.
6. End with a "Sources" list of every note read.

If the search returns more than 30 hits, ask the user to narrow the query before reading anything. Searches in vaults with hundreds of notes may exceed the token budget; the narrowing step keeps the response cheap and useful.
