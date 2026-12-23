title: Events and schema changes
desc: Track parameter, version, schema, topology and plan changes, plus your own deployments, on one timeline.

**Event history** puts everything that happened on one timeline, so you can match a slowdown with its cause.

![Event history](img/events.webp)

| Kind | Examples | Created by |
|---|---|---|
| **Changes** | Parameter, version, schema, topology and plan changes | The hub, when it notices them |
| **Custom events** | Deployments, maintenance, incidents | You, or your CI/CD pipeline |
| **Alerts** | Lock waits, replication lag, alert rules | The hub |

Select **Analyse** on an event to open the activity around it. You can also assign an event, set its status and add notes.

## Add your own events

Select **Add event**, or [post one from your pipeline](api.html#record-a-deployment). Define your own types under **Settings → Event types**.

## Schema history

After each assessment the hub records the structure of each database and compares it with the previous one. The **Objects** tab shows the result: tables, indexes, columns, views and routines, plus a **Schema history** of what was created, changed or dropped.

![The object browser](img/objects.webp)

- Changes are found at the next assessment, so the time shown is when the hub noticed.
- View and routine definitions are stored as fingerprints. You can see that one changed, but not its text.
- Per instance, the hub covers up to 25 databases, 2,000 tables, 4,000 indexes and 30,000 columns.

**Reports → Schema comparison** compares two databases, for example staging and production. **Reports → Parameter comparison** does the same for settings.
