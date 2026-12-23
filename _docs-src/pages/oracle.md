title: Oracle
desc: Monitor Oracle Database with DB Pulse Hub without using the Diagnostics or Tuning Pack: common user and what is collected.

Works with Oracle Database 12.2 and later, including 19c, 21c, 23ai and 26ai, on every edition. No Oracle client is needed.

!!! note "No Diagnostics or Tuning Pack needed"
    The hub does not query `V$ACTIVE_SESSION_HISTORY`, `DBA_HIST_*`, AWR, ADDM, SQL Monitor or the SQL Tuning Advisor. It samples `V$SESSION` itself.

## Create the monitoring user

Run as `SYSDBA`. **Option A** creates one common user in the root container that sees every pluggable database. **Option B**, commented out in the script, creates a local user that sees one pluggable database or a non-container database.

{{script:oracle_monitoring_user.sql:sql}}

## Optional: allow plans for new statements

Plans of statements that have already run need nothing extra. To explain a statement you type in, the user needs `READ` on its tables:

```sql
GRANT READ ON shop.orders TO C##DBPULSE;
```

## Add it to the hub

Enter the host, port 1521 and the **service name**:

| Service | User | You see |
|---|---|---|
| The root service, for example `ORCLCDB` | `C##DBPULSE` | Every pluggable database |
| A pluggable database, for example `ORCLPDB1` | `DBPULSE` | That database only |

For encrypted connections, use a TCPS listener port with `require`, `verify-ca` or `verify-full`.

## What is collected

| Area | Source |
|---|---|
| Activity, waits and blocking | `V$SESSION`, `V$SYSTEM_EVENT` |
| Statements | `V$SQLSTATS`, `V$SQL_PLAN` |
| Replication | Data Guard role, gaps, transport and apply lag, observer |
| Backups | RMAN jobs from the control file |
| Configuration | Tablespaces, undo, redo, SGA and PGA, recovery area, statistics age |

A physical standby that is mounted but not open accepts only `SYSDG` and `SYSDBA` logins, so the hub reads its state from the primary.
