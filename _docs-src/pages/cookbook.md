title: Cookbook
desc: Short step-by-step recipes for common DB Pulse Hub tasks.

Short recipes for common jobs. The same recipes are in the hub under **Help → Cookbook**.

## Find out why a database was slow

1. Set the time range in the top bar to the slow period. You can also drag across a chart to zoom in.
2. Open the instance. The **Activity** tab shows where the time went.
3. Switch the chart to **Wait states**, then select the biggest wait or statement to filter everything else by it.
4. Open **Reports → Activity comparison** and compare the window with the same time yesterday.
5. Check **Event history** for a deployment, parameter change or plan change in the same window.

## Investigate blocking

1. Open the instance and select **Blocking**.
2. Find the session at the head of the chain and see its statement, client and how long it has been open.
3. If you decide to end it, do so from your own SQL client. The hub is read-only.

## Check that you could recover

1. Open **Backups**. Each database shows its latest full, differential and log backup.
2. Sort by **Worst RPO** to find the databases that would lose the most data.
3. If your backup tool leaves no trace in the database, [report its runs to the hub](backups.html#report-runs-from-your-backup-tool).

## Prepare evidence for an audit

1. Open **Security** and scan the instances in scope.
2. Review privileged and inactive accounts. Record approved exceptions with a reason and an expiry date.
3. Select **Evidence report** and choose the framework and format.

## Rehearse a failover

1. Open **HA clusters**, choose the cluster and read its **Readiness** tab.
2. Select **Plan DR drill** and edit the generated runbook.
3. Start the drill, then carry out the steps with your own tools. The hub measures the outage and data loss.
4. Finish the drill and export the report.

## Mark deployments on the charts

Post an event from your CI/CD pipeline after each release. See [Record a deployment](api.html#record-a-deployment).

## Compare two servers' settings

1. Open **Reports → Parameter comparison**.
2. Choose two instances, or one instance at two points in time.
3. Select **Compare**. Unchanged settings are hidden unless you ask for them.
