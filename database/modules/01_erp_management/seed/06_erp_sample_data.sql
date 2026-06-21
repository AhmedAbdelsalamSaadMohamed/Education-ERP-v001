-- DEV/TEST ONLY. Do not run in production. Run once after 00_install.sql.
-- Creates a sample plan and a tenant in PROVISIONING state; no go-live is faked.
SET SERVEROUTPUT ON

DECLARE
    l_plan_id NUMBER;
    l_customer_id NUMBER;
    l_contact_id NUMBER;
    l_contract_id NUMBER;
    l_subscription_id NUMBER;
    l_tenant_id NUMBER;
BEGIN
    INSERT INTO erp_subscription_plans (
        plan_code, plan_name, description, billing_period,
        base_price, currency_code, is_active
    ) VALUES (
        'DEMO_STANDARD', 'Demo Standard', 'Development-only sample plan',
        'ANNUAL', 12000, 'SAR', 'Y'
    ) RETURNING plan_id INTO l_plan_id;

    INSERT INTO erp_plan_modules (plan_id, module_id, default_limit_qty, limit_unit)
    SELECT l_plan_id, module_id,
           CASE WHEN module_code = 'STUDENT_INFORMATION' THEN 1000 END,
           CASE WHEN module_code = 'STUDENT_INFORMATION' THEN 'STUDENTS' END
      FROM erp_modules
     WHERE is_customer_visible = 'Y'
       AND module_code IN (
           'IDENTITY_ACCESS','ORGANIZATION_MANAGEMENT','FOUNDATION_MASTER_DATA',
           'ADMISSIONS','STUDENT_INFORMATION','ACADEMICS','ATTENDANCE','COMMUNICATION'
       );

    erp_management_pkg.create_customer(
        'DEMO_SCHOOL', 'Demo Education Company', 'Demo International School',
        'SA', 'DEMO-TAX-001', l_customer_id);

    erp_management_pkg.add_customer_contact(
        l_customer_id, 'ACCEPTANCE', 'Demo School Owner',
        'owner@example.invalid', '+966500000000', 'Y', l_contact_id);

    erp_management_pkg.create_contract(
        l_customer_id, 'DEMO-CONTRACT-001', TRUNC(SYSDATE),
        ADD_MONTHS(TRUNC(SYSDATE),12)-1, 'SAR', 12000,
        'DEMO-QUOTE-001', l_contract_id);

    erp_management_pkg.sign_contract(l_contract_id);

    erp_management_pkg.create_subscription(
        'DEMO-SUB-001', l_contract_id, l_plan_id, TRUNC(SYSDATE),
        ADD_MONTHS(TRUNC(SYSDATE),12)-1, 12000, 'SAR', 'N', l_subscription_id);

    erp_management_pkg.provision_tenant(
        l_subscription_id, 'DEMO_TENANT', 'TEST', 'demo-environment', l_tenant_id);

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Created demo tenant ID ' || l_tenant_id || ' in PROVISIONING state.');
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Demo data already exists; no changes were committed.');
END;
/
