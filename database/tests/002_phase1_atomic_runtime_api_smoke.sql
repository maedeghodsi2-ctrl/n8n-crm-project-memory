-- Phase 1 atomic runtime API smoke test
-- Maps only to frozen register scenarios D01, D06, D07, E06 and F02/G01-G03 prerequisites.
-- Status: TEST SCRIPT DRAFT ONLY. NOT EXECUTED.
-- Run only after migrations 001+002 on a disposable PostgreSQL 17 database with roles provisioned.
-- Fixture work runs in one transaction that is rolled back; a second read-only transaction verifies cleanup.
-- It must never be run on production.
-- Run as a controlled test operator allowed to SET ROLE crm_owner.

BEGIN;
SET LOCAL ROLE crm_owner;

DO $smoke$
DECLARE
    v_outcome jsonb;
    v_inbound_id uuid;
    v_batch_id uuid;
    v_worker text := 'phase1-smoke-worker';
    v_generation bigint;
    v_state jsonb;
    v_message record;
    v_response_result_id uuid;
    v_outbound_intent_id uuid;
    v_second_outbound_intent_id uuid;
    v_outbox crm_runtime.outbound_outbox%ROWTYPE;
    v_received bigint;
    v_processed bigint;
    v_pending integer;
    v_conflicts bigint;
    v_receipts bigint;
    v_retry_at timestamptz;
    v_provider_event_at timestamptz := pg_catalog.clock_timestamp();
