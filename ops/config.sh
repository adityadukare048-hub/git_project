#!/usr/bin/env bash
# Shared paths and settings for all ops scripts.
# Change these paths once your team decides where the real app data lives.

OPS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

DATA_DIR="${DATA_DIR:-$OPS_DIR/data}"
BACKUP_DIR="${BACKUP_DIR:-$OPS_DIR/backups}"
RESTORE_DIR="${RESTORE_DIR:-$OPS_DIR/restored}"
LOG_DIR="${LOG_DIR:-$OPS_DIR/logs}"
LOG_FILE="${LOG_FILE:-$LOG_DIR/ops.log}"

# Name of the SQLite database inside DATA_DIR (optional)
DB_NAME="${DB_NAME:-parcels.db}"
DB_FILE="$DATA_DIR/$DB_NAME"

# Delete backups older than this many days in cleanup.sh
KEEP_DAYS="${KEEP_DAYS:-7}"

# Warn in health_check.sh if disk usage reaches this percent
DISK_WARN="${DISK_WARN:-80}"
