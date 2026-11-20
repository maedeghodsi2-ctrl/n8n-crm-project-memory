-- Rollback-only M005 matrix: exercise every active Business/Platform purge mapping.
-- Synthetic rows only. Replication role is used briefly to time-travel expiry timestamps
-- after assignment triggers have proved the original terminal clocks; no business data is persisted.
BEGIN;

CREATE TEMP TABLE m005_matrix_context(business_id text NOT NULL);
CREATE TEMP TABLE m005_matrix_results(record_class text PRIMARY KEY,redacted_count integer NOT NULL);
GRANT SELECT,INSERT,UPDATE ON TABLE pg_temp.m005_matrix_context,pg_temp.m005_matrix_results
 TO phase1_platform_admin_test,phase1_retention_worker_test,crm_owner;

SET ROLE phase1_platform_admin_test;
INSERT INTO pg_temp.m005_matrix_context
SELECT payload->>'business_id'
FROM (SELECT crm_control.register_business(
 'm005-purge-matrix-register-001','synthetic:m005-purge-class-matrix') AS payload) s;
RESET ROLE;

DO $context_assert$
BEGIN
 IF (SELECT count(*) FROM pg_temp.m005_matrix_context)<>1
 OR (SELECT business_id FROM pg_temp.m005_matrix_context) IS NULL THEN
  RAISE EXCEPTION 'M005 class matrix Business bootstrap failed';
 END IF;
END;
$context_assert$;

SET ROLE crm_owner;

INSERT INTO crm_control.channel_accounts(
 business_id,channel,channel_account_id,provider_account_id,credential_reference,
 enabled,verification_status,verified_at,debounce_quiet_ms,debounce_max_wait_ms,
 max_processing_attempts,max_lease_reclaims
)
SELECT business_id,'test_channel','m005-matrix-account','synthetic-m005-matrix-provider',
 'synthetic:no-secret',false,'verified',pg_catalog.clock_timestamp(),0,0,3,3
FROM pg_temp.m005_matrix_context;

INSERT INTO crm_runtime.conversation_state(business_id,channel,channel_account_id,conversation_id)
SELECT business_id,'test_channel','m005-matrix-account','m005-matrix-conversation'
FROM pg_temp.m005_matrix_context;

INSERT INTO crm_identity.customer_channel_identities(
 identity_id,business_id,channel,channel_account_id,platform_user_id,customer_id,
 verification_status,verified_at,source_reference
)
SELECT '10000000-0000-4000-8000-000000000001'::uuid,business_id,'test_channel',
 'm005-matrix-account','m005-matrix-user','m005-matrix-customer',
 'verified',pg_catalog.clock_timestamp(),'synthetic:m005:identity'
FROM pg_temp.m005_matrix_context;

-- A completed, verified inbound row anchors the Inbound, Customer State and Provider Update fixtures.
INSERT INTO crm_runtime.inbound_messages(
 inbound_message_id,business_id,channel,channel_account_id,idempotency_key,
 conversation_id,platform_user_id,identity_id,customer_id,identity_status,
 received_sequence,payload_sha256,canonical_payload,processing_status
)
SELECT '20000000-0000-4000-8000-000000000001'::uuid,business_id,'test_channel',
 'm005-matrix-account','m005-matrix-inbound-complete','m005-matrix-conversation',
 'm005-matrix-user','10000000-0000-4000-8000-000000000001'::uuid,
 'm005-matrix-customer','verified',1,repeat('a',64),
 '{"message":"synthetic inbound private payload"}'::jsonb,'completed'
FROM pg_temp.m005_matrix_context;

INSERT INTO crm_runtime.inbound_conflicts(
 inbound_conflict_id,inbound_message_id,conflicting_payload_sha256,conflict_type,
 conflicting_identity,diagnostic
)
VALUES('20000000-0000-4000-8000-000000000002'::uuid,
 '20000000-0000-4000-8000-000000000001'::uuid,repeat('b',64),
 'payload_hash_mismatch','{"platform_user":"private"}'::jsonb,
 '{"diagnostic":"private conflict detail"}'::jsonb);

INSERT INTO crm_runtime.provider_update_journal(
 provider_update_journal_id,business_id,channel,channel_account_id,
 provider_update_id_text,provider_update_id_numeric,event_type,payload_sha256,
 canonical_payload,conversation_id,platform_user_id,provider_message_id,
 inbound_message_id,handling_status,handled_at
)
SELECT '30000000-0000-4000-8000-000000000001'::uuid,business_id,'test_channel',
 'm005-matrix-account','123',123,'message',repeat('c',64),
 '{"provider_update":"private"}'::jsonb,'m005-matrix-conversation','m005-matrix-user',
 'm005-provider-message-123','20000000-0000-4000-8000-000000000001'::uuid,
 'dispatched',pg_catalog.clock_timestamp()-interval '366 days'
FROM pg_temp.m005_matrix_context;

INSERT INTO crm_runtime.provider_update_conflicts(
 provider_update_conflict_id,provider_update_journal_id,conflicting_payload_sha256,
 conflicting_payload,conflicting_metadata
)
VALUES('30000000-0000-4000-8000-000000000002'::uuid,
 '30000000-0000-4000-8000-000000000001'::uuid,repeat('d',64),
 '{"conflicting_provider_payload":"private"}'::jsonb,
 '{"provider_diagnostic":"private"}'::jsonb);

-- Response -> Outbox -> Receipt chain. The accepted outbound terminal clock is backdated
-- in this fixture's input so all downstream content classes are eligible after assignment.
INSERT INTO crm_runtime.response_batches(
 response_batch_id,business_id,channel,channel_account_id,conversation_id,
 first_sequence,last_sequence,batch_status,completed_at
)
SELECT '40000000-0000-4000-8000-000000000001'::uuid,business_id,'test_channel',
 'm005-matrix-account','m005-matrix-conversation',1,1,'completed',
 pg_catalog.clock_timestamp()-interval '366 days'
