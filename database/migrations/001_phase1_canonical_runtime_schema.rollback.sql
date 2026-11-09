-- Phase 1 PostgreSQL canonical runtime schema rollback
-- Companion to 001_phase1_canonical_runtime_schema.sql
-- Status: DESIGN DRAFT ONLY. Do not run against a database containing retained data.
-- Preconditions before rollback:
--   1) Stop all callers and confirm no workflow references these schemas.
--   2) Export/retain all required synthetic evidence.
--   3) Confirm the target database is the isolated test database.
-- This script drops only the objects introduced by migration 001, in dependency order.
-- It intentionally does NOT DROP SCHEMA ... CASCADE and does not drop roles.

BEGIN;

SET LOCAL ROLE crm_owner;

DROP TABLE IF EXISTS crm_runtime.coordinator_events;
DROP TABLE IF EXISTS crm_runtime.outbound_receipt_conflicts;
DROP TABLE IF EXISTS crm_runtime.outbound_delivery_receipts;
DROP TABLE IF EXISTS crm_runtime.outbound_intent_conflicts;
DROP TABLE IF EXISTS crm_runtime.outbound_outbox;
DROP TABLE IF EXISTS crm_runtime.customer_state_event_conflicts;
DROP TABLE IF EXISTS crm_runtime.customer_state_events;
DROP TABLE IF EXISTS crm_runtime.customer_state;
DROP TABLE IF EXISTS crm_runtime.response_result_conflicts;
DROP TABLE IF EXISTS crm_runtime.response_results;
DROP TABLE IF EXISTS crm_runtime.inbound_conflicts;
DROP TABLE IF EXISTS crm_runtime.inbound_messages;

-- Remove the reverse edge of the intentional conversation/batch FK cycle first.
ALTER TABLE IF EXISTS crm_runtime.conversation_state
    DROP CONSTRAINT IF EXISTS conversation_state_active_batch_fk;

DROP TABLE IF EXISTS crm_runtime.response_batches;
DROP TABLE IF EXISTS crm_runtime.conversation_state;
DROP TABLE IF EXISTS crm_identity.customer_channel_identities;
DROP TABLE IF EXISTS crm_control.channel_accounts;
DROP TABLE IF EXISTS crm_control.schema_migrations;

DROP SCHEMA IF EXISTS crm_runtime;
DROP SCHEMA IF EXISTS crm_identity;
DROP SCHEMA IF EXISTS crm_control;

COMMIT;
