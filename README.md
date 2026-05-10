# MCP server for Obsidian

Connect Claude to your Obsidian vault. Read notes, search across the whole vault, and have Claude write and update notes for you. Works with Claude Desktop on Mac and Windows.

> **About this fork.** This is the Accion Labs distribution of `mcp-obsidian`, originally written by [Markus Pfundstein](https://github.com/MarkusPfundstein/mcp-obsidian) and licensed under MIT. The Accion fork adds:
>
> - A [DXT bundle](./dxt/) for one-click installation in Claude Desktop
> - A [Cowork plugin](./cowork-plugin/obsidian/) with skills, slash commands, and subagents
> - A [beginner-friendly install guide](./INSTALL-GUIDE.md) covering Mac and Windows
> - A [release workflow](./.github/workflows/release.yml) that builds platform-specific DXTs automatically
>
> The MCP server code itself is unchanged from upstream. Credit and copyright remain with the original author.

---

## Install for end users

If you just want Claude to talk to your Obsidian vault, you do NOT need to clone this repository or run any commands. Follow these five steps.

### Step 1: Install Obsidian and the REST API plugin

1. Download Obsidian from [obsidian.md](https://obsidian.md) and install it.
2. Inside Obsidian: Settings, then Community plugins, then Browse.
3. Search for **Local REST API** (by Adam Coddington), install and enable it.
4. Open the plugin's settings and copy the API Key from the top of the page.

### Step 2: Install Claude Desktop

If you don't have it, download from [claude.ai/download](https://claude.ai/download) and install.

### Step 3: Download the right `.dxt` file from the releases page

1. Go to [the latest release](https://github.com/accionlabs/mcp-obsidian/releases/latest) on this repo.
2. Scroll down to the **Assets** section.
3. Click the file that matches your computer:

   | Your computer | File to click |
   |---|---|
   | Apple Silicon Mac (M1, M2, M3, M4) | `obsidian-darwin-arm64.dxt` |
   | Intel Mac | `obsidian-darwin-x86_64.dxt` |
   | Windows 64-bit | `obsidian-win32-x86_64.dxt` |

   Not sure which Mac you have? Click the Apple menu, then **About This Mac**. Look for the chip name.

4. The file downloads to your Downloads folder.

### Step 4: Install the DXT in Claude Desktop

1. Open Finder (Mac) or File Explorer (Windows).
2. Go to your Downloads folder.
3. Double-click the `.dxt` file you just downloaded.
4. Claude Desktop opens an install dialog.
5. Paste the API Key you copied in Step 1 into the form.
6. Leave the host and port at their defaults (`127.0.0.1` and `27124`).
7. Click **Install**.

### Step 5: Verify it works

Open Claude Desktop and ask:

> List the files in my Obsidian vault root.

If Claude responds with the names of your vault folders, you're done.

For a more detailed walkthrough with troubleshooting, screenshots descriptions, and a Cowork mode option, see the [Install Guide](./INSTALL-GUIDE.md).

---

## What you can ask Claude

Once the MCP is connected, Claude can:

| Ask | What it does |
|---|---|
| "Summarize my notes about project X" | Searches the vault, reads matching notes, returns a synthesis with citations |
| "What's in my daily note?" | Opens today's daily note and summarizes it |
| "Add a note about today's meeting under Projects/Acme" | Creates a new well-structured note with proper formatting |
| "What did I write about distributed systems last quarter?" | Pulls older notes that mention the topic |
| "Update my Welcome note to include a Tools section" | Reads the note, proposes the update, edits it on approval |

If you use [Cowork mode](./cowork-plugin/obsidian/), the plugin adds slash commands like `/obsidian-daily`, `/obsidian-search`, and a `vault-researcher` subagent for deeper queries.

---

## What this MCP exposes

The server provides 13 tools to Claude. You don't need to know these to use it; they're documented for developers building on top of the MCP.

| Tool | Purpose |
|---|---|
| `obsidian_list_files_in_vault` | List the vault root |
| `obsidian_list_files_in_dir` | List a specific folder |
| `obsidian_get_file_contents` | Read one note |
| `obsidian_batch_get_file_contents` | Read many notes in one call |
| `obsidian_simple_search` | Substring search across the vault |
| `obsidian_complex_search` | Filter by tags, frontmatter, paths (Dataview-style queries) |
| `obsidian_append_content` | Append to a note (creates if missing) |
| `obsidian_patch_content` | Targeted edit at a heading or block ref |
| `obsidian_put_content` | Replace the whole file |
| `obsidian_delete_file` | Delete a note |
| `obsidian_get_periodic_note` | Today's daily, this week's weekly, etc |
| `obsidian_get_recent_periodic_notes` | Recent N periodic notes |
| `obsidian_get_recent_changes` | Recently modified files (requires Dataview plugin) |

---

## Advanced: install via `uv` instead of DXT

The DXT path above is the recommended one. If you cannot use Claude Desktop or you want to run the server in [Cowork mode](./cowork-plugin/obsidian/) or [Claude Code](https://docs.claude.com/en/docs/agents-and-tools/claude-code/overview) CLI, see the **Method B** section in the [Install Guide](./INSTALL-GUIDE.md). That method requires installing `uv` from [astral.sh/uv](https://github.com/astral-sh/uv) and editing a JSON config file.

---

## For developers

If you want to modify this MCP server or build custom DXTs:

| Task | See |
|---|---|
| Build a `.dxt` from source | [`dxt/README.md`](./dxt/README.md) |
| Cut a release | [`RELEASING.md`](./RELEASING.md) |
| Modify the Cowork plugin | [`cowork-plugin/obsidian/README.md`](./cowork-plugin/obsidian/README.md) |
| Run the server locally for debugging | See "Debugging" below |

### Local development setup

```bash
git clone git@github.com:accionlabs/mcp-obsidian.git
cd mcp-obsidian
uv sync
```

Create a `.env` file at the repo root:

```
OBSIDIAN_API_KEY=your-key-from-obsidian
OBSIDIAN_HOST=127.0.0.1
OBSIDIAN_PORT=27124
```

Run the server directly:

```bash
uv run mcp-obsidian
```

### Debugging

Since MCP servers run over stdio, debugging can be challenging. The [MCP Inspector](https://github.com/modelcontextprotocol/inspector) is the best tool:

```bash
npx @modelcontextprotocol/inspector uv --directory /path/to/mcp-obsidian run mcp-obsidian
```

Watch Claude Desktop's MCP logs:

```bash
# Mac
tail -n 20 -f ~/Library/Logs/Claude/mcp-server-mcp-obsidian.log

# Windows (PowerShell)
Get-Content "$env:APPDATA\Claude\logs\mcp-server-mcp-obsidian.log" -Wait -Tail 20
```

### Manual configuration (without DXT)

If you prefer to wire the MCP server directly into Claude Desktop's config file:

| Config file | Mac path | Windows path |
|---|---|---|
| Claude Desktop | `~/Library/Application Support/Claude/claude_desktop_config.json` | `%APPDATA%\Claude\claude_desktop_config.json` |

```json
{
  "mcpServers": {
    "mcp-obsidian": {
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

If Claude Desktop reports it cannot find `uvx`, replace `"command": "uvx"` with the full path returned by `which uvx` (Mac) or `where.exe uvx` (Windows).

---

## License

MIT. See [LICENSE](./LICENSE).

<a href="https://glama.ai/mcp/servers/3wko1bhuek"><img width="380" height="200" src="https://glama.ai/mcp/servers/3wko1bhuek/badge" alt="server for Obsidian MCP server" /></a>
