# Releasing a new version

A short runbook for cutting a release of the Accion fork. The GitHub Actions workflow handles the heavy lifting; you mostly bump a version number and push a tag.

## What happens during a release

```mermaid
flowchart LR
  Tag[git push tag v0.2.2] --> CI[GitHub Actions<br/>matrix runs]
  CI --> Mac1[macos-14<br/>builds darwin-arm64.dxt]
  CI --> Mac2[macos-13<br/>builds darwin-x86_64.dxt]
  CI --> Win[windows-latest<br/>builds win32-x86_64.dxt]
  Mac1 --> Rel[Release job<br/>downloads all artifacts]
  Mac2 --> Rel
  Win --> Rel
  Rel --> GH[Creates GitHub Release<br/>with 3 DXT assets]
```

## Step-by-step

### 1. Sync upstream (optional, for periodic updates)

If upstream has new commits worth pulling in:

```bash
git remote add upstream https://github.com/MarkusPfundstein/mcp-obsidian.git  # one-time
git fetch upstream
git merge upstream/main
# resolve any conflicts
```

Skip this step for Accion-only changes.

### 2. Bump the version

Update the version in two places. They should match.

| File | Field |
|---|---|
| `pyproject.toml` | `version = "0.2.2"` |
| `dxt/manifest.json` | `"version": "0.2.2"` |

### 3. Update the changelog (if you keep one)

Add a section to `CHANGELOG.md` describing what changed in this release. Skip if the project doesn't have one yet; the GitHub release notes will be auto-generated from commit messages.

### 4. Commit and push

```bash
git add pyproject.toml dxt/manifest.json
git commit -m "Bump version to 0.2.2"
git push
```

### 5. Tag and push the tag

```bash
git tag v0.2.2
git push --tags
```

The push of the tag is what triggers the GitHub Actions workflow.

### 6. Watch the workflow

Open https://github.com/accionlabs/mcp-obsidian/actions and watch the **Build and Release DXT** workflow. Three matrix jobs run in parallel (about 2 to 4 minutes each), then a release job downloads the artifacts and creates the GitHub Release.

If any matrix job fails, check the log. The most common failures:

| Failure | Likely cause | Fix |
|---|---|---|
| Python install fails on macOS | GitHub Actions runner Python version mismatch | Update `python-version` in `release.yml` |
| pip install fails on Windows | Native wheel not available for Python version | Bump Python to a version with prebuilt wheels |
| Zip step fails on Windows | Path with spaces | Quote the path in `build.ps1` |

### 7. Verify the release

Once the workflow finishes, go to https://github.com/accionlabs/mcp-obsidian/releases/latest and confirm:

- All three `.dxt` files are attached
- File names match `obsidian-darwin-arm64.dxt`, `obsidian-darwin-x86_64.dxt`, `obsidian-win32-x86_64.dxt`
- Each file is roughly 9 to 12 MB

### 8. Smoke test

Download the DXT for your own platform, double-click it in Claude Desktop, install, and ask Claude:

> List the files in my Obsidian vault root.

If Claude returns your vault contents, the release is good.

## Hotfix releases

If a release is broken (DXT fails to install, server crashes on start, missing dependency), publish a patch:

1. Fix the bug.
2. Bump version (e.g. v0.2.2 to v0.2.3).
3. Tag and push as in steps 4 and 5.
4. Once the new release is up, **edit the broken release on GitHub** to mark it as superseded with a note: "Superseded by v0.2.3 due to a packaging bug." Don't delete it; existing users may have already downloaded.

## Manual build (if CI is down)

You can run the build scripts locally. You'll need access to a Mac (for the two macOS builds) and a Windows machine (for the win32 build).

```bash
# On Apple Silicon Mac
bash dxt/build.sh
# produces dxt/dist/obsidian-darwin-arm64.dxt

# On Intel Mac
bash dxt/build.sh
# produces dxt/dist/obsidian-darwin-x86_64.dxt

# On Windows
powershell -ExecutionPolicy Bypass -File dxt\build.ps1
# produces dxt\dist\obsidian-win32-x86_64.dxt
```

Then create the GitHub Release manually and attach all three files.

## Versioning policy

Follow semantic versioning:

| Change | Bump |
|---|---|
| Bug fix in the server, no new tools | Patch (0.2.1 to 0.2.2) |
| New tool, new feature, additive | Minor (0.2.1 to 0.3.0) |
| Breaking change in tool signatures or config | Major (0.2.1 to 1.0.0) |

The DXT manifest version should track the package version one-to-one. There is no benefit to letting them drift.

## Related documents

- [`INSTALL-GUIDE.md`](./INSTALL-GUIDE.md) for end-user install
- [`dxt/README.md`](./dxt/README.md) for build internals
- [`cowork-plugin/obsidian/README.md`](./cowork-plugin/obsidian/README.md) for the Cowork plugin
