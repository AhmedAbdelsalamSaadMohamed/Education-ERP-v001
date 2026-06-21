# ERP Management APEX Application Plan

## 1. Application definition

| Property | Plan |
|---|---|
| Application name | ERP Management Console |
| Application alias | `ERP-MGMT` |
| Audience | Provider employees only |
| Owner schema | Education ERP application schema |
| Authentication | Enterprise OIDC/SAML SSO; decision pending Identity and Access |
| Authorization | Provider roles plus assigned customer/tenant scope |
| Languages | English and Arabic; RTL/LTR ready |
| Data writes | Page processes call `ERP_MANAGEMENT_PKG` |
| Data reads | Approved `ERP_V_*` projections/query APIs |
| Theme | Universal Theme, responsive desktop-first back office |

Application IDs are environment-specific and must not be hard-coded in navigation,
URLs, email links, or deployment scripts.

## 2. Navigation and page numbering

Page numbers are grouped by business capability so future additions do not make the
application unreadable.

### Global and dashboard

| Page | Name | Type | Main components | Access |
|---:|---|---|---|---|
| 0 | Global Page | Global | Environment badge, alerts, correlation ID, help | All authorized users |
| 1 | Provider Dashboard | Dashboard | KPIs, renewals due, blocked go-lives, P1/P2 cases, failed jobs | Role-filtered |
| 2 | My Work Queue | Cards/Report | Assigned provisioning tasks, cases, approvals | All authorized users |
| 3 | Search | Faceted Search | Customer, contract, subscription, tenant, case | Role-filtered |

Dashboard metrics must be computed through approved projections and must not expose
commercial amounts to Implementation or Support roles.

### Customers and contacts — pages 10–19

| Page | Name | Type | Source/process | Access |
|---:|---|---|---|---|
| 10 | Customers | Interactive Report | Customer projection | Admin, Subscription, Implementation, Auditor |
| 11 | Customer Details | Form + regions | Customer/contract/subscription summaries | Same, field-redacted |
| 12 | Create Customer | Modal Form | `CREATE_CUSTOMER` | Admin, Subscription |
| 13 | Edit Customer | Modal Form | `UPDATE_CUSTOMER` + row version | Admin, Subscription |
| 14 | Customer Contacts | Interactive Grid | Contact projection | Admin, Subscription, Implementation |
| 15 | Add Contact | Modal Form | `ADD_CUSTOMER_CONTACT` | Admin, Subscription |

Customer Details uses tabs for Overview, Contacts, Contracts, Subscriptions, Tenants,
Support, and Audit. Provider internal notes are visible only to explicitly authorized
provider roles and are never copied into school-facing systems.

### Contracts — pages 20–29

| Page | Name | Type | Source/process | Access |
|---:|---|---|---|---|
| 20 | Contracts | Interactive Report | Contract projection | Admin, Subscription, Auditor |
| 21 | Contract Details | Form/Display | Contract and linked subscriptions | Admin, Subscription, Auditor |
| 22 | Create Contract | Wizard | `CREATE_CONTRACT` | Admin, Subscription |
| 23 | Sign Contract | Confirmation Modal | `SIGN_CONTRACT` | Admin, Subscription |
| 24 | Contract Document | Display/Redirect | Approved document URI | Scoped roles |

The Sign action displays the immutable commercial summary and requires explicit
confirmation. Signed contracts are display-only in MVP.

### Plans and module catalogue — pages 30–39

| Page | Name | Type | Source/process | Access |
|---:|---|---|---|---|
| 30 | Subscription Plans | Interactive Report | Plan projection | Admin, Subscription(read), Auditor |
| 31 | Plan Details | Master Detail | Plan + plan modules | Admin, Subscription(read), Auditor |
| 32 | Create Plan | Modal Form | `CREATE_PLAN` | Admin |
| 33 | Configure Plan Modules | Interactive Grid | `SET_PLAN_MODULE` per row | Admin |
| 34 | Module Catalogue | Interactive Report | `ERP_MODULES` projection | All provider roles |

Changing a plan affects future subscriptions only unless an explicit subscription
change workflow is implemented. The page must display that warning prominently.

### Subscriptions and entitlements — pages 40–49

| Page | Name | Type | Source/process | Access |
|---:|---|---|---|---|
| 40 | Subscriptions | Faceted Search | `ERP_V_SUBSCRIPTION_STATUS` | Role-filtered |
| 41 | Subscription Details | Display + tabs | Status, plan, entitlement, billing, tenant | Role-filtered/redacted |
| 42 | Create Subscription | Wizard | `CREATE_SUBSCRIPTION` | Admin, Subscription |
| 43 | Change Status | Modal/Confirmation | `CHANGE_SUBSCRIPTION_STATUS` | Transition-specific role |
| 44 | Entitlements | Interactive Report | `ERP_V_TENANT_ENTITLEMENTS` | All provider roles |
| 45 | Feature Flags | Interactive Grid | `SET_FEATURE_FLAG` | Admin |

