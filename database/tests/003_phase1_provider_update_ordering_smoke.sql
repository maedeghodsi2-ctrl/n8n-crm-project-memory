-- Phase 1 provider update ordering smoke fixture
-- Status: TEST SCRIPT DRAFT ONLY. NOT EXECUTED.
-- Run only after migrations 001+002+003 on a separately approved disposable PostgreSQL 17 DB.
-- All tenant/account/identity data is synthetic. The fixture transaction is rolled back.
-- A second read-only transaction verifies no synthetic rows remain.
-- This script does not test actual Bale delivery/retry or n8n HTTP 2xx mapping.

BEGIN;
SET LOCAL ROLE crm_owner;

DO $smoke$
DECLARE
    v_outcome jsonb;
    v_batch_id uuid;
    v_generation bigint;
    v_inbound_a uuid;
    v_inbound_b uuid;
    v_last numeric(20,0);
    v_ids text[];
    v_count bigint;
BEGIN
    INSERT INTO crm_control.business_registry (business_id, business_status, creation_reference)
    VALUES ('SYNTHETIC_PROVIDER_ORDER', 'ACTIVE', 'synthetic:fixture:003');

    INSERT INTO crm_control.channel_accounts (
        business_id, channel, channel_account_id, provider_account_id,
        credential_reference, enabled, verification_status, verified_at,
        debounce_quiet_ms, debounce_max_wait_ms, max_processing_attempts, max_lease_reclaims
    ) VALUES (
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        'synthetic-bale-provider-account', 'synthetic:no-secret',
        true, 'verified', transaction_timestamp(), 0, 0, 3, 3
    );

    INSERT INTO crm_identity.customer_channel_identities (
        business_id, channel, channel_account_id, platform_user_id, customer_id,
        verification_status, verified_at, source_reference
    ) VALUES
    (
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        '3001', 'synthetic-customer-A',
        'verified', transaction_timestamp(), 'provider-order-smoke'
    ),
    (
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        '3002', 'synthetic-customer-B',
        'verified', transaction_timestamp(), 'provider-order-smoke'
    );

    -- Baseline 100 means 101 is the first expected update. A brand-new provider stream
    -- with no previously consumed ID must use the explicitly approved baseline -1.
    v_outcome := crm_runtime.initialize_provider_update_cursor(
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001', 100,
        'synthetic-approval-reference'
    );
    IF v_outcome->>'outcome' <> 'ready' THEN
        RAISE EXCEPTION 'Cursor initialization failed: %', v_outcome;
    END IF;

    -- Receive update 102 before 101. The later ID is durable but must not be dispatched.
    v_outcome := crm_runtime.record_provider_update(
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        '102', 'private_text_message', repeat('b',64),
        '{"message":{"chat":{"id":2002,"type":"private"},"from":{"id":3002},"message_id":22,"text":"B"}}'::jsonb,
        '2002', '3002', '22', transaction_timestamp()
    );
    IF v_outcome->>'outcome' <> 'accepted_new' THEN
        RAISE EXCEPTION 'Out-of-order 102 should be durably accepted: %', v_outcome;
    END IF;

    -- Exact replay is a no-op and cannot create a second journal row.
    v_outcome := crm_runtime.record_provider_update(
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        '102', 'private_text_message', repeat('b',64),
        '{"message":{"chat":{"id":2002,"type":"private"},"from":{"id":3002},"message_id":22,"text":"B"}}'::jsonb,
        '2002', '3002', '22', transaction_timestamp()
    );
    IF v_outcome->>'outcome' <> 'duplicate_noop' THEN
        RAISE EXCEPTION 'Exact replay expected duplicate_noop: %', v_outcome;
    END IF;

    v_outcome := crm_runtime.claim_provider_update_batch(
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        'provider-smoke-worker', 60, 10, 1
    );
    IF v_outcome->>'outcome' <> 'gap_wait'
       OR (v_outcome->>'expected_update_id')::numeric <> 101 THEN
        RAISE EXCEPTION '102-before-101 must wait on gap 101: %', v_outcome;
    END IF;

    -- Exercise the bounded gap timer deterministically without sleeping.
    UPDATE crm_runtime.provider_update_cursors
    SET gap_opened_at = transaction_timestamp() - interval '10 seconds'
    WHERE business_id = 'SYNTHETIC_PROVIDER_ORDER'
      AND channel = 'bale'
      AND channel_account_id = 'bale-test-001';

    v_outcome := crm_runtime.claim_provider_update_batch(
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        'provider-smoke-worker', 60, 10, 1
    );
    IF v_outcome->>'outcome' <> 'gap_hold' THEN
        RAISE EXCEPTION 'Expired unresolved gap must hold the account: %', v_outcome;
    END IF;

    -- Required numeric claim parameters must reject NULL explicitly before any cursor/batch mutation.
    BEGIN
        PERFORM crm_runtime.claim_provider_update_batch(
            'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
            'provider-smoke-worker', NULL, 10, 1
        );
        RAISE EXCEPTION 'NULL lease_seconds was unexpectedly accepted';
    EXCEPTION WHEN SQLSTATE '22023' THEN NULL;
    END;
    BEGIN
        PERFORM crm_runtime.claim_provider_update_batch(
            'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
            'provider-smoke-worker', 60, NULL, 1
        );
        RAISE EXCEPTION 'NULL max_updates was unexpectedly accepted';
    EXCEPTION WHEN SQLSTATE '22023' THEN NULL;
    END;
    BEGIN
        PERFORM crm_runtime.claim_provider_update_batch(
            'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
            'provider-smoke-worker', 60, 10, NULL
        );
        RAISE EXCEPTION 'NULL gap_wait_seconds was unexpectedly accepted';
    EXCEPTION WHEN SQLSTATE '22023' THEN NULL;
    END;
    IF EXISTS (
        SELECT 1 FROM crm_runtime.provider_update_batches
        WHERE business_id = 'SYNTHETIC_PROVIDER_ORDER'
          AND channel = 'bale' AND channel_account_id = 'bale-test-001'
    ) THEN
        RAISE EXCEPTION 'Rejected NULL claim arguments must not create a provider batch';
    END IF;

    -- A NULL operator action must be rejected; it must never fall through to advance_gap.
    BEGIN
        PERFORM crm_runtime.resolve_provider_update_hold(
            'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
            NULL, NULL, 101,
            'Negative test: NULL action must not skip missing update 101',
            'synthetic-null-action-rejection-001'
        );
        RAISE EXCEPTION 'NULL operator action was unexpectedly accepted';
    EXCEPTION WHEN SQLSTATE '22023' THEN
        NULL;
    END;
    IF NOT EXISTS (
        SELECT 1 FROM crm_runtime.provider_update_cursors
        WHERE business_id = 'SYNTHETIC_PROVIDER_ORDER'
          AND channel = 'bale' AND channel_account_id = 'bale-test-001'
          AND cursor_status = 'gap_hold'
          AND last_contiguous_update_id = 100
    ) THEN
        RAISE EXCEPTION 'Rejected NULL action must leave the cursor gap hold unchanged';
    END IF;
    IF EXISTS (
        SELECT 1 FROM crm_runtime.provider_update_operations
        WHERE business_id = 'SYNTHETIC_PROVIDER_ORDER'
          AND channel = 'bale' AND channel_account_id = 'bale-test-001'
          AND operation_type = 'gap_advanced'
    ) THEN
        RAISE EXCEPTION 'Rejected NULL action must not append a gap_advanced operation';
    END IF;

    -- Fill the missing ID. The exact original event is kept immutable when a changed
    -- payload reuses the same ID; the account must stop until an explicit operator choice.
    v_outcome := crm_runtime.record_provider_update(
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        '101', 'private_text_message', repeat('a',64),
        '{"message":{"chat":{"id":1001,"type":"private"},"from":{"id":3001},"message_id":11,"text":"A"}}'::jsonb,
        '1001', '3001', '11', transaction_timestamp()
    );
    IF v_outcome->>'outcome' <> 'accepted_new' THEN
        RAISE EXCEPTION 'Gap-fill update 101 should be accepted: %', v_outcome;
    END IF;

    v_outcome := crm_runtime.record_provider_update(
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        '101', 'private_text_message', repeat('c',64),
        '{"message":{"chat":{"id":1001,"type":"private"},"from":{"id":3001},"message_id":11,"text":"CHANGED"}}'::jsonb,
        '1001', '3001', '11', transaction_timestamp()
    );
    IF v_outcome->>'outcome' <> 'review_required' THEN
        RAISE EXCEPTION 'Changed payload under same update ID must be review_required: %', v_outcome;
    END IF;

    v_outcome := crm_runtime.resolve_provider_update_hold(
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        'accept_original_conflict', 101, NULL,
        'Synthetic reviewer accepts the immutable original payload',
        'synthetic-conflict-review-001'
    );
    IF v_outcome->>'outcome' <> 'resolved' THEN
        RAISE EXCEPTION 'Operator conflict adjudication failed: %', v_outcome;
    END IF;

    -- The cursor drains the account-wide stream in numeric order, even though 101 and
    -- 102 belong to different private chats.
    v_outcome := crm_runtime.claim_provider_update_batch(
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        'provider-smoke-worker', 60, 10, 1
    );
    IF v_outcome->>'outcome' <> 'claimed'
       OR (v_outcome->>'first_update_id')::numeric <> 101
       OR (v_outcome->>'last_update_id')::numeric <> 102 THEN
        RAISE EXCEPTION 'Expected one contiguous provider batch 101..102: %', v_outcome;
    END IF;
    v_batch_id := (v_outcome->>'provider_update_batch_id')::uuid;
    v_generation := (v_outcome->>'lease_generation')::bigint;

    SELECT array_agg(provider_update_id_text ORDER BY provider_update_id_numeric)
    INTO v_ids
    FROM crm_runtime.read_claimed_provider_updates(
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        v_batch_id, 'provider-smoke-worker', v_generation
    );
    IF v_ids IS DISTINCT FROM ARRAY['101','102']::text[] THEN
        RAISE EXCEPTION 'Provider batch order must be [101,102], got %', v_ids;
    END IF;

    -- Dispatch update 101 into the existing single CRM inbox using its scoped update ID.
    v_outcome := crm_runtime.accept_inbound_message(
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        'bale:bale-test-001:101', NULL, '101', '11', NULL, transaction_timestamp(),
        '1001', '3001', repeat('a',64),
        '{"text":"A","provider_update_id":"101"}'::jsonb, NULL
    );
    IF v_outcome->>'outcome' <> 'accepted_new' THEN
        RAISE EXCEPTION 'CRM inbox acceptance for update 101 failed: %', v_outcome;
    END IF;
    v_inbound_a := (v_outcome->>'inbound_message_id')::uuid;

    -- A NULL lease extension must be rejected without mutating the active lease.
    BEGIN
        PERFORM crm_runtime.heartbeat_provider_update_batch(
            'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
            v_batch_id, 'provider-smoke-worker', v_generation, NULL
        );
        RAISE EXCEPTION 'NULL heartbeat lease_seconds was unexpectedly accepted';
    EXCEPTION WHEN SQLSTATE '22023' THEN NULL;
    END;
    IF NOT EXISTS (
        SELECT 1 FROM crm_runtime.provider_update_cursors
        WHERE business_id = 'SYNTHETIC_PROVIDER_ORDER'
          AND channel = 'bale' AND channel_account_id = 'bale-test-001'
          AND cursor_status = 'ready'
          AND lease_owner = 'provider-smoke-worker'
          AND lease_generation = v_generation
          AND lease_expires_at IS NOT NULL
    ) THEN
        RAISE EXCEPTION 'Rejected NULL heartbeat must preserve the active provider lease';
    END IF;

    -- A NULL terminal outcome must fail before changing a claimed journal row.
    BEGIN
        PERFORM crm_runtime.finalize_provider_update(
            'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
            v_batch_id, 101, 'provider-smoke-worker', v_generation,
            NULL, NULL, 'null_outcome_must_be_rejected'
        );
        RAISE EXCEPTION 'NULL finalize outcome was unexpectedly accepted';
    EXCEPTION WHEN SQLSTATE '22023' THEN NULL;
    END;
    IF NOT EXISTS (
        SELECT 1 FROM crm_runtime.provider_update_journal
        WHERE business_id = 'SYNTHETIC_PROVIDER_ORDER'
          AND channel = 'bale' AND channel_account_id = 'bale-test-001'
          AND provider_update_id_numeric = 101
          AND handling_status = 'claimed'
          AND inbound_message_id IS NULL
    ) THEN
        RAISE EXCEPTION 'Rejected NULL finalize outcome must leave journal row claimed and unchanged';
    END IF;

    v_outcome := crm_runtime.finalize_provider_update(        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        v_batch_id, 101, 'provider-smoke-worker', v_generation,
        'dispatched', v_inbound_a, NULL
    );
    IF v_outcome->>'outcome' <> 'dispatched' THEN
        RAISE EXCEPTION 'Provider update 101 finalization failed: %', v_outcome;
    END IF;

    -- A changed-payload replay after update 101 is terminal but while the frozen
    -- 101..102 batch is still active must fence the old worker before it can dispatch 102.
    v_outcome := crm_runtime.record_provider_update(
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        '101', 'private_text_message', repeat('9',64),
        '{"message":{"chat":{"id":1001,"type":"private"},"from":{"id":3001},"message_id":11,"text":"CHANGED_AFTER_DISPATCH"}}'::jsonb,
        '1001', '3001', '11', transaction_timestamp()
    );
    IF v_outcome->>'outcome' <> 'review_required' THEN
        RAISE EXCEPTION 'Changed replay during an active batch must hold the account: %', v_outcome;
    END IF;

    v_outcome := crm_runtime.finalize_provider_update(
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        v_batch_id, 102, 'provider-smoke-worker', v_generation,
        'ignored', NULL, 'must_be_fenced'
    );
    IF v_outcome->>'outcome' <> 'stale_lease' THEN
        RAISE EXCEPTION 'Old provider worker must be fenced after payload conflict: %', v_outcome;
    END IF;

    v_outcome := crm_runtime.resolve_provider_update_hold(
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        'accept_original_conflict', 101, NULL,
        'Synthetic reviewer accepts the immutable original payload during active batch',
        'synthetic-conflict-active-batch-001'
    );
    IF v_outcome->>'outcome' <> 'resolved' THEN
        RAISE EXCEPTION 'Active-batch conflict resolution failed: %', v_outcome;
    END IF;

    v_outcome := crm_runtime.claim_provider_update_batch(
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        'provider-smoke-worker', 60, 10, 1
    );
    IF v_outcome->>'outcome' <> 'reclaimed'
       OR (v_outcome->>'provider_update_batch_id')::uuid <> v_batch_id THEN
        RAISE EXCEPTION 'Conflict resolution must reclaim the same frozen batch: %', v_outcome;
    END IF;
    v_generation := (v_outcome->>'lease_generation')::bigint;

    -- Exercise the other conflict shape: update 102 is still claimed/nonterminal.
    -- Accepting the immutable original must reset it to received, and reclaim must
    -- explicitly mark it claimed again before the new worker can finalize it.
    v_outcome := crm_runtime.record_provider_update(
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        '102', 'private_text_message', repeat('8',64),
        '{"message":{"chat":{"id":2002,"type":"private"},"from":{"id":3002},"message_id":22,"text":"CHANGED_BEFORE_DISPATCH"}}'::jsonb,
        '2002', '3002', '22', transaction_timestamp()
    );
    IF v_outcome->>'outcome' <> 'review_required' THEN
        RAISE EXCEPTION 'Changed payload for a nonterminal update must hold the account: %', v_outcome;
    END IF;

    v_outcome := crm_runtime.finalize_provider_update(
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        v_batch_id, 102, 'provider-smoke-worker', v_generation,
        'ignored', NULL, 'must_be_fenced_nonterminal_conflict'
    );
    IF v_outcome->>'outcome' <> 'stale_lease' THEN
        RAISE EXCEPTION 'Nonterminal payload conflict must fence the old worker: %', v_outcome;
    END IF;

    v_outcome := crm_runtime.resolve_provider_update_hold(
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        'accept_original_conflict', 102, NULL,
        'Synthetic reviewer accepts the immutable original payload before dispatch',
        'synthetic-conflict-nonterminal-001'
    );
    IF v_outcome->>'outcome' <> 'resolved' THEN
        RAISE EXCEPTION 'Nonterminal conflict adjudication failed: %', v_outcome;
    END IF;

    v_outcome := crm_runtime.claim_provider_update_batch(
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        'provider-smoke-worker', 60, 10, 1
    );
    IF v_outcome->>'outcome' <> 'reclaimed'
       OR (v_outcome->>'provider_update_batch_id')::uuid <> v_batch_id THEN
        RAISE EXCEPTION 'Nonterminal conflict must reclaim the exact same frozen batch: %', v_outcome;
    END IF;
    v_generation := (v_outcome->>'lease_generation')::bigint;

    v_outcome := crm_runtime.accept_inbound_message(
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        'bale:bale-test-001:102', NULL, '102', '22', NULL, transaction_timestamp(),
        '2002', '3002', repeat('b',64),
        '{"text":"B","provider_update_id":"102"}'::jsonb, NULL
    );
    IF v_outcome->>'outcome' <> 'accepted_new' THEN
        RAISE EXCEPTION 'CRM inbox acceptance for update 102 failed: %', v_outcome;
    END IF;
    v_inbound_b := (v_outcome->>'inbound_message_id')::uuid;

    v_outcome := crm_runtime.finalize_provider_update(
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        v_batch_id, 102, 'provider-smoke-worker', v_generation,
        'dispatched', v_inbound_b, NULL
    );
    IF v_outcome->>'outcome' <> 'dispatched' THEN
        RAISE EXCEPTION 'Provider update 102 finalization failed: %', v_outcome;
    END IF;

    v_outcome := crm_runtime.complete_provider_update_batch(
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        v_batch_id, 'provider-smoke-worker', v_generation
    );
    IF v_outcome->>'outcome' <> 'completed'
       OR (v_outcome->>'last_contiguous_update_id')::numeric <> 102 THEN
        RAISE EXCEPTION 'Provider batch 101..102 did not complete: %', v_outcome;
    END IF;

    -- Unknown future update types are not silently ignored. They hold the account until
    -- an audited operator decision explicitly classifies this update as ignorable.
    v_outcome := crm_runtime.record_provider_update(
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        '103', 'unknown_future_update', repeat('d',64),
        '{"future_event":{"opaque":"synthetic"}}'::jsonb,
        NULL, NULL, NULL, NULL
    );
    IF v_outcome->>'outcome' <> 'accepted_new' THEN
        RAISE EXCEPTION 'Unknown update should first be durably journaled: %', v_outcome;
    END IF;

    v_outcome := crm_runtime.claim_provider_update_batch(
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        'provider-smoke-worker', 60, 10, 1
    );
    v_batch_id := (v_outcome->>'provider_update_batch_id')::uuid;
    v_generation := (v_outcome->>'lease_generation')::bigint;

    v_outcome := crm_runtime.finalize_provider_update(
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        v_batch_id, 103, 'provider-smoke-worker', v_generation,
        'review_required', NULL, 'unknown_provider_update_type'
    );
    IF v_outcome->>'outcome' <> 'review_required' THEN
        RAISE EXCEPTION 'Unknown update must hold for review: %', v_outcome;
    END IF;

    -- A worker cannot keep finalizing other IDs from the same frozen batch after
    -- it marks one provider update review_required.
    v_outcome := crm_runtime.finalize_provider_update(
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        v_batch_id, 103, 'provider-smoke-worker', v_generation,
        'ignored', NULL, 'must_be_fenced_after_review'
    );
    IF v_outcome->>'outcome' <> 'stale_lease' THEN
        RAISE EXCEPTION 'Review-required outcome must fence the current provider worker: %', v_outcome;
    END IF;

    v_outcome := crm_runtime.resolve_provider_update_hold(
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        'ignore_review_event', 103, NULL,
        'Synthetic operator confirms event is outside approved CRM scope',
        'synthetic-ignore-review-001'
    );
    IF v_outcome->>'outcome' <> 'resolved' THEN
        RAISE EXCEPTION 'Explicit ignore decision failed: %', v_outcome;
    END IF;

    v_outcome := crm_runtime.claim_provider_update_batch(
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        'provider-smoke-worker', 60, 10, 1
    );
    IF v_outcome->>'outcome' <> 'reclaimed'
       OR (v_outcome->>'provider_update_batch_id')::uuid <> v_batch_id THEN
        RAISE EXCEPTION 'Operator-resolved batch must reclaim the exact original batch: %', v_outcome;
    END IF;
    v_generation := (v_outcome->>'lease_generation')::bigint;

    v_outcome := crm_runtime.complete_provider_update_batch(
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        v_batch_id, 'provider-smoke-worker', v_generation
    );
    IF v_outcome->>'outcome' <> 'completed'
       OR (v_outcome->>'last_contiguous_update_id')::numeric <> 103 THEN
        RAISE EXCEPTION 'Explicitly ignored event must advance contiguous cursor: %', v_outcome;
    END IF;

    -- Known but unsupported group update is durably journaled and only then finalized
    -- as intentionally ignored, so it cannot create a CRM inbound turn.
    v_outcome := crm_runtime.record_provider_update(
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        '104', 'group_message', repeat('e',64),
        '{"message":{"chat":{"id":4004,"type":"group"},"text":"not in private-chat scope"}}'::jsonb,
        '4004', NULL, '44', transaction_timestamp()
    );
    IF v_outcome->>'outcome' <> 'accepted_new' THEN
        RAISE EXCEPTION 'Known ignored update should be durably recorded: %', v_outcome;
    END IF;

    v_outcome := crm_runtime.claim_provider_update_batch(
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        'provider-smoke-worker', 60, 10, 1
    );
    v_batch_id := (v_outcome->>'provider_update_batch_id')::uuid;
    v_generation := (v_outcome->>'lease_generation')::bigint;

    v_outcome := crm_runtime.finalize_provider_update(
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        v_batch_id, 104, 'provider-smoke-worker', v_generation,
        'ignored', NULL, 'known_group_event_out_of_scope'
    );
    IF v_outcome->>'outcome' <> 'ignored' THEN
        RAISE EXCEPTION 'Known group update should be marked ignored only after journaling: %', v_outcome;
    END IF;

    v_outcome := crm_runtime.complete_provider_update_batch(
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        v_batch_id, 'provider-smoke-worker', v_generation
    );
    IF v_outcome->>'outcome' <> 'completed' THEN
        RAISE EXCEPTION 'Known ignored update did not complete provider cursor: %', v_outcome;
    END IF;

    -- Missing 105 with later 106 opens a gap. An explicit audited operator decision may
    -- advance through the missing ID only after confirming there are no known nonterminal
    -- journal items in the skipped range.
    v_outcome := crm_runtime.record_provider_update(
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        '106', 'known_ignored_test_event', repeat('f',64),
        '{"test_event":"later-than-gap"}'::jsonb,
        NULL, NULL, NULL, NULL
    );
    IF v_outcome->>'outcome' <> 'accepted_new' THEN
        RAISE EXCEPTION 'Update 106 should be durably buffered: %', v_outcome;
    END IF;

    v_outcome := crm_runtime.claim_provider_update_batch(
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        'provider-smoke-worker', 60, 10, 1
    );
    IF v_outcome->>'outcome' <> 'gap_wait' THEN
        RAISE EXCEPTION 'Missing update 105 must cause gap_wait: %', v_outcome;
    END IF;

    UPDATE crm_runtime.provider_update_cursors
    SET gap_opened_at = transaction_timestamp() - interval '10 seconds'
    WHERE business_id = 'SYNTHETIC_PROVIDER_ORDER'
      AND channel = 'bale'
      AND channel_account_id = 'bale-test-001';

    v_outcome := crm_runtime.claim_provider_update_batch(
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        'provider-smoke-worker', 60, 10, 1
    );
    IF v_outcome->>'outcome' <> 'gap_hold' THEN
        RAISE EXCEPTION 'Expired missing-105 gap must hold: %', v_outcome;
    END IF;

    v_outcome := crm_runtime.resolve_provider_update_hold(
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        'advance_gap', NULL, 105,
        'Synthetic provider recovery confirms missing update 105 cannot be recovered',
        'synthetic-gap-resolution-001'
    );
    IF v_outcome->>'outcome' <> 'gap_advanced' THEN
        RAISE EXCEPTION 'Explicit gap adjudication failed: %', v_outcome;
    END IF;

    v_outcome := crm_runtime.claim_provider_update_batch(
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        'provider-smoke-worker', 60, 10, 1
    );
    IF v_outcome->>'outcome' <> 'claimed'
       OR (v_outcome->>'first_update_id')::numeric <> 106 THEN
        RAISE EXCEPTION 'After explicit gap decision, update 106 should be claimable: %', v_outcome;
    END IF;
    v_batch_id := (v_outcome->>'provider_update_batch_id')::uuid;
    v_generation := (v_outcome->>'lease_generation')::bigint;

    v_outcome := crm_runtime.finalize_provider_update(
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        v_batch_id, 106, 'provider-smoke-worker', v_generation,
        'ignored', NULL, 'synthetic_known_non_crm_event'
    );
    IF v_outcome->>'outcome' <> 'ignored' THEN
        RAISE EXCEPTION 'Update 106 finalization failed: %', v_outcome;
    END IF;

    v_outcome := crm_runtime.complete_provider_update_batch(
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        v_batch_id, 'provider-smoke-worker', v_generation
    );
    IF v_outcome->>'outcome' <> 'completed'
       OR (v_outcome->>'last_contiguous_update_id')::numeric <> 106 THEN
        RAISE EXCEPTION 'Cursor did not complete through 106: %', v_outcome;
    END IF;

    -- A replay of an already completed provider update remains an idempotent no-op.
    v_outcome := crm_runtime.record_provider_update(
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        '102', 'private_text_message', repeat('b',64),
        '{"message":{"chat":{"id":2002,"type":"private"},"from":{"id":3002},"message_id":22,"text":"B"}}'::jsonb,
        '2002', '3002', '22', transaction_timestamp()
    );
    IF v_outcome->>'outcome' <> 'duplicate_noop' THEN
        RAISE EXCEPTION 'Completed update replay must remain duplicate_noop: %', v_outcome;
    END IF;

    -- Trigger a bounded dead-letter, prove conflict review blocks release, then
    -- requeue the exact same range under an audited new generation.
    UPDATE crm_control.channel_accounts
    SET max_processing_attempts = 1
    WHERE business_id = 'SYNTHETIC_PROVIDER_ORDER'
      AND channel = 'bale' AND channel_account_id = 'bale-test-001';

    v_outcome := crm_runtime.record_provider_update(
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        '107', 'group_message', repeat('7',64),
        '{"message":{"chat":{"id":7007,"type":"group"},"text":"dead-letter synthetic"}}'::jsonb,
        '7007', NULL, '77', transaction_timestamp()
    );
    IF v_outcome->>'outcome' <> 'accepted_new' THEN
        RAISE EXCEPTION 'Dead-letter update 107 should be durably accepted: %', v_outcome;
    END IF;

    v_outcome := crm_runtime.claim_provider_update_batch(
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        'provider-deadletter-worker', 60, 10, 1
    );
    IF v_outcome->>'outcome' <> 'claimed'
       OR (v_outcome->>'first_update_id')::numeric <> 107
       OR (v_outcome->>'last_update_id')::numeric <> 107 THEN
        RAISE EXCEPTION 'Expected a one-update 107 batch before dead-letter: %', v_outcome;
    END IF;
    v_batch_id := (v_outcome->>'provider_update_batch_id')::uuid;
    v_generation := (v_outcome->>'lease_generation')::bigint;

    v_outcome := crm_runtime.retry_provider_update_batch(
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        v_batch_id, 'provider-deadletter-worker', v_generation,
        clock_timestamp() + interval '5 seconds', 'synthetic_attempt_limit'
    );
    IF v_outcome->>'outcome' <> 'dead_letter' THEN
        RAISE EXCEPTION 'One-attempt synthetic batch should enter dead_letter: %', v_outcome;
    END IF;

    v_outcome := crm_runtime.record_provider_update(
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        '107', 'group_message', repeat('8',64),
        '{"message":{"chat":{"id":7007,"type":"group"},"text":"changed dead-letter payload"}}'::jsonb,
        '7007', NULL, '77', transaction_timestamp()
    );
    IF v_outcome->>'outcome' <> 'review_required' THEN
        RAISE EXCEPTION 'Changed payload while dead-lettered must be held for review: %', v_outcome;
    END IF;

    v_outcome := crm_runtime.release_provider_update_dead_letter(
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        v_batch_id, 'Attempt release before conflict adjudication; must be blocked',
        'synthetic-dead-letter-release-blocked-001'
    );
    IF v_outcome->>'outcome' <> 'review_required' THEN
        RAISE EXCEPTION 'Dead-letter release must refuse an unresolved review_required event: %', v_outcome;
    END IF;
    IF NOT EXISTS (
        SELECT 1 FROM crm_runtime.provider_update_batches
        WHERE provider_update_batch_id = v_batch_id AND batch_status = 'dead_letter'
    ) OR NOT EXISTS (
        SELECT 1 FROM crm_runtime.provider_update_cursors
        WHERE business_id = 'SYNTHETIC_PROVIDER_ORDER'
          AND channel = 'bale' AND channel_account_id = 'bale-test-001'
          AND cursor_status = 'review_hold' AND active_batch_id = v_batch_id
    ) THEN
        RAISE EXCEPTION 'Blocked release must leave the dead-letter batch and account hold unchanged';
    END IF;

    v_outcome := crm_runtime.resolve_provider_update_hold(
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        'accept_original_conflict', 107, NULL,
        'Synthetic operator confirms the immutable original provider update is authoritative',
        'synthetic-dead-letter-conflict-review-001'
    );
    IF v_outcome->>'outcome' <> 'resolved_batch_still_held' THEN
        RAISE EXCEPTION 'Conflict adjudication must not itself release the dead-letter batch: %', v_outcome;
    END IF;

    v_outcome := crm_runtime.release_provider_update_dead_letter(
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        v_batch_id,
        'Synthetic operator confirms the cause was corrected and approves a fresh bounded attempt window',
        'synthetic-dead-letter-release-001'
    );
    IF v_outcome->>'outcome' <> 'released'
       OR (v_outcome->>'provider_update_batch_id')::uuid <> v_batch_id
       OR (v_outcome->>'first_update_id')::numeric <> 107
       OR (v_outcome->>'last_update_id')::numeric <> 107 THEN
        RAISE EXCEPTION 'Audited dead-letter release must preserve batch ID and range: %', v_outcome;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM crm_runtime.provider_update_batches
        WHERE provider_update_batch_id = v_batch_id
          AND batch_status = 'retry_scheduled'
          AND processing_attempt_count = 0
          AND lease_reclaim_count = 0
          AND worker_id IS NULL
          AND lease_expires_at IS NULL
          AND lease_heartbeat_at IS NULL
    ) THEN
        RAISE EXCEPTION 'Operator dead-letter release must reset the new bounded attempt window and clear old lease fields';
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM crm_runtime.provider_update_operations AS op
        WHERE op.business_id = 'SYNTHETIC_PROVIDER_ORDER'
          AND op.channel = 'bale' AND op.channel_account_id = 'bale-test-001'
          AND op.operation_type = 'dead_letter_released'
          AND op.approval_reference = 'synthetic-dead-letter-release-001'
          AND op.from_update_id = 107 AND op.to_update_id = 107
    ) THEN
        RAISE EXCEPTION 'Dead-letter release must append an audited operator operation';
    END IF;

    v_outcome := crm_runtime.claim_provider_update_batch(
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        'provider-released-worker', 60, 10, 1
    );
    IF v_outcome->>'outcome' <> 'reclaimed'
       OR (v_outcome->>'provider_update_batch_id')::uuid <> v_batch_id
       OR (v_outcome->>'first_update_id')::numeric <> 107
       OR (v_outcome->>'last_update_id')::numeric <> 107
       OR (v_outcome->>'lease_generation')::bigint <= v_generation THEN
        RAISE EXCEPTION 'Released dead-letter must reclaim same batch under a newer fence: %', v_outcome;
    END IF;
    v_generation := (v_outcome->>'lease_generation')::bigint;

    v_outcome := crm_runtime.finalize_provider_update(
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        v_batch_id, 107, 'provider-released-worker', v_generation,
        'ignored', NULL, 'synthetic_known_non_crm_event'
    );
    IF v_outcome->>'outcome' <> 'ignored' THEN
        RAISE EXCEPTION 'Released update 107 finalization failed: %', v_outcome;
    END IF;

    v_outcome := crm_runtime.complete_provider_update_batch(
        'SYNTHETIC_PROVIDER_ORDER', 'bale', 'bale-test-001',
        v_batch_id, 'provider-released-worker', v_generation
    );
    IF v_outcome->>'outcome' <> 'completed'
       OR (v_outcome->>'last_contiguous_update_id')::numeric <> 107 THEN
        RAISE EXCEPTION 'Cursor did not complete through released update 107: %', v_outcome;
    END IF;

    SELECT last_contiguous_update_id INTO v_last
    FROM crm_runtime.provider_update_cursors
    WHERE business_id = 'SYNTHETIC_PROVIDER_ORDER'
      AND channel = 'bale'
      AND channel_account_id = 'bale-test-001';
    IF v_last <> 107 THEN
        RAISE EXCEPTION 'Final contiguous provider cursor expected 107, got %', v_last;
    END IF;

    SELECT count(*) INTO v_count
    FROM crm_runtime.provider_update_journal
    WHERE business_id = 'SYNTHETIC_PROVIDER_ORDER'
      AND channel = 'bale'
      AND channel_account_id = 'bale-test-001';
    IF v_count <> 6 THEN
        RAISE EXCEPTION 'Expected six unique journal IDs (101,102,103,104,106,107), got %', v_count;
    END IF;
