title: Find your way around
desc: A tour of the DB Pulse Hub interface: dashboard, time range, instance pages, saved views, preferences and help.

The menu on the left has five sections:

| Section | What it is for |
|---|---|
| **Analysis** | Day-to-day work: dashboard, instances, events, recommendations, backups |
| **Reports** | Comparisons and exploration |
| **Assurance** | Health, security, query tuning and live metrics across all instances |
| **Settings** | Instances, alert rules, notifications, licences, tags |
| **Help** | Guide, cookbook, release notes and self monitoring |

## Dashboard

One tile per instance, with total time, executions, CPU, memory and disk for the selected period.

![Dashboard with status tiles](img/dashboard.webp)

The colour shows the status:

| Status | Meaning |
|---|---|
| Healthy | No open alerts and a health grade of C or better |
| Health grade D/F | The latest assessment scored below 60 |
| Open alerts | At least one incident is open |
| Collection stale | The hub has missed several samples |
| Unreachable | The hub cannot connect |
| Monitoring off | You paused monitoring |

Use **Group by**, **Sort by** and **Filter by** to arrange the tiles by environment, engine, tag, host or score.

## Time range

The time range at the top right applies to every page. Choose a preset, a calendar period such as *Yesterday*, or your own dates. The arrows step backwards and forwards. Drag across an activity chart to zoom in.

- **Copy link** gives a colleague the same page with the same time window.
- **Save view** keeps it under **Settings → Saved views**.

## Instance page

Select a tile to open the instance:

| Tab | Shows |
|---|---|
| **Activity** | [Where time went](activity.html), by statement, wait, user, client and more |
| **SQL statistics** | Exact figures for each statement |
| **Metrics** | A chart for each statistic collected |
| **Host metrics** | CPU, memory and disk |
| **Events** | Alerts and [changes](events.html) on this instance |
| **Blocking** | Who is waiting for whom |
| **Parameters** | Server settings |
| **Objects** | Tables, indexes, columns and schema history |
| **Backups** | The current backup chain |
| **More** | Health, security, HA/DR, query tuning and live metrics |

## Hosts and versions

**Hosts** ranks the machines behind your instances. CPU, memory and disk come from what the database reports or the size you entered, so some engines show less.

**DB versions** lists every version you run, when support ends and which update is available.

![DB versions: support status for each instance](img/dbversions.webp)

## Preferences

**Settings → Preferences** has the light and dark themes, the time zone, and the collection intervals and thresholds. **Settings → Statistics** and **SQL statistics** let an admin choose what is stored for each engine.
