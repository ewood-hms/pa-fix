#!/bin/bash
# pa-fix: disable GlobalProtect PanGPA auto-start/keep-alive on macOS
# Usage: sudo ./pa-fix.sh [apply|restore|status]
set -euo pipefail

PLIST="/Library/LaunchAgents/com.paloaltonetworks.gp.pangpa.plist"
BACKUP="${PLIST}.bak"
PB=/usr/libexec/PlistBuddy
CONSOLE_UID=$(stat -f %u /dev/console)

need_root() { [[ $EUID -eq 0 ]] || { echo "Run with sudo."; exit 1; }; }

stop_agent() {
  launchctl bootout "gui/${CONSOLE_UID}" "$PLIST" 2>/dev/null || true
}

case "${1:-status}" in
  apply)
    need_root
    [[ -f "$PLIST" ]] || { echo "Not found: $PLIST"; exit 1; }
    [[ -f "$BACKUP" ]] || cp -p "$PLIST" "$BACKUP"
    stop_agent
    "$PB" -c "Set :RunAtLoad false" "$PLIST"
    "$PB" -c "Set :KeepAlive false" "$PLIST"
    plutil -lint "$PLIST"
    echo "Applied. Backup at $BACKUP"
    ;;
  restore)
    need_root
    [[ -f "$BACKUP" ]] || { echo "No backup found at $BACKUP"; exit 1; }
    stop_agent
    cp -p "$BACKUP" "$PLIST"
    plutil -lint "$PLIST"
    echo "Restored original plist."
    ;;
  status)
    plutil -p "$PLIST"
    ;;
  *)
    echo "Usage: sudo $0 [apply|restore|status]"; exit 1
    ;;
esac
