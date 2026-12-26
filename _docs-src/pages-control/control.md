title: AtyaDB Control
desc: AtyaDB Control is a self-hosted virtual DBA that investigates problems, proposes the exact fix, and carries it out after your team approves.

**AtyaDB Control** is one web application you run on your own server. It connects to each database with its own login, scans for performance and security problems, works out the cause, and writes the exact fix. Nothing runs until your team approves it, and every change is checked afterwards and recorded in a tamper-evident log.

It is the "do" half of AtyaDB. Where [AtyaDB Sight](/sight.html) watches and never changes anything, AtyaDB Control proposes and — once you allow it — carries out changes.

!!! note "Public preview"
    AtyaDB Control is in public preview. You can use it today, but some features are still being finished. Scans, backups and planned switchovers on MySQL and MariaDB have been tested on real servers; try other changes on a test database first.

## What it does

- **Finds the worst problems first.** Every server is scanned on your schedule. Findings are ranked by severity and repeats are merged into one entry.
- **Explains the cause.** Each finding goes to the [specialist](control-specialists.html) for that area, which gathers evidence and reaches a conclusion you can read.
- **Proposes the exact fix.** You get the statements, the risk level, what the change affects, and the way to undo it where one exists.
- **Acts only after approval.** Every server starts read-only. You choose which servers can be changed and who approves. High-risk changes need [two people](control-fixes.html#approvals).
- **Checks its own work.** A change is verified afterwards and rolled back if the check fails and a rollback exists.
- **Keeps a record.** Requests, approvals and account changes go into an [audit log](control-admin.html#audit-log) that shows if anyone altered it.

## Databases it works with

| Engine | Notes |
| --- | --- |
| PostgreSQL | Scans, fixes, maintenance, backups, failover and switchover |
| MySQL | Full feature set; switchovers live-tested on 8.4 |
| MariaDB | Full feature set; switchovers live-tested on 11.8 |
| SQL Server | Scans, fixes, maintenance and backups (writes its own backup file) |
| MongoDB | Scans, fixes, maintenance and backups; always uses built-in rules |

## Where to start

<div class="cards" markdown="0">
<a class="dcard" href="control-quickstart.html"><h3>Quickstart</h3><p>Run AtyaDB Control in Docker, create the first admin and add a server.</p></a>
<a class="dcard" href="control-architecture.html"><h3>How it works</h3><p>Scan, investigate and fix — and where each step runs.</p></a>
<a class="dcard" href="control-fixes.html"><h3>Fixes &amp; approvals</h3><p>Risk levels, who must approve, checks and rollback.</p></a>
<a class="dcard" href="control-specialists.html"><h3>The specialists</h3><p>The twelve specialists and what each one looks after.</p></a>
<a class="dcard" href="control-install.html"><h3>Install &amp; upgrade</h3><p>Docker on Linux and Windows, and how to move up a version.</p></a>
<a class="dcard" href="control-licensing.html"><h3>Licences &amp; plans</h3><p>Core, Core + AI and Suite, priced per database server.</p></a>
</div>

Screenshots in this documentation show the product's built-in demo, which uses simulated databases.
