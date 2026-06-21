-- Metadata maintenance triggers.

CREATE OR REPLACE TRIGGER erp_customers_biu
BEFORE INSERT OR UPDATE ON erp_customers FOR EACH ROW
BEGIN
  IF INSERTING THEN
    :NEW.created_at := COALESCE(:NEW.created_at, SYSTIMESTAMP);
    :NEW.created_by := COALESCE(:NEW.created_by, SYS_CONTEXT('USERENV','SESSION_USER'));
    :NEW.row_version := COALESCE(:NEW.row_version, 1);
  ELSE
    :NEW.row_version := :OLD.row_version + 1;
  END IF;
  :NEW.updated_at := SYSTIMESTAMP;
  :NEW.updated_by := COALESCE(SYS_CONTEXT('USERENV','CLIENT_IDENTIFIER'), SYS_CONTEXT('USERENV','SESSION_USER'));
END;
/

CREATE OR REPLACE TRIGGER erp_customer_contacts_biu
BEFORE INSERT OR UPDATE ON erp_customer_contacts FOR EACH ROW
BEGIN
  IF INSERTING THEN :NEW.created_at := COALESCE(:NEW.created_at,SYSTIMESTAMP); :NEW.created_by := COALESCE(:NEW.created_by,SYS_CONTEXT('USERENV','SESSION_USER')); :NEW.row_version := COALESCE(:NEW.row_version,1);
  ELSE :NEW.row_version := :OLD.row_version + 1; END IF;
  :NEW.updated_at := SYSTIMESTAMP; :NEW.updated_by := COALESCE(SYS_CONTEXT('USERENV','CLIENT_IDENTIFIER'),SYS_CONTEXT('USERENV','SESSION_USER'));
END;
/

CREATE OR REPLACE TRIGGER erp_subscription_plans_biu
BEFORE INSERT OR UPDATE ON erp_subscription_plans FOR EACH ROW
BEGIN
  IF INSERTING THEN :NEW.created_at := COALESCE(:NEW.created_at,SYSTIMESTAMP); :NEW.created_by := COALESCE(:NEW.created_by,SYS_CONTEXT('USERENV','SESSION_USER')); :NEW.row_version := COALESCE(:NEW.row_version,1);
  ELSE :NEW.row_version := :OLD.row_version + 1; END IF;
  :NEW.updated_at := SYSTIMESTAMP; :NEW.updated_by := COALESCE(SYS_CONTEXT('USERENV','CLIENT_IDENTIFIER'),SYS_CONTEXT('USERENV','SESSION_USER'));
END;
/

CREATE OR REPLACE TRIGGER erp_modules_biu
BEFORE INSERT OR UPDATE ON erp_modules FOR EACH ROW
BEGIN
  IF INSERTING THEN :NEW.created_at := COALESCE(:NEW.created_at,SYSTIMESTAMP); :NEW.created_by := COALESCE(:NEW.created_by,SYS_CONTEXT('USERENV','SESSION_USER')); :NEW.row_version := COALESCE(:NEW.row_version,1);
  ELSE :NEW.row_version := :OLD.row_version + 1; END IF;
  :NEW.updated_at := SYSTIMESTAMP; :NEW.updated_by := COALESCE(SYS_CONTEXT('USERENV','CLIENT_IDENTIFIER'),SYS_CONTEXT('USERENV','SESSION_USER'));
END;
/

CREATE OR REPLACE TRIGGER erp_contracts_biu
BEFORE INSERT OR UPDATE ON erp_contracts FOR EACH ROW
BEGIN
  IF INSERTING THEN :NEW.created_at := COALESCE(:NEW.created_at,SYSTIMESTAMP); :NEW.created_by := COALESCE(:NEW.created_by,SYS_CONTEXT('USERENV','SESSION_USER')); :NEW.row_version := COALESCE(:NEW.row_version,1);
  ELSE :NEW.row_version := :OLD.row_version + 1; END IF;
  :NEW.updated_at := SYSTIMESTAMP; :NEW.updated_by := COALESCE(SYS_CONTEXT('USERENV','CLIENT_IDENTIFIER'),SYS_CONTEXT('USERENV','SESSION_USER'));
END;
/

