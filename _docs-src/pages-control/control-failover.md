title: Failover and switchovers
desc: Planned switchovers and emergency failovers that check prerequisites first, never leave two primaries, and pause for the steps your team does on the servers.

AtyaDB Control can move the primary role between servers — a planned **switchover**, or an emergency **failover**. Both check before they act, and both need two approvals.

## Planned switchovers

A switchover moves the primary role on purpose, with no data loss.

- **It compares before it moves.** On MySQL and MariaDB, a switchover stops if a replica holds transactions or databases the primary does not have.
- **It waits for your team.** It pauses at each step you do on the servers and continues when you confirm.
- **You can stop part-way.** Cancel a paused operation and see what was already done and what to check.

Planned switchovers were tested on real **MySQL 8.4** and **MariaDB 11.8** servers.

## Emergency failover

A failover promotes a replica when the primary is lost.

- It **never leaves two primaries**, and never drops changes a replica already received: it waits for the old primary to be off or read-only and for received changes to be applied.
- On **PostgreSQL**, the rejoin of the old primary is driven with `pg_rewind` (using data checksums or `wal_log_hints`), with a `pg_basebackup` fallback.

Emergency failover is live-tested on **MariaDB 11.8**, **MySQL 8.4** and **PostgreSQL 16 and 17**.

!!! note "PostgreSQL clusters without AtyaDB Sight"
    AtyaDB Control recognises a PostgreSQL cluster from its own scans of the registered primary and replicas — you do not need AtyaDB Sight for failover to work.

!!! warning "Try it on a test system first"
    After two approvals, AtyaDB Control runs the steps it can and pauses for the ones your team does on the servers. Try switchovers and emergency failovers on a test system before you rely on them in production.
