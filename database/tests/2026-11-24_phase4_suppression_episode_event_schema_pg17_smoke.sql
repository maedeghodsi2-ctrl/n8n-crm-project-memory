-- Phase 4 suppression Episode/Event schema smoke test.
-- DISPOSABLE PostgreSQL 17 ONLY. Synthetic rows; every data test rolls back.
-- The test workflow creates throwaway roles/schema/database and applies the
-- separate storage draft there. Never point this script at crm_state.

BEGIN;
SET LOCAL ROLE phase4_smsir_owner;

DO $episode_schema_test$
DECLARE
  old_episode UUID;
  new_episode UUID;
  observed_receive_id TEXT;
  active_count INTEGER;
  history_count INTEGER;
  binding_read TEXT;
  binding_mutation_blocked BOOLEAN;
BEGIN
  INSERT INTO phase4_smsir.installation_binding (
    binding_key, business_id, binding_version, evidence_reference, provisioned_by
  ) VALUES (
    'business_id', 'BIZ-PG17-SYNTHETIC', 'test-v1', 'EVIDENCE-PG17-SYNTHETIC', 'CI-OWNER'
  );

  SELECT business_id INTO binding_read
  FROM phase4_smsir.installation_binding
  WHERE binding_key = 'business_id';

  IF binding_read <> 'BIZ-PG17-SYNTHETIC' THEN
    RAISE EXCEPTION 'installation_binding_exact_business_id_assertion_failed';
  END IF;

  binding_mutation_blocked := false;
  BEGIN
    UPDATE phase4_smsir.installation_binding
    SET business_id = 'BIZ-PG17-OVERRIDE'
    WHERE binding_key = 'business_id';
  EXCEPTION WHEN SQLSTATE '55000' THEN
    binding_mutation_blocked := true;
  END;
  IF NOT binding_mutation_blocked THEN
    RAISE EXCEPTION 'installation_binding_update_guard_failed';
  END IF;

  binding_mutation_blocked := false;
  BEGIN
    DELETE FROM phase4_smsir.installation_binding WHERE binding_key = 'business_id';
  EXCEPTION WHEN SQLSTATE '55000' THEN
    binding_mutation_blocked := true;
  END;
  IF NOT binding_mutation_blocked THEN
    RAISE EXCEPTION 'installation_binding_delete_guard_failed';
  END IF;

  binding_mutation_blocked := false;
  BEGIN
    TRUNCATE TABLE phase4_smsir.installation_binding;
  EXCEPTION WHEN SQLSTATE '55000' THEN
    binding_mutation_blocked := true;
  END;
  IF NOT binding_mutation_blocked THEN
    RAISE EXCEPTION 'installation_binding_truncate_guard_failed';
  END IF;
  INSERT INTO phase4_smsir.inbound_suppression_episode (
    business_id, suppression_scope, channel, key_version, recipient_token,
    effective_at,
    first_provider_name, first_provider_environment, first_provider_receive_id,
    first_source_endpoint, first_received_at, first_destination_line_reference,
    last_provider_name, last_provider_environment, last_provider_receive_id,
    last_source_endpoint, last_received_at, last_destination_line_reference
  ) VALUES (
    'BIZ-PG17-SYNTHETIC', 'internal_stop', 'sms', 'k1', repeat('a', 64),
    '2026-11-24T00:00:00Z',
    'SMS.ir', 'sandbox', 9223372036854775807,
    'manual_test', '2026-11-24T00:00:00Z', 'LINE-REF-PG17-01',
    'SMS.ir', 'sandbox', 9223372036854775807,
    'manual_test', '2026-11-24T00:00:00Z', 'LINE-REF-PG17-01'
  ) RETURNING suppression_id INTO old_episode;

  -- A second simultaneous active episode for the same logical key must fail.
  BEGIN
    INSERT INTO phase4_smsir.inbound_suppression_episode (
      business_id, suppression_scope, channel, key_version, recipient_token,
      effective_at,
      first_provider_name, first_provider_environment, first_provider_receive_id,
      first_source_endpoint, first_received_at, first_destination_line_reference,
      last_provider_name, last_provider_environment, last_provider_receive_id,
      last_source_endpoint, last_received_at, last_destination_line_reference
    ) VALUES (
      'BIZ-PG17-SYNTHETIC', 'internal_stop', 'sms', 'k1', repeat('a', 64),
      '2026-11-24T00:01:00Z',
      'SMS.ir', 'sandbox', 9223372036854775806,
      'manual_test', '2026-11-24T00:01:00Z', 'LINE-REF-PG17-01',
      'SMS.ir', 'sandbox', 9223372036854775806,
      'manual_test', '2026-11-24T00:01:00Z', 'LINE-REF-PG17-01'
    );
    RAISE EXCEPTION 'expected_partial_unique_active_episode_violation';
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;

  -- Prior non-active history remains, while a new active episode is allowed.
  UPDATE phase4_smsir.inbound_suppression_episode
  SET status = 'superseded', updated_at = now()
  WHERE suppression_id = old_episode AND status = 'active';

  IF NOT FOUND THEN
    RAISE EXCEPTION 'expected_old_episode_to_transition_in_test_fixture';
  END IF;

  INSERT INTO phase4_smsir.inbound_suppression_episode (
    business_id, suppression_scope, channel, key_version, recipient_token,
    effective_at,
    first_provider_name, first_provider_environment, first_provider_receive_id,
    first_source_endpoint, first_received_at, first_destination_line_reference,
    last_provider_name, last_provider_environment, last_provider_receive_id,
    last_source_endpoint, last_received_at, last_destination_line_reference
  ) VALUES (
    'BIZ-PG17-SYNTHETIC', 'internal_stop', 'sms', 'k1', repeat('a', 64),
    '2026-11-24T00:02:00Z',
    'SMS.ir', 'sandbox', 9223372036854775805,
    'manual_test', '2026-11-24T00:02:00Z', 'LINE-REF-PG17-02',
    'SMS.ir', 'sandbox', 9223372036854775805,
    'manual_test', '2026-11-24T00:02:00Z', 'LINE-REF-PG17-02'
  ) RETURNING suppression_id INTO new_episode;

  INSERT INTO phase4_smsir.inbound_suppression_event (
    suppression_id, event_type, provider_name, provider_environment,
    provider_receive_id, source_endpoint, destination_line_reference, received_at
  ) VALUES (
    new_episode, 'provider_stop_observed', 'SMS.ir', 'sandbox',
    9223372036854775807, 'manual_test', 'LINE-REF-PG17-02',
    '2026-11-24T00:02:00Z'
  );

  -- Same provider source tuple cannot create a second event.
  BEGIN
    INSERT INTO phase4_smsir.inbound_suppression_event (
      suppression_id, event_type, provider_name, provider_environment,
      provider_receive_id, source_endpoint, destination_line_reference, received_at
    ) VALUES (
      new_episode, 'provider_stop_observed', 'SMS.ir', 'sandbox',
      9223372036854775807, 'manual_test', 'LINE-REF-PG17-02',
      '2026-11-24T00:02:00Z'
    );
    RAISE EXCEPTION 'expected_provider_event_source_unique_violation';
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;

  INSERT INTO phase4_smsir.inbound_suppression_event (
    suppression_id, event_type, operation_id, previous_status, resulting_status,
    actor_id, actor_class, reason_code, evidence_reference,
    lifecycle_policy_reference, hold_evaluation_reference,
    hold_checked, hold_active, effective_at
  ) VALUES (
    old_episode, 'lifecycle_transition', gen_random_uuid(), 'active', 'superseded',
    'CI-OWNER', 'ci_test_operator', 'synthetic_reactivation',
    'EVIDENCE-CI-001', 'POLICY-CI-v1', 'HOLD-CHECK-CI-001',
    true, false, '2026-11-24T00:03:00Z'
  );

  SELECT count(*)::integer
    INTO active_count
  FROM phase4_smsir.inbound_suppression_episode
  WHERE business_id = 'BIZ-PG17-SYNTHETIC'
    AND suppression_scope = 'internal_stop'
    AND channel = 'sms'
    AND key_version = 'k1'
    AND recipient_token = repeat('a', 64)
    AND status = 'active';

  SELECT count(*)::integer
    INTO history_count
  FROM phase4_smsir.inbound_suppression_episode
  WHERE business_id = 'BIZ-PG17-SYNTHETIC'
    AND suppression_scope = 'internal_stop'
    AND channel = 'sms'
    AND key_version = 'k1'
    AND recipient_token = repeat('a', 64);

  IF active_count <> 1 OR history_count <> 2 THEN
    RAISE EXCEPTION 'episode_history_or_active_index_assertion_failed';
  END IF;

  SELECT first_provider_receive_id::text
    INTO observed_receive_id
  FROM phase4_smsir.inbound_suppression_episode
  WHERE suppression_id = new_episode;

  IF observed_receive_id <> '9223372036854775805' THEN
    RAISE EXCEPTION 'BIGINT_receive_id_precision_assertion_failed';
  END IF;

  -- Partial retention policy tuples must fail the CHECK constraint.
  BEGIN
    INSERT INTO phase4_smsir.inbound_suppression_episode (
      business_id, suppression_scope, channel, key_version, recipient_token,
      effective_at, retain_until,
      first_provider_name, first_provider_environment, first_provider_receive_id,
      first_source_endpoint, first_received_at, first_destination_line_reference,
      last_provider_name, last_provider_environment, last_provider_receive_id,
      last_source_endpoint, last_received_at, last_destination_line_reference
    ) VALUES (
      'BIZ-PG17-SYNTHETIC-2', 'internal_stop', 'sms', 'k1', repeat('b', 64),
      now(), now() + interval '1 day',
      'SMS.ir', 'sandbox', 100,
      'manual_test', now(), 'LINE-REF-PG17-03',
      'SMS.ir', 'sandbox', 100,
      'manual_test', now(), 'LINE-REF-PG17-03'
    );
    RAISE EXCEPTION 'expected_incomplete_retention_tuple_check_violation';
  EXCEPTION WHEN check_violation THEN
    NULL;
  END;

  -- PostgreSQL BIGINT overflow must be rejected at the cast boundary.
  BEGIN
    PERFORM '9223372036854775808'::bigint;
    RAISE EXCEPTION 'expected_bigint_overflow';
  EXCEPTION WHEN numeric_value_out_of_range THEN
    NULL;
  END;
