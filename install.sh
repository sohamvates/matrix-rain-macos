#!/bin/bash
# Matrix Rain - Installer for macOS
# Author: @sohamvates
# GitHub: https://github.com/sohamvates/matrix-rain-macos
# License: MIT

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BOLD='\033[1m'
NC='\033[0m'

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"

echo ""
echo -e "${GREEN}${BOLD}  Matrix Rain for macOS${NC}"
echo -e "${GREEN}  by @sohamvates — github.com/sohamvates/matrix-rain-macos${NC}"
echo "  ─────────────────────────────────────────────"
echo ""
echo "  Choose installation type:"
echo ""
echo -e "  ${YELLOW}1)${NC} Terminal screensaver   — run manually in any Terminal window"
echo -e "  ${YELLOW}2)${NC} System screensaver     — appears in System Settings → Screen Saver"
echo -e "  ${YELLOW}3)${NC} Both"
echo ""
read -p "  Your choice [1/2/3]: " CHOICE
echo ""

install_terminal() {
    echo "── Terminal Version ────────────────────────────────────────────────"
    echo ""

    # ── Check Python 3 ───────────────────────────────────────────────────────
    echo "→ Checking Python 3..."
    if ! command -v python3 &>/dev/null; then
        echo -e "${RED}  ✗ Python 3 not found.${NC}"
        echo "    Install it: xcode-select --install"
        echo "    Or via Homebrew: brew install python3"
        return 1
    fi
    echo -e "${GREEN}  ✓ $(python3 --version)${NC}"

    # ── Copy scripts ─────────────────────────────────────────────────────────
    echo "→ Installing matrix_rain.py..."
    cp "$REPO_DIR/matrix_rain.py" "$HOME/.matrix_rain.py"
    chmod +x "$HOME/.matrix_rain.py"
    echo -e "${GREEN}  ✓ ~/.matrix_rain.py${NC}"

    echo "→ Installing matrix_watcher.sh..."
    cp "$REPO_DIR/matrix_watcher.sh" "$HOME/.matrix_watcher.sh"
    chmod +x "$HOME/.matrix_watcher.sh"
    echo -e "${GREEN}  ✓ ~/.matrix_watcher.sh${NC}"

    # ── Generate and load LaunchAgent ────────────────────────────────────────
    echo "→ Configuring LaunchAgent..."
    PLIST_PATH="$HOME/Library/LaunchAgents/com.matrix.watcher.plist"
    mkdir -p "$HOME/Library/LaunchAgents"
    cat > "$PLIST_PATH" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.matrix.watcher</string>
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
    launchctl unload "$PLIST_PATH" 2>/dev/null || true
    launchctl load "$PLIST_PATH"
    echo -e "${GREEN}  ✓ LaunchAgent loaded${NC}"

    echo ""
    echo -e "${GREEN}  ✓ Terminal version installed!${NC}"
    echo ""
    echo "  Test it now:"
    echo -e "    ${YELLOW}python3 ~/.matrix_rain.py${NC}"
    echo "  Press Ctrl+C to stop."
    echo ""
}

install_saver() {
    echo "── System Screensaver ──────────────────────────────────────────────"
    echo ""

    SAVER_DIR="$REPO_DIR/saver"
    BUNDLE="Matrix-Rain.saver"
    INSTALL_DIR="$HOME/Library/Screen Savers"

    # ── Check Swift ──────────────────────────────────────────────────────────
    echo "→ Checking Swift..."
    if ! command -v swiftc &>/dev/null; then
        echo -e "${RED}  ✗ Swift not found.${NC}"
        echo "    Install Xcode Command Line Tools: xcode-select --install"
        return 1
    fi
    echo -e "${GREEN}  ✓ $(swiftc --version 2>&1 | head -1)${NC}"

    # ── Build ────────────────────────────────────────────────────────────────
    echo "→ Building Matrix-Rain.saver..."
    bash "$SAVER_DIR/build.sh"

    # ── Install ──────────────────────────────────────────────────────────────
    echo "→ Installing to ~/Library/Screen Savers/..."
    mkdir -p "$INSTALL_DIR"
    rm -rf "$INSTALL_DIR/$BUNDLE"
    cp -r "$SAVER_DIR/$BUNDLE" "$INSTALL_DIR/"
    xattr -rd com.apple.quarantine "$INSTALL_DIR/$BUNDLE" 2>/dev/null || true
    echo -e "${GREEN}  ✓ Matrix-Rain.saver installed${NC}"

    echo ""
    echo -e "${GREEN}  ✓ System screensaver installed!${NC}"
    echo ""
    echo "  Next steps:"
    echo -e "  1. Open: ${YELLOW}System Settings → Screen Saver${NC}"
    echo -e "  2. Select: ${YELLOW}Matrix Rain${NC}"
    echo "  3. If macOS blocks it:"
    echo -e "     → Right-click ${YELLOW}Matrix-Rain.saver${NC} in ~/Library/Screen Savers → Open"
    echo -e "     → Or: System Settings → Privacy & Security → Allow"
    echo ""
}

case "$CHOICE" in
    1) install_terminal ;;
    2) install_saver ;;
    3) install_terminal && install_saver ;;
    *) echo -e "${RED}  Invalid choice. Run install.sh again.${NC}"; exit 1 ;;
esac

echo -e "  To uninstall: ${YELLOW}bash uninstall.sh${NC}"
echo ""
