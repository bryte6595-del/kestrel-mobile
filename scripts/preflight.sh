#!/usr/bin/env bash
set -euo pipefail

echo "Kestrel Mobile non-destructive preflight"
echo "Target: Samsung Galaxy Ace GT-S5830 (cooper)"
echo

for cmd in git repo java python2 python; do
  if command -v "$cmd" >/dev/null 2>&1; then
    printf 'FOUND  %-8s %s\n' "$cmd" "$(command -v "$cmd")"
  else
    printf 'MISSING %-8s\n' "$cmd"
  fi
done

echo
echo "Disk space:"
df -h .
echo
echo "Memory:"
if [[ -r /proc/meminfo ]]; then
  grep -E '^(MemTotal|MemAvailable|SwapTotal):' /proc/meminfo || true
else
  echo "Unavailable"
fi

echo
echo "This script does not install packages, sync sources, build images or touch a phone."
