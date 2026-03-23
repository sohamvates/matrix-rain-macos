#!/bin/bash
# Matrix Rain - .saver Installer
# Author: @sohamvates
# GitHub: https://github.com/sohamvates/matrix-rain-macos

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

BUNDLE="Matrix-Rain.saver"
INSTALL_DIR="$HOME/Library/Screen Savers"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo ""
echo -e "${GREEN}  Matrix Rain — Screensaver Installer${NC}"
echo -e "${GREEN}  by @sohamvates${NC}"
echo "  ─────────────────────────────────────────────"
echo ""

# ── Check if .saver was built ─────────────────────────────────────────────────
if [[ ! -d "$SCRIPT_DIR/$BUNDLE" ]]; then
    echo "→ Building .saver first..."
    bash "$SCRIPT_DIR/build.sh"
fi

# ── Remove old version if exists ──────────────────────────────────────────────
if [[ -d "$INSTALL_DIR/$BUNDLE" ]]; then
    echo "→ Removing previous version..."
    rm -rf "$INSTALL_DIR/$BUNDLE"
fi

# ── Install ───────────────────────────────────────────────────────────────────
echo "→ Installing to ~/Library/Screen Savers/..."
mkdir -p "$INSTALL_DIR"
cp -r "$SCRIPT_DIR/$BUNDLE" "$INSTALL_DIR/"
echo -e "${GREEN}  ✓ Matrix-Rain.saver installed${NC}"

# ── Remove quarantine flag ────────────────────────────────────────────────────
echo "→ Removing quarantine flag..."
xattr -rd com.apple.quarantine "$INSTALL_DIR/$BUNDLE" 2>/dev/null || true
echo -e "${GREEN}  ✓ Quarantine removed${NC}"

# ── Done ──────────────────────────────────────────────────────────────────────
echo ""
echo -e "${GREEN}  ✓ Installation complete!${NC}"
echo ""
echo "  Next steps:"
echo "  1. Open: ${YELLOW}System Settings → Screen Saver${NC}"
echo "  2. Select: ${YELLOW}Matrix Rain${NC}"
echo "  3. If macOS blocks it:"
echo "     → Right-click the .saver file → Open"
echo "     → Or: System Settings → Privacy & Security → Allow"
echo ""
