-- CI-ONLY test for the CI-only SECURITY DEFINER API prototype.
-- PostgreSQL 17 disposable service only. All fixtures are synthetic.
-- This script must never run against persistent/operational crm_state.

BEGIN;
SET LOCAL ROLE phase4_smsir_owner;

INSERT INTO phase4_smsir.installation_binding (
  binding_key, business_id, binding_version, evidence_reference, provisioned_by
) VALUES (
  'business_id', 'BIZ-CI-STOP-01', 'ci-v1', 'EVIDENCE-CI-ONLY', 'CI-OWNER'
);

INSERT INTO phase4_smsir.ci_retention_context (
  policy_key, policy_id, policy_version, retain_for,
  approved, hold_checked, hold_active, refresh_on_repeat, pause_after_key_lock
) VALUES (
  'active', 'CI-RETENTION-ONLY', 'ci-v1', interval '48 hours',
  true, true, false, true, false
);

INSERT INTO phase4_smsir.inbound_receipt_ledger (
  provider_name, provider_environment, provider_receive_id, source_endpoint, received_at,
  destination_line_reference, command_code, processing_status, business_id,
  claim_token, claimed_by, claim_expires_at,
  suppression_scope, recipient_token, key_version
) VALUES
(
  'SMS.ir','sandbox',8101,'latest','2026-11-24T10:00:00Z',
  'LINE-REF-CI-01','stop_internal_opt_out','classified','BIZ-CI-STOP-01',
  'CI-CLAIM-8101','ci-worker-a',clock_timestamp()+interval '15 minutes',
  'internal_stop',repeat('a',64),'k-ci'
),
(
  'SMS.ir','sandbox',8102,'latest','2026-11-24T10:01:00Z',
  'LINE-REF-CI-02','stop_internal_opt_out','classified','BIZ-CI-STOP-01',
  'CI-CLAIM-8102','ci-worker-b',clock_timestamp()+interval '15 minutes',
  'internal_stop',repeat('a',64),'k-ci'
),
(
  'SMS.ir','sandbox',8103,'latest','2026-11-24T10:02:00Z',
  'LINE-REF-CI-03','stop_internal_opt_out','classified','BIZ-CI-STOP-01',
  'CI-CLAIM-8103','ci-worker-c',clock_timestamp()+interval '15 minutes',
  'internal_stop',repeat('b',64),'k-ci'
),
(
  'SMS.ir','sandbox',8104,'latest','2026-11-24T10:03:00Z',
  'LINE-REF-CI-04','stop_internal_opt_out','classified','BIZ-CI-OTHER',
  'CI-CLAIM-8104','ci-worker-d',clock_timestamp()+interval '15 minutes',
  'internal_stop',repeat('c',64),'k-ci'
),
(
  'SMS.ir','sandbox',8105,'latest','2026-11-24T10:04:00Z',
  'LINE-REF-CI-05','stop_internal_opt_out','classified','BIZ-CI-STOP-01',
  'CI-CLAIM-8105','ci-worker-e',clock_timestamp()+interval '15 minutes',
  'internal_stop',repeat('d',64),'k-ci'
);
COMMIT;

-- Only Runtime may invoke the function. The function reads and writes through
-- its NOLOGIN SECURITY DEFINER owner; Runtime receives no direct table DML.
SET ROLE phase4_smsir_runtime;
DO $runtime_api_tests$
DECLARE
  v_first JSONB;
  v_second JSONB;
  v_replay JSONB;
  v_scope JSONB;
  v_failure_seen BOOLEAN := false;
  v_denied BOOLEAN;
  v_suppression_id UUID;
