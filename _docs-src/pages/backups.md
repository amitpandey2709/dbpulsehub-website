title: Backups
desc: Track backup coverage and recovery point risk with AtyaDB Sight, and report runs from pgBackRest, XtraBackup or mongodump.

**Backups** shows the latest full, differential and log backup for each database, and the **worst RPO**: the longest period without a restore point.

![Backup coverage](img/backups.webp)

The hub does not take, restore or test backups. It reads what the database records, and accepts reports from your backup jobs.

## What is detected

| Engine | Found automatically | Report it yourself |
|---|---|---|
| PostgreSQL | WAL archiving | Base backups |
| MySQL, MariaDB | XtraBackup history, MySQL Enterprise Backup, binary logs | `mysqldump` and others |
| MongoDB | Oplog window | `mongodump` and snapshots |
| Redis | RDB and AOF | Copies stored elsewhere |
| SQL Server | Everything in `msdb` | |
| Oracle | RMAN jobs | |
| CockroachDB | Backup jobs and schedules | |
| ClickHouse | `BACKUP` history | |

Cloud provider snapshots cannot be seen from inside the database.

## When a database needs attention

- It has no full backup, or the latest is more than 8 days old.
- Its newest restore point is more than 26 hours old.
- Its worst RPO is over 24 hours.
- The latest run failed, or WAL archiving is failing.
- Its only copies are on the database server itself.

You can change these limits in [Configuration](configuration.html#backup-monitoring).

## Report runs from your backup tool

Post each run to the API at the end of your backup job:

```bash
curl -X POST $HUB/api/backups \
  -H "Authorization: Bearer $DBPULSE_API_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
        "server": "orders-pg-01",
        "backup_id": "orders-2026-12-24",
        "type": "full",
        "status": "ok",
        "started_at": "2026-12-24T01:00:00Z",
        "finished_at": "2026-12-24T01:25:00Z",
        "size_bytes": 48318382080,
        "tool": "pgbackrest",
        "location": "s3://company-backups/orders"
      }'
```

`type` is `full`, `differential`, `incremental`, `log` or `snapshot`. `status` is `ok`, `failed` or `running`. If you leave out `database`, the run covers the whole instance. A run with the same `backup_id` is updated, not added twice. To try a single report by hand, select **Record backup** on the page.
