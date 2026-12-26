title: Licences
desc: How AtyaDB Sight licences work: free allowance, registering a key, expiry, hub binding and what counts as an instance.

The hub monitors **one instance for free**, with every feature and no time limit. To monitor more, register a licence key.

| Plan | Database instances |
|---|---|
| Free | 1 |
| Startup | 3 |
| Growth | 10 |
| Business | 25 |
| Enterprise | 50 or more |

The number is the plan's total: with a Startup key the hub monitors three instances, not three more than the free one. Prices are on the [Pricing](/pricing.html) page.

Keys issued before version 6.7.10 still add to the two instances that were free at the time.

## Register a key

1. Sign in as an admin and open **Settings → Licences**.
2. Select **Register key** and paste the key, which begins with `ATYA1-`.

The new allowance applies at once. Keys add up, so you can register another one later. When a new key replaces an old one, delete the old key. The **Covers** column shows which products a key unlocks.

Keys are checked on the hub itself. It never contacts a licence server, so keys also work offline.

## What counts as an instance

Every registered instance counts once. Each replica, cluster member and RAC instance that you register counts as one.

## If a key is tied to one hub

Some keys work on a single hub only. The **Licences** page shows this hub's ID. Include it when you order such a key. The ID is kept in the data volume, so it survives upgrades and new containers.

## When you reach the limit

| Situation | What happens |
|---|---|
| All licences are in use | Existing instances stay monitored. Adding another is refused. |
| A key is about to expire | A banner appears. |
| A key has expired | It keeps counting for 14 more days, then stops. |
| You have more instances than licences | All of them stay monitored, but you cannot add more. |

## Downloads page

**Settings → Downloads** shows how many licences are in use. Anyone who is signed in can also get the monitoring-user scripts, the production files and the guides there.

![The Downloads page](img/downloads.webp)
