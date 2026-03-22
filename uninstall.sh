#!/bin/bash
# Matrix Rain - Uninstaller for macOS
# Author: Vinicius Guimarães (@sohamvates)
# GitHub: https://github.com/sohamvates/matrix-rain-macos
# License: MIT

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

PLIST_LABEL="com.matrix.watcher"
PLIST_PATH="$HOME/Library/LaunchAgents/${PLIST_LABEL}.plist"

echo ""
echo -e "${YELLOW}  Matrix Rain - Uninstaller${NC}"
echo "  ─────────────────────────────────────────────"
echo ""

# ── 1. Unload LaunchAgent ─────────────────────────────────────────────────────
if [[ -f "$PLIST_PATH" ]]; then
    echo "→ Unloading LaunchAgent..."
    launchctl unload "$PLIST_PATH" 2>/dev/null || true
    rm -f "$PLIST_PATH"
    echo -e "${GREEN}  ✓ LaunchAgent removed${NC}"
fi

# ── 2. Kill any running Matrix process ────────────────────────────────────────
echo "→ Stopping any running Matrix processes..."
pkill -f "matrix_rain.py" 2>/dev/null || true
rm -f "$HOME/.matrix_pid"
echo -e "${GREEN}  ✓ Processes stopped${NC}"

# ── 3. Remove scripts ─────────────────────────────────────────────────────────
echo "→ Removing scripts..."
rm -f "$HOME/.matrix_rain.py"
rm -f "$HOME/.matrix_watcher.sh"
echo -e "${GREEN}  ✓ Scripts removed${NC}"

# ── 4. Optional: remove config and logs ───────────────────────────────────────
echo ""
read -p "  Remove config (~/.matrix_config) and logs (~/.matrix_events.log)? [y/N] " answer
if [[ "$answer" =~ ^[Yy]$ ]]; then
    rm -f "$HOME/.matrix_config"
    rm -f "$HOME/.matrix_events.log"
    echo -e "${GREEN}  ✓ Config and logs removed${NC}"
else
    echo "  → Config and logs kept."
fi

echo ""
echo -e "${GREEN}  ✓ Matrix Rain uninstalled successfully.${NC}"
echo ""
