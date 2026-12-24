title: Architecture
desc: How AtyaDB Sight is built: one container, one data volume, outbound read-only connections and no agents.

AtyaDB Sight is a single container with a single data volume. There are no agents, no message queue and no separate database to run.

![Browsers and scripts reach the hub over HTTPS, and the hub connects out to the databases](img/architecture.svg)

## Components

| Part | What it does |
|---|---|
| Web app and API | Serves the browser UI and a JSON API on port 8080 inside the container. |
| Collectors | One per engine. They open a connection to the database, read statistics and metadata, and close or reuse it. |
| Background loops | Run assessments, performance sampling, security scans, topology probes, statement statistics, backup detection, alert rules and notifications. |
| Data volume (`/data`) | Holds the SQLite store (configuration, history, audit) and the encryption key. |

## Network connections

| From | To | Port | Needed for |
|---|---|---|---|
| Users' browsers | Hub or its reverse proxy | 443, or 8080 without a proxy | Using the hub |
| Hub | Each database | The database's own port | Monitoring |
| Hub | SMTP server, Slack, PagerDuty, ServiceNow or your webhook | As configured | Notifications, only if you set them up |

Databases never open a connection to the hub. Licence keys are checked on the hub itself, so it needs no internet access.

## How often data is collected

| Collector | Default interval | Where to change it |
|---|---|---|
| Health assessment | 60 minutes | Per instance: 15 minutes, hourly or manual |
| Performance and session sampling | 15 seconds | **Settings → Preferences** |
| Statement statistics | 60 seconds | **Settings → Preferences** |
| Topology probe | 30 seconds, or 5 seconds during a DR drill | **Settings → Preferences** |
| Backup detection | 5 minutes | `DBPULSE_BACKUP_INTERVAL` |
| Security scan | 24 hours | **Settings → Preferences** |

## What the hub never does

- It never changes a database. It runs no DDL, no configuration changes, no backups and no failovers.
- It never ends sessions. The Blocking tab shows you which session to look at, and you decide.
- Plain `EXPLAIN` does not run the statement. `EXPLAIN ANALYZE` is limited to a single read-only `SELECT`, with a timeout, inside a transaction that is rolled back. An admin can switch it off.
- It never reads or stores password hashes, only their type.

## How stored credentials are protected

Database passwords and notification secrets are encrypted with a Fernet key. The key comes from `DBPULSE_SECRET_KEY`, or from `/data/secret.key`, which the hub creates on first start. If you lose the key, the stored passwords cannot be recovered, so [back it up](operations.html#back-up-the-hub).
