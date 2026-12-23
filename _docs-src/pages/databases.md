title: Monitored databases
desc: Connect a database to DB Pulse Hub: create the read-only login, add an instance or run a discovery scan, and see what is collected.

Connecting a database takes two steps: create a read-only login on it, then add it to the hub.

## 1. Create the read-only login

Each engine has a script that creates a least-privilege account called `dbpulse`. A DBA runs it once. Open the page for your engine to see the script and the settings that go with it:

| Engine | Default port | Run the script as |
|---|---|---|
| [PostgreSQL](postgresql.html) | 5432 | Superuser |
| [MySQL and MariaDB](mysql.html) | 3306 | An admin account such as `root` |
| [MongoDB](mongodb.html) | 27017 | A user administrator, on the primary or mongos |
| [Redis and Valkey](redis.html) | 6379 | A user allowed to run `ACL SETUSER` |
| [SQL Server](sqlserver.html) | 1433 | A sysadmin, on every instance |
| [Oracle](oracle.html) | 1521 | `SYSDBA` or a DBA |
| [CockroachDB](cockroachdb.html) | 26257 | `root` or a member of `admin` |
| [ClickHouse](clickhouse.html) | 8123 | A user with access management |

The scripts are also in the hub under **Settings → Downloads**. For managed services, see [Cloud databases](cloud.html).

## 2. Add the instance

1. On the **Dashboard**, select **Add instance**.
2. Choose the database, vendor and version. The version is what you expect to find, and the hub always detects the real one.
3. Enter the host, port, login and TLS mode.
4. Set the environment, tags and assessment schedule.
5. Select **Test connection**, then **Add & assess**.

Tags such as `team:payments` or `tier:1` let you group and filter instances later. If you enter the server's CPU, memory and disk size, the hub can also check that the database is sized for them.

Register every replica and cluster member you want to see. Each one uses a licence. For CockroachDB, one node or the load balancer is enough.

### TLS modes

| Mode | Encrypted | Checks the certificate | Checks the host name |
|---|---|---|---|
| `disable` | No | No | No |
| `prefer` | Only if the server offers it. MongoDB, Redis and Oracle connect without encryption, and ClickHouse uses HTTPS only on its usual HTTPS ports | No | No |
| `require` | Yes | No | No |
| `verify-ca` | Yes | Yes | No |
| `verify-full` | Yes | Yes | Yes |

For a private certificate authority, paste its certificate into the instance's CA field.

## Find databases on your network

**Settings → Discovery** scans host names, addresses, ranges and CIDR blocks for database listeners, then lets you add them in bulk. It recognises each engine from its network greeting and needs no credentials.

![Discovery: scan hosts and ranges](img/discovery.webp)

!!! warning "Scan only what you are authorised to scan"
    A scan opens connections to many addresses and can trigger security alerts. A single scan is limited to 4,096 hosts by default.

## What the hub checks

| Engine | Health checks | Security checks | HA and DR checks |
|---|---|---|---|
| PostgreSQL | 46 | 33 | 19 |
| MySQL and MariaDB | 48 | 30 | 18 |
| MongoDB | 32 | 27 | 17 |
| Redis and Valkey | 28 | 24 | 18 |
| SQL Server | 42 | 36 | 18 |
| Oracle | 44 | 32 | 20 |
| CockroachDB | 28 | 24 | 5 |
| ClickHouse | 33 | 27 | 8 |

Counts are for version 6.7.10 and include checks that several engines share. **Settings → Check catalog** lists every health check.

If the login is not allowed to run a query, the hub skips that check and lists it under **probes skipped**. The rest of the assessment carries on.