FROM pg_temp.m005_matrix_context;

INSERT INTO crm_runtime.response_results(
 response_result_id,response_batch_id,business_id,channel,channel_account_id,
 conversation_id,result_status,response_text,response_payload,guard_decision
)
SELECT '41000000-0000-4000-8000-000000000001'::uuid,
 '40000000-0000-4000-8000-000000000001'::uuid,business_id,'test_channel',
 'm005-matrix-account','m005-matrix-conversation','guard_approved',
 'Synthetic guarded customer response','{"private_response":"sensitive"}'::jsonb,
 '{"private_guard_evidence":"sensitive"}'::jsonb
FROM pg_temp.m005_matrix_context;

INSERT INTO crm_runtime.outbound_outbox(
 outbound_intent_id,business_id,channel,channel_account_id,conversation_id,
 response_result_id,send_idempotency_key,recipient_endpoint_id,message_payload,
 send_status,attempt_count,attempted_at,provider_accepted_at,provider_message_id,updated_at
)
SELECT '50000000-0000-4000-8000-000000000001'::uuid,business_id,'test_channel',
 'm005-matrix-account','m005-matrix-conversation',
 '41000000-0000-4000-8000-000000000001'::uuid,'m005-matrix-send-accepted',
 'private-recipient-endpoint','{"private_outbound":"sensitive"}'::jsonb,
 'accepted',1,pg_catalog.clock_timestamp()-interval '366 days',
 pg_catalog.clock_timestamp()-interval '366 days','m005-provider-message-accepted',
 pg_catalog.clock_timestamp()-interval '366 days'
FROM pg_temp.m005_matrix_context;

-- Parent response terminality is recalculated on its own row after the Outbox insert;
-- subsequent response-conflict assignment inherits the durable parent terminal clock.
UPDATE crm_runtime.response_results
SET response_payload=response_payload
WHERE response_result_id='41000000-0000-4000-8000-000000000001'::uuid;

INSERT INTO crm_runtime.response_result_conflicts(
 response_result_conflict_id,response_result_id,conflicting_result_status,
 conflicting_response_text,conflicting_response_payload,conflicting_guard_decision
)
VALUES('41000000-0000-4000-8000-000000000002'::uuid,
 '41000000-0000-4000-8000-000000000001'::uuid,'review_required',
 'Conflicting private response','{"private":"response-conflict"}'::jsonb,
 '{"private":"guard-conflict"}'::jsonb);

INSERT INTO crm_runtime.outbound_intent_conflicts(
 outbound_intent_conflict_id,outbound_intent_id,conflicting_response_result_id,
 conflicting_send_idempotency_key,conflicting_conversation_id,
 conflicting_recipient_endpoint_id,conflicting_message_payload
)
VALUES('50000000-0000-4000-8000-000000000002'::uuid,
 '50000000-0000-4000-8000-000000000001'::uuid,
 '51000000-0000-4000-8000-000000000001'::uuid,'m005-matrix-send-conflict',
 'm005-matrix-conversation','private-conflicting-recipient',
 '{"private":"outbound-conflict"}'::jsonb);

INSERT INTO crm_runtime.outbound_delivery_receipts(
 receipt_id,business_id,channel,channel_account_id,conversation_id,
 provider_event_key,provider_message_id,receipt_type,receipt_sha256,receipt_payload,
 apply_status,outbound_intent_id,applied_at
)
SELECT '60000000-0000-4000-8000-000000000001'::uuid,business_id,'test_channel',
 'm005-matrix-account','m005-matrix-conversation','m005-matrix-receipt-key',
 'm005-provider-message-accepted','delivered',repeat('e',64),
 '{"private_receipt":"sensitive"}'::jsonb,'applied',
 '50000000-0000-4000-8000-000000000001'::uuid,
 pg_catalog.clock_timestamp()-interval '366 days'
FROM pg_temp.m005_matrix_context;

INSERT INTO crm_runtime.outbound_receipt_conflicts(
 outbound_receipt_conflict_id,receipt_id,conflicting_receipt_sha256,
 conflicting_provider_message_id,conflicting_receipt_type,conflicting_receipt_payload
)
VALUES('60000000-0000-4000-8000-000000000002'::uuid,
 '60000000-0000-4000-8000-000000000001'::uuid,repeat('f',64),
 'm005-conflicting-provider-message','read','{"private_receipt_conflict":"sensitive"}'::jsonb);

INSERT INTO crm_runtime.customer_state(business_id,customer_id,state_version,state_document)
SELECT business_id,'m005-matrix-customer',1,'{"vehicle":"synthetic"}'::jsonb
FROM pg_temp.m005_matrix_context;

INSERT INTO crm_runtime.customer_state_events(
 customer_state_event_id,business_id,customer_id,inbound_message_id,
 expected_state_version,committed_state_version,merge_status,extraction_delta,
 field_provenance,warnings,committed_at
)
SELECT '70000000-0000-4000-8000-000000000001'::uuid,business_id,'m005-matrix-customer',
 '20000000-0000-4000-8000-000000000001'::uuid,0,1,'committed',
 '{"vehicle":"private delta"}'::jsonb,'{"vehicle":"private provenance"}'::jsonb,
 '["private warning"]'::jsonb,pg_catalog.clock_timestamp()-interval '366 days'
FROM pg_temp.m005_matrix_context;

