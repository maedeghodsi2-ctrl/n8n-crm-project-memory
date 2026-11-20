-- Rollback-only synthetic M005 smoke: policy assignment, lifecycle, hold and redaction.
BEGIN;

CREATE TEMP TABLE m005_results(test_key text PRIMARY KEY,payload jsonb NOT NULL);
CREATE TEMP TABLE m005_context(business_id text NOT NULL,identity_id uuid NOT NULL);
GRANT SELECT,INSERT,UPDATE ON TABLE pg_temp.m005_results,pg_temp.m005_context
 TO phase1_platform_admin_test,phase1_retention_worker_test,crm_owner;

-- Registration is server-issued, exact-replay idempotent and rejects changed-payload replay.
SET ROLE phase1_platform_admin_test;
INSERT INTO pg_temp.m005_results
SELECT 'register_first',crm_control.register_business('m005-register-001','synthetic:m005-business');
INSERT INTO pg_temp.m005_results
SELECT 'register_replay',crm_control.register_business('m005-register-001','synthetic:m005-business');
INSERT INTO pg_temp.m005_results
SELECT 'register_changed',crm_control.register_business('m005-register-001','synthetic:changed-payload');
RESET ROLE;

INSERT INTO pg_temp.m005_context(business_id,identity_id)
SELECT payload->>'business_id',pg_catalog.gen_random_uuid()
FROM pg_temp.m005_results WHERE test_key='register_first';

DO $register_assert$
DECLARE v_id text; v_count bigint;
BEGIN
 SELECT business_id INTO v_id FROM pg_temp.m005_context;
 IF v_id IS NULL OR v_id !~ '^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$' THEN
  RAISE EXCEPTION 'register_business must generate a canonical UUID v4 text Business_ID';
 END IF;
 IF (SELECT payload->>'outcome' FROM pg_temp.m005_results WHERE test_key='register_first')<>'registered'
 OR (SELECT payload->>'outcome' FROM pg_temp.m005_results WHERE test_key='register_replay')<>'duplicate_noop'
 OR (SELECT payload->>'outcome' FROM pg_temp.m005_results WHERE test_key='register_changed')<>'idempotency_conflict' THEN
  RAISE EXCEPTION 'registration idempotency behavior failed: %',(SELECT pg_catalog.jsonb_object_agg(test_key,payload) FROM pg_temp.m005_results);
 END IF;
 SELECT count(*) INTO v_count FROM crm_control.retention_policies WHERE business_id=v_id AND policy_status='active';
 IF v_count<>(SELECT count(*) FROM crm_control.retention_record_class_catalog WHERE record_scope='BUSINESS' AND v1_enabled) THEN
  RAISE EXCEPTION 'business bootstrap did not seed exactly the enabled V1 Business policies';
 END IF;
 IF NOT EXISTS(SELECT 1 FROM crm_control.business_lifecycle_events WHERE business_id=v_id AND new_status='REGISTERED' AND event_type='BUSINESS_REGISTERED') THEN
  RAISE EXCEPTION 'initial Business lifecycle event missing';
 END IF;
 IF NOT EXISTS(SELECT 1 FROM crm_control.retention_governance_audit WHERE affected_business_id=v_id AND event_type='business_retention_policy_set_seeded') THEN
  RAISE EXCEPTION 'Business policy bootstrap is missing Platform governance audit evidence';
 END IF;
END;
$register_assert$;

-- A runtime principal cannot invoke the Control Plane registration API.
SET ROLE crm_runtime;
DO $runtime_denial$
BEGIN
 BEGIN
  PERFORM crm_control.register_business('m005-runtime-denied','synthetic:runtime-must-not-register');
  RAISE EXCEPTION 'crm_runtime must not register a Business';
 EXCEPTION WHEN insufficient_privilege THEN NULL;
 END;
END;
$runtime_denial$;
RESET ROLE;

-- Create a disabled, verified synthetic channel. Lifecycle activation does not auto-enable it.
SET ROLE crm_owner;
INSERT INTO crm_control.channel_accounts(
 business_id,channel,channel_account_id,provider_account_id,credential_reference,
 enabled,verification_status,verified_at,debounce_quiet_ms,debounce_max_wait_ms,
 max_processing_attempts,max_lease_reclaims
)
SELECT business_id,'test_channel','m005-account','synthetic-m005-provider','synthetic:no-secret',
 false,'verified',pg_catalog.clock_timestamp(),0,0,3,3
FROM pg_temp.m005_context;
RESET ROLE;

SET ROLE phase1_platform_admin_test;
INSERT INTO pg_temp.m005_results
SELECT 'activate',crm_control.transition_business_lifecycle(
 business_id,'ACTIVE',1,'m005-lifecycle-active-001','synthetic activation','synthetic:evidence:activate')
FROM pg_temp.m005_context;
RESET ROLE;

SET ROLE crm_owner;
UPDATE crm_control.channel_accounts SET enabled=true,updated_at=pg_catalog.clock_timestamp()
WHERE channel_account_id='m005-account';
RESET ROLE;

SET ROLE phase1_platform_admin_test;
INSERT INTO pg_temp.m005_results
SELECT 'suspend',crm_control.transition_business_lifecycle(
 business_id,'SUSPENDED',2,'m005-lifecycle-suspend-001','synthetic suspension','synthetic:evidence:suspend')
FROM pg_temp.m005_context;
INSERT INTO pg_temp.m005_results
SELECT 'reactivate',crm_control.transition_business_lifecycle(
 business_id,'ACTIVE',3,'m005-lifecycle-reactivate-001','synthetic reactivation','synthetic:evidence:reactivate')
FROM pg_temp.m005_context;
INSERT INTO pg_temp.m005_results
SELECT 'active_replay',crm_control.transition_business_lifecycle(
 business_id,'ACTIVE',3,'m005-lifecycle-reactivate-001','synthetic reactivation','synthetic:evidence:reactivate')
FROM pg_temp.m005_context;
INSERT INTO pg_temp.m005_results
SELECT 'stale_version',crm_control.transition_business_lifecycle(
 business_id,'SUSPENDED',3,'m005-lifecycle-stale-001','stale version request','synthetic:evidence:stale')
FROM pg_temp.m005_context;
INSERT INTO pg_temp.m005_results
SELECT 'invalid_transition',crm_control.transition_business_lifecycle(
 business_id,'REGISTERED',4,'m005-lifecycle-invalid-001','invalid transition request','synthetic:evidence:invalid')
FROM pg_temp.m005_context;
RESET ROLE;

