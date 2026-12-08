#!/usr/bin/env bash
# test_toolkit.sh — smoke tests for the four scripts. No network, no root.
# Usage: ./tests/test_toolkit.sh
set -u
cd "$(dirname "$0")/.."
PASS=0; FAIL=0
check() { # check <name> <expected-exit> <actual-exit>
  if [ "$2" -eq "$3" ]; then PASS=$((PASS+1)); echo "PASS: $1";
  else FAIL=$((FAIL+1)); echo "FAIL: $1 (expected exit $2, got $3)"; fi
}
./disk-alert.sh / 99 >/dev/null 2>&1; check "disk-alert under threshold exits 0" 0 $?
./disk-alert.sh / 0 >/dev/null 2>&1; check "disk-alert over threshold exits 2" 2 $?
./disk-alert.sh / notanumber >/dev/null 2>&1; check "disk-alert bad threshold exits 1" 1 $?
TMP=$(mktemp -d)
printf 'INFO start\nERROR boom\nINFO ok\nCRITICAL fail\n' > "$TMP/app.log"
./log-scan.sh "$TMP/app.log" 10 >/dev/null 2>&1; check "log-scan finds errors, exits 2" 2 $?
printf 'INFO all good\n' > "$TMP/clean.log"
./log-scan.sh "$TMP/clean.log" 10 >/dev/null 2>&1; check "log-scan clean log exits 0" 0 $?
./log-scan.sh "$TMP/missing.log" 10 >/dev/null 2>&1; check "log-scan missing file exits 1" 1 $?
mkdir -p "$TMP/data"; echo hello > "$TMP/data/file.txt"
./backup.sh "$TMP/data" "$TMP/backups" >/dev/null 2>&1; check "backup creates archive, exits 0" 0 $?
COUNT=$(ls "$TMP/backups"/*.tar.gz 2>/dev/null | wc -l)
if [ "$COUNT" -eq 1 ]; then PASS=$((PASS+1)); echo "PASS: backup archive exists";
else FAIL=$((FAIL+1)); echo "FAIL: backup archive exists (found $COUNT)"; fi
for i in 1 2 3 4 5 6 7; do ./backup.sh "$TMP/data" "$TMP/backups" >/dev/null 2>&1; sleep 1; done
COUNT=$(ls "$TMP/backups"/*.tar.gz 2>/dev/null | wc -l)
if [ "$COUNT" -eq 5 ]; then PASS=$((PASS+1)); echo "PASS: backup rotation keeps 5";
else FAIL=$((FAIL+1)); echo "FAIL: backup rotation keeps 5 (found $COUNT)"; fi
./health-check.sh 100 >/dev/null 2>&1; check "health-check under threshold exits 0" 0 $?
./health-check.sh 0 >/dev/null 2>&1; check "health-check over threshold exits 2" 2 $?
./health-check.sh notanumber >/dev/null 2>&1; check "health-check bad threshold exits 1" 1 $?
./health-check.sh 100 2>/dev/null | grep -q "Uptime:"; check "health-check prints uptime" 0 $?
rm -rf "$TMP"
echo "---"
echo "$PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
