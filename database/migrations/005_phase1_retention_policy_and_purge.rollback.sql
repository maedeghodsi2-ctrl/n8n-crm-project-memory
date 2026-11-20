-- Guarded rollback for M005; disposable PostgreSQL 17.11 only.
-- Refuses rollback if any Business identity, retained row, hold or non-bootstrap governance evidence remains.
BEGIN;
SET LOCAL ROLE crm_owner;

DO $guard$
BEGIN
 IF EXISTS(SELECT 1 FROM crm_control.business_registry) THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='M005 rollback refused: Business Registry is not empty';
 END IF;
 IF (SELECT count(*) FROM crm_control.retention_governance_audit)<>1
 OR NOT EXISTS(SELECT 1 FROM crm_control.retention_governance_audit WHERE event_type='platform_retention_policy_bootstrapped') THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='M005 rollback refused: Platform governance audit contains non-bootstrap evidence';
 END IF;
 IF EXISTS(SELECT 1 FROM crm_control.retention_holds)
 OR EXISTS(SELECT 1 FROM crm_control.platform_retention_holds)
 OR EXISTS(SELECT 1 FROM crm_control.business_lifecycle_events)
 OR EXISTS(SELECT 1 FROM crm_control.retention_purge_operations) THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='M005 rollback refused: holds, lifecycle or purge evidence remains';
 END IF;
END;
$guard$;

DROP TRIGGER IF EXISTS business_registry_retention_bootstrap ON crm_control.business_registry;
DROP TRIGGER IF EXISTS inbound_messages_retention_children ON crm_runtime.inbound_messages;
DROP TRIGGER IF EXISTS provider_update_journal_retention_children ON crm_runtime.provider_update_journal;
DROP TRIGGER IF EXISTS response_results_retention_children ON crm_runtime.response_results;
DROP TRIGGER IF EXISTS outbound_outbox_retention_children ON crm_runtime.outbound_outbox;
DROP TRIGGER IF EXISTS outbound_receipts_retention_children ON crm_runtime.outbound_delivery_receipts;
DROP TRIGGER IF EXISTS customer_state_events_retention_children ON crm_runtime.customer_state_events;

DROP TRIGGER IF EXISTS inbound_messages_retention_assignment ON crm_runtime.inbound_messages;
DROP TRIGGER IF EXISTS inbound_conflicts_retention_assignment ON crm_runtime.inbound_conflicts;
DROP TRIGGER IF EXISTS provider_update_journal_retention_assignment ON crm_runtime.provider_update_journal;
DROP TRIGGER IF EXISTS provider_update_conflicts_retention_assignment ON crm_runtime.provider_update_conflicts;
DROP TRIGGER IF EXISTS response_results_retention_assignment ON crm_runtime.response_results;
DROP TRIGGER IF EXISTS response_result_conflicts_retention_assignment ON crm_runtime.response_result_conflicts;
DROP TRIGGER IF EXISTS outbound_outbox_retention_assignment ON crm_runtime.outbound_outbox;
DROP TRIGGER IF EXISTS outbound_intent_conflicts_retention_assignment ON crm_runtime.outbound_intent_conflicts;
DROP TRIGGER IF EXISTS outbound_delivery_receipts_retention_assignment ON crm_runtime.outbound_delivery_receipts;
DROP TRIGGER IF EXISTS outbound_receipt_conflicts_retention_assignment ON crm_runtime.outbound_receipt_conflicts;
DROP TRIGGER IF EXISTS customer_state_events_retention_assignment ON crm_runtime.customer_state_events;
DROP TRIGGER IF EXISTS customer_state_event_conflicts_retention_assignment ON crm_runtime.customer_state_event_conflicts;
DROP TRIGGER IF EXISTS identity_operations_retention_assignment ON crm_identity.identity_operations;
DROP TRIGGER IF EXISTS provider_update_operations_retention_assignment ON crm_runtime.provider_update_operations;
DROP TRIGGER IF EXISTS coordinator_events_retention_assignment ON crm_runtime.coordinator_events;
DROP TRIGGER IF EXISTS business_lifecycle_events_retention_assignment ON crm_control.business_lifecycle_events;
DROP TRIGGER IF EXISTS retention_purge_operations_retention_assignment ON crm_control.retention_purge_operations;