INSERT INTO crm_runtime.customer_state_event_conflicts(
 customer_state_event_conflict_id,customer_state_event_id,conflicting_extraction_delta,
 conflicting_field_provenance,conflicting_warnings
)
VALUES('70000000-0000-4000-8000-000000000002'::uuid,
 '70000000-0000-4000-8000-000000000001'::uuid,
 '{"vehicle":"conflicting private delta"}'::jsonb,
 '{"vehicle":"conflicting private provenance"}'::jsonb,
 '["conflicting private warning"]'::jsonb);

INSERT INTO crm_identity.identity_operations(
 business_id,channel,channel_account_id,identity_id,operation_type,actor,reason,
 evidence_reference,approval_reference,idempotency_key,request_payload,result_payload,occurred_at
)
SELECT business_id,'test_channel','m005-matrix-account',
 '10000000-0000-4000-8000-000000000001'::uuid,'verified','synthetic-matrix-actor',
 'preserve this identity audit reason','synthetic:m005:identity-evidence',
 'synthetic:m005:identity-approval','m005-matrix-identity-operation',
 '{"private_identity_request":"sensitive"}'::jsonb,'{"private_identity_result":"sensitive"}'::jsonb,
 pg_catalog.clock_timestamp()-interval '366 days'
FROM pg_temp.m005_matrix_context;

INSERT INTO crm_runtime.provider_update_operations(
 provider_update_operation_id,business_id,channel,channel_account_id,operation_type,
 actor,reason,approval_reference,operation_metadata,occurred_at
)
SELECT '80000000-0000-4000-8000-000000000001'::uuid,business_id,'test_channel',
 'm005-matrix-account','cursor_initialized','synthetic-matrix-actor',
 'preserve this provider operation reason','synthetic:m005:provider-approval',
 '{"private_provider_operation":"sensitive"}'::jsonb,
 pg_catalog.clock_timestamp()-interval '366 days'
FROM pg_temp.m005_matrix_context;

INSERT INTO crm_runtime.coordinator_events(
 coordinator_event_id,business_id,channel,channel_account_id,conversation_id,
 response_batch_id,event_type,event_metadata,occurred_at
)
SELECT '81000000-0000-4000-8000-000000000001'::uuid,business_id,'test_channel',
 'm005-matrix-account','m005-matrix-conversation',
 '40000000-0000-4000-8000-000000000001'::uuid,'m005_matrix_test_event',
 '{"private_coordinator_event":"sensitive"}'::jsonb,
 pg_catalog.clock_timestamp()-interval '366 days'
FROM pg_temp.m005_matrix_context;

INSERT INTO crm_control.business_lifecycle_events(
 event_id,business_id,previous_status,new_status,event_type,idempotency_key,
 request_fingerprint,actor_principal,reason,evidence_reference,occurred_at,event_metadata
)
SELECT '82000000-0000-4000-8000-000000000001'::uuid,business_id,NULL,'REGISTERED',
 'm005_matrix_test_event','m005-matrix-lifecycle-audit','m005-matrix-fingerprint',
 'synthetic-matrix-actor','preserve this lifecycle audit reason',
 'synthetic:m005:lifecycle-evidence',pg_catalog.clock_timestamp()-interval '366 days',
 '{"private_lifecycle_event":"sensitive"}'::jsonb
FROM pg_temp.m005_matrix_context;

INSERT INTO crm_control.retention_purge_operations(
 operation_id,business_id,purged_record_class,records_redacted,actor_principal,
 occurred_at,operation_metadata
)
SELECT '83000000-0000-4000-8000-000000000001'::uuid,business_id,
 'identity_operation_audit',1,'synthetic-matrix-actor',
 pg_catalog.clock_timestamp()-interval '366 days',
 '{"private_purge_diagnostic":"sensitive"}'::jsonb
FROM pg_temp.m005_matrix_context;

-- Unresolved and provider-unknown controls must retain null expiry and their content.
INSERT INTO crm_runtime.inbound_messages(
 inbound_message_id,business_id,channel,channel_account_id,idempotency_key,
 conversation_id,platform_user_id,identity_id,customer_id,identity_status,
 received_sequence,payload_sha256,canonical_payload,processing_status
)
SELECT '90000000-0000-4000-8000-000000000001'::uuid,business_id,'test_channel',
 'm005-matrix-account','m005-matrix-inbound-pending','m005-matrix-conversation',
 'm005-matrix-user','10000000-0000-4000-8000-000000000001'::uuid,
 'm005-matrix-customer','verified',2,repeat('9',64),
 '{"private_pending_inbound":"must remain"}'::jsonb,'queued'
FROM pg_temp.m005_matrix_context;

INSERT INTO crm_runtime.provider_update_journal(
 provider_update_journal_id,business_id,channel,channel_account_id,
 provider_update_id_text,provider_update_id_numeric,event_type,payload_sha256,
 canonical_payload,conversation_id,platform_user_id,handling_status
)
SELECT '91000000-0000-4000-8000-000000000001'::uuid,business_id,'test_channel',
 'm005-matrix-account','124',124,'message',repeat('8',64),
 '{"private_review_update":"must remain"}'::jsonb,'m005-matrix-conversation',
 'm005-matrix-user','review_required'
FROM pg_temp.m005_matrix_context;

INSERT INTO crm_runtime.response_batches(
 response_batch_id,business_id,channel,channel_account_id,conversation_id,
 first_sequence,last_sequence,batch_status
)
SELECT '92000000-0000-4000-8000-000000000001'::uuid,business_id,'test_channel',
 'm005-matrix-account','m005-matrix-conversation',2,2,'pending'
FROM pg_temp.m005_matrix_context;

