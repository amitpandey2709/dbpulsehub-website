title: Release notes
desc: What changed in recent versions of AtyaDB Sight, and how to upgrade.

The current version is **6.9.0**. See [Upgrade](operations.html#upgrade) for the steps, and back up the data volume first.

```bash
docker pull atyadb/atyadb-sight:6.9.0
```

Pin a version number in production. The `latest` tag moves with each release.

## 6.9.0

- **Single sign-on (SSO).** Optional OpenID Connect sign-on: point AtyaDB Sight at your own identity provider (Keycloak, Microsoft Entra ID, Google Workspace, Okta, or any OIDC provider) and map groups to the Admin and Viewer roles. It is off until you configure it, and the hub's own accounts keep working alongside it as a break-glass path. Point AtyaDB Sight and AtyaDB Control at the same provider for one sign-on across both. See [Single sign-on](admin.html#single-sign-on-sso).

## 6.8.0

- **Refreshed branding and a new Docker image.** Features, prices and licence keys are unchanged.
- **New image:** `atyadb/atyadb-sight`. Change the image name in your Compose file, Helm values or `docker run` command when you upgrade. Your data volume, settings and monitoring users stay as they are.

## 6.7.10

- New plans: Free, Startup, Growth, Business and Enterprise. See [Pricing](/pricing.html).
- The free allowance is now one instance. Hubs that used two free instances keep monitoring both, but need a key to add more.
- The number of instances in a plan is its total. Keys issued earlier allow exactly as many instances as before.

## 6.7.9

- The password reset script and the other scripts run in the container with the documented commands.
- The installers under **Settings → Downloads**, the production Compose file and the Helm chart use the published Docker Hub image by default.
- Internal documents are no longer part of the image.

## 6.7.8

- New **Settings → Downloads** page with installers, production files, monitoring-user scripts and guides.
- New administrator guide.

**Known issue:** the password reset script fails in the container. Fixed in 6.7.9.

## 6.7.7

- A licence key can cover AtyaDB Sight, AtyaDB Control or both. The Licences page shows what each key covers.

## 6.7.6

- The free allowance is now two instances. Hubs that relied on the earlier allowance of five keep monitoring them, but need a key to add more.

## 6.7.5

- The Licences page is split into licence, keys and usage. Keys can be tied to one hub.

## 6.7.4

- Licence keys, checked on the hub without internet access.

## 6.7.3

- Notifications by email, PagerDuty, ServiceNow, Slack and webhook.

## 6.7.2

- Alert rules with warning and critical thresholds and a live preview.

## 6.7.1

- Choose which statistics and statement counters are stored for each engine.

## 6.7.0

- Help section with a cookbook, release notes and self monitoring.
- New time picker with calendar periods and a chart interval.

## 6.6

- Sign-in with Admin and Viewer roles, account lockout and a sign-in audit.
- Redesigned **Add instance** form with vendor and version.
- Dashboard grouping and sorting by tags and events.

## 6.5

- Support for CockroachDB, SQL Server, Oracle and ClickHouse.
- Several databases or services on one address can be registered separately.

## 6.4

- Managed cloud databases, with checks that account for what the provider controls.
- Certificate checks and client certificates for every engine.
