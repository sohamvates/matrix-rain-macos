#!/bin/bash
# Matrix Rain - Installer for macOS
# Author: Vinicius Guimarães (@sohamvates)
# GitHub: https://github.com/sohamvates/matrix-rain-macos
# License: MIT

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
PLIST_LABEL="com.matrix.watcher"
PLIST_PATH="$HOME/Library/LaunchAgents/${PLIST_LABEL}.plist"

echo ""
echo -e "${GREEN}  Matrix Rain - macOS Installer${NC}"
echo -e "${GREEN}  by @sohamvates — github.com/sohamvates/matrix-rain-macos${NC}"
echo "  ─────────────────────────────────────────────"
echo ""

# ── 1. Check Python 3 ────────────────────────────────────────────────────────
echo "→ Checking Python 3..."
if ! command -v python3 &>/dev/null; then
    echo -e "${RED}  ✗ Python 3 not found.${NC}"
    echo "    Install it with: xcode-select --install"
    echo "    Or via Homebrew: brew install python3"
    exit 1
fi
PYTHON_VERSION=$(python3 --version 2>&1)
echo -e "${GREEN}  ✓ ${PYTHON_VERSION}${NC}"

# ── 2. Copy main script ───────────────────────────────────────────────────────
echo "→ Installing matrix_rain.py..."
cp "$REPO_DIR/matrix_rain.py" "$HOME/.matrix_rain.py"
chmod +x "$HOME/.matrix_rain.py"
echo -e "${GREEN}  ✓ ~/.matrix_rain.py${NC}"

# ── 3. Copy watcher script ────────────────────────────────────────────────────
echo "→ Installing matrix_watcher.sh..."
cp "$REPO_DIR/matrix_watcher.sh" "$HOME/.matrix_watcher.sh"
chmod +x "$HOME/.matrix_watcher.sh"
echo -e "${GREEN}  ✓ ~/.matrix_watcher.sh${NC}"

# ── 4. Generate LaunchAgent plist ─────────────────────────────────────────────
echo "→ Configuring LaunchAgent..."
mkdir -p "$HOME/Library/LaunchAgents"

cat > "$PLIST_PATH" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>${PLIST_LABEL}</string>
    <key>ProgramArguments</key>
    <array>
        <string>/bin/bash</string>
        <string>${HOME}/.matrix_watcher.sh</string>
        <string>daemon</string>
    </array>
    <key>RunAtLoad</key>
    <true/>
    <key>KeepAlive</key>
    <true/>
</dict>
</plist>
EOF

echo -e "${GREEN}  ✓ ~/Library/LaunchAgents/${PLIST_LABEL}.plist${NC}"

# ── 5. Load LaunchAgent ───────────────────────────────────────────────────────
echo "→ Loading LaunchAgent..."
launchctl unload "$PLIST_PATH" 2>/dev/null || true
launchctl load "$PLIST_PATH"
echo -e "${GREEN}  ✓ LaunchAgent loaded${NC}"

# ── Done ──────────────────────────────────────────────────────────────────────
echo ""
echo -e "${GREEN}  ✓ Installation complete!${NC}"
echo ""
echo "  To test right now, run:"
echo -e "    ${YELLOW}python3 ~/.matrix_rain.py${NC}"
echo ""
echo "  The screensaver starts automatically when your Mac sleeps."
echo "  To uninstall: ${YELLOW}bash uninstall.sh${NC}"
echo ""
