# ERP Management Console

Provider-only Oracle APEX back office for customer contracts, subscriptions, tenant
provisioning, go-live handover, billing, support, operations, and audit.

- Page and security plan: `01-page-plan.md`
- REST contract: `../../../api/openapi/erp-management-v1.yaml`
- REST design: `../../../api/ords/modules/01-erp-management/01-rest-api-design.md`
- Database package: `../../../database/modules/01_erp_management/packages/03_erp_management_pkg.pks`

No APEX application export exists yet. Once implementation starts, commit a split
export under this directory and keep environment-specific values outside the export.
