-- CI-ONLY PROTOTYPE — PostgreSQL 17 disposable container ONLY.
-- NEVER apply to operational crm_state or any persistent database.
-- This is a test-only SECURITY DEFINER function with a synthetic retention
-- context and an injected rollback failpoint. It is not a production API.
-- The workflow creates the NOLOGIN owner/runtime/audit roles and applies the
-- storage draft + minimal Inbox clone before executing this file.

DO $prototype_preflight$
BEGIN
  IF current_user <> 'phase4_smsir_owner' THEN
    RAISE EXCEPTION 'CI prototype must be installed as phase4_smsir_owner';
  END IF;
  IF current_setting('phase4.allow_ephemeral_schema_smoke', true) IS DISTINCT FROM 'yes' THEN
    RAISE EXCEPTION 'CI prototype requires the explicit ephemeral-schema session marker';
  END IF;
  IF to_regclass('phase4_smsir.inbound_receipt_ledger') IS NULL
     OR to_regclass('phase4_smsir.inbound_suppression_episode') IS NULL
     OR to_regclass('phase4_smsir.inbound_suppression_event') IS NULL
     OR to_regclass('phase4_smsir.installation_binding') IS NULL THEN
    RAISE EXCEPTION 'Required CI fixture tables are absent';
  END IF;
END
$prototype_preflight$;

CREATE TABLE phase4_smsir.ci_retention_context (
  policy_key TEXT PRIMARY KEY CHECK (policy_key = 'active'),
  policy_id TEXT NOT NULL CHECK (NULLIF(btrim(policy_id), '') IS NOT NULL),
  policy_version TEXT NOT NULL CHECK (NULLIF(btrim(policy_version), '') IS NOT NULL),
  retain_for INTERVAL NOT NULL CHECK (retain_for > interval '0 seconds'),
  approved BOOLEAN NOT NULL,
  hold_checked BOOLEAN NOT NULL,
  hold_active BOOLEAN NOT NULL,
  refresh_on_repeat BOOLEAN NOT NULL,
  pause_after_key_lock BOOLEAN NOT NULL DEFAULT false
);

REVOKE ALL PRIVILEGES ON TABLE phase4_smsir.ci_retention_context
  FROM PUBLIC, phase4_smsir_runtime, phase4_smsir_audit;

