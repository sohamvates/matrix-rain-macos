#!/bin/bash
# Matrix Rain - Sleep/Wake Event Watcher
# Author: Vinicius Guimarães (@sohamvates)
# GitHub: https://github.com/sohamvates/matrix-rain-macos
# License: MIT

LOG_FILE="$HOME/.matrix_events.log"
MATRIX_PID_FILE="$HOME/.matrix_pid"
MATRIX_SCRIPT="$HOME/.matrix_rain.py"

start_matrix() {
    if [[ ! -f "$MATRIX_PID_FILE" ]]; then
        /usr/bin/osascript -e 'tell application "Terminal" to do script "python3 ~/.matrix_rain.py"' &
        echo $! > "$MATRIX_PID_FILE"
        echo "$(date): Matrix started" >> "$LOG_FILE"
    fi
}

stop_matrix() {
    if [[ -f "$MATRIX_PID_FILE" ]]; then
        PID=$(cat "$MATRIX_PID_FILE")
        kill "$PID" 2>/dev/null
        rm -f "$MATRIX_PID_FILE"
        echo "$(date): Matrix stopped" >> "$LOG_FILE"
    fi
}

EVENT="$1"

case "$EVENT" in
    sleep|will-sleep)
        start_matrix
        ;;
    wake)
        sleep 10
        stop_matrix
        ;;
    daemon)
        echo "$(date): Daemon started, waiting for sleep/wake events" >> "$LOG_FILE"
        while true; do sleep 60; done
        ;;
    *)
        start_matrix
        ;;
esac
