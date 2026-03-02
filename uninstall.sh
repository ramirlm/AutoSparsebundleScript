#!/bin/zsh
# =============================================================================
# uninstall.sh — AutoSparsebundleScript Uninstaller
# =============================================================================

BOLD='\033[1m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
RESET='\033[0m'

USERNAME=$(whoami)
SCRIPT="$HOME/bin/mount-sparsebundle.sh"
PLIST="$HOME/Library/LaunchAgents/com.auto.mountsparse.plist"

echo ""
echo "${BOLD}=== AutoSparsebundleScript — Uninstaller ===${RESET}"
echo ""
echo -n "${YELLOW}Are you sure you want to uninstall? [y/N] ${RESET}"
read CONFIRM

if [[ "$CONFIRM" != "y" && "$CONFIRM" != "Y" ]]; then
  echo "Cancelled."
  exit 0
fi

echo ""
echo "→ Unloading LaunchAgent..."
launchctl unload "$PLIST" 2>/dev/null || true

echo "→ Removing files..."
rm -f "$PLIST"
rm -f "$SCRIPT"

echo ""
echo "${GREEN}✓ Uninstalled successfully.${RESET}"
echo "  The sparsebundle will no longer be mounted automatically."
echo "  The sparsebundle file itself was NOT deleted."
