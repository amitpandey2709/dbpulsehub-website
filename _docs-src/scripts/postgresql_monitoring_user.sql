-- Least-privilege PostgreSQL account for DB Pulse Hub (PostgreSQL 10+).
-- Run as a superuser. Replace the password.
CREATE ROLE dbpulse WITH LOGIN PASSWORD 'change-me' CONNECTION LIMIT 5;

-- pg_monitor = pg_read_all_settings + pg_read_all_stats + pg_stat_scan_tables
GRANT pg_monitor TO dbpulse;

-- Optional, PostgreSQL 15+: lets the hba / password-hash checks run without superuser.
-- GRANT SELECT ON pg_catalog.pg_hba_file_rules TO dbpulse;   -- needs superuser to grant
-- GRANT EXECUTE ON FUNCTION pg_catalog.pg_hba_file_rules() TO dbpulse;

-- Allow connecting to each database you want inspected (object-level checks):
-- GRANT CONNECT ON DATABASE <dbname> TO dbpulse;

-- Query performance (v5.0)
--  * Statement statistics come from pg_stat_statements: add it to shared_preload_libraries (restart) and run
--    CREATE EXTENSION pg_stat_statements; in the database DB Pulse Hub connects to. pg_monitor (pg_read_all_stats)
--    shows the statement text of every user.
--  * EXPLAIN needs SELECT on the tables of the statement. On PostgreSQL 14+ grant read access to all tables:
-- GRANT pg_read_all_data TO dbpulse;
--    or grant SELECT per schema. EXPLAIN ANALYZE runs only read-only SELECTs, in a READ ONLY transaction that is
--    rolled back, with statement_timeout.

-- Security & Compliance (v3.0)
--  * Roles, memberships, pg_settings, pg_stat_ssl and pg_stat_activity are readable through pg_monitor.
--  * Password-hash type (md5 vs SCRAM) comes from pg_authid, which needs superuser. Without it the
--    "weak authentication" check falls back to password_encryption + pg_hba rules and says so.
--  * The TLS probe (protocol versions, certificate) needs no credentials - it uses the SSLRequest handshake.
--  * DB Pulse Hub never reads or stores password hashes, only their type.

-- Schema history (v5.1): columns, views and functions come from pg_attribute / pg_class / pg_proc, readable by every
-- role in the databases the account can connect to (CONNECT is enough). Definitions are only fingerprinted (md5).
-- Backups (v5.3): WAL archiving status comes from pg_stat_archiver (readable through pg_monitor). PostgreSQL keeps
-- no record of base backups; report pgBackRest / Barman / pg_basebackup runs with scripts/dbpulse_backup_report.py.
