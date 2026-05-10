#!/usr/bin/env bash
# Build a platform-specific obsidian DXT bundle.
#
# The bundle includes native Python wheels (cryptography, cffi, pydantic-core)
# that are platform-specific. Run this script on the target platform to
# produce a DXT that runs there.
#
# Output: <repo-root>/dxt/dist/obsidian-<platform>-<arch>.dxt
#
# Requirements: python3 (3.11+), pip, zip
#
# Usage from the repo root:
#   bash dxt/build.sh
#
# To build for multiple platforms, run on each (Mac arm64, Mac x86_64, Windows
# x86_64, Linux x86_64) and ship all four files as separate release assets.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

DXT_DIR="$REPO_ROOT/dxt"
BUILD_DIR="$DXT_DIR/build"
DIST_DIR="$DXT_DIR/dist"

PACKAGE_SRC="$REPO_ROOT/src/mcp_obsidian"
MANIFEST_SRC="$DXT_DIR/manifest.json"
ENTRY_SRC="$DXT_DIR/server-main.py"

# Detect platform for the output filename
OS_KIND="$(uname -s | tr '[:upper:]' '[:lower:]')"
ARCH_KIND="$(uname -m)"
case "$OS_KIND" in
  darwin) PLATFORM_TAG="darwin-${ARCH_KIND}" ;;
  linux)  PLATFORM_TAG="linux-${ARCH_KIND}" ;;
  *)      PLATFORM_TAG="${OS_KIND}-${ARCH_KIND}" ;;
esac

OUTPUT="$DIST_DIR/obsidian-${PLATFORM_TAG}.dxt"

echo "==> Building DXT for platform: $PLATFORM_TAG"
echo "==> Cleaning previous build"
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR/server/lib" "$DIST_DIR"

echo "==> Copying manifest"
cp "$MANIFEST_SRC" "$BUILD_DIR/manifest.json"

echo "==> Copying entry point"
cp "$ENTRY_SRC" "$BUILD_DIR/server/main.py"

echo "==> Copying mcp_obsidian package source"
cp -R "$PACKAGE_SRC" "$BUILD_DIR/server/lib/mcp_obsidian"

echo "==> Installing Python dependencies into server/lib"
python3 -m pip install --quiet --no-compile --target "$BUILD_DIR/server/lib" \
  "mcp>=1.1.0" \
  "python-dotenv>=1.0.1" \
  "requests>=2.32.3"

echo "==> Pruning unnecessary files"
# pip-installed entry-point shims that aren't used at runtime
rm -rf "$BUILD_DIR/server/lib/bin"
# bytecode caches
find "$BUILD_DIR/server/lib" -type d -name "__pycache__" -prune -exec rm -rf {} +
# bundled test suites
find "$BUILD_DIR/server/lib" -type d -name "tests" -prune -exec rm -rf {} +

echo "==> Zipping into $OUTPUT"
rm -f "$OUTPUT"
(cd "$BUILD_DIR" && zip -qr "$OUTPUT" .)

SIZE_KB=$(($(wc -c < "$OUTPUT") / 1024))
echo ""
echo "==> Built obsidian-${PLATFORM_TAG}.dxt (${SIZE_KB} KB)"
echo "    Location: $OUTPUT"
echo ""
echo "Install instructions:"
echo "  1. Open Claude Desktop"
echo "  2. Double-click $OUTPUT in Finder/Explorer"
echo "  3. Paste your Obsidian API key when prompted"
echo ""
echo "Note: this DXT bundles native binaries for $PLATFORM_TAG."
echo "Other platforms need their own build."
