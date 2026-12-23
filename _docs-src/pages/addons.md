title: Add-ons
desc: Virtual DBA and the Agentic AI add-on: automation that works alongside DB Pulse Hub.

DB Pulse Hub watches your databases and never changes them. **Virtual DBA** is a separate product for teams that also want help fixing what it finds.

## Virtual DBA

Virtual DBA scans PostgreSQL, MySQL, MariaDB, SQL Server and MongoDB, proposes changes, and can carry them out after approval.

- **Read-only until you decide otherwise.** Each server starts in a mode where nothing can be executed.
- **Approvals.** High-risk changes need two people. Nobody can approve their own request.
- **Checks and rollback.** A change is verified afterwards and rolled back if it fails.
- **Audit log.** Every scan, decision and change is recorded in a tamper-evident log.
- **Provisioning.** It can turn a written request into a new, monitored database.

It runs in its own container and works alone or linked to the hub. When linked, it imports the hub's instances and findings. One database is free, and a single bundle key can cover both products.

## Agentic AI

Agentic AI is an optional, separately licensed part of **Virtual DBA**. It uses a language model to investigate issues and draft proposals. Without it, Virtual DBA uses built-in rules and the same approval steps.

You choose the model provider: a hosted service, or a model on your own servers through Ollama, vLLM or a similar tool. An admin can switch the add-on off at any time. API keys are stored encrypted.

!!! warning "Know what is sent"
    With a hosted provider, issue details and query text leave your network. Literal values are removed from query text first, and you can stop query text being sent. To keep everything inside, use a model you host yourself.

## Get either one

Email [hello@dbpulsehub.com](mailto:hello@dbpulsehub.com?subject=Virtual%20DBA) for access and pricing.