DO $lifecycle_assert$
DECLARE v_id text; v_enabled boolean; v_status text; v_count bigint;
BEGIN
 SELECT business_id INTO v_id FROM pg_temp.m005_context;
 SELECT enabled INTO v_enabled FROM crm_control.channel_accounts WHERE channel_account_id='m005-account';
 SELECT business_status INTO v_status FROM crm_control.business_registry WHERE business_id=v_id;
 IF v_enabled OR v_status<>'ACTIVE' THEN
  RAISE EXCEPTION 'GRACEFUL_DRAIN/reactivation failed: status %, channel enabled %',v_status,v_enabled;
 END IF;
 IF (SELECT payload->>'outcome' FROM pg_temp.m005_results WHERE test_key='activate')<>'transitioned'
 OR (SELECT payload->>'outcome' FROM pg_temp.m005_results WHERE test_key='suspend')<>'transitioned'
 OR (SELECT payload->>'outcome' FROM pg_temp.m005_results WHERE test_key='reactivate')<>'transitioned'
 OR (SELECT payload->>'outcome' FROM pg_temp.m005_results WHERE test_key='active_replay')<>'duplicate_noop'
 OR (SELECT payload->>'outcome' FROM pg_temp.m005_results WHERE test_key='stale_version')<>'version_conflict'
 OR (SELECT payload->>'outcome' FROM pg_temp.m005_results WHERE test_key='invalid_transition')<>'invalid_transition' THEN
  RAISE EXCEPTION 'lifecycle transition/idempotency behavior failed';
 END IF;
 SELECT count(*) INTO v_count FROM crm_control.business_lifecycle_events WHERE business_id=v_id;
 IF v_count<>4 THEN RAISE EXCEPTION 'expected registration + 3 lifecycle events; got %',v_count; END IF;
END;
$lifecycle_assert$;

-- Insert an Identity audit row with caller-supplied wrong policy metadata; DB trigger must override it.
SET ROLE crm_owner;
INSERT INTO crm_identity.customer_channel_identities(
 identity_id,business_id,channel,channel_account_id,platform_user_id,customer_id,
 verification_status,verified_at,source_reference
)
SELECT identity_id,business_id,'test_channel','m005-account','m005-platform-user','m005-customer',
 'verified',pg_catalog.clock_timestamp(),'synthetic:m005-identity'
FROM pg_temp.m005_context;
INSERT INTO crm_identity.identity_operations(
 business_id,channel,channel_account_id,identity_id,operation_type,actor,reason,
 evidence_reference,approval_reference,idempotency_key,request_payload,result_payload,
 retention_policy_id,retention_record_class,occurred_at
)
SELECT business_id,'test_channel','m005-account',identity_id,'provisioned','synthetic-actor',
 'synthetic identity operation','synthetic:evidence:identity','synthetic:approval:identity',
 'm005-identity-op-001','{"private":"synthetic"}'::jsonb,'{"result":"synthetic"}'::jsonb,
 pg_catalog.gen_random_uuid(),'outbound_message_content',pg_catalog.clock_timestamp()-interval '366 days'
FROM pg_temp.m005_context;
-- Attempts to push the expiry into the future are ignored by the assignment trigger.
UPDATE crm_identity.identity_operations
SET retention_terminal_at=pg_catalog.clock_timestamp()+interval '10 years',
    retention_expires_at=pg_catalog.clock_timestamp()+interval '10 years'
WHERE idempotency_key='m005-identity-op-001';
RESET ROLE;

DO $assignment_assert$
DECLARE v_id text;
BEGIN
 SELECT business_id INTO v_id FROM pg_temp.m005_context;
 IF NOT EXISTS(
  SELECT 1 FROM crm_identity.identity_operations io
  JOIN crm_control.retention_policies p
   ON p.policy_id=io.retention_policy_id AND p.business_id=io.business_id AND p.record_class=io.retention_record_class
  WHERE io.idempotency_key='m005-identity-op-001'
    AND io.business_id=v_id AND io.retention_record_class='identity_operation_audit'
    AND io.retention_terminal_at<=pg_catalog.clock_timestamp()-interval '365 days'
    AND io.retention_expires_at<pg_catalog.clock_timestamp()
    AND io.retention_redacted_at IS NULL
 ) THEN
  RAISE EXCEPTION 'DB did not assign the fixed same-Business identity audit policy';
 END IF;
 IF EXISTS(SELECT 1 FROM crm_runtime.inbound_messages WHERE retention_record_class='outbound_message_content') THEN
  RAISE EXCEPTION 'wrong caller-selected record class leaked into a retained relation';
 END IF;
END;
$assignment_assert$;

-- An active legal hold blocks content redaction; release allows the bounded purge.
SET ROLE phase1_platform_admin_test;
INSERT INTO pg_temp.m005_results
SELECT 'place_hold',crm_control.place_business_retention_hold(
 business_id,'identity_operation_audit','synthetic legal hold','synthetic:evidence:hold')
FROM pg_temp.m005_context;
RESET ROLE;

SET ROLE phase1_retention_worker_test;
INSERT INTO pg_temp.m005_results
SELECT 'purge_held',pg_catalog.jsonb_build_object('count',
 crm_control.purge_business_retention(business_id,'identity_operation_audit',25))
FROM pg_temp.m005_context;
RESET ROLE;

SET ROLE phase1_platform_admin_test;
INSERT INTO pg_temp.m005_results
SELECT 'release_hold',crm_control.release_business_retention_hold(
 (payload->>'hold_id')::uuid,'synthetic hold released','synthetic:evidence:release')
FROM pg_temp.m005_results WHERE test_key='place_hold';
RESET ROLE;

SET ROLE phase1_retention_worker_test;
INSERT INTO pg_temp.m005_results
SELECT 'purge_released',pg_catalog.jsonb_build_object('count',
 crm_control.purge_business_retention(business_id,'identity_operation_audit',25))
FROM pg_temp.m005_context;
RESET ROLE;

DO $purge_assert$
BEGIN
 IF (SELECT (payload->>'count')::integer FROM pg_temp.m005_results WHERE test_key='purge_held')<>0 THEN
  RAISE EXCEPTION 'active retention hold did not block purge';
 END IF;
 IF (SELECT (payload->>'count')::integer FROM pg_temp.m005_results WHERE test_key='purge_released')<>1 THEN
  RAISE EXCEPTION 'released retention hold did not permit exactly one bounded redaction';
 END IF;
 IF NOT EXISTS(
  SELECT 1 FROM crm_identity.identity_operations
  WHERE idempotency_key='m005-identity-op-001' AND request_payload='{}'::jsonb
   AND result_payload='{}'::jsonb AND retention_redacted_at IS NOT NULL
   AND actor='synthetic-actor' AND reason='synthetic identity operation'
   AND evidence_reference='synthetic:evidence:identity'
 ) THEN
  RAISE EXCEPTION 'expired Identity audit detail was not redacted while preserving its row';
 END IF;
END;
$purge_assert$;

-- Platform governance has its own policy/hold namespace; no Business policy is accepted here.
SET ROLE crm_owner;
UPDATE crm_control.retention_governance_audit
SET retention_expires_at=pg_catalog.clock_timestamp()-interval '1 day'
WHERE event_type='platform_retention_policy_bootstrapped';
RESET ROLE;

