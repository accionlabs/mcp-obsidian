# Obsidian Plugin for Cowork / Claude Code

Connects Claude to your Obsidian vault for personal knowledge management. Wraps the [mcp-obsidian](https://github.com/MarkusPfundstein/mcp-obsidian) server with skills (some of which are slash-invokable) and subagents for everyday vault workflows.

## What's inside

### Foundational skills

| Skill | Purpose |
|---|---|
| `obsidian-vault-workflow` | Master reference: which MCP tool for which task, path conventions, frontmatter rules |
| `daily-note-curator` | Daily note workflows: read, append, end-of-day review, roll forward tasks |
| `vault-research` | Multi-pass search and synthesis across notes with citations |
| `note-authoring` | Create well-structured notes with frontmatter and wikilinks |

### Slash-invokable skills

| Slash command | Skill | What it does |
|---|---|---|
| `/obsidian-daily [text]` | `obsidian-daily` | Open today's note, summarize it, or quick-append text |
| `/obsidian-search <query>` | `obsidian-search` | Search the vault and synthesize an answer with citations |
| `/obsidian-new-note <topic>` | `obsidian-new-note` | Create a new well-structured note |
| `/obsidian-recent [n]` | `obsidian-recent` | Catch up on recent vault changes |
| `/obsidian-related <topic>` | `obsidian-related` | Find directly and laterally related notes |

### Subagents

| Agent | Purpose |
|---|---|
| `vault-researcher` | Deep multi-step research across the vault, returns synthesis with citations |
| `note-writer` | Drafts polished notes from raw input, confirms placement before saving |

## Prerequisites

1. **Obsidian** with the [Local REST API](https://github.com/coddingtonbear/obsidian-local-rest-api) community plugin installed and enabled.
2. **`uv`** available on PATH. Install from [astral.sh/uv](https://github.com/astral-sh/uv).
3. The **mcp-obsidian repo** checked out locally, with a `.env` file at the repo root.

Optional: install the **Dataview** community plugin in Obsidian if you want `/obsidian-recent` to work, since it relies on the Local REST API's recent-changes endpoint which requires Dataview.

## Installation

### 1. Install the plugin

Place this folder where Cowork or Claude Code can find it as a local plugin, or use the `.plugin` zip bundle.

### 2. Confirm the .env file

The plugin runs the MCP server from your local checkout of `mcp-obsidian`. The server reads its config from a `.env` file at the repo root via `python-dotenv`. The file should contain:

```
OBSIDIAN_API_KEY=your-key-from-obsidian
OBSIDIAN_HOST=127.0.0.1
OBSIDIAN_PORT=27124
```

Find the API key in Obsidian under Settings, then Community Plugins, then Local REST API, then API Key.

The repo's `.gitignore` already excludes `.env` so the key never leaves your machine.

### 3. Adjust the path if needed

The plugin's `.mcp.json` points to `/Users/ashutoshbijoor/Code/mcp-obsidian`. If you've moved the repo, update the `--directory` argument in `.mcp.json` to match the new location.

### 4. Verify the connection

Ask Claude: "List the files in my Obsidian vault root." If the connection works, you'll see your top-level folders. If it fails, check that:

- Obsidian is running
- The Local REST API plugin is enabled
- `.env` exists at `/Users/ashutoshbijoor/Code/mcp-obsidian/.env` with `OBSIDIAN_API_KEY` set
- `uv --directory /Users/ashutoshbijoor/Code/mcp-obsidian run mcp-obsidian` runs without error in a terminal

## Usage examples

```
/obsidian-daily
/obsidian-daily Just shipped the kickoff doc for project Atlas
/obsidian-search zettelkasten
/obsidian-new-note Personal OKRs Q3 2026
/obsidian-recent 15
/obsidian-related distributed systems
```

For deeper research, invoke the agent directly:

```
Use the vault-researcher agent to pull together everything I've written about
asynchronous communication patterns in the past year.
```

## Underlying MCP server

The plugin uses [mcp-obsidian](https://github.com/MarkusPfundstein/mcp-obsidian) by Markus Pfundstein, which exposes 13 tools for reading, searching, and writing notes via Obsidian's Local REST API. The plugin runs the server from your local checkout via `uv --directory ... run mcp-obsidian`, so the server's `python-dotenv` loader picks up the repo's `.env` automatically.

If you'd rather use the published package instead of the local checkout, swap `.mcp.json` to:

```json
{
  "mcpServers": {
    "mcp-obsidian": {
      "type": "stdio",
      "command": "uvx",
      "args": ["mcp-obsidian"],
      "env": {
        "OBSIDIAN_API_KEY": "your-key",
        "OBSIDIAN_HOST": "127.0.0.1",
        "OBSIDIAN_PORT": "27124"
      }
    }
  }
}
```

## Plugin layout

```
obsidian/
  .claude-plugin/plugin.json
  .mcp.json
  README.md
  agents/
    note-writer.md
    vault-researcher.md
  skills/
    obsidian-vault-workflow/SKILL.md
    daily-note-curator/SKILL.md
    vault-research/SKILL.md
    note-authoring/SKILL.md
    obsidian-daily/SKILL.md
    obsidian-search/SKILL.md
    obsidian-new-note/SKILL.md
    obsidian-recent/SKILL.md
    obsidian-related/SKILL.md
```

## License

MIT.
