SET SERVEROUTPUT ON

DECLARE
    l_table_count NUMBER;
    l_invalid_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO l_table_count
      FROM user_tables
     WHERE table_name IN (
        'ERP_CUSTOMERS','ERP_CUSTOMER_CONTACTS','ERP_SUBSCRIPTION_PLANS','ERP_MODULES',
        'ERP_PLAN_MODULES','ERP_CONTRACTS','ERP_SUBSCRIPTIONS','ERP_TENANTS',
        'ERP_ENTITLEMENTS','ERP_FEATURE_FLAGS','ERP_SUBSCRIPTION_INVOICES','ERP_PAYMENTS',
        'ERP_PROVISIONING_TASKS','ERP_DATA_MIGRATION_RUNS','ERP_READINESS_CHECK_TYPES',
        'ERP_READINESS_CHECKS','ERP_HANDOVER_RECORDS','ERP_SUPPORT_CASES',
        'ERP_SCHEDULED_JOBS','ERP_JOB_EXECUTIONS','ERP_USAGE_METRICS','ERP_AUDIT_EVENTS'
     );

    IF l_table_count <> 22 THEN
        raise_application_error(-20901, 'Expected 22 ERP tables, found ' || l_table_count);
    END IF;

    SELECT COUNT(*) INTO l_invalid_count
      FROM user_objects
     WHERE object_name LIKE 'ERP\_%' ESCAPE '\'
       AND status = 'INVALID';

    IF l_invalid_count > 0 THEN
        FOR r IN (
            SELECT object_type, object_name
              FROM user_objects
             WHERE object_name LIKE 'ERP\_%' ESCAPE '\'
               AND status = 'INVALID'
             ORDER BY object_type, object_name
        ) LOOP
            DBMS_OUTPUT.PUT_LINE('INVALID: ' || r.object_type || ' ' || r.object_name);
        END LOOP;
        raise_application_error(-20902, 'ERP schema contains invalid objects');
    END IF;

    DBMS_OUTPUT.PUT_LINE('Validated 22 ERP tables; no invalid ERP_ objects found.');
END;
/