SET ROLE phase1_platform_admin_test;
INSERT INTO pg_temp.m005_results
SELECT 'platform_hold',crm_control.place_platform_retention_hold(
 'synthetic platform hold','synthetic:evidence:platform-hold');
RESET ROLE;

SET ROLE phase1_retention_worker_test;
INSERT INTO pg_temp.m005_results
SELECT 'platform_purge_held',pg_catalog.jsonb_build_object('count',crm_control.purge_platform_retention(25));
RESET ROLE;

SET ROLE phase1_platform_admin_test;
INSERT INTO pg_temp.m005_results
SELECT 'platform_hold_release',crm_control.release_platform_retention_hold(
 (payload->>'hold_id')::uuid,'synthetic platform hold released','synthetic:evidence:platform-release')
FROM pg_temp.m005_results WHERE test_key='platform_hold';
RESET ROLE;

SET ROLE phase1_retention_worker_test;
INSERT INTO pg_temp.m005_results
SELECT 'platform_purge_released',pg_catalog.jsonb_build_object('count',crm_control.purge_platform_retention(25));
RESET ROLE;

DO $platform_assert$
BEGIN
 IF (SELECT (payload->>'count')::integer FROM pg_temp.m005_results WHERE test_key='platform_purge_held')<>0 THEN
  RAISE EXCEPTION 'Platform hold did not block Platform audit redaction';
 END IF;
 IF (SELECT (payload->>'count')::integer FROM pg_temp.m005_results WHERE test_key='platform_purge_released')<>1 THEN
  RAISE EXCEPTION 'Platform release did not permit Platform audit redaction';
 END IF;
 IF NOT EXISTS(SELECT 1 FROM crm_control.retention_governance_audit
  WHERE event_type='platform_retention_policy_bootstrapped' AND event_metadata='{}'::jsonb AND redacted_at IS NOT NULL) THEN
  RAISE EXCEPTION 'Platform audit detail was not redacted';
 END IF;
 IF EXISTS(SELECT 1 FROM crm_control.retention_policies WHERE record_scope<>'BUSINESS')
 OR EXISTS(SELECT 1 FROM crm_control.platform_retention_policies WHERE record_scope<>'PLATFORM')
 OR EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema='crm_control' AND table_name='platform_retention_policies' AND column_name='business_id') THEN
  RAISE EXCEPTION 'Business and Platform retention namespaces are not isolated';
 END IF;
 IF EXISTS(SELECT 1 FROM crm_control.retention_record_class_catalog WHERE record_class IN
  ('business_intake_answer_snapshot','business_intake_decision_audit','source_event_receipt',
   'source_binding_audit','source_sync_job','catalog_projection_content',
   'provider_poll_failure_detail','provider_poll_operation_audit')) THEN
  RAISE EXCEPTION 'optional Intake/Source/Qdrant/Poll classes should remain inactive in initial V1';
 END IF;
 IF pg_catalog.has_table_privilege('crm_runtime','crm_control.retention_policies','SELECT')
 OR pg_catalog.has_table_privilege('crm_runtime','crm_control.retention_holds','INSERT')
 OR pg_catalog.has_table_privilege('crm_migrator','crm_control.retention_policies','SELECT')
 OR pg_catalog.has_function_privilege('crm_runtime','crm_control.register_business(text,text)','EXECUTE')
 OR pg_catalog.has_function_privilege('crm_runtime','crm_control.purge_business_retention(text,text,integer)','EXECUTE') THEN
  RAISE EXCEPTION 'runtime/migrator has excessive direct retention or Control Plane authority';
 END IF;
END;
$platform_assert$;


-- Class-by-class redaction matrix. The fixture uses replica mode only while inserting
-- historical synthetic rows so every table-specific purge branch can be tested without
-- waiting for 30/90/365 days. The normal assignment triggers and purge API are restored
-- before any redaction call; the earlier Identity fixture independently tests assignment.
CREATE TEMP TABLE m005_redaction_context (
 business_id text NOT NULL,
 identity_id uuid NOT NULL,
 inbound_id uuid NOT NULL,
 pending_inbound_id uuid NOT NULL,
 provider_journal_id uuid NOT NULL,
 pending_provider_journal_id uuid NOT NULL,
 response_batch_id uuid NOT NULL,
 review_batch_id uuid NOT NULL,
 response_id uuid NOT NULL,
 review_response_id uuid NOT NULL,
 outbound_id uuid NOT NULL,
 unknown_outbound_id uuid NOT NULL,
 receipt_id uuid NOT NULL,
 pending_receipt_id uuid NOT NULL,
 state_event_id uuid NOT NULL,
 identity_operation_id uuid NOT NULL,
 provider_operation_id uuid NOT NULL,
 coordinator_event_id uuid NOT NULL,
 lifecycle_event_id uuid NOT NULL,
 purge_operation_id uuid NOT NULL
);
GRANT SELECT ON TABLE pg_temp.m005_redaction_context TO phase1_retention_worker_test;

INSERT INTO pg_temp.m005_redaction_context
SELECT business_id,identity_id,
 pg_catalog.gen_random_uuid(),pg_catalog.gen_random_uuid(),
 pg_catalog.gen_random_uuid(),pg_catalog.gen_random_uuid(),
 pg_catalog.gen_random_uuid(),pg_catalog.gen_random_uuid(),
 pg_catalog.gen_random_uuid(),pg_catalog.gen_random_uuid(),
 pg_catalog.gen_random_uuid(),pg_catalog.gen_random_uuid(),
 pg_catalog.gen_random_uuid(),pg_catalog.gen_random_uuid(),
 pg_catalog.gen_random_uuid(),pg_catalog.gen_random_uuid(),
 pg_catalog.gen_random_uuid(),pg_catalog.gen_random_uuid(),
 pg_catalog.gen_random_uuid(),pg_catalog.gen_random_uuid()
FROM pg_temp.m005_context;

-- Seed valid parent graph and aged synthetic payloads. Constraint/assignment triggers
-- are bypassed only for deterministic historical timestamps; exact FK and policy IDs
-- are supplied below. The purge operations themselves run with normal triggers enabled.
SET LOCAL session_replication_role = replica;

INSERT INTO crm_runtime.conversation_state(
 business_id,channel,channel_account_id,conversation_id,received_sequence,processed_sequence,pending_count
)
SELECT business_id,'test_channel','m005-account','m005-redaction-conversation',2,2,0
FROM pg_temp.m005_redaction_context;

INSERT INTO crm_runtime.customer_state(business_id,customer_id,state_version,state_document,state_status)
SELECT business_id,'m005-customer',1,'{"private":"customer-state-snapshot"}'::jsonb,'active'
FROM pg_temp.m005_redaction_context;

