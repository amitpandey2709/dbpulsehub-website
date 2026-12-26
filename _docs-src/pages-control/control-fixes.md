title: Fixes, approvals and rollback
desc: Risk levels, who must approve a change, the before-and-after checks, rollback, and the policies that can approve lower-risk work.

A **fix** is the exact statements AtyaDB Control would run to resolve a finding. It waits for your team to say yes or no. This page explains what controls that.

## Every server starts read-only

When you add a server, nothing can be executed against it. You decide, per server, whether changes are allowed at all and who may approve them. A server you never unlock stays a read-only advisor.

## Risk levels

Each proposed fix carries a risk level that sets how many people must approve it and what is checked.

| Risk | What it covers | Approval |
| --- | --- | --- |
| Low | Reversible, low-impact changes | One approver, or a policy |
| Medium | Changes with wider impact | One approver (policies allowed) |
| High | Changes that are hard to undo or affect availability | **Two distinct approvers** |

Some actions are **never allowed by anyone** — dropping a database, or deleting every row in a table. These hard stops cannot be unlocked by a role, a policy or a runbook.

## Approvals

- **Named decisions.** Every request and approval carries the name of the person behind it.
- **Two people for high-risk.** High-risk changes need two distinct approvers, and **nobody can approve a change they requested**.
- **Four roles.** People sign in as viewer, operator, approver or admin — see [Users, roles and approvals](control-admin.html).

## Policies

A **policy** you write can approve lower-risk work automatically — for example, routine maintenance inside a set window. Policies can never cover high-risk changes; those always need people.

## Checks and rollback

- **Before.** A fix runs a pre-check so it does not act on a server that has changed since the proposal.
- **After.** The result is verified once the change has run.
- **Rollback.** If the check fails and a rollback exists, the change is undone and the finding is left open.

## Runbooks

Add your own procedures and they appear next to the matching finding and in Ask.

- Paste them in, or open Markdown and text files.
- The matching section shows beside the finding, with or without AI.
- **They inform, they do not unlock.** A runbook can never allow a blocked statement or skip an approval.
