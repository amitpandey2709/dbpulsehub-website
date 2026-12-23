title: API and automation
desc: Use the DB Pulse Hub REST API: authentication, deployment events, backup reports, common endpoints and examples.

Everything the web app does goes through a JSON API. Your hub also serves an interactive reference at `/docs`.

## Authenticate

Set `DBPULSE_API_TOKEN` on the hub to a long random value, for example from `openssl rand -hex 32`. Then send it as a bearer token:

```bash
export HUB=https://dbpulse.company.com
curl -H "Authorization: Bearer $DBPULSE_API_TOKEN" $HUB/api/overview
```

!!! warning "The token has admin rights"
    Keep it in a secret store, send it only over HTTPS, and leave the setting empty if nothing uses it.

## Record a deployment

Post an event after each release and it appears on the charts and in **Event history**:

```bash
curl -X POST $HUB/api/events \
  -H "Authorization: Bearer $DBPULSE_API_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
        "event_id": "deploy-1234",
        "server": "orders-pg-01",
        "type": "deployment",
        "title": "checkout v2.14",
        "url": "https://ci.example.com/1234"
      }'
```

`server` is the instance name in the hub. Sending the same `event_id` again does not create a duplicate, so retries are safe.

## Common endpoints

| Method and path | Purpose |
|---|---|
| `GET /api/health` | Hub version and background loop status |
| `GET /api/overview` | Fleet summary and top issues |
| `GET /api/servers`, `POST /api/servers` | List or add instances |
| `POST /api/connections/test` | Test a connection without saving it |
| `POST /api/servers/{id}/assess` | Re-assess now. Add `?wait=true` to wait for the result |
| `GET /api/servers/{id}/latest` | Latest score and findings |
| `GET /api/servers/{id}/findings.csv` | Findings as CSV |
| `GET /api/perf/events?status=open` | Open incidents |
| `GET /api/servers/{id}/perf/series?range=1h&metrics=tps` | Metric history |
| `GET /api/queries/top?server_id=1&range=24h` | Top statements |
| `POST /api/queries/explain` | Explain a statement |
| `GET /api/queries/advice?server_id=1` | Index recommendations |
| `GET /api/recommendations` | The recommendations inbox |
| `GET /api/security/report?format=json&framework=pci` | Evidence report as HTML, JSON or CSV |
| `GET /api/ha/clusters` | Clusters, readiness and recovery estimates |
| `GET /api/backups?days=30` | Backup coverage |
| `POST /api/backups` | [Report a backup run](backups.html#report-runs-from-your-backup-tool) |
| `GET /api/events`, `POST /api/events` | Read the timeline or add an event |
| `GET /api/alert-rules`, `POST /api/alert-rules` | Manage alert rules |

## Response codes

| Code | Meaning |
|---|---|
| `401` | Not signed in, or the token is wrong |
| `403` | Not allowed: a Viewer tried to change something, the licence is full, or the hub is in demo mode |
| `409` | That instance is already registered |
| `422` | The request is not valid. The body says why |
