#!/bin/bash
# Matrix Rain - Uninstaller for macOS
# Author: @sohamvates
# GitHub: https://github.com/sohamvates/matrix-rain-macos
# License: MIT

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BOLD='\033[1m'
NC='\033[0m'

echo ""
echo -e "${YELLOW}${BOLD}  Matrix Rain — Uninstaller${NC}"
echo -e "  github.com/sohamvates/matrix-rain-macos"
echo "  ─────────────────────────────────────────────"
echo ""

REMOVED=0

# ── Unload and remove LaunchAgent ────────────────────────────────────────────
PLIST_PATH="$HOME/Library/LaunchAgents/com.matrix.watcher.plist"
if [[ -f "$PLIST_PATH" ]]; then
    echo "→ Unloading LaunchAgent..."
    launchctl unload "$PLIST_PATH" 2>/dev/null || true
    rm -f "$PLIST_PATH"
    echo -e "${GREEN}  ✓ LaunchAgent removed${NC}"
    REMOVED=1
fi

# ── Stop any running terminal Matrix process ──────────────────────────────────
if pgrep -f "matrix_rain.py" &>/dev/null; then
    echo "→ Stopping Matrix Rain process..."
    pkill -f "matrix_rain.py" 2>/dev/null || true
    rm -f "$HOME/.matrix_pid"
    echo -e "${GREEN}  ✓ Process stopped${NC}"
    REMOVED=1
fi

# ── Remove terminal scripts ───────────────────────────────────────────────────
for f in "$HOME/.matrix_rain.py" "$HOME/.matrix_watcher.sh"; do
    if [[ -f "$f" ]]; then
        rm -f "$f"
        echo -e "${GREEN}  ✓ Removed $(basename "$f")${NC}"
        REMOVED=1
    fi
done

# ── Remove system screensaver ─────────────────────────────────────────────────
SAVER_PATH="$HOME/Library/Screen Savers/Matrix-Rain.saver"
if [[ -d "$SAVER_PATH" ]]; then
    echo "→ Removing Matrix-Rain.saver..."
    rm -rf "$SAVER_PATH"
    echo -e "${GREEN}  ✓ Screensaver removed${NC}"
    REMOVED=1
fi

# ── Optional: remove config and logs ─────────────────────────────────────────
HAS_EXTRAS=0
[[ -f "$HOME/.matrix_config" ]] && HAS_EXTRAS=1
[[ -f "$HOME/.matrix_events.log" ]] && HAS_EXTRAS=1

if [[ $HAS_EXTRAS -eq 1 ]]; then
    echo ""
    read -p "  Remove config (~/.matrix_config) and logs (~/.matrix_events.log)? [y/N] " ANSWER
    if [[ "$ANSWER" =~ ^[Yy]$ ]]; then
        rm -f "$HOME/.matrix_config" "$HOME/.matrix_events.log"
        echo -e "${GREEN}  ✓ Config and logs removed${NC}"
    else
        echo "  → Config and logs kept."
    fi
fi

echo ""
if [[ $REMOVED -eq 1 ]]; then
    echo -e "${GREEN}  ✓ Matrix Rain uninstalled successfully.${NC}"
else
    echo -e "${YELLOW}  Nothing to uninstall — Matrix Rain was not installed.${NC}"
fi
echo ""