BEGIN
  v_first := phase4_smsir.record_unmatched_internal_stop_ci(
    'SMS.ir','sandbox',8101,'ci-worker-a','CI-CLAIM-8101',false
  );
  IF v_first->>'status' <> 'processed_new_episode' THEN
    RAISE EXCEPTION 'first_stop_status_unexpected: %',v_first->>'status';
  END IF;
  v_suppression_id := (v_first->>'suppression_id')::uuid;

  v_second := phase4_smsir.record_unmatched_internal_stop_ci(
    'SMS.ir','sandbox',8102,'ci-worker-b','CI-CLAIM-8102',false
  );
  IF v_second->>'status' <> 'processed_existing_active_episode'
     OR (v_second->>'suppression_id')::uuid <> v_suppression_id THEN
    RAISE EXCEPTION 'repeat_stop_did_not_reuse_active_episode';
  END IF;

  v_replay := phase4_smsir.record_unmatched_internal_stop_ci(
    'SMS.ir','sandbox',8101,'ci-worker-a','CI-CLAIM-8101',false
  );
  IF v_replay->>'status' <> 'duplicate_noop'
     OR (v_replay->>'suppression_id')::uuid <> v_suppression_id THEN
    RAISE EXCEPTION 'exact_provider_replay_not_idempotent';
  END IF;

  v_scope := phase4_smsir.record_unmatched_internal_stop_ci(
    'SMS.ir','sandbox',8104,'ci-worker-d','CI-CLAIM-8104',false
  );
  IF v_scope->>'status' <> 'installation_scope_mismatch' THEN
    RAISE EXCEPTION 'installation_business_scope_mismatch_not_rejected';
  END IF;

  BEGIN
    PERFORM phase4_smsir.record_unmatched_internal_stop_ci(
      'SMS.ir','sandbox',8103,'ci-worker-c','CI-CLAIM-8103',true
    );
    RAISE EXCEPTION 'ci_failure_injection_did_not_raise';
  EXCEPTION WHEN SQLSTATE 'PZ001' THEN
    v_failure_seen := true;
  END;
  IF NOT v_failure_seen THEN
    RAISE EXCEPTION 'ci_failure_injection_not_observed';
  END IF;

  IF NOT pg_catalog.has_function_privilege(
       current_user,
       'phase4_smsir.record_unmatched_internal_stop_ci(text,text,bigint,text,text,boolean)',
       'EXECUTE'
     ) THEN
    RAISE EXCEPTION 'runtime_function_execute_missing';
  END IF;

  IF pg_catalog.has_table_privilege(current_user,'phase4_smsir.inbound_receipt_ledger','INSERT')
     OR pg_catalog.has_table_privilege(current_user,'phase4_smsir.inbound_receipt_ledger','UPDATE')
     OR pg_catalog.has_table_privilege(current_user,'phase4_smsir.inbound_suppression_episode','INSERT')
     OR pg_catalog.has_table_privilege(current_user,'phase4_smsir.inbound_suppression_episode','UPDATE')
     OR pg_catalog.has_table_privilege(current_user,'phase4_smsir.inbound_suppression_event','INSERT')
     OR pg_catalog.has_table_privilege(current_user,'phase4_smsir.inbound_suppression_event','UPDATE')
     OR pg_catalog.has_table_privilege(current_user,'phase4_smsir.inbound_suppression_event','SELECT')
     OR pg_catalog.has_table_privilege(current_user,'phase4_smsir.installation_binding','SELECT') THEN
    RAISE EXCEPTION 'runtime_direct_table_privilege_unexpectedly_present';
  END IF;

  v_denied := false;
  BEGIN
    PERFORM count(*) FROM phase4_smsir.inbound_suppression_event;
  EXCEPTION WHEN insufficient_privilege THEN
    v_denied := true;
  END;
  IF NOT v_denied THEN RAISE EXCEPTION 'runtime_event_select_unexpectedly_succeeded'; END IF;

  v_denied := false;
  BEGIN
    INSERT INTO phase4_smsir.inbound_suppression_episode (
      business_id,suppression_scope,channel,key_version,recipient_token,status,effective_at,
      first_provider_name,first_provider_environment,first_provider_receive_id,
      first_source_endpoint,first_received_at,first_destination_line_reference,
      last_provider_name,last_provider_environment,last_provider_receive_id,
      last_source_endpoint,last_received_at,last_destination_line_reference
    ) VALUES (
      'BIZ-CI-STOP-01','internal_stop','sms','k-ci',repeat('e',64),'active',clock_timestamp(),
      'SMS.ir','sandbox',8199,'manual_test',clock_timestamp(),'LINE-REF-NOACCESS',
      'SMS.ir','sandbox',8199,'manual_test',clock_timestamp(),'LINE-REF-NOACCESS'
    );
  EXCEPTION WHEN insufficient_privilege THEN
    v_denied := true;
  END;
  IF NOT v_denied THEN RAISE EXCEPTION 'runtime_episode_insert_unexpectedly_succeeded'; END IF;

  v_denied := false;
  BEGIN
    INSERT INTO phase4_smsir.inbound_receipt_ledger (
      provider_name,provider_environment,provider_receive_id,source_endpoint,received_at,
      command_code,processing_status
    ) VALUES (
      'SMS.ir','sandbox',8198,'manual_test',clock_timestamp(),
      'stop_internal_opt_out','received'
    );
  EXCEPTION WHEN insufficient_privilege THEN
    v_denied := true;
  END;
  IF NOT v_denied THEN RAISE EXCEPTION 'runtime_inbox_insert_unexpectedly_succeeded'; END IF;

  v_denied := false;
  BEGIN
    UPDATE phase4_smsir.inbound_receipt_ledger
    SET processing_status='processed'
    WHERE provider_name='SMS.ir' AND provider_environment='sandbox' AND provider_receive_id=8103;
  EXCEPTION WHEN insufficient_privilege THEN
    v_denied := true;
  END;
  IF NOT v_denied THEN RAISE EXCEPTION 'runtime_inbox_update_unexpectedly_succeeded'; END IF;

  v_denied := false;
  BEGIN
    TRUNCATE TABLE phase4_smsir.inbound_suppression_event;
  EXCEPTION WHEN insufficient_privilege THEN
    v_denied := true;
  END;
  IF NOT v_denied THEN RAISE EXCEPTION 'runtime_event_truncate_unexpectedly_succeeded'; END IF;
