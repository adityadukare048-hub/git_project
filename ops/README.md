# Linux Operations, Backup & Restore (`ops/`)

Simple Bash scripts for the **Parcel Dispatch and Delivery Tracker** project.
Works on **Ubuntu/Debian/WSL** and **Termux (Android)** without needing root.

## Files
- `config.sh` — folder paths, DB name, retention days, disk warning %
- `scripts/backup.sh` — makes a timestamped `.tar.gz` backup + `.sha256` checksum (uses `sqlite3 .backup` if a SQLite DB is present)
- `scripts/restore.sh` — lists backups, verifies checksum first, extracts to a folder, checks SQLite integrity
- `scripts/health_check.sh` — checks OS, uptime, disk usage, memory, folder sizes, backup count, and DB integrity
- `scripts/cleanup.sh` — deletes backups older than `KEEP_DAYS` (default 7), always keeps the newest one
- `scripts/test_demo.sh` — runs an end-to-end test using temporary sample data
- `team_questions.md` — questions to ask teammates before connecting the real app data

## Setup
Ubuntu / Debian / WSL:
```bash
sudo apt install -y bash tar gzip coreutils sqlite3
```

Termux (Android):
```bash
pkg install -y bash tar gzip coreutils sqlite cronie
```

Make scripts executable:
```bash
chmod +x ops/scripts/*.sh
```

## Quick Run
```bash
./ops/scripts/test_demo.sh                    # full test with sample data
./ops/scripts/backup.sh                       # backup ops/data/
./ops/scripts/restore.sh --list               # list backups
./ops/scripts/restore.sh latest               # restore newest backup into ops/restored/
./ops/scripts/restore.sh latest ops/data      # restore back into ops/data/
./ops/scripts/health_check.sh                 # check system & backup status
./ops/scripts/cleanup.sh 7                    # remove backups older than 7 days
```

## Example Cron Job (Optional)
Run `crontab -e` and add:
```cron
0 2 * * * /path/to/git_project/ops/scripts/backup.sh
0 3 * * 0 /path/to/git_project/ops/scripts/cleanup.sh 7
```
*(In Termux, start cron with `crond` after installing `cronie`.)*
