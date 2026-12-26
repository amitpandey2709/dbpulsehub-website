title: Findings and investigations
desc: How AtyaDB Control turns a scan into ranked findings, and how a specialist investigates the cause with evidence you can read.

A **scan** is a read-only check of one server. What it surfaces becomes a list of findings; opening one shows you the investigation behind it.

## Findings

- **Ranked by severity.** Critical and high problems come first, so you see what matters without reading past noise.
- **Merged.** Repeats of the same problem are rolled into one entry, with a count, rather than listed many times.
- **Scoped to a server.** Each finding names the server, the area (settings, statements, indexes, accounts, replication) and what triggered it.

You can start a scan at any time, or let it run on the schedule you set per server.

## Investigations

Open a finding and AtyaDB Control shows the investigation: the specialist's conclusion and the evidence it used.

- **One specialist per area.** Triage sends each finding to the right [specialist](control-specialists.html) — query tuning, access, resource use, and so on.
- **Evidence you can open.** Every query the specialist ran as evidence is listed, so you can see exactly what it looked at.
- **Rules or AI.** On Core, the analysis uses built-in rules. On Core + AI and Suite, nine specialists can also use an [AI model](control-ai.html). MongoDB always uses the built-in rules.

!!! note "Your runbooks, next to the finding"
    If you have added [runbooks](control-fixes.html#runbooks), the matching sections appear beside the finding. They help you decide; they never change what is allowed.

## From a finding to a fix

Where there is a safe, specific change, the investigation ends in a [proposed fix](control-fixes.html): the exact statements, the risk level, what it affects, and the way to undo it where one exists. Nothing runs until it is approved.

Some findings are informational — they tell you something to watch, with no change to make. Those simply stay on the list until the next scan clears them.