BEGIN
    -- Synthetic-only tenant/channel/account and verified platform identity.
    INSERT INTO crm_control.business_registry (business_id, business_status, creation_reference)
    VALUES ('SYNTHETIC_PHASE1', 'ACTIVE', 'synthetic:fixture:002');

    INSERT INTO crm_control.channel_accounts (
        business_id, channel, channel_account_id, provider_account_id,
        credential_reference, enabled, verification_status, verified_at,
        debounce_quiet_ms, debounce_max_wait_ms, max_processing_attempts, max_lease_reclaims
    ) VALUES (
        'SYNTHETIC_PHASE1', 'test_channel', 'test_account_001',
        'provider-test-account', 'synthetic:no-secret', true, 'verified',
        pg_catalog.clock_timestamp(), 0, 0, 3, 3
    );

    INSERT INTO crm_identity.customer_channel_identities (
        business_id, channel, channel_account_id, platform_user_id, customer_id,
        verification_status, verified_at, source_reference
    ) VALUES (
        'SYNTHETIC_PHASE1', 'test_channel', 'test_account_001',
        'platform-user-001', 'customer-001',
        'verified', pg_catalog.clock_timestamp(), 'synthetic-fixture'
    );

    -- D01: first delivery commits exactly one accepted inbound and sequence 1.
    v_outcome := crm_runtime.accept_inbound_message(
        'SYNTHETIC_PHASE1', 'test_channel', 'test_account_001',
        'idempotency-001', 'event-001', 'update-001', 'provider-msg-in-001',
        NULL, v_provider_event_at, 'conversation-001', 'platform-user-001',
        repeat('a', 64), '{"text":"سلام"}'::jsonb, NULL
    );
    IF v_outcome->>'outcome' <> 'accepted_new' THEN
        RAISE EXCEPTION 'D01 first inbound expected accepted_new, got %', v_outcome;
    END IF;
    v_inbound_id := (v_outcome->>'inbound_message_id')::uuid;
    IF (v_outcome->>'received_sequence')::bigint <> 1 THEN
        RAISE EXCEPTION 'D01 first received_sequence must equal 1: %', v_outcome;
    END IF;

    -- D07 duplicate replay is a no-op and creates no second sequence.
    v_outcome := crm_runtime.accept_inbound_message(
        'SYNTHETIC_PHASE1', 'test_channel', 'test_account_001',
        'idempotency-001', 'event-001', 'update-001', 'provider-msg-in-001',
        NULL, v_provider_event_at, 'conversation-001', 'platform-user-001',
        repeat('a', 64), '{"text":"سلام"}'::jsonb, NULL
    );
    IF v_outcome->>'outcome' <> 'duplicate_noop' THEN
        RAISE EXCEPTION 'D07 exact inbound replay expected duplicate_noop, got %', v_outcome;
    END IF;

    -- D04 candidate behavior re-used as a prerequisite assertion; no new test ID.
    v_outcome := crm_runtime.accept_inbound_message(
        'SYNTHETIC_PHASE1', 'test_channel', 'test_account_001',
        'idempotency-001', 'event-001', 'update-001', 'provider-msg-in-001',
        NULL, v_provider_event_at, 'conversation-001', 'platform-user-001',
        repeat('b', 64), '{"text":"متن متفاوت"}'::jsonb, NULL
    );
    IF v_outcome->>'outcome' <> 'review_required' THEN
        RAISE EXCEPTION 'Changed inbound payload expected review_required, got %', v_outcome;
    END IF;
    IF v_outcome->>'conflict_type' <> 'payload_hash_mismatch' THEN
        RAISE EXCEPTION 'A changed payload with identical provider event keys must be classified as payload_hash_mismatch, got %',v_outcome;
    END IF;

    SELECT cs.received_sequence, cs.pending_count
    INTO v_received, v_pending
    FROM crm_runtime.conversation_state AS cs
    WHERE cs.business_id = 'SYNTHETIC_PHASE1'
      AND cs.channel = 'test_channel'
      AND cs.channel_account_id = 'test_account_001'
      AND cs.conversation_id = 'conversation-001';
    IF v_received <> 1 OR v_pending <> 1 THEN
        RAISE EXCEPTION 'Inbound duplicate/conflict changed sequence or pending count: received %, pending %',
            v_received, v_pending;
    END IF;

    SELECT count(*) INTO v_conflicts
    FROM crm_runtime.inbound_conflicts AS ic
    WHERE ic.inbound_message_id = v_inbound_id;
    IF v_conflicts <> 1 THEN
        RAISE EXCEPTION 'Expected one deduplicated inbound conflict row, got %', v_conflicts;
    END IF;

    -- D06: the function returned only after its SQL transaction work succeeded.
    -- Actual webhook HTTP 2xx/5xx mapping is verified in the n8n adapter test, not by SQL alone.
    v_outcome := crm_runtime.claim_due_conversation_batch(v_worker, 60, 10);
    IF v_outcome->>'outcome' <> 'claimed' THEN
        RAISE EXCEPTION 'Expected a claimed conversation batch, got %', v_outcome;
    END IF;
    v_batch_id := (v_outcome->>'response_batch_id')::uuid;
    v_generation := (v_outcome->>'lease_generation')::bigint;

    SELECT * INTO v_message
    FROM crm_runtime.read_claimed_batch_messages(
        'SYNTHETIC_PHASE1', 'test_channel', 'test_account_001',
        'conversation-001', v_batch_id, v_worker, v_generation
    )
    LIMIT 1;
    IF v_message.inbound_message_id IS DISTINCT FROM v_inbound_id THEN
        RAISE EXCEPTION 'Claimed batch returned unexpected inbound message';
    END IF;

    -- State reads and writes require the active lease/batch fencing tuple.
    v_state := crm_runtime.read_customer_state_for_inbound(
        v_inbound_id, v_batch_id, v_worker, v_generation
    );
    IF (v_state->>'state_version')::bigint <> 0 THEN
        RAISE EXCEPTION 'New synthetic customer state must begin at version 0: %', v_state;
    END IF;

    -- Identity revocation remains possible after an inbound row references the stable identity_id.
    UPDATE crm_identity.customer_channel_identities
    SET verification_status = 'review_required'
    WHERE business_id = 'SYNTHETIC_PHASE1'
      AND channel = 'test_channel'
      AND channel_account_id = 'test_account_001'
      AND platform_user_id = 'platform-user-001';

    -- A new verified identity version can be added for the same provider participant.
    -- The historical inbound remains bound to its old identity_id and must not auto-rebind.
    INSERT INTO crm_identity.customer_channel_identities (
        business_id, channel, channel_account_id, platform_user_id, customer_id,
        verification_status, verified_at, source_reference
    ) VALUES (
        'SYNTHETIC_PHASE1', 'test_channel', 'test_account_001',
        'platform-user-001', 'customer-001-reassigned',
        'verified', pg_catalog.clock_timestamp(), 'synthetic-reviewed-reassignment'
    );

    IF (SELECT count(*) FROM crm_identity.customer_channel_identities
        WHERE business_id = 'SYNTHETIC_PHASE1'
          AND channel = 'test_channel'
          AND channel_account_id = 'test_account_001'
          AND platform_user_id = 'platform-user-001') <> 2 THEN
        RAISE EXCEPTION 'Historical identity mapping must remain while a new verified mapping is added';
    END IF;

    v_outcome := crm_runtime.commit_customer_state_delta(
        v_inbound_id, v_batch_id, v_worker, v_generation, 0,
        '{"customer_name":"Synthetic Tester"}'::jsonb,
        '{"customer_name":{"source":"latest_user_message","confidence":"explicit"}}'::jsonb,
        '[]'::jsonb,
        '{"customer_name":"Synthetic Tester"}'::jsonb
    );
    IF v_outcome->>'outcome' <> 'identity_or_message_not_eligible' THEN
        RAISE EXCEPTION 'Revoked identity must fail closed during CRM commit, got %', v_outcome;
    END IF;

    UPDATE crm_identity.customer_channel_identities
    SET verification_status = 'rejected'
    WHERE business_id = 'SYNTHETIC_PHASE1'
      AND channel = 'test_channel'
      AND channel_account_id = 'test_account_001'
      AND platform_user_id = 'platform-user-001'
      AND customer_id = 'customer-001-reassigned';

    UPDATE crm_identity.customer_channel_identities
    SET verification_status = 'verified'
    WHERE business_id = 'SYNTHETIC_PHASE1'
      AND channel = 'test_channel'
      AND channel_account_id = 'test_account_001'
      AND platform_user_id = 'platform-user-001'
      AND customer_id = 'customer-001';

    v_outcome := crm_runtime.commit_customer_state_delta(
        v_inbound_id, v_batch_id, v_worker, v_generation, 0,
        '{"customer_name":"Synthetic Tester"}'::jsonb,
        '{"customer_name":{"source":"latest_user_message","confidence":"explicit"}}'::jsonb,
        '[]'::jsonb,
        '{"customer_name":"Synthetic Tester"}'::jsonb
    );
    IF v_outcome->>'outcome' <> 'committed'
       OR (v_outcome->>'state_version')::bigint <> 1 THEN
        RAISE EXCEPTION 'Expected first state commit 0→1, got %', v_outcome;
    END IF;

    -- Replaying the same original extraction evidence must not increment State_Version.
    v_outcome := crm_runtime.commit_customer_state_delta(
        v_inbound_id, v_batch_id, v_worker, v_generation, 0,
        '{"customer_name":"Synthetic Tester"}'::jsonb,
        '{"customer_name":{"source":"latest_user_message","confidence":"explicit"}}'::jsonb,
        '[]'::jsonb,
        '{"customer_name":"Synthetic Tester"}'::jsonb
    );
    IF v_outcome->>'outcome' <> 'duplicate_noop' THEN
        RAISE EXCEPTION 'State replay expected duplicate_noop, got %', v_outcome;
    END IF;

    -- A final Guard-approved result is immutable and must exist before batch completion.
    v_outcome := crm_runtime.commit_response_result(
        'SYNTHETIC_PHASE1', 'test_channel', 'test_account_001',
        'conversation-001', v_batch_id, v_worker, v_generation,
        'guard_approved', 'پاسخ آزمایشی', '{}'::jsonb,
        '{"decision":"approve","fixture":"synthetic-only"}'::jsonb
    );
    IF v_outcome->>'outcome' <> 'committed' THEN
        RAISE EXCEPTION 'Expected immutable response result commit, got %', v_outcome;
    END IF;
    v_response_result_id := (v_outcome->>'response_result_id')::uuid;

    -- After a lost worker response/reclaim, the new lease holder can read the immutable Guard result.
    v_outcome := crm_runtime.read_response_result_for_active_batch(
        'SYNTHETIC_PHASE1', 'test_channel', 'test_account_001',
        'conversation-001', v_batch_id, v_worker, v_generation
    );
    IF v_outcome->>'outcome' <> 'found'
       OR (v_outcome->>'response_result_id')::uuid <> v_response_result_id
       OR v_outcome->>'response_text' <> 'پاسخ آزمایشی' THEN
        RAISE EXCEPTION 'Persisted Guard result read-back mismatch: %', v_outcome;
    END IF;

    -- E06 prerequisite: one intent is created from the stored Guard result and recipient.
    v_outcome := crm_runtime.create_outbound_intent(v_response_result_id, 'send-idempotency-001');
    IF v_outcome->>'outcome' <> 'created' THEN
        RAISE EXCEPTION 'Expected one outbound intent, got %', v_outcome;
    END IF;
    v_outbound_intent_id := (v_outcome->>'outbound_intent_id')::uuid;

    v_outcome := crm_runtime.retry_conversation_batch(
        'SYNTHETIC_PHASE1', 'test_channel', 'test_account_001',
        'conversation-001', v_batch_id, v_worker, v_generation,
        pg_catalog.clock_timestamp() + interval '5 seconds', 'synthetic-after-final-result'
    );
    IF v_outcome->>'outcome' <> 'response_result_already_finalized' THEN
        RAISE EXCEPTION 'A finalized response result must recover through its existing result/outbox, not Retry: %', v_outcome;
    END IF;

    -- Same response result + same key returns the same intent, never a second sender queue row.
    v_outcome := crm_runtime.create_outbound_intent(v_response_result_id, 'send-idempotency-001');
    IF v_outcome->>'outcome' <> 'duplicate_noop' THEN
        RAISE EXCEPTION 'Outbound intent replay expected duplicate_noop, got %', v_outcome;
    END IF;

    -- Disabling the channel account must stop new outbound attempts.
    UPDATE crm_control.channel_accounts
    SET enabled = false
    WHERE business_id = 'SYNTHETIC_PHASE1'
      AND channel = 'test_channel'
      AND channel_account_id = 'test_account_001';

    v_outcome := crm_runtime.claim_outbound_intent(
        'SYNTHETIC_PHASE1', 'test_channel', 'test_account_001', v_worker
    );
    IF v_outcome->>'outcome' <> 'channel_account_disabled_or_unverified' THEN
        RAISE EXCEPTION 'Disabled channel must block new outbound claim, got %', v_outcome;
    END IF;

    UPDATE crm_control.channel_accounts
    SET enabled = true
    WHERE business_id = 'SYNTHETIC_PHASE1'
      AND channel = 'test_channel'
      AND channel_account_id = 'test_account_001';

    v_outcome := crm_runtime.claim_outbound_intent(
        'SYNTHETIC_PHASE1', 'test_channel', 'test_account_001', v_worker
    );
    IF v_outcome->>'outcome' <> 'no_pending_intent' THEN
        RAISE EXCEPTION 'Pending outbox must not be claimable before its response batch completes, got %', v_outcome;
    END IF;

    -- A Guard-approved result cannot complete until its pending outbox intent exists.
    v_outcome := crm_runtime.complete_conversation_batch(
        'SYNTHETIC_PHASE1', 'test_channel', 'test_account_001',
        'conversation-001', v_batch_id, v_worker, v_generation
    );
    IF v_outcome->>'outcome' <> 'completed' THEN
        RAISE EXCEPTION 'Expected batch completion after Guard result and outbox intent persistence, got %', v_outcome;
    END IF;

    v_outcome := crm_runtime.complete_conversation_batch(
        'SYNTHETIC_PHASE1', 'test_channel', 'test_account_001',
        'conversation-001', v_batch_id, v_worker, v_generation
    );
    IF v_outcome->>'outcome' <> 'duplicate_noop' THEN
        RAISE EXCEPTION 'Lost completion response must replay as duplicate_noop, got %', v_outcome;
    END IF;

    v_outcome := crm_runtime.create_outbound_intent(v_response_result_id, 'send-idempotency-001');
    IF v_outcome->>'outcome' <> 'duplicate_noop'
       OR (v_outcome->>'outbound_intent_id')::uuid <> v_outbound_intent_id THEN
        RAISE EXCEPTION 'Exact outbound intent replay after batch completion must remain duplicate_noop: %', v_outcome;
    END IF;

    -- The outbound batch is tied to the historical customer-001 mapping.
    -- Reject only that mapping; keep one current-verified/open-candidate maximum.
    UPDATE crm_identity.customer_channel_identities
    SET verification_status = 'rejected'
    WHERE business_id = 'SYNTHETIC_PHASE1'
      AND channel = 'test_channel'
      AND channel_account_id = 'test_account_001'
      AND platform_user_id = 'platform-user-001'
      AND customer_id = 'customer-001';

    v_outcome := crm_runtime.claim_outbound_intent(
        'SYNTHETIC_PHASE1', 'test_channel', 'test_account_001', v_worker
    );
    IF v_outcome->>'outcome' <> 'no_pending_intent' THEN
        RAISE EXCEPTION 'Rejected historical identity must make this intent ineligible for outbound claim, got %', v_outcome;
    END IF;

    UPDATE crm_identity.customer_channel_identities
    SET verification_status = 'verified'
    WHERE business_id = 'SYNTHETIC_PHASE1'
      AND channel = 'test_channel'
      AND channel_account_id = 'test_account_001'
      AND platform_user_id = 'platform-user-001'
      AND customer_id = 'customer-001';

    v_outcome := crm_runtime.claim_outbound_intent(
        'SYNTHETIC_PHASE1', 'test_channel', 'test_account_001', v_worker
    );
    IF v_outcome->>'outcome' <> 'attempting'
       OR (v_outcome->>'outbound_intent_id')::uuid <> v_outbound_intent_id THEN
        RAISE EXCEPTION 'Queue claim must persist attempting only after batch completion: %', v_outcome;
    END IF;

    -- Simulate a worker/process crash after claim but before a definitive provider result.
    UPDATE crm_runtime.outbound_outbox
    SET attempted_at = pg_catalog.clock_timestamp() - interval '2 minutes'
    WHERE outbound_intent_id = v_outbound_intent_id;

    v_outcome := crm_runtime.mark_stale_outbound_attempts_unknown(
        'SYNTHETIC_PHASE1', 'test_channel', 'test_account_001',
        pg_catalog.clock_timestamp() - interval '1 minute', 10
    );
    IF v_outcome->>'outcome' <> 'sweep_completed'
       OR (v_outcome->>'marked_unknown_count')::integer <> 1 THEN
        RAISE EXCEPTION 'Stale attempting intent must move to unknown without resend: %', v_outcome;
    END IF;

    -- Early read receipt must be saved pending_link without fabricating provider acceptance.
    v_outcome := crm_runtime.record_delivery_receipt(
        'SYNTHETIC_PHASE1', 'test_channel', 'test_account_001', 'conversation-001',
        'receipt-read-001', 'provider-msg-out-001', 'read',
        pg_catalog.clock_timestamp(), repeat('c', 64),
        '{"receipt":"read","fixture":"synthetic-only"}'::jsonb
    );
    IF v_outcome->>'outcome' <> 'pending_link' THEN
        RAISE EXCEPTION 'Early read receipt should remain pending_link, got %', v_outcome;
    END IF;

    -- Provider acceptance links the early read receipt; read is also delivery evidence.
    v_outcome := crm_runtime.record_provider_outcome(
        'SYNTHETIC_PHASE1', 'test_channel', 'test_account_001',
        v_outbound_intent_id, 'accepted', 'provider-msg-out-001',
        pg_catalog.clock_timestamp(), NULL
    );
    IF v_outcome->>'outcome' <> 'accepted' THEN
        RAISE EXCEPTION 'Expected provider acceptance, got %', v_outcome;
    END IF;

    SELECT * INTO v_outbox
    FROM crm_runtime.outbound_outbox
    WHERE outbound_intent_id = v_outbound_intent_id;
    IF v_outbox.recipient_endpoint_id <> 'conversation-001' THEN
        RAISE EXCEPTION 'Outbound destination must be the chat/conversation endpoint, not the sender user ID: %',
            v_outbox.recipient_endpoint_id;
    END IF;
    IF v_outbox.send_status <> 'accepted'
       OR v_outbox.read_at IS NULL
       OR v_outbox.delivered_at IS NULL THEN
        RAISE EXCEPTION 'Read receipt must also establish delivered evidence: %', row_to_json(v_outbox);
    END IF;

    -- Exact provider acceptance replay cannot make a second send.
    v_outcome := crm_runtime.record_provider_outcome(
        'SYNTHETIC_PHASE1', 'test_channel', 'test_account_001',
        v_outbound_intent_id, 'accepted', 'provider-msg-out-001',
        v_outbox.provider_accepted_at, NULL
    );
    IF v_outcome->>'outcome' <> 'duplicate_noop' THEN
        RAISE EXCEPTION 'Provider acceptance replay expected duplicate_noop, got %', v_outcome;
    END IF;

    -- Delivery is recorded separately and does not replace the earlier read evidence.
    v_outcome := crm_runtime.record_delivery_receipt(
        'SYNTHETIC_PHASE1', 'test_channel', 'test_account_001', 'conversation-001',
        'receipt-delivered-001', 'provider-msg-out-001', 'delivered',
        pg_catalog.clock_timestamp(), repeat('d', 64),
        '{"receipt":"delivered","fixture":"synthetic-only"}'::jsonb
    );
    IF v_outcome->>'outcome' <> 'applied' THEN
        RAISE EXCEPTION 'Delivery receipt should apply to accepted intent, got %', v_outcome;
    END IF;

    SELECT * INTO v_outbox
    FROM crm_runtime.outbound_outbox
    WHERE outbound_intent_id = v_outbound_intent_id;
    IF v_outbox.send_status <> 'accepted'
       OR v_outbox.read_at IS NULL
       OR v_outbox.delivered_at IS NULL THEN
        RAISE EXCEPTION 'Acceptance, read and delivery evidence must remain distinct: %', row_to_json(v_outbox);
    END IF;

    -- A lost DB response after a successful commit must be safely replayable even after lease completion.
    v_outcome := crm_runtime.commit_customer_state_delta(
        v_inbound_id, v_batch_id, v_worker, v_generation, 0,
        '{"customer_name":"Synthetic Tester"}'::jsonb,
        '{"customer_name":{"source":"latest_user_message","confidence":"explicit"}}'::jsonb,
        '[]'::jsonb,
        '{"customer_name":"Synthetic Tester"}'::jsonb
    );
    IF v_outcome->>'outcome' <> 'duplicate_noop' THEN
        RAISE EXCEPTION 'Post-completion state commit replay must be duplicate_noop, got %', v_outcome;
    END IF;

    v_outcome := crm_runtime.commit_response_result(
        'SYNTHETIC_PHASE1', 'test_channel', 'test_account_001',
        'conversation-001', v_batch_id, v_worker, v_generation,
        'guard_approved', 'پاسخ آزمایشی', '{}'::jsonb,
        '{"decision":"approve","fixture":"synthetic-only"}'::jsonb
    );
    IF v_outcome->>'outcome' <> 'duplicate_noop' THEN
        RAISE EXCEPTION 'Post-completion response result replay must be duplicate_noop, got %', v_outcome;
    END IF;

    v_outcome := crm_runtime.commit_response_result(
        'SYNTHETIC_PHASE1', 'test_channel', 'test_account_001',
        'conversation-001', v_batch_id, v_worker, v_generation,
        'guard_approved', 'متن پاسخ متفاوت و غیرمجاز', '{}'::jsonb,
        '{"decision":"approve","fixture":"changed-after-completion"}'::jsonb
    );
    IF v_outcome->>'outcome' <> 'review_required' THEN
        RAISE EXCEPTION 'Changed Guard result after completion must be a conflict, got %', v_outcome;
    END IF;

    IF (SELECT count(*) FROM crm_runtime.response_result_conflicts
        WHERE response_result_id = v_response_result_id) <> 1 THEN
        RAISE EXCEPTION 'Changed post-completion Guard result must create exactly one conflict record';
    END IF;

    SELECT cs.received_sequence, cs.processed_sequence, cs.pending_count
    INTO v_received, v_processed, v_pending
    FROM crm_runtime.conversation_state AS cs
    WHERE cs.business_id = 'SYNTHETIC_PHASE1'
      AND cs.channel = 'test_channel'
      AND cs.channel_account_id = 'test_account_001'
      AND cs.conversation_id = 'conversation-001';
    IF v_received <> 1 OR v_processed <> 1 OR v_pending <> 0 THEN
        RAISE EXCEPTION 'Final sequence/pending counters invalid: received %, processed %, pending %',
            v_received, v_processed, v_pending;
    END IF;

    SELECT count(*) INTO v_receipts
    FROM crm_runtime.outbound_delivery_receipts AS r
    WHERE r.business_id = 'SYNTHETIC_PHASE1'
      AND r.channel = 'test_channel'
      AND r.channel_account_id = 'test_account_001'
      AND r.apply_status = 'applied';
    IF v_receipts <> 2 THEN
        RAISE EXCEPTION 'Expected both synthetic read/delivery receipts applied, got %', v_receipts;
    END IF;

    -- Unmapped identity cannot enter customer-state processing or advance the conversation.
    v_outcome := crm_runtime.accept_inbound_message(
        'SYNTHETIC_PHASE1', 'test_channel', 'test_account_001',
        'idempotency-identity-review', 'event-identity-review', 'update-identity-review',
        'provider-msg-in-review', NULL, pg_catalog.clock_timestamp(),
        'conversation-identity-review', 'platform-user-later-verified',
        repeat('e', 64), '{"text":"پیام با هویت حل‌نشده"}'::jsonb, NULL
    );
    IF v_outcome->>'outcome' <> 'identity_review' THEN
        RAISE EXCEPTION 'Unmapped participant must enter identity_review, got %', v_outcome;
    END IF;
    v_inbound_id := (v_outcome->>'inbound_message_id')::uuid;

    v_outcome := crm_runtime.claim_due_conversation_batch(v_worker, 60, 10);
    IF v_outcome->>'outcome' <> 'no_due_work' THEN
        RAISE EXCEPTION 'Unmapped identity must not be claimable, got %', v_outcome;
    END IF;

    -- Only an independently verified identity map can resolve the review row.
    INSERT INTO crm_identity.customer_channel_identities (
        business_id, channel, channel_account_id, platform_user_id, customer_id,
        verification_status, verified_at, source_reference
    ) VALUES (
        'SYNTHETIC_PHASE1', 'test_channel', 'test_account_001',
        'platform-user-later-verified', 'customer-verified-later',
        'verified', pg_catalog.clock_timestamp(), 'synthetic-late-verification'
    );

    v_outcome := crm_runtime.resolve_inbound_identity(v_inbound_id);
    IF v_outcome->>'outcome' <> 'resolved' THEN
        RAISE EXCEPTION 'Exact verified mapping should resolve identity review, got %', v_outcome;
    END IF;

    v_outcome := crm_runtime.resolve_inbound_identity(v_inbound_id);
    IF v_outcome->>'outcome' <> 'duplicate_noop' THEN
        RAISE EXCEPTION 'Repeated identity resolution must be idempotent, got %', v_outcome;
    END IF;

    v_outcome := crm_runtime.claim_due_conversation_batch(v_worker, 60, 10);
    IF v_outcome->>'outcome' <> 'claimed'
       OR v_outcome->>'conversation_id' <> 'conversation-identity-review' THEN
        RAISE EXCEPTION 'Resolved first sequence should become claimable, got %', v_outcome;
    END IF;
    v_batch_id := (v_outcome->>'response_batch_id')::uuid;
    v_generation := (v_outcome->>'lease_generation')::bigint;

    -- A greeting/no-fact-change message still gets an immutable state event without State_Version++.
    v_outcome := crm_runtime.commit_customer_state_delta(
        v_inbound_id, v_batch_id, v_worker, v_generation, 0,
        '{}'::jsonb,
        '{"decision":"no_customer_fact_changed"}'::jsonb,
        '[]'::jsonb,
        '{}'::jsonb
    );
    IF v_outcome->>'outcome' <> 'no_change'
       OR (v_outcome->>'state_version')::bigint <> 0 THEN
        RAISE EXCEPTION 'Empty state delta must be recorded as no_change without incrementing version, got %', v_outcome;
    END IF;

    v_outcome := crm_runtime.commit_response_result(
        'SYNTHETIC_PHASE1', 'test_channel', 'test_account_001',
        'conversation-identity-review', v_batch_id, v_worker, v_generation,
        'guard_approved', 'سلام، چطور می‌توانم کمک کنم؟', '{}'::jsonb,
        '{"decision":"approve","fixture":"synthetic-no-change"}'::jsonb
    );
    IF v_outcome->>'outcome' <> 'committed' THEN
        RAISE EXCEPTION 'Guard-approved response must accept a terminal no_change state event, got %', v_outcome;
    END IF;
    v_response_result_id := (v_outcome->>'response_result_id')::uuid;

    v_outcome := crm_runtime.create_outbound_intent(v_response_result_id, 'send-idempotency-identity');
    IF v_outcome->>'outcome' <> 'created' THEN
        RAISE EXCEPTION 'No-change reply still requires an outbox intent before completion, got %', v_outcome;
    END IF;

    v_outcome := crm_runtime.complete_conversation_batch(
        'SYNTHETIC_PHASE1', 'test_channel', 'test_account_001',
        'conversation-identity-review', v_batch_id, v_worker, v_generation
    );
    IF v_outcome->>'outcome' <> 'completed' THEN
        RAISE EXCEPTION 'No-change conversation batch should complete, got %', v_outcome;
    END IF;

    v_outcome := crm_runtime.complete_conversation_batch(
        'SYNTHETIC_PHASE1', 'test_channel', 'test_account_001',
        'conversation-identity-review', v_batch_id, v_worker, v_generation
    );
    IF v_outcome->>'outcome' <> 'duplicate_noop' THEN
        RAISE EXCEPTION 'No-change completion replay must be idempotent, got %', v_outcome;
    END IF;

    IF (SELECT state_version FROM crm_runtime.customer_state
        WHERE business_id = 'SYNTHETIC_PHASE1' AND customer_id = 'customer-verified-later') <> 0
       OR (SELECT merge_status FROM crm_runtime.customer_state_events
           WHERE inbound_message_id = v_inbound_id) <> 'no_change' THEN
        RAISE EXCEPTION 'No-change event must persist without advancing customer State_Version';
    END IF;

    -- Bale message_id is unique within a chat, not across the bot account.
    -- A second conversation may legitimately receive the same provider message_id.
    v_outcome := crm_runtime.claim_outbound_intent(
        'SYNTHETIC_PHASE1', 'test_channel', 'test_account_001', v_worker
    );
    IF v_outcome->>'outcome' <> 'attempting' THEN
        RAISE EXCEPTION 'Second outbound intent must be claimable after first intent accepted: %', v_outcome;
    END IF;
    v_second_outbound_intent_id := (v_outcome->>'outbound_intent_id')::uuid;
    IF v_second_outbound_intent_id = v_outbound_intent_id THEN
        RAISE EXCEPTION 'Second outbox claim unexpectedly returned the already accepted intent';
    END IF;

    v_outcome := crm_runtime.record_delivery_receipt(
        'SYNTHETIC_PHASE1', 'test_channel', 'test_account_001', 'conversation-identity-review',
        'receipt-read-002', 'provider-msg-out-001', 'read',
        pg_catalog.clock_timestamp(), repeat('f', 64),
        '{"receipt":"read","fixture":"synthetic-second-chat"}'::jsonb
    );
    IF v_outcome->>'outcome' <> 'pending_link' THEN
        RAISE EXCEPTION 'Second chat receipt should remain independently pending_link: %', v_outcome;
    END IF;

    v_outcome := crm_runtime.record_provider_outcome(
        'SYNTHETIC_PHASE1', 'test_channel', 'test_account_001',
        v_second_outbound_intent_id, 'accepted', 'provider-msg-out-001',
        pg_catalog.clock_timestamp(), NULL
    );
    IF v_outcome->>'outcome' <> 'accepted' THEN
        RAISE EXCEPTION 'Same provider message_id in another chat must be accepted: %', v_outcome;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM crm_runtime.outbound_delivery_receipts AS r
        WHERE r.business_id = 'SYNTHETIC_PHASE1'
          AND r.channel = 'test_channel'
          AND r.channel_account_id = 'test_account_001'
          AND r.conversation_id = 'conversation-identity-review'
          AND r.provider_event_key = 'receipt-read-002'
          AND r.outbound_intent_id = v_second_outbound_intent_id
          AND r.apply_status = 'applied'
    ) THEN
        RAISE EXCEPTION 'Second chat receipt must link only to the second chat outbox intent';
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM crm_runtime.outbound_delivery_receipts AS r
        WHERE r.business_id = 'SYNTHETIC_PHASE1'
          AND r.channel = 'test_channel'
          AND r.channel_account_id = 'test_account_001'
          AND r.conversation_id = 'conversation-001'
          AND r.provider_event_key = 'receipt-read-001'
          AND r.outbound_intent_id = v_outbound_intent_id
          AND r.apply_status = 'applied'
    ) THEN
        RAISE EXCEPTION 'First chat receipt must remain linked to the first chat outbox intent';
    END IF;

    -- Retry preserves the original batch ID and freezes later messages out of the retry range.
    v_outcome := crm_runtime.accept_inbound_message(
        'SYNTHETIC_PHASE1', 'test_channel', 'test_account_001',
        'idempotency-retry-001', 'event-retry-001', 'update-retry-001',
        'provider-msg-retry-001', NULL, pg_catalog.clock_timestamp(),
        'conversation-retry', 'platform-user-001',
        repeat('a', 64), '{"text":"retry first"}'::jsonb, NULL
    );
    IF v_outcome->>'outcome' <> 'accepted_new' THEN
        RAISE EXCEPTION 'Retry fixture first inbound failed: %', v_outcome;
    END IF;
    v_inbound_id := (v_outcome->>'inbound_message_id')::uuid;

    v_outcome := crm_runtime.claim_due_conversation_batch(v_worker, 60, 10);
    IF v_outcome->>'outcome' <> 'claimed'
       OR v_outcome->>'conversation_id' <> 'conversation-retry' THEN
        RAISE EXCEPTION 'Retry fixture batch claim failed: %', v_outcome;
    END IF;
    v_batch_id := (v_outcome->>'response_batch_id')::uuid;
    v_generation := (v_outcome->>'lease_generation')::bigint;

    v_retry_at := pg_catalog.clock_timestamp() + interval '5 seconds';
    v_outcome := crm_runtime.retry_conversation_batch(
        'SYNTHETIC_PHASE1', 'test_channel', 'test_account_001',
        'conversation-retry', v_batch_id, v_worker, v_generation,
        v_retry_at, 'synthetic_transient'
    );
    IF v_outcome->>'outcome' <> 'retry_scheduled' THEN
        RAISE EXCEPTION 'Retry fixture schedule failed: %', v_outcome;
    END IF;

    v_outcome := crm_runtime.retry_conversation_batch(
        'SYNTHETIC_PHASE1', 'test_channel', 'test_account_001',
        'conversation-retry', v_batch_id, v_worker, v_generation,
        v_retry_at, 'synthetic_transient'
    );
    IF v_outcome->>'outcome' <> 'duplicate_noop' THEN
        RAISE EXCEPTION 'Lost retry response must replay as duplicate_noop: %', v_outcome;
    END IF;

    -- A later message arrives while sequence 1 is waiting for retry.
    v_outcome := crm_runtime.accept_inbound_message(
        'SYNTHETIC_PHASE1', 'test_channel', 'test_account_001',
        'idempotency-retry-002', 'event-retry-002', 'update-retry-002',
        'provider-msg-retry-002', NULL, pg_catalog.clock_timestamp(),
        'conversation-retry', 'platform-user-001',
        repeat('b', 64), '{"text":"retry second"}'::jsonb, NULL
    );
    IF v_outcome->>'outcome' <> 'accepted_new'
       OR (v_outcome->>'received_sequence')::bigint <> 2 THEN
        RAISE EXCEPTION 'Later retry-window inbound must be sequence 2: %', v_outcome;
    END IF;

    v_outcome := crm_runtime.claim_due_conversation_batch(v_worker, 60, 10);
    IF v_outcome->>'outcome' <> 'not_due' THEN
        RAISE EXCEPTION 'Retry deadline must not be bypassed by a later inbound: %', v_outcome;
    END IF;

    UPDATE crm_runtime.inbound_messages
    SET next_attempt_at = pg_catalog.clock_timestamp() - interval '1 second'
    WHERE inbound_message_id = v_inbound_id;
    UPDATE crm_runtime.conversation_state
    SET next_attempt_at = pg_catalog.clock_timestamp() - interval '1 second'
    WHERE business_id = 'SYNTHETIC_PHASE1'
      AND channel = 'test_channel'
      AND channel_account_id = 'test_account_001'
      AND conversation_id = 'conversation-retry';

    v_outcome := crm_runtime.claim_due_conversation_batch(v_worker, 60, 10);
    IF v_outcome->>'outcome' <> 'reclaimed_retry'
       OR (v_outcome->>'response_batch_id')::uuid <> v_batch_id
       OR (v_outcome->>'first_sequence')::bigint <> 1
       OR (v_outcome->>'last_sequence')::bigint <> 1 THEN
        RAISE EXCEPTION 'Retry must reclaim the same ID and frozen sequence 1 only: %', v_outcome;
    END IF;

    IF (SELECT processing_status FROM crm_runtime.inbound_messages
        WHERE business_id = 'SYNTHETIC_PHASE1'
          AND conversation_id = 'conversation-retry'
          AND received_sequence = 2) <> 'queued' THEN
        RAISE EXCEPTION 'Sequence 2 must remain queued while sequence 1 retry batch is reclaimed';
    END IF;

    -- Lease-crash recovery is bounded independently from processing attempts.
    v_outcome := crm_runtime.accept_inbound_message(
        'SYNTHETIC_PHASE1', 'test_channel', 'test_account_001',
        'idempotency-lease-001', 'event-lease-001', 'update-lease-001',
        'provider-msg-lease-001', NULL, pg_catalog.clock_timestamp(),
        'conversation-lease-reclaim', 'platform-user-001',
        repeat('c', 64), '{"text":"lease recovery fixture"}'::jsonb, NULL
    );
    IF v_outcome->>'outcome' <> 'accepted_new' THEN
        RAISE EXCEPTION 'Lease-reclaim fixture inbound failed: %', v_outcome;
    END IF;
    v_inbound_id := (v_outcome->>'inbound_message_id')::uuid;

    v_outcome := crm_runtime.claim_due_conversation_batch(v_worker, 60, 10);
    IF v_outcome->>'outcome' <> 'claimed'
       OR v_outcome->>'conversation_id' <> 'conversation-lease-reclaim' THEN
        RAISE EXCEPTION 'Initial lease-reclaim fixture claim failed: %', v_outcome;
    END IF;
    v_batch_id := (v_outcome->>'response_batch_id')::uuid;
    v_generation := (v_outcome->>'lease_generation')::bigint;

    -- Three expired leases may be reclaimed. The fourth reclaim attempt dead-letters.
    UPDATE crm_runtime.conversation_state
    SET lease_expires_at = pg_catalog.clock_timestamp() - interval '1 second'
    WHERE business_id = 'SYNTHETIC_PHASE1'
      AND channel = 'test_channel'
      AND channel_account_id = 'test_account_001'
      AND conversation_id = 'conversation-lease-reclaim';

    v_outcome := crm_runtime.claim_due_conversation_batch('phase1-reclaimer', 60, 10);
    IF v_outcome->>'outcome' <> 'reclaimed'
       OR (v_outcome->>'response_batch_id')::uuid <> v_batch_id THEN
        RAISE EXCEPTION 'First lease reclaim must reuse batch ID: %', v_outcome;
    END IF;

    v_outcome := crm_runtime.commit_customer_state_delta(
        v_inbound_id, v_batch_id, v_worker, v_generation, 0,
        '{"stale_write":true}'::jsonb, '{}'::jsonb, '[]'::jsonb,
        '{"stale_write":true}'::jsonb
    );
    IF v_outcome->>'outcome' <> 'stale_lease' THEN
        RAISE EXCEPTION 'Previous worker generation must be fenced after reclaim, got %', v_outcome;
    END IF;

    UPDATE crm_runtime.conversation_state
    SET lease_expires_at = pg_catalog.clock_timestamp() - interval '1 second'
    WHERE business_id = 'SYNTHETIC_PHASE1'
      AND channel = 'test_channel'
      AND channel_account_id = 'test_account_001'
      AND conversation_id = 'conversation-lease-reclaim';
    v_outcome := crm_runtime.claim_due_conversation_batch('phase1-reclaimer', 60, 10);
    IF v_outcome->>'outcome' <> 'reclaimed'
       OR (v_outcome->>'response_batch_id')::uuid <> v_batch_id THEN
        RAISE EXCEPTION 'Second lease reclaim failed: %', v_outcome;
    END IF;

    UPDATE crm_runtime.conversation_state
    SET lease_expires_at = pg_catalog.clock_timestamp() - interval '1 second'
    WHERE business_id = 'SYNTHETIC_PHASE1'
      AND channel = 'test_channel'
      AND channel_account_id = 'test_account_001'
      AND conversation_id = 'conversation-lease-reclaim';
    v_outcome := crm_runtime.claim_due_conversation_batch('phase1-reclaimer', 60, 10);
    IF v_outcome->>'outcome' <> 'reclaimed'
       OR (v_outcome->>'response_batch_id')::uuid <> v_batch_id THEN
        RAISE EXCEPTION 'Third lease reclaim failed: %', v_outcome;
    END IF;

    UPDATE crm_runtime.conversation_state
    SET lease_expires_at = pg_catalog.clock_timestamp() - interval '1 second'
    WHERE business_id = 'SYNTHETIC_PHASE1'
      AND channel = 'test_channel'
      AND channel_account_id = 'test_account_001'
      AND conversation_id = 'conversation-lease-reclaim';
    v_outcome := crm_runtime.claim_due_conversation_batch('phase1-reclaimer', 60, 10);
    IF v_outcome->>'outcome' <> 'dead_lettered'
       OR v_outcome->>'reason' <> 'max_lease_reclaims_exceeded' THEN
        RAISE EXCEPTION 'Lease reclaim exhaustion must dead-letter instead of looping forever: %', v_outcome;
    END IF;

    IF (SELECT processing_status FROM crm_runtime.inbound_messages
        WHERE inbound_message_id = v_inbound_id) <> 'dead_letter'
       OR (SELECT lease_reclaim_count FROM crm_runtime.response_batches
           WHERE response_batch_id = v_batch_id) <> 3 THEN
        RAISE EXCEPTION 'Lease-reclaim dead-letter evidence/count mismatch';
    END IF;

    RAISE NOTICE 'PASS: synthetic atomic API smoke assertions completed; transaction will be rolled back';
