title: Alerts and notifications
desc: Set up alert rules and send AtyaDB Sight incidents to email, Slack, PagerDuty, ServiceNow or a webhook.

An incident opens when something goes wrong and closes by itself when it recovers. Incidents appear on the dashboard and in **Event history**, and can be sent to your team.

## Built-in incidents

These are always on:

| Incident | Opens when |
|---|---|
| Connection saturation | 90% or more of connections are in use |
| Blocked session | A session waits 30 seconds or more for a lock |
| Replication lag | A replica is 60 seconds or more behind |
| Long open transaction | A transaction stays open for 900 seconds or more |
| Inactive replication slot | An unused PostgreSQL slot holds 5 GB or more of WAL |

Deadlocks, broken replication and unreachable servers also open incidents. Change the limits with **Change thresholds** under **Settings → Alert rules**.

## Your own alert rules

1. Open **Settings → Alert rules** and select **New rule**.
2. Choose the statistic and how to calculate it: average, maximum, minimum, latest or total.
3. Set the time window, from 1 minute to 1 day, and the warning and critical thresholds.
4. Choose which instances it covers, by engine, environment, tag or name.
5. Check the live preview, which shows the instances that would trigger it now, then save.

![Alert rules and built-in incidents](img/rules.webp)

## Send notifications

1. Open **Settings → Notifications** and select **Add** next to a channel.
2. Fill in the details and choose the lowest severity to send.
3. Choose **All incidents**, or only the alert rules that select this profile.
4. Select **Send test**.

![Notification channels](img/notifications.webp)

| Channel | You need |
|---|---|
| **Email** | An SMTP server and sender address |
| **Slack** | An incoming webhook URL |
| **PagerDuty** | An Events API v2 integration key |
| **ServiceNow** | The instance URL and a user that can create incidents |
| **Webhook** | A URL. An authorization header and a signing secret are optional |

Enter the hub's own address on the same page to put links in the messages. Failed deliveries are tried up to three times and listed under **Recent deliveries**. Secrets are stored encrypted and never shown again.

## Check a webhook signature

If you set a signing secret, each request has an `X-DBPulse-Signature` header. It is `sha256=` followed by the HMAC-SHA256 of the raw request body:

```python
import hashlib, hmac

def is_valid(body: bytes, header: str, secret: str) -> bool:
    expected = "sha256=" + hmac.new(secret.encode(), body, hashlib.sha256).hexdigest()
    return hmac.compare_digest(expected, header)
```
