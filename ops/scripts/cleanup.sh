#!/usr/bin/env bash
# Deletes backups older than KEEP_DAYS (default 7), but always keeps the newest backup.
# Usage: ./ops/scripts/cleanup.sh [days]

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../config.sh"

DAYS="${1:-$KEEP_DAYS}"
mkdir -p "$BACKUP_DIR" "$LOG_DIR"

# Find the newest backup so we never delete it by mistake
LATEST="$(ls -1t "$BACKUP_DIR"/backup_*.tar.gz 2>/dev/null | head -n 1 || true)"
DELETED=0

while IFS= read -r file; do
  [ -z "$file" ] && continue
  if [ "$file" = "$LATEST" ]; then
    echo "Skipping latest backup: $(basename "$file")"
    continue
  fi
  rm -f "$file" "$file.sha256"
  MSG="$(date +"%Y-%m-%d %H:%M:%S") | CLEANUP | deleted $(basename "$file")"
  echo "$MSG" | tee -a "$LOG_FILE"
  DELETED=$((DELETED + 1))
done < <(find "$BACKUP_DIR" -maxdepth 1 -name "backup_*.tar.gz" -mtime +"$DAYS")

echo "Cleanup done. Deleted $DELETED backup(s) older than $DAYS day(s)."
