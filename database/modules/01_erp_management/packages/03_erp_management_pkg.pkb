CREATE OR REPLACE PACKAGE BODY erp_management_pkg AS

    FUNCTION norm(p_value IN VARCHAR2) RETURN VARCHAR2 IS
    BEGIN
        RETURN UPPER(TRIM(p_value));
    END norm;

    PROCEDURE require_value(p_value IN VARCHAR2, p_name IN VARCHAR2) IS
    BEGIN
        IF TRIM(p_value) IS NULL THEN
            raise_application_error(-20001, p_name || ' is required');
        END IF;
    END require_value;

    PROCEDURE write_audit (
        p_action_code    IN VARCHAR2,
        p_object_type    IN VARCHAR2,
        p_object_id      IN VARCHAR2,
        p_tenant_id      IN NUMBER,
        p_old_values     IN CLOB,
        p_new_values     IN CLOB,
        p_result_code    IN VARCHAR2,
        p_correlation_id IN VARCHAR2
    ) IS
        PRAGMA AUTONOMOUS_TRANSACTION;
    BEGIN
        INSERT INTO erp_audit_events (
            actor_name, action_code, object_type, object_id, tenant_id,
            correlation_id, old_values, new_values, result_code,
            client_identifier, ip_address
        ) VALUES (
            COALESCE(SYS_CONTEXT('USERENV','CLIENT_IDENTIFIER'),
                     SYS_CONTEXT('USERENV','SESSION_USER')),
            norm(p_action_code), norm(p_object_type), p_object_id, p_tenant_id,
            COALESCE(p_correlation_id, SYS_CONTEXT('USERENV','CLIENT_IDENTIFIER')),
            p_old_values, p_new_values, norm(p_result_code),
            SYS_CONTEXT('USERENV','CLIENT_IDENTIFIER'),
            SYS_CONTEXT('USERENV','IP_ADDRESS')
        );
        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END write_audit;

    PROCEDURE create_customer (
        p_customer_code IN VARCHAR2,
        p_legal_name    IN VARCHAR2,
        p_display_name  IN VARCHAR2,
        p_country_code  IN VARCHAR2,
        p_tax_number    IN VARCHAR2,
        p_customer_id   OUT NUMBER
    ) IS
    BEGIN
        require_value(p_customer_code, 'customer_code');
        require_value(p_legal_name, 'legal_name');
        require_value(p_display_name, 'display_name');
        IF LENGTH(TRIM(p_country_code)) <> 2 THEN
            raise_application_error(-20002, 'country_code must contain two characters');
        END IF;

        INSERT INTO erp_customers (
            customer_code, legal_name, display_name, country_code, tax_number
        ) VALUES (
            norm(p_customer_code), TRIM(p_legal_name), TRIM(p_display_name),
            norm(p_country_code), TRIM(p_tax_number)
        ) RETURNING customer_id INTO p_customer_id;

        write_audit('CREATE', 'CUSTOMER', TO_CHAR(p_customer_id), NULL, NULL,
            JSON_OBJECT('customerCode' VALUE norm(p_customer_code) RETURNING CLOB));
    END create_customer;

    PROCEDURE update_customer (
        p_customer_id        IN NUMBER,
        p_legal_name         IN VARCHAR2,
        p_display_name       IN VARCHAR2,
        p_tax_number         IN VARCHAR2,
        p_expected_row_version IN NUMBER
    ) IS
        l_new_version NUMBER;
    BEGIN
        UPDATE erp_customers
           SET legal_name = COALESCE(TRIM(p_legal_name), legal_name),
               display_name = COALESCE(TRIM(p_display_name), display_name),
               tax_number = COALESCE(TRIM(p_tax_number), tax_number)
         WHERE customer_id = p_customer_id
           AND row_version = p_expected_row_version
        RETURNING row_version INTO l_new_version;

        IF SQL%ROWCOUNT = 0 THEN
            raise_application_error(-20023, 'Customer was not found or row version is stale');
        END IF;

        write_audit('UPDATE', 'CUSTOMER', TO_CHAR(p_customer_id), NULL,
            JSON_OBJECT('rowVersion' VALUE p_expected_row_version RETURNING CLOB),
            JSON_OBJECT('rowVersion' VALUE l_new_version RETURNING CLOB));
    END update_customer;

    PROCEDURE add_customer_contact (
        p_customer_id   IN NUMBER,
        p_contact_type  IN VARCHAR2,
        p_full_name     IN VARCHAR2,
        p_email_address IN VARCHAR2,
        p_phone_number  IN VARCHAR2,
        p_is_primary    IN CHAR,
        p_contact_id    OUT NUMBER
    ) IS
        l_dummy NUMBER;
    BEGIN
        SELECT 1 INTO l_dummy FROM erp_customers WHERE customer_id = p_customer_id;
        require_value(p_full_name, 'full_name');

        IF norm(p_is_primary) = 'Y' THEN
            UPDATE erp_customer_contacts
               SET is_primary = 'N'
             WHERE customer_id = p_customer_id
               AND contact_type = norm(p_contact_type)
               AND is_primary = 'Y';
        END IF;

        INSERT INTO erp_customer_contacts (
            customer_id, contact_type, full_name, email_address, phone_number, is_primary
        ) VALUES (
            p_customer_id, norm(p_contact_type), TRIM(p_full_name),
            LOWER(TRIM(p_email_address)), TRIM(p_phone_number), norm(p_is_primary)
        ) RETURNING contact_id INTO p_contact_id;

        write_audit('CREATE', 'CUSTOMER_CONTACT', TO_CHAR(p_contact_id), NULL);
    END add_customer_contact;

    PROCEDURE create_plan (
        p_plan_code      IN VARCHAR2,
        p_plan_name      IN VARCHAR2,
        p_billing_period IN VARCHAR2,
        p_base_price     IN NUMBER,
        p_currency_code  IN VARCHAR2,
        p_effective_from IN DATE,
        p_plan_id        OUT NUMBER
    ) IS
    BEGIN
        INSERT INTO erp_subscription_plans (
            plan_code, plan_name, billing_period, base_price,
            currency_code, effective_from
        ) VALUES (
            norm(p_plan_code), TRIM(p_plan_name), norm(p_billing_period),
            p_base_price, norm(p_currency_code), p_effective_from
        ) RETURNING plan_id INTO p_plan_id;
        write_audit('CREATE', 'SUBSCRIPTION_PLAN', TO_CHAR(p_plan_id), NULL);
    END create_plan;

    PROCEDURE set_plan_module (
        p_plan_id           IN NUMBER,
        p_module_code       IN VARCHAR2,
        p_default_limit_qty IN NUMBER,
        p_limit_unit        IN VARCHAR2
    ) IS
        l_module_id NUMBER;
    BEGIN
        SELECT module_id INTO l_module_id
          FROM erp_modules
         WHERE module_code = norm(p_module_code)
           AND is_customer_visible = 'Y'
           AND is_active = 'Y';

        MERGE INTO erp_plan_modules t
        USING (SELECT p_plan_id plan_id, l_module_id module_id FROM dual) s
           ON (t.plan_id = s.plan_id AND t.module_id = s.module_id)
        WHEN MATCHED THEN UPDATE SET
            t.default_limit_qty = p_default_limit_qty,
            t.limit_unit = norm(p_limit_unit)
        WHEN NOT MATCHED THEN INSERT
            (plan_id, module_id, default_limit_qty, limit_unit)
        VALUES (p_plan_id, l_module_id, p_default_limit_qty, norm(p_limit_unit));

        write_audit('SET_MODULE', 'SUBSCRIPTION_PLAN', TO_CHAR(p_plan_id), NULL);
    END set_plan_module;

    PROCEDURE create_contract (
        p_customer_id     IN NUMBER,
        p_contract_number IN VARCHAR2,
        p_start_date      IN DATE,
        p_end_date        IN DATE,
        p_currency_code   IN VARCHAR2,
        p_contract_value  IN NUMBER,
        p_quotation_ref   IN VARCHAR2,
        p_contract_id     OUT NUMBER
    ) IS
        l_dummy NUMBER;
    BEGIN
        SELECT 1 INTO l_dummy FROM erp_customers WHERE customer_id = p_customer_id;
        IF p_end_date < p_start_date THEN
            raise_application_error(-20003, 'contract end_date cannot precede start_date');
        END IF;
        IF p_contract_value < 0 THEN
            raise_application_error(-20004, 'contract_value cannot be negative');
        END IF;

        INSERT INTO erp_contracts (
            customer_id, contract_number, quotation_ref, start_date, end_date,
            currency_code, contract_value
        ) VALUES (
            p_customer_id, norm(p_contract_number), TRIM(p_quotation_ref),
            p_start_date, p_end_date, norm(p_currency_code), p_contract_value
        ) RETURNING contract_id INTO p_contract_id;

        write_audit('CREATE', 'CONTRACT', TO_CHAR(p_contract_id), NULL);
    END create_contract;

    PROCEDURE sign_contract (
        p_contract_id IN NUMBER,
        p_signed_at   IN TIMESTAMP WITH TIME ZONE
    ) IS
    BEGIN
        UPDATE erp_contracts
           SET contract_status = 'SIGNED', signed_at = p_signed_at
         WHERE contract_id = p_contract_id
           AND contract_status IN ('DRAFT','PENDING_APPROVAL');
        IF SQL%ROWCOUNT = 0 THEN
            raise_application_error(-20005, 'Contract is missing or cannot be signed from its current status');
        END IF;
        write_audit('SIGN', 'CONTRACT', TO_CHAR(p_contract_id), NULL);
    END sign_contract;

    PROCEDURE create_subscription (
        p_subscription_code IN VARCHAR2,
        p_contract_id       IN NUMBER,
        p_plan_id           IN NUMBER,
        p_start_date        IN DATE,
        p_end_date          IN DATE,
        p_agreed_price      IN NUMBER,
        p_currency_code     IN VARCHAR2,
        p_auto_renew        IN CHAR,
        p_subscription_id   OUT NUMBER
    ) IS
        l_count NUMBER;
    BEGIN
        SELECT COUNT(*) INTO l_count
          FROM erp_contracts
         WHERE contract_id = p_contract_id
           AND contract_status IN ('SIGNED','ACTIVE');
        IF l_count = 0 THEN
            raise_application_error(-20006, 'A signed or active contract is required');
        END IF;

        SELECT COUNT(*) INTO l_count
          FROM erp_subscription_plans
         WHERE plan_id = p_plan_id
           AND is_active = 'Y'
           AND effective_from <= p_start_date
           AND (effective_to IS NULL OR effective_to >= p_start_date);
        IF l_count = 0 THEN
            raise_application_error(-20007, 'An effective active plan is required');
        END IF;

        INSERT INTO erp_subscriptions (
            subscription_code, contract_id, plan_id, start_date, end_date,
            renewal_date, agreed_price, currency_code, auto_renew
        ) VALUES (
            norm(p_subscription_code), p_contract_id, p_plan_id, p_start_date,
            p_end_date, p_end_date, p_agreed_price, norm(p_currency_code), norm(p_auto_renew)
        ) RETURNING subscription_id INTO p_subscription_id;

        INSERT INTO erp_entitlements (
            subscription_id, module_id, limit_qty, limit_unit, effective_from, effective_to
        )
        SELECT p_subscription_id, pm.module_id, pm.default_limit_qty, pm.limit_unit,
               p_start_date, p_end_date
          FROM erp_plan_modules pm
         WHERE pm.plan_id = p_plan_id;

        write_audit('CREATE', 'SUBSCRIPTION', TO_CHAR(p_subscription_id), NULL);
    END create_subscription;

    PROCEDURE provision_tenant (
        p_subscription_id IN NUMBER,
        p_tenant_code     IN VARCHAR2,
        p_environment_code IN VARCHAR2,
        p_external_ref    IN VARCHAR2,
        p_tenant_id       OUT NUMBER
    ) IS
        l_status erp_subscriptions.subscription_status%TYPE;
    BEGIN
        SELECT subscription_status INTO l_status
          FROM erp_subscriptions
         WHERE subscription_id = p_subscription_id
         FOR UPDATE;
        IF l_status <> 'CONTRACTED' THEN
            raise_application_error(-20008, 'Only a contracted subscription can be provisioned');
        END IF;

        INSERT INTO erp_tenants (
            tenant_code, subscription_id, environment_code, external_ref
        ) VALUES (
            norm(p_tenant_code), p_subscription_id, norm(p_environment_code), TRIM(p_external_ref)
        ) RETURNING tenant_id INTO p_tenant_id;

        INSERT INTO erp_readiness_checks (tenant_id, check_type_id)
        SELECT p_tenant_id, check_type_id
          FROM erp_readiness_check_types
         WHERE is_active = 'Y';

        INSERT ALL
          INTO erp_provisioning_tasks (tenant_id, task_code, task_name)
            VALUES (p_tenant_id, 'CREATE_ENVIRONMENT', 'Create tenant environment')
          INTO erp_provisioning_tasks (tenant_id, task_code, task_name)
            VALUES (p_tenant_id, 'CONFIGURE_ENTITLEMENTS', 'Configure contracted entitlements')
          INTO erp_provisioning_tasks (tenant_id, task_code, task_name)
            VALUES (p_tenant_id, 'INVITE_INITIAL_ADMIN', 'Invite initial School Administrator')
          INTO erp_provisioning_tasks (tenant_id, task_code, task_name)
            VALUES (p_tenant_id, 'VALIDATE_MONITORING', 'Validate monitoring and support routing')
        SELECT 1 FROM dual;

        UPDATE erp_subscriptions
           SET subscription_status = 'PROVISIONING'
         WHERE subscription_id = p_subscription_id;

        write_audit('PROVISION', 'TENANT', TO_CHAR(p_tenant_id), p_tenant_id);
    END provision_tenant;

    PROCEDURE set_feature_flag (
        p_subscription_id IN NUMBER,
        p_module_code     IN VARCHAR2,
        p_feature_code    IN VARCHAR2,
        p_is_enabled      IN CHAR,
        p_effective_from  IN DATE,
        p_effective_to    IN DATE
    ) IS
        l_entitlement_id NUMBER;
        l_tenant_id NUMBER;
    BEGIN
        SELECT e.entitlement_id
          INTO l_entitlement_id
          FROM erp_entitlements e
          JOIN erp_modules m ON m.module_id = e.module_id
         WHERE e.subscription_id = p_subscription_id
           AND m.module_code = norm(p_module_code)
           AND e.entitlement_status = 'ACTIVE'
           AND e.effective_from <= p_effective_from
           AND (e.effective_to IS NULL OR e.effective_to >= p_effective_from);

        INSERT INTO erp_feature_flags (
            entitlement_id, feature_code, is_enabled, effective_from, effective_to
        ) VALUES (
            l_entitlement_id, norm(p_feature_code), norm(p_is_enabled),
            p_effective_from, p_effective_to
        );

        BEGIN
            SELECT tenant_id INTO l_tenant_id FROM erp_tenants
             WHERE subscription_id = p_subscription_id;
        EXCEPTION WHEN NO_DATA_FOUND THEN l_tenant_id := NULL;
        END;
        write_audit('SET_FEATURE', 'ENTITLEMENT', TO_CHAR(l_entitlement_id), l_tenant_id);
    END set_feature_flag;

    PROCEDURE update_provisioning_task (
        p_tenant_id    IN NUMBER,
        p_task_code    IN VARCHAR2,
        p_task_status  IN VARCHAR2,
        p_assigned_to  IN VARCHAR2,
        p_evidence_uri IN VARCHAR2,
        p_notes        IN VARCHAR2
    ) IS
    BEGIN
        UPDATE erp_provisioning_tasks
           SET task_status = norm(p_task_status),
               assigned_to = TRIM(p_assigned_to),
               evidence_uri = TRIM(p_evidence_uri),
               notes = TRIM(p_notes),
               completed_at = CASE WHEN norm(p_task_status) IN ('PASSED','FAILED','WAIVED')
                                   THEN SYSTIMESTAMP ELSE NULL END
         WHERE tenant_id = p_tenant_id
           AND task_code = norm(p_task_code);
        IF SQL%ROWCOUNT = 0 THEN
            raise_application_error(-20016, 'Provisioning task was not found');
        END IF;
        write_audit('UPDATE_TASK', 'TENANT', TO_CHAR(p_tenant_id), p_tenant_id);
    END update_provisioning_task;

    PROCEDURE create_migration_run (
        p_tenant_id       IN NUMBER,
        p_run_type        IN VARCHAR2,
        p_source_name     IN VARCHAR2,
        p_migration_run_id OUT NUMBER
    ) IS
    BEGIN
        INSERT INTO erp_data_migration_runs (
            tenant_id, run_type, source_name, run_status, started_at
        ) VALUES (
            p_tenant_id, norm(p_run_type), TRIM(p_source_name), 'RUNNING', SYSTIMESTAMP
        ) RETURNING migration_run_id INTO p_migration_run_id;
        write_audit('START_MIGRATION', 'MIGRATION_RUN', TO_CHAR(p_migration_run_id), p_tenant_id);
    END create_migration_run;

    PROCEDURE complete_migration_run (
        p_migration_run_id IN NUMBER,
        p_run_status       IN VARCHAR2,
        p_total_rows       IN NUMBER,
        p_accepted_rows    IN NUMBER,
        p_rejected_rows    IN NUMBER,
        p_report_uri       IN VARCHAR2
    ) IS
        l_tenant_id NUMBER;
    BEGIN
        IF norm(p_run_status) NOT IN ('PASSED','FAILED','CANCELLED') THEN
            raise_application_error(-20017, 'Invalid final migration status');
        END IF;
        UPDATE erp_data_migration_runs
           SET run_status = norm(p_run_status), completed_at = SYSTIMESTAMP,
               total_rows = p_total_rows, accepted_rows = p_accepted_rows,
               rejected_rows = p_rejected_rows, report_uri = TRIM(p_report_uri)
         WHERE migration_run_id = p_migration_run_id
           AND run_status = 'RUNNING'
        RETURNING tenant_id INTO l_tenant_id;
        IF SQL%ROWCOUNT = 0 THEN
            raise_application_error(-20018, 'Running migration was not found');
        END IF;
        write_audit('FINISH_MIGRATION', 'MIGRATION_RUN', TO_CHAR(p_migration_run_id), l_tenant_id);
    END complete_migration_run;

    PROCEDURE set_readiness_result (
        p_tenant_id       IN NUMBER,
        p_check_code      IN VARCHAR2,
        p_check_status    IN VARCHAR2,
        p_evidence_uri    IN VARCHAR2,
        p_exception_reason IN VARCHAR2,
        p_exception_expires_at IN TIMESTAMP WITH TIME ZONE
    ) IS
    BEGIN
        UPDATE erp_readiness_checks rc
           SET check_status = norm(p_check_status),
               checked_by = COALESCE(SYS_CONTEXT('USERENV','CLIENT_IDENTIFIER'),
                                     SYS_CONTEXT('USERENV','SESSION_USER')),
               checked_at = SYSTIMESTAMP,
               evidence_uri = TRIM(p_evidence_uri),
               exception_reason = TRIM(p_exception_reason),
               exception_expires_at = p_exception_expires_at
         WHERE rc.tenant_id = p_tenant_id
           AND rc.check_type_id = (
               SELECT check_type_id
                 FROM erp_readiness_check_types
                WHERE check_code = norm(p_check_code)
           );
        IF SQL%ROWCOUNT = 0 THEN
            raise_application_error(-20009, 'Readiness check was not found for the tenant');
        END IF;
        write_audit('SET_READINESS', 'TENANT', TO_CHAR(p_tenant_id), p_tenant_id);
    END set_readiness_result;

    PROCEDURE complete_handover (
        p_tenant_id        IN NUMBER,
        p_accepted_by_name IN VARCHAR2,
        p_accepted_by_email IN VARCHAR2,
        p_go_live_at       IN TIMESTAMP WITH TIME ZONE,
        p_evidence_uri     IN VARCHAR2,
        p_hypercare_end_at IN TIMESTAMP WITH TIME ZONE,
        p_handover_id      OUT NUMBER
    ) IS
        l_total_mandatory NUMBER;
        l_blocking NUMBER;
        l_subscription_id NUMBER;
    BEGIN
        SELECT COUNT(CASE WHEN rct.is_mandatory = 'Y' THEN 1 END),
               COUNT(CASE WHEN rct.is_mandatory = 'Y'
                           AND rc.check_status <> 'PASS'
                           AND (rc.check_status <> 'WAIVED' OR rc.exception_expires_at IS NULL
                                OR rc.exception_expires_at <= SYSTIMESTAMP)
                          THEN 1 END)
          INTO l_total_mandatory, l_blocking
          FROM erp_readiness_checks rc
          JOIN erp_readiness_check_types rct ON rct.check_type_id = rc.check_type_id
         WHERE rc.tenant_id = p_tenant_id;

        IF l_total_mandatory = 0 OR l_blocking > 0 THEN
            raise_application_error(-20010, 'Mandatory go-live checks are incomplete or blocked');
        END IF;

        SELECT subscription_id INTO l_subscription_id
          FROM erp_tenants
         WHERE tenant_id = p_tenant_id
         FOR UPDATE;

        INSERT INTO erp_handover_records (
            tenant_id, accepted_by_name, accepted_by_email, accepted_at,
            go_live_at, evidence_uri, hypercare_end_at
        ) VALUES (
            p_tenant_id, TRIM(p_accepted_by_name), LOWER(TRIM(p_accepted_by_email)),
            SYSTIMESTAMP, p_go_live_at, TRIM(p_evidence_uri), p_hypercare_end_at
        ) RETURNING handover_id INTO p_handover_id;

        UPDATE erp_tenants
           SET service_status = 'ACTIVE', activated_at = p_go_live_at
         WHERE tenant_id = p_tenant_id;
        UPDATE erp_subscriptions
           SET subscription_status = 'ACTIVE'
         WHERE subscription_id = l_subscription_id
           AND subscription_status IN ('PROVISIONING','READY_FOR_HANDOVER');
        IF SQL%ROWCOUNT = 0 THEN
            raise_application_error(-20011, 'Subscription cannot be activated from its current status');
        END IF;

        write_audit('HANDOVER', 'TENANT', TO_CHAR(p_tenant_id), p_tenant_id);
    END complete_handover;

    PROCEDURE change_subscription_status (
        p_subscription_id IN NUMBER,
        p_new_status      IN VARCHAR2,
        p_reason          IN VARCHAR2
    ) IS
        l_old_status erp_subscriptions.subscription_status%TYPE;
        l_new_status erp_subscriptions.subscription_status%TYPE := norm(p_new_status);
        l_allowed BOOLEAN := FALSE;
        l_tenant_id NUMBER;
    BEGIN
        SELECT subscription_status INTO l_old_status
          FROM erp_subscriptions
         WHERE subscription_id = p_subscription_id
         FOR UPDATE;

        l_allowed :=
            (l_old_status = 'ACTIVE' AND l_new_status IN ('RENEWAL_DUE','SUSPENDED')) OR
            (l_old_status = 'RENEWAL_DUE' AND l_new_status IN ('ACTIVE','GRACE_PERIOD')) OR
            (l_old_status = 'GRACE_PERIOD' AND l_new_status IN ('ACTIVE','SUSPENDED')) OR
            (l_old_status = 'SUSPENDED' AND l_new_status IN ('ACTIVE','TERMINATED')) OR
            (l_old_status = 'CONTRACTED' AND l_new_status = 'CANCELLED') OR
            (l_old_status = l_new_status);

        IF NOT l_allowed THEN
            raise_application_error(-20012, 'Invalid subscription transition: ' || l_old_status || ' -> ' || l_new_status);
        END IF;
        IF l_new_status = 'SUSPENDED' AND TRIM(p_reason) IS NULL THEN
            raise_application_error(-20013, 'A suspension reason is required');
        END IF;

        UPDATE erp_subscriptions
           SET subscription_status = l_new_status,
               suspension_reason = CASE WHEN l_new_status = 'SUSPENDED' THEN TRIM(p_reason) ELSE NULL END
         WHERE subscription_id = p_subscription_id;

        BEGIN
            SELECT tenant_id INTO l_tenant_id
              FROM erp_tenants
             WHERE subscription_id = p_subscription_id;
            UPDATE erp_tenants
               SET service_status = CASE l_new_status
                    WHEN 'SUSPENDED' THEN 'SUSPENDED'
                    WHEN 'TERMINATED' THEN 'TERMINATED'
                    WHEN 'ACTIVE' THEN 'ACTIVE'
                    ELSE service_status END,
                   suspended_at = CASE WHEN l_new_status = 'SUSPENDED' THEN SYSTIMESTAMP ELSE NULL END
             WHERE tenant_id = l_tenant_id;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN l_tenant_id := NULL;
        END;

        write_audit('STATUS_CHANGE', 'SUBSCRIPTION', TO_CHAR(p_subscription_id), l_tenant_id,
            JSON_OBJECT('status' VALUE l_old_status RETURNING CLOB),
            JSON_OBJECT('status' VALUE l_new_status, 'reason' VALUE p_reason RETURNING CLOB));
    END change_subscription_status;

    PROCEDURE create_invoice (
        p_subscription_id IN NUMBER,
        p_invoice_number  IN VARCHAR2,
        p_invoice_date    IN DATE,
        p_due_date        IN DATE,
        p_amount_due      IN NUMBER,
        p_currency_code   IN VARCHAR2,
        p_invoice_id      OUT NUMBER
    ) IS
        l_dummy NUMBER;
    BEGIN
        SELECT 1 INTO l_dummy FROM erp_subscriptions WHERE subscription_id = p_subscription_id;
        INSERT INTO erp_subscription_invoices (
            subscription_id, invoice_number, invoice_date, due_date,
            amount_due, currency_code
        ) VALUES (
            p_subscription_id, norm(p_invoice_number), p_invoice_date, p_due_date,
            p_amount_due, norm(p_currency_code)
        ) RETURNING invoice_id INTO p_invoice_id;
        write_audit('CREATE', 'SUBSCRIPTION_INVOICE', TO_CHAR(p_invoice_id), NULL);
    END create_invoice;

    PROCEDURE record_payment (
        p_invoice_id        IN NUMBER,
        p_payment_reference IN VARCHAR2,
        p_payment_date      IN DATE,
        p_amount            IN NUMBER,
        p_currency_code     IN VARCHAR2,
        p_payment_method    IN VARCHAR2,
        p_external_ref      IN VARCHAR2,
        p_payment_id        OUT NUMBER
    ) IS
        l_amount_due erp_subscription_invoices.amount_due%TYPE;
        l_amount_paid erp_subscription_invoices.amount_paid%TYPE;
        l_currency erp_subscription_invoices.currency_code%TYPE;
    BEGIN
        SELECT amount_due, amount_paid, currency_code
          INTO l_amount_due, l_amount_paid, l_currency
          FROM erp_subscription_invoices
         WHERE invoice_id = p_invoice_id
         FOR UPDATE;
        IF p_amount <= 0 OR l_amount_paid + p_amount > l_amount_due THEN
            raise_application_error(-20014, 'Payment must be positive and cannot exceed the balance');
        END IF;
        IF norm(p_currency_code) <> l_currency THEN
            raise_application_error(-20015, 'Payment currency must match invoice currency');
        END IF;

        INSERT INTO erp_payments (
            invoice_id, payment_reference, payment_date, amount,
            currency_code, payment_method, external_ref
        ) VALUES (
            p_invoice_id, norm(p_payment_reference), p_payment_date, p_amount,
            norm(p_currency_code), norm(p_payment_method), TRIM(p_external_ref)
        ) RETURNING payment_id INTO p_payment_id;

        UPDATE erp_subscription_invoices
           SET amount_paid = amount_paid + p_amount,
               invoice_status = CASE WHEN amount_paid + p_amount = amount_due
                                     THEN 'PAID' ELSE 'PARTIALLY_PAID' END
         WHERE invoice_id = p_invoice_id;
        write_audit('RECORD_PAYMENT', 'PAYMENT', TO_CHAR(p_payment_id), NULL);
    END record_payment;

    PROCEDURE open_support_case (
        p_tenant_id    IN NUMBER,
        p_case_number  IN VARCHAR2,
        p_severity_code IN VARCHAR2,
        p_subject      IN VARCHAR2,
        p_assigned_to  IN VARCHAR2,
        p_support_case_id OUT NUMBER
    ) IS
    BEGIN
        INSERT INTO erp_support_cases (
            tenant_id, case_number, severity_code, subject, assigned_to
        ) VALUES (
            p_tenant_id, norm(p_case_number), norm(p_severity_code),
            TRIM(p_subject), TRIM(p_assigned_to)
        ) RETURNING support_case_id INTO p_support_case_id;
        write_audit('OPEN', 'SUPPORT_CASE', TO_CHAR(p_support_case_id), p_tenant_id);
    END open_support_case;

    PROCEDURE close_support_case (
        p_support_case_id IN NUMBER,
        p_resolution_status IN VARCHAR2
    ) IS
        l_tenant_id NUMBER;
        l_status VARCHAR2(20) := norm(p_resolution_status);
    BEGIN
        IF l_status NOT IN ('RESOLVED','CLOSED','CANCELLED') THEN
            raise_application_error(-20019, 'Invalid support-case resolution status');
        END IF;
        UPDATE erp_support_cases
           SET case_status = l_status,
               resolved_at = CASE WHEN l_status = 'RESOLVED' THEN SYSTIMESTAMP ELSE resolved_at END,
               closed_at = CASE WHEN l_status IN ('CLOSED','CANCELLED') THEN SYSTIMESTAMP ELSE NULL END
         WHERE support_case_id = p_support_case_id
           AND case_status NOT IN ('CLOSED','CANCELLED')
        RETURNING tenant_id INTO l_tenant_id;
        IF SQL%ROWCOUNT = 0 THEN
            raise_application_error(-20020, 'Open support case was not found');
        END IF;
        write_audit('CLOSE', 'SUPPORT_CASE', TO_CHAR(p_support_case_id), l_tenant_id);
    END close_support_case;

    PROCEDURE create_scheduled_job (
        p_tenant_id          IN NUMBER,
        p_job_code           IN VARCHAR2,
        p_job_name           IN VARCHAR2,
        p_schedule_expression IN VARCHAR2,
        p_scheduled_job_id   OUT NUMBER
    ) IS
    BEGIN
        INSERT INTO erp_scheduled_jobs (
            tenant_id, job_code, job_name, schedule_expression
        ) VALUES (
            p_tenant_id, norm(p_job_code), TRIM(p_job_name), TRIM(p_schedule_expression)
        ) RETURNING scheduled_job_id INTO p_scheduled_job_id;
        write_audit('CREATE', 'SCHEDULED_JOB', TO_CHAR(p_scheduled_job_id), p_tenant_id);
    END create_scheduled_job;

    PROCEDURE start_job_execution (
        p_scheduled_job_id IN NUMBER,
        p_correlation_id   IN VARCHAR2,
        p_job_execution_id OUT NUMBER
    ) IS
    BEGIN
        INSERT INTO erp_job_executions (
            scheduled_job_id, run_status, correlation_id
        ) VALUES (
            p_scheduled_job_id, 'RUNNING', TRIM(p_correlation_id)
        ) RETURNING job_execution_id INTO p_job_execution_id;
        UPDATE erp_scheduled_jobs SET last_run_at = SYSTIMESTAMP
         WHERE scheduled_job_id = p_scheduled_job_id;
    END start_job_execution;

    PROCEDURE finish_job_execution (
        p_job_execution_id IN NUMBER,
        p_run_status       IN VARCHAR2,
        p_result_message   IN VARCHAR2
    ) IS
    BEGIN
        IF norm(p_run_status) NOT IN ('SUCCEEDED','FAILED','CANCELLED','SKIPPED') THEN
            raise_application_error(-20021, 'Invalid final job status');
        END IF;
        UPDATE erp_job_executions
           SET run_status = norm(p_run_status), completed_at = SYSTIMESTAMP,
               result_message = TRIM(p_result_message)
         WHERE job_execution_id = p_job_execution_id
           AND run_status = 'RUNNING';
        IF SQL%ROWCOUNT = 0 THEN
            raise_application_error(-20022, 'Running job execution was not found');
        END IF;
    END finish_job_execution;

    PROCEDURE record_usage (
        p_tenant_id     IN NUMBER,
        p_metric_code   IN VARCHAR2,
        p_measured_at   IN TIMESTAMP WITH TIME ZONE,
        p_metric_value  IN NUMBER,
        p_metric_unit   IN VARCHAR2,
        p_source_system IN VARCHAR2,
        p_usage_metric_id OUT NUMBER
    ) IS
    BEGIN
        INSERT INTO erp_usage_metrics (
            tenant_id, metric_code, measured_at, metric_value, metric_unit, source_system
        ) VALUES (
            p_tenant_id, norm(p_metric_code), p_measured_at, p_metric_value,
            norm(p_metric_unit), norm(p_source_system)
        ) RETURNING usage_metric_id INTO p_usage_metric_id;
    END record_usage;

END erp_management_pkg;
/
SHOW ERRORS PACKAGE BODY erp_management_pkg
