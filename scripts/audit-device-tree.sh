#!/usr/bin/env bash
set -euo pipefail

TREE_DIR="${1:-device/samsung/cooper}"

if [[ ! -d "$TREE_DIR" ]]; then
  echo "Device tree not found: $TREE_DIR" >&2
  echo "Pass the path to a checked-out GT-S5830 device tree." >&2
  exit 2
fi

echo "Auditing candidate device tree: $TREE_DIR"
echo
echo "Identity and build configuration references:"
grep -RInE 'cooperve|GT-S5830i|GT-S5830|TARGET_DEVICE|TARGET_ARCH|TARGET_BOARD_PLATFORM|BOARD_BOOTIMAGE_PARTITION_SIZE|BOARD_RECOVERYIMAGE_PARTITION_SIZE|BOARD_SYSTEMIMAGE_PARTITION_SIZE' \
  "$TREE_DIR" --exclude-dir=.git || true

echo
echo "Potential proprietary file references:"
grep -RInE 'proprietary|vendor/|extract-files|unzip-files' "$TREE_DIR" \
  --exclude-dir=.git || true

echo
echo "Review every result manually. This script is a triage aid, not a compatibility certification."
