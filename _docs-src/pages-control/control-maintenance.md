title: Maintenance, clean-up and passwords
desc: Scheduled maintenance in the windows you set, removing data past its keep-by date, and rotating database account passwords.

Beyond fixing findings, AtyaDB Control runs routine work on a schedule — always within the limits and approvals you set.

## Scheduled maintenance

The **Housekeeping** specialist runs routine clean-up in the hours you choose — for example, reclaiming space or refreshing statistics. You set the window per server; work only runs inside it, and a [policy](control-fixes.html#policies) can approve it so it does not wait on a person each time.

## Old-data clean-up

The **Data Clean-up** specialist removes data that is past its keep-by date, following rules you define. Because deleting data is sensitive:

- It never deletes every row in a table — that is a [hard stop](control-fixes.html#risk-levels).
- Higher-impact clean-ups follow the normal [risk levels and approvals](control-fixes.html).

## Account passwords

AtyaDB Control can rotate database account passwords on a schedule.

- Passwords waiting on a scheduled change are **encrypted at rest**.
- On upgrade to a recent version, older readable copies are cleaned from the data file on first start (see the [release notes](control-releases.html)).

## Across engines

Scheduled maintenance, old-data clean-up and password rotation are available on PostgreSQL, MySQL, MariaDB, SQL Server and MongoDB. As with every change, each one runs through an executor login you control and is recorded in the [audit log](control-admin.html#audit-log).