END
$runtime_api_tests$;
RESET ROLE;

-- Audit can use neither the CI function nor token-bearing base-table SELECT.
SET ROLE phase4_smsir_audit;
DO $audit_denial_tests$
DECLARE
  v_denied BOOLEAN := false;
BEGIN
  IF pg_catalog.has_function_privilege(
       current_user,
       'phase4_smsir.record_unmatched_internal_stop_ci(text,text,bigint,text,text,boolean)',
       'EXECUTE'
     ) THEN
    RAISE EXCEPTION 'audit_function_execute_unexpectedly_present';
  END IF;

  BEGIN
    PERFORM count(*) FROM phase4_smsir.inbound_suppression_episode;
  EXCEPTION WHEN insufficient_privilege THEN
    v_denied := true;
  END;
  IF NOT v_denied THEN RAISE EXCEPTION 'audit_episode_select_unexpectedly_succeeded'; END IF;
END
$audit_denial_tests$;
RESET ROLE;

-- Reuse the exact Provider tuple after changing only its persisted source
-- projection. The processor must return a conflict, not treat it as replay.
BEGIN;
SET LOCAL ROLE phase4_smsir_owner;
UPDATE phase4_smsir.inbound_receipt_ledger
SET destination_line_reference='LINE-REF-CONFLICT'
WHERE provider_name='SMS.ir' AND provider_environment='sandbox' AND provider_receive_id=8101;
COMMIT;

SET ROLE phase4_smsir_runtime;
DO $provider_conflict_test$
DECLARE
  v_result JSONB;
BEGIN
  v_result := phase4_smsir.record_unmatched_internal_stop_ci(
    'SMS.ir','sandbox',8101,'ci-worker-a','CI-CLAIM-8101',false
  );
  IF v_result->>'status' <> 'provider_event_conflict' THEN
    RAISE EXCEPTION 'changed_provider_source_not_rejected_as_conflict';
  END IF;
END
$provider_conflict_test$;
RESET ROLE;

BEGIN;
SET LOCAL ROLE phase4_smsir_owner;
UPDATE phase4_smsir.inbound_receipt_ledger
SET destination_line_reference='LINE-REF-CI-01'
WHERE provider_name='SMS.ir' AND provider_environment='sandbox' AND provider_receive_id=8101;
UPDATE phase4_smsir.ci_retention_context SET hold_active=true WHERE policy_key='active';
COMMIT;

SET ROLE phase4_smsir_runtime;
DO $hold_denial_test$
DECLARE
  v_result JSONB;
BEGIN
  v_result := phase4_smsir.record_unmatched_internal_stop_ci(
    'SMS.ir','sandbox',8105,'ci-worker-e','CI-CLAIM-8105',false
  );
  IF v_result->>'status' <> 'policy_or_hold_unavailable' THEN
    RAISE EXCEPTION 'active_hold_was_not_fail_closed';
  END IF;
END
$hold_denial_test$;
RESET ROLE;

BEGIN;
SET LOCAL ROLE phase4_smsir_owner;
UPDATE phase4_smsir.ci_retention_context SET hold_active=false WHERE policy_key='active';
COMMIT;

-- Owner-only test checks and conflict/hold/failure assertions.
BEGIN;
SET LOCAL ROLE phase4_smsir_owner;

DO $owner_assertions$
DECLARE
  v_episode_count INTEGER;
  v_event_count INTEGER;
  v_active_count INTEGER;
  v_processed_count INTEGER;
  v_first_receive BIGINT;
  v_last_receive BIGINT;
  v_failpoint_status TEXT;