-- Inbound parent: one completed/expired record and one unresolved record.
INSERT INTO crm_runtime.inbound_messages(
 inbound_message_id,business_id,channel,channel_account_id,idempotency_key,provider_event_key,
 conversation_id,platform_user_id,identity_id,customer_id,identity_status,received_sequence,
 payload_sha256,canonical_payload,payload_reference,processing_status,
 retention_policy_id,retention_record_class,retention_terminal_at,retention_expires_at
)
SELECT c.inbound_id,c.business_id,'test_channel','m005-account','m005-redaction-inbound-expired',
 'm005-redaction-provider-event','m005-redaction-conversation','m005-platform-user',c.identity_id,
 'm005-customer','verified',1,pg_catalog.repeat('a',64),'{"private":"inbound-payload"}'::jsonb,
 'synthetic://private-inbound','completed',
 p.policy_id,'inbound_payload',pg_catalog.clock_timestamp()-interval '400 days',
 pg_catalog.clock_timestamp()-interval '310 days'
FROM pg_temp.m005_redaction_context c
JOIN crm_control.retention_policies p ON p.business_id=c.business_id AND p.record_class='inbound_payload';

INSERT INTO crm_runtime.inbound_messages(
 inbound_message_id,business_id,channel,channel_account_id,idempotency_key,provider_event_key,
 conversation_id,platform_user_id,identity_id,customer_id,identity_status,received_sequence,
 payload_sha256,canonical_payload,payload_reference,processing_status,
 retention_policy_id,retention_record_class
)
SELECT c.pending_inbound_id,c.business_id,'test_channel','m005-account','m005-redaction-inbound-pending',
 'm005-redaction-provider-event-pending','m005-redaction-conversation','m005-platform-user',c.identity_id,
 'm005-customer','verified',2,pg_catalog.repeat('b',64),'{"private":"must-remain-pending"}'::jsonb,
 'synthetic://pending-inbound','processing',p.policy_id,'inbound_payload'
FROM pg_temp.m005_redaction_context c
JOIN crm_control.retention_policies p ON p.business_id=c.business_id AND p.record_class='inbound_payload';

INSERT INTO crm_runtime.inbound_conflicts(
 inbound_conflict_id,inbound_message_id,conflicting_payload_sha256,conflict_type,
 conflicting_identity,diagnostic,business_id,retention_policy_id,retention_record_class,
 retention_terminal_at,retention_expires_at
)
SELECT pg_catalog.gen_random_uuid(),c.inbound_id,pg_catalog.repeat('c',64),'trusted_identity_mismatch',
 '{"private":"conflicting-identity"}'::jsonb,'{"private":"inbound-diagnostic"}'::jsonb,
 c.business_id,p.policy_id,'inbound_conflict_detail',
 pg_catalog.clock_timestamp()-interval '400 days',pg_catalog.clock_timestamp()-interval '370 days'
FROM pg_temp.m005_redaction_context c
JOIN crm_control.retention_policies p ON p.business_id=c.business_id AND p.record_class='inbound_conflict_detail';

-- Provider update parent + conflict; also keep one unhandled journal row as a no-expiry control.
INSERT INTO crm_runtime.provider_update_journal(
 provider_update_journal_id,business_id,channel,channel_account_id,provider_update_id_text,
 provider_update_id_numeric,event_type,payload_sha256,canonical_payload,handling_status,
 received_at,handled_at,retention_policy_id,retention_record_class,retention_terminal_at,retention_expires_at
)
SELECT c.provider_journal_id,c.business_id,'test_channel','m005-account','55001',55001,
 'message',pg_catalog.repeat('d',64), '{"private":"provider-update"}'::jsonb,'ignored',
 pg_catalog.clock_timestamp()-interval '400 days',pg_catalog.clock_timestamp()-interval '400 days',
 p.policy_id,'provider_update_payload',pg_catalog.clock_timestamp()-interval '400 days',
 pg_catalog.clock_timestamp()-interval '35 days'
FROM pg_temp.m005_redaction_context c
JOIN crm_control.retention_policies p ON p.business_id=c.business_id AND p.record_class='provider_update_payload';

INSERT INTO crm_runtime.provider_update_journal(
 provider_update_journal_id,business_id,channel,channel_account_id,provider_update_id_text,
 provider_update_id_numeric,event_type,payload_sha256,canonical_payload,handling_status,
 retention_policy_id,retention_record_class
)
SELECT c.pending_provider_journal_id,c.business_id,'test_channel','m005-account','55002',55002,
 'message',pg_catalog.repeat('d',64),'{"private":"unhandled-update"}'::jsonb,'received',
 p.policy_id,'provider_update_payload'
FROM pg_temp.m005_redaction_context c
JOIN crm_control.retention_policies p ON p.business_id=c.business_id AND p.record_class='provider_update_payload';

INSERT INTO crm_runtime.provider_update_conflicts(
 provider_update_conflict_id,provider_update_journal_id,conflicting_payload_sha256,
 conflicting_payload,conflicting_metadata,business_id,retention_policy_id,retention_record_class,
 retention_terminal_at,retention_expires_at
)
SELECT pg_catalog.gen_random_uuid(),c.provider_journal_id,pg_catalog.repeat('e',64),
 '{"private":"provider-conflict"}'::jsonb,'{"private":"provider-conflict-meta"}'::jsonb,
 c.business_id,p.policy_id,'provider_update_conflict_detail',
 pg_catalog.clock_timestamp()-interval '400 days',pg_catalog.clock_timestamp()-interval '370 days'
FROM pg_temp.m005_redaction_context c
JOIN crm_control.retention_policies p ON p.business_id=c.business_id AND p.record_class='provider_update_conflict_detail';

-- Response results, linked Outbox and conflicts.
INSERT INTO crm_runtime.response_batches(
 response_batch_id,business_id,channel,channel_account_id,conversation_id,first_sequence,last_sequence
)
SELECT response_batch_id,business_id,'test_channel','m005-account','m005-redaction-conversation',1,1
FROM pg_temp.m005_redaction_context;
INSERT INTO crm_runtime.response_batches(
 response_batch_id,business_id,channel,channel_account_id,conversation_id,first_sequence,last_sequence
)
SELECT review_batch_id,business_id,'test_channel','m005-account','m005-redaction-conversation',2,2
FROM pg_temp.m005_redaction_context;

INSERT INTO crm_runtime.response_results(
 response_result_id,response_batch_id,business_id,channel,channel_account_id,conversation_id,
 result_status,response_text,response_payload,guard_decision,
 retention_policy_id,retention_record_class,retention_terminal_at,retention_expires_at
)
SELECT c.response_id,c.response_batch_id,c.business_id,'test_channel','m005-account',
 'm005-redaction-conversation','guard_approved','private response text',
 '{"private":"response-payload"}'::jsonb,'{"private":"guard-decision"}'::jsonb,
 p.policy_id,'response_content',pg_catalog.clock_timestamp()-interval '400 days',
 pg_catalog.clock_timestamp()-interval '310 days'
FROM pg_temp.m005_redaction_context c
JOIN crm_control.retention_policies p ON p.business_id=c.business_id AND p.record_class='response_content';

