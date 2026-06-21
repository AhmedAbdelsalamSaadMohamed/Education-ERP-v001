-- Foreign-key, operational lookup, and audit indexes.

CREATE INDEX erp_customer_contacts_ix1 ON erp_customer_contacts (customer_id, is_active);
CREATE INDEX erp_plan_modules_ix1 ON erp_plan_modules (module_id);
CREATE INDEX erp_contracts_ix1 ON erp_contracts (customer_id, contract_status);
CREATE INDEX erp_contracts_ix2 ON erp_contracts (end_date, contract_status);
CREATE INDEX erp_subscriptions_ix1 ON erp_subscriptions (contract_id, subscription_status);
CREATE INDEX erp_subscriptions_ix2 ON erp_subscriptions (plan_id, subscription_status);
CREATE INDEX erp_subscriptions_ix3 ON erp_subscriptions (renewal_date, subscription_status);
CREATE INDEX erp_entitlements_ix1 ON erp_entitlements (module_id, entitlement_status);
CREATE INDEX erp_entitlements_ix2 ON erp_entitlements (effective_to, entitlement_status);
CREATE INDEX erp_invoices_ix1 ON erp_subscription_invoices (subscription_id, invoice_status);
CREATE INDEX erp_invoices_ix2 ON erp_subscription_invoices (due_date, invoice_status);
CREATE INDEX erp_payments_ix1 ON erp_payments (invoice_id, payment_date);
CREATE INDEX erp_migration_runs_ix1 ON erp_data_migration_runs (tenant_id, run_status);
CREATE INDEX erp_readiness_checks_ix1 ON erp_readiness_checks (check_type_id, check_status);
CREATE INDEX erp_support_cases_ix1 ON erp_support_cases (tenant_id, case_status, severity_code);
CREATE INDEX erp_job_executions_ix1 ON erp_job_executions (scheduled_job_id, started_at);
CREATE INDEX erp_usage_metrics_ix1 ON erp_usage_metrics (metric_code, measured_at);
CREATE INDEX erp_audit_events_ix1 ON erp_audit_events (tenant_id, event_timestamp);
CREATE INDEX erp_audit_events_ix2 ON erp_audit_events (object_type, object_id, event_timestamp);
CREATE INDEX erp_audit_events_ix3 ON erp_audit_events (correlation_id);
CREATE UNIQUE INDEX erp_scheduled_jobs_uix1
    ON erp_scheduled_jobs (NVL(tenant_id, -1), job_code);