CREATE OR REPLACE TRIGGER erp_subscriptions_biu
BEFORE INSERT OR UPDATE ON erp_subscriptions FOR EACH ROW
BEGIN
  IF INSERTING THEN :NEW.created_at := COALESCE(:NEW.created_at,SYSTIMESTAMP); :NEW.created_by := COALESCE(:NEW.created_by,SYS_CONTEXT('USERENV','SESSION_USER')); :NEW.row_version := COALESCE(:NEW.row_version,1);
  ELSE :NEW.row_version := :OLD.row_version + 1; END IF;
  :NEW.updated_at := SYSTIMESTAMP; :NEW.updated_by := COALESCE(SYS_CONTEXT('USERENV','CLIENT_IDENTIFIER'),SYS_CONTEXT('USERENV','SESSION_USER'));
END;
/

CREATE OR REPLACE TRIGGER erp_tenants_biu
BEFORE INSERT OR UPDATE ON erp_tenants FOR EACH ROW
BEGIN
  IF INSERTING THEN :NEW.created_at := COALESCE(:NEW.created_at,SYSTIMESTAMP); :NEW.created_by := COALESCE(:NEW.created_by,SYS_CONTEXT('USERENV','SESSION_USER')); :NEW.row_version := COALESCE(:NEW.row_version,1);
  ELSE :NEW.row_version := :OLD.row_version + 1; END IF;
  :NEW.updated_at := SYSTIMESTAMP; :NEW.updated_by := COALESCE(SYS_CONTEXT('USERENV','CLIENT_IDENTIFIER'),SYS_CONTEXT('USERENV','SESSION_USER'));
END;
/

CREATE OR REPLACE TRIGGER erp_entitlements_biu
BEFORE INSERT OR UPDATE ON erp_entitlements FOR EACH ROW
BEGIN
  IF INSERTING THEN :NEW.created_at := COALESCE(:NEW.created_at,SYSTIMESTAMP); :NEW.created_by := COALESCE(:NEW.created_by,SYS_CONTEXT('USERENV','SESSION_USER')); :NEW.row_version := COALESCE(:NEW.row_version,1);
  ELSE :NEW.row_version := :OLD.row_version + 1; END IF;
  :NEW.updated_at := SYSTIMESTAMP; :NEW.updated_by := COALESCE(SYS_CONTEXT('USERENV','CLIENT_IDENTIFIER'),SYS_CONTEXT('USERENV','SESSION_USER'));
END;
/

CREATE OR REPLACE TRIGGER erp_feature_flags_biu
BEFORE INSERT OR UPDATE ON erp_feature_flags FOR EACH ROW
BEGIN
  IF INSERTING THEN :NEW.created_at := COALESCE(:NEW.created_at,SYSTIMESTAMP); :NEW.created_by := COALESCE(:NEW.created_by,SYS_CONTEXT('USERENV','SESSION_USER')); :NEW.row_version := COALESCE(:NEW.row_version,1);
  ELSE :NEW.row_version := :OLD.row_version + 1; END IF;
  :NEW.updated_at := SYSTIMESTAMP; :NEW.updated_by := COALESCE(SYS_CONTEXT('USERENV','CLIENT_IDENTIFIER'),SYS_CONTEXT('USERENV','SESSION_USER'));
END;
/

CREATE OR REPLACE TRIGGER erp_invoices_biu
BEFORE INSERT OR UPDATE ON erp_subscription_invoices FOR EACH ROW
BEGIN
  IF INSERTING THEN :NEW.created_at := COALESCE(:NEW.created_at,SYSTIMESTAMP); :NEW.created_by := COALESCE(:NEW.created_by,SYS_CONTEXT('USERENV','SESSION_USER')); :NEW.row_version := COALESCE(:NEW.row_version,1);
  ELSE :NEW.row_version := :OLD.row_version + 1; END IF;
  :NEW.updated_at := SYSTIMESTAMP; :NEW.updated_by := COALESCE(SYS_CONTEXT('USERENV','CLIENT_IDENTIFIER'),SYS_CONTEXT('USERENV','SESSION_USER'));
END;
/

CREATE OR REPLACE TRIGGER erp_provisioning_tasks_biu
BEFORE INSERT OR UPDATE ON erp_provisioning_tasks FOR EACH ROW
BEGIN
  IF INSERTING THEN :NEW.created_at := COALESCE(:NEW.created_at,SYSTIMESTAMP); :NEW.created_by := COALESCE(:NEW.created_by,SYS_CONTEXT('USERENV','SESSION_USER')); :NEW.row_version := COALESCE(:NEW.row_version,1);
  ELSE :NEW.row_version := :OLD.row_version + 1; END IF;
  :NEW.updated_at := SYSTIMESTAMP; :NEW.updated_by := COALESCE(SYS_CONTEXT('USERENV','CLIENT_IDENTIFIER'),SYS_CONTEXT('USERENV','SESSION_USER'));