END;
$smoke$;

ROLLBACK;

BEGIN;
SET LOCAL ROLE crm_owner;
DO $cleanup$
BEGIN
    IF EXISTS (
        SELECT 1 FROM crm_runtime.provider_update_cursors
        WHERE business_id = 'SYNTHETIC_PROVIDER_ORDER'
    ) OR EXISTS (
        SELECT 1 FROM crm_runtime.provider_update_journal
        WHERE business_id = 'SYNTHETIC_PROVIDER_ORDER'
    ) OR EXISTS (
        SELECT 1 FROM crm_runtime.provider_update_batches
        WHERE business_id = 'SYNTHETIC_PROVIDER_ORDER'
    ) OR EXISTS (
        SELECT 1 FROM crm_runtime.provider_update_operations
        WHERE business_id = 'SYNTHETIC_PROVIDER_ORDER'
    ) OR EXISTS (
        SELECT 1 FROM crm_control.channel_accounts
        WHERE business_id = 'SYNTHETIC_PROVIDER_ORDER'
    ) OR EXISTS (
        SELECT 1 FROM crm_identity.customer_channel_identities
        WHERE business_id = 'SYNTHETIC_PROVIDER_ORDER'
    ) OR EXISTS (
        SELECT 1 FROM crm_control.business_registry
        WHERE business_id = 'SYNTHETIC_PROVIDER_ORDER'
    ) THEN
        RAISE EXCEPTION 'Synthetic provider-order fixture rows survived rollback';
    END IF;
END;
$cleanup$;
COMMIT;
