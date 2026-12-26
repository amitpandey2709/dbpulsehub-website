-- AtyaDB Sight: least-privilege monitoring login for Microsoft SQL Server 2016+ (v6.5.1)
--
-- Run as a sysadmin (sqlcmd / SSMS / Azure Data Studio) on every instance you register - on an Always On
-- availability group run it on each replica (logins are per instance). Change the password first.
--
-- The hub only reads: DMVs, catalog views and msdb history. It never changes configuration, never runs
-- backups, failovers or DDL, and needs no sysadmin / db_owner / CONTROL SERVER.

USE [master];
GO
CREATE LOGIN [atyadb] WITH PASSWORD = N'ChangeMe-Str0ng!Pass', CHECK_POLICY = ON, CHECK_EXPIRATION = OFF,
     DEFAULT_DATABASE = [master];
GO
-- DMVs: sessions, requests, waits, performance counters, file stats, query stats, AG state
GRANT VIEW SERVER STATE TO [atyadb];
-- catalog metadata in every database (tables, indexes, permissions, master_files) without being a db user
GRANT VIEW ANY DEFINITION TO [atyadb];
-- open every current and future database read-only for metadata (no data access: no SELECT is granted)
GRANT CONNECT ANY DATABASE TO [atyadb];
GO
-- SQL Server 2022+: the 2022 permission split. On 2022 these are covered by VIEW SERVER STATE above; granting
-- them explicitly keeps the login working if VIEW SERVER STATE is later narrowed.
-- GRANT VIEW SERVER PERFORMANCE STATE TO [atyadb];
-- GRANT VIEW SERVER SECURITY STATE TO [atyadb];   -- audits, TDE keys, connection encryption
-- GRANT VIEW ANY PERFORMANCE DEFINITION TO [atyadb];
-- GRANT VIEW ANY SECURITY DEFINITION TO [atyadb];
GO
-- msdb: backup history (Backups page), SQL Agent job failures, log shipping monitor
USE [msdb];
GO
CREATE USER [atyadb] FOR LOGIN [atyadb];
GRANT SELECT ON dbo.backupset TO [atyadb];
GRANT SELECT ON dbo.backupmediafamily TO [atyadb];
GRANT SELECT ON dbo.sysjobs TO [atyadb];
GRANT SELECT ON dbo.sysjobhistory TO [atyadb];
GRANT SELECT ON dbo.log_shipping_monitor_primary TO [atyadb];
GRANT SELECT ON dbo.log_shipping_monitor_secondary TO [atyadb];
GO
-- Optional: Query Store and EXPLAIN (estimated plans) in a user database. SHOWPLAN lets the hub compile a plan
-- without executing the statement. Repeat per database you want query tuning for:
-- USE [YourDatabase];
-- CREATE USER [atyadb] FOR LOGIN [atyadb];
-- GRANT SHOWPLAN TO [atyadb];
GO

-- ---------------------------------------------------------------------------------------------------------
-- Azure SQL Database (no server-level logins in user databases): create a contained user in each database
-- and grant the database-scoped equivalents:
--   CREATE USER [atyadb] WITH PASSWORD = N'ChangeMe-Str0ng!Pass';
--   GRANT VIEW DATABASE STATE TO [atyadb];            -- (2022+/Azure: VIEW DATABASE PERFORMANCE STATE)
--   GRANT VIEW DEFINITION TO [atyadb];
--   GRANT SHOWPLAN TO [atyadb];
-- Server-scoped DMVs (OS memory, ring buffers, volumes) are not available on Azure SQL Database; the hub reports
-- them as "not collected" rather than failing.
--
-- Amazon RDS for SQL Server: the master user can grant VIEW SERVER STATE and VIEW ANY DEFINITION; CONNECT ANY
-- DATABASE is not grantable on RDS, so add the user to each database instead (CREATE USER ... FOR LOGIN).
-- ---------------------------------------------------------------------------------------------------------
