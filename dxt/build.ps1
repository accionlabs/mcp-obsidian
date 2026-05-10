# Build a platform-specific obsidian DXT bundle on Windows.
#
# The bundle includes native Python wheels (cryptography, cffi, pydantic-core)
# that are platform-specific. Run this script on Windows to produce a DXT
# that runs on Windows.
#
# Output: <repo-root>\dxt\dist\obsidian-win32-<arch>.dxt
#
# Requirements: python (3.11+), pip
#
# Usage from the repo root:
#   powershell -ExecutionPolicy Bypass -File dxt\build.ps1

$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$RepoRoot = (Resolve-Path (Join-Path $ScriptDir "..")).Path

$DxtDir = $ScriptDir
$BuildDir = Join-Path $DxtDir "build"
$DistDir = Join-Path $DxtDir "dist"

$PackageSrc = Join-Path $RepoRoot "src\mcp_obsidian"
$ManifestSrc = Join-Path $DxtDir "manifest.json"
$EntrySrc = Join-Path $DxtDir "server-main.py"

# Architecture detection
$Arch = $env:PROCESSOR_ARCHITECTURE.ToLower()
switch ($Arch) {
  "amd64" { $ArchTag = "x86_64" }
  "arm64" { $ArchTag = "arm64" }
  default { $ArchTag = $Arch }
}
$PlatformTag = "win32-$ArchTag"
$Output = Join-Path $DistDir "obsidian-$PlatformTag.dxt"

Write-Host "==> Building DXT for platform: $PlatformTag"
Write-Host "==> Cleaning previous build"
if (Test-Path $BuildDir) { Remove-Item -Recurse -Force $BuildDir }
New-Item -ItemType Directory -Force -Path (Join-Path $BuildDir "server\lib") | Out-Null
New-Item -ItemType Directory -Force -Path $DistDir | Out-Null

Write-Host "==> Copying manifest"
Copy-Item $ManifestSrc -Destination (Join-Path $BuildDir "manifest.json")

Write-Host "==> Copying entry point"
Copy-Item $EntrySrc -Destination (Join-Path $BuildDir "server\main.py")

Write-Host "==> Copying mcp_obsidian package source"
Copy-Item -Recurse $PackageSrc -Destination (Join-Path $BuildDir "server\lib\mcp_obsidian")

Write-Host "==> Installing Python dependencies into server\lib"
python -m pip install --quiet --no-compile --target (Join-Path $BuildDir "server\lib") `
  "mcp>=1.1.0" `
  "python-dotenv>=1.0.1" `
  "requests>=2.32.3"

Write-Host "==> Pruning unnecessary files"
$BinDir = Join-Path $BuildDir "server\lib\bin"
if (Test-Path $BinDir) { Remove-Item -Recurse -Force $BinDir }
$ScriptsDir = Join-Path $BuildDir "server\lib\Scripts"
if (Test-Path $ScriptsDir) { Remove-Item -Recurse -Force $ScriptsDir }
Get-ChildItem -Recurse -Force -Directory $BuildDir |
  Where-Object { $_.Name -in @("__pycache__", "tests") } |
  ForEach-Object { Remove-Item -Recurse -Force $_.FullName }

Write-Host "==> Zipping into $Output"
if (Test-Path $Output) { Remove-Item -Force $Output }
Compress-Archive -Path (Join-Path $BuildDir "*") -DestinationPath $Output -Force

$SizeKB = [math]::Round((Get-Item $Output).Length / 1024)
Write-Host ""
Write-Host "==> Built obsidian-$PlatformTag.dxt ($SizeKB KB)"
Write-Host "    Location: $Output"
Write-Host ""
Write-Host "Install instructions:"
Write-Host "  1. Open Claude Desktop"
Write-Host "  2. Double-click $Output in Explorer"
Write-Host "  3. Paste your Obsidian API key when prompted"
Write-Host ""
Write-Host "Note: this DXT bundles native binaries for $PlatformTag."
Write-Host "Other platforms need their own build."
