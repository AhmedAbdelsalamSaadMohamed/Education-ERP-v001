-- Idempotent stable reference data only. No customers, prices, or demo transactions.

MERGE INTO erp_modules t
USING (
    SELECT 'ERP_MANAGEMENT' code, 'ERP Management' name, 1 ord, 'N' visible FROM dual UNION ALL
    SELECT 'IDENTITY_ACCESS', 'Identity and Access', 2, 'Y' FROM dual UNION ALL
    SELECT 'ORGANIZATION_MANAGEMENT', 'Organization Management', 3, 'Y' FROM dual UNION ALL
    SELECT 'FOUNDATION_MASTER_DATA', 'Foundation and Master Data', 4, 'Y' FROM dual UNION ALL
    SELECT 'ADMISSIONS', 'Admissions', 5, 'Y' FROM dual UNION ALL
    SELECT 'STUDENT_INFORMATION', 'Student Information', 6, 'Y' FROM dual UNION ALL
    SELECT 'ACADEMICS', 'Academics', 7, 'Y' FROM dual UNION ALL
    SELECT 'ATTENDANCE', 'Attendance', 8, 'Y' FROM dual UNION ALL
    SELECT 'EXAMINATIONS', 'Examinations', 9, 'Y' FROM dual UNION ALL
    SELECT 'STUDENT_FINANCE', 'Student Finance', 10, 'Y' FROM dual UNION ALL
    SELECT 'COMMUNICATION', 'Communication', 11, 'Y' FROM dual
) s
ON (t.module_code = s.code)
WHEN MATCHED THEN UPDATE SET
    t.module_name = s.name,
    t.delivery_order = s.ord,
    t.is_customer_visible = s.visible,
    t.is_active = 'Y'
WHEN NOT MATCHED THEN INSERT
    (module_code, module_name, delivery_order, is_customer_visible, is_active)
VALUES (s.code, s.name, s.ord, s.visible, 'Y');

MERGE INTO erp_readiness_check_types t
USING (
    SELECT 'CONTRACT_APPROVED' code, 'Contract and subscription approved' name, 'COMMERCIAL' category, 10 ord FROM dual UNION ALL
    SELECT 'CONTACTS_CONFIRMED', 'Customer acceptance and escalation contacts confirmed', 'COMMERCIAL', 20 FROM dual UNION ALL
    SELECT 'TENANT_ISOLATION', 'Cross-tenant isolation tests passed', 'SECURITY', 30 FROM dual UNION ALL
    SELECT 'INITIAL_ADMIN', 'Initial School Administrator verified', 'SECURITY', 40 FROM dual UNION ALL
    SELECT 'SECRET_STORAGE', 'No plain-text secrets and references verified', 'SECURITY', 50 FROM dual UNION ALL
    SELECT 'ENTITLEMENTS', 'Contracted module entitlements and limits verified', 'SUBSCRIPTION', 60 FROM dual UNION ALL
    SELECT 'LIFECYCLE_TEST', 'Suspension and reactivation behavior tested', 'SUBSCRIPTION', 70 FROM dual UNION ALL
    SELECT 'TRIAL_MIGRATION', 'Trial data migration reconciled', 'DATA', 80 FROM dual UNION ALL
    SELECT 'FINAL_MIGRATION_PLAN', 'Final migration and rollback plan approved', 'DATA', 90 FROM dual UNION ALL
    SELECT 'CRITICAL_JOURNEYS', 'Critical end-to-end journeys passed', 'FUNCTIONAL', 100 FROM dual UNION ALL
    SELECT 'LOCALIZATION', 'Contracted localization behavior verified', 'FUNCTIONAL', 110 FROM dual UNION ALL
    SELECT 'BACKUP_RESTORE', 'Backup and restore procedure validated', 'OPERATIONS', 120 FROM dual UNION ALL
    SELECT 'MONITORING_SUPPORT', 'Monitoring alerts and support routing verified', 'OPERATIONS', 130 FROM dual UNION ALL
    SELECT 'PERFORMANCE', 'Performance baseline accepted', 'OPERATIONS', 140 FROM dual UNION ALL
    SELECT 'TRAINING_COMPLETE', 'Administrator training completed', 'TRAINING', 150 FROM dual UNION ALL
    SELECT 'CUSTOMER_UAT', 'Customer UAT acceptance signed', 'TRAINING', 160 FROM dual
) s
ON (t.check_code = s.code)
WHEN MATCHED THEN UPDATE SET
    t.check_name = s.name,
    t.category_code = s.category,
    t.display_order = s.ord,
    t.is_mandatory = 'Y',
    t.is_active = 'Y'
WHEN NOT MATCHED THEN INSERT
    (check_code, check_name, category_code, is_mandatory, display_order, is_active)
VALUES (s.code, s.name, s.category, 'Y', s.ord, 'Y');

COMMIT;
