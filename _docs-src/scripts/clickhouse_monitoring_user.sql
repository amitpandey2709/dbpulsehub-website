-- Least-privilege ClickHouse account for DB Pulse Hub (ClickHouse 23.3+, ClickHouse Cloud, Altinity, Aiven).
-- Run with clickhouse-client as a user with ACCESS MANAGEMENT (SQL-driven access control must be enabled:
-- <access_management>1</access_management> for that admin user, or use users.xml equivalents below).
-- On a cluster, add ON CLUSTER '<cluster>' to every statement, or use replicated access storage.
-- Replace the password.

-- readonly = 2: no INSERT / DDL / ALTER, but per-query settings are allowed. DB Pulse Hub sets
-- max_execution_time and query_id on its own queries, which readonly = 1 would reject.
CREATE SETTINGS PROFILE IF NOT EXISTS dbpulse_readonly SETTINGS
    readonly = 2,
    max_execution_time = 30,
    max_memory_usage = 2000000000,
    log_queries = 1;

CREATE USER IF NOT EXISTS dbpulse
    IDENTIFIED WITH sha256_password BY 'change-me'
    -- HOST IP '10.0.0.0/8'          -- restrict to the DB Pulse Hub host / network
    SETTINGS PROFILE 'dbpulse_readonly';

-- Monitoring: system tables (metrics, events, parts, merges, mutations, replicas, clusters, Keeper connection,
-- disks, query_log, backups / backup_log, dictionaries, errors, server_settings, ...).
GRANT SELECT ON system.* TO dbpulse;

-- Object inventory and schema-change history: names of databases, tables, columns and dictionaries
-- (system.tables / system.columns only list objects the user may SHOW). No data access.
GRANT SHOW DATABASES, SHOW TABLES, SHOW COLUMNS, SHOW DICTIONARIES ON *.* TO dbpulse;

-- Security & Compliance: users, roles, grants, quotas, row policies and settings profiles
-- (system.users / system.grants / system.role_grants / system.quotas / ...). Password hashes are never readable.
GRANT SHOW USERS, SHOW ROLES, SHOW QUOTAS, SHOW ROW POLICIES, SHOW SETTINGS PROFILES ON *.* TO dbpulse;

-- Query performance (v6.5.3)
--  * Statement statistics come from system.query_log (enabled by default; log_queries = 1), grouped by
--    normalized_query_hash. No extra privilege beyond SELECT ON system.*.
--  * EXPLAIN / EXPLAIN ESTIMATE / "measure" need SELECT on the tables of the statement. Grant it per database you
--    want plans for:
-- GRANT SELECT ON <db>.* TO dbpulse;
--    "Measure" runs only a single SELECT with FORMAT Null and max_execution_time = 30 - never INSERT, DDL,
--    table functions (url, s3, file, remote ...) or INTO OUTFILE.

-- Backups: BACKUP / RESTORE history is read from system.backup_log when <backup_log> is configured in
-- config.xml, otherwise from system.backups (since the last server start only).

-- users.xml alternative (no SQL access control):
--   <users><dbpulse>
--     <password_sha256_hex>...</password_sha256_hex>
--     <profile>dbpulse_readonly</profile>          <!-- profile with <readonly>2</readonly> -->
--     <networks><ip>10.0.0.0/8</ip></networks>
--     <grants><query>GRANT SELECT ON system.*</query><query>GRANT SHOW ON *.*</query>
--             <query>GRANT SHOW ACCESS ON *.*</query></grants>
--   </dbpulse></users>
