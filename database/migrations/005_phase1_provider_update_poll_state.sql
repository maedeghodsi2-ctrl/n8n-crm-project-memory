-- Phase 1 additive provider poll-state read API
-- Migration 005: expose the exact safe getUpdates offset without granting table SELECT.
-- Requires migrations 001-004 at their frozen checksums.
-- Retention/purge design is deferred to Migration 006 pending owner policy approval.

BEGIN;
SET LOCAL ROLE crm_owner;

DO $preflight$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM crm_control.schema_migrations
        WHERE migration_id='003_phase1_provider_update_ordering'
          AND checksum_sha256='2f1274866f61b02a90362bf83fe3a21d9300f832b130887e76b9208f0c8b0295'
    ) THEN
        RAISE EXCEPTION USING ERRCODE='55000',
            MESSAGE='migration 005 requires the exact approved migration 003 provider journal';
    END IF;
    IF NOT EXISTS (
        SELECT 1 FROM crm_control.schema_migrations
        WHERE migration_id='004_phase1_identity_lifecycle'
          AND checksum_sha256='cc3281da06b9c7e856025e974d99b88132e4f36f08784aa328dc0936f9b84b1a'
    ) THEN
        RAISE EXCEPTION USING ERRCODE='55000',
            MESSAGE='migration 005 requires the exact approved migration 004 identity lifecycle';
    END IF;
END;
$preflight$;