INSERT INTO crm_runtime.response_results(
 response_result_id,response_batch_id,business_id,channel,channel_account_id,
 conversation_id,result_status,response_text,response_payload,guard_decision
)
SELECT '93000000-0000-4000-8000-000000000001'::uuid,
 '92000000-0000-4000-8000-000000000001'::uuid,business_id,'test_channel',
 'm005-matrix-account','m005-matrix-conversation','guard_approved',
 'Pending provider outcome must remain','{"private_unknown_response":"must remain"}'::jsonb,
 '{"private_unknown_guard":"must remain"}'::jsonb
FROM pg_temp.m005_matrix_context;

INSERT INTO crm_runtime.outbound_outbox(
 outbound_intent_id,business_id,channel,channel_account_id,conversation_id,
 response_result_id,send_idempotency_key,recipient_endpoint_id,message_payload,
 send_status,attempt_count,attempted_at,updated_at
)
SELECT '94000000-0000-4000-8000-000000000001'::uuid,business_id,'test_channel',
 'm005-matrix-account','m005-matrix-conversation',
 '93000000-0000-4000-8000-000000000001'::uuid,'m005-matrix-send-unknown',
 'private-unknown-recipient','{"private_unknown_outbound":"must remain"}'::jsonb,
 'unknown',1,pg_catalog.clock_timestamp(),pg_catalog.clock_timestamp()
FROM pg_temp.m005_matrix_context;

-- A provider receipt awaiting review has no terminal clock and must remain intact.
INSERT INTO crm_runtime.outbound_delivery_receipts(
 receipt_id,business_id,channel,channel_account_id,conversation_id,
 provider_event_key,provider_message_id,receipt_type,receipt_sha256,receipt_payload,
 apply_status
)
SELECT '95000000-0000-4000-8000-000000000001'::uuid,business_id,'test_channel',
 'm005-matrix-account','m005-matrix-conversation','m005-matrix-receipt-pending',
 'm005-provider-message-pending','read',repeat('7',64),
 '{"private_pending_receipt":"must remain"}'::jsonb,'review_required'
FROM pg_temp.m005_matrix_context;

RESET ROLE;

-- Assert all tested rows got assigned terminal clocks before the test-only time travel.
DO $terminal_assert$
BEGIN
 IF (SELECT count(*) FROM crm_runtime.inbound_messages WHERE inbound_message_id='20000000-0000-4000-8000-000000000001' AND retention_terminal_at IS NOT NULL AND retention_expires_at IS NOT NULL)<>1
 OR (SELECT count(*) FROM crm_runtime.inbound_conflicts WHERE inbound_conflict_id='20000000-0000-4000-8000-000000000002' AND retention_terminal_at IS NOT NULL AND retention_expires_at IS NOT NULL)<>1
 OR (SELECT count(*) FROM crm_runtime.provider_update_journal WHERE provider_update_journal_id='30000000-0000-4000-8000-000000000001' AND retention_terminal_at IS NOT NULL AND retention_expires_at IS NOT NULL)<>1
 OR (SELECT count(*) FROM crm_runtime.provider_update_conflicts WHERE provider_update_conflict_id='30000000-0000-4000-8000-000000000002' AND retention_terminal_at IS NOT NULL AND retention_expires_at IS NOT NULL)<>1
 OR (SELECT count(*) FROM crm_runtime.response_results WHERE response_result_id='41000000-0000-4000-8000-000000000001' AND retention_terminal_at IS NOT NULL AND retention_expires_at IS NOT NULL)<>1
 OR (SELECT count(*) FROM crm_runtime.response_result_conflicts WHERE response_result_conflict_id='41000000-0000-4000-8000-000000000002' AND retention_terminal_at IS NOT NULL AND retention_expires_at IS NOT NULL)<>1
 OR (SELECT count(*) FROM crm_runtime.outbound_outbox WHERE outbound_intent_id='50000000-0000-4000-8000-000000000001' AND retention_terminal_at IS NOT NULL AND retention_expires_at IS NOT NULL)<>1
 OR (SELECT count(*) FROM crm_runtime.outbound_intent_conflicts WHERE outbound_intent_conflict_id='50000000-0000-4000-8000-000000000002' AND retention_terminal_at IS NOT NULL AND retention_expires_at IS NOT NULL)<>1
 OR (SELECT count(*) FROM crm_runtime.outbound_delivery_receipts WHERE receipt_id='60000000-0000-4000-8000-000000000001' AND retention_terminal_at IS NOT NULL AND retention_expires_at IS NOT NULL)<>1
 OR (SELECT count(*) FROM crm_runtime.outbound_receipt_conflicts WHERE outbound_receipt_conflict_id='60000000-0000-4000-8000-000000000002' AND retention_terminal_at IS NOT NULL AND retention_expires_at IS NOT NULL)<>1
 OR (SELECT count(*) FROM crm_runtime.customer_state_events WHERE customer_state_event_id='70000000-0000-4000-8000-000000000001' AND retention_terminal_at IS NOT NULL AND retention_expires_at IS NOT NULL)<>1
 OR (SELECT count(*) FROM crm_runtime.customer_state_event_conflicts WHERE customer_state_event_conflict_id='70000000-0000-4000-8000-000000000002' AND retention_terminal_at IS NOT NULL AND retention_expires_at IS NOT NULL)<>1
 OR (SELECT count(*) FROM crm_identity.identity_operations WHERE idempotency_key='m005-matrix-identity-operation' AND retention_terminal_at IS NOT NULL AND retention_expires_at IS NOT NULL)<>1 THEN
  RAISE EXCEPTION 'M005 class matrix: a Business row lacks a terminal retention clock';
 END IF;
END;
$terminal_assert$;

