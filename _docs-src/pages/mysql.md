title: MySQL and MariaDB
desc: Monitor MySQL, MariaDB and Percona Server with AtyaDB Sight: read-only user, performance_schema and what is collected.

Works with MySQL, MariaDB, Percona Server and Aurora MySQL. For managed services, use the [managed-service script](cloud.html#mysql).

## Create the monitoring user

Change the password, and replace `%` with the hub's address if you can:

{{script:mysql_monitoring_user.sql:sql}}

!!! note "About SELECT ON *.*"
    The default grant lets the account read table data, because `EXPLAIN` and size reporting need it. The script includes a tighter alternative. With it, sizes of unreadable schemas are hidden, and you grant `SELECT` only on the schemas whose queries you want explained.

## Turn on statement statistics

The hub reads statement digests from `performance_schema`. MySQL has it on by default. MariaDB has it off, so add this to the server configuration and restart:

```ini
[mysqld]
performance_schema = ON
```

## Add it to the hub

Choose **MySQL**, **MariaDB** or **Percona Server**, then enter the host, port 3306 and user `dbpulse`.

## What is collected

| Area | Source |
|---|---|
| Activity and waits | Process list and `performance_schema` |
| Blocking | InnoDB row locks, metadata locks and the latest deadlock report |
| Statements | `events_statements_summary_by_digest` |
| Replication | Replica status per channel, Group Replication, Galera |
| Backups | XtraBackup and MySQL Enterprise Backup history, binary log retention |
| Schema history | Tables, columns, indexes, views and routines |

!!! note "Statement samples can contain real values"
    The hub keeps one sample per statement, because `EXPLAIN` needs real values. If your SQL text may contain sensitive data, turn samples off under **Settings → Preferences**.
