title: Add-ons
desc: AtyaDB Control and the Agentic AI add-on: automation that works alongside AtyaDB Sight.

AtyaDB Sight watches your databases and never changes them. **AtyaDB Control** is a separate product for teams that also want help fixing what it finds.

## AtyaDB Control

AtyaDB Control scans PostgreSQL, MySQL, MariaDB, SQL Server and MongoDB, proposes changes, and can carry them out after approval.

- **Read-only until you decide otherwise.** Each server starts in a mode where nothing can be executed.
- **Approvals.** High-risk changes need two people. Nobody can approve their own request.
- **Accounts and roles.** Everyone signs in as a viewer, operator, approver or admin.
- **Checks and rollback.** A change is verified afterwards. If the check fails, it is rolled back where a rollback exists.
- **Your own runbooks.** Matching sections of your procedures appear next to findings.
- **Audit log.** Every scan, decision and change is recorded in a tamper-evident log.
- **Planning new databases.** It can turn a written request into a design, a cost estimate and deployment files for your team to run.

It runs in its own container and works alone or linked to the hub. When linked, it imports the hub's instances and findings. One database is free. The [paid plans](/pricing.html#control) are priced for each database server, and the Suite plan covers both products with one key.

## Agentic AI

Agentic AI is an optional part of **AtyaDB Control**, included in its Core + AI and Suite plans. It uses a language model to investigate issues and draft proposals. Without it, AtyaDB Control uses built-in rules and the same approval steps.

You choose the model provider: a hosted service, or a model on your own servers through Ollama, vLLM or a similar tool. An admin can switch the add-on off at any time. API keys are stored encrypted.

!!! warning "Know what is sent"
    With a hosted provider, issue details, query text and matching runbook passages leave your network. Literal values are removed from query text first, and you can stop query text being sent. You can also keep any runbook away from the AI. To keep everything inside, use a model you host yourself.

## Get either one

Email [hello@atyadb.com](mailto:hello@atyadb.com?subject=AtyaDB%20Control) for access and pricing.
