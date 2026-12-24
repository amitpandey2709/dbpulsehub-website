title: Introduction
desc: Documentation for AtyaDB Sight, the agentless, read-only monitoring hub for PostgreSQL, MySQL, MongoDB, Redis, CockroachDB, SQL Server, Oracle and ClickHouse.

**AtyaDB Sight** is one small web application that you run on your own server. It connects out to each of your databases with a read-only login and shows their health, performance, security, replication and backups in one place. Nothing is installed on the database servers.

![The dashboard: one tile per database instance](img/dashboard.webp)

## What you can do with it

- **See what is unhealthy.** Every instance gets a health score from 0 to 100, built from checks written for its engine.
- **Find out why it was slow.** Go from an instance to the wait, statement, user or client that used the time, for any window in the last 35 days.
- **Tune queries.** Rank statements, spot regressions, read execution plans and get index recommendations.
- **See what changed.** Parameter, version, schema, topology and plan changes sit on one timeline with your deployments.
- **Prove your security posture.** Run scheduled security scans and export evidence for SOC 2, PCI DSS, ISO 27001 and HIPAA reviews.
- **Trust your failover and backups.** Track topology, failover readiness, DR drills, backup coverage and worst-case data loss.
- **Get told.** Send incidents to email, Slack, PagerDuty, ServiceNow or a webhook.

## Supported databases

| Engine | Versions | Set-up guide |
|---|---|---|
| PostgreSQL | 10 and later | [PostgreSQL](postgresql.html) |
| MySQL, MariaDB, Percona Server | All releases their vendors still support | [MySQL and MariaDB](mysql.html) |
| MongoDB | All releases the vendor still supports | [MongoDB](mongodb.html) |
| Redis, Valkey | Redis 6 and later, Valkey | [Redis and Valkey](redis.html) |
| SQL Server | 2016 and later | [SQL Server](sqlserver.html) |
| Oracle Database | 12.2 and later | [Oracle](oracle.html) |
| CockroachDB | 23.1 and later | [CockroachDB](cockroachdb.html) |
| ClickHouse | 23.3 and later | [ClickHouse](clickhouse.html) |

Managed services such as Amazon RDS, Azure Database, Cloud SQL and MongoDB Atlas are covered in [Cloud databases](cloud.html).

## Where to start

<div class="cards" markdown="0">
<a class="dcard" href="getting-started.html"><h3>Quickstart</h3><p>Run the hub in Docker, create the first admin and add a database.</p></a>
<a class="dcard" href="install.html"><h3>Installation</h3><p>Choose between Linux, Windows, Kubernetes and offline installs.</p></a>
<a class="dcard" href="databases.html"><h3>Monitored databases</h3><p>Create the read-only login and add your instances.</p></a>
<a class="dcard" href="using.html"><h3>User guide</h3><p>Find your way around the dashboard, instance pages and reports.</p></a>
<a class="dcard" href="deployment.html"><h3>Production deployment</h3><p>Put the hub behind HTTPS and harden it for your company.</p></a>
<a class="dcard" href="troubleshooting.html"><h3>Troubleshooting</h3><p>Fix connection, sign-in and empty-chart problems.</p></a>
</div>

Screenshots in this documentation show the product's built-in demo, which uses simulated databases.