INSERT INTO crm_runtime.response_results(
 response_result_id,response_batch_id,business_id,channel,channel_account_id,conversation_id,
 result_status,response_payload,guard_decision,retention_policy_id,retention_record_class
)
SELECT c.review_response_id,c.review_batch_id,c.business_id,'test_channel','m005-account',
 'm005-redaction-conversation','review_required','{"private":"unresolved-response"}'::jsonb,
 '{"private":"unresolved-guard"}'::jsonb,p.policy_id,'response_content'
FROM pg_temp.m005_redaction_context c
JOIN crm_control.retention_policies p ON p.business_id=c.business_id AND p.record_class='response_content';

INSERT INTO crm_runtime.response_result_conflicts(
 response_result_conflict_id,response_result_id,conflicting_result_status,
 conflicting_response_text,conflicting_response_payload,conflicting_guard_decision,
 business_id,retention_policy_id,retention_record_class,retention_terminal_at,retention_expires_at
)
SELECT pg_catalog.gen_random_uuid(),c.response_id,'review_required','private conflicting response',
 '{"private":"response-conflict"}'::jsonb,'{"private":"conflicting-guard"}'::jsonb,
 c.business_id,p.policy_id,'response_conflict_detail',
 pg_catalog.clock_timestamp()-interval '400 days',pg_catalog.clock_timestamp()-interval '370 days'
FROM pg_temp.m005_redaction_context c
JOIN crm_control.retention_policies p ON p.business_id=c.business_id AND p.record_class='response_conflict_detail';

INSERT INTO crm_runtime.outbound_outbox(
 outbound_intent_id,business_id,channel,channel_account_id,conversation_id,response_result_id,
 send_idempotency_key,recipient_endpoint_id,message_payload,send_status,attempt_count,
 attempted_at,created_at,updated_at,retention_policy_id,retention_record_class,
 retention_terminal_at,retention_expires_at
)
SELECT c.outbound_id,c.business_id,'test_channel','m005-account','m005-redaction-conversation',
 c.response_id,'m005-redaction-send-key','private-endpoint','{"private":"outbound-message"}'::jsonb,
 'rejected',1,pg_catalog.clock_timestamp()-interval '400 days',
 pg_catalog.clock_timestamp()-interval '400 days',pg_catalog.clock_timestamp()-interval '400 days',
 p.policy_id,'outbound_message_content',pg_catalog.clock_timestamp()-interval '400 days',
 pg_catalog.clock_timestamp()-interval '310 days'
FROM pg_temp.m005_redaction_context c
JOIN crm_control.retention_policies p ON p.business_id=c.business_id AND p.record_class='outbound_message_content';

INSERT INTO crm_runtime.outbound_outbox(
 outbound_intent_id,business_id,channel,channel_account_id,conversation_id,response_result_id,
 send_idempotency_key,recipient_endpoint_id,message_payload,send_status,attempt_count,attempted_at,
 retention_policy_id,retention_record_class
)
SELECT c.unknown_outbound_id,c.business_id,'test_channel','m005-account','m005-redaction-conversation',
 c.review_response_id,'m005-redaction-unknown-key','private-unknown-endpoint',
 '{"private":"unknown-must-remain"}'::jsonb,'unknown',1,pg_catalog.clock_timestamp(),
 p.policy_id,'outbound_message_content'
FROM pg_temp.m005_redaction_context c
JOIN crm_control.retention_policies p ON p.business_id=c.business_id AND p.record_class='outbound_message_content';

INSERT INTO crm_runtime.outbound_intent_conflicts(
 outbound_intent_conflict_id,outbound_intent_id,conflicting_response_result_id,
 conflicting_send_idempotency_key,conflicting_conversation_id,conflicting_recipient_endpoint_id,
 conflicting_message_payload,business_id,retention_policy_id,retention_record_class,
 retention_terminal_at,retention_expires_at
)
SELECT pg_catalog.gen_random_uuid(),c.outbound_id,c.review_response_id,'m005-conflicting-send-key',
 'm005-redaction-conversation','private-conflicting-endpoint','{"private":"outbound-conflict"}'::jsonb,
 c.business_id,p.policy_id,'outbound_conflict_detail',
 pg_catalog.clock_timestamp()-interval '400 days',pg_catalog.clock_timestamp()-interval '370 days'
FROM pg_temp.m005_redaction_context c
JOIN crm_control.retention_policies p ON p.business_id=c.business_id AND p.record_class='outbound_conflict_detail';

-- Applied receipt and conflict; a separate review receipt is intentionally unresolved.
INSERT INTO crm_runtime.outbound_delivery_receipts(
 receipt_id,business_id,channel,channel_account_id,conversation_id,provider_event_key,
 provider_message_id,receipt_type,receipt_sha256,receipt_payload,apply_status,outbound_intent_id,
 received_at,applied_at,retention_policy_id,retention_record_class,retention_terminal_at,retention_expires_at
)
SELECT c.receipt_id,c.business_id,'test_channel','m005-account','m005-redaction-conversation',
 'm005-redaction-receipt-event','m005-redaction-provider-message','delivered',
 pg_catalog.repeat('f',64),'{"private":"receipt-payload"}'::jsonb,'applied',c.outbound_id,
 pg_catalog.clock_timestamp()-interval '400 days',pg_catalog.clock_timestamp()-interval '400 days',
 p.policy_id,'provider_receipt_detail',pg_catalog.clock_timestamp()-interval '400 days',
 pg_catalog.clock_timestamp()-interval '370 days'
FROM pg_temp.m005_redaction_context c
JOIN crm_control.retention_policies p ON p.business_id=c.business_id AND p.record_class='provider_receipt_detail';

INSERT INTO crm_runtime.outbound_delivery_receipts(
 receipt_id,business_id,channel,channel_account_id,conversation_id,provider_event_key,
 provider_message_id,receipt_type,receipt_sha256,receipt_payload,apply_status,outbound_intent_id,
 retention_policy_id,retention_record_class
)
SELECT c.pending_receipt_id,c.business_id,'test_channel','m005-account','m005-redaction-conversation',
 'm005-pending-receipt-event','m005-pending-provider-message','read',
 pg_catalog.repeat('1',64),'{"private":"receipt-review-payload"}'::jsonb,'review_required',NULL,
 p.policy_id,'provider_receipt_detail'
FROM pg_temp.m005_redaction_context c
JOIN crm_control.retention_policies p ON p.business_id=c.business_id AND p.record_class='provider_receipt_detail';

