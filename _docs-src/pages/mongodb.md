title: MongoDB
desc: Monitor MongoDB with DB Pulse Hub: clusterMonitor user, the database profiler and what is collected.

Works with standalone servers, replica sets and mongos. MongoDB Atlas and Amazon DocumentDB create users differently: see [Cloud databases](cloud.html#mongodb).

## Create the monitoring user

Run the script with `mongosh` against the **primary**, or a **mongos** for a sharded cluster. It asks for the new user's password.

```bash
mongosh "mongodb://admin@host:27017/admin" mongodb_monitoring_user.js
```

{{script:mongodb_monitoring_user.js:javascript}}

`readAnyDatabase` lets the account read documents. The hub uses it for the inventory and for `explain`. If you remove it, you see database names and sizes only.

## Turn on the profiler

MongoDB keeps statement statistics only for databases where the profiler is on. To record operations slower than 100 ms in the `shop` database:

```javascript
db.getSiblingDB("shop").setProfilingLevel(1, { slowms: 100 })
```

Then list the database in `profiledDbs` in the script **before** you run it, so the account may read the profiler's data. The profiler adds some load, so start with a high threshold on busy systems.

## Add it to the hub

- Register each replica set member as its own instance.
- **Database** is the authentication database, normally `admin`.
- For a `mongodb+srv://` address, paste it and select **Resolve members** to add them all.
- TLS mode `prefer` connects without encryption. Use `require`, `verify-ca` or `verify-full` for a TLS listener.

## What is collected

| Area | Source |
|---|---|
| Activity and waits | `serverStatus`, `currentOp` |
| Statements | Database profiler, with literal values removed from the shape |
| Replication | `replSetGetStatus`, member lag, oplog window |
| Backups | The oplog window. [Report mongodump or snapshot runs](backups.html#report-runs-from-your-backup-tool) yourself |
| Schema history | Collections, indexes, views and JSON schema validators |
