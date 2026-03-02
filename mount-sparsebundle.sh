#!/bin/zsh
# =============================================================================
# mount-sparsebundle.sh
# Automatically mounts a sparsebundle when the external disk is detected.
# Configured by install.sh — do not edit the values below manually.
# =============================================================================

DISK_NAME="__DISCO_NOME__"
SPARSEBUNDLE_PATH="/Volumes/$DISK_NAME/__BUNDLE_NOME__.sparsebundle"

if [ -d "/Volumes/$DISK_NAME" ] && [ -e "$SPARSEBUNDLE_PATH" ]; then
  if mount | grep -q "__BUNDLE_NOME__"; then
    echo "$(date): __BUNDLE_NOME__ is already mounted, skipping"
  else
    hdiutil attach "$SPARSEBUNDLE_PATH" || true
    echo "$(date): Sparsebundle mounted from $DISK_NAME"
  fi
else
  echo "$(date): Disk $DISK_NAME or bundle not found"
fi
