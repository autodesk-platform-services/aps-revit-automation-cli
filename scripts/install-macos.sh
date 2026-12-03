#!/usr/bin/env bash
# Installs the latest `revit` CLI release on macOS (Apple silicon or Intel).
# Usage: ./scripts/install-macos.sh [version-tag]   e.g. v0.2.1 (default: latest)
set -euo pipefail

REPO="autodesk-platform-services/aps-revit-automation-cli"
INSTALL_DIR="${INSTALL_DIR:-$HOME/.local/bin}"

[[ "$(uname -s)" == "Darwin" ]] || { echo "This script is for macOS only." >&2; exit 1; }

case "$(uname -m)" in
  arm64)  RID="osx-arm64" ;;
  x86_64) RID="osx-x64" ;;
  *) echo "Unsupported architecture: $(uname -m)" >&2; exit 1 ;;
esac

TAG="${1:-}"
if [[ -z "$TAG" ]]; then
  TAG="$(curl -fsSL "https://api.github.com/repos/$REPO/releases/latest" \
    | grep -m1 '"tag_name"' | sed -E 's/.*"tag_name": *"([^"]+)".*/\1/')"
fi
[[ -n "$TAG" ]] || { echo "Could not determine release tag." >&2; exit 1; }

URL="https://github.com/$REPO/releases/download/$TAG/revit-$RID-$TAG.tar.gz"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "Downloading $URL"
curl -fsSL "$URL" -o "$TMP/revit.tar.gz"

mkdir -p "$INSTALL_DIR"
tar -xzf "$TMP/revit.tar.gz" -C "$TMP"
install -m 755 "$TMP/revit" "$INSTALL_DIR/revit"

# Clear Gatekeeper quarantine flag (binary is not notarized).
xattr -d com.apple.quarantine "$INSTALL_DIR/revit" 2>/dev/null || true

echo "Installed revit $TAG to $INSTALL_DIR/revit"
case ":$PATH:" in
  *":$INSTALL_DIR:"*) ;;
  *) echo "Add it to your PATH:  echo 'export PATH=\"$INSTALL_DIR:\$PATH\"' >> ~/.zshrc" ;;
esac
