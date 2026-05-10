---
name: obsidian-related
description: >
  Find Obsidian notes related to a given topic, note, or concept. Invoke as the
  slash command /obsidian-related followed by a topic
  (e.g. "/obsidian-related distributed systems").
argument-hint: "<topic, note name, or concept>"
allowed-tools:
  - mcp__mcp-obsidian__obsidian_simple_search
  - mcp__mcp-obsidian__obsidian_get_file_contents
  - mcp__mcp-obsidian__obsidian_batch_get_file_contents
---

# Obsidian Related Notes

## What this command does

Find notes related to: $ARGUMENTS

1. Run `obsidian_simple_search` for the topic. Capture the top hits.
2. If the argument looks like an existing note name, also read that note and extract its key concepts (capitalized phrases, wikilinks, tags).
3. Run additional searches on those extracted concepts to surface lateral connections, meaning notes that don't mention the topic by name but cover the same territory.
4. Deduplicate and present the related notes in two groups:

   - **Direct mentions**: notes that contain the topic verbatim
   - **Lateral connections**: notes about overlapping concepts

Format each note as a wikilink with a one-line summary of why it's related. Keep it short, under 10 notes total.
