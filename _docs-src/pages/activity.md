title: Activity and blocking
desc: Investigate slow periods in AtyaDB Sight with time spent, wait states, drill-down filters and the blocking view.

Start here when someone says the database was slow. The **Activity** tab shows how much time sessions spent working or waiting, and on what.

![The Activity tab of one instance](img/activity.webp)

## Read the chart

- **Activity** shows time spent as bars and executions as a line. If bars grow while the line stays flat, each execution got slower.
- **Wait states** splits the same time by what sessions waited for: CPU, I/O, locks and so on.
- Triangles and markers are alerts, changes and custom events. Select one to open it.

The boxes above the chart compare this period with the one before it.

## Drill down

Below the chart are tabs for **Statements, Waits, Databases, Sessions, Clients, Users** and **Programs**. Select a row to filter the whole page by it. Filters add up, so you can go from a statement to the user who ran it and then to the client it came from.

## Where the figures come from

| Figure | Source |
|---|---|
| Total time, executions, average time, statements | Exact counters kept by the database |
| Waits, sessions, clients, users, programs | Samples of active sessions, taken every 15 seconds by default |

Statements that finish between two samples can be under-represented in the sampled figures. When you filter by a sampled value such as a user, executions are not shown, because they cannot be known.

## Blocking

The **Blocking** tab shows sessions that are waiting for a lock now, who holds it, and past lock and deadlock incidents.

![Blocking: current waits and past incidents](img/blocking.webp)

The session at the head of the chain is the one to look at. Redis has no lock view, because it runs commands one at a time.

## Compare two periods

**Reports → Activity comparison** puts two periods or two instances side by side: waits, statements and metrics, with the change in each.

![Activity comparison report](img/compare.webp)