DROP FUNCTION IF EXISTS crm_control.purge_platform_retention(integer);
DROP FUNCTION IF EXISTS crm_control.purge_business_retention(text,text,integer);
DROP FUNCTION IF EXISTS crm_control.release_platform_retention_hold(uuid,text,text);
DROP FUNCTION IF EXISTS crm_control.place_platform_retention_hold(text,text);
DROP FUNCTION IF EXISTS crm_control.release_business_retention_hold(uuid,text,text);
DROP FUNCTION IF EXISTS crm_control.place_business_retention_hold(text,text,text,text);
DROP FUNCTION IF EXISTS crm_control.transition_business_lifecycle(text,text,bigint,text,text,text);
DROP FUNCTION IF EXISTS crm_control.register_business(text,text);
DROP FUNCTION IF EXISTS crm_control.assert_platform_capability(text);
DROP FUNCTION IF EXISTS crm_control.bootstrap_business_retention();
DROP FUNCTION IF EXISTS crm_control.propagate_retention_terminal_to_children();
DROP FUNCTION IF EXISTS crm_control.assign_business_retention_policy();

-- Remove policy and tenant-scope constraints before dropping their backing columns.
ALTER TABLE crm_runtime.inbound_messages DROP CONSTRAINT inbound_messages_retention_fk;
ALTER TABLE crm_runtime.inbound_conflicts
 DROP CONSTRAINT inbound_conflicts_retention_fk, DROP CONSTRAINT inbound_conflicts_business_fk, DROP CONSTRAINT inbound_conflicts_parent_scope_fk;
ALTER TABLE crm_runtime.provider_update_journal DROP CONSTRAINT provider_update_journal_retention_fk;
ALTER TABLE crm_runtime.provider_update_conflicts
 DROP CONSTRAINT provider_update_conflicts_retention_fk, DROP CONSTRAINT provider_update_conflicts_business_fk, DROP CONSTRAINT provider_update_conflicts_parent_scope_fk;
ALTER TABLE crm_runtime.response_results DROP CONSTRAINT response_results_retention_fk;
ALTER TABLE crm_runtime.response_result_conflicts
 DROP CONSTRAINT response_result_conflicts_retention_fk, DROP CONSTRAINT response_result_conflicts_business_fk, DROP CONSTRAINT response_result_conflicts_parent_scope_fk;
ALTER TABLE crm_runtime.outbound_outbox DROP CONSTRAINT outbound_outbox_retention_fk;
ALTER TABLE crm_runtime.outbound_intent_conflicts
 DROP CONSTRAINT outbound_intent_conflicts_retention_fk, DROP CONSTRAINT outbound_intent_conflicts_business_fk, DROP CONSTRAINT outbound_intent_conflicts_parent_scope_fk;
ALTER TABLE crm_runtime.outbound_delivery_receipts DROP CONSTRAINT outbound_delivery_receipts_retention_fk;
ALTER TABLE crm_runtime.outbound_receipt_conflicts
 DROP CONSTRAINT outbound_receipt_conflicts_retention_fk, DROP CONSTRAINT outbound_receipt_conflicts_business_fk, DROP CONSTRAINT outbound_receipt_conflicts_parent_scope_fk;
ALTER TABLE crm_runtime.customer_state_events DROP CONSTRAINT customer_state_events_retention_fk;
ALTER TABLE crm_runtime.customer_state_event_conflicts
 DROP CONSTRAINT customer_state_event_conflicts_retention_fk, DROP CONSTRAINT customer_state_event_conflicts_business_fk, DROP CONSTRAINT customer_state_event_conflicts_parent_scope_fk;
ALTER TABLE crm_identity.identity_operations DROP CONSTRAINT identity_operations_retention_fk;
ALTER TABLE crm_runtime.provider_update_operations DROP CONSTRAINT provider_update_operations_retention_fk;
ALTER TABLE crm_runtime.coordinator_events DROP CONSTRAINT coordinator_events_retention_fk;

ALTER TABLE crm_runtime.inbound_messages DROP CONSTRAINT inbound_messages_retention_parent_uq;
ALTER TABLE crm_runtime.provider_update_journal DROP CONSTRAINT provider_update_journal_retention_parent_uq;
ALTER TABLE crm_runtime.response_results DROP CONSTRAINT response_results_retention_parent_uq;
ALTER TABLE crm_runtime.outbound_outbox DROP CONSTRAINT outbound_outbox_retention_parent_uq;
ALTER TABLE crm_runtime.outbound_delivery_receipts DROP CONSTRAINT outbound_receipts_retention_parent_uq;
ALTER TABLE crm_runtime.customer_state_events DROP CONSTRAINT customer_state_events_retention_parent_uq;

ALTER TABLE crm_runtime.inbound_messages
 DROP COLUMN retention_policy_id,DROP COLUMN retention_record_class,DROP COLUMN retention_terminal_at,
 DROP COLUMN retention_expires_at,DROP COLUMN retention_redacted_at;
