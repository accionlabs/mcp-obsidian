---
name: vault-research
description: >
  Search the Obsidian vault and synthesize across multiple notes to answer a question,
  find connections, or build a topic overview. Use when the user asks "what have I
  written about X", "find notes related to Y", "summarize everything about Z",
  or wants to surface forgotten knowledge.
---

# Vault Research

Personal knowledge vaults are valuable when their contents can be retrieved and connected. This skill drives multi-step search and synthesis across notes.

## Common triggers

- "What have I written about <topic>?"
- "Find all notes mentioning <name>"
- "Summarize my thinking on <project>"
- "What's the connection between X and Y in my notes?"
- "Pull together everything I know about <subject>"

## Search strategy

Start broad, then narrow. The two search tools serve different purposes:

| Tool | Best for | Example |
|---|---|---|
| `obsidian_simple_search` | Substring matches across all note text | "Find every mention of 'kanban'" |
| `obsidian_complex_search` | Filter by tags, frontmatter, path | "All notes tagged #project with status: active" |

Open with `simple_search` for the topic. Look at how many hits come back and what folders they live in. If there are too many results to read, switch to `complex_search` with a tag or path filter, or ask the user to narrow.

## Multi-pass research workflow

For substantive research questions, follow this pattern:

1. **Discover**. Run `obsidian_simple_search` with the user's term. Note the file paths and how many lines match in each.
2. **Triage**. Pick the 3 to 8 most relevant notes based on path and match count. Prefer notes whose title or path contains the topic over notes that mention it once.
3. **Read in batch**. Use `obsidian_batch_get_file_contents` with the chosen file paths. One call, all notes.
4. **Synthesize**. Read across all of them and produce a narrative answer that cites the source notes. Use wikilink format `[[Note Name]]` so the user can click through in Obsidian.
5. **Surface gaps**. End with what's missing, contradictory, or worth a follow-up note.

## Citing sources

Every claim in the synthesis should be traceable. After a sentence drawn from a specific note, append the wikilink in parentheses:

> The team adopted weekly retros after the postmortem ([[Acme/postmortem-2025-q4]]).

When summarizing a topic from multiple sources, end with a "Sources" section listing every note read.

## Finding connections

When the user asks about connections between two topics:

1. Search for each topic separately.
2. Find notes that appear in both result sets. These are explicit bridges.
3. Read both topics' top notes and look for shared people, projects, dates, or concepts mentioned in passing.
4. Present the connection as a small map: shared notes at the center, supporting notes around them.

A mermaid graph can help here:

```mermaid
graph LR
  A[Topic A] --> Bridge[Shared Note]
  B[Topic B] --> Bridge
  Bridge --> Insight[Connection]
```

## Surface forgotten knowledge

For "what have I learned about X" style questions, weight older notes more heavily, since recent thoughts are usually still in the user's head. Sort the relevant notes by path date if possible, and lead the synthesis with insights from older notes the user may have forgotten.

## Output format

Default to a short narrative (2 to 4 paragraphs) followed by a bullet list of the source notes used. Keep the answer scannable, since the user wants to remember what they already wrote, not read a thesis.

If the result set is large enough that a narrative would over-summarize, fall back to a grouped list:

- **Theme 1**: brief synthesis. Notes: [[A]], [[B]], [[C]]
- **Theme 2**: brief synthesis. Notes: [[D]], [[E]]
