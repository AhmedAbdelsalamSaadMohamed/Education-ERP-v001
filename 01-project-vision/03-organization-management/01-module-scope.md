# Organization Management — Module Scope

## Purpose

Organization Management is the school-side administration module. Authorized
school users manage their own organizational structure and editable settings after
handover. It consumes tenant identity, entitlements, and limits from ERP Management
but cannot change contracts, prices, plans, internal notes, or provider operations.

## Actors

- Organization Administrator
- Campus Administrator
- School Configuration Auditor

## Owned capabilities

- Legal/display profile visible inside the school application
- Branch, school, department, and campus hierarchy
- Branding, logo, colors, language, currency, and time zone
- School-level and campus-level settings
- Internal identifier and document-numbering rules
- School notification and document templates
- Internal approval workflows
- School-managed integration configuration where entitlement permits
- Delegation of organization and campus administration
- Effective-dated configuration history and school-visible audit trail

## Explicit exclusions

- Customer contract, commercial price, provider invoice, or payment collection
- Subscription plan, renewal, expiry, upgrade, downgrade, or suspension decision
- Granting modules, features, or limits beyond ERP Management entitlements
- Provider internal notes, implementation tasks, SLA, platform jobs, or global health
- Student, academic, attendance, examination, fee, HR, or accounting transactions

## Boundary contract with ERP Management

ERP Management publishes:

- tenant ID and lifecycle/service status
- entitled modules and features
- enforceable usage limits and effective dates
- initial School Administrator invitation status

Organization Management publishes:

- organization hierarchy and campus identifiers
- approved school profile and localization settings
- school-owned configuration for authorized downstream modules

School administrators may configure an entitled feature but may never create the
entitlement themselves.

## Delivery dependency

Identity and Access must provide authenticated school administrators and scoped
roles before Organization Management is released. For this reason the delivery
order is:

1. ERP Management
2. Identity and Access
3. Organization Management
4. Foundation and Master Data
