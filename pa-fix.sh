#!/bin/bash
# pa-fix: disable GlobalProtect PanGPA auto-start/keep-alive on macOS
# Usage: sudo ./pa-fix.sh [apply|restore|status|server [portal]]
set -euo pipefail

PLIST="/Library/LaunchAgents/com.paloaltonetworks.gp.pangpa.plist"
BACKUP="${PLIST}.bak"
SETTINGS="/Library/Preferences/com.paloaltonetworks.GlobalProtect.settings.plist"
DEFAULT_PORTAL="vpn.hms.harvard.edu"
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
  server)
    need_root
    PORTAL="${2:-$DEFAULT_PORTAL}"
    if [[ -f "$SETTINGS" && ! -f "${SETTINGS}.bak" ]]; then
      cp -p "$SETTINGS" "${SETTINGS}.bak"
    fi
    KEY=":Palo\\ Alto\\ Networks"
    "$PB" -c "Add ${KEY} dict" "$SETTINGS" 2>/dev/null || true
    "$PB" -c "Add ${KEY}:GlobalProtect dict" "$SETTINGS" 2>/dev/null || true
    "$PB" -c "Add ${KEY}:GlobalProtect:PanSetup dict" "$SETTINGS" 2>/dev/null || true
    "$PB" -c "Set ${KEY}:GlobalProtect:PanSetup:Portal $PORTAL" "$SETTINGS" 2>/dev/null \
      || "$PB" -c "Add ${KEY}:GlobalProtect:PanSetup:Portal string $PORTAL" "$SETTINGS"
    plutil -lint "$SETTINGS"
    echo "Portal set to $PORTAL. Quit and reopen GlobalProtect to pick it up."
    ;;
  status)
    plutil -p "$PLIST"
    [[ -f "$SETTINGS" ]] && plutil -p "$SETTINGS" || true
    ;;
  *)
    echo "Usage: sudo $0 [apply|restore|status|server [portal]]"; exit 1
    ;;
esac
