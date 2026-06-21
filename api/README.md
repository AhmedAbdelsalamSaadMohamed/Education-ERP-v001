# Education ERP APIs

REST contracts are versioned independently from database implementation. For ERP
Management:

- OpenAPI contract: `openapi/erp-management-v1.yaml`
- Resource/security design: `ords/modules/01-erp-management/01-rest-api-design.md`
- Base path: `/ords/education/v1/erp`

The contract is provider-only. Tables must not be auto-REST-enabled, writes call
`ERP_MANAGEMENT_PKG`, reads use approved projections, and school identities are
explicitly rejected.

ORDS implementation SQL, Postman collections, and automated API tests are added
only after the identity provider, provider/customer assignment model, secure read
projections, and idempotency store are implemented.
