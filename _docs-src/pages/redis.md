title: Redis and Valkey
desc: Monitor Redis and Valkey with DB Pulse Hub: read-only ACL user, Sentinel access and what is collected.

Works with Redis and Valkey: standalone, primary and replica, Cluster and Sentinel. For ElastiCache, Azure Cache and Memorystore, see [Cloud databases](cloud.html#redis).

## Create the monitoring user

Redis 6 and later, and Valkey, support ACL users. This one cannot read any key. Replace `change-me` and run the first `ACL SETUSER` command in `redis-cli`:

{{script:redis_monitoring_user.acl:text}}

Then make it permanent with `ACL SAVE` if you use an ACL file, or `CONFIG REWRITE` if you do not.

Redis versions before 6 have no ACL users. Register those with the `requirepass` password and no username.

## Add it to the hub

- **Database** is the index number, normally `0`.
- TLS mode `prefer` connects without encryption. Use `require`, `verify-ca` or `verify-full` for a TLS port.
- Register the primary and its replicas separately.

## What is collected

| Area | Source |
|---|---|
| Activity | `INFO`: commands per second, memory, clients, evictions, hit ratio |
| Statements | `INFO commandstats` and `SLOWLOG`. Argument values are never stored |
| Replication | Replica offsets, link state, Cluster topology and Sentinel quorum |
| Backups | RDB snapshots and AOF status |
