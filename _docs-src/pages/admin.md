title: Users and sign-in
desc: Manage DB Pulse Hub accounts: first admin, Admin and Viewer roles, lockouts, password resets and the sign-in audit.

Everyone signs in with their own account. There are two roles.

| Role | Can do |
|---|---|
| **Admin** | Everything: users, licences, settings, instances, scans and alert rules. |
| **Viewer** | See every page. Cannot change anything except their own password. |

The API enforces the roles as well as the pages.

## Create the first admin

A new hub shows a set-up screen that asks for a one-time token. Read it from the data volume:

```bash
docker exec dbpulse-hub cat /data/first-admin-token.txt
```

The token is deleted once the admin exists. For unattended installs, set `DBPULSE_ADMIN_USER` and `DBPULSE_ADMIN_PASSWORD` instead.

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

Another admin can reset it on **Users & sign-ins**. If nobody can sign in, reset it on the server that runs the hub. On version 6.7.8 the reset script needs this longer form:

```bash
docker exec -it dbpulse-hub python -c 'import sys; sys.path[:0]=["scripts","."]; import dbpulse_reset_password as r; r.__doc__="reset"; sys.exit(r.main())' --user admin
```

You are asked for the new password twice. The account is also unlocked and enabled again. In place of `--user admin` you can use:

| Option | What it does |
|---|---|
| `--list` | List accounts and show which are locked or disabled |
| `--user admin --unlock-only` | Clear a lockout and keep the password |
| `--create-admin rescue` | Create a new admin called `rescue` |

Run the command from a Linux or macOS shell, or from Git Bash or WSL on Windows, because PowerShell handles the quotes differently. The reset is recorded in the sign-in activity.

## How sign-in is protected

- Passwords are hashed with scrypt and must have at least 12 characters.
- Five wrong passwords lock the account for 15 minutes. An address with 20 failures in 15 minutes is blocked for a while too.
- Session cookies are `HttpOnly` and `SameSite=Strict`, and `Secure` over HTTPS. The store keeps only a hash of each session token.
- Changes made from a browser must come from the hub's own address.

You can adjust the limits in [Configuration](configuration.html#core-and-security).

!!! note "Single sign-on"
    The hub does not support SAML, OIDC or LDAP. To require company sign-on, put the hub behind a VPN or an authenticating proxy, and keep the hub's own accounts on.