BEGIN
  SELECT count(*)::integer,
         count(*) FILTER (WHERE status='active')::integer
    INTO v_episode_count,v_active_count
  FROM phase4_smsir.inbound_suppression_episode
  WHERE business_id='BIZ-CI-STOP-01'
    AND suppression_scope='internal_stop'
    AND channel='sms'
    AND key_version='k-ci'
    AND recipient_token=repeat('a',64);

  SELECT count(*)::integer,
         min(first_provider_receive_id),
         max(last_provider_receive_id)
    INTO v_event_count,v_first_receive,v_last_receive
  FROM phase4_smsir.inbound_suppression_episode
  WHERE business_id='BIZ-CI-STOP-01'
    AND suppression_scope='internal_stop'
    AND channel='sms'
    AND key_version='k-ci'
    AND recipient_token=repeat('a',64);

  IF v_episode_count <> 1 OR v_active_count <> 1
     OR v_first_receive <> 8101 OR v_last_receive <> 8102 THEN
    RAISE EXCEPTION 'episode_reuse_or_first_last_projection_assertion_failed';
  END IF;

  SELECT count(*)::integer INTO v_event_count
  FROM phase4_smsir.inbound_suppression_event
  WHERE event_type='provider_stop_observed'
    AND provider_environment='sandbox'
    AND provider_receive_id IN (8101,8102);
  IF v_event_count <> 2 THEN RAISE EXCEPTION 'distinct_provider_events_not_appended'; END IF;

  SELECT count(*)::integer INTO v_processed_count
  FROM phase4_smsir.inbound_receipt_ledger
  WHERE provider_environment='sandbox'
    AND provider_receive_id IN (8101,8102)
    AND processing_status='processed'
    AND claim_token IS NULL AND claimed_by IS NULL AND claim_expires_at IS NULL;
  IF v_processed_count <> 2 THEN RAISE EXCEPTION 'inbox_not_atomically_finalized'; END IF;

  IF EXISTS (
    SELECT 1 FROM phase4_smsir.inbound_suppression_episode
    WHERE recipient_token IN (repeat('b',64),repeat('c',64),repeat('d',64))
  ) OR EXISTS (
    SELECT 1 FROM phase4_smsir.inbound_suppression_event
    WHERE provider_receive_id IN (8103,8104,8105)
  ) THEN
    RAISE EXCEPTION 'failpoint_or_scope_or_hold_created_partial_suppression_state';
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM phase4_smsir.inbound_receipt_ledger
    WHERE provider_environment='sandbox' AND provider_receive_id=8103
      AND processing_status='classified' AND claim_token='CI-CLAIM-8103'
  ) OR NOT EXISTS (
    SELECT 1 FROM phase4_smsir.inbound_receipt_ledger
    WHERE provider_environment='sandbox' AND provider_receive_id=8104
      AND processing_status='classified' AND claim_token='CI-CLAIM-8104'
  ) THEN
    RAISE EXCEPTION 'failed_processing_attempt_mutated_inbox';
  END IF;
END
$owner_assertions$;

-- Trigger-controlled binding deletion is permitted only inside this disposable
-- test transaction after every API/privilege assertion has completed.
DELETE FROM phase4_smsir.inbound_suppression_event
WHERE provider_environment='sandbox' AND provider_receive_id IN (8101,8102);
DELETE FROM phase4_smsir.inbound_suppression_episode
WHERE business_id='BIZ-CI-STOP-01';
DELETE FROM phase4_smsir.inbound_receipt_ledger
WHERE provider_environment='sandbox' AND provider_receive_id BETWEEN 8101 AND 8105;
DELETE FROM phase4_smsir.ci_retention_context WHERE policy_key='active';
ALTER TABLE phase4_smsir.installation_binding
  DISABLE TRIGGER installation_binding_no_row_mutation;
DELETE FROM phase4_smsir.installation_binding WHERE binding_key='business_id';
ALTER TABLE phase4_smsir.installation_binding
  ENABLE TRIGGER installation_binding_no_row_mutation;

COMMIT;

SELECT
  (SELECT count(*)::integer FROM phase4_smsir.installation_binding) AS residual_binding_rows,
  (SELECT count(*)::integer FROM phase4_smsir.ci_retention_context) AS residual_policy_rows,
  (SELECT count(*)::integer FROM phase4_smsir.inbound_receipt_ledger) AS residual_inbox_rows,
  (SELECT count(*)::integer FROM phase4_smsir.inbound_suppression_episode) AS residual_episode_rows,
  (SELECT count(*)::integer FROM phase4_smsir.inbound_suppression_event) AS residual_event_rows;
