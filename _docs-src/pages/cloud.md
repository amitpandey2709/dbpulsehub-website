title: Cloud databases
desc: Monitor Amazon RDS, Aurora, Azure Database, Cloud SQL, MongoDB Atlas, ElastiCache and other managed services with DB Pulse Hub.

Managed databases are monitored like any other, over a read-only database connection. The hub never uses a cloud API and needs no cloud credentials.

## Which services are recognised

| Provider | Services |
|---|---|
| Amazon Web Services | RDS and Aurora (MySQL, PostgreSQL), RDS for SQL Server and Oracle, DocumentDB, ElastiCache, MemoryDB |
| Microsoft Azure | Azure Database for MySQL and PostgreSQL, Azure SQL Database and Managed Instance, Cosmos DB for MongoDB, Azure Cache for Redis |
| Google Cloud | Cloud SQL, AlloyDB, Memorystore |
| Others | MongoDB Atlas, CockroachDB Cloud, ClickHouse Cloud, Altinity.Cloud, Aiven for ClickHouse, OCI Autonomous Database |

The hub detects the service by itself. You can also choose it when you add or edit an instance.

## How scoring differs

You are not marked down for things the provider controls:

| Label | Meaning |
|---|---|
| **Managed by** the service | The provider owns this setting. It is not scored. |
| **Not observable** | The database cannot show it, for example provider snapshots. Check the provider's console. |

For settings that you do control, the recommendation names the place to change them, such as the DB parameter group.

## Network

Run the hub inside the same private network as the databases and use their private endpoints. The hub warns you when a managed endpoint resolves to a public address. SSH tunnels are not supported.

## PostgreSQL

For RDS, Aurora, Azure Database, Cloud SQL and AlloyDB. Run as the service's admin user:

```sql
CREATE ROLE dbpulse WITH LOGIN PASSWORD 'change-me' CONNECTION LIMIT 5;
GRANT pg_monitor TO dbpulse;

-- Optional: execution plans on PostgreSQL 14+. Allows reading table data.
-- GRANT pg_read_all_data TO dbpulse;
```

Enable `pg_stat_statements` through the DB parameter group, server parameters or database flags. On Azure, also allow it in `azure.extensions`. Restart, then run `CREATE EXTENSION IF NOT EXISTS pg_stat_statements;`.

## MySQL

For RDS, Aurora, Azure Database and Cloud SQL. Run as the service's admin user:

```sql
CREATE USER 'dbpulse'@'%' IDENTIFIED BY 'change-me' REQUIRE SSL WITH MAX_USER_CONNECTIONS 5;
GRANT PROCESS, REPLICATION CLIENT ON *.* TO 'dbpulse'@'%';
GRANT REPLICATION SLAVE ON *.* TO 'dbpulse'@'%';   -- optional: find replicas from the source
GRANT SELECT ON *.* TO 'dbpulse'@'%';
GRANT SHOW VIEW ON *.* TO 'dbpulse'@'%';
```

Turn on `performance_schema` in the parameter group, server parameters or flags, then restart. See [MySQL](mysql.html) for a tighter alternative to `SELECT ON *.*`.

## MongoDB

**Atlas** does not allow creating users from `mongosh`. Use the Atlas console or its CLI:

```bash
atlas dbusers create --username dbpulse --password '<change-me>' \
  --role clusterMonitor@admin,readAnyDatabase@admin --projectId <project-id>
```

Add the hub to the project's IP access list or use a private endpoint. Then paste the `mongodb+srv://` address into the hub and select **Resolve members**.

**DocumentDB** accepts `createUser` in `mongosh` with the same two roles. It supports only some MongoDB commands, so some checks show as not observable. **Cosmos DB** gives inventory and basic availability only.

## Redis

These services block `CONFIG`, so the hub relies mainly on `INFO`.

- **ElastiCache and MemoryDB:** create an RBAC user with this access string:

    ```text
    on resetkeys resetchannels -@all +ping +info +hello +auth +slowlog|get +slowlog|len +latency|latest +client|list +cluster|info +cluster|nodes +client|setname
    ```

- **Azure Cache:** use an access key, port 6380 and `verify-full`.
- **Memorystore:** turn on AUTH and in-transit encryption, use the AUTH string as the password, and paste the instance's CA certificate.

## Certificates

| Service | What to do for `verify-full` |
|---|---|
| Amazon RDS, Aurora, DocumentDB | Paste the [RDS CA bundle](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/UsingWithRDS.SSL.html) into the instance's CA field |
| Azure, Atlas, ElastiCache | Nothing. They use public certificate authorities |
| Cloud SQL, AlloyDB, Memorystore | Paste the instance's server CA. If the host name does not match, use `verify-ca` |
