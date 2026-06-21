# ERP Management Oracle Schema

Oracle 19c+ schema objects for the provider-side ERP Management module. Every
business object, constraint, index, trigger, view, package, and role template uses
the `ERP_` prefix. Oracle-generated identity sequences retain Oracle's internal
`ISEQ$$_...` names and must not be referenced directly.

## Install

From SQLcl/SQL*Plus, connect as the application schema owner and run:

```sql
@00_install.sql
```

The installer creates 22 tables in dependency order, inline PK/FK/UK/check
constraints, targeted indexes, `ERP_MANAGEMENT_PKG`, metadata/lifecycle triggers,
four views, stable reference data, and then checks for missing or invalid objects.

`seed/05_erp_seed.sql` is safe reference data only. Commercial plans, prices,
customers, and subscriptions are not production seed data. An optional one-time
development dataset is available in `seed/06_erp_sample_data.sql`.

## Write boundary

Application writes go through `ERP_MANAGEMENT_PKG`. The package covers customer
and contact creation, contracts, subscriptions, entitlement copying, tenant
provisioning, readiness, handover/go-live, lifecycle transitions, invoicing,
payments, support cases, usage, and audit events. It deliberately does not commit
business transactions; the ORDS/APEX request owns commit or rollback.

## Security

Run `security/08_erp_grants.sql` only after a DBA creates the environment-specific
runtime/read roles. Runtime roles receive package execution and approved-view read
access, never direct table DML. Provider authorization must be enforced before
package invocation.

## Important assumptions

- Tenant design uses one shared schema with a `TENANT_ID` provider boundary.
- School-owned hierarchy and settings belong to Organization Management.
- Currency values are stored as ISO 4217 codes; commercial seed values are avoided.
- Timestamps use `TIMESTAMP WITH TIME ZONE`; API boundaries should emit UTC ISO 8601.
- Oracle 19c cannot use `TIMESTAMP WITH TIME ZONE` directly in a unique/primary key.
  Usage-event uniqueness therefore uses virtual `MEASURED_AT_UTC TIMESTAMP`, derived
  with `SYS_EXTRACT_UTC`, while preserving the original timezone-aware value.
- Business history is lifecycle-managed; deletion guards protect critical records.
- A tenant cannot go live without all mandatory readiness checks passing or holding
  an unexpired, documented waiver.
