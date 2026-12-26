title: Users, roles and approvals
desc: The four roles in AtyaDB Control, how people sign in, who can approve changes, and the tamper-evident audit log.

Every person gets their own account, and every decision carries a name. An administrator adds people and can switch an account off.

## Roles

There are four roles:

| Role | Can do |
| --- | --- |
| Viewer | See servers, findings, investigations and the audit log |
| Operator | The above, and request changes |
| Approver | The above, and approve changes |
| Admin | The above, and manage people, servers and settings |

## Signing in

- Each person has their own username and password.
- An administrator adds people and can switch an account off at any time.
- Single sign-on (SSO) is not built in yet. If people reach AtyaDB Control over a network, put it [behind HTTPS](control-install.html#put-it-behind-https).

## Who can approve

- **One approver** (or a [policy](control-fixes.html#policies)) is enough for low and medium-risk changes.
- **High-risk changes need two distinct approvers.**
- **Nobody can approve a change they requested** — the person who proposes a change cannot also approve it.

See [Fixes, approvals and rollback](control-fixes.html) for how risk levels map to approvals.

## Audit log

Every scan, decision and change is recorded, with the name of the person who proposed and approved it.

- **Tamper-evident.** The log is chained so it shows if an entry was altered or removed.
- **Exportable.** You can export it as evidence for a review.
- **Complete.** Requests, approvals, account changes and settings changes are all captured.

The audit log is also reachable through the [API](control-api.html) for your own automation and archiving.