INSERT INTO crm_runtime.outbound_receipt_conflicts(
 outbound_receipt_conflict_id,receipt_id,conflicting_receipt_sha256,conflicting_provider_message_id,
 conflicting_receipt_type,conflicting_receipt_payload,business_id,retention_policy_id,
 retention_record_class,retention_terminal_at,retention_expires_at
)
SELECT pg_catalog.gen_random_uuid(),c.receipt_id,pg_catalog.repeat('2',64),'private-conflicting-provider-message',
 'delivered','{"private":"receipt-conflict"}'::jsonb,c.business_id,p.policy_id,
 'provider_receipt_conflict_detail',pg_catalog.clock_timestamp()-interval '400 days',
 pg_catalog.clock_timestamp()-interval '370 days'
FROM pg_temp.m005_redaction_context c
JOIN crm_control.retention_policies p ON p.business_id=c.business_id AND p.record_class='provider_receipt_conflict_detail';

-- Customer State event/delta and its conflict.
INSERT INTO crm_runtime.customer_state_events(
 customer_state_event_id,business_id,customer_id,inbound_message_id,expected_state_version,
 committed_state_version,merge_status,extraction_delta,field_provenance,warnings,committed_at,
 retention_policy_id,retention_record_class,retention_terminal_at,retention_expires_at
)
SELECT c.state_event_id,c.business_id,'m005-customer',c.inbound_id,0,1,'no_change',
 '{"private":"customer-delta"}'::jsonb,'{"private":"field-provenance"}'::jsonb,
 '["private-warning"]'::jsonb,pg_catalog.clock_timestamp()-interval '400 days',
 p.policy_id,'customer_state_delta_detail',pg_catalog.clock_timestamp()-interval '400 days',
 pg_catalog.clock_timestamp()-interval '310 days'
FROM pg_temp.m005_redaction_context c
JOIN crm_control.retention_policies p ON p.business_id=c.business_id AND p.record_class='customer_state_delta_detail';

INSERT INTO crm_runtime.customer_state_event_conflicts(
 customer_state_event_conflict_id,customer_state_event_id,conflicting_extraction_delta,
 conflicting_field_provenance,conflicting_warnings,business_id,retention_policy_id,
 retention_record_class,retention_terminal_at,retention_expires_at
)
SELECT pg_catalog.gen_random_uuid(),c.state_event_id,'{"private":"conflicting-delta"}'::jsonb,
 '{"private":"conflicting-provenance"}'::jsonb,'["private-conflicting-warning"]'::jsonb,
 c.business_id,p.policy_id,'customer_state_conflict_detail',
 pg_catalog.clock_timestamp()-interval '400 days',pg_catalog.clock_timestamp()-interval '370 days'
FROM pg_temp.m005_redaction_context c
JOIN crm_control.retention_policies p ON p.business_id=c.business_id AND p.record_class='customer_state_conflict_detail';

-- The remaining direct Business audit classes, including a second Identity audit row.
INSERT INTO crm_identity.identity_operations(
 identity_operation_id,business_id,channel,channel_account_id,identity_id,operation_type,
 actor,reason,evidence_reference,approval_reference,idempotency_key,request_payload,result_payload,
 occurred_at,retention_policy_id,retention_record_class,retention_terminal_at,retention_expires_at
)
SELECT c.identity_operation_id,c.business_id,'test_channel','m005-account',c.identity_id,'verified',
 'synthetic-identity-actor','preserve identity reason','synthetic:identity:evidence',
 'synthetic:identity:approval','m005-class-identity-audit',
 '{"private":"identity-request"}'::jsonb,'{"private":"identity-result"}'::jsonb,
 pg_catalog.clock_timestamp()-interval '400 days',p.policy_id,'identity_operation_audit',
 pg_catalog.clock_timestamp()-interval '400 days',pg_catalog.clock_timestamp()-interval '35 days'
FROM pg_temp.m005_redaction_context c
JOIN crm_control.retention_policies p ON p.business_id=c.business_id AND p.record_class='identity_operation_audit';

INSERT INTO crm_runtime.provider_update_operations(
 provider_update_operation_id,business_id,channel,channel_account_id,operation_type,
 provider_update_id_numeric,actor,reason,approval_reference,operation_metadata,occurred_at,
 retention_policy_id,retention_record_class,retention_terminal_at,retention_expires_at
)
SELECT c.provider_operation_id,c.business_id,'test_channel','m005-account','cursor_initialized',
 55001,'synthetic-provider-actor','preserve provider operation reason','synthetic:provider:approval',
 '{"private":"provider-operation"}'::jsonb,pg_catalog.clock_timestamp()-interval '400 days',
 p.policy_id,'provider_update_operation_audit',pg_catalog.clock_timestamp()-interval '400 days',
 pg_catalog.clock_timestamp()-interval '35 days'
FROM pg_temp.m005_redaction_context c
JOIN crm_control.retention_policies p ON p.business_id=c.business_id AND p.record_class='provider_update_operation_audit';

INSERT INTO crm_runtime.coordinator_events(
 coordinator_event_id,business_id,channel,channel_account_id,conversation_id,response_batch_id,
 event_type,event_metadata,occurred_at,retention_policy_id,retention_record_class,
 retention_terminal_at,retention_expires_at
)
SELECT c.coordinator_event_id,c.business_id,'test_channel','m005-account','m005-redaction-conversation',
 c.response_batch_id,'RETENTION_TEST_EVENT','{"private":"coordinator-event"}'::jsonb,
 pg_catalog.clock_timestamp()-interval '400 days',p.policy_id,'coordinator_event_detail',
 pg_catalog.clock_timestamp()-interval '400 days',pg_catalog.clock_timestamp()-interval '35 days'
FROM pg_temp.m005_redaction_context c
JOIN crm_control.retention_policies p ON p.business_id=c.business_id AND p.record_class='coordinator_event_detail';

INSERT INTO crm_control.business_lifecycle_events(
 event_id,business_id,previous_status,new_status,event_type,idempotency_key,request_fingerprint,
 actor_principal,reason,evidence_reference,event_metadata,occurred_at,
 retention_policy_id,retention_record_class,retention_terminal_at,retention_expires_at
)
SELECT c.lifecycle_event_id,c.business_id,'ACTIVE','SUSPENDED','RETENTION_TEST_EVENT',
 'm005-class-lifecycle-audit','synthetic:lifecycle:fingerprint','synthetic-lifecycle-actor',
 'preserve lifecycle reason','synthetic:lifecycle:evidence','{"private":"lifecycle-event"}'::jsonb,
 pg_catalog.clock_timestamp()-interval '400 days',p.policy_id,'business_lifecycle_audit',
 pg_catalog.clock_timestamp()-interval '400 days',pg_catalog.clock_timestamp()-interval '35 days'
FROM pg_temp.m005_redaction_context c
JOIN crm_control.retention_policies p ON p.business_id=c.business_id AND p.record_class='business_lifecycle_audit';

INSERT INTO crm_control.retention_purge_operations(
 operation_id,business_id,purged_record_class,records_redacted,actor_principal,
 occurred_at,operation_metadata,retention_policy_id,retention_record_class,
 retention_terminal_at,retention_expires_at
)
SELECT c.purge_operation_id,c.business_id,'synthetic_prior_class',3,'synthetic-purge-actor',
 pg_catalog.clock_timestamp()-interval '400 days','{"private":"purge-operation"}'::jsonb,
 p.policy_id,'purge_operation_audit',pg_catalog.clock_timestamp()-interval '400 days',
 pg_catalog.clock_timestamp()-interval '35 days'
