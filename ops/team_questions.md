# Questions for the Team (Linux Ops, Backup & Restore)

I've already made the basic backup, restore, health check, and cleanup scripts locally inside `ops/`.
Before I connect them to the real app and push to GitHub, please confirm these points:

## Quick message to paste in the group chat
```text
Hey guys, I finished the basic Linux ops + backup & restore scripts locally for our Parcel Dispatch & Delivery Tracker project.
Before I push it and hook it up to the real app, quick questions:
1. Where will we run/demo it — Ubuntu/WSL, Termux (Android), or a laptop VM?
2. Which database are we using — SQLite, MySQL, PostgreSQL, Firebase, or CSV/JSON files?
3. What folders/files need backup besides the DB (e.g. parcel CSVs, delivery proof photos, configs, logs)?
4. How long should we keep old backups (default is 7 days)?
5. Where should we store a second copy of backups (pendrive / Google Drive / another laptop)?
6. Should I push my branch (`ops/backup-restore-module`) to GitHub now, and can we delete the empty file `Linux operations backup and restore `?
```

## Once they reply
Just update `DATA_DIR`, `BACKUP_DIR`, `DB_NAME`, and `KEEP_DAYS` in `ops/config.sh`.
