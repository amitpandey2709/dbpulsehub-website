title: Query performance
desc: Find slow statements, regressions, execution plans and index recommendations with AtyaDB Sight.

**Query tuning** shows the busiest statements across all instances. For one instance, use **SQL statistics** or **More → Query tuning**.

![Query performance across the fleet](img/queries.webp)

## What each engine needs

| Engine | Statement source | To turn it on |
|---|---|---|
| PostgreSQL | `pg_stat_statements` | [Load the extension](postgresql.html#turn-on-statement-statistics) |
| MySQL, MariaDB | `performance_schema` | On by default in MySQL. [Turn it on in MariaDB](mysql.html#turn-on-statement-statistics) |
| MongoDB | Database profiler | [Set a profiling level](mongodb.html#turn-on-the-profiler) |
| Redis | `INFO commandstats`, `SLOWLOG` | Nothing |
| SQL Server | `sys.dm_exec_query_stats` | Nothing |
| Oracle | `V$SQLSTATS` | Nothing |
| CockroachDB | Statement statistics | Nothing |
| ClickHouse | `system.query_log` | On by default |

Figures start from the hub's first snapshot. Give it a few minutes.

## Top statements

Sort by total time to find what costs the most overall, or by average time to find what is slow each time. Statements that differ only in their values are grouped together. Open one to see its history, plans and advice.

![SQL statistics for one instance](img/sqlstats.webp)

## Regressions

A statement is listed as a regression when its average time is at least 1.5 times its own average over the previous seven days, with enough executions to be meaningful. An admin can change the ratio.

## Execution plans

Open a statement and select **Explain**, or paste SQL into the Explain console. The hub draws the plan as a tree and points out problems such as full scans, sorts that spill to disk and poor row estimates. Plans are kept for 90 days, so you can see when one changed.

| Action | Runs the statement? |
|---|---|
| Explain | No |
| Analyze | Yes, once. Only a single read-only `SELECT`, in a transaction that is rolled back, with a 15-second limit |

An admin can turn Analyze off in **Settings → Preferences**. The login needs extra rights on the tables to produce plans on most engines: see the page for your engine. Redis has no plans.

## Index advice

The hub suggests indexes that would help your heaviest statements, and reports unused and duplicate ones. Each suggestion shows the evidence and the statement to run. The hub never runs it for you.

!!! warning "Test index changes first"
    An index can slow down writes. Before you drop one, check that it is not needed for month-end jobs or on a replica.