-- Time-travel only the test expiry column after assignment/immutability have been proven.
SET LOCAL session_replication_role = replica;
UPDATE crm_runtime.inbound_messages SET retention_expires_at='2000-01-01 00:00:00+00' WHERE inbound_message_id='20000000-0000-4000-8000-000000000001'::uuid;
UPDATE crm_runtime.inbound_conflicts SET retention_expires_at='2000-01-01 00:00:00+00' WHERE inbound_conflict_id='20000000-0000-4000-8000-000000000002'::uuid;
UPDATE crm_runtime.provider_update_journal SET retention_expires_at='2000-01-01 00:00:00+00' WHERE provider_update_journal_id='30000000-0000-4000-8000-000000000001'::uuid;
UPDATE crm_runtime.provider_update_conflicts SET retention_expires_at='2000-01-01 00:00:00+00' WHERE provider_update_conflict_id='30000000-0000-4000-8000-000000000002'::uuid;
UPDATE crm_runtime.response_results SET retention_expires_at='2000-01-01 00:00:00+00' WHERE response_result_id='41000000-0000-4000-8000-000000000001'::uuid;
UPDATE crm_runtime.response_result_conflicts SET retention_expires_at='2000-01-01 00:00:00+00' WHERE response_result_conflict_id='41000000-0000-4000-8000-000000000002'::uuid;
UPDATE crm_runtime.outbound_outbox SET retention_expires_at='2000-01-01 00:00:00+00' WHERE outbound_intent_id='50000000-0000-4000-8000-000000000001'::uuid;
UPDATE crm_runtime.outbound_intent_conflicts SET retention_expires_at='2000-01-01 00:00:00+00' WHERE outbound_intent_conflict_id='50000000-0000-4000-8000-000000000002'::uuid;
UPDATE crm_runtime.outbound_delivery_receipts SET retention_expires_at='2000-01-01 00:00:00+00' WHERE receipt_id='60000000-0000-4000-8000-000000000001'::uuid;
UPDATE crm_runtime.outbound_receipt_conflicts SET retention_expires_at='2000-01-01 00:00:00+00' WHERE outbound_receipt_conflict_id='60000000-0000-4000-8000-000000000002'::uuid;
UPDATE crm_runtime.customer_state_events SET retention_expires_at='2000-01-01 00:00:00+00' WHERE customer_state_event_id='70000000-0000-4000-8000-000000000001'::uuid;
UPDATE crm_runtime.customer_state_event_conflicts SET retention_expires_at='2000-01-01 00:00:00+00' WHERE customer_state_event_conflict_id='70000000-0000-4000-8000-000000000002'::uuid;
UPDATE crm_identity.identity_operations SET retention_expires_at='2000-01-01 00:00:00+00' WHERE idempotency_key='m005-matrix-identity-operation';
UPDATE crm_runtime.provider_update_operations SET retention_expires_at='2000-01-01 00:00:00+00' WHERE provider_update_operation_id='80000000-0000-4000-8000-000000000001'::uuid;
UPDATE crm_runtime.coordinator_events SET retention_expires_at='2000-01-01 00:00:00+00' WHERE coordinator_event_id='81000000-0000-4000-8000-000000000001'::uuid;
UPDATE crm_control.business_lifecycle_events SET retention_expires_at='2000-01-01 00:00:00+00' WHERE event_id='82000000-0000-4000-8000-000000000001'::uuid;
UPDATE crm_control.retention_purge_operations SET retention_expires_at='2000-01-01 00:00:00+00' WHERE operation_id='83000000-0000-4000-8000-000000000001'::uuid;
SET LOCAL session_replication_role = origin;

-- The two M006 Config classes are added to the same Business-scoped policy bootstrap.
-- These are test-only historical rows; M006's separate smoke tests the real API/guards.
SET LOCAL session_replication_role = replica;
INSERT INTO crm_control.business_config_revisions(
 revision_id,business_id,revision_sequence,config_version,revision_status,schema_version,
 config_snapshot,snapshot_hash,change_reason,created_by,created_at,
 retention_policy_id,retention_record_class,retention_terminal_at,retention_expires_at
)
SELECT '96000000-0000-4000-8000-000000000001'::uuid,business_id,1,'r1','CANCELLED',
 'business-config/v1','{"schema_version":"business-config/v1","private":"snapshot"}'::jsonb,
 repeat('a',64),'synthetic M006 retention matrix','synthetic-m006-actor',
 pg_catalog.clock_timestamp()-interval '400 days',
 (SELECT policy_id FROM crm_control.retention_policies WHERE business_id=c.business_id
   AND record_class='business_config_revision_snapshot' AND policy_status='active'),
 'business_config_revision_snapshot',pg_catalog.clock_timestamp()-interval '400 days',
 pg_catalog.clock_timestamp()-interval '35 days'
FROM pg_temp.m005_matrix_context c;

INSERT INTO crm_control.business_config_revision_audit(
 event_id,business_id,revision_id,event_type,idempotency_key,request_fingerprint,
 actor_principal,reason,event_metadata,occurred_at,retention_policy_id,
 retention_record_class,retention_expires_at
)
SELECT '96000000-0000-4000-8000-000000000002'::uuid,c.business_id,
 '96000000-0000-4000-8000-000000000001'::uuid,'M006_MATRIX_AUDIT',
 'm006-matrix-idempotency',repeat('b',64),'synthetic-m006-actor',
 'preserve Config audit reason','{"private":"Config audit content"}'::jsonb,
 pg_catalog.clock_timestamp()-interval '400 days',
 (SELECT policy_id FROM crm_control.retention_policies WHERE business_id=c.business_id
   AND record_class='business_config_revision_audit' AND policy_status='active'),
 'business_config_revision_audit',pg_catalog.clock_timestamp()-interval '35 days'
FROM pg_temp.m005_matrix_context c;

