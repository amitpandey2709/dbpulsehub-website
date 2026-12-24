title: CockroachDB
desc: Monitor CockroachDB with AtyaDB Sight: read-only system privileges and what is collected.

Works with CockroachDB 23.1 and later, self-hosted or CockroachDB Cloud.

## Create the monitoring user

Run as `root` or a member of `admin`:

{{script:cockroachdb_monitoring_user.sql:sql}}

These system privileges give no access to your data.

## Optional: allow execution plans

```sql
GRANT SELECT ON ALL TABLES IN DATABASE shop TO dbpulse;
```

Run this in each database whose queries you want explained. It lets the account read those tables.

## Add it to the hub

Enter one node or your load balancer, port 26257 and database `defaultdb`. One connection reads the whole cluster, so you do not need to register every node.

## What is collected

| Area | Source |
|---|---|
| Activity and contention | Cluster sessions, queries and locks |
| Statements | Statement statistics, full scans, retries, index recommendations |
| Cluster health | Node liveness, under-replicated and unavailable ranges, store capacity |
| HA | Replication factor, fault tolerance, localities and survival goals |
| Backups | Backup jobs and schedules |

!!! note "CockroachDB 26 and later"
    These versions restrict some internal tables. The hub uses the supported views instead, so per-node figures such as CPU and clock offset are not available there.
