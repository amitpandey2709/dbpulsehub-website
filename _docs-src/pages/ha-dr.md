title: High availability and DR
desc: Monitor replication topology, failover readiness and split-brain risk, and run measured DR drills with DB Pulse Hub.

**HA clusters** groups your instances into replication clusters automatically and shows whether each could survive losing its primary.

![HA clusters with topology and readiness](img/ha.webp)

## Topology

The hub probes each instance every 30 seconds and draws the cluster: roles, health and lag. Replicas that it learns about but that are not registered are drawn with a dashed outline, and you can add them from there.

If replicas report addresses the hub cannot reach, for example behind NAT or in Docker, add a mapping under **Address translations**.

## Failover readiness

| Category | Weight | Examples |
|---|---|---|
| Failover readiness | 40% | A healthy candidate, matching settings, recent drill |
| Replication health | 35% | Links, lag, errors, log retention |
| Split-brain protection | 25% | One writable primary, quorum, fencing |

The result is **Failover ready**, **At risk** or **Not ready**, with an estimated RPO (how much data you could lose) and RTO (how long recovery could take). Set your own targets for each cluster.

CockroachDB and ClickHouse have no single primary, so fewer checks apply to them.

## DR drills

1. Select **Plan DR drill** and choose the type: switchover, failover, replica rebuild, backup restore, DR site or custom.
2. Edit the runbook that the hub generates for your engine.
3. Select **Start**, then carry out the steps with your own tools.
4. Select **Finish**, confirm the outcome and export the report.

While the drill runs, the hub probes every 5 seconds and measures the outage, the lag before it and any split-brain. Finished drills cannot be deleted, because they are evidence.

!!! warning "The hub never performs a failover"
    It prints the commands. Your team runs them, preferably in a maintenance window.
