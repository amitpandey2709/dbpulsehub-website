title: Configuration
desc: Every AtyaDB Sight environment variable: sign-in, API, encryption, collection intervals, retention and demo mode.

Everything has a working default, so set only what you need. Settings are environment variables: pass them with `docker run -e`, in the `.env` file of the production stack, or under `env` in the Helm chart. Restart the hub after a change.

Many collection settings can also be changed in the hub under **Settings → Preferences**, without a restart.

## Generate an encryption key

```bash
docker run --rm dbpulsehub/dbpulse-hub:6.7.10 \
  python -c "from cryptography.fernet import Fernet; print(Fernet.generate_key().decode())"
```

Set it as `DBPULSE_SECRET_KEY` before you add databases. If you change the key later, passwords that are already stored can no longer be read.

## Core and security

| Variable | Default | Meaning |
|---|---|---|
| `DBPULSE_SECRET_KEY` | generated | Encrypts stored passwords. When empty, the hub creates `/data/secret.key`. |
| `DBPULSE_API_TOKEN` | empty | Bearer token for scripts, with admin rights. |
| `DBPULSE_AUTH` | `1` | `0` turns sign-in off. Do this only on a hub that nobody else can reach. |
| `DBPULSE_ADMIN_USER`, `DBPULSE_ADMIN_PASSWORD` | empty | Create the first admin without the setup token. Used only while no user exists. |
| `DBPULSE_SESSION_IDLE_MINUTES` | `480` | Sign out after this long without activity. |
| `DBPULSE_SESSION_MAX_HOURS` | `168` | Sign out after this long in any case. |
| `DBPULSE_LOGIN_MAX_FAILURES` | `5` | Wrong passwords before an account is locked. |
| `DBPULSE_LOGIN_LOCK_MINUTES` | `15` | How long the lock lasts. |
| `DBPULSE_PASSWORD_MIN_LENGTH` | `12` | Minimum password length. Cannot go below 8. |
| `DBPULSE_COOKIE_SECURE` | `auto` | `auto` marks the cookie Secure over HTTPS, `1` always, `0` never. |

## Assessments and discovery

| Variable | Default | Meaning |
|---|---|---|
| `DBPULSE_DEFAULT_SCHEDULE` | `60` | Minutes between assessments for new instances. `0` means manual. |
| `DBPULSE_MAX_PARALLEL` | `4` | Assessments that run at once. |
| `DBPULSE_SCHEDULER_TICK` | `30` | Seconds between checks for due work. |
| `DBPULSE_CONNECT_TIMEOUT` | `8` | Database connection timeout in seconds. |
| `DBPULSE_HISTORY_KEEP` | `500` | Assessments kept per instance. |
| `DBPULSE_OBJECT_CATALOG` | `1` | Record tables, columns and indexes for schema history. |
| `DBPULSE_DISCOVERY_CONCURRENCY` | `256` | Addresses probed at once. |
| `DBPULSE_DISCOVERY_TIMEOUT` | `1.0` | Seconds to wait for each address. |
| `DBPULSE_DISCOVERY_MAX_HOSTS` | `4096` | Largest scan allowed. |

## Performance monitoring

| Variable | Default | Meaning |
|---|---|---|
| `DBPULSE_PERF_MONITOR` | `1` | Background sampler on or off. |
| `DBPULSE_PERF_INTERVAL` | `15` | Seconds between samples. |
| `DBPULSE_PERF_RAW_HOURS` | `48` | Hours of full-resolution samples. |
| `DBPULSE_PERF_ROLLUP_DAYS` | `35` | Days of 5-minute rollups. |
| `DBPULSE_PERF_EVENT_DAYS` | `90` | Days that resolved incidents are kept. |
| `DBPULSE_MAX_PARALLEL_SAMPLES` | `8` | Instances sampled at once. |
| `DBPULSE_ACTIVITY_RAW_HOURS` | `48` | Hours of session samples. |
| `DBPULSE_ACTIVITY_HOURLY_DAYS` | `35` | Days of hourly session rollups. |
| `DBPULSE_STALE_AFTER_SAMPLES` | `4` | Missed samples before an instance shows as stale. |

## Query performance

| Variable | Default | Meaning |
|---|---|---|
| `DBPULSE_QUERY_MONITOR` | `1` | Statement collector on or off. |
| `DBPULSE_QUERY_INTERVAL` | `60` | Seconds between snapshots. |
| `DBPULSE_QUERY_TOP_N` | `300` | Statements kept per snapshot. |
| `DBPULSE_QUERY_RAW_HOURS` | `48` | Hours of per-interval statistics. |
| `DBPULSE_QUERY_HOURLY_DAYS` | `35` | Days of hourly rollups. |
| `DBPULSE_QUERY_PLAN_DAYS` | `90` | Days that captured plans are kept. |
| `DBPULSE_QUERY_EXPLAIN_TIMEOUT` | `15` | `EXPLAIN` time limit in seconds. |

## Security scans

| Variable | Default | Meaning |
|---|---|---|
| `DBPULSE_SECURITY_SCHEDULER` | `1` | Scheduled scans on or off. |
| `DBPULSE_SECURITY_SCHEDULE_HOURS` | `24` | Hours between scans. `0` means manual. |
| `DBPULSE_SECURITY_INACTIVE_DAYS` | `90` | Days unseen before an account counts as inactive. |
| `DBPULSE_SECURITY_ACTIVITY_SECONDS` | `60` | Seconds between checks of who is connected. |

## High availability and DR

| Variable | Default | Meaning |
|---|---|---|
| `DBPULSE_HA_MONITOR` | `1` | Topology monitor on or off. |
| `DBPULSE_HA_INTERVAL` | `30` | Seconds between probes. |
| `DBPULSE_HA_DRILL_INTERVAL` | `5` | Seconds between probes during a drill. |
| `DBPULSE_HA_LAG_WARN`, `DBPULSE_HA_LAG_CRIT` | `30`, `300` | Replication lag thresholds in seconds. |
| `DBPULSE_HA_RPO_TARGET`, `DBPULSE_HA_RTO_TARGET` | `60`, `300` | Default recovery targets in seconds. |
| `DBPULSE_HA_DRILL_DAYS` | `90` | Days before a drill is overdue. |
| `DBPULSE_HA_EVENT_DAYS` | `180` | Days that topology events are kept. |

## Backup monitoring

| Variable | Default | Meaning |
|---|---|---|
| `DBPULSE_BACKUP_MONITOR` | `1` | Backup detection on or off. |
| `DBPULSE_BACKUP_INTERVAL` | `300` | Seconds between checks. |
| `DBPULSE_BACKUP_KEEP_DAYS` | `120` | Days of backup history. |
| `DBPULSE_BACKUP_FULL_MAX_DAYS` | `8` | Oldest acceptable full backup, in days. |
| `DBPULSE_BACKUP_MAX_AGE_HOURS` | `26` | Oldest acceptable restore point, in hours. |
| `DBPULSE_BACKUP_RPO_TARGET_HOURS` | `24` | Target for the worst data-loss window. |

## Demo mode

Set `DBPULSE_DEMO=1` to run the hub against 12 simulated instances with a week of history. The first start takes a few minutes. Most changes are refused. Always use a separate volume:

```bash
docker run -d --name dbpulse-demo -p 8090:8080 \
  -e DBPULSE_DEMO=1 -v dbpulse-demo:/data \
  dbpulsehub/dbpulse-hub:6.7.10
```

Open `http://localhost:8090`. `DBPULSE_DEMO_DAYS` sets how much history is created, from 1 to 14 days.
