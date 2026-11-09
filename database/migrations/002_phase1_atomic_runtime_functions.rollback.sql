-- Rollback for 002_phase1_atomic_runtime_functions
-- Status: DESIGN DRAFT ONLY. Apply only in the same isolated synthetic DB after explicit approval.
-- Stop all n8n callers first. This drops only functions introduced by migration 002.
-- It does not drop schema objects, roles, credentials or data. It removes the migration ledger row.

BEGIN;
SET LOCAL ROLE crm_owner;

DROP FUNCTION IF EXISTS crm_runtime.record_delivery_receipt(text,text,text,text,text,text,text,timestamptz,text,jsonb);
DROP FUNCTION IF EXISTS crm_runtime.mark_stale_outbound_attempts_unknown(text,text,text,timestamptz,integer);
DROP FUNCTION IF EXISTS crm_runtime.record_provider_outcome(text,text,text,uuid,text,text,timestamptz,text);
DROP FUNCTION IF EXISTS crm_runtime.claim_outbound_intent(text,text,text,text);
DROP FUNCTION IF EXISTS crm_runtime.create_outbound_intent(uuid,text);
DROP FUNCTION IF EXISTS crm_runtime.commit_customer_state_delta(uuid,uuid,text,bigint,bigint,jsonb,jsonb,jsonb,jsonb);
DROP FUNCTION IF EXISTS crm_runtime.read_response_result_for_active_batch(text,text,text,text,uuid,text,bigint);
DROP FUNCTION IF EXISTS crm_runtime.read_customer_state_for_inbound(uuid,uuid,text,bigint);
DROP FUNCTION IF EXISTS crm_runtime.read_claimed_batch_messages(text,text,text,text,uuid,text,bigint);
DROP FUNCTION IF EXISTS crm_runtime.retry_conversation_batch(text,text,text,text,uuid,text,bigint,timestamptz,text);
DROP FUNCTION IF EXISTS crm_runtime.complete_conversation_batch(text,text,text,text,uuid,text,bigint);
DROP FUNCTION IF EXISTS crm_runtime.heartbeat_conversation_lease(text,text,text,text,uuid,text,bigint,integer);
DROP FUNCTION IF EXISTS crm_runtime.commit_response_result(text,text,text,text,uuid,text,bigint,text,text,jsonb,jsonb);
DROP FUNCTION IF EXISTS crm_runtime.resolve_inbound_identity(uuid);
DROP FUNCTION IF EXISTS crm_runtime.claim_due_conversation_batch(text,integer,integer);
DROP FUNCTION IF EXISTS crm_runtime.accept_inbound_message(text,text,text,text,text,text,text,text,timestamptz,text,text,text,jsonb,text);

DELETE FROM crm_control.schema_migrations
WHERE migration_id = '002_phase1_atomic_runtime_functions';

COMMIT;