Page 43 derives allowed actions from the current state. It never submits an arbitrary
status update, and suspension requires a reason.

### Tenant provisioning and migration — pages 50–59

| Page | Name | Type | Source/process | Access |
|---:|---|---|---|---|
| 50 | Tenants | Interactive Report | Tenant projection | Admin, Implementation, Support, Auditor |
| 51 | Tenant Workspace | Dashboard/Tabs | Tasks, migrations, readiness, handover, operations | Role-filtered |
| 52 | Provision Tenant | Modal Wizard | `PROVISION_TENANT` | Admin, Implementation |
| 53 | Provisioning Tasks | Interactive Grid | `UPDATE_PROVISIONING_TASK` | Admin, Implementation; Support read |
| 54 | Start Migration Run | Modal Form | `CREATE_MIGRATION_RUN` | Implementation |
| 55 | Complete Migration Run | Modal Form | `COMPLETE_MIGRATION_RUN` | Implementation |
| 56 | Migration Reconciliation | Report/Chart | Counts and report link | Admin, Implementation, Auditor |

Provisioning uses a generated idempotency key stored in APEX session state so a
double click or network retry cannot create a second tenant.

### Readiness, acceptance, and handover — pages 60–69

| Page | Name | Type | Source/process | Access |
|---:|---|---|---|---|
| 60 | Go-Live Readiness | Checklist/Report | `ERP_V_GO_LIVE_READINESS` + checks | Admin, Implementation, Auditor |
| 61 | Update Readiness Check | Modal Form | `SET_READINESS_RESULT` | Admin, Implementation |
| 62 | Waiver Approval | Modal/Approval | Same package; expiry and reason mandatory | Admin only |
| 63 | Handover Wizard | Wizard | `COMPLETE_HANDOVER` | Admin, Implementation |
| 64 | Handover Record | Display Only | Immutable handover projection | Admin, Implementation, Auditor |
| 65 | Go-Live Confirmation | Success/Print | Acceptance evidence and activated state | Scoped roles |

Page 63 stays disabled while the blocking count is greater than zero. The server-side
package remains authoritative even if client-side conditions are bypassed.

### Subscription billing — pages 70–79

| Page | Name | Type | Source/process | Access |
|---:|---|---|---|---|
| 70 | Subscription Invoices | Interactive Report | `ERP_V_INVOICE_BALANCE` | Admin, Subscription, Auditor |
| 71 | Invoice Details | Display | Invoice and payment history | Admin, Subscription, Auditor |
| 72 | Create Invoice | Modal Form | `CREATE_INVOICE` | Admin, Subscription |
| 73 | Record Payment | Modal Form | `RECORD_PAYMENT` | Admin, Subscription |
| 74 | Renewal Workbench | Faceted Search | Renewal dates, balances, lifecycle | Admin, Subscription |

Payment submission uses a unique reference and idempotency token. Amount and currency
are validated again by the package; the UI calculation is informational only.

### Support and operations — pages 80–99

| Page | Name | Type | Source/process | Access |
|---:|---|---|---|---|
| 80 | Support Cases | Faceted Search | Support projection | Admin, Support, Auditor |
| 81 | Open Support Case | Modal Form | `OPEN_SUPPORT_CASE` | Admin, Support |
| 82 | Support Case Details | Form/Timeline | Case projection | Admin, Support, Auditor |
| 83 | Resolve/Close Case | Modal Form | `CLOSE_SUPPORT_CASE` | Admin, Support |
| 90 | Operations Dashboard | Dashboard | Health, failed jobs, suspended tenants | Admin, Support |
| 91 | Scheduled Jobs | Interactive Report | Job projection | Admin, Support, Auditor |
| 92 | Create Job | Modal Form | `CREATE_SCHEDULED_JOB` | Admin |
| 93 | Job Executions | Interactive Report | Execution projection | Admin, Support, Auditor |
| 94 | Usage Metrics | Charts/Report | Usage projection | Role-filtered |
| 95 | Tenant Service Status | Report | Service state without school business data | Admin, Support, Auditor |

Support users cannot navigate to billing pages and cannot retrieve commercial fields
through AJAX callbacks or exports.

### Audit and reference administration — pages 100–119

