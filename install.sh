#!/bin/zsh
# =============================================================================
# install.sh — AutoSparsebundleScript Installer
# =============================================================================

set -e

BOLD='\033[1m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
RED='\033[0;31m'
RESET='\033[0m'

SCRIPT_DIR="${0:A:h}"

echo ""
echo "${BOLD}=== AutoSparsebundleScript — Installer ===${RESET}"
echo ""

# --- Collect configuration ---

echo "${YELLOW}What is the exact name of your external disk (as it appears in /Volumes)?${RESET}"
echo "  Example: MyDrive, SSD-Backup, Seagate"
echo -n "  Disk name: "
read DISK_NAME

echo ""
echo "${YELLOW}What is the name of your .sparsebundle file (without the extension)?${RESET}"
echo "  Example: MacData, Backup, TimeMachine"
echo -n "  Bundle name: "
read BUNDLE_NAME

USERNAME=$(whoami)
HOME_DIR="/Users/$USERNAME"
BIN_DIR="$HOME_DIR/bin"
PLIST_NAME="com.auto.mountsparse.plist"
SCRIPT_NAME="mount-sparsebundle.sh"
LAUNCH_AGENTS="$HOME_DIR/Library/LaunchAgents"

echo ""
echo "${BOLD}Installation summary:${RESET}"
echo "  External disk:    /Volumes/$DISK_NAME"
echo "  Sparsebundle:     /Volumes/$DISK_NAME/$BUNDLE_NAME.sparsebundle"
echo "  Mount script:     $BIN_DIR/$SCRIPT_NAME"
echo "  LaunchAgent:      $LAUNCH_AGENTS/$PLIST_NAME"
echo ""
echo -n "Confirm installation? [y/N] "
read CONFIRM

if [[ "$CONFIRM" != "y" && "$CONFIRM" != "Y" ]]; then
  echo "Installation cancelled."
  exit 0
fi

# --- Installation ---

echo ""
echo "→ Creating $BIN_DIR..."
mkdir -p "$BIN_DIR"

echo "→ Installing mount script..."
sed \
  -e "s|__DISCO_NOME__|$DISK_NAME|g" \
  -e "s|__BUNDLE_NOME__|$BUNDLE_NAME|g" \
  "$SCRIPT_DIR/$SCRIPT_NAME" > "$BIN_DIR/$SCRIPT_NAME"
chmod +x "$BIN_DIR/$SCRIPT_NAME"

echo "→ Installing LaunchAgent..."
mkdir -p "$LAUNCH_AGENTS"
sed \
  -e "s|__USERNAME__|$USERNAME|g" \
  -e "s|__DISCO_NOME__|$DISK_NAME|g" \
  "$SCRIPT_DIR/$PLIST_NAME" > "$LAUNCH_AGENTS/$PLIST_NAME"

echo "→ Loading LaunchAgent..."
launchctl unload "$LAUNCH_AGENTS/$PLIST_NAME" 2>/dev/null || true
launchctl load "$LAUNCH_AGENTS/$PLIST_NAME"

# --- Verification ---

echo ""
if launchctl list | grep -q "com.auto.mountsparse"; then
  echo "${GREEN}✓ Installation complete!${RESET}"
  echo ""
  echo "  The sparsebundle will be mounted automatically:"
  echo "    • At login"
  echo "    • When the disk '$DISK_NAME' is connected"
  echo ""
  echo "  Logs available at:"
  echo "    /tmp/mount_sparsebundle.log"
  echo "    /tmp/mount_sparsebundle_error.log"
else
  echo "${RED}✗ Something went wrong. Check the logs:${RESET}"
  echo "  cat /tmp/mount_sparsebundle_error.log"
  exit 1
fi
