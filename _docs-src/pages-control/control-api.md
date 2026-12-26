title: API and automation
desc: Reach AtyaDB Control from your own tools — list servers and findings, trigger scans, read proposals and export the audit log.

AtyaDB Control is a web application with an HTTP API, so you can fit it into your own automation. The same roles and approvals apply through the API as in the UI.

## What you can automate

- **List servers and findings**, and read an investigation and its evidence.
- **Trigger a scan** on a server instead of waiting for the schedule.
- **Read proposed fixes**, their risk level and status.
- **Export the audit log** for archiving or a review.

## What the API will not do

The API does not bypass the safety model:

- Approvals still apply — a high-risk change still needs [two distinct approvers](control-fixes.html#approvals).
- [Hard stops](control-fixes.html#risk-levels) — dropping a database, or deleting every row in a table — are refused through the API just as in the UI.
- A server that is read-only stays read-only until you allow changes.

## Authentication

Calls authenticate as a user, with that user's role. Give automation its own account with the least role it needs — often **viewer** (to read) or **operator** (to request changes), leaving approvals to people.

!!! note "Keep it behind HTTPS"
    If anything other than the local machine calls the API, run AtyaDB Control [behind HTTPS](control-install.html#put-it-behind-https) so credentials are never sent in the clear.
