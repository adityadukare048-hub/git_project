#!/usr/bin/env bash
# Basic Linux system and backup health check (works on Ubuntu and Termux).

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../config.sh"

mkdir -p "$BACKUP_DIR" "$LOG_DIR"
STATUS=0

echo "=== Health Check: $(date +"%Y-%m-%d %H:%M:%S") ==="
echo "OS      : $(uname -sr)"
echo "Uptime  : $(uptime -p 2>/dev/null || uptime)"

# Disk usage check
DISK_PCT="$(df -P "$BACKUP_DIR" | awk 'NR==2 {gsub(/%/,"",$5); print $5}')"
DISK_FREE="$(df -Ph "$BACKUP_DIR" | awk 'NR==2 {print $4}')"
echo "Disk    : ${DISK_PCT}% used (${DISK_FREE} free)"
if [ "$DISK_PCT" -ge "$DISK_WARN" ]; then
  echo "WARNING : Disk usage is at or above ${DISK_WARN}%!"
  STATUS=1
fi

# Memory info (free -h on Linux/Termux, fallback to /proc/meminfo)
if command -v free >/dev/null 2>&1; then
  echo "Memory  :"
  free -h | sed 's/^/  /'
elif [ -r /proc/meminfo ]; then
  echo "Memory  : $(grep -E 'MemTotal|MemAvailable' /proc/meminfo | tr '\n' ' ')"
fi

# Folder sizes
[ -d "$DATA_DIR" ] && echo "Data sz : $(du -sh "$DATA_DIR" | cut -f1) ($DATA_DIR)"
echo "Bkp sz  : $(du -sh "$BACKUP_DIR" | cut -f1) ($BACKUP_DIR)"

# Backup count & latest file
BKP_COUNT="$(find "$BACKUP_DIR" -maxdepth 1 -name "backup_*.tar.gz" | wc -l | tr -d ' ')"
echo "Backups : $BKP_COUNT file(s)"
if [ "$BKP_COUNT" -eq 0 ]; then
  echo "WARNING : No backups found yet!"
  STATUS=1
else
  LATEST="$(ls -1t "$BACKUP_DIR"/backup_*.tar.gz | head -n 1 | xargs basename)"
  echo "Latest  : $LATEST"
fi

# SQLite check if DB exists
if [ -f "$DB_FILE" ] && command -v sqlite3 >/dev/null 2>&1; then
  DB_CHECK="$(sqlite3 "$DB_FILE" "PRAGMA integrity_check;" || echo "failed")"
  echo "DB check: $DB_CHECK"
  if [ "$DB_CHECK" != "ok" ]; then
    echo "WARNING : SQLite database check failed!"
    STATUS=1
  fi
fi

exit "$STATUS"
