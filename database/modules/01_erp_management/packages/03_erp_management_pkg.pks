CREATE OR REPLACE PACKAGE erp_management_pkg AUTHID DEFINER AS
    -- The caller owns commit/rollback for business transactions.
    -- WRITE_AUDIT is autonomous so security/audit records survive failed requests.

    PROCEDURE write_audit (
        p_action_code    IN VARCHAR2,
        p_object_type    IN VARCHAR2,
        p_object_id      IN VARCHAR2,
        p_tenant_id      IN NUMBER DEFAULT NULL,
        p_old_values     IN CLOB DEFAULT NULL,
        p_new_values     IN CLOB DEFAULT NULL,
        p_result_code    IN VARCHAR2 DEFAULT 'SUCCESS',
        p_correlation_id IN VARCHAR2 DEFAULT NULL
    );

    PROCEDURE create_customer (
        p_customer_code IN VARCHAR2,
        p_legal_name    IN VARCHAR2,
        p_display_name  IN VARCHAR2,
        p_country_code  IN VARCHAR2,
        p_tax_number    IN VARCHAR2 DEFAULT NULL,
        p_customer_id   OUT NUMBER
    );

    PROCEDURE update_customer (
        p_customer_id        IN NUMBER,
        p_legal_name         IN VARCHAR2 DEFAULT NULL,
        p_display_name       IN VARCHAR2 DEFAULT NULL,
        p_tax_number         IN VARCHAR2 DEFAULT NULL,
        p_expected_row_version IN NUMBER
    );

    PROCEDURE add_customer_contact (
        p_customer_id   IN NUMBER,
        p_contact_type  IN VARCHAR2,
        p_full_name     IN VARCHAR2,
        p_email_address IN VARCHAR2 DEFAULT NULL,
        p_phone_number  IN VARCHAR2 DEFAULT NULL,
        p_is_primary    IN CHAR DEFAULT 'N',
        p_contact_id    OUT NUMBER
    );

    PROCEDURE create_plan (
        p_plan_code      IN VARCHAR2,
        p_plan_name      IN VARCHAR2,
        p_billing_period IN VARCHAR2,
        p_base_price     IN NUMBER,
        p_currency_code  IN VARCHAR2,
        p_effective_from IN DATE DEFAULT TRUNC(SYSDATE),
        p_plan_id        OUT NUMBER
    );

    PROCEDURE set_plan_module (
        p_plan_id           IN NUMBER,
        p_module_code       IN VARCHAR2,
        p_default_limit_qty IN NUMBER DEFAULT NULL,
        p_limit_unit        IN VARCHAR2 DEFAULT NULL
    );

    PROCEDURE create_contract (
        p_customer_id     IN NUMBER,
        p_contract_number IN VARCHAR2,
        p_start_date      IN DATE,
        p_end_date        IN DATE,
        p_currency_code   IN VARCHAR2,
        p_contract_value  IN NUMBER,
        p_quotation_ref   IN VARCHAR2 DEFAULT NULL,
        p_contract_id     OUT NUMBER
    );

    PROCEDURE sign_contract (
        p_contract_id IN NUMBER,
        p_signed_at   IN TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP
    );

    PROCEDURE create_subscription (
        p_subscription_code IN VARCHAR2,
        p_contract_id       IN NUMBER,
        p_plan_id           IN NUMBER,
        p_start_date        IN DATE,
        p_end_date          IN DATE,
        p_agreed_price      IN NUMBER,
        p_currency_code     IN VARCHAR2,
        p_auto_renew        IN CHAR DEFAULT 'N',
        p_subscription_id   OUT NUMBER
    );

    PROCEDURE provision_tenant (
        p_subscription_id IN NUMBER,
        p_tenant_code     IN VARCHAR2,
        p_environment_code IN VARCHAR2 DEFAULT 'PROD',
        p_external_ref    IN VARCHAR2 DEFAULT NULL,
        p_tenant_id       OUT NUMBER
    );

    PROCEDURE set_feature_flag (
        p_subscription_id IN NUMBER,
        p_module_code     IN VARCHAR2,
        p_feature_code    IN VARCHAR2,
        p_is_enabled      IN CHAR,
        p_effective_from  IN DATE DEFAULT TRUNC(SYSDATE),
        p_effective_to    IN DATE DEFAULT NULL
    );

    PROCEDURE update_provisioning_task (
        p_tenant_id    IN NUMBER,
        p_task_code    IN VARCHAR2,
        p_task_status  IN VARCHAR2,
        p_assigned_to  IN VARCHAR2 DEFAULT NULL,
        p_evidence_uri IN VARCHAR2 DEFAULT NULL,
        p_notes        IN VARCHAR2 DEFAULT NULL
    );

    PROCEDURE create_migration_run (
        p_tenant_id       IN NUMBER,
        p_run_type        IN VARCHAR2,
        p_source_name     IN VARCHAR2,
        p_migration_run_id OUT NUMBER
    );

    PROCEDURE complete_migration_run (
        p_migration_run_id IN NUMBER,
        p_run_status       IN VARCHAR2,
        p_total_rows       IN NUMBER,
        p_accepted_rows    IN NUMBER,
        p_rejected_rows    IN NUMBER,
        p_report_uri       IN VARCHAR2 DEFAULT NULL
    );

    PROCEDURE set_readiness_result (
        p_tenant_id       IN NUMBER,
        p_check_code      IN VARCHAR2,
        p_check_status    IN VARCHAR2,
        p_evidence_uri    IN VARCHAR2 DEFAULT NULL,
        p_exception_reason IN VARCHAR2 DEFAULT NULL,
        p_exception_expires_at IN TIMESTAMP WITH TIME ZONE DEFAULT NULL
    );

    PROCEDURE complete_handover (
        p_tenant_id        IN NUMBER,
        p_accepted_by_name IN VARCHAR2,
        p_accepted_by_email IN VARCHAR2,
        p_go_live_at       IN TIMESTAMP WITH TIME ZONE,
        p_evidence_uri     IN VARCHAR2,
        p_hypercare_end_at IN TIMESTAMP WITH TIME ZONE DEFAULT NULL,
        p_handover_id      OUT NUMBER
    );

    PROCEDURE change_subscription_status (
        p_subscription_id IN NUMBER,
        p_new_status      IN VARCHAR2,
        p_reason          IN VARCHAR2 DEFAULT NULL
    );

    PROCEDURE create_invoice (
        p_subscription_id IN NUMBER,
        p_invoice_number  IN VARCHAR2,
        p_invoice_date    IN DATE,
        p_due_date        IN DATE,
        p_amount_due      IN NUMBER,
        p_currency_code   IN VARCHAR2,
        p_invoice_id      OUT NUMBER
    );

    PROCEDURE record_payment (
        p_invoice_id        IN NUMBER,
        p_payment_reference IN VARCHAR2,
        p_payment_date      IN DATE,
        p_amount            IN NUMBER,
        p_currency_code     IN VARCHAR2,
        p_payment_method    IN VARCHAR2,
        p_external_ref      IN VARCHAR2 DEFAULT NULL,
        p_payment_id        OUT NUMBER
    );

    PROCEDURE open_support_case (
        p_tenant_id    IN NUMBER,
        p_case_number  IN VARCHAR2,
        p_severity_code IN VARCHAR2,
        p_subject      IN VARCHAR2,
        p_assigned_to  IN VARCHAR2 DEFAULT NULL,
        p_support_case_id OUT NUMBER
    );

    PROCEDURE close_support_case (
        p_support_case_id IN NUMBER,
        p_resolution_status IN VARCHAR2 DEFAULT 'CLOSED'
    );

    PROCEDURE create_scheduled_job (
        p_tenant_id          IN NUMBER DEFAULT NULL,
        p_job_code           IN VARCHAR2,
        p_job_name           IN VARCHAR2,
        p_schedule_expression IN VARCHAR2,
        p_scheduled_job_id   OUT NUMBER
    );

    PROCEDURE start_job_execution (
        p_scheduled_job_id IN NUMBER,
        p_correlation_id   IN VARCHAR2 DEFAULT NULL,
        p_job_execution_id OUT NUMBER
    );

    PROCEDURE finish_job_execution (
        p_job_execution_id IN NUMBER,
        p_run_status       IN VARCHAR2,
        p_result_message   IN VARCHAR2 DEFAULT NULL
    );

    PROCEDURE record_usage (
        p_tenant_id     IN NUMBER,
        p_metric_code   IN VARCHAR2,
        p_measured_at   IN TIMESTAMP WITH TIME ZONE,
        p_metric_value  IN NUMBER,
        p_metric_unit   IN VARCHAR2,
        p_source_system IN VARCHAR2,
        p_usage_metric_id OUT NUMBER
    );
END erp_management_pkg;
/
SHOW ERRORS PACKAGE erp_management_pkg
