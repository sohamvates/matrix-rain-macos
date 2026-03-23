#!/bin/bash
# Matrix Rain - .saver Builder
# Author: @sohamvates
# GitHub: https://github.com/sohamvates/matrix-rain-macos

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

BUNDLE="Matrix-Rain.saver"
BINARY="Matrix-Rain"
SDK=$(xcrun --sdk macosx --show-sdk-path 2>/dev/null || echo "/Library/Developer/CommandLineTools/SDKs/MacOSX13.1.sdk")
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo ""
echo -e "${GREEN}  Matrix Rain — .saver Builder${NC}"
echo -e "${GREEN}  by @sohamvates${NC}"
echo "  ─────────────────────────────────────────────"
echo ""

# ── Clean previous build ──────────────────────────────────────────────────────
rm -rf "$SCRIPT_DIR/$BUNDLE"

# ── Create bundle structure ───────────────────────────────────────────────────
echo "→ Creating bundle structure..."
mkdir -p "$SCRIPT_DIR/$BUNDLE/Contents/MacOS"
mkdir -p "$SCRIPT_DIR/$BUNDLE/Contents/Resources"
echo -e "${GREEN}  ✓ Bundle structure created${NC}"

# ── Compile Swift ─────────────────────────────────────────────────────────────
echo "→ Compiling Swift..."
swiftc \
    -sdk "$SDK" \
    -target "x86_64-apple-macosx11.0" \
    -framework ScreenSaver \
    -framework AppKit \
    -module-name MatrixRain \
    -Xlinker -bundle \
    "$SCRIPT_DIR/MatrixRainView.swift" \
    -o "$SCRIPT_DIR/$BUNDLE/Contents/MacOS/$BINARY"

echo -e "${GREEN}  ✓ Compiled${NC}"

# ── Copy Info.plist ───────────────────────────────────────────────────────────
echo "→ Copying Info.plist..."
cp "$SCRIPT_DIR/Info.plist" "$SCRIPT_DIR/$BUNDLE/Contents/"
echo -e "${GREEN}  ✓ Info.plist copied${NC}"

# ── Copy icon ─────────────────────────────────────────────────────────────────
if [[ -f "$SCRIPT_DIR/Matrix-Rain.icns" ]]; then
    echo "→ Copying icon..."
    cp "$SCRIPT_DIR/Matrix-Rain.icns" "$SCRIPT_DIR/$BUNDLE/Contents/Resources/"
    echo -e "${GREEN}  ✓ Icon copied${NC}"
fi

# ── Copy thumbnail (used by System Preferences screensaver list) ──────────────
if [[ -f "$SCRIPT_DIR/thumbnail.png" ]]; then
    echo "→ Copying thumbnail..."
    cp "$SCRIPT_DIR/thumbnail.png" "$SCRIPT_DIR/$BUNDLE/Contents/Resources/thumbnail.png"
    echo -e "${GREEN}  ✓ Thumbnail copied${NC}"
fi

# ── Ad-hoc sign ───────────────────────────────────────────────────────────────
echo "→ Signing bundle..."
codesign --sign - --force "$SCRIPT_DIR/$BUNDLE"
echo -e "${GREEN}  ✓ Signed (ad-hoc)${NC}"

# ── Done ──────────────────────────────────────────────────────────────────────
echo ""
echo -e "${GREEN}  ✓ Build complete: saver/$BUNDLE${NC}"
echo ""
echo "  To install now:"
echo -e "    ${YELLOW}bash install_saver.sh${NC}"
echo ""
