title: How it works
desc: The scan, investigate and fix pipeline behind AtyaDB Control, and where each step runs.

AtyaDB Control is a single container that holds its own data. It reaches each database over the network with a login you give it. Nothing is installed on the database servers.

## The pipeline

Every finding moves through the same three stages.

1. **Scan.** A quick, read-only check of one server against rules written for its engine — settings, statements, indexes, accounts and replication. Scans run on your schedule, and you can start one at any time.
2. **Investigate.** Each finding goes to the [specialist](control-specialists.html) for its area. The specialist gathers evidence, using built-in rules or an [AI model](control-ai.html) on the Core + AI and Suite plans, and reaches a conclusion. You can open every query it used.
3. **Fix with approval.** The specialist writes the exact statements. People approve, or a [policy](control-fixes.html#policies) you wrote approves lower-risk work. The result is checked afterwards and rolled back if the check fails and a rollback exists.

See [Findings and investigations](control-findings.html) and [Fixes, approvals and rollback](control-fixes.html) for each stage in detail.

## Where things run

- **The app** runs wherever you put the container — your own server or VM.
- **Scans and investigations** connect out to the database over its normal port.
- **Changes** run through an executor login you control. Each server starts read-only; you decide which may be changed.
- **Backups** for SQL Server are written by the server itself; for the other engines the file is saved where AtyaDB Control runs. See [Backups and restore drills](control-backups.html).

## Safety that cannot be switched off

- **Hard stops.** Dropping a database, or deleting every row in a table, is always blocked — no role, policy or runbook can allow it.
- **Approvals.** [High-risk changes](control-fixes.html#risk-levels) need two distinct approvers. Nobody can approve a change they requested.
- **Runbooks inform, they do not unlock.** Your own procedures appear next to a finding, but a runbook can never allow a blocked statement or skip an approval.

## If it restarts mid-task

Work is saved before it starts. Scans, investigations and backups start again on their own. A change that was cut off is **never repeated automatically** — the app tells you how far it got so a person can check and decide.

## Does it need AtyaDB Sight?

No. AtyaDB Control does its own scans. Linking it to [AtyaDB Sight](/sight.html) brings in the servers and findings you already have there, and the **Suite** plan licenses Sight for each covered server. See [Licences and plans](control-licensing.html).
