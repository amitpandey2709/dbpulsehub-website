title: Quickstart
desc: Run AtyaDB Control in Docker, create the first admin with a setup code, and add your first database server.

This guide gets you from nothing to one connected server. It suits a trial on your own machine or a small VM. For a company-wide set-up behind HTTPS, see [Install and upgrade](control-install.html) and [Production deployment](/docs/deployment.html).

## Before you start

- Docker Engine on Linux, or Docker Desktop on Windows or macOS.
- A machine that can reach each database's port.
- Someone who can create a login on the database.

## 1. Run AtyaDB Control

```bash
docker run -d --name atyadb-control \
  -p 8090:8090 \
  -v atyadb-control-data:/data \
  --restart unless-stopped \
  atyadb/atyadb-control:0.16.4
```

In Windows PowerShell, put the command on one line without the backslashes, or use the [installer script](control-install.html#windows).

## 2. Create the first admin

On first start the app needs a one-time **setup code** before anyone can claim it. Read it from the container:

```bash
docker exec atyadb-control python -m app.auth setup-code
```

Open `http://localhost:8090`, paste the setup code, and choose a username and a password of at least 12 characters. See [Users, roles and approvals](control-admin.html) for adding the rest of your team.

## 3. Add a database server

1. On **Servers**, select **Add server**.
2. Choose the engine, and enter the host, port and an executor login (start with a read-only one — nothing can be changed until you allow it).
3. Select **Test connection**, then **Add**.

The first scan runs straight away. Findings appear ranked by severity.

!!! note "Connecting to a database on the same machine"
    Inside the container, `localhost` means the container itself. With Docker Desktop, use `host.docker.internal` as the host name.

## 4. Read a finding and a fix

Open a finding to see the [investigation](control-findings.html) and, where there is one, a [proposed fix](control-fixes.html) with its risk level and the approvals it needs. Nothing runs until someone approves it.

## Next steps

- Decide [which servers can be changed and who approves](control-fixes.html#approvals).
- Add a [licence key](control-licensing.html) to manage more than one database server.
- Turn on [Agentic AI](control-ai.html) if you want a model to investigate (Core + AI and Suite plans).