CREATE FUNCTION phase4_smsir.record_unmatched_internal_stop_ci(
  p_provider_name TEXT,
  p_provider_environment TEXT,
  p_provider_receive_id BIGINT,
  p_worker_id TEXT,
  p_claim_token TEXT,
  p_fail_after_event BOOLEAN DEFAULT false
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog
AS $record_stop_ci$
DECLARE
  v_inbox phase4_smsir.inbound_receipt_ledger%ROWTYPE;
  v_episode phase4_smsir.inbound_suppression_episode%ROWTYPE;
  v_event phase4_smsir.inbound_suppression_event%ROWTYPE;
  v_policy phase4_smsir.ci_retention_context%ROWTYPE;
  v_binding_business_id TEXT;
  v_event_found BOOLEAN := false;
  v_now TIMESTAMPTZ;
  v_active_count INTEGER;
  v_event_count INTEGER;
  v_rows INTEGER;
  v_episode_created BOOLEAN := false;
  v_result_status TEXT;
  v_provider_lock_key BIGINT;
  v_logical_lock_key BIGINT;
BEGIN
  IF p_provider_name IS DISTINCT FROM 'SMS.ir'
     OR p_provider_environment IS NULL
     OR p_provider_environment NOT IN ('sandbox','production')
     OR p_provider_receive_id IS NULL OR p_provider_receive_id <= 0 THEN
    RETURN pg_catalog.jsonb_build_object('status','invalid_provider_key');
  END IF;

  SELECT i.*
    INTO v_inbox
  FROM phase4_smsir.inbound_receipt_ledger AS i
  WHERE i.provider_name = p_provider_name
    AND i.provider_environment = p_provider_environment
    AND i.provider_receive_id = p_provider_receive_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RETURN pg_catalog.jsonb_build_object('status','receipt_not_found');
  END IF;

  IF v_inbox.command_code IS DISTINCT FROM 'stop_internal_opt_out'
     OR v_inbox.suppression_scope IS DISTINCT FROM 'internal_stop'
     OR v_inbox.recipient_token IS NULL
     OR pg_catalog.length(v_inbox.recipient_token) <> 64
     OR v_inbox.recipient_token ~ '[^0-9a-f]'
     OR NULLIF(pg_catalog.btrim(v_inbox.key_version),'') IS NULL
     OR NULLIF(pg_catalog.btrim(v_inbox.destination_line_reference),'') IS NULL
     OR NULLIF(pg_catalog.btrim(v_inbox.business_id),'') IS NULL
     OR v_inbox.customer_id IS NOT NULL
     OR v_inbox.sender_reference IS NOT NULL
     OR v_inbox.consent_record_id IS NOT NULL
     OR v_inbox.permission_source_system IS NOT NULL
     OR v_inbox.permission_source_record_id IS NOT NULL THEN
    RETURN pg_catalog.jsonb_build_object('status','invalid_suppression_receipt');
  END IF;

  SELECT b.business_id
    INTO v_binding_business_id
  FROM phase4_smsir.installation_binding AS b
  WHERE b.binding_key = 'business_id';

  IF NOT FOUND OR NULLIF(pg_catalog.btrim(v_binding_business_id),'') IS NULL
     OR v_inbox.business_id <> v_binding_business_id THEN
    RETURN pg_catalog.jsonb_build_object('status','installation_scope_mismatch');
  END IF;

  -- Provider-source lock is acquired after the common Inbox row lock.
  v_provider_lock_key := pg_catalog.hashtextextended(
    'provider|' || p_provider_name || '|' || p_provider_environment || '|' ||
    p_provider_receive_id::text, 0
  );
  PERFORM pg_catalog.pg_advisory_xact_lock(v_provider_lock_key);

  SELECT e.*
    INTO v_event
  FROM phase4_smsir.inbound_suppression_event AS e
  WHERE e.event_type = 'provider_stop_observed'
    AND e.provider_name = p_provider_name
    AND e.provider_environment = p_provider_environment
    AND e.provider_receive_id = p_provider_receive_id
  FOR UPDATE;
  v_event_found := FOUND;

  IF v_event_found THEN
    SELECT p.*
      INTO v_episode
    FROM phase4_smsir.inbound_suppression_episode AS p
    WHERE p.suppression_id = v_event.suppression_id;

    IF NOT FOUND THEN
      RETURN pg_catalog.jsonb_build_object('status','ledger_invariant_violation');
    END IF;

    IF v_event.source_endpoint IS DISTINCT FROM v_inbox.source_endpoint
       OR v_event.received_at IS DISTINCT FROM v_inbox.received_at
       OR v_event.destination_line_reference IS DISTINCT FROM v_inbox.destination_line_reference
       OR v_episode.business_id IS DISTINCT FROM v_inbox.business_id
       OR v_episode.suppression_scope IS DISTINCT FROM v_inbox.suppression_scope
       OR v_episode.channel IS DISTINCT FROM 'sms'
       OR v_episode.key_version IS DISTINCT FROM v_inbox.key_version
       OR v_episode.recipient_token IS DISTINCT FROM v_inbox.recipient_token THEN
      RETURN pg_catalog.jsonb_build_object('status','provider_event_conflict');
    END IF;

    IF v_inbox.processing_status = 'processed'
       AND v_inbox.claim_token IS NULL
       AND v_inbox.claimed_by IS NULL
       AND v_inbox.claim_expires_at IS NULL THEN
      RETURN pg_catalog.jsonb_build_object(
        'status','duplicate_noop',
        'suppression_id',v_episode.suppression_id
      );
    END IF;

    IF v_inbox.processing_status <> 'classified'
       OR p_claim_token IS NULL
       OR v_inbox.claim_token IS DISTINCT FROM p_claim_token
       OR NULLIF(pg_catalog.btrim(p_worker_id),'') IS NULL
       OR v_inbox.claimed_by IS DISTINCT FROM p_worker_id
       OR v_inbox.claim_expires_at IS NULL
       OR v_inbox.claim_expires_at <= pg_catalog.clock_timestamp() THEN
      RETURN pg_catalog.jsonb_build_object('status','claim_lost_or_expired');
    END IF;

    UPDATE phase4_smsir.inbound_receipt_ledger
    SET processing_status = 'processed',
        processed_at = pg_catalog.clock_timestamp(),
        claim_token = NULL,
        claimed_by = NULL,
        claim_expires_at = NULL,
        last_error_code = NULL,
        last_updated_at = pg_catalog.clock_timestamp()
    WHERE provider_name = p_provider_name
      AND provider_environment = p_provider_environment
      AND provider_receive_id = p_provider_receive_id
      AND processing_status = 'classified'
      AND claim_token = p_claim_token
      AND claimed_by = p_worker_id
      AND claim_expires_at > pg_catalog.clock_timestamp();

    GET DIAGNOSTICS v_rows = ROW_COUNT;
    IF v_rows <> 1 THEN
      RAISE EXCEPTION 'ci_duplicate_replay_finalize_invariant_failed';
    END IF;

    RETURN pg_catalog.jsonb_build_object(
      'status','duplicate_noop',
      'suppression_id',v_episode.suppression_id
    );
  END IF;

  -- A newly claimed write must prove the current live claim after the row lock.
  IF v_inbox.processing_status <> 'classified'
     OR p_claim_token IS NULL
     OR v_inbox.claim_token IS DISTINCT FROM p_claim_token
     OR NULLIF(pg_catalog.btrim(p_worker_id),'') IS NULL
     OR v_inbox.claimed_by IS DISTINCT FROM p_worker_id
     OR v_inbox.claim_expires_at IS NULL
     OR v_inbox.claim_expires_at <= pg_catalog.clock_timestamp() THEN
    RETURN pg_catalog.jsonb_build_object('status','claim_lost_or_expired');
  END IF;

  -- This policy context is a CI fixture only. It is not the real retention API.
  SELECT p.*
    INTO v_policy
  FROM phase4_smsir.ci_retention_context AS p
  WHERE p.policy_key = 'active'
  FOR SHARE;

  IF NOT FOUND
     OR v_policy.approved IS DISTINCT FROM true
     OR v_policy.hold_checked IS DISTINCT FROM true
     OR v_policy.hold_active IS DISTINCT FROM false
     OR v_policy.retain_for IS NULL
     OR v_policy.retain_for <= interval '0 seconds' THEN
    RETURN pg_catalog.jsonb_build_object('status','policy_or_hold_unavailable');
  END IF;

  -- Logical lock serializes different Provider Receive IDs for the same STOP key.
  v_logical_lock_key := pg_catalog.hashtextextended(
    'logical|' || v_inbox.business_id || '|internal_stop|sms|' ||
    v_inbox.key_version || '|' || v_inbox.recipient_token, 0
  );
  PERFORM pg_catalog.pg_advisory_xact_lock(v_logical_lock_key);

  -- Deterministic concurrency barrier; enabled only by the disposable CI fixture.
  IF v_policy.pause_after_key_lock THEN
    PERFORM pg_catalog.pg_sleep(3);
  END IF;

  SELECT p.*
    INTO v_episode
  FROM phase4_smsir.inbound_suppression_episode AS p
  WHERE p.business_id = v_inbox.business_id
    AND p.suppression_scope = v_inbox.suppression_scope
    AND p.channel = 'sms'
    AND p.key_version = v_inbox.key_version
    AND p.recipient_token = v_inbox.recipient_token
    AND p.status = 'active'
  FOR UPDATE;

  v_now := pg_catalog.clock_timestamp();

  IF NOT FOUND THEN
    INSERT INTO phase4_smsir.inbound_suppression_episode (
      business_id, suppression_scope, channel, key_version, recipient_token,
      status, effective_at,
      retain_until, retention_policy_id, retention_policy_version,
      retention_clock_started_at,
      first_provider_name, first_provider_environment, first_provider_receive_id,
      first_source_endpoint, first_received_at, first_destination_line_reference,
      last_provider_name, last_provider_environment, last_provider_receive_id,
      last_source_endpoint, last_received_at, last_destination_line_reference,
      created_at, updated_at
    ) VALUES (
      v_inbox.business_id, v_inbox.suppression_scope, 'sms',
      v_inbox.key_version, v_inbox.recipient_token,
      'active', v_now,
      v_now + v_policy.retain_for, v_policy.policy_id, v_policy.policy_version,
      v_now,
      p_provider_name, p_provider_environment, p_provider_receive_id,
      v_inbox.source_endpoint, v_inbox.received_at, v_inbox.destination_line_reference,
      p_provider_name, p_provider_environment, p_provider_receive_id,
      v_inbox.source_endpoint, v_inbox.received_at, v_inbox.destination_line_reference,
      v_now, v_now
    )
    RETURNING * INTO v_episode;
    v_episode_created := true;
    v_result_status := 'processed_new_episode';
  ELSE
    UPDATE phase4_smsir.inbound_suppression_episode
    SET last_provider_name = p_provider_name,
        last_provider_environment = p_provider_environment,
        last_provider_receive_id = p_provider_receive_id,
        last_source_endpoint = v_inbox.source_endpoint,
        last_received_at = v_inbox.received_at,
        last_destination_line_reference = v_inbox.destination_line_reference,
        retain_until = CASE WHEN v_policy.refresh_on_repeat
                            THEN v_now + v_policy.retain_for ELSE retain_until END,
        retention_policy_id = CASE WHEN v_policy.refresh_on_repeat
                                    THEN v_policy.policy_id ELSE retention_policy_id END,
        retention_policy_version = CASE WHEN v_policy.refresh_on_repeat
                                         THEN v_policy.policy_version ELSE retention_policy_version END,
        retention_clock_started_at = CASE WHEN v_policy.refresh_on_repeat
                                           THEN v_now ELSE retention_clock_started_at END,
        updated_at = v_now
    WHERE suppression_id = v_episode.suppression_id
      AND status = 'active'
    RETURNING * INTO v_episode;

    IF NOT FOUND THEN
      RAISE EXCEPTION 'ci_active_episode_update_invariant_failed';
    END IF;
    v_result_status := 'processed_existing_active_episode';
  END IF;

  INSERT INTO phase4_smsir.inbound_suppression_event (
    suppression_id, event_type,
    provider_name, provider_environment, provider_receive_id,
    source_endpoint, destination_line_reference, received_at
  ) VALUES (
    v_episode.suppression_id, 'provider_stop_observed',
    p_provider_name, p_provider_environment, p_provider_receive_id,
    v_inbox.source_endpoint, v_inbox.destination_line_reference, v_inbox.received_at
  )
  RETURNING * INTO v_event;

  IF p_fail_after_event THEN
    RAISE EXCEPTION 'ci_failpoint_after_event_before_inbox_finalize'
      USING ERRCODE = 'PZ001';
  END IF;

  SELECT pg_catalog.count(*)::integer
    INTO v_active_count
  FROM phase4_smsir.inbound_suppression_episode AS p
  WHERE p.business_id = v_inbox.business_id
    AND p.suppression_scope = v_inbox.suppression_scope
    AND p.channel = 'sms'
    AND p.key_version = v_inbox.key_version
    AND p.recipient_token = v_inbox.recipient_token
    AND p.status = 'active';

  SELECT pg_catalog.count(*)::integer
    INTO v_event_count
  FROM phase4_smsir.inbound_suppression_event AS e
  WHERE e.event_type = 'provider_stop_observed'
    AND e.provider_name = p_provider_name
    AND e.provider_environment = p_provider_environment
    AND e.provider_receive_id = p_provider_receive_id
    AND e.suppression_id = v_episode.suppression_id;

  IF v_active_count <> 1 OR v_event_count <> 1 THEN
    RAISE EXCEPTION 'ci_episode_event_readback_invariant_failed';
  END IF;

  UPDATE phase4_smsir.inbound_receipt_ledger
  SET processing_status = 'processed',
      processed_at = pg_catalog.clock_timestamp(),
      claim_token = NULL,
      claimed_by = NULL,
      claim_expires_at = NULL,
      last_error_code = NULL,
      last_updated_at = pg_catalog.clock_timestamp()
  WHERE provider_name = p_provider_name
    AND provider_environment = p_provider_environment
    AND provider_receive_id = p_provider_receive_id
    AND processing_status = 'classified'
    AND claim_token = p_claim_token
    AND claimed_by = p_worker_id
    AND claim_expires_at > pg_catalog.clock_timestamp();

  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'ci_inbox_finalize_invariant_failed';
  END IF;

  RETURN pg_catalog.jsonb_build_object(
    'status', v_result_status,
    'suppression_id', v_episode.suppression_id,
    'event_id', v_event.event_id,
    'episode_created', v_episode_created
  );
END
$record_stop_ci$;

REVOKE ALL PRIVILEGES
  ON FUNCTION phase4_smsir.record_unmatched_internal_stop_ci(TEXT,TEXT,BIGINT,TEXT,TEXT,BOOLEAN)
  FROM PUBLIC, phase4_smsir_audit, phase4_smsir_runtime;

GRANT USAGE ON SCHEMA phase4_smsir TO phase4_smsir_runtime, phase4_smsir_audit;
GRANT EXECUTE
  ON FUNCTION phase4_smsir.record_unmatched_internal_stop_ci(TEXT,TEXT,BIGINT,TEXT,TEXT,BOOLEAN)
  TO phase4_smsir_runtime;

COMMENT ON FUNCTION phase4_smsir.record_unmatched_internal_stop_ci(TEXT,TEXT,BIGINT,TEXT,TEXT,BOOLEAN) IS
  'CI-only PostgreSQL 17 prototype. Synthetic policy context and failure hook; never deploy as the production Phase 4 API.';

     OR NULLIF(pg_catalog.btrim(v_inbox.key_version),'') IS NULL
     OR NULLIF(pg_catalog.btrim(v_inbox.destination_line_reference),'') IS NULL
     OR NULLIF(pg_catalog.btrim(v_inbox.business_id),'') IS NULL
     OR v_inbox.customer_id IS NOT NULL
     OR v_inbox.sender_reference IS NOT NULL
     OR v_inbox.consent_record_id IS NOT NULL
     OR v_inbox.permission_source_system IS NOT NULL
     OR v_inbox.permission_source_record_id IS NOT NULL THEN
    RETURN pg_catalog.jsonb_build_object('status','invalid_suppression_receipt');
  END IF;

  SELECT b.business_id
    INTO v_binding_business_id
  FROM phase4_smsir.installation_binding AS b
  WHERE b.binding_key = 'business_id';

  IF NOT FOUND OR NULLIF(pg_catalog.btrim(v_binding_business_id),'') IS NULL
     OR v_inbox.business_id <> v_binding_business_id THEN
    RETURN pg_catalog.jsonb_build_object('status','installation_scope_mismatch');
  END IF;

  -- Provider-source lock is acquired after the common Inbox row lock.
  v_provider_lock_key := pg_catalog.hashtextextended(
    'provider|' || p_provider_name || '|' || p_provider_environment || '|' ||
    p_provider_receive_id::text, 0
  );
  PERFORM pg_catalog.pg_advisory_xact_lock(v_provider_lock_key);

  SELECT e.*
    INTO v_event
  FROM phase4_smsir.inbound_suppression_event AS e
  WHERE e.event_type = 'provider_stop_observed'
    AND e.provider_name = p_provider_name
    AND e.provider_environment = p_provider_environment
    AND e.provider_receive_id = p_provider_receive_id
  FOR UPDATE;
  v_event_found := FOUND;

  IF v_event_found THEN
    SELECT p.*
      INTO v_episode
    FROM phase4_smsir.inbound_suppression_episode AS p
    WHERE p.suppression_id = v_event.suppression_id;

    IF NOT FOUND THEN
      RETURN pg_catalog.jsonb_build_object('status','ledger_invariant_violation');
    END IF;

    IF v_event.source_endpoint IS DISTINCT FROM v_inbox.source_endpoint
       OR v_event.received_at IS DISTINCT FROM v_inbox.received_at
       OR v_event.destination_line_reference IS DISTINCT FROM v_inbox.destination_line_reference
       OR v_episode.business_id IS DISTINCT FROM v_inbox.business_id
       OR v_episode.suppression_scope IS DISTINCT FROM v_inbox.suppression_scope
       OR v_episode.channel IS DISTINCT FROM 'sms'
       OR v_episode.key_version IS DISTINCT FROM v_inbox.key_version
       OR v_episode.recipient_token IS DISTINCT FROM v_inbox.recipient_token THEN
      RETURN pg_catalog.jsonb_build_object('status','provider_event_conflict');
    END IF;

    IF v_inbox.processing_status = 'processed'
       AND v_inbox.claim_token IS NULL
       AND v_inbox.claimed_by IS NULL
       AND v_inbox.claim_expires_at IS NULL THEN
      RETURN pg_catalog.jsonb_build_object(
        'status','duplicate_noop',
        'suppression_id',v_episode.suppression_id
      );
    END IF;

    IF v_inbox.processing_status <> 'classified'
       OR p_claim_token IS NULL
       OR v_inbox.claim_token IS DISTINCT FROM p_claim_token
       OR NULLIF(pg_catalog.btrim(p_worker_id),'') IS NULL
       OR v_inbox.claimed_by IS DISTINCT FROM p_worker_id
       OR v_inbox.claim_expires_at IS NULL
       OR v_inbox.claim_expires_at <= pg_catalog.clock_timestamp() THEN
      RETURN pg_catalog.jsonb_build_object('status','claim_lost_or_expired');
    END IF;

    UPDATE phase4_smsir.inbound_receipt_ledger
    SET processing_status = 'processed',
        processed_at = pg_catalog.clock_timestamp(),
        claim_token = NULL,
        claimed_by = NULL,
        claim_expires_at = NULL,
        last_error_code = NULL,
        last_updated_at = pg_catalog.clock_timestamp()
    WHERE provider_name = p_provider_name
      AND provider_environment = p_provider_environment
      AND provider_receive_id = p_provider_receive_id
      AND processing_status = 'classified'
      AND claim_token = p_claim_token
      AND claimed_by = p_worker_id
      AND claim_expires_at > pg_catalog.clock_timestamp();

    GET DIAGNOSTICS v_rows = ROW_COUNT;
    IF v_rows <> 1 THEN
      RAISE EXCEPTION 'ci_duplicate_replay_finalize_invariant_failed';
    END IF;

    RETURN pg_catalog.jsonb_build_object(
      'status','duplicate_noop',
      'suppression_id',v_episode.suppression_id
    );
  END IF;

  -- A newly claimed write must prove the current live claim after the row lock.
  IF v_inbox.processing_status <> 'classified'
     OR p_claim_token IS NULL
     OR v_inbox.claim_token IS DISTINCT FROM p_claim_token
     OR NULLIF(pg_catalog.btrim(p_worker_id),'') IS NULL
     OR v_inbox.claimed_by IS DISTINCT FROM p_worker_id
     OR v_inbox.claim_expires_at IS NULL
     OR v_inbox.claim_expires_at <= pg_catalog.clock_timestamp() THEN
    RETURN pg_catalog.jsonb_build_object('status','claim_lost_or_expired');
  END IF;

  -- This policy context is a CI fixture only. It is not the real retention API.
  SELECT p.*
    INTO v_policy
  FROM phase4_smsir.ci_retention_context AS p
  WHERE p.policy_key = 'active'
  FOR SHARE;

  IF NOT FOUND
     OR v_policy.approved IS DISTINCT FROM true
     OR v_policy.hold_checked IS DISTINCT FROM true
     OR v_policy.hold_active IS DISTINCT FROM false
     OR v_policy.retain_for IS NULL
     OR v_policy.retain_for <= interval '0 seconds' THEN
    RETURN pg_catalog.jsonb_build_object('status','policy_or_hold_unavailable');
  END IF;

  -- Logical lock serializes different Provider Receive IDs for the same STOP key.
  v_logical_lock_key := pg_catalog.hashtextextended(
    'logical|' || v_inbox.business_id || '|internal_stop|sms|' ||
    v_inbox.key_version || '|' || v_inbox.recipient_token, 0
  );
  PERFORM pg_catalog.pg_advisory_xact_lock(v_logical_lock_key);

  -- Deterministic concurrency barrier; enabled only by the disposable CI fixture.
  IF v_policy.pause_after_key_lock THEN
    PERFORM pg_catalog.pg_sleep(3);
  END IF;

  SELECT p.*
    INTO v_episode
  FROM phase4_smsir.inbound_suppression_episode AS p
  WHERE p.business_id = v_inbox.business_id
    AND p.suppression_scope = v_inbox.suppression_scope
    AND p.channel = 'sms'
    AND p.key_version = v_inbox.key_version
    AND p.recipient_token = v_inbox.recipient_token
    AND p.status = 'active'
  FOR UPDATE;

  v_now := pg_catalog.clock_timestamp();

  IF NOT FOUND THEN
    INSERT INTO phase4_smsir.inbound_suppression_episode (
      business_id, suppression_scope, channel, key_version, recipient_token,
      status, effective_at,
      retain_until, retention_policy_id, retention_policy_version,
      retention_clock_started_at,
      first_provider_name, first_provider_environment, first_provider_receive_id,
      first_source_endpoint, first_received_at, first_destination_line_reference,
      last_provider_name, last_provider_environment, last_provider_receive_id,
      last_source_endpoint, last_received_at, last_destination_line_reference,
      created_at, updated_at
    ) VALUES (
      v_inbox.business_id, v_inbox.suppression_scope, 'sms',
      v_inbox.key_version, v_inbox.recipient_token,
      'active', v_now,
      v_now + v_policy.retain_for, v_policy.policy_id, v_policy.policy_version,
      v_now,
      p_provider_name, p_provider_environment, p_provider_receive_id,
      v_inbox.source_endpoint, v_inbox.received_at, v_inbox.destination_line_reference,
      p_provider_name, p_provider_environment, p_provider_receive_id,
      v_inbox.source_endpoint, v_inbox.received_at, v_inbox.destination_line_reference,
      v_now, v_now
    )
    RETURNING * INTO v_episode;
    v_episode_created := true;
    v_result_status := 'processed_new_episode';
  ELSE
    UPDATE phase4_smsir.inbound_suppression_episode
    SET last_provider_name = p_provider_name,
        last_provider_environment = p_provider_environment,
        last_provider_receive_id = p_provider_receive_id,
        last_source_endpoint = v_inbox.source_endpoint,
        last_received_at = v_inbox.received_at,
        last_destination_line_reference = v_inbox.destination_line_reference,
        retain_until = CASE WHEN v_policy.refresh_on_repeat
                            THEN v_now + v_policy.retain_for ELSE retain_until END,
        retention_policy_id = CASE WHEN v_policy.refresh_on_repeat
                                    THEN v_policy.policy_id ELSE retention_policy_id END,
        retention_policy_version = CASE WHEN v_policy.refresh_on_repeat
                                         THEN v_policy.policy_version ELSE retention_policy_version END,
        retention_clock_started_at = CASE WHEN v_policy.refresh_on_repeat
                                           THEN v_now ELSE retention_clock_started_at END,
        updated_at = v_now
    WHERE suppression_id = v_episode.suppression_id
      AND status = 'active'
    RETURNING * INTO v_episode;

    IF NOT FOUND THEN
      RAISE EXCEPTION 'ci_active_episode_update_invariant_failed';
    END IF;
    v_result_status := 'processed_existing_active_episode';
  END IF;

  INSERT INTO phase4_smsir.inbound_suppression_event (
    suppression_id, event_type,
    provider_name, provider_environment, provider_receive_id,
    source_endpoint, destination_line_reference, received_at
  ) VALUES (
    v_episode.suppression_id, 'provider_stop_observed',
    p_provider_name, p_provider_environment, p_provider_receive_id,
    v_inbox.source_endpoint, v_inbox.destination_line_reference, v_inbox.received_at
  )
  RETURNING * INTO v_event;

  IF p_fail_after_event THEN
    RAISE EXCEPTION 'ci_failpoint_after_event_before_inbox_finalize'
      USING ERRCODE = 'PZ001';
  END IF;

  SELECT pg_catalog.count(*)::integer
    INTO v_active_count
  FROM phase4_smsir.inbound_suppression_episode AS p
  WHERE p.business_id = v_inbox.business_id
    AND p.suppression_scope = v_inbox.suppression_scope
    AND p.channel = 'sms'
    AND p.key_version = v_inbox.key_version
    AND p.recipient_token = v_inbox.recipient_token
    AND p.status = 'active';

  SELECT pg_catalog.count(*)::integer
    INTO v_event_count
  FROM phase4_smsir.inbound_suppression_event AS e
  WHERE e.event_type = 'provider_stop_observed'
    AND e.provider_name = p_provider_name
    AND e.provider_environment = p_provider_environment
    AND e.provider_receive_id = p_provider_receive_id
    AND e.suppression_id = v_episode.suppression_id;

  IF v_active_count <> 1 OR v_event_count <> 1 THEN
    RAISE EXCEPTION 'ci_episode_event_readback_invariant_failed';
  END IF;

  UPDATE phase4_smsir.inbound_receipt_ledger
  SET processing_status = 'processed',
      processed_at = pg_catalog.clock_timestamp(),
      claim_token = NULL,
      claimed_by = NULL,
      claim_expires_at = NULL,
      last_error_code = NULL,
      last_updated_at = pg_catalog.clock_timestamp()
  WHERE provider_name = p_provider_name
    AND provider_environment = p_provider_environment
    AND provider_receive_id = p_provider_receive_id
    AND processing_status = 'classified'
    AND claim_token = p_claim_token
    AND claimed_by = p_worker_id
    AND claim_expires_at > pg_catalog.clock_timestamp();

  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'ci_inbox_finalize_invariant_failed';
  END IF;

  RETURN pg_catalog.jsonb_build_object(
    'status', v_result_status,
    'suppression_id', v_episode.suppression_id,
    'event_id', v_event.event_id,
    'episode_created', v_episode_created
  );
END
$record_stop_ci$;

REVOKE ALL PRIVILEGES
  ON FUNCTION phase4_smsir.record_unmatched_internal_stop_ci(TEXT,TEXT,BIGINT,TEXT,TEXT,BOOLEAN)
  FROM PUBLIC, phase4_smsir_audit, phase4_smsir_runtime;

GRANT USAGE ON SCHEMA phase4_smsir TO phase4_smsir_runtime, phase4_smsir_audit;
GRANT EXECUTE
  ON FUNCTION phase4_smsir.record_unmatched_internal_stop_ci(TEXT,TEXT,BIGINT,TEXT,TEXT,BOOLEAN)
  TO phase4_smsir_runtime;

COMMENT ON FUNCTION phase4_smsir.record_unmatched_internal_stop_ci(TEXT,TEXT,BIGINT,TEXT,TEXT,BOOLEAN) IS
  'CI-only PostgreSQL 17 prototype. Synthetic policy context and failure hook; never deploy as the production Phase 4 API.';
