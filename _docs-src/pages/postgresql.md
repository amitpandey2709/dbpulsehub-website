title: PostgreSQL
desc: Monitor PostgreSQL with DB Pulse Hub: read-only role, pg_stat_statements, EXPLAIN access and what is collected.

Works with PostgreSQL 10 and later, including Aurora PostgreSQL, EDB and TimescaleDB. For RDS, Azure and Cloud SQL, use the [managed-service script](cloud.html#postgresql).

## Create the monitoring role

Run as a superuser, and change the password first:

{{script:postgresql_monitoring_user.sql:sql}}

`pg_monitor` gives access to settings and statistics, not to your tables.

## Turn on statement statistics

Without `pg_stat_statements` the hub cannot rank your queries.

1. Add it to `postgresql.conf`, keeping any libraries already listed:

    ```ini
    shared_preload_libraries = 'pg_stat_statements'
    ```

2. Restart PostgreSQL.
3. In the database the hub connects to, run:

    ```sql
    CREATE EXTENSION IF NOT EXISTS pg_stat_statements;
    ```

## Optional: allow execution plans

`EXPLAIN` needs `SELECT` on the tables in the statement. On PostgreSQL 14 and later you can grant it for everything:

```sql
GRANT pg_read_all_data TO dbpulse;
```

This lets the account read table data, so decide whether your policy allows it. Everything except plans works without it.

## Add it to the hub

Choose **PostgreSQL** and enter the host, port 5432, user `dbpulse` and a database name. To see objects in several databases, make sure the role can connect to each one.

## What is collected

| Area | Source |
|---|---|
| Activity, waits and blocking | `pg_stat_activity`, `pg_blocking_pids` |
| Statements | `pg_stat_statements` |
| Replication | `pg_stat_replication`, replication slots, standby replay delay |
| Backups | WAL archiving from `pg_stat_archiver`. [Report base backups](backups.html#report-runs-from-your-backup-tool) yourself, because PostgreSQL keeps no record of them |
| Schema history | Tables, columns, indexes, views and functions |
