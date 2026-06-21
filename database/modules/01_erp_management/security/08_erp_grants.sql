-- Run after roles are created by a DBA. This file is intentionally not called by
-- 00_install.sql because role creation and user assignment are environment-specific.
-- Example:
-- DEFINE ERP_RUNTIME_ROLE = ERP_MGMT_RUNTIME_ROLE
-- DEFINE ERP_READ_ROLE = ERP_MGMT_READ_ROLE

GRANT EXECUTE ON erp_management_pkg TO &&ERP_RUNTIME_ROLE;
GRANT SELECT ON erp_v_subscription_status TO &&ERP_RUNTIME_ROLE;
GRANT SELECT ON erp_v_tenant_entitlements TO &&ERP_RUNTIME_ROLE;
GRANT SELECT ON erp_v_go_live_readiness TO &&ERP_RUNTIME_ROLE;
GRANT SELECT ON erp_v_invoice_balance TO &&ERP_RUNTIME_ROLE;

GRANT SELECT ON erp_v_subscription_status TO &&ERP_READ_ROLE;
GRANT SELECT ON erp_v_tenant_entitlements TO &&ERP_READ_ROLE;
GRANT SELECT ON erp_v_go_live_readiness TO &&ERP_READ_ROLE;
GRANT SELECT ON erp_v_invoice_balance TO &&ERP_READ_ROLE;

-- No direct table DML is granted to runtime roles. ORDS/APEX writes must call
-- ERP_MANAGEMENT_PKG after provider-side authorization has been verified.
