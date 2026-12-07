#!/usr/bin/env bash
# backup.sh — tar-gzip a directory with a timestamp, keep the newest 5.
# Usage: ./backup.sh <directory-to-back-up> [backup-dir]
# Example: ./backup.sh ./my-app ./backups
# Exit 0 = done, 1 = usage/source error.
set -u
SRC="${1:-}"
DEST="${2:-./backups}"
KEEP=5
if [ -z "$SRC" ] || [ ! -d "$SRC" ]; then
  echo "Usage: $0 <directory-to-back-up> [backup-dir]" >&2
  exit 1
fi
mkdir -p "$DEST"
NAME=$(basename "$SRC")
STAMP=$(date +%Y%m%d-%H%M%S)
ARCHIVE="$DEST/${NAME}-${STAMP}.tar.gz"
tar -czf "$ARCHIVE" -C "$(dirname "$SRC")" "$NAME"
echo "Backup created: $ARCHIVE"
# Rotation: keep only the newest $KEEP archives for this source.
ls -t "$DEST/${NAME}-"*.tar.gz 2>/dev/null | tail -n +$((KEEP + 1)) | xargs -r rm --
echo "Kept newest $KEEP backup(s) for $NAME"
