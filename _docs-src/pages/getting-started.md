title: Quickstart
desc: Run AtyaDB Sight in Docker, create the first admin and add your first database.

This guide gets you from nothing to one monitored database. It suits a trial on your own machine or a small VM. For a company-wide set-up behind HTTPS, follow [Production deployment](deployment.html).

## Before you start

- Docker Engine on Linux, or Docker Desktop on Windows or macOS.
- A machine that can reach the database's port.
- Someone who can create a login on the database.

## 1. Run the hub

```bash
docker run -d --name atyadb-sight \
  -p 8080:8080 \
  -v atyadb-sight-data:/data \
  --restart unless-stopped \
  atyadb/atyadb-sight:6.8.0
```

In Windows PowerShell, put the command on one line without the backslashes.

## 2. Read the setup token

On first start the hub writes a one-time token to its data volume. It stops anyone who merely reaches the page from claiming the hub.

```bash
docker exec atyadb-sight cat /data/first-admin-token.txt
```

## 3. Create the first admin

1. Open `http://localhost:8080`.
2. Paste the setup token.
3. Choose a username and a password of at least 12 characters.

The token file is deleted once the admin exists.

## 4. Create a monitoring login on the database

Each engine has a ready-made script that creates a read-only login. For PostgreSQL, a superuser runs:

```sql
CREATE ROLE atyadb WITH LOGIN PASSWORD 'change-me' CONNECTION LIMIT 5;
GRANT pg_monitor TO atyadb;
```

For other engines, open the matching page under [Monitored databases](databases.html).

## 5. Add the database

1. On the **Dashboard**, select **Add instance**.
2. Choose the database, vendor and version.
3. Enter the host, port and the monitoring login.
4. Select **Test connection**, then **Add & assess**.

The first health assessment runs straight away. Charts fill in over the next few minutes.

!!! note "Connecting to a database on the same machine"
    Inside the container, `localhost` means the container itself. With Docker Desktop, use `host.docker.internal` as the host name.

## Next steps

- [Turn on statement statistics](query-performance.html#what-each-engine-needs) so you can see your slowest queries.
- [Set up notifications](alerts.html) so problems reach your team.
- [Add a licence key](licensing.html) if you want to monitor more than one instance.
