title: Backups and restore drills
desc: Scheduled backups per engine, where the file is written, per-backup limits, and restore drills that prove a backup can be recovered.

AtyaDB Control can run scheduled backups and prove they work with restore drills. A backup you have never restored is a hope, not a plan — so test one before you rely on it.

## Scheduled backups

Set a backup **policy** per server: the type, the schedule, the folder and the window it may run in.

- **SQL Server** writes its own backup file, server-side.
- For **PostgreSQL, MySQL, MariaDB and MongoDB**, the file is saved where AtyaDB Control runs, using each engine's own tooling.
- Each backup has its own **time limit** (default 12 hours) so a stuck job cannot run forever.
- A completed backup is checked to confirm the written file is **complete**.

!!! warning "Always test a restore"
    A backup is only as good as your last successful restore. Use a restore drill, or restore to a spare server, before you depend on it.

## Restore drills

A restore drill stands up a throwaway target, restores the chosen backup into it, checks the result and tears it down — so you learn whether the backup can actually be recovered, and roughly how long it takes, without touching production.

## Policies and retention

The backup policy controls the folder, the allowed window and the backup type, and these are honoured on every run. Keep backups off the database host where you can, and apply your own retention to the destination.

## Across engines

| Engine | Where the file is written |
| --- | --- |
| SQL Server | The server writes its own backup file |
| PostgreSQL | Where AtyaDB Control runs |
| MySQL / MariaDB | Where AtyaDB Control runs |
| MongoDB | Where AtyaDB Control runs |

Backups and restores run through an executor login you control and are recorded in the [audit log](control-admin.html#audit-log).