INSERT INTO crm_control.business_config_activation_evidence(
 evidence_id,business_id,revision_id,config_version,snapshot_hash,source_binding_id,
 source_system_key,source_schema_version,source_field_key,money_unit_profile_hash,
 unit_definition_id,evidence_reference,evidence_reference_sha256,evidence_status,
 verified_by,verified_at,valid_until,retention_policy_id,retention_record_class,
 retention_terminal_at,retention_expires_at
)
SELECT '96000000-0000-4000-8000-000000000003'::uuid,c.business_id,
 '96000000-0000-4000-8000-000000000001'::uuid,'r1',repeat('a',64),
 'aaaaaaaa-0000-4000-8000-000000000009'::uuid,'synthetic_matrix_source',
 'synthetic-schema-v1','sale_price',repeat('c',64),'EUR_CENT_V1',
 'synthetic:private:evidence-reference',crm_control.business_config_text_hash('synthetic:private:evidence-reference'),'VERIFIED',
 'synthetic-m006-verifier',pg_catalog.clock_timestamp()-interval '400 days',
 '2050-01-01 00:00:00+00'::timestamptz,
 (SELECT policy_id FROM crm_control.retention_policies WHERE business_id=c.business_id
   AND record_class='business_config_activation_evidence' AND policy_status='active'),
 'business_config_activation_evidence',
 pg_catalog.clock_timestamp()-interval '400 days',
 pg_catalog.clock_timestamp()-interval '35 days'
FROM pg_temp.m005_matrix_context c;
SET LOCAL session_replication_role = origin;

-- The unresolved/unknown fixtures intentionally retain NULL terminal/expiry values.
DO $unresolved_clock_assert$
BEGIN
 IF (SELECT retention_expires_at FROM crm_runtime.inbound_messages WHERE inbound_message_id='90000000-0000-4000-8000-000000000001'::uuid) IS NOT NULL
 OR (SELECT retention_expires_at FROM crm_runtime.provider_update_journal WHERE provider_update_journal_id='91000000-0000-4000-8000-000000000001'::uuid) IS NOT NULL
 OR (SELECT retention_expires_at FROM crm_runtime.outbound_outbox WHERE outbound_intent_id='94000000-0000-4000-8000-000000000001'::uuid) IS NOT NULL
 OR (SELECT retention_expires_at FROM crm_runtime.response_results WHERE response_result_id='93000000-0000-4000-8000-000000000001'::uuid) IS NOT NULL
 OR (SELECT retention_expires_at FROM crm_runtime.outbound_delivery_receipts WHERE receipt_id='95000000-0000-4000-8000-000000000001'::uuid) IS NOT NULL THEN
  RAISE EXCEPTION 'unresolved/unknown records must not receive an expiry clock';
 END IF;
END;
$unresolved_clock_assert$;

-- Expire one Platform governance record in the same rollback-only fixture.
INSERT INTO crm_control.retention_governance_audit(
 platform_policy_id,affected_business_id,event_type,actor_principal,reason,
 evidence_reference,event_metadata,occurred_at,retention_expires_at
)
SELECT platform_policy_id,NULL,'m005_class_matrix_platform_audit','synthetic-matrix-actor',
 'preserve this Platform audit reason','synthetic:m005:platform-evidence',
 '{"private_platform_audit":"sensitive"}'::jsonb,
 pg_catalog.clock_timestamp()-interval '366 days',
 pg_catalog.clock_timestamp()-interval '1 day'
FROM crm_control.platform_retention_policies
WHERE record_class='retention_governance_audit' AND policy_status='active';

SET ROLE phase1_retention_worker_test;
INSERT INTO pg_temp.m005_matrix_results VALUES
 ('inbound_payload',crm_control.purge_business_retention((SELECT business_id FROM pg_temp.m005_matrix_context),'inbound_payload',25)),
 ('inbound_conflict_detail',crm_control.purge_business_retention((SELECT business_id FROM pg_temp.m005_matrix_context),'inbound_conflict_detail',25)),
 ('provider_update_payload',crm_control.purge_business_retention((SELECT business_id FROM pg_temp.m005_matrix_context),'provider_update_payload',25)),
 ('provider_update_conflict_detail',crm_control.purge_business_retention((SELECT business_id FROM pg_temp.m005_matrix_context),'provider_update_conflict_detail',25)),
 ('response_content',crm_control.purge_business_retention((SELECT business_id FROM pg_temp.m005_matrix_context),'response_content',25)),
 ('response_conflict_detail',crm_control.purge_business_retention((SELECT business_id FROM pg_temp.m005_matrix_context),'response_conflict_detail',25)),
 ('outbound_message_content',crm_control.purge_business_retention((SELECT business_id FROM pg_temp.m005_matrix_context),'outbound_message_content',25)),
 ('outbound_conflict_detail',crm_control.purge_business_retention((SELECT business_id FROM pg_temp.m005_matrix_context),'outbound_conflict_detail',25)),
 ('provider_receipt_detail',crm_control.purge_business_retention((SELECT business_id FROM pg_temp.m005_matrix_context),'provider_receipt_detail',25)),
 ('provider_receipt_conflict_detail',crm_control.purge_business_retention((SELECT business_id FROM pg_temp.m005_matrix_context),'provider_receipt_conflict_detail',25)),
 ('customer_state_delta_detail',crm_control.purge_business_retention((SELECT business_id FROM pg_temp.m005_matrix_context),'customer_state_delta_detail',25)),
 ('customer_state_conflict_detail',crm_control.purge_business_retention((SELECT business_id FROM pg_temp.m005_matrix_context),'customer_state_conflict_detail',25)),
 ('identity_operation_audit',crm_control.purge_business_retention((SELECT business_id FROM pg_temp.m005_matrix_context),'identity_operation_audit',25)),
 ('provider_update_operation_audit',crm_control.purge_business_retention((SELECT business_id FROM pg_temp.m005_matrix_context),'provider_update_operation_audit',25)),
 ('coordinator_event_detail',crm_control.purge_business_retention((SELECT business_id FROM pg_temp.m005_matrix_context),'coordinator_event_detail',25)),
 ('business_lifecycle_audit',crm_control.purge_business_retention((SELECT business_id FROM pg_temp.m005_matrix_context),'business_lifecycle_audit',25)),
 ('purge_operation_audit',crm_control.purge_business_retention((SELECT business_id FROM pg_temp.m005_matrix_context),'purge_operation_audit',25)),
 ('business_config_revision_snapshot',crm_control.purge_business_retention((SELECT business_id FROM pg_temp.m005_matrix_context),'business_config_revision_snapshot',25)),
 ('business_config_revision_audit',crm_control.purge_business_retention((SELECT business_id FROM pg_temp.m005_matrix_context),'business_config_revision_audit',25)),
 ('business_config_activation_evidence',crm_control.purge_business_retention((SELECT business_id FROM pg_temp.m005_matrix_context),'business_config_activation_evidence',25));