END;
/

CREATE OR REPLACE TRIGGER erp_readiness_checks_biu
BEFORE INSERT OR UPDATE ON erp_readiness_checks FOR EACH ROW
BEGIN
  IF INSERTING THEN :NEW.created_at := COALESCE(:NEW.created_at,SYSTIMESTAMP); :NEW.created_by := COALESCE(:NEW.created_by,SYS_CONTEXT('USERENV','SESSION_USER')); :NEW.row_version := COALESCE(:NEW.row_version,1);
  ELSE :NEW.row_version := :OLD.row_version + 1; END IF;
  :NEW.updated_at := SYSTIMESTAMP; :NEW.updated_by := COALESCE(SYS_CONTEXT('USERENV','CLIENT_IDENTIFIER'),SYS_CONTEXT('USERENV','SESSION_USER'));
END;
/

CREATE OR REPLACE TRIGGER erp_support_cases_biu
BEFORE INSERT OR UPDATE ON erp_support_cases FOR EACH ROW
BEGIN
  IF INSERTING THEN :NEW.created_at := COALESCE(:NEW.created_at,SYSTIMESTAMP); :NEW.created_by := COALESCE(:NEW.created_by,SYS_CONTEXT('USERENV','SESSION_USER')); :NEW.row_version := COALESCE(:NEW.row_version,1);
  ELSE :NEW.row_version := :OLD.row_version + 1; END IF;
  :NEW.updated_at := SYSTIMESTAMP; :NEW.updated_by := COALESCE(SYS_CONTEXT('USERENV','CLIENT_IDENTIFIER'),SYS_CONTEXT('USERENV','SESSION_USER'));
END;
/

CREATE OR REPLACE TRIGGER erp_scheduled_jobs_biu
BEFORE INSERT OR UPDATE ON erp_scheduled_jobs FOR EACH ROW
BEGIN
  IF INSERTING THEN :NEW.created_at := COALESCE(:NEW.created_at,SYSTIMESTAMP); :NEW.created_by := COALESCE(:NEW.created_by,SYS_CONTEXT('USERENV','SESSION_USER')); :NEW.row_version := COALESCE(:NEW.row_version,1);
  ELSE :NEW.row_version := :OLD.row_version + 1; END IF;
  :NEW.updated_at := SYSTIMESTAMP; :NEW.updated_by := COALESCE(SYS_CONTEXT('USERENV','CLIENT_IDENTIFIER'),SYS_CONTEXT('USERENV','SESSION_USER'));
END;
/

-- Business history is lifecycle-managed, never physically deleted.
CREATE OR REPLACE TRIGGER erp_customers_bd BEFORE DELETE ON erp_customers
BEGIN raise_application_error(-20101,'ERP customers cannot be deleted; close the customer instead'); END;
/
CREATE OR REPLACE TRIGGER erp_contracts_bd BEFORE DELETE ON erp_contracts
BEGIN raise_application_error(-20102,'ERP contracts cannot be deleted; cancel or terminate instead'); END;
/
CREATE OR REPLACE TRIGGER erp_subscriptions_bd BEFORE DELETE ON erp_subscriptions
BEGIN raise_application_error(-20103,'ERP subscriptions cannot be deleted; cancel or terminate instead'); END;
/
CREATE OR REPLACE TRIGGER erp_tenants_bd BEFORE DELETE ON erp_tenants
BEGIN raise_application_error(-20104,'ERP tenants cannot be deleted; terminate service instead'); END;
/
CREATE OR REPLACE TRIGGER erp_payments_bd BEFORE DELETE ON erp_payments
BEGIN raise_application_error(-20105,'ERP payments cannot be deleted; record a controlled refund instead'); END;
/
CREATE OR REPLACE TRIGGER erp_handover_records_bud BEFORE UPDATE OR DELETE ON erp_handover_records
BEGIN raise_application_error(-20106,'ERP handover records are immutable'); END;
/
CREATE OR REPLACE TRIGGER erp_audit_events_bud BEFORE UPDATE OR DELETE ON erp_audit_events
BEGIN raise_application_error(-20107,'ERP audit events are immutable'); END;
/