FROM pg_temp.m005_redaction_context c
JOIN crm_control.retention_policies p ON p.business_id=c.business_id AND p.record_class='purge_operation_audit';

SET LOCAL session_replication_role = origin;

-- Every enabled Business class reaches its own real dynamic redaction branch exactly once.
SET ROLE phase1_retention_worker_test;
DO $class_purge$
DECLARE
 v_business text;
 v_class text;
 v_count integer;
 r record;
BEGIN
 SELECT business_id INTO v_business FROM pg_temp.m005_redaction_context;
 FOR r IN SELECT record_class FROM (VALUES
  ('inbound_payload'),('inbound_conflict_detail'),
  ('provider_update_payload'),('provider_update_conflict_detail'),
  ('response_content'),('response_conflict_detail'),
  ('outbound_message_content'),('outbound_conflict_detail'),
  ('provider_receipt_detail'),('provider_receipt_conflict_detail'),
  ('customer_state_delta_detail'),('customer_state_conflict_detail'),
  ('identity_operation_audit'),('provider_update_operation_audit'),
  ('coordinator_event_detail'),('business_lifecycle_audit'),('purge_operation_audit')
 ) AS classes(record_class)
 LOOP
  v_class:=r.record_class;
  v_count:=crm_control.purge_business_retention(v_business,v_class,25);
  IF v_count<>1 THEN
   RAISE EXCEPTION 'class-by-class purge expected one row for %, got %',v_class,v_count;
  END IF;
 END LOOP;
 IF crm_control.purge_business_retention(v_business,'inbound_payload',25)<>0 THEN
  RAISE EXCEPTION 'repeat purge must be idempotent for an already-redacted inbound row';
 END IF;
END;
$class_purge$;
RESET ROLE;

