#!/usr/bin/env bash
# Takes a timestamped tar.gz backup of DATA_DIR and saves a SHA-256 checksum.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../config.sh"

# Make sure output folders exist
mkdir -p "$BACKUP_DIR" "$LOG_DIR"

if [ ! -d "$DATA_DIR" ]; then
  echo "Error: data folder not found: $DATA_DIR" >&2
  exit 1
fi

STAMP="$(date +"%Y%m%d_%H%M%S")"
ARCHIVE_NAME="backup_${STAMP}.tar.gz"
ARCHIVE_PATH="$BACKUP_DIR/$ARCHIVE_NAME"

# Stage a copy in a temp folder so the live DB isn't modified while zipping
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

cp -a "$DATA_DIR/." "$TMP_DIR/"

# If SQLite DB exists, take a safe consistent snapshot using sqlite3 .backup
if [ -f "$DB_FILE" ]; then
  if command -v sqlite3 >/dev/null 2>&1; then
    rm -f "$TMP_DIR/$DB_NAME" "$TMP_DIR/$DB_NAME-wal" "$TMP_DIR/$DB_NAME-shm"
    sqlite3 "$DB_FILE" ".backup '$TMP_DIR/$DB_NAME'"
  else
    echo "Warning: sqlite3 not installed, using plain file copy for $DB_NAME" >&2
  fi
fi

# Create compressed backup archive and checksum file (store filename only)
tar -czf "$ARCHIVE_PATH" -C "$TMP_DIR" .
(cd "$BACKUP_DIR" && sha256sum "$ARCHIVE_NAME" > "$ARCHIVE_NAME.sha256")

SIZE="$(du -h "$ARCHIVE_PATH" | cut -f1)"
MSG="$(date +"%Y-%m-%d %H:%M:%S") | BACKUP | $ARCHIVE_NAME | size=$SIZE"
echo "$MSG" | tee -a "$LOG_FILE"
