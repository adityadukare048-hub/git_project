#!/usr/bin/env bash
# Lists backups, checks SHA-256 integrity, and extracts a backup to a target folder.
# Usage:
#   ./ops/scripts/restore.sh --list
#   ./ops/scripts/restore.sh latest [target_dir]
#   ./ops/scripts/restore.sh backup_YYYYMMDD_HHMMSS.tar.gz [target_dir]

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../config.sh"

mkdir -p "$BACKUP_DIR" "$LOG_DIR"

ARG="${1:---list}"
TARGET_DIR="${2:-$RESTORE_DIR}"

if [ "$ARG" = "--list" ]; then
  echo "Available backups in $BACKUP_DIR:"
  ls -lh "$BACKUP_DIR"/backup_*.tar.gz 2>/dev/null || echo "  (no backups found)"
  exit 0
fi

# Resolve "latest" or plain filename
if [ "$ARG" = "latest" ]; then
  ARCHIVE_NAME="$(ls -1t "$BACKUP_DIR"/backup_*.tar.gz 2>/dev/null | head -n 1 | xargs -r basename)"
  if [ -z "$ARCHIVE_NAME" ]; then
    echo "Error: no backups found in $BACKUP_DIR" >&2
    exit 1
  fi
else
  ARCHIVE_NAME="$(basename "$ARG")"
fi

ARCHIVE_PATH="$BACKUP_DIR/$ARCHIVE_NAME"
CHECKSUM_FILE="$ARCHIVE_PATH.sha256"

if [ ! -f "$ARCHIVE_PATH" ] || [ ! -f "$CHECKSUM_FILE" ]; then
  echo "Error: backup or checksum file missing for $ARCHIVE_NAME" >&2
  exit 1
fi

# Verify checksum BEFORE restoring so corrupted files are rejected
echo "Checking integrity of $ARCHIVE_NAME..."
(cd "$BACKUP_DIR" && sha256sum -c "$ARCHIVE_NAME.sha256")

mkdir -p "$TARGET_DIR"
tar -xzf "$ARCHIVE_PATH" -C "$TARGET_DIR"

# Optional SQLite DB check after restore
if [ -f "$TARGET_DIR/$DB_NAME" ] && command -v sqlite3 >/dev/null 2>&1; then
  CHECK="$(sqlite3 "$TARGET_DIR/$DB_NAME" "PRAGMA integrity_check;")"
  if [ "$CHECK" != "ok" ]; then
    echo "Error: SQLite integrity check failed: $CHECK" >&2
    exit 1
  fi
  echo "SQLite integrity check: ok"
fi

MSG="$(date +"%Y-%m-%d %H:%M:%S") | RESTORE | $ARCHIVE_NAME -> $TARGET_DIR"
echo "$MSG" | tee -a "$LOG_FILE"
