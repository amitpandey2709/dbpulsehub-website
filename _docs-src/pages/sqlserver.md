title: SQL Server
desc: Monitor SQL Server, Azure SQL and RDS for SQL Server with DB Pulse Hub: least-privilege login and what is collected.

Works with SQL Server 2016 and later on Windows and Linux, Azure SQL Database, Azure SQL Managed Instance and Amazon RDS. No ODBC driver is needed.

## Create the monitoring login

Run as a sysadmin on **every instance**. In an Always On availability group, that means every replica, because logins belong to the instance.

{{script:mssql_monitoring_user.sql:sql}}

The login can read server state and metadata. It cannot read table data and needs no `sysadmin`, `db_owner` or `CONTROL SERVER` rights. For Azure SQL Database and Amazon RDS, follow the notes at the end of the script.

## Optional: allow execution plans

In each database whose queries you want explained:

```sql
USE [YourDatabase];
CREATE USER [dbpulse] FOR LOGIN [dbpulse];
GRANT SHOWPLAN TO [dbpulse];
```

## Add it to the hub

Enter the host, port 1433, login `dbpulse` and database `master`. Register every replica of an availability group and the hub joins them into one cluster.

## What is collected

| Area | Source |
|---|---|
| Activity, waits and blocking | `sys.dm_exec_requests`, `sys.dm_exec_sessions` |
| Statements | `sys.dm_exec_query_stats`, cached and estimated plans, missing-index suggestions |
| Replication | Always On replicas, synchronisation state and queues, log shipping |
| Backups | Full, differential and log runs from `msdb` |
| Configuration | Memory, parallelism, tempdb, Query Store, `CHECKDB` age, Agent jobs |

!!! note "Checks that need more rights"
    Finding blank or weak passwords needs `CONTROL SERVER`. With this login, that check is shown for information only.
