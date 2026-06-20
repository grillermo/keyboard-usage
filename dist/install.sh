#!/usr/bin/env bash
set -euo pipefail

REPO="$(cd "$(dirname "$0")/.." && pwd)"
BIN="$REPO/.build/release/keystats"
LOGDIR="$HOME/Library/Application Support/keystats"
PLIST="$HOME/Library/LaunchAgents/com.keystats.daemon.plist"

swift build -c release --package-path "$REPO"
mkdir -p "$LOGDIR" "$HOME/Library/LaunchAgents"

sed -e "s#__BIN__#$BIN#g" -e "s#__LOGDIR__#$LOGDIR#g" \
    "$REPO/dist/com.keystats.daemon.plist" > "$PLIST"

launchctl unload "$PLIST" 2>/dev/null || true
launchctl load "$PLIST"
echo "Loaded LaunchAgent. Grant Accessibility permission to $BIN when prompted."
echo "Uninstall: launchctl unload \"$PLIST\" && rm \"$PLIST\""
