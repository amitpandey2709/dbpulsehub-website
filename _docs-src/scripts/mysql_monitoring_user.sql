-- Least-privilege MySQL / MariaDB account for DB Pulse Hub.
-- Replace the password and restrict the host part to the DB Pulse Hub address.
CREATE USER 'dbpulse'@'%' IDENTIFIED BY 'change-me' WITH MAX_USER_CONNECTIONS 5;

-- PROCESS: processlist & InnoDB status; REPLICATION CLIENT: replica status (MariaDB: REPLICA MONITOR / BINLOG MONITOR)
GRANT PROCESS, REPLICATION CLIENT ON *.* TO 'dbpulse'@'%';
-- HA & DR: SHOW REPLICAS (replicas seen from the source) needs REPLICATION SLAVE; without it the hub falls back
-- to binlog dump threads in the processlist. It does not allow reading table data.
GRANT REPLICATION SLAVE ON *.* TO 'dbpulse'@'%';

-- Table/schema sizes from information_schema, plus account checks on mysql.user
GRANT SELECT ON *.* TO 'dbpulse'@'%';
-- Tighter alternative if SELECT on *.* is not acceptable (sizes of unreadable schemas are then hidden):
-- GRANT SELECT ON mysql.user TO 'dbpulse'@'%';
-- GRANT SELECT ON performance_schema.* TO 'dbpulse'@'%';

-- Security & Compliance (v3.0) reads mysql.user (never authentication_string values, only the plugin and whether
-- one is set), mysql.global_grants, mysql.db, mysql.role_edges, performance_schema.users / threads and
-- information_schema.PLUGINS - all covered by SELECT ON *.*. With the tighter alternative above add:
-- GRANT SELECT ON mysql.global_grants TO 'dbpulse'@'%';
-- GRANT SELECT ON mysql.db TO 'dbpulse'@'%';
-- GRANT SELECT ON mysql.role_edges TO 'dbpulse'@'%';
-- The TLS probe (protocol versions, certificate) needs no credentials.

-- Query performance (v5.0) reads performance_schema.events_statements_summary_by_digest and runs EXPLAIN, which
-- needs SELECT on the tables of the statement - both covered by SELECT ON *.*. With the tighter alternative grant
-- SELECT on the application schemas you want explained. EXPLAIN ANALYZE runs only read-only SELECTs.

-- Schema history (v5.1) reads information_schema.COLUMNS / VIEWS / ROUTINES. ROUTINE_DEFINITION is visible only with
-- SELECT ON *.* (or SHOW_ROUTINE on MySQL 8.0.20+); otherwise routines are listed but their changes are not tracked.
-- VIEW_DEFINITION is empty without SHOW VIEW (SELECT ON *.* is not enough), so view changes need this read-only grant:
GRANT SHOW VIEW ON *.* TO 'dbpulse'@'%';
-- Backups (v5.3) read PERCONA_SCHEMA.xtrabackup_history (written by xtrabackup --history) and mysql.backup_history
-- (MySQL Enterprise Backup) - both covered by SELECT ON *.*. With the tighter alternative add:
-- GRANT SELECT ON PERCONA_SCHEMA.xtrabackup_history TO 'dbpulse'@'%';
-- GRANT SELECT ON mysql.backup_history TO 'dbpulse'@'%';
-- GRANT SHOW_ROUTINE ON *.* TO 'dbpulse'@'%';   -- MySQL 8.0.20+
