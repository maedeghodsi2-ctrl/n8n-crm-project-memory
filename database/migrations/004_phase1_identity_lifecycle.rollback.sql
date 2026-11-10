-- Rollback for 004_phase1_identity_lifecycle
-- Status: DESIGN DRAFT ONLY. Use only in the same approved disposable PostgreSQL 17 sandbox.
-- Stop identity-resolution and CRM worker callers first.
-- Inspect/reconcile revoked or superseded rows before rollback; old status checks cannot represent them.

BEGIN;
SET LOCAL ROLE crm_owner;

DROP FUNCTION IF EXISTS crm_runtime.list_identity_review_inbounds(uuid,integer);
DROP FUNCTION IF EXISTS crm_runtime.rebind_customer_identity(uuid,text,text,text,text,text);
DROP FUNCTION IF EXISTS crm_runtime.revoke_customer_identity(uuid,text,text,text,text);
DROP FUNCTION IF EXISTS crm_runtime.reject_customer_identity(uuid,text,text,text,text);
DROP FUNCTION IF EXISTS crm_runtime.verify_customer_identity(uuid,text,text,text,text);
DROP FUNCTION IF EXISTS crm_runtime.provision_customer_identity(text,text,text,text,text,text,text,text,text,text);
DROP FUNCTION IF EXISTS crm_runtime.identity_pending_work_state(uuid);
DROP FUNCTION IF EXISTS crm_runtime.write_identity_operation(text,text,text,uuid,uuid,text,text,text,text,text,text,text,jsonb,jsonb);
DROP FUNCTION IF EXISTS crm_runtime.identity_operation_replay(text,text,jsonb);

DROP INDEX IF EXISTS crm_identity.identity_operations_scope_history;
DROP TABLE IF EXISTS crm_identity.identity_operations;
DROP INDEX IF EXISTS crm_identity.customer_channel_identities_customer_history;
DROP INDEX IF EXISTS crm_identity.customer_channel_identities_one_open_candidate_per_participant;
DROP INDEX IF EXISTS crm_identity.customer_channel_identities_one_verified_per_participant;

ALTER TABLE crm_identity.customer_channel_identities
 DROP CONSTRAINT IF EXISTS customer_channel_identities_lifecycle_check,
 DROP CONSTRAINT IF EXISTS customer_channel_identities_verification_status_check,
 DROP COLUMN IF EXISTS closure_reason,
 DROP COLUMN IF EXISTS closed_at,
 DROP COLUMN IF EXISTS valid_until,
 DROP COLUMN IF EXISTS valid_from;
ALTER TABLE crm_identity.customer_channel_identities
 ADD CONSTRAINT customer_channel_identities_verification_status_check
 CHECK (verification_status IN ('unverified','verified','rejected','review_required'));

DELETE FROM crm_control.schema_migrations WHERE migration_id='004_phase1_identity_lifecycle';
COMMIT;
