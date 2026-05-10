# DXT bundle for mcp-obsidian

This folder builds `obsidian.dxt`, a Desktop Extension installer for the `mcp-obsidian` MCP server. End users install the `.dxt` file with one double-click in Claude Desktop, no Python or `uv` required.

## What's here

| File | Purpose |
|---|---|
| `manifest.json` | DXT manifest. Declares the server, its 13 tools, and the user-config fields (API key, host, port) |
| `server-main.py` | Thin Python wrapper that imports and runs `mcp_obsidian.main()` |
| `build.sh` | Mac and Linux build script |
| `build.ps1` | Windows PowerShell build script |
| `build/` | Working directory created during build (gitignored) |
| `dist/` | Output directory containing `obsidian.dxt` (gitignored) |

## How to build

### Mac / Linux

From the repo root:

```bash
bash dxt/build.sh
```

Produces `dxt/dist/obsidian-darwin-arm64.dxt` (Apple Silicon), `obsidian-darwin-x86_64.dxt` (Intel Mac), or `obsidian-linux-<arch>.dxt`.

### Windows

From the repo root:

```powershell
powershell -ExecutionPolicy Bypass -File dxt\build.ps1
```

Produces `dxt\dist\obsidian-win32-x86_64.dxt`.

### Cross-platform note

The bundle includes native Python wheels (`cryptography`, `cffi`, `pydantic-core`, `rpds`, `charset_normalizer`) that are compiled per-platform. You have to run the build on each target platform, or set up a CI matrix that does. A bundle built on Mac will not run on Windows or Linux.

Plan to ship four release assets:

| Asset | Built on |
|---|---|
| `obsidian-darwin-arm64.dxt` | Apple Silicon Mac |
| `obsidian-darwin-x86_64.dxt` | Intel Mac |
| `obsidian-win32-x86_64.dxt` | Windows |
| `obsidian-linux-x86_64.dxt` | Linux x86_64 (optional, for completeness) |

## Build requirements

| Requirement | Used for |
|---|---|
| Python 3.11+ | Running `pip install --target` to bundle dependencies |
| `pip` | Same |
| `zip` (Mac/Linux) or PowerShell 5+ (Windows) | Producing the `.dxt` archive |

The bundled `obsidian.dxt` does not require Python on the end user's machine if Claude Desktop's DXT runtime provides one. If your Claude Desktop version does not bundle Python, the user will need a system Python 3.11+ on their PATH.

## What the build does

```mermaid
flowchart LR
  A[manifest.json] --> P[Package as zip]
  B[server-main.py] --> P
  C[src/mcp_obsidian/] --> P
  D[pip install --target<br/>mcp, python-dotenv, requests] --> P
  P --> O[obsidian.dxt]
```

The resulting bundle layout inside `obsidian.dxt`:

```
obsidian.dxt (zip)
├── manifest.json
└── server/
    ├── main.py                 (the wrapper)
    └── lib/
        ├── mcp_obsidian/       (the package source)
        ├── mcp/                (vendored deps)
        ├── dotenv/
        ├── requests/
        └── ... other deps
```

The DXT runtime sets `PYTHONPATH=server/lib` and runs `python server/main.py`, which imports `mcp_obsidian` from `server/lib`.

## Testing

After building, test the bundle locally before distributing:

1. Open Claude Desktop.
2. Settings → Extensions (or drag the `.dxt` onto Claude Desktop).
3. Paste a real Obsidian API key when prompted.
4. Once installed, ask Claude "list the files in my Obsidian vault".

If the install fails, check Claude Desktop's MCP logs at:

| OS | Path |
|---|---|
| Mac | `~/Library/Logs/Claude/mcp-server-obsidian.log` |
| Windows | `%APPDATA%\Claude\logs\mcp-server-obsidian.log` |

## Releasing

The repo includes `.github/workflows/release.yml` which runs the platform matrix on every tag push and attaches all three DXTs to a GitHub Release automatically. See [`RELEASING.md`](../RELEASING.md) for the step-by-step.

If you want to build manually without using CI:

1. Bump `version` in `manifest.json` to match `pyproject.toml`.
2. Build on each target platform (Apple Silicon Mac, Intel Mac, Windows).
3. Attach all `.dxt` files to a GitHub Release at https://github.com/accionlabs/mcp-obsidian/releases.

The release page is what `INSTALL-GUIDE.md` links users to, so make sure the file names match: `obsidian-darwin-arm64.dxt`, `obsidian-darwin-x86_64.dxt`, `obsidian-win32-x86_64.dxt`.
