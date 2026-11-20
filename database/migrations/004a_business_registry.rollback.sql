-- Rollback for 004a_business_registry; disposable PostgreSQL sandbox only.
-- Reverse later dependent migrations first. Never CASCADE-drop the registry.
BEGIN;
SET LOCAL ROLE crm_owner;
DO $guard$
DECLARE v_rows bigint;
BEGIN
 IF to_regclass('crm_control.business_registry') IS NULL THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Business Registry absent; inspect migration ledger';
 END IF;
 SELECT count(*) INTO v_rows FROM crm_control.business_registry;
 IF v_rows>0 THEN
  RAISE EXCEPTION USING ERRCODE='55000',
   MESSAGE='rollback blocked: registered Business_ID rows must be reconciled first',
   DETAIL=pg_catalog.jsonb_build_object('business_registry_rows',v_rows)::text;
 END IF;
END;
$guard$;
DROP TRIGGER IF EXISTS business_registry_channel_fence ON crm_control.business_registry;
DROP TRIGGER IF EXISTS channel_accounts_business_active_enable_guard ON crm_control.channel_accounts;
DROP TRIGGER IF EXISTS business_registry_identity_immutable ON crm_control.business_registry;
DROP FUNCTION IF EXISTS crm_control.enforce_business_channel_fence();
DROP FUNCTION IF EXISTS crm_control.enforce_active_business_for_channel_account();
DROP FUNCTION IF EXISTS crm_control.reject_business_registry_identity_mutation();
ALTER TABLE crm_identity.identity_operations
 DROP CONSTRAINT IF EXISTS identity_operations_identity_scope_fk,
 DROP CONSTRAINT IF EXISTS identity_operations_business_registry_fk;
ALTER TABLE crm_runtime.customer_state DROP CONSTRAINT IF EXISTS customer_state_business_registry_fk;
ALTER TABLE crm_control.channel_accounts DROP CONSTRAINT IF EXISTS channel_accounts_business_registry_fk;
ALTER TABLE crm_identity.customer_channel_identities DROP CONSTRAINT IF EXISTS customer_channel_identities_identity_scope_uq;
DROP VIEW IF EXISTS crm_control.business_registry_fk_preflight;
DROP TABLE crm_control.business_registry;
DELETE FROM crm_control.schema_migrations WHERE migration_id='004a_business_registry';
COMMIT;
