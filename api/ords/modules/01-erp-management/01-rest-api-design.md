# ERP Management REST API Design

## 1. Boundary

| Property | Value |
|---|---|
| Audience | Provider-side applications and operators only |
| Base URL | `/ords/education/v1/erp` |
| Media type | `application/json; charset=utf-8` |
| Contract | `api/openapi/erp-management-v1.yaml` |
| Write boundary | `ERP_MANAGEMENT_PKG` only |
| Read boundary | Approved `ERP_V_*` projections or package query APIs |
| School access | Explicitly denied |

Tables must not be auto-REST-enabled. ORDS handlers validate identity, provider
role, customer/tenant assignment, request shape, and lifecycle preconditions before
invoking the package.

## 2. Provider roles

| Role | Code | Main access |
|---|---|---|
| Platform Super Administrator | `ERP_PLATFORM_ADMIN` | Full module administration |
| Sales/Subscription Manager | `ERP_SUBSCRIPTION_MANAGER` | Customers, contracts, plans, subscriptions, invoices, payments |
| Implementation Consultant | `ERP_IMPLEMENTATION_CONSULTANT` | Provisioning, migrations, readiness, handover |
| Support Operator | `ERP_SUPPORT_OPERATOR` | Tenant service state, support, jobs, usage, health |
| Platform Auditor | `ERP_PLATFORM_AUDITOR` | Read-only provider data and audit events |

School tokens and school roles receive `403 ERP-AUTH-003` even when they contain a
valid tenant ID.

## 3. HTTP conventions

- Collection responses use `items`, `count`, `limit`, `offset`, and `hasMore`.
- Default page size is 25; maximum is 100.
- Filters use explicit query parameters; free-form SQL/filter expressions are rejected.
- Dates use `YYYY-MM-DD`; timestamps use UTC ISO 8601.
- Money is a JSON number plus an ISO 4217 `currencyCode`.
- Create operations return `201`, the representation, and a `Location` header.
- Successful actions return `200`; asynchronous work returns `202` plus a status URI.
- Deletes are not exposed for customers, contracts, subscriptions, tenants, payments,
  handovers, or audit events.
- Mutable resources return `ETag: W/"{rowVersion}"`; update requests require `If-Match`.
- `Idempotency-Key` is mandatory for payment, provisioning, handover, and other retryable creates.
- `X-Correlation-Id` is accepted or generated and returned on every response.
- Errors use `application/problem+json` with stable `errorCode`, `correlationId`, and field errors.

## 4. Resource catalogue

### Customers and contacts

| Method | Path | Package/read model | Roles |
|---|---|---|---|
| GET | `/customers` | Customer read projection | Admin, Subscription, Implementation, Auditor |
| POST | `/customers` | `create_customer` | Admin, Subscription |
| GET | `/customers/{customerId}` | Customer read projection | Admin, Subscription, Implementation, Auditor |
| PATCH | `/customers/{customerId}` | `update_customer` | Admin, Subscription |
| GET | `/customers/{customerId}/contacts` | Contact read projection | Admin, Subscription, Implementation |
| POST | `/customers/{customerId}/contacts` | `add_customer_contact` | Admin, Subscription |

### Contracts, plans, and modules

| Method | Path | Package/read model | Roles |
|---|---|---|---|
| GET | `/contracts` | Contract read projection | Admin, Subscription, Auditor |
| POST | `/contracts` | `create_contract` | Admin, Subscription |
| GET | `/contracts/{contractId}` | Contract read projection | Admin, Subscription, Auditor |
| POST | `/contracts/{contractId}/actions/sign` | `sign_contract` | Admin, Subscription |
| GET | `/plans` | Plan read projection | Admin, Subscription, Auditor |
| POST | `/plans` | `create_plan` | Admin |
| PUT | `/plans/{planId}/modules/{moduleCode}` | `set_plan_module` | Admin |
| GET | `/modules` | Module catalogue projection | All provider roles |

Signed contracts are immutable except through an approved amendment workflow. The
MVP therefore exposes no generic contract PATCH after signing.

### Subscriptions, entitlements, and tenants

| Method | Path | Package/read model | Roles |
|---|---|---|---|
| GET | `/subscriptions` | `ERP_V_SUBSCRIPTION_STATUS` | Role-filtered provider access |
| POST | `/subscriptions` | `create_subscription` | Admin, Subscription |
| GET | `/subscriptions/{subscriptionId}` | Subscription projection | Role-filtered provider access |
| POST | `/subscriptions/{subscriptionId}/actions/status` | `change_subscription_status` | Admin; Subscription for commercial transitions |
| GET | `/subscriptions/{subscriptionId}/entitlements` | `ERP_V_TENANT_ENTITLEMENTS` | All provider roles |
| POST | `/subscriptions/{subscriptionId}/feature-flags` | `set_feature_flag` | Admin |
| POST | `/subscriptions/{subscriptionId}/actions/provision` | `provision_tenant` | Admin, Implementation |
| GET | `/tenants` | Tenant projection | Admin, Implementation, Support, Auditor |
| GET | `/tenants/{tenantId}` | Tenant projection | Admin, Implementation, Support, Auditor |

Support responses must redact contract value, agreed price, invoices, payments, and
provider commercial notes.

### Provisioning, migrations, readiness, and handover

