"""Entry point for the Obsidian DXT bundle.

This is a thin wrapper that imports and invokes the mcp-obsidian package's
existing main(). The package itself lives under server/lib/mcp_obsidian/ in
the bundled DXT, and PYTHONPATH is set to server/lib by the manifest's
mcp_config.env block.
"""

from mcp_obsidian import main


if __name__ == "__main__":
    main()