END
$episode_schema_test$;

ROLLBACK;

-- Runtime/Audit receive schema USAGE only in this disposable test so we can
-- prove their lack of direct base-table privileges after the new objects exist.
BEGIN;
GRANT USAGE ON SCHEMA phase4_smsir TO phase4_smsir_runtime, phase4_smsir_audit;
SET LOCAL ROLE phase4_smsir_runtime;

DO $runtime_deny_test$
BEGIN
  IF has_table_privilege(current_user, 'phase4_smsir.installation_binding', 'SELECT')
     OR has_table_privilege(current_user, 'phase4_smsir.installation_binding', 'INSERT')
     OR has_table_privilege(current_user, 'phase4_smsir.installation_binding', 'UPDATE')
     OR has_table_privilege(current_user, 'phase4_smsir.installation_binding', 'DELETE')
     OR has_table_privilege(current_user, 'phase4_smsir.installation_binding', 'TRUNCATE')
     OR has_table_privilege(current_user, 'phase4_smsir.inbound_suppression_episode', 'INSERT')
     OR has_table_privilege(current_user, 'phase4_smsir.inbound_suppression_episode', 'UPDATE')
     OR has_table_privilege(current_user, 'phase4_smsir.inbound_suppression_episode', 'DELETE')
     OR has_table_privilege(current_user, 'phase4_smsir.inbound_suppression_episode', 'TRUNCATE')
     OR has_table_privilege(current_user, 'phase4_smsir.inbound_suppression_event', 'INSERT')
     OR has_table_privilege(current_user, 'phase4_smsir.inbound_suppression_event', 'UPDATE')
     OR has_table_privilege(current_user, 'phase4_smsir.inbound_suppression_event', 'DELETE')
     OR has_table_privilege(current_user, 'phase4_smsir.inbound_suppression_event', 'TRUNCATE') THEN
    RAISE EXCEPTION 'runtime_direct_dml_privilege_unexpectedly_present';
  END IF;

  BEGIN
    INSERT INTO phase4_smsir.inbound_suppression_event (suppression_id, event_type)
    SELECT suppression_id, 'provider_stop_observed'
    FROM phase4_smsir.inbound_suppression_episode
    LIMIT 1;
    RAISE EXCEPTION 'runtime_direct_insert_unexpectedly_succeeded';
  EXCEPTION WHEN insufficient_privilege THEN
    NULL;
  END;

  BEGIN
    UPDATE phase4_smsir.inbound_suppression_episode SET status = 'superseded';
    RAISE EXCEPTION 'runtime_direct_update_unexpectedly_succeeded';
  EXCEPTION WHEN insufficient_privilege THEN
    NULL;
  END;

  BEGIN
    DELETE FROM phase4_smsir.inbound_suppression_event;
    RAISE EXCEPTION 'runtime_direct_delete_unexpectedly_succeeded';
  EXCEPTION WHEN insufficient_privilege THEN
    NULL;
  END;

  BEGIN
    EXECUTE 'TRUNCATE TABLE phase4_smsir.inbound_suppression_episode';
    RAISE EXCEPTION 'runtime_direct_episode_truncate_unexpectedly_succeeded';
  EXCEPTION WHEN insufficient_privilege THEN
    NULL;
  END;

  BEGIN
    EXECUTE 'TRUNCATE TABLE phase4_smsir.inbound_suppression_event';
    RAISE EXCEPTION 'runtime_direct_event_truncate_unexpectedly_succeeded';
  EXCEPTION WHEN insufficient_privilege THEN
    NULL;
  END;