| Method | Path | Package/read model | Roles |
|---|---|---|---|
| GET | `/tenants/{tenantId}/tasks` | Provisioning task projection | Admin, Implementation, Support(read) |
| PATCH | `/tenants/{tenantId}/tasks/{taskCode}` | `update_provisioning_task` | Admin, Implementation |
| GET | `/tenants/{tenantId}/migration-runs` | Migration projection | Admin, Implementation, Auditor |
| POST | `/tenants/{tenantId}/migration-runs` | `create_migration_run` | Implementation |
| POST | `/migration-runs/{runId}/actions/complete` | `complete_migration_run` | Implementation |
| GET | `/tenants/{tenantId}/readiness` | `ERP_V_GO_LIVE_READINESS` plus check projection | Admin, Implementation, Auditor |
| PUT | `/tenants/{tenantId}/readiness/{checkCode}` | `set_readiness_result` | Admin, Implementation |
| POST | `/tenants/{tenantId}/actions/handover` | `complete_handover` | Admin, Implementation |

Handover fails with `409 ERP-READY-001` when a mandatory check is neither passed nor
covered by a valid, unexpired waiver.

### Subscription invoices and payments

| Method | Path | Package/read model | Roles |
|---|---|---|---|
| GET | `/subscriptions/{subscriptionId}/invoices` | `ERP_V_INVOICE_BALANCE` | Admin, Subscription, Auditor |
| POST | `/subscriptions/{subscriptionId}/invoices` | `create_invoice` | Admin, Subscription |
| GET | `/invoices/{invoiceId}` | Invoice projection | Admin, Subscription, Auditor |
| POST | `/invoices/{invoiceId}/payments` | `record_payment` | Admin, Subscription |

Payment requests require `Idempotency-Key`. Reusing a key with different content
returns `409 ERP-IDEMP-002`.

### Support, operations, usage, and audit

| Method | Path | Package/read model | Roles |
|---|---|---|---|
| GET | `/support-cases` | Support projection | Admin, Support, Auditor |
| POST | `/support-cases` | `open_support_case` | Admin, Support |
| POST | `/support-cases/{caseId}/actions/close` | `close_support_case` | Admin, Support |
| GET | `/jobs` | Job projection | Admin, Support, Auditor |
| POST | `/jobs` | `create_scheduled_job` | Admin |
| POST | `/jobs/{jobId}/executions` | `start_job_execution` | Admin, Support service identity |
| POST | `/job-executions/{executionId}/actions/finish` | `finish_job_execution` | Admin, Support service identity |
| GET | `/tenants/{tenantId}/usage` | Usage projection | Admin, Subscription, Support, Auditor |
| POST | `/tenants/{tenantId}/usage` | `record_usage` | Trusted metering service only |
| GET | `/audit-events` | Audit projection | Admin, Auditor |
| GET | `/health` | Aggregated service status | Admin, Support |

Audit, job execution, metering, and payment ingestion endpoints should use distinct
machine clients with the narrowest possible ORDS privilege.

## 5. Lifecycle transition policy

`POST /subscriptions/{id}/actions/status` accepts only transitions implemented by
`ERP_MANAGEMENT_PKG`, including:

```text
ACTIVE -> RENEWAL_DUE | SUSPENDED
RENEWAL_DUE -> ACTIVE | GRACE_PERIOD
GRACE_PERIOD -> ACTIVE | SUSPENDED
SUSPENDED -> ACTIVE | TERMINATED
CONTRACTED -> CANCELLED
```

The API must not emulate a transition using direct updates.

## 6. Error catalogue

| Code | HTTP | Meaning |
|---|---:|---|
| `ERP-VALID-001` | 400 | Request validation failed |
| `ERP-AUTH-001` | 401 | Missing or invalid token |
| `ERP-AUTH-002` | 403 | Provider role is insufficient |
| `ERP-AUTH-003` | 403 | School identity attempted provider access |
| `ERP-SCOPE-001` | 403 | Operator is outside assigned customer/tenant scope |
| `ERP-NOTFOUND-001` | 404 | Resource does not exist or is not visible |
| `ERP-ETAG-001` | 412 | `If-Match` does not match `ROW_VERSION` |
| `ERP-LIFECYCLE-001` | 409 | Invalid lifecycle transition |
| `ERP-READY-001` | 409 | Mandatory readiness gate is blocked |
| `ERP-IDEMP-001` | 400 | Required idempotency key is missing |
| `ERP-IDEMP-002` | 409 | Idempotency key was reused with different content |
| `ERP-DUPLICATE-001` | 409 | Unique business identifier already exists |
| `ERP-INTERNAL-001` | 500 | Unexpected error; details remain in provider logs |

Oracle error text, SQL, stack traces, internal notes, and secrets must never appear
in API responses.

## 7. ORDS implementation layout

Use one ORDS module named `education.erp.v1` with base path `/education/v1/erp/`.
Group templates by resource and keep handler SQL thin:

1. Parse and validate request values.
2. Establish correlation/client identity.
3. Enforce ORDS privilege and provider/customer scope.
4. Call `ERP_MANAGEMENT_PKG` for writes or an approved projection for reads.
5. Map expected application errors to the error catalogue.
6. Return the representation, ETag, Location, and correlation headers.

The design intentionally does not generate ORDS handlers until the OpenAPI contract,
identity provider, and customer-assignment authorization model are approved.
