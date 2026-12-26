# Parcel Dispatch and Delivery Tracker (`git_project`)

Project repository for **Parcel Dispatch and Delivery Tracker**.

## Linux Operations, Backup & Restore

My module is in [`ops/`](ops/) — simple Bash scripts that work on **Ubuntu/WSL** and **Termux (Android)**:

- [`ops/scripts/backup.sh`](ops/scripts/backup.sh) — timestamped `.tar.gz` backup + SHA-256 checksum (with `sqlite3 .backup` support)
- [`ops/scripts/restore.sh`](ops/scripts/restore.sh) — list backups, verify checksum, and restore
- [`ops/scripts/health_check.sh`](ops/scripts/health_check.sh) — check disk, memory, uptime, latest backup, and DB integrity
- [`ops/scripts/cleanup.sh`](ops/scripts/cleanup.sh) — remove backups older than `N` days while keeping the latest
- [`ops/scripts/test_demo.sh`](ops/scripts/test_demo.sh) — end-to-end test using sample parcel data

Run the demo test:
```bash
chmod +x ops/scripts/*.sh
./ops/scripts/test_demo.sh
```

See [`ops/README.md`](ops/README.md) for usage and [`ops/team_questions.md`](ops/team_questions.md) for open team questions.
