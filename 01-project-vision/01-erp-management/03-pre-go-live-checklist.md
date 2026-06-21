# ERP Management — Pre-Go-Live and Handover Checklist

No tenant may move to `Active` until every mandatory item is passed or an approved,
time-limited exception is recorded with owner, risk, and due date.

## Commercial and governance

- [ ] Contract, plan, dates, price, and billing terms are approved.
- [ ] Purchased modules, features, usage limits, and SLA match the contract.
- [ ] Customer contacts, escalation contacts, and acceptance authority are confirmed.
- [ ] Data-processing, privacy, retention, and support terms are accepted.

## Tenant and security

- [ ] Tenant/environment provisioned with the correct unique identifier.
- [ ] Tenant isolation and cross-tenant authorization tests pass.
- [ ] Initial School Administrator identity is verified and invitation accepted.
- [ ] Provider roles and school roles are separated.
- [ ] Secrets use approved secret references; no plain-text credentials exist.
- [ ] Audit events and correlation IDs are captured for sensitive actions.

## Subscription and modules

- [ ] Subscription lifecycle status and effective dates are correct.
- [ ] Only contracted modules and features are active.
- [ ] Usage limits are enforced server-side.
- [ ] Upgrade, suspension, expiry, and reactivation behavior is tested.

## Data migration

- [ ] Source inventory, mapping, cleansing, and ownership are approved.
- [ ] Trial import completed with validation and reconciliation results.
- [ ] Rejected records have an owner and resolution.
- [ ] Final migration window, freeze, rollback, and sign-off are agreed.

## Functional readiness

- [ ] Organization Management is available for school-owned settings.
- [ ] Enabled module smoke tests and critical end-to-end journeys pass.
- [ ] Arabic/English and RTL/LTR behavior is verified where contracted.
- [ ] Required reports, templates, notifications, and integrations are accepted.
- [ ] User acceptance testing is signed by the authorized customer representative.

## Operational readiness

- [ ] Monitoring, alerts, scheduled jobs, logs, and support routing work.
- [ ] Backup completed and restore procedure validated for the environment.
- [ ] Performance and capacity checks meet the agreed baseline.
- [ ] Incident, escalation, maintenance, and disaster-recovery contacts are recorded.
- [ ] Known issues are documented with severity, workaround, owner, and target date.

## Training, handover, and go-live

- [ ] Administrator and agreed user training is completed.
- [ ] User guides, support channels, and escalation process are delivered.
- [ ] Handover evidence and customer acceptance are attached.
- [ ] Go-live date/time and hypercare window are approved.
- [ ] Internal implementation owner transfers responsibility to support.
- [ ] Tenant and subscription are activated only after final authorization.

## Approval record

| Role | Name | Decision | Date | Evidence reference |
|---|---|---|---|---|
| Implementation Consultant | TBD | Pending | TBD | TBD |
| Security/Operations Approver | TBD | Pending | TBD | TBD |
| Commercial Approver | TBD | Pending | TBD | TBD |
| Customer Acceptance Authority | TBD | Pending | TBD | TBD |
| Final Go-Live Approver | TBD | Pending | TBD | TBD |