| Page | Name | Type | Source/process | Access |
|---:|---|---|---|---|
| 100 | Audit Explorer | Faceted Search | Audit projection | Admin, Auditor |
| 101 | Audit Event Details | Display Only | Old/new JSON, actor, result, correlation | Admin, Auditor |
| 110 | Readiness Check Types | Interactive Report | Stable reference projection | Admin |
| 111 | Application Diagnostics | Report | Versions, invalid objects, configuration | Admin |
| 119 | Access Denied | Static | Correlation ID and support guidance | Public within authenticated app |

Audit pages do not offer edit, delete, mass update, or editable-grid functionality.

## 3. Shared components

### Authorization schemes

- `IS_ERP_PLATFORM_ADMIN`
- `IS_ERP_SUBSCRIPTION_MANAGER`
- `IS_ERP_IMPLEMENTATION_CONSULTANT`
- `IS_ERP_SUPPORT_OPERATOR`
- `IS_ERP_PLATFORM_AUDITOR`
- `CAN_VIEW_COMMERCIAL_VALUES`
- `CAN_MANAGE_SUBSCRIPTION`
- `CAN_MANAGE_PROVISIONING`
- `CAN_APPROVE_WAIVER`
- `CAN_VIEW_AUDIT`
- `HAS_CUSTOMER_SCOPE`

Authorization schemes must execute server-side. Navigation conditions improve the
experience but are not security boundaries.

### Application items/context

- `G_PROVIDER_USER_ID`
- `G_PROVIDER_ROLE_CODES`
- `G_CORRELATION_ID`
- `G_ENVIRONMENT_CODE`
- `G_SELECTED_CUSTOMER_ID`
- `G_SELECTED_TENANT_ID`

An After Authentication process validates that the identity is a provider identity,
loads provider roles/customer assignments, sets Oracle client identifier, and rejects
school identities before page rendering.

### Lists of values

Use shared LOVs for customer status, contract status, subscription status, plan,
module, environment, task status, readiness status, migration type, severity,
invoice status, currency, and country. Status LOVs are contextual: they must not
offer invalid lifecycle transitions.

### Other shared components

- Breadcrumbs aligned with the page groups above.
- Navigation menu filtered by authorization schemes.
- Standard success/error message templates with correlation ID.
- Provider environment badge for DEV/TEST/UAT/STAGE/PROD.
- Bilingual text messages and translated navigation labels.
- Approved file/evidence link component; URIs are allow-listed and escaped.
- Standard audit timeline region.

## 4. Page processing standard

Every write page follows this order:

1. Verify authentication, provider role, and customer/tenant scope.
2. Validate required values, formats, dates, amounts, and file references.
3. Verify session-state protection/checksum and expected row version where applicable.
4. Set client identifier and correlation ID.
5. Invoke one `ERP_MANAGEMENT_PKG` procedure.
6. Commit once on success; rollback on failure.
7. Translate expected application errors into user-safe messages.
8. Redirect using generated IDs, never untrusted URL values.

Do not use Automatic Row Processing for protected business tables.

## 5. Security and privacy controls

- Session State Protection: Restricted for IDs, role/context items, and action pages.
- Deep links require checksums and re-check object scope server-side.
- Escape output by default; sanitize approved rich text separately.
- Disable CSV/Excel export for secrets, internal notes, payment detail, and raw audit JSON.
- Prevent URL/session-state manipulation from selecting an unauthorized customer or tenant.
- Mask commercial values from Implementation and Support roles.
- Never expose school academic, student, financial, or personal data in this application.
- Use signed/short-lived links for contract and handover evidence.
- Enable inactivity timeout, absolute session timeout, and step-up authentication for
  suspension, waiver approval, and handover when the identity provider supports it.

## 6. Build increments

1. App shell, authentication, authorization, global page, dashboard.
2. Customers, contacts, contracts, plans, and modules.
3. Subscriptions, entitlements, and lifecycle actions.
4. Tenant provisioning, tasks, and migrations.
5. Readiness, waiver approval, handover, and go-live.
6. Invoices, payments, and renewal workbench.
7. Support, jobs, usage, health, and audit.
8. Accessibility, bilingual UX, performance, security, and UAT hardening.

Each increment includes authorization-negative tests, package integration tests,
APEX UI tests, and export of the split APEX source into this application directory.

## 7. Known implementation gaps discovered by planning

- Approved provider/customer assignment data must come from Identity and Access.
- Additional `ERP_V_*` read projections are required for customer, contract, plan,
  provisioning, support, job, usage, and audit screens.
- Idempotency-key persistence is required before retryable REST/APEX operations go live.
- Evidence/document storage and signed-link policy must be selected.

These gaps are design dependencies, not permission to use direct table DML.
