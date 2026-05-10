# Installing the Obsidian MCP Server

A complete walkthrough for connecting Claude to your Obsidian vault, written for someone who has never used Obsidian before. Covers Mac and Windows.

By the end of this guide you will have:

1. Obsidian installed with a vault set up
2. The Local REST API plugin running inside Obsidian
3. The `mcp-obsidian` MCP server installed on your computer
4. Claude able to read, search, and write notes in your vault

## What is all of this?

Before installing anything, here is a quick map of how the pieces fit together:

```mermaid
flowchart LR
  You[You]
  Claude[Claude desktop app,<br/>Cowork, or Claude Code]
  MCP[mcp-obsidian server<br/>runs on your computer]
  REST[Local REST API plugin<br/>inside Obsidian]
  Vault[Your vault folder<br/>markdown files]

  You --> Claude
  Claude -->|MCP protocol| MCP
  MCP -->|HTTP requests| REST
  REST -->|reads and writes| Vault
```

| Piece | What it is | Where it runs |
|---|---|---|
| Obsidian | A free desktop app for markdown notes | On your computer |
| Vault | A folder of markdown files that Obsidian opens | On your disk |
| Local REST API plugin | A community plugin for Obsidian that exposes the vault over HTTP | Inside Obsidian |
| `mcp-obsidian` server | A small Python program that translates MCP requests into REST API calls | On your computer, started on demand |
| Claude | The desktop app, Cowork mode, or the Claude Code CLI | On your computer |

You will install each piece in order and verify each one works before moving on.

## Pick your install method

There are two ways to install the MCP server. The first is much simpler.

| Method | Effort | Who it suits |
|---|---|---|
| **A. DXT one-click bundle (Recommended)** | Double-click a `.dxt` file in Claude Desktop, paste API key, done | Anyone using Claude Desktop |
| **B. Manual install via `uv`** | Install `uv`, edit JSON config, set environment variables | Cowork mode, Claude Code CLI, or if you cannot use DXT |

If you use the standard Claude Desktop app, go with Method A. The rest of this guide walks through both methods. Steps 1 to 4 (installing Obsidian and getting the API key) are the same for both.

## Prerequisites checklist

Before you start, confirm you have:

| Requirement | Mac | Windows |
|---|---|---|
| 64-bit operating system | macOS 11 or newer | Windows 10 or 11 |
| Admin access to install apps | Yes | Yes |
| About 500 MB free disk space | Yes | Yes |
| Internet connection | Yes | Yes |

You do not need to know how to code.

---

## Step 1: Install Obsidian

### On Mac