ALTER TABLE crm_runtime.inbound_conflicts
 DROP COLUMN business_id,DROP COLUMN retention_policy_id,DROP COLUMN retention_record_class,
 DROP COLUMN retention_terminal_at,DROP COLUMN retention_expires_at,DROP COLUMN retention_redacted_at;
ALTER TABLE crm_runtime.provider_update_journal
 DROP COLUMN retention_policy_id,DROP COLUMN retention_record_class,DROP COLUMN retention_terminal_at,
 DROP COLUMN retention_expires_at,DROP COLUMN retention_redacted_at;
ALTER TABLE crm_runtime.provider_update_conflicts
 DROP COLUMN business_id,DROP COLUMN retention_policy_id,DROP COLUMN retention_record_class,
 DROP COLUMN retention_terminal_at,DROP COLUMN retention_expires_at,DROP COLUMN retention_redacted_at;
ALTER TABLE crm_runtime.response_results
 DROP COLUMN retention_policy_id,DROP COLUMN retention_record_class,DROP COLUMN retention_terminal_at,
 DROP COLUMN retention_expires_at,DROP COLUMN retention_redacted_at;
ALTER TABLE crm_runtime.response_result_conflicts
 DROP COLUMN business_id,DROP COLUMN retention_policy_id,DROP COLUMN retention_record_class,
 DROP COLUMN retention_terminal_at,DROP COLUMN retention_expires_at,DROP COLUMN retention_redacted_at;
ALTER TABLE crm_runtime.outbound_outbox
 DROP COLUMN retention_policy_id,DROP COLUMN retention_record_class,DROP COLUMN retention_terminal_at,
 DROP COLUMN retention_expires_at,DROP COLUMN retention_redacted_at;
ALTER TABLE crm_runtime.outbound_intent_conflicts
 DROP COLUMN business_id,DROP COLUMN retention_policy_id,DROP COLUMN retention_record_class,
 DROP COLUMN retention_terminal_at,DROP COLUMN retention_expires_at,DROP COLUMN retention_redacted_at;
ALTER TABLE crm_runtime.outbound_delivery_receipts
 DROP COLUMN retention_policy_id,DROP COLUMN retention_record_class,DROP COLUMN retention_terminal_at,
 DROP COLUMN retention_expires_at,DROP COLUMN retention_redacted_at;
ALTER TABLE crm_runtime.outbound_receipt_conflicts
 DROP COLUMN business_id,DROP COLUMN retention_policy_id,DROP COLUMN retention_record_class,
 DROP COLUMN retention_terminal_at,DROP COLUMN retention_expires_at,DROP COLUMN retention_redacted_at;
ALTER TABLE crm_runtime.customer_state_events
 DROP COLUMN retention_policy_id,DROP COLUMN retention_record_class,DROP COLUMN retention_terminal_at,
 DROP COLUMN retention_expires_at,DROP COLUMN retention_redacted_at;
ALTER TABLE crm_runtime.customer_state_event_conflicts
 DROP COLUMN business_id,DROP COLUMN retention_policy_id,DROP COLUMN retention_record_class,
 DROP COLUMN retention_terminal_at,DROP COLUMN retention_expires_at,DROP COLUMN retention_redacted_at;
ALTER TABLE crm_identity.identity_operations
 DROP COLUMN retention_policy_id,DROP COLUMN retention_record_class,DROP COLUMN retention_terminal_at,
 DROP COLUMN retention_expires_at,DROP COLUMN retention_redacted_at;
ALTER TABLE crm_runtime.provider_update_operations
 DROP COLUMN retention_policy_id,DROP COLUMN retention_record_class,DROP COLUMN retention_terminal_at,
 DROP COLUMN retention_expires_at,DROP COLUMN retention_redacted_at;
ALTER TABLE crm_runtime.coordinator_events
 DROP COLUMN retention_policy_id,DROP COLUMN retention_record_class,DROP COLUMN retention_terminal_at,
 DROP COLUMN retention_expires_at,DROP COLUMN retention_redacted_at;

DROP INDEX IF EXISTS crm_control.business_registry_registration_request_uq;
ALTER TABLE crm_control.business_registry
 DROP COLUMN registration_request_key,DROP COLUMN registration_request_fingerprint;

DROP TABLE crm_control.retention_purge_operations;
DROP TABLE crm_control.business_lifecycle_events;
DROP TABLE crm_control.retention_governance_audit;
DROP TABLE crm_control.platform_retention_holds;
DROP TABLE crm_control.retention_holds;
DROP TABLE crm_control.platform_retention_policies;
DROP TABLE crm_control.retention_policies;
DROP TABLE crm_control.retention_record_class_catalog;

DELETE FROM crm_control.schema_migrations WHERE migration_id='005_phase1_retention_policy_and_purge';
COMMIT;
