title: ClickHouse
desc: Monitor ClickHouse with AtyaDB Sight: read-only settings profile and what is collected.

Works with ClickHouse 23.3 and later, ClickHouse Cloud, Altinity.Cloud and Aiven for ClickHouse.

## Create the monitoring user

Run with `clickhouse-client` as a user that may manage access. On a cluster, add `ON CLUSTER '<name>'` to each statement.

{{script:clickhouse_monitoring_user.sql:sql}}

## Optional: allow execution plans

```sql
GRANT SELECT ON shop.* TO dbpulse;
```

The hub needs this to run `EXPLAIN` on queries against those tables. It lets the account read them.

## Add it to the hub

Use the HTTP interface: port 8123, or 8443 for HTTPS. The native protocol on port 9000 is not used. Register each replica you want to see.

## What is collected

| Area | Source |
|---|---|
| Activity | `system.processes`, merges and mutations |
| Statements | `system.query_log`, which is on by default |
| Storage health | Parts per partition, detached parts, disk space, stuck mutations |
| Replication | `system.replicas`, queue, delay and the Keeper session |
| Backups | `system.backup_log` or `system.backups` |
