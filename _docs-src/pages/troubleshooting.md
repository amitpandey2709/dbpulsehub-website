title: Troubleshooting
desc: Fix common AtyaDB Sight problems: connection errors, missing statistics, sign-in trouble and stale collection.

## The hub does not start

Read the log with `docker logs atyadb-sight`.

| Symptom | Fix |
|---|---|
| Port is already allocated | Another program uses 8080. Publish a different port, such as `-p 9000:8080`. |
| Permission denied on `/data` | You mounted a folder that the container cannot write to. Use a named volume, or give user ID 10001 write access to the folder. |
| The page does not open from another machine | Check the server's firewall. |

## There is no setup token

The token exists only until the first admin is created. If the file is missing, an admin already exists. [Reset the password](admin.html#reset-a-lost-password) if nobody knows it.

## Test connection fails

| Message or symptom | Check |
|---|---|
| Timeout | A firewall or security group between the hub and the database |
| Connection refused | The host and port, and that the database listens on more than `localhost` |
| Fails only for a database on the same machine | Use `host.docker.internal` with Docker Desktop, not `localhost` |
| Authentication failed | The password, and that the account may connect from the hub's address, for example in `pg_hba.conf` |
| Certificate verification failed | Paste the CA certificate, or use `verify-ca` if only the host name differs |
| Already registered | The same host, port and database is already in the hub |
| Refused because of the licence | [Add a key](licensing.html) or remove an instance |

To test the network from inside the container:

```bash
docker exec atyadb-sight python -c "import socket; socket.create_connection(('db.example.com', 5432), 5); print('reachable')"
```

## Statements are missing

- Check [what your engine needs](query-performance.html#what-each-engine-needs).
- Wait a few minutes. The first snapshot is only a starting point.
- On PostgreSQL, create the extension in the same database that the hub connects to.
- On MongoDB, only operations slower than the profiler threshold are recorded.

## Explain says permission denied

The login needs read access to the tables in the statement. Each engine's page has an optional grant for this.

## Some checks are missing

Open **More → Health** on the instance and look for **probes skipped**. It lists the queries that the login was not allowed to run. Run the current monitoring script again to add missing grants.

## An instance shows as stale or unreachable

1. Open the instance and select **Re-assess**. The error says what failed.
2. If several are stale at once, look at **Help → Self monitoring** for a loop marked *Late*.
3. On a large estate, give the hub more CPU or lengthen the sampling interval.

## I am signed out straight after signing in

The browser is dropping the cookie. This happens with `ATYADB_COOKIE_SECURE=1` on a plain HTTP address. Use HTTPS, or set it back to `auto`.

## My account is locked

Wait 15 minutes, ask an admin to unlock it, or [use the reset script](admin.html#reset-a-lost-password).

## The disk is filling up

History uses the space. Shorten the [retention settings](configuration.html#performance-monitoring), or collect less under **Settings → Statistics**. **Help → Self monitoring** shows the largest tables.
