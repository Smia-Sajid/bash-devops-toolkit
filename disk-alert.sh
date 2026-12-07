#!/usr/bin/env bash
# disk-alert.sh — check disk usage and warn when it passes a threshold.
# Usage: ./disk-alert.sh [mount-point] [threshold-percent]
# Example: ./disk-alert.sh / 80
# Exit 0 = OK, 1 = usage error, 2 = over threshold.
set -u
MOUNT="${1:-/}"
THRESHOLD="${2:-80}"
if ! [[ "$THRESHOLD" =~ ^[0-9]+$ ]] || [ "$THRESHOLD" -gt 100 ]; then
  echo "Usage: $0 [mount-point] [threshold-percent 0-100]" >&2
  exit 1
fi
USAGE=$(df -P "$MOUNT" 2>/dev/null | awk 'NR==2 {gsub(/%/,"",$5); print $5}')
if [ -z "$USAGE" ]; then
  echo "Cannot read disk usage for $MOUNT" >&2
  exit 1
fi
echo "Disk usage on $MOUNT: ${USAGE}% (threshold ${THRESHOLD}%)"
if [ "$USAGE" -ge "$THRESHOLD" ]; then
  echo "WARNING: disk usage on $MOUNT is ${USAGE}%, over the ${THRESHOLD}% threshold" >&2
  exit 2
fi
echo "OK"