DO $class_redaction_assert$
DECLARE c record;
BEGIN
 SELECT * INTO c FROM pg_temp.m005_redaction_context;

 IF NOT EXISTS(SELECT 1 FROM crm_runtime.inbound_messages
  WHERE inbound_message_id=c.inbound_id AND canonical_payload='{}'::jsonb AND payload_reference IS NULL
   AND idempotency_key='m005-redaction-inbound-expired' AND payload_sha256=pg_catalog.repeat('a',64)
   AND processing_status='completed' AND retention_redacted_at IS NOT NULL) THEN
  RAISE EXCEPTION 'inbound_payload redaction/preserved metadata failed';
 END IF;
 IF NOT EXISTS(SELECT 1 FROM crm_runtime.inbound_conflicts
  WHERE inbound_message_id=c.inbound_id AND conflicting_identity='{}'::jsonb AND diagnostic='{}'::jsonb
   AND conflicting_payload_sha256=pg_catalog.repeat('c',64) AND occurrence_count=1
   AND retention_redacted_at IS NOT NULL) THEN
  RAISE EXCEPTION 'inbound_conflict_detail redaction/preserved metadata failed';
 END IF;
 IF NOT EXISTS(SELECT 1 FROM crm_runtime.provider_update_journal
  WHERE provider_update_journal_id=c.provider_journal_id AND canonical_payload='{}'::jsonb
   AND provider_update_id_text='55001' AND provider_update_id_numeric=55001
   AND payload_sha256=pg_catalog.repeat('d',64) AND handling_status='ignored'
   AND handled_at IS NOT NULL AND retention_redacted_at IS NOT NULL) THEN
  RAISE EXCEPTION 'provider_update_payload redaction/preserved metadata failed';
 END IF;
 IF NOT EXISTS(SELECT 1 FROM crm_runtime.provider_update_conflicts
  WHERE provider_update_journal_id=c.provider_journal_id AND conflicting_payload='{}'::jsonb
   AND conflicting_metadata='{}'::jsonb AND conflicting_payload_sha256=pg_catalog.repeat('e',64)
   AND occurrence_count=1 AND retention_redacted_at IS NOT NULL) THEN
  RAISE EXCEPTION 'provider_update_conflict_detail redaction/preserved metadata failed';
 END IF;
 IF NOT EXISTS(SELECT 1 FROM crm_runtime.response_results
  WHERE response_result_id=c.response_id AND response_text='[redacted]'
   AND response_payload='{}'::jsonb AND guard_decision='{}'::jsonb
   AND result_status='guard_approved' AND created_at IS NOT NULL AND retention_redacted_at IS NOT NULL) THEN
  RAISE EXCEPTION 'response_content redaction/preserved metadata failed';
 END IF;
 IF NOT EXISTS(SELECT 1 FROM crm_runtime.response_result_conflicts
  WHERE response_result_id=c.response_id AND conflicting_response_text IS NULL
   AND conflicting_response_payload='{}'::jsonb AND conflicting_guard_decision='{}'::jsonb
   AND conflicting_result_status='review_required' AND occurrence_count=1 AND retention_redacted_at IS NOT NULL) THEN
  RAISE EXCEPTION 'response_conflict_detail redaction/preserved metadata failed';
 END IF;
 IF NOT EXISTS(SELECT 1 FROM crm_runtime.outbound_outbox
  WHERE outbound_intent_id=c.outbound_id AND message_payload='{}'::jsonb
   AND recipient_endpoint_id='[redacted]' AND send_status='rejected'
   AND send_idempotency_key='m005-redaction-send-key' AND attempted_at IS NOT NULL
   AND retention_redacted_at IS NOT NULL) THEN
  RAISE EXCEPTION 'outbound_message_content redaction/preserved metadata failed';
 END IF;
 IF NOT EXISTS(SELECT 1 FROM crm_runtime.outbound_intent_conflicts
  WHERE outbound_intent_id=c.outbound_id AND conflicting_message_payload='{}'::jsonb
   AND conflicting_recipient_endpoint_id='[redacted]' AND conflicting_send_idempotency_key='m005-conflicting-send-key'
   AND occurrence_count=1 AND retention_redacted_at IS NOT NULL) THEN
  RAISE EXCEPTION 'outbound_conflict_detail redaction/preserved metadata failed';
 END IF;
 IF NOT EXISTS(SELECT 1 FROM crm_runtime.outbound_delivery_receipts
  WHERE receipt_id=c.receipt_id AND receipt_payload='{}'::jsonb
   AND provider_event_key='m005-redaction-receipt-event'
   AND provider_message_id='m005-redaction-provider-message' AND apply_status='applied'
   AND applied_at IS NOT NULL AND retention_redacted_at IS NOT NULL) THEN
  RAISE EXCEPTION 'provider_receipt_detail redaction/preserved metadata failed';
 END IF;
 IF NOT EXISTS(SELECT 1 FROM crm_runtime.outbound_receipt_conflicts
  WHERE receipt_id=c.receipt_id AND conflicting_receipt_payload='{}'::jsonb
   AND conflicting_provider_message_id='[redacted]' AND conflicting_receipt_type='delivered'
   AND conflicting_receipt_sha256=pg_catalog.repeat('2',64) AND occurrence_count=1
   AND retention_redacted_at IS NOT NULL) THEN
  RAISE EXCEPTION 'provider_receipt_conflict_detail redaction/preserved metadata failed';
 END IF;
 IF NOT EXISTS(SELECT 1 FROM crm_runtime.customer_state_events
  WHERE customer_state_event_id=c.state_event_id AND extraction_delta='{}'::jsonb
   AND field_provenance='{}'::jsonb AND warnings='[]'::jsonb
   AND merge_status='no_change' AND committed_state_version=1 AND committed_at IS NOT NULL
   AND retention_redacted_at IS NOT NULL) THEN
  RAISE EXCEPTION 'customer_state_delta_detail redaction/preserved metadata failed';
 END IF;
 IF NOT EXISTS(SELECT 1 FROM crm_runtime.customer_state_event_conflicts
  WHERE customer_state_event_id=c.state_event_id AND conflicting_extraction_delta='{}'::jsonb
   AND conflicting_field_provenance='{}'::jsonb AND conflicting_warnings='[]'::jsonb
   AND occurrence_count=1 AND retention_redacted_at IS NOT NULL) THEN
  RAISE EXCEPTION 'customer_state_conflict_detail redaction/preserved metadata failed';
 END IF;
 IF NOT EXISTS(SELECT 1 FROM crm_identity.identity_operations
  WHERE identity_operation_id=c.identity_operation_id AND request_payload='{}'::jsonb
   AND result_payload='{}'::jsonb AND idempotency_key='m005-class-identity-audit'
   AND actor='synthetic-identity-actor' AND reason='preserve identity reason'
   AND evidence_reference='synthetic:identity:evidence' AND retention_redacted_at IS NOT NULL) THEN
  RAISE EXCEPTION 'identity_operation_audit class redaction/preserved metadata failed';
 END IF;
 IF NOT EXISTS(SELECT 1 FROM crm_runtime.provider_update_operations
  WHERE provider_update_operation_id=c.provider_operation_id AND operation_metadata='{}'::jsonb
   AND operation_type='cursor_initialized' AND actor='synthetic-provider-actor'
   AND reason='preserve provider operation reason'
   AND approval_reference='synthetic:provider:approval' AND retention_redacted_at IS NOT NULL) THEN
  RAISE EXCEPTION 'provider_update_operation_audit redaction/preserved metadata failed';
 END IF;
 IF NOT EXISTS(SELECT 1 FROM crm_runtime.coordinator_events
  WHERE coordinator_event_id=c.coordinator_event_id AND event_metadata='{}'::jsonb
   AND event_type='RETENTION_TEST_EVENT' AND occurred_at<pg_catalog.clock_timestamp()-interval '365 days'
   AND retention_redacted_at IS NOT NULL) THEN
  RAISE EXCEPTION 'coordinator_event_detail redaction/preserved metadata failed';
 END IF;
 IF NOT EXISTS(SELECT 1 FROM crm_control.business_lifecycle_events
  WHERE event_id=c.lifecycle_event_id AND event_metadata='{}'::jsonb
   AND event_type='RETENTION_TEST_EVENT' AND actor_principal='synthetic-lifecycle-actor'
   AND reason='preserve lifecycle reason' AND evidence_reference='synthetic:lifecycle:evidence'
   AND idempotency_key='m005-class-lifecycle-audit' AND retention_redacted_at IS NOT NULL) THEN
  RAISE EXCEPTION 'business_lifecycle_audit redaction/preserved metadata failed';
 END IF;
 IF NOT EXISTS(SELECT 1 FROM crm_control.retention_purge_operations
  WHERE operation_id=c.purge_operation_id AND operation_metadata='{}'::jsonb
   AND purged_record_class='synthetic_prior_class' AND records_redacted=3
   AND actor_principal='synthetic-purge-actor' AND retention_redacted_at IS NOT NULL) THEN
  RAISE EXCEPTION 'purge_operation_audit redaction/preserved metadata failed';
 END IF;

 -- In-flight/unknown rows have no terminal clock or expiry and cannot be purged.
 IF NOT EXISTS(SELECT 1 FROM crm_runtime.inbound_messages
  WHERE inbound_message_id=c.pending_inbound_id AND processing_status='processing'
   AND canonical_payload='{"private":"must-remain-pending"}'::jsonb
   AND retention_terminal_at IS NULL AND retention_expires_at IS NULL AND retention_redacted_at IS NULL) THEN
  RAISE EXCEPTION 'unresolved inbound record was redacted or assigned an expiry';
 END IF;
 IF NOT EXISTS(SELECT 1 FROM crm_runtime.provider_update_journal
  WHERE provider_update_journal_id=c.pending_provider_journal_id AND handling_status='received'
   AND canonical_payload='{"private":"unhandled-update"}'::jsonb
   AND retention_terminal_at IS NULL AND retention_expires_at IS NULL AND retention_redacted_at IS NULL) THEN
  RAISE EXCEPTION 'unhandled provider update was redacted or assigned an expiry';
 END IF;
 IF NOT EXISTS(SELECT 1 FROM crm_runtime.response_results
  WHERE response_result_id=c.review_response_id AND result_status='review_required'
   AND response_payload='{"private":"unresolved-response"}'::jsonb
   AND retention_terminal_at IS NULL AND retention_expires_at IS NULL AND retention_redacted_at IS NULL) THEN
  RAISE EXCEPTION 'unresolved response content was redacted or assigned an expiry';
 END IF;
 IF NOT EXISTS(SELECT 1 FROM crm_runtime.outbound_outbox
  WHERE outbound_intent_id=c.unknown_outbound_id AND send_status='unknown'
   AND message_payload='{"private":"unknown-must-remain"}'::jsonb
   AND recipient_endpoint_id='private-unknown-endpoint'
   AND retention_terminal_at IS NULL AND retention_expires_at IS NULL AND retention_redacted_at IS NULL) THEN
  RAISE EXCEPTION 'unknown outbound attempt was redacted or assigned an expiry';
 END IF;
 IF NOT EXISTS(SELECT 1 FROM crm_runtime.outbound_delivery_receipts
  WHERE receipt_id=c.pending_receipt_id AND apply_status='review_required'
   AND receipt_payload='{"private":"receipt-review-payload"}'::jsonb
   AND retention_terminal_at IS NULL AND retention_expires_at IS NULL AND retention_redacted_at IS NULL) THEN
  RAISE EXCEPTION 'unresolved receipt detail was redacted or assigned an expiry';
 END IF;
END;
$class_redaction_assert$;


ROLLBACK;
