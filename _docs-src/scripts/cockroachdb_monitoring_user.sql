-- Least-privilege CockroachDB account for DB Pulse Hub (CockroachDB 23.1+).
-- Run as root or a member of admin. Replace the password (or use client certificates: omit WITH PASSWORD and
-- issue a client cert for dbpulse with `cockroach cert create-client dbpulse`).
CREATE USER IF NOT EXISTS dbpulse WITH PASSWORD 'change-me';

-- Cluster-wide, read-only system privileges (no data access, no admin):
--   VIEWACTIVITY          crdb_internal.cluster_sessions / cluster_queries / cluster_transactions / cluster_locks,
--                         crdb_internal.statement_statistics, index usage statistics
--   VIEWCLUSTERMETADATA   nodes, liveness, stores, ranges, zone configurations
--   VIEWCLUSTERSETTING    SHOW ALL CLUSTER SETTINGS
--   VIEWJOB               crdb_internal.jobs (failed / paused jobs, BACKUP jobs)
--   VIEWSYSTEMTABLE       system tables behind SHOW SCHEDULES and SHOW USERS
GRANT SYSTEM VIEWACTIVITY, VIEWCLUSTERMETADATA, VIEWCLUSTERSETTING, VIEWJOB, VIEWSYSTEMTABLE TO dbpulse;

-- CockroachDB 26.x restricts crdb_internal / system tables. DB Pulse Hub never sets allow_unsafe_internals; it
-- reads information_schema.crdb_* views and the allow-listed crdb_internal activity tables instead. The grants above
-- are sufficient (verified on v26.4.2). Password-hash types (system.users) are not visible there and are skipped.

-- Optional: cap the account's connections.
-- ALTER ROLE dbpulse WITH CONNECTION LIMIT 5;

-- Query performance (v6.5.0)
--  * Statement statistics come from crdb_internal.statement_statistics (VIEWACTIVITY), no extension needed.
--  * EXPLAIN needs SELECT on the tables of the statement. Grant it per database you want plans for:
-- GRANT SELECT ON ALL TABLES IN DATABASE <dbname> TO dbpulse;   -- 23.2+: ALTER DEFAULT PRIVILEGES for new tables
--    EXPLAIN ANALYZE runs only read-only statements, inside BEGIN READ ONLY ... ROLLBACK with statement_timeout.

-- Security & Compliance
--  * The scanner reads cluster settings (HBA, password policy, audit logging), SHOW USERS, SHOW SYSTEM GRANTS and
--    role memberships. It never reads password hashes and never stores the enterprise license key.
--  * The TLS probe needs no credentials: it uses the PostgreSQL SSLRequest handshake on the SQL port.
--  * A cluster started with --insecure accepts any user without a password; the scanner reports it as critical.

-- DB Pulse Hub is read-only: it never runs DDL, BACKUP, RESTORE, node drain or decommission. HA drills only
-- print the runbook commands for you to run.
