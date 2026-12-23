title: Security and compliance
desc: Run read-only security scans with DB Pulse Hub, record exceptions and export evidence for SOC 2, PCI DSS, ISO 27001 and HIPAA.

A security scan checks each instance's accounts, privileges, encryption, auditing and hardening. It runs every day by default and has its own score, separate from health.

![Security overview](img/security.webp)

## What is checked

| Category | Weight | Examples |
|---|---|---|
| Privileges | 25% | Superusers, broad roles, grants to everyone |
| Identity and authentication | 20% | Missing or weak authentication, default accounts |
| Encryption | 20% | TLS versions, certificates, encryption at rest |
| Audit and logging | 15% | Audit scope, connection logging, retention |
| Account lifecycle | 10% | Inactive and expired accounts |
| Hardening | 10% | Network exposure, risky features, patch level |

There are 50 automated checks in total and 17 controls that you confirm by hand. Each instance gets the ones that apply to its engine. Where a CIS Benchmark exists for the engine, findings refer to its sections.

## Inactive accounts

The hub notes which accounts are connected, once a minute. Accounts not seen for 90 days are reported. This works only for the time the hub has been watching, so a new hub needs that long before it reports any.

## Exceptions and attestations

- **Approve** a finding you accept, for one account or the whole check. It no longer counts against the score.
- **Attest** a control the hub cannot see, such as disk encryption, and describe the evidence.

Both need a reason and can have an expiry date. They are listed in every report.

## Evidence reports

Select **Evidence report**, choose the instances and framework, and export HTML, JSON or CSV. Results are mapped to SOC 2, PCI DSS v4.0, ISO/IEC 27001:2022 and the HIPAA Security Rule. HTML and JSON reports carry a SHA-256 digest so that later changes can be detected.

!!! note "This is evidence, not certification"
    The mapping shows where a result supports a control. Your auditor decides whether it is enough.

Reports contain account names and security settings, so share them with care.
