#!/bin/sh

MINK_HOME="${MINK_HOME:-$HOME/.mink}"

LOG="$MINK_HOME/logs/daemon.log"
STATUS="$MINK_HOME/status"

mkdir -p \
    "$MINK_HOME/logs" \
    "$MINK_HOME/cache" \
    "$MINK_HOME/models" \
    "$MINK_HOME/config"

echo "Mink daemon starting..." >> "$LOG"

echo "starting" > "$STATUS"

# Wait briefly so system startup is not slowed down

sleep 2

# Detect basic system information

OS="$(uname -s 2>/dev/null || echo unknown)"
ARCH="$(uname -m 2>/dev/null || echo unknown)"

echo "OS=$OS" >> "$LOG"
echo "ARCH=$ARCH" >> "$LOG"

# Detect available memory when possible

if command -v free >/dev/null 2>&1; then

    free -h >> "$LOG" 2>&1

fi

# Detect CPU count

if command -v nproc >/dev/null 2>&1; then

    echo "CPU=$(nproc)" >> "$LOG"

fi

echo "Mink environment prepared." >> "$LOG"

# AI preparation marker

if [ ! -f "$MINK_HOME/config/ai-ready" ]; then

    echo "AI preparation required." >> "$LOG"

    # This is where the future AI manager
    # will download and prepare the selected model.

    touch "$MINK_HOME/config/ai-preparing"

    # Placeholder for native AI manager

    sleep 1

    rm -f "$MINK_HOME/config/ai-preparing"

    touch "$MINK_HOME/config/ai-ready"

    echo "AI preparation complete." >> "$LOG"

fi

echo "ready" > "$STATUS"

echo "Mink daemon ready." >> "$LOG"

# Keep daemon alive

while true; do

    sleep 60

    echo "$(date '+%Y-%m-%d %H:%M:%S') Mink alive" \
        >> "$LOG"

done