END
$runtime_deny_test$;
ROLLBACK;

BEGIN;
GRANT USAGE ON SCHEMA phase4_smsir TO phase4_smsir_audit;
SET LOCAL ROLE phase4_smsir_audit;

DO $audit_deny_test$
BEGIN
  IF has_table_privilege(current_user, 'phase4_smsir.installation_binding', 'SELECT')
     OR has_table_privilege(current_user, 'phase4_smsir.installation_binding', 'INSERT')
     OR has_table_privilege(current_user, 'phase4_smsir.installation_binding', 'UPDATE')
     OR has_table_privilege(current_user, 'phase4_smsir.installation_binding', 'DELETE')
     OR has_table_privilege(current_user, 'phase4_smsir.installation_binding', 'TRUNCATE')
     OR has_table_privilege(current_user, 'phase4_smsir.inbound_suppression_episode', 'SELECT')
     OR has_table_privilege(current_user, 'phase4_smsir.inbound_suppression_episode', 'INSERT')
     OR has_table_privilege(current_user, 'phase4_smsir.inbound_suppression_episode', 'UPDATE')
     OR has_table_privilege(current_user, 'phase4_smsir.inbound_suppression_episode', 'DELETE')
     OR has_table_privilege(current_user, 'phase4_smsir.inbound_suppression_episode', 'TRUNCATE')
     OR has_table_privilege(current_user, 'phase4_smsir.inbound_suppression_event', 'SELECT')
     OR has_table_privilege(current_user, 'phase4_smsir.inbound_suppression_event', 'INSERT')
     OR has_table_privilege(current_user, 'phase4_smsir.inbound_suppression_event', 'UPDATE')
     OR has_table_privilege(current_user, 'phase4_smsir.inbound_suppression_event', 'DELETE')
     OR has_table_privilege(current_user, 'phase4_smsir.inbound_suppression_event', 'TRUNCATE') THEN
    RAISE EXCEPTION 'audit_base_table_privilege_unexpectedly_present';
  END IF;

  BEGIN
    PERFORM count(*) FROM phase4_smsir.inbound_suppression_event;
    RAISE EXCEPTION 'audit_direct_select_unexpectedly_succeeded';
  EXCEPTION WHEN insufficient_privilege THEN
    NULL;
  END;

  BEGIN
    UPDATE phase4_smsir.inbound_suppression_episode SET status = 'superseded';
    RAISE EXCEPTION 'audit_direct_update_unexpectedly_succeeded';
  EXCEPTION WHEN insufficient_privilege THEN
    NULL;
  END;

  BEGIN
    DELETE FROM phase4_smsir.inbound_suppression_event;
    RAISE EXCEPTION 'audit_direct_delete_unexpectedly_succeeded';
  EXCEPTION WHEN insufficient_privilege THEN
    NULL;
  END;

  BEGIN
    EXECUTE 'TRUNCATE TABLE phase4_smsir.inbound_suppression_event';
    RAISE EXCEPTION 'audit_direct_event_truncate_unexpectedly_succeeded';
  EXCEPTION WHEN insufficient_privilege THEN
    NULL;
  END;
END
$audit_deny_test$;
ROLLBACK;

-- Final read-only verification as disposable postgres administrator.
SELECT
  (SELECT count(*)::integer FROM phase4_smsir.installation_binding) AS residual_installation_binding_rows,
  (SELECT count(*)::integer FROM phase4_smsir.inbound_suppression_episode) AS residual_episode_rows,
  (SELECT count(*)::integer FROM phase4_smsir.inbound_suppression_event) AS residual_event_rows;
