#!/usr/bin/env bash
# log-scan.sh — count and show ERROR / CRITICAL lines in a log file.
# Usage: ./log-scan.sh <log-file> [lines-to-check]
# Example: ./log-scan.sh /var/log/app.log 500
# Exit 0 = no errors found, 2 = errors found, 1 = usage/file error.
set -u
LOG_FILE="${1:-}"
LINES="${2:-200}"
if [ -z "$LOG_FILE" ] || [ ! -f "$LOG_FILE" ]; then
  echo "Usage: $0 <log-file> [lines-to-check]" >&2
  exit 1
fi
MATCHES=$(tail -n "$LINES" "$LOG_FILE" | grep -Ei 'error|critical' || true)
COUNT=$(printf '%s' "$MATCHES" | grep -c . || true)
echo "Checked last $LINES lines of $LOG_FILE: $COUNT error/critical line(s)"
if [ "$COUNT" -gt 0 ]; then
  printf '%s\n' "$MATCHES"
  exit 2
fi
echo "No errors found"
