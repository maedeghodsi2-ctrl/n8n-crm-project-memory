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

ROLLBACK;
