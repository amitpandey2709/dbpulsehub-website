// Least-privilege MongoDB account for AtyaDB Sight. Run in mongosh against the primary / mongos:
//   mongosh "mongodb://admin@host:27017/admin" sql/mongodb_monitoring_user.js
// clusterMonitor: serverStatus, hostInfo, getCmdLineOpts, replSetGetStatus, currentOp, getLog, oplog stats
// readAnyDatabase: listDatabases + dbStats for the inventory (drop it to see only database names/sizes)
db.getSiblingDB("admin").createUser({
  user: "dbpulse",
  pwd: passwordPrompt(),
  roles: [
    { role: "clusterMonitor", db: "admin" },
    { role: "readAnyDatabase", db: "admin" },
  ],
  mechanisms: ["SCRAM-SHA-256"],
});
// Security & Compliance (v3.0): lets AtyaDB Sight read user and role definitions (usersInfo / rolesInfo) for the
// privilege, inactive-account and authentication checks. viewUser/viewRole only - no ability to change users.
// usersInfo { forAllDBs: true } is authorized against the cluster resource, so viewUser is granted there as well
// (without it the scan cannot list users; v6.3.2 fix). Existing installs: run the updateRole() below once.
db.getSiblingDB("admin").createRole({
  role: "dbpulseUserViewer",
  privileges: [
    { resource: { db: "", collection: "" }, actions: ["viewUser", "viewRole"] },
    { resource: { cluster: true }, actions: ["viewUser"] },
  ],
  roles: [],
});
//   db.getSiblingDB("admin").updateRole("dbpulseUserViewer", { privileges: [
//     { resource: { db: "", collection: "" }, actions: ["viewUser", "viewRole"] },
//     { resource: { cluster: true }, actions: ["viewUser"] }] });
db.getSiblingDB("admin").grantRolesToUser("dbpulse", [{ role: "dbpulseUserViewer", db: "admin" }]);
// Query performance (v5.0): reads the database profiler (system.profile) of the databases you want analysed and runs
// explain (covered by readAnyDatabase). Enable the profiler for slow operations on each of those databases, e.g.
//   db.getSiblingDB("shop").setProfilingLevel(1, { slowms: 100 })
// and list them below so the monitoring account may read their system.profile collection:
const profiledDbs = []; // e.g. ["shop", "catalog"]
if (profiledDbs.length) {
  db.getSiblingDB("admin").createRole({
    role: "dbpulseProfileReader",
    privileges: profiledDbs.map((d) => ({ resource: { db: d, collection: "system.profile" }, actions: ["find"] })),
    roles: [],
  });
  db.getSiblingDB("admin").grantRolesToUser("dbpulse", [{ role: "dbpulseProfileReader", db: "admin" }]);
}
// Schema history (v5.1) reads listCollections options (views, JSON-schema validators; fingerprinted only) - covered
// by readAnyDatabase. Backups (v5.3) read the oplog window from local.oplog.rs (first and last entry only), which
// clusterMonitor allows on replica-set members. MongoDB keeps no backup catalog: report mongodump / snapshot runs
// with scripts/dbpulse_backup_report.py.
