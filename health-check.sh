#!/usr/bin/env bash
# health-check.sh — one-line system health snapshot for a quick pre-deploy check.
# Usage: ./health-check.sh [memory-threshold-percent]
# Example: ./health-check.sh 90
# Prints uptime, load average, memory usage and disk usage for /.
# Exit 0 = OK, 1 = usage error, 2 = memory usage over threshold.
set -u
THRESHOLD="${1:-90}"
if ! [[ "$THRESHOLD" =~ ^[0-9]+$ ]] || [ "$THRESHOLD" -gt 100 ]; then
  echo "Usage: $0 [memory-threshold-percent 0-100]" >&2
  exit 1
fi
echo "Uptime: $(uptime -p 2>/dev/null || uptime)"
echo "Load average: $(uptime | awk -F'load average:' '{print $2}' | xargs)"
MEM_TOTAL=$(free -m 2>/dev/null | awk '/^Mem:/ {print $2}')
MEM_USED=$(free -m 2>/dev/null | awk '/^Mem:/ {print $3}')
if [ -z "$MEM_TOTAL" ] || [ "$MEM_TOTAL" -eq 0 ]; then
  echo "Cannot read memory usage" >&2
  exit 1
fi
MEM_PCT=$((MEM_USED * 100 / MEM_TOTAL))
echo "Memory: ${MEM_USED}MB / ${MEM_TOTAL}MB (${MEM_PCT}%, threshold ${THRESHOLD}%)"
DISK=$(df -P / 2>/dev/null | awk 'NR==2 {print $5}')
echo "Disk usage on /: ${DISK:-unknown}"
if [ "$MEM_PCT" -ge "$THRESHOLD" ]; then
  echo "WARNING: memory usage is ${MEM_PCT}%, over the ${THRESHOLD}% threshold" >&2
  exit 2
fi
echo "OK"
