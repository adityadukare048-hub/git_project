#!/usr/bin/env bash
# End-to-end demo test inside a temporary folder (does not touch your real files).

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEST_ROOT="$(mktemp -d)"
trap 'rm -rf "$TEST_ROOT"' EXIT

export DATA_DIR="$TEST_ROOT/data"
export BACKUP_DIR="$TEST_ROOT/backups"
export RESTORE_DIR="$TEST_ROOT/restored"
export LOG_DIR="$TEST_ROOT/logs"
export LOG_FILE="$LOG_DIR/ops.log"
export DB_NAME="parcels.db"

mkdir -p "$DATA_DIR"

echo "1) Creating sample parcel dispatch data..."
cat > "$DATA_DIR/dispatches.csv" <<'EOF'
tracking_id,sender,recipient,status
PCL-001,Pune Hub,Mumbai Hub,DELIVERED
PCL-002,Nashik Hub,Delhi Hub,IN_TRANSIT
PCL-003,Surat Hub,Bengaluru Hub,DISPATCHED
EOF
echo "default_hub=Pune Hub" > "$DATA_DIR/app.conf"

if command -v sqlite3 >/dev/null 2>&1; then
  sqlite3 "$DATA_DIR/parcels.db" <<'SQL'
CREATE TABLE parcels (id TEXT PRIMARY KEY, route TEXT, status TEXT);
INSERT INTO parcels VALUES ('PCL-001', 'Pune->Mumbai', 'DELIVERED');
INSERT INTO parcels VALUES ('PCL-002', 'Nashik->Delhi', 'IN_TRANSIT');
INSERT INTO parcels VALUES ('PCL-003', 'Surat->Bengaluru', 'DISPATCHED');
SQL
fi

echo "2) Running backup.sh..."
"$SCRIPT_DIR/backup.sh"

echo "3) Running health_check.sh..."
"$SCRIPT_DIR/health_check.sh"

echo "4) Simulating accidental data deletion..."
rm -rf "$DATA_DIR"/*

echo "5) Restoring latest backup into DATA_DIR..."
"$SCRIPT_DIR/restore.sh" latest "$DATA_DIR"

test -f "$DATA_DIR/dispatches.csv"
test -f "$DATA_DIR/app.conf"
if command -v sqlite3 >/dev/null 2>&1; then
  COUNT="$(sqlite3 "$DATA_DIR/parcels.db" "SELECT COUNT(*) FROM parcels;")"
  echo "Restored parcel rows: $COUNT"
  test "$COUNT" -eq 3
fi

echo "6) Testing corrupted backup rejection..."
LATEST_BKP="$(ls -1t "$BACKUP_DIR"/backup_*.tar.gz | head -n 1)"
cp "$LATEST_BKP" "$TEST_ROOT/bad_backup.tar.gz"
printf "X" >> "$TEST_ROOT/bad_backup.tar.gz"
mv "$TEST_ROOT/bad_backup.tar.gz" "$BACKUP_DIR/backup_20250101_000000.tar.gz"
cp "$LATEST_BKP.sha256" "$BACKUP_DIR/backup_20250101_000000.tar.gz.sha256"
sed -i 's/backup_.*\.tar\.gz/backup_20250101_000000.tar.gz/' "$BACKUP_DIR/backup_20250101_000000.tar.gz.sha256"

if "$SCRIPT_DIR/restore.sh" backup_20250101_000000.tar.gz "$TEST_ROOT/should_fail" >/dev/null 2>&1; then
  echo "FAIL: restore.sh accepted a corrupted backup!" >&2
  exit 1
else
  echo "PASS: restore.sh rejected corrupted backup."
fi

echo "7) Testing cleanup.sh (deletes backup older than 7 days, keeps latest)..."
touch -d "10 days ago" "$BACKUP_DIR/backup_20250101_000000.tar.gz"
"$SCRIPT_DIR/cleanup.sh" 7
test ! -f "$BACKUP_DIR/backup_20250101_000000.tar.gz"
test -f "$LATEST_BKP"

echo "ALL TESTS PASSED!"
