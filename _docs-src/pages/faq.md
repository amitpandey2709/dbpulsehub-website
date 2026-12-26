title: FAQ
desc: Common questions about AtyaDB Sight: agents, privacy, load on your databases, licences, sign-on and support.

## Is this a rebranded product?

Yes. AtyaDB Sight and AtyaDB Control are refreshed names for established products. Your existing settings, database users and licence keys keep working without any changes.

## Do I need to install agents?

No. The hub connects over the network with a read-only login. Nothing is installed on the database servers.

## Can it change my databases?

No. It never runs DDL, configuration changes, backups or failovers, and the scripts create accounts without write privileges on your data.

## Can the monitoring account read my data?

It depends on the engine. On PostgreSQL, SQL Server, Oracle, Redis, CockroachDB and ClickHouse, the standard script gives access to statistics and metadata, not to your tables or keys. On MySQL and MongoDB it includes read access, which execution plans and size reporting need. The [MySQL](mysql.html) and [MongoDB](mongodb.html) pages explain how to tighten it.

## Does any data leave my network?

The hub does not send data to us and never contacts a licence server. It sends messages out only through the notification channels you set up. The optional AtyaDB Control product has [its own considerations](addons.html#agentic-ai).

## How much load does it add?

It keeps one connection per instance for sampling and runs a handful of catalog queries every 15 seconds. In our tests a sample took 6 to 90 milliseconds. You can lengthen the interval or switch monitoring off for an instance.

## How many databases can I monitor for free?

One instance, with every feature and no time limit. See [Licences](licensing.html).

## Does a replica need its own licence?

Yes, if you register it. Every registered instance counts as one.

## What happens when my licence expires?

It keeps counting for 14 days. After that, instances you have already added are still monitored, but you cannot add more than your remaining allowance.

## Does it support single sign-on?

Yes. AtyaDB Sight can federate sign-in to your own identity provider over OpenID Connect (Keycloak, Entra ID, Google Workspace, Okta, any OIDC provider) and map groups to the Admin and Viewer roles. It is off until you configure it, and the hub's own password accounts keep working alongside it. See [Single sign-on](admin.html#single-sign-on-sso).

## Can it run without internet access?

Yes. See [Offline install](install-offline.html).

## Can I run two hubs for high availability?

Not on the same data. Run one hub, back up its volume, and restart it elsewhere if the server fails. Your databases are not affected while the hub is down.

## Does it run on ARM?

The published image is for x86-64 only.

## Can I use PostgreSQL or MySQL for the hub's own data?

No. The hub keeps its data in SQLite inside its volume.

## How do I get help?

Copy the summary under **Help → Support** in the hub and email it to [hello@atyadb.com](mailto:hello@atyadb.com). It contains versions and counts, not host names, passwords or keys.