1. Open a web browser and go to [obsidian.md](https://obsidian.md).
2. Click **Get Obsidian for Mac**. The site will detect your processor (Intel or Apple Silicon) and serve the right download.
3. Open the downloaded `.dmg` file from your Downloads folder.
4. Drag the Obsidian icon into the Applications folder.
5. Open Obsidian from Applications. If macOS warns that the app is from an unidentified developer, right-click the app and choose **Open**, then click **Open** again in the dialog.

### On Windows

1. Open a web browser and go to [obsidian.md](https://obsidian.md).
2. Click **Get Obsidian for Windows**. The download is an `.exe` installer.
3. Open the downloaded `.exe` file from your Downloads folder.
4. The Obsidian installer runs automatically and places the app in your user profile. No admin password needed.
5. Obsidian opens by itself when the install finishes.

### What you should see

When Obsidian first opens, you see a welcome screen with three options. Leave this screen open and continue to step 2.

---

## Step 2: Set up your first vault

A vault is just a folder on your disk where Obsidian stores your notes.

1. In the Obsidian welcome screen, click **Create new vault**.
2. Give it a name like `My Notes`.
3. Choose a location. On Mac, somewhere inside `~/Documents` works well. On Windows, `C:\Users\<your-name>\Documents` works well.
4. Click **Create**.

Obsidian opens the empty vault. Create one test note so the vault is not empty:

1. Click the **New note** icon in the left sidebar.
2. Name it `Welcome.md` and type a few words like `Hello Obsidian`.
3. Press `Cmd+S` (Mac) or `Ctrl+S` (Windows) to save. Obsidian also auto-saves.

---

## Step 3: Install the Local REST API community plugin

This plugin lets the MCP server reach your vault.

1. Inside Obsidian, click the **Settings** gear icon at the bottom-left of the window.
2. In Settings, click **Community plugins** in the sidebar.
3. The first time you do this, Obsidian asks if you want to enable community plugins. Click **Turn on community plugins**.
4. Click **Browse** to open the community plugin browser.
5. In the search box, type `Local REST API`.
6. Click the result by **Adam Coddington**.
7. Click **Install**, then click **Enable** when it appears.

You should now see **Local REST API** listed under your installed plugins.

---

## Step 4: Get your API key

1. Still inside Obsidian Settings, scroll the sidebar down to **Local REST API** under the **Community plugins** heading. Click it.
2. Find the **API Key** field at the top of the plugin's settings.
3. Click **Copy** next to the key, or select and copy it manually.
4. Paste the key somewhere you can find it again in a few minutes.

While you are on this page, also note:

| Setting | Default value | Keep default? |
|---|---|---|
| Encrypted (HTTPS) Server Port | 27124 | Yes |
| Bind to | 127.0.0.1 (loopback) | Yes |

> Important: keep this API key private. Treat it like a password. Anyone who has it can read and modify any file in this vault.

---

## Step 5: Install the MCP server

Now pick the method you chose at the top of this guide.

### Method A: DXT one-click install (Recommended)

This is the simplest path. No terminal, no Python, no JSON editing.

1. **Download the right `.dxt` file for your computer** from the [latest release page](https://github.com/accionlabs/mcp-obsidian/releases/latest):

   | Your computer | File to download |
   |---|---|
   | Apple Silicon Mac (M-series) | `obsidian-darwin-arm64.dxt` |
   | Intel Mac | `obsidian-darwin-x86_64.dxt` |
   | Windows 64-bit | `obsidian-win32-x86_64.dxt` |

   Not sure which Mac you have? Click the Apple menu, then **About This Mac**. If it says "Apple M1", "M2", "M3", or "M4", use the Apple Silicon file. If it says "Intel", use the Intel file.

2. **Open Claude Desktop.** If you do not have it yet, download from [claude.ai/download](https://claude.ai/download) and install.

3. **Double-click the downloaded `.dxt` file** in Finder (Mac) or File Explorer (Windows).

4. Claude Desktop opens an install dialog showing the extension's name, description, and a form for the **Obsidian API key**. Paste the key you copied in step 4 into that field.

5. The host and port fields are pre-filled with `127.0.0.1` and `27124`. Leave them as is unless you changed the plugin's defaults.

6. Click **Install**.

7. Claude Desktop confirms the install and starts the MCP server in the background.

That's it. Skip ahead to **Step 6: Verify**.

#### If you cannot find a pre-built DXT

If the project does not yet publish DXT files, you can build one yourself. Clone the repository and run the build script. See `dxt/README.md` in the repo for the one-line build instruction. After the build, you get a `.dxt` file you can double-click as above.

### Method B: Manual install via `uv`

Use this method if you are running Cowork, Claude Code, or some other MCP client that does not support DXT installs.

#### B.1 Install `uv` (the Python runner)

`uv` is a fast Python tool installer. The MCP server is published as a Python package, so we use `uvx` (which comes with `uv`) to run it.

**Mac (Terminal):**

```bash
curl -LsSf https://astral.sh/uv/install.sh | sh
```

**Windows (PowerShell):**

```powershell
powershell -ExecutionPolicy ByPass -c "irm https://astral.sh/uv/install.ps1 | iex"
```

Close and reopen the terminal so the new PATH takes effect. Verify:

```bash
uv --version
uvx --version
```

#### B.2 Test the MCP server

In a fresh terminal:

**Mac:**

```bash
OBSIDIAN_API_KEY="paste-your-api-key-here" uvx mcp-obsidian
```

**Windows:**

```powershell
$env:OBSIDIAN_API_KEY="paste-your-api-key-here"
uvx mcp-obsidian
```

The command should appear to hang. That is correct: the server is running and waiting for an MCP client. Press `Ctrl+C` to stop it. If you see an error, jump to **Troubleshooting** below.

#### B.3 Wire the server into your client

Pick the path that matches how you use Claude.

##### Claude Desktop

Open the config file in any text editor:

| OS | Path |
|---|---|
| Mac | `~/Library/Application Support/Claude/claude_desktop_config.json` |
| Windows | `%APPDATA%\Claude\claude_desktop_config.json` |

If the file does not exist, create it with `{}` inside. Then add:

```json
{
  "mcpServers": {
    "mcp-obsidian": {
      "command": "uvx",
      "args": ["mcp-obsidian"],
      "env": {
        "OBSIDIAN_API_KEY": "paste-your-api-key-here",
        "OBSIDIAN_HOST": "127.0.0.1",
        "OBSIDIAN_PORT": "27124"
      }
    }
  }
}
```

If Claude Desktop later complains it cannot find `uvx`, replace `"command": "uvx"` with the full path. Find it with `which uvx` (Mac) or `where.exe uvx` (Windows).

Quit Claude Desktop completely and reopen it.

##### Cowork mode

The Cowork plugin in this repo (under `cowork-plugin/obsidian/`) wraps the MCP server with skills, slash commands, and subagents.

1. In Cowork, open Settings, then look for the Plugins or Marketplaces section.
2. Add a local plugin and point it at `cowork-plugin/obsidian/` inside this repo.
3. Create a `.env` file at the repo root with these contents:

   ```
   OBSIDIAN_API_KEY=paste-your-api-key-here
   OBSIDIAN_HOST=127.0.0.1
   OBSIDIAN_PORT=27124
   ```

4. Restart Cowork.

##### Claude Code CLI

```bash
claude mcp add mcp-obsidian uvx mcp-obsidian \
  --env OBSIDIAN_API_KEY=paste-your-api-key-here \
  --env OBSIDIAN_HOST=127.0.0.1 \
  --env OBSIDIAN_PORT=27124
```

---

## Step 6: Verify it works

In your Claude client, ask:

> List the files in my Obsidian vault root.

Expected: Claude calls the MCP server, the server calls the Local REST API plugin, and you see your top-level vault folders and files (including the `Welcome.md` you created in step 2).

If you see your files, the install is complete. Try a few more requests:

| Try this | What it tests |
|---|---|
| "Read the contents of Welcome.md" | Single-file read |
| "Search my vault for the word hello" | Vault-wide search |
| "Append a line to Welcome.md saying 'Test from Claude'" | Write path |

After the third one, switch to Obsidian and confirm the new line appears in the file. Round-trip verified.

---

## Optional: Install Dataview for richer queries

The MCP server's `obsidian_get_recent_changes` tool requires Obsidian's **Dataview** community plugin. If you skip this step, recent-changes calls return an error mentioning `tryQuery`. Everything else still works.

To install:

1. Obsidian Settings, then **Community plugins**, then **Browse**.
2. Search for `Dataview`.
3. Install and Enable.
4. In Dataview's settings, turn on **Enable JavaScript Queries**.

---

## Troubleshooting

### DXT install: "extension is incompatible with your platform"

You downloaded the wrong `.dxt` for your computer. Apple Silicon Macs need the `darwin-arm64` file, Intel Macs need `darwin-x86_64`, and Windows needs `win32-x86_64`. Check the table in step 5 method A.

### DXT install: API key dialog appears blank or fails

Re-copy the key from Obsidian (Settings → Local REST API → API Key, click Copy) and paste again. Some shells trim whitespace; if the key contains leading/trailing spaces it will fail authentication.

### `OBSIDIAN_API_KEY environment variable required` (Method B)

The server cannot see the API key. On Mac, double-check you exported it in the same terminal session. On Windows, confirm you used `$env:OBSIDIAN_API_KEY=...` rather than `set OBSIDIAN_API_KEY=...`.

In Claude Desktop config, make sure the `env` block is inside the `mcp-obsidian` entry, not at the top level.

### `Connection refused` or the server hangs forever

Obsidian is not running, or the Local REST API plugin is not enabled. Open Obsidian, go to Settings, then **Community plugins**, and confirm Local REST API has its toggle on.

### `401 Unauthorized`

The API key is wrong or stale. Open Obsidian Settings, then **Local REST API**, copy a fresh key, and paste it into your config. Restart Claude.

### `command not found: uvx` (Method B)

The `uv` install did not finish, or the new PATH did not load. Close and reopen your terminal. If `uvx --version` still fails, rerun the install command from step B.1.

### Claude Desktop says "MCP server failed to start"

Find the Claude Desktop logs:

| OS | Log path |
|---|---|
| Mac | `~/Library/Logs/Claude/mcp-server-mcp-obsidian.log` (or `mcp-server-obsidian.log` for the DXT path) |
| Windows | `%APPDATA%\Claude\logs\mcp-server-mcp-obsidian.log` |

Open the log and look at the last few lines. The most common causes are: `uvx` not on PATH (Method B), wrong DXT for the platform (Method A), or a missing API key.

### Search returns enormous results and seems to fail

This is expected with very large vaults when the search term is too broad. Try a more specific query, or ask Claude to narrow by folder first.

### `Error 40070: Cannot read properties of undefined (reading 'tryQuery')`

This comes from the `obsidian_get_recent_changes` tool. Install the Dataview plugin (see the optional step above).

---

## Security notes

The Local REST API plugin binds to `127.0.0.1` by default, which means the API is only reachable from your own computer. The MCP server only runs locally too. Treat the API key like a password: do not commit it to a public repo, do not share it in screenshots, and rotate it (regenerate in the plugin settings) if it leaks.

If you bundle the MCP config inside a folder that you commit to git, put the API key in a separate `.env` file and reference it via environment variables, with `.env` listed in `.gitignore`.

---

## What to do next

You now have Claude reading and writing to your Obsidian vault. A few practical starting points:

1. Ask Claude to summarize your existing notes on a topic.
2. Use Claude to draft new notes, then approve and save them into the vault.
3. Build a daily-note habit: ask Claude to open today's note each morning and review yesterday's.
4. Install the Cowork plugin (in `cowork-plugin/obsidian/`) for a curated set of skills, slash commands, and subagents tuned for vault workflows.

For more on the underlying MCP server, see the project [README](./README.md) and the [mcp-obsidian repo](https://github.com/MarkusPfundstein/companion-tools).
