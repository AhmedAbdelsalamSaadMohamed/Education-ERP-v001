CREATE OR REPLACE VIEW erp_v_subscription_status AS
SELECT c.customer_id,
       c.customer_code,
       c.display_name AS customer_name,
       ct.contract_id,
       ct.contract_number,
       s.subscription_id,
       s.subscription_code,
       p.plan_code,
       p.plan_name,
       s.subscription_status,
       s.start_date,
       s.end_date,
       s.renewal_date,
       s.agreed_price,
       s.currency_code,
       t.tenant_id,
       t.tenant_code,
       t.environment_code,
       t.service_status,
       t.activated_at
  FROM erp_customers c
  JOIN erp_contracts ct ON ct.customer_id = c.customer_id
  JOIN erp_subscriptions s ON s.contract_id = ct.contract_id
  JOIN erp_subscription_plans p ON p.plan_id = s.plan_id
  LEFT JOIN erp_tenants t ON t.subscription_id = s.subscription_id;

CREATE OR REPLACE VIEW erp_v_tenant_entitlements AS
SELECT t.tenant_id,
       t.tenant_code,
       t.service_status,
       s.subscription_id,
       s.subscription_status,
       m.module_code,
       m.module_name,
       e.entitlement_status,
       e.limit_qty,
       e.limit_unit,
       e.effective_from,
       e.effective_to
  FROM erp_tenants t
  JOIN erp_subscriptions s ON s.subscription_id = t.subscription_id
  JOIN erp_entitlements e ON e.subscription_id = s.subscription_id
  JOIN erp_modules m ON m.module_id = e.module_id;

CREATE OR REPLACE VIEW erp_v_go_live_readiness AS
SELECT t.tenant_id,
       t.tenant_code,
       COUNT(CASE WHEN rct.is_mandatory = 'Y' THEN 1 END) AS mandatory_count,
       COUNT(CASE WHEN rct.is_mandatory = 'Y' AND rc.check_status = 'PASS' THEN 1 END) AS passed_count,
       COUNT(CASE WHEN rct.is_mandatory = 'Y' AND rc.check_status = 'WAIVED'
                   AND rc.exception_expires_at > SYSTIMESTAMP THEN 1 END) AS valid_waiver_count,
       COUNT(CASE WHEN rct.is_mandatory = 'Y'
                   AND rc.check_status <> 'PASS'
                   AND (rc.check_status <> 'WAIVED' OR rc.exception_expires_at IS NULL
                        OR rc.exception_expires_at <= SYSTIMESTAMP)
                  THEN 1 END) AS blocking_count,
       CASE WHEN COUNT(CASE WHEN rct.is_mandatory = 'Y'
                             AND rc.check_status <> 'PASS'
                             AND (rc.check_status <> 'WAIVED' OR rc.exception_expires_at IS NULL
                                  OR rc.exception_expires_at <= SYSTIMESTAMP)
                            THEN 1 END) = 0
            AND COUNT(CASE WHEN rct.is_mandatory = 'Y' THEN 1 END) > 0
            THEN 'READY' ELSE 'NOT_READY' END AS readiness_status
  FROM erp_tenants t
  LEFT JOIN erp_readiness_checks rc ON rc.tenant_id = t.tenant_id
  LEFT JOIN erp_readiness_check_types rct ON rct.check_type_id = rc.check_type_id
 GROUP BY t.tenant_id, t.tenant_code;

CREATE OR REPLACE VIEW erp_v_invoice_balance AS
SELECT i.invoice_id,
       i.invoice_number,
       i.subscription_id,
       i.invoice_date,
       i.due_date,
       i.amount_due,
       i.amount_paid,
       i.amount_due - i.amount_paid AS balance_due,
       i.currency_code,
       i.invoice_status
  FROM erp_subscription_invoices i;