CREATE OR REPLACE FUNCTION crm_runtime.read_provider_update_poll_state(
    p_business_id text,
    p_channel text,
    p_channel_account_id text
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, crm_control, crm_runtime
AS $function$
DECLARE
    v_enabled boolean;
    v_verification_status text;
    v_cursor crm_runtime.provider_update_cursors%ROWTYPE;
    v_batch crm_runtime.provider_update_batches%ROWTYPE;
    v_batch_found boolean:=false;
    v_expected numeric(20,0);
    v_next_status text;
    v_now timestamptz:=pg_catalog.clock_timestamp();
    v_outcome text;
    v_poll_allowed boolean:=false;
    v_reason text;
BEGIN
    IF coalesce(btrim(p_business_id),'')=''
       OR coalesce(btrim(p_channel),'')=''
       OR coalesce(btrim(p_channel_account_id),'')='' THEN
        RAISE EXCEPTION USING ERRCODE='22023',
            MESSAGE='business, channel and channel-account scope are required';
    END IF;

    SELECT ca.enabled,ca.verification_status
    INTO v_enabled,v_verification_status
    FROM crm_control.channel_accounts ca
    WHERE ca.business_id=p_business_id
      AND ca.channel=p_channel
      AND ca.channel_account_id=p_channel_account_id;

    IF NOT FOUND THEN
        RETURN pg_catalog.jsonb_build_object(
            'outcome','account_not_found',
            'poll_allowed',false,
            'next_offset',NULL
        );
    END IF;

    IF v_verification_status<>'verified' THEN
        RETURN pg_catalog.jsonb_build_object(
            'outcome','account_unverified',
            'poll_allowed',false,
            'next_offset',NULL
        );
    END IF;

    IF NOT v_enabled THEN
        RETURN pg_catalog.jsonb_build_object(
            'outcome','account_disabled',
            'poll_allowed',false,
            'next_offset',NULL
        );
    END IF;

    SELECT c.* INTO v_cursor
    FROM crm_runtime.provider_update_cursors c
    WHERE c.business_id=p_business_id
      AND c.channel=p_channel
      AND c.channel_account_id=p_channel_account_id;

    IF NOT FOUND THEN
        RETURN pg_catalog.jsonb_build_object(
            'outcome','cursor_uninitialized',
            'poll_allowed',false,
            'next_offset',NULL
        );
    END IF;

    v_expected:=v_cursor.last_contiguous_update_id+1;

    -- Never poll past an active/retryable frozen range. Let the fenced batch API
    -- claim/reclaim and complete that exact range before requesting another Update.
    IF v_cursor.active_batch_id IS NOT NULL THEN
        SELECT b.* INTO v_batch
        FROM crm_runtime.provider_update_batches b
        WHERE b.provider_update_batch_id=v_cursor.active_batch_id
          AND b.business_id=p_business_id
          AND b.channel=p_channel
          AND b.channel_account_id=p_channel_account_id;
        v_batch_found:=FOUND;

        IF NOT v_batch_found THEN
            v_outcome:='integrity_hold';
            v_reason:='active_batch_reference_missing_or_mismatched';
        ELSIF v_batch.batch_status='dead_letter' THEN
            v_outcome:='dead_letter';
            v_reason:='active_batch_dead_lettered';
        ELSIF v_batch.batch_status='completed' THEN
            v_outcome:='integrity_hold';
            v_reason:='completed_batch_still_referenced_by_cursor';
        ELSIF v_batch.batch_status='claimed'
           AND v_batch.lease_expires_at>v_now THEN
            v_outcome:='busy';
            v_reason:='active_batch_lease_live';
        ELSIF v_batch.batch_status='retry_scheduled'
           AND v_batch.next_attempt_at>v_now THEN
            v_outcome:='retry_wait';
            v_reason:='active_batch_retry_not_due';
        ELSIF v_batch.batch_status IN ('claimed','retry_scheduled') THEN
            v_outcome:='batch_reclaimable';
            v_reason:='call_claim_provider_update_batch_to_reclaim_same_range';
        ELSE
            v_outcome:='integrity_hold';
            v_reason:='unexpected_active_batch_state';
        END IF;

        RETURN pg_catalog.jsonb_build_object(
            'outcome',v_outcome,
            'reason',v_reason,
            'poll_allowed',false,
            'next_offset',v_expected::text,
            'expected_update_id',v_expected::text,
            'baseline_update_id',v_cursor.baseline_update_id::text,
            'last_contiguous_update_id',v_cursor.last_contiguous_update_id::text,
            'max_seen_update_id',v_cursor.max_seen_update_id::text,
            'cursor_status',v_cursor.cursor_status,
            'active_batch_id',v_cursor.active_batch_id,
            'batch_status',CASE WHEN v_batch_found THEN v_batch.batch_status ELSE NULL END,
            'batch_next_attempt_at',CASE WHEN v_batch_found THEN v_batch.next_attempt_at ELSE NULL END
        );
    END IF;

    IF v_cursor.lease_owner IS NOT NULL
       OR v_cursor.lease_expires_at IS NOT NULL
       OR v_cursor.lease_heartbeat_at IS NOT NULL THEN
        v_outcome:='integrity_hold';
        v_reason:='cursor_has_lease_without_active_batch';
        RETURN pg_catalog.jsonb_build_object(
            'outcome',v_outcome,'reason',v_reason,'poll_allowed',false,
            'next_offset',v_expected::text,
            'expected_update_id',v_expected::text,
            'baseline_update_id',v_cursor.baseline_update_id::text,
            'last_contiguous_update_id',v_cursor.last_contiguous_update_id::text,
            'max_seen_update_id',v_cursor.max_seen_update_id::text,
            'cursor_status',v_cursor.cursor_status
        );
    END IF;

    IF v_cursor.cursor_status='disabled' THEN
        v_outcome:='disabled';
        v_reason:='provider_cursor_disabled';
    ELSIF v_cursor.cursor_status='review_hold' THEN
        v_outcome:='review_hold';
        v_reason:='provider_cursor_requires_operator_review';
    ELSE
        SELECT j.handling_status INTO v_next_status
        FROM crm_runtime.provider_update_journal j
        WHERE j.business_id=p_business_id
          AND j.channel=p_channel
          AND j.channel_account_id=p_channel_account_id
          AND j.provider_update_id_numeric=v_expected;

        IF FOUND THEN
            IF v_next_status='received' THEN
                v_outcome:='journal_pending';
                v_reason:='claim_and_process_the_expected_durable_update';
            ELSIF v_next_status='review_required' THEN
                v_outcome:='review_hold';
                v_reason:='expected_update_requires_operator_resolution';
            ELSE
                v_outcome:='integrity_hold';
                v_reason:='expected_update_has_unexpected_unbatched_status';
            END IF;
        ELSIF v_cursor.max_seen_update_id>=v_expected THEN
            IF v_cursor.cursor_status='gap_hold' THEN
                v_outcome:='gap_hold';
                v_reason:='expected_update_missing_after_gap_timeout';
            ELSE
                v_outcome:='gap_wait';
                v_reason:='later_update_seen_but_expected_update_missing';
            END IF;
            -- Poll again at the exact missing ID. Never advance to max_seen.
            v_poll_allowed:=true;
        ELSIF v_cursor.cursor_status IN ('ready','gap_hold') THEN
            v_outcome:='ready_to_poll';
            v_reason:='no_unprocessed_journal_row_at_next_offset';
            v_poll_allowed:=true;
        ELSE
            v_outcome:='integrity_hold';
            v_reason:='unknown_provider_cursor_status';
        END IF;
    END IF;

    RETURN pg_catalog.jsonb_build_object(
        'outcome',v_outcome,
        'reason',v_reason,
        'poll_allowed',v_poll_allowed,
        'next_offset',v_expected::text,
        'expected_update_id',v_expected::text,
        'baseline_update_id',v_cursor.baseline_update_id::text,
        'last_contiguous_update_id',v_cursor.last_contiguous_update_id::text,
        'max_seen_update_id',v_cursor.max_seen_update_id::text,
        'cursor_status',v_cursor.cursor_status,
        'gap_opened_at',v_cursor.gap_opened_at,
        'last_update_received_at',v_cursor.last_update_received_at,
        'next_journal_status',v_next_status
    );
END;
$function$;

REVOKE ALL ON FUNCTION crm_runtime.read_provider_update_poll_state(text,text,text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION crm_runtime.read_provider_update_poll_state(text,text,text) TO crm_runtime;

INSERT INTO crm_control.schema_migrations(migration_id,description,checksum_sha256)
VALUES('005_phase1_provider_update_poll_state',
       'Read-only provider poll-state API with exact decimal getUpdates offset and no direct table grants',
       '8d00470eee475987b4ce9b8354263497abd543a000b327e1de8984d0226721c9');

COMMIT;
