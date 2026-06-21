# ERP Management — Project Charter

| Field | Value |
|---|---|
| Project | Education ERP |
| First module | 01 — ERP Management |
| Status | Scope approved; detailed analysis pending |
| Created | 2026-06-21 |
| Business owner | TBD |
| Product owner | TBD |
| Technical owner | TBD |

## Purpose

ERP Management is the provider-side commercial and provisioning control plane.
Our internal team uses it to manage customers, contracts, subscriptions, tenant
provisioning, pre-delivery readiness, handover, renewals, suspension, support, and
platform operations. School-managed settings belong to Organization Management.

## Business objectives

- Manage the customer lifecycle from signed contract through renewal or closure.
- Convert commercial plans into enforceable module entitlements and usage limits.
- Provision and validate a tenant before it is handed over to the school.
- Track delivery readiness, acceptance, go-live, subscription billing, and renewal.
- Provide secure audit, support, usage, job, and platform-health visibility.
- Prevent provider-only commercial and operational data from reaching school users.

## Proposed MVP

### Included

1. Customer account, contacts, quotation reference, contract, and lifecycle.
2. Subscription plans, prices, terms, renewals, invoices, and payment status.
3. Module catalogue, entitlements, limits, activation, and feature flags.
4. Tenant/environment provisioning and initial technical configuration.
5. Initial School Administrator invitation through Identity and Access.
6. Controlled initial-data import and validation tracking.
7. Pre-go-live checklist, evidence, acceptance, handover, and go-live record.
8. Upgrade, downgrade, renewal, expiry, suspension, and reactivation workflows.
9. SLA, support ownership, usage monitoring, jobs, audit, and platform health.
10. Provider notification templates and secure integration references.

### Excluded

- School hierarchy, campuses, branding, localization, numbering, school templates,
  school workflows, and school-managed integrations.
- Admissions, enrollment, academics, attendance, examinations, and student fees.
- Accounting, payroll, procurement, library, and transport transactions.
- Plain-text integration secrets and physical backup execution.

## Actors

| Actor | Responsibility |
|---|---|
| Platform Super Administrator | Organizations, plans, entitlements, and platform policy |
| Sales / Subscription Manager | Contracts, plans, prices, renewals, and payment status |
| Implementation Consultant | Provisioning, migration, readiness, training, and handover |
| Platform Auditor | Read-only commercial, provisioning, and operational audit access |
| Support Operator | SLA, health, usage, and jobs without school business data |

## Decisions requiring approval

### DEC-ERP-001 — Tenancy

Will one installation serve multiple independent organizations, or one organization
with multiple campuses?

**Recommendation:** Design for multiple tenants using `ORGANIZATION_ID`, with
server-side isolation and an authorization test for every API. **Status: pending.**

### DEC-ERP-002 — School configuration ownership

School hierarchy and school-editable settings are owned by Organization Management.
ERP Management stores only the customer/tenant identity needed for commercial and
provisioning control. **Status: approved.**

### DEC-ERP-003 — Licensing

Choose SaaS plans/limits/expiry or separately licensed customer installations.
**Status: pending commercial decision.**

### DEC-ERP-004 — Localization

Proposed baseline: Arabic and English, RTL/LTR, tenant currency and time zone, and
confirmed Gregorian/Hijri display rules. **Status: pending.**

### DEC-ERP-005 — Authentication

Choose ORDS/OAuth, an external identity provider, enterprise SSO, or a combination.
**Status: pending security decision.**

## Initial business rules

- Only provider-side users may access ERP Management.
- Commercial records and internal notes are never exposed to school administrators.
- Entitlements cannot exceed the signed plan or an approved exception.
- Suspension blocks agreed services but preserves school data and audit history.
- Deactivating a module never deletes its existing data.
- Provisioning, entitlement, handover, and lifecycle changes are fully audited.
- A tenant cannot go live until mandatory readiness checks and acceptance pass.
- Secrets remain in an approved secret manager; ERP tables store references only.

## Success criteria

- An approved contract can produce a correctly entitled tenant without manual SQL.
- Every delivery has an owner, checklist, evidence, acceptance, and go-live record.
- Renewal, expiry, upgrade, downgrade, suspension, and reactivation work safely.
- School users cannot access provider-only screens, APIs, prices, or internal notes.
- Sensitive actions appear in an immutable audit trail.
- Operators can inspect failures and health without reading school business data.
- Organization Management receives only tenant identity and permitted entitlements.

## Approval gate

Stakeholders must approve tenancy, subscription billing, provisioning automation,
handover evidence, suspension policy, SLA, actors, and authority boundaries before
data modeling begins.

The next proposed artifact after approval is:

```text
02-business-analysis/01-erp-management/01-stakeholders-and-personas.md
```

## Supporting diagrams

The PlantUML sources for system context, provider actors, module dependencies,
provisioning/handover, subscription lifecycle, authorization, deployment, and the
conceptual domain model are indexed in [diagrams/README.md](diagrams/README.md).
