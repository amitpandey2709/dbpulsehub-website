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
- Single sign-on (SSO) is optional and off until you configure it — see below.
- If people reach AtyaDB Control over a network, put it [behind HTTPS](control-install.html#put-it-behind-https).

## Single sign-on (SSO)

AtyaDB Control can federate sign-in to your own identity provider over **OpenID Connect** — Keycloak, Microsoft Entra ID, Google Workspace, Okta, or any OIDC provider. It is **off until you configure it**, and password sign-in keeps working alongside it as a break-glass path. SSO only establishes *who* the person is and maps your provider's claims onto a Control role; it never grants a licence and never bypasses the role or approval checks.

Register AtyaDB Control as a confidential OIDC client with your provider, set the redirect URI to `https://<your-host>/api/auth/sso/callback`, then set these environment variables:

| Variable | What it does |
| --- | --- |
| `VDBA_SSO_ENABLED` | `1` to turn SSO on. |
| `VDBA_SSO_ISSUER` | Your provider's issuer URL (the base of its `/.well-known/openid-configuration`). |
| `VDBA_SSO_CLIENT_ID` | The client ID you registered. |
| `VDBA_SSO_CLIENT_SECRET` | The client secret (keep it in a secret, not in an image). |
| `VDBA_SSO_REDIRECT_URL` | `https://<your-host>/api/auth/sso/callback`. |
| `VDBA_SSO_DEFAULT_ROLE` | Role for anyone who signs in without a mapped group. Default `viewer`. |
| `VDBA_SSO_ROLE_CLAIM` | The token claim holding the person's groups. Default `groups`. |
| `VDBA_SSO_ROLE_MAP` | Map groups to roles, e.g. `dba-admins=admin,dba-ops=operator`. A mapped group can only *raise* the default role, never lower it. |
| `VDBA_SSO_ALLOWED_DOMAINS` | Optional comma-separated e-mail domains allowed to sign in, e.g. `example.com`. |
| `VDBA_SSO_PASSWORD_LOGIN` | `0` to hide the password form and require SSO (keep `1` for a break-glass path). |

Only verified e-mail addresses are accepted. On first sign-in a matching local account (same e-mail) is linked; otherwise an account is created automatically with the mapped role. Each sign-in re-syncs the role from your provider, so group changes take effect on the next login — without ever removing your last administrator. Keep at least one local admin password for emergencies.

> **Cross-product SSO.** Point AtyaDB Control and [AtyaDB Sight](admin.html#single-sign-on-sso) at the same identity provider and people sign in to both with one set of credentials.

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
