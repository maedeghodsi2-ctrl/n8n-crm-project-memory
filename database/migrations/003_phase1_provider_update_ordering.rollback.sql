-- Rollback for 003_phase1_provider_update_ordering
-- Status: DESIGN DRAFT ONLY. Use only in the same isolated synthetic DB after explicit approval.
-- Stop all ingress and provider-order workers first. No CASCADE is used.
-- Remove the cursor<->batch FK cycle explicitly before dropping the introduced tables.

BEGIN;
SET LOCAL ROLE crm_owner;

DROP FUNCTION IF EXISTS crm_runtime.release_provider_update_dead_letter(text,text,text,uuid,text,text);
DROP FUNCTION IF EXISTS crm_runtime.resolve_provider_update_hold(text,text,text,text,numeric,numeric,text,text);
DROP FUNCTION IF EXISTS crm_runtime.retry_provider_update_batch(text,text,text,uuid,text,bigint,timestamptz,text);
DROP FUNCTION IF EXISTS crm_runtime.complete_provider_update_batch(text,text,text,uuid,text,bigint);
DROP FUNCTION IF EXISTS crm_runtime.finalize_provider_update(text,text,text,uuid,numeric,text,bigint,text,uuid,text);
DROP FUNCTION IF EXISTS crm_runtime.heartbeat_provider_update_batch(text,text,text,uuid,text,bigint,integer);
DROP FUNCTION IF EXISTS crm_runtime.read_claimed_provider_updates(text,text,text,uuid,text,bigint);
DROP FUNCTION IF EXISTS crm_runtime.claim_provider_update_batch(text,text,text,text,integer,integer,integer);
DROP FUNCTION IF EXISTS crm_runtime.record_provider_update(text,text,text,text,text,text,jsonb,text,text,text,timestamptz);
DROP FUNCTION IF EXISTS crm_runtime.initialize_provider_update_cursor(text,text,text,numeric,text);

DROP TABLE IF EXISTS crm_runtime.provider_update_operations;
DROP TABLE IF EXISTS crm_runtime.provider_update_conflicts;
DROP TABLE IF EXISTS crm_runtime.provider_update_journal;

ALTER TABLE crm_runtime.provider_update_cursors
    DROP CONSTRAINT IF EXISTS provider_update_cursors_active_batch_fk;

DROP TABLE IF EXISTS crm_runtime.provider_update_batches;
DROP TABLE IF EXISTS crm_runtime.provider_update_cursors;

DELETE FROM crm_control.schema_migrations
WHERE migration_id = '003_phase1_provider_update_ordering';

COMMIT;
