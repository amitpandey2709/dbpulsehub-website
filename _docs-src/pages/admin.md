title: Users and sign-in
desc: Manage AtyaDB Sight accounts: first admin, Admin and Viewer roles, lockouts, password resets and the sign-in audit.

Everyone signs in with their own account. There are two roles.

| Role | Can do |
|---|---|
| **Admin** | Everything: users, licences, settings, instances, scans and alert rules. |
| **Viewer** | See every page. Cannot change anything except their own password. |

The API enforces the roles as well as the pages.

## Create the first admin

A new hub shows a set-up screen that asks for a one-time token. Read it from the data volume:

```bash
docker exec atyadb-sight cat /data/first-admin-token.txt
```

The token is deleted once the admin exists. For unattended installs, set `ATYADB_ADMIN_USER` and `ATYADB_ADMIN_PASSWORD` instead.

## Add people

1. Open **Settings → Users & sign-ins**.
2. Select **New user**.
3. Enter a username and password, and choose a role.
4. Ask the person to change the password from the menu under their name.

On the same page you can change a role, reset a password, unlock, disable or delete an account. Disabling an account, resetting its password or demoting it to Viewer signs that person out everywhere.

The hub will not let you delete, disable or demote the last active admin.

## Review sign-ins

**Users & sign-ins** also lists sign-ins, failures and account changes: who, when and from which address. Entries are kept for 180 days.

## Reset a lost password

Another admin can reset it on **Users & sign-ins**. If nobody can sign in, reset it on the server that runs the hub.

```bash
docker exec -it atyadb-sight python scripts/atyadb_reset_password.py --user admin
```

You are asked for the new password twice. The account is also unlocked and enabled again. In place of `--user admin` you can use:

| Option | What it does |
|---|---|
| `--list` | List accounts and show which are locked or disabled |
| `--user admin --unlock-only` | Clear a lockout and keep the password |
| `--create-admin rescue` | Create a new admin called `rescue` |

The reset is recorded in the sign-in activity.

!!! note "On version 6.7.8"
    This command stops with an error on 6.7.8. [Upgrade](operations.html#upgrade) to the latest version first. Your data and accounts are kept.

## How sign-in is protected

- Passwords are hashed with scrypt and must have at least 12 characters.
- Five wrong passwords lock the account for 15 minutes. An address with 20 failures in 15 minutes is blocked for a while too.
- Session cookies are `HttpOnly` and `SameSite=Strict`, and `Secure` over HTTPS. The store keeps only a hash of each session token.
- Changes made from a browser must come from the hub's own address.

You can adjust the limits in [Configuration](configuration.html#core-and-security).

## Single sign-on (SSO)

AtyaDB Sight can federate sign-in to your own identity provider over **OpenID Connect** — Keycloak, Microsoft Entra ID, Google Workspace, Okta, or any OIDC provider. It is **off until you configure it**, and the hub's own password accounts keep working alongside it as a break-glass path. SSO only establishes *who* the person is and maps your provider's claims onto a Sight role (Admin or Viewer); the read-only viewer rules still apply.

Register AtyaDB Sight as a confidential OIDC client with your provider, set the redirect URI to `https://<your-host>/api/auth/sso/callback`, then set these environment variables:

| Variable | What it does |
| --- | --- |
| `DBPULSE_SSO_ENABLED` | `1` to turn SSO on. |
| `DBPULSE_SSO_ISSUER` | Your provider's issuer URL (the base of its `/.well-known/openid-configuration`). |
| `DBPULSE_SSO_CLIENT_ID` | The client ID you registered. |
| `DBPULSE_SSO_CLIENT_SECRET` | The client secret (keep it in a secret, not in an image). |
| `DBPULSE_SSO_REDIRECT_URL` | `https://<your-host>/api/auth/sso/callback`. |
| `DBPULSE_SSO_DEFAULT_ROLE` | Role for anyone without a mapped group: `viewer` (default) or `admin`. |
| `DBPULSE_SSO_ROLE_CLAIM` | The token claim holding the person's groups. Default `groups`. |
| `DBPULSE_SSO_ROLE_MAP` | Map a group to `admin`, e.g. `dba-admins=admin`. A mapped group can only *raise* the default role, never lower it. |
| `DBPULSE_SSO_ALLOWED_DOMAINS` | Optional comma-separated e-mail domains allowed to sign in, e.g. `example.com`. |
| `DBPULSE_SSO_PASSWORD_LOGIN` | `0` to hide the password form and require SSO (keep `1` for a break-glass path). |

Only verified e-mail addresses are accepted. On first sign-in a matching local account (same e-mail) is linked; otherwise an account is created automatically with the mapped role. Each sign-in re-syncs the role from your provider, without ever removing your last admin. Sign-in is still protected by HTTPS; put the hub behind HTTPS if people reach it over a network.

> **Cross-product SSO.** Point AtyaDB Sight and [AtyaDB Control](control-admin.html#single-sign-on-sso) at the same identity provider and people sign in to both with one set of credentials.