END;
$smoke$;

-- Mandatory: no fixture survives this script.
ROLLBACK;

-- Read-only G03 cleanup assertion, run after the fixture transaction has rolled back.
BEGIN;
SET LOCAL ROLE crm_owner;
DO $cleanup_verify$
BEGIN
    IF EXISTS (SELECT 1 FROM crm_control.business_registry WHERE business_id = 'SYNTHETIC_PHASE1')
       OR EXISTS (SELECT 1 FROM crm_control.channel_accounts WHERE business_id = 'SYNTHETIC_PHASE1')
       OR EXISTS (SELECT 1 FROM crm_identity.customer_channel_identities WHERE business_id = 'SYNTHETIC_PHASE1')
       OR EXISTS (SELECT 1 FROM crm_runtime.conversation_state WHERE business_id = 'SYNTHETIC_PHASE1')
       OR EXISTS (SELECT 1 FROM crm_runtime.inbound_messages WHERE business_id = 'SYNTHETIC_PHASE1')
       OR EXISTS (SELECT 1 FROM crm_runtime.inbound_conflicts ic JOIN crm_runtime.inbound_messages im USING (inbound_message_id) WHERE im.business_id = 'SYNTHETIC_PHASE1')
       OR EXISTS (SELECT 1 FROM crm_runtime.response_batches WHERE business_id = 'SYNTHETIC_PHASE1')
       OR EXISTS (SELECT 1 FROM crm_runtime.response_results WHERE business_id = 'SYNTHETIC_PHASE1')
       OR EXISTS (SELECT 1 FROM crm_runtime.response_result_conflicts rc JOIN crm_runtime.response_results rr USING (response_result_id) WHERE rr.business_id = 'SYNTHETIC_PHASE1')
       OR EXISTS (SELECT 1 FROM crm_runtime.customer_state WHERE business_id = 'SYNTHETIC_PHASE1')
       OR EXISTS (SELECT 1 FROM crm_runtime.customer_state_events WHERE business_id = 'SYNTHETIC_PHASE1')
       OR EXISTS (SELECT 1 FROM crm_runtime.customer_state_event_conflicts cc JOIN crm_runtime.customer_state_events ev USING (customer_state_event_id) WHERE ev.business_id = 'SYNTHETIC_PHASE1')
       OR EXISTS (SELECT 1 FROM crm_runtime.outbound_outbox WHERE business_id = 'SYNTHETIC_PHASE1')
       OR EXISTS (SELECT 1 FROM crm_runtime.outbound_intent_conflicts oc JOIN crm_runtime.outbound_outbox oo USING (outbound_intent_id) WHERE oo.business_id = 'SYNTHETIC_PHASE1')
       OR EXISTS (SELECT 1 FROM crm_runtime.outbound_delivery_receipts WHERE business_id = 'SYNTHETIC_PHASE1')
       OR EXISTS (SELECT 1 FROM crm_runtime.outbound_receipt_conflicts rc JOIN crm_runtime.outbound_delivery_receipts dr USING (receipt_id) WHERE dr.business_id = 'SYNTHETIC_PHASE1')
       OR EXISTS (SELECT 1 FROM crm_runtime.coordinator_events WHERE business_id = 'SYNTHETIC_PHASE1') THEN
        RAISE EXCEPTION 'G03 rollback left synthetic Phase 1 fixture rows behind';
    END IF;
    RAISE NOTICE 'PASS: G03 no synthetic fixture rows remain after rollback';
END;
$cleanup_verify$;
COMMIT;
