title: Design a new database
desc: Turn a written request into a database design, a cost estimate and deployment files your team runs with its own tools.

AtyaDB Control can help plan a **new** database, not just look after existing ones. You describe what you need; it produces a design you can review and the files to build it.

## What you get

- **A design.** The engine, version, sizing and layout that fit your request.
- **A cost estimate.** Roughly what the design will cost to run.
- **Deployment files.** Infrastructure files your team runs with its own tools, such as Terraform.

AtyaDB Control does **not** reach into your cloud account and create servers itself. It gives you reviewable files; your team applies them.

## Supported engines

Designs are available for **PostgreSQL, MySQL and MariaDB**. SQL Server and MongoDB are not covered yet.

| Engine | Design and deployment files |
| --- | --- |
| PostgreSQL | Yes |
| MySQL | Yes |
| MariaDB | Yes |
| SQL Server | Not yet |
| MongoDB | Not yet |

## How it fits the workflow

A design is a proposal like any other: you review it before anything is used, and your team keeps control of what actually runs in your environment. Once the new server exists, add it to AtyaDB Control to scan and look after it like the rest.
