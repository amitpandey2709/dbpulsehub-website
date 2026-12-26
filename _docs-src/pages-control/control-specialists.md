title: The specialists
desc: The twelve specialists in AtyaDB Control, what each one looks after, and which can use an AI model.

AtyaDB Control is organised as **twelve specialists**. Each looks after its own area. Triage sends every finding to the right one. All twelve are included in every plan; nine can also use an [AI model](control-ai.html) on the Core + AI and Suite plans.

## What each one does

| Specialist | What it looks after | Core | Core + AI / Suite |
| --- | --- | --- | --- |
| Ask | Answers questions about your databases | Rules | Rules + AI |
| Triage | Sends each finding to the right specialist | Rules | Rules + AI |
| Server Health | Replication and server settings | Rules | Rules + AI |
| Resource Use | Memory, disk use, and indexes that cost too much | Rules | Rules + AI |
| Query Tuning | Slow statements and missing indexes | Rules | Rules + AI |
| Access Guard | Accounts, privileges and encryption | Rules | Rules + AI |
| Recovery Check | Whether a server could be recovered | Rules | Rules + AI |
| Live Activity | Sessions, locks and long transactions | Rules | Rules + AI |
| Headroom | Growth, and how close you are to a limit | Rules | Rules + AI |
| Housekeeping | Routine clean-up in the hours you set | Rules | Rules |
| Data Clean-up | Removing data past its keep-by date | Rules | Rules |
| Switchover Planner | Switchover and replica plans | Rules | Rules |

Housekeeping, Data Clean-up and Switchover Planner always use the built-in rules. MongoDB always uses the built-in rules across every specialist.

!!! note "No specialist acts on its own"
    Whatever analysis a specialist does, it cannot run a change without approval. See [Fixes, approvals and rollback](control-fixes.html).

## Ask

**Ask** answers questions about your databases in plain language — for example, "which servers have no recent backup?" It reads the same evidence the other specialists use, and respects your [runbooks](control-fixes.html#runbooks). On Core it uses rules; on Core + AI and Suite it can use a model.
