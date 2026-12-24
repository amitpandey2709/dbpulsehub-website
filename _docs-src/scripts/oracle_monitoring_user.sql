-- AtyaDB Sight: least-privilege monitoring user for Oracle Database 12.2+ (19c, 21c, 23ai / 26ai) (v6.5.2)
--
-- Run in SQL*Plus / SQLcl as SYSDBA (or a DBA). Change the password first.
--
-- The hub only reads data-dictionary and V$ views. It never changes configuration, never runs RMAN, switchover or
-- DDL, and needs no DBA role, no SYSDBA and no access to application data.
--
-- LICENSING: AtyaDB Sight never queries Diagnostics / Tuning Pack features (V$ACTIVE_SESSION_HISTORY, DBA_HIST_*,
-- AWR / ADDM / ASH reports, SQL Tuning Advisor, SQL Monitor). Its own session sampler replaces ASH, so it is safe on
-- every edition (EE without packs, SE2, Express, Free). The grants below do not enable any pack.

-- =====================================================================================================================
-- Option A (multitenant, recommended): one COMMON user in CDB$ROOT that sees every PDB.
-- Register the server in AtyaDB Sight with the CDB service name (e.g. ORCLCDB / FREE) and user C##DBPULSE.
-- =====================================================================================================================
-- ALTER SESSION SET CONTAINER = CDB$ROOT;
CREATE USER C##DBPULSE IDENTIFIED BY "ChangeMe_Str0ng_Pass" CONTAINER = ALL;
GRANT CREATE SESSION TO C##DBPULSE CONTAINER = ALL;
-- read access to the data dictionary and V$ / GV$ views (no table data, no password hashes)
GRANT SELECT_CATALOG_ROLE TO C##DBPULSE CONTAINER = ALL;
-- let the CDB-level V$ / CDB_* views return rows for every PDB, not only CDB$ROOT
ALTER USER C##DBPULSE SET CONTAINER_DATA = ALL CONTAINER = CURRENT;
ALTER USER C##DBPULSE PROFILE DEFAULT;
-- Security scan: accounts still using Oracle's default passwords (the view shows names only, never hashes) and the
-- unified-audit policy configuration (AUDIT_VIEWER also allows reading UNIFIED_AUDIT_TRAIL; the hub only reads the
-- policy views). Both are optional - without them those two checks report "not evaluated".
GRANT SELECT ON SYS.DBA_USERS_WITH_DEFPWD TO C##DBPULSE CONTAINER = ALL;
GRANT AUDIT_VIEWER TO C##DBPULSE CONTAINER = ALL;

-- Optional: SELECT_CATALOG_ROLE is a role, and roles are not used by definer-rights code. If your security policy
-- prefers a system privilege instead, use (it still excludes password hashes on 12c+):
--   GRANT SELECT ANY DICTIONARY TO C##DBPULSE CONTAINER = ALL;

-- =====================================================================================================================
-- Option B: a LOCAL user in one PDB (or in a non-CDB). The hub then sees that PDB only.
-- Register the server with the PDB service name (e.g. ORCLPDB1 / FREEPDB1).
-- =====================================================================================================================
-- ALTER SESSION SET CONTAINER = FREEPDB1;
-- CREATE USER DBPULSE IDENTIFIED BY "ChangeMe_Str0ng_Pass";
-- GRANT CREATE SESSION TO DBPULSE;
-- GRANT SELECT_CATALOG_ROLE TO DBPULSE;
-- GRANT SELECT ON SYS.DBA_USERS_WITH_DEFPWD TO DBPULSE;
-- GRANT AUDIT_VIEWER TO DBPULSE;

-- =====================================================================================================================
-- EXPLAIN of ad-hoc statements (Query tuning): EXPLAIN PLAN needs the privileges the statement needs (SELECT on the
-- tables). Plans of statements that already ran are read from V$SQL_PLAN and need nothing extra. Only if you want
-- EXPLAIN of ad-hoc statements, grant READ (not SELECT: no row locks) on the application tables you choose, e.g.:
--   GRANT READ ON shop.orders TO C##DBPULSE;
-- =====================================================================================================================

-- Data Guard: a mounted (not open) physical standby only accepts SYSDG / SYSDBA logins, so the hub reads standby
-- state from the primary (V$ARCHIVE_DEST_STATUS) and, with Active Data Guard (open read only), from the standby
-- itself (V$DATAGUARD_STATS). Create the user on the primary; it reaches the standby with the redo.
--
-- Amazon RDS for Oracle: run as the master user; SELECT_CATALOG_ROLE and CREATE SESSION can be granted, CONTAINER
-- clauses are not used (single-tenant). Oracle Autonomous Database: connect as ADMIN, create a regular user with
-- CREATE SESSION and SELECT_CATALOG_ROLE; use the TLS (TCPS) connection string with verify-full.
