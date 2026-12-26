title: FAQ
desc: Common questions about AtyaDB Control — whether it changes databases on its own, what is sent to AI, whether you need AtyaDB Sight, and what public preview means.

## Can it change a database without asking?

Not by default. Every server starts read-only. If you allow changes, each one needs approval from people or from a [policy](control-fixes.html#policies) you wrote. Policies cannot cover high-risk changes, and some actions — dropping a database, or deleting every row in a table — are never allowed by anyone.

## Is my data sent to an AI model?

Only if you switch on [Agentic AI](control-ai.html) and choose a hosted model. In that case, issue details, query text and matching runbook passages leave your network. Values are removed from query text first. You can stop query text being sent, and keep any runbook away from the AI. If you run the model on your own servers, nothing leaves them.

## Do I need AtyaDB Sight as well?

No. AtyaDB Control does its own scans. Linking the two brings in the servers and findings you already have in [AtyaDB Sight](/sight.html), and the Suite plan licenses Sight for each covered server.

## What does public preview mean?

You can use it today, but some features are still being finished. Scans, backups, and planned switchovers on MySQL and MariaDB have been tested on real servers. Many other changes have mostly been tested on simulated ones, so try them on a test database first.

## How do people sign in?

Each person has their own username and password, and one of four [roles](control-admin.html). An administrator adds people and can switch an account off. **Single sign-on** over OpenID Connect is optional: point it at your own identity provider (Keycloak, Entra ID, Google Workspace, Okta, any OIDC provider) and map groups to roles — see [Single sign-on](control-admin.html#single-sign-on-sso). It is off until configured, and password sign-in keeps working alongside it. If people reach it over a network, put it behind HTTPS.

## What happens if it restarts in the middle of something?

Work is saved before it starts. Scans, investigations and backups start again. A change that was cut off is never repeated by itself: it tells you how far it got, so a person can check and decide.

## Which databases does it support?

PostgreSQL, MySQL, MariaDB, SQL Server and MongoDB. Some features vary by engine — [provisioning](control-provisioning.html) covers PostgreSQL, MySQL and MariaDB, and MongoDB always uses the built-in rules. See the [overview](control.html) for the per-engine summary.