INSERT INTO pg_temp.m005_matrix_results
VALUES('retention_governance_audit',crm_control.purge_platform_retention(25));
RESET ROLE;

DO $matrix_assert$
BEGIN
 IF EXISTS(SELECT 1 FROM pg_temp.m005_matrix_results WHERE redacted_count<>1)
 OR (SELECT count(*) FROM pg_temp.m005_matrix_results)<>21 THEN
  RAISE EXCEPTION 'M005 purge class matrix did not redact exactly one row per class: %',
   (SELECT pg_catalog.jsonb_object_agg(record_class,redacted_count) FROM pg_temp.m005_matrix_results);
 END IF;

 IF NOT EXISTS(SELECT 1 FROM crm_runtime.inbound_messages WHERE inbound_message_id='20000000-0000-4000-8000-000000000001'::uuid AND canonical_payload='{}'::jsonb AND payload_reference IS NULL AND processing_status='completed' AND payload_sha256=repeat('a',64) AND retention_redacted_at IS NOT NULL)
 OR NOT EXISTS(SELECT 1 FROM crm_runtime.inbound_conflicts WHERE inbound_conflict_id='20000000-0000-4000-8000-000000000002'::uuid AND conflicting_identity='{}'::jsonb AND diagnostic='{}'::jsonb AND conflicting_payload_sha256=repeat('b',64))
 OR NOT EXISTS(SELECT 1 FROM crm_runtime.provider_update_journal WHERE provider_update_journal_id='30000000-0000-4000-8000-000000000001'::uuid AND canonical_payload='{}'::jsonb AND provider_update_id_text='123' AND provider_update_id_numeric=123 AND provider_message_id='m005-provider-message-123' AND handling_status='dispatched')
 OR NOT EXISTS(SELECT 1 FROM crm_runtime.provider_update_conflicts WHERE provider_update_conflict_id='30000000-0000-4000-8000-000000000002'::uuid AND conflicting_payload='{}'::jsonb AND conflicting_metadata='{}'::jsonb AND conflicting_payload_sha256=repeat('d',64))
 OR NOT EXISTS(SELECT 1 FROM crm_runtime.response_results WHERE response_result_id='41000000-0000-4000-8000-000000000001'::uuid AND response_text='[redacted]' AND response_payload='{}'::jsonb AND guard_decision='{}'::jsonb AND result_status='guard_approved')
 OR NOT EXISTS(SELECT 1 FROM crm_runtime.response_result_conflicts WHERE response_result_conflict_id='41000000-0000-4000-8000-000000000002'::uuid AND conflicting_response_text IS NULL AND conflicting_response_payload='{}'::jsonb AND conflicting_guard_decision='{}'::jsonb)
 OR NOT EXISTS(SELECT 1 FROM crm_runtime.outbound_outbox WHERE outbound_intent_id='50000000-0000-4000-8000-000000000001'::uuid AND message_payload='{}'::jsonb AND recipient_endpoint_id='[redacted]' AND send_status='accepted' AND send_idempotency_key='m005-matrix-send-accepted' AND provider_message_id='m005-provider-message-accepted')
 OR NOT EXISTS(SELECT 1 FROM crm_runtime.outbound_intent_conflicts WHERE outbound_intent_conflict_id='50000000-0000-4000-8000-000000000002'::uuid AND conflicting_message_payload='{}'::jsonb AND conflicting_recipient_endpoint_id='[redacted]' AND conflicting_send_idempotency_key='m005-matrix-send-conflict')
 OR NOT EXISTS(SELECT 1 FROM crm_runtime.outbound_delivery_receipts WHERE receipt_id='60000000-0000-4000-8000-000000000001'::uuid AND receipt_payload='{}'::jsonb AND provider_event_key='m005-matrix-receipt-key' AND provider_message_id='m005-provider-message-accepted' AND receipt_type='delivered' AND apply_status='applied')
 OR NOT EXISTS(SELECT 1 FROM crm_runtime.outbound_receipt_conflicts WHERE outbound_receipt_conflict_id='60000000-0000-4000-8000-000000000002'::uuid AND conflicting_receipt_payload='{}'::jsonb AND conflicting_provider_message_id='[redacted]' AND conflicting_receipt_sha256=repeat('f',64))
 OR NOT EXISTS(SELECT 1 FROM crm_runtime.customer_state_events WHERE customer_state_event_id='70000000-0000-4000-8000-000000000001'::uuid AND extraction_delta='{}'::jsonb AND field_provenance='{}'::jsonb AND warnings='[]'::jsonb AND merge_status='committed' AND committed_state_version=1)
 OR NOT EXISTS(SELECT 1 FROM crm_runtime.customer_state_event_conflicts WHERE customer_state_event_conflict_id='70000000-0000-4000-8000-000000000002'::uuid AND conflicting_extraction_delta='{}'::jsonb AND conflicting_field_provenance='{}'::jsonb AND conflicting_warnings='[]'::jsonb)
 OR NOT EXISTS(SELECT 1 FROM crm_identity.identity_operations WHERE idempotency_key='m005-matrix-identity-operation' AND request_payload='{}'::jsonb AND result_payload='{}'::jsonb AND actor='synthetic-matrix-actor' AND reason='preserve this identity audit reason' AND evidence_reference='synthetic:m005:identity-evidence')
 OR NOT EXISTS(SELECT 1 FROM crm_runtime.provider_update_operations WHERE provider_update_operation_id='80000000-0000-4000-8000-000000000001'::uuid AND operation_metadata='{}'::jsonb AND actor='synthetic-matrix-actor' AND reason='preserve this provider operation reason' AND approval_reference='synthetic:m005:provider-approval')
 OR NOT EXISTS(SELECT 1 FROM crm_runtime.coordinator_events WHERE coordinator_event_id='81000000-0000-4000-8000-000000000001'::uuid AND event_metadata='{}'::jsonb AND event_type='m005_matrix_test_event')
 OR NOT EXISTS(SELECT 1 FROM crm_control.business_lifecycle_events WHERE event_id='82000000-0000-4000-8000-000000000001'::uuid AND event_metadata='{}'::jsonb AND reason='preserve this lifecycle audit reason' AND evidence_reference='synthetic:m005:lifecycle-evidence')
 OR NOT EXISTS(SELECT 1 FROM crm_control.retention_purge_operations WHERE operation_id='83000000-0000-4000-8000-000000000001'::uuid AND operation_metadata='{}'::jsonb AND purged_record_class='identity_operation_audit' AND records_redacted=1 AND actor_principal='synthetic-matrix-actor')
 OR NOT EXISTS(SELECT 1 FROM crm_control.business_config_revisions WHERE revision_id='96000000-0000-4000-8000-000000000001'::uuid AND config_snapshot='{}'::jsonb AND snapshot_hash=repeat('a',64) AND revision_status='CANCELLED' AND retention_redacted_at IS NOT NULL)
 OR NOT EXISTS(SELECT 1 FROM crm_control.business_config_revision_audit WHERE event_id='96000000-0000-4000-8000-000000000002'::uuid AND event_metadata='{}'::jsonb AND reason='preserve Config audit reason' AND idempotency_key='m006-matrix-idempotency' AND retention_redacted_at IS NOT NULL)
 OR NOT EXISTS(SELECT 1 FROM crm_control.business_config_activation_evidence WHERE evidence_id='96000000-0000-4000-8000-000000000003'::uuid AND evidence_reference='[redacted]' AND evidence_reference_sha256=crm_control.business_config_text_hash('synthetic:private:evidence-reference') AND evidence_status='VERIFIED' AND unit_definition_id='EUR_CENT_V1' AND retention_redacted_at IS NOT NULL)
 OR NOT EXISTS(SELECT 1 FROM crm_control.retention_governance_audit WHERE event_type='m005_class_matrix_platform_audit' AND event_metadata='{}'::jsonb AND reason='preserve this Platform audit reason' AND evidence_reference='synthetic:m005:platform-evidence' AND redacted_at IS NOT NULL) THEN
  RAISE EXCEPTION 'M005 class matrix: redaction or metadata preservation failed';
 END IF;

 IF NOT EXISTS(SELECT 1 FROM crm_runtime.inbound_messages WHERE inbound_message_id='90000000-0000-4000-8000-000000000001'::uuid AND canonical_payload<>'{}'::jsonb AND processing_status='queued' AND retention_expires_at IS NULL)
 OR NOT EXISTS(SELECT 1 FROM crm_runtime.provider_update_journal WHERE provider_update_journal_id='91000000-0000-4000-8000-000000000001'::uuid AND canonical_payload<>'{}'::jsonb AND handling_status='review_required' AND retention_expires_at IS NULL)
 OR NOT EXISTS(SELECT 1 FROM crm_runtime.outbound_outbox WHERE outbound_intent_id='94000000-0000-4000-8000-000000000001'::uuid AND message_payload<>'{}'::jsonb AND send_status='unknown' AND retention_expires_at IS NULL)
 OR NOT EXISTS(SELECT 1 FROM crm_runtime.response_results WHERE response_result_id='93000000-0000-4000-8000-000000000001'::uuid AND response_text IS NOT NULL AND retention_expires_at IS NULL)
 OR NOT EXISTS(SELECT 1 FROM crm_runtime.outbound_delivery_receipts WHERE receipt_id='95000000-0000-4000-8000-000000000001'::uuid AND receipt_payload<>'{}'::jsonb AND apply_status='review_required' AND retention_expires_at IS NULL) THEN
  RAISE EXCEPTION 'M005 class matrix: unresolved/review/unknown content was redacted or expired';
 END IF;
END;
$matrix_assert$;

ROLLBACK;
BEGIN READ ONLY;
DO $cleanup_assert$
BEGIN
 IF EXISTS(SELECT 1 FROM crm_control.business_registry WHERE creation_reference='synthetic:m005-purge-class-matrix')
 OR EXISTS(SELECT 1 FROM crm_control.retention_governance_audit WHERE event_type='m005_class_matrix_platform_audit') THEN
  RAISE EXCEPTION 'M005 purge class matrix fixture survived rollback';
 END IF;
END;
$cleanup_assert$;
COMMIT;
