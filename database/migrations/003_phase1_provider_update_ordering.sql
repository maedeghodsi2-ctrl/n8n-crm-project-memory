-- Phase 1 provider update ordering and durable transport journal
-- Migration: 003_phase1_provider_update_ordering
-- Status: DESIGN DRAFT ONLY. DO NOT APPLY to any live database.
-- Target: PostgreSQL 17; isolated synthetic DB only after explicit approval.
-- Requires migrations 001+002 and pre-provisioned crm_owner, crm_migrator, crm_runtime.
-- crm_migrator is a controlled operator/migration principal; it is not a workflow credential.
-- This migration does not create roles, secrets, provider credentials or webhook registrations.
--
-- Provider update_id is a bot-account-wide ordering domain. It is deliberately distinct
-- from crm_runtime.conversation_state.received_sequence, which is database commit order
-- within one conversation.
--
-- Checksum procedure: hash the complete UTF-8 file while the migration ledger checksum
-- below is 64 zeroes, then replace only that sentinel with the digest. Recompute after edits.

BEGIN;
SET LOCAL ROLE crm_owner;

CREATE TABLE crm_runtime.provider_update_cursors (
    business_id                 text NOT NULL,
    channel                     text NOT NULL,
    channel_account_id          text NOT NULL,
    baseline_update_id          numeric(20,0) NOT NULL,
    last_contiguous_update_id   numeric(20,0) NOT NULL,
    max_seen_update_id          numeric(20,0) NOT NULL,
    cursor_status               text NOT NULL DEFAULT 'ready'
        CHECK (cursor_status IN ('ready','gap_hold','review_hold','disabled')),
    gap_opened_at               timestamptz,
    last_update_received_at     timestamptz,
    active_batch_id             uuid,
    lease_owner                 text,
    lease_expires_at            timestamptz,
    lease_heartbeat_at          timestamptz,
    lease_generation            bigint NOT NULL DEFAULT 0 CHECK (lease_generation >= 0),
    row_version                 bigint NOT NULL DEFAULT 0 CHECK (row_version >= 0),
    created_at                  timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at                  timestamptz NOT NULL DEFAULT clock_timestamp(),
    PRIMARY KEY (business_id, channel, channel_account_id),
    FOREIGN KEY (business_id, channel, channel_account_id)
        REFERENCES crm_control.channel_accounts (business_id, channel, channel_account_id),
    CHECK (baseline_update_id >= -1),
    CHECK (last_contiguous_update_id >= baseline_update_id),
    CHECK (max_seen_update_id >= last_contiguous_update_id),
    CHECK ((lease_owner IS NULL) = (lease_expires_at IS NULL)),
    CHECK ((lease_owner IS NULL) = (lease_heartbeat_at IS NULL)),
    CHECK (active_batch_id IS NOT NULL OR lease_owner IS NULL)
);

CREATE TABLE crm_runtime.provider_update_batches (
    provider_update_batch_id    uuid PRIMARY KEY,
    business_id                 text NOT NULL,
    channel                     text NOT NULL,
    channel_account_id          text NOT NULL,
    first_update_id             numeric(20,0) NOT NULL,
    last_update_id              numeric(20,0) NOT NULL,
    batch_status                text NOT NULL DEFAULT 'claimed'
        CHECK (batch_status IN ('claimed','retry_scheduled','completed','dead_letter')),
    worker_id                   text,
    lease_generation            bigint NOT NULL CHECK (lease_generation > 0),
    claimed_at                  timestamptz,
    lease_expires_at            timestamptz,
    lease_heartbeat_at          timestamptz,
    next_attempt_at             timestamptz,
    processing_attempt_count    integer NOT NULL DEFAULT 0 CHECK (processing_attempt_count >= 0),
    lease_reclaim_count         integer NOT NULL DEFAULT 0 CHECK (lease_reclaim_count >= 0),
    last_error_code             text,
    created_at                  timestamptz NOT NULL DEFAULT clock_timestamp(),
    completed_at                timestamptz,
    UNIQUE (provider_update_batch_id, business_id, channel, channel_account_id),
    UNIQUE (business_id, channel, channel_account_id, first_update_id, last_update_id),
    FOREIGN KEY (business_id, channel, channel_account_id)
        REFERENCES crm_runtime.provider_update_cursors (business_id, channel, channel_account_id),
    CHECK (first_update_id <= last_update_id),
    CHECK ((worker_id IS NULL) = (lease_expires_at IS NULL)),
    CHECK ((worker_id IS NULL) = (lease_heartbeat_at IS NULL)),
    CHECK (batch_status <> 'completed' OR completed_at IS NOT NULL),
    CHECK (batch_status <> 'claimed' OR (worker_id IS NOT NULL AND claimed_at IS NOT NULL))
);

ALTER TABLE crm_runtime.provider_update_cursors
    ADD CONSTRAINT provider_update_cursors_active_batch_fk
    FOREIGN KEY (active_batch_id, business_id, channel, channel_account_id)
    REFERENCES crm_runtime.provider_update_batches
        (provider_update_batch_id, business_id, channel, channel_account_id)
    DEFERRABLE INITIALLY DEFERRED;

CREATE TABLE crm_runtime.provider_update_journal (
    provider_update_journal_id   uuid PRIMARY KEY,
    business_id                  text NOT NULL,
    channel                      text NOT NULL,
    channel_account_id           text NOT NULL,
    provider_update_id_text      text NOT NULL,
    provider_update_id_numeric   numeric(20,0) NOT NULL,
    event_type                   text NOT NULL,
    payload_sha256               text NOT NULL CHECK (payload_sha256 ~ '^[0-9a-f]{64}$'),
    canonical_payload            jsonb NOT NULL,
    conversation_id              text,
    platform_user_id             text,
    provider_message_id          text,
    provider_event_at            timestamptz,
    inbound_message_id           uuid REFERENCES crm_runtime.inbound_messages (inbound_message_id),
    handling_status              text NOT NULL DEFAULT 'received'
        CHECK (handling_status IN ('received','claimed','dispatched','ignored','review_required')),
    active_batch_id              uuid,
    received_at                  timestamptz NOT NULL DEFAULT clock_timestamp(),
    handled_at                   timestamptz,
    last_error_code              text,
    retention_until              timestamptz,
    UNIQUE (business_id, channel, channel_account_id, provider_update_id_numeric),
    UNIQUE (provider_update_journal_id, business_id, channel, channel_account_id),
    FOREIGN KEY (business_id, channel, channel_account_id)
        REFERENCES crm_control.channel_accounts (business_id, channel, channel_account_id),
    FOREIGN KEY (active_batch_id, business_id, channel, channel_account_id)
        REFERENCES crm_runtime.provider_update_batches
            (provider_update_batch_id, business_id, channel, channel_account_id)
        DEFERRABLE INITIALLY DEFERRED,
    CHECK (provider_update_id_text ~ '^(0|[1-9][0-9]{0,19})$'),
    CHECK (provider_update_id_numeric >= 0),
    CHECK (provider_update_id_text::numeric = provider_update_id_numeric),
    CHECK (event_type <> ''),
    CHECK (jsonb_typeof(canonical_payload) = 'object'),
    CHECK ((handling_status IN ('dispatched','ignored')) = (handled_at IS NOT NULL)),
    CHECK (handling_status <> 'dispatched' OR inbound_message_id IS NOT NULL),
    CHECK (handling_status <> 'ignored' OR inbound_message_id IS NULL)
);

CREATE INDEX provider_update_journal_drain_idx
    ON crm_runtime.provider_update_journal
       (business_id, channel, channel_account_id, provider_update_id_numeric)
    WHERE handling_status IN ('received','claimed','review_required');

CREATE INDEX provider_update_journal_batch_idx
    ON crm_runtime.provider_update_journal
       (active_batch_id, provider_update_id_numeric)
    WHERE active_batch_id IS NOT NULL;

CREATE TABLE crm_runtime.provider_update_conflicts (
    provider_update_conflict_id  uuid PRIMARY KEY,
    provider_update_journal_id   uuid NOT NULL
        REFERENCES crm_runtime.provider_update_journal (provider_update_journal_id),
    conflicting_payload_sha256  text NOT NULL
        CHECK (conflicting_payload_sha256 ~ '^[0-9a-f]{64}$'),
    conflicting_payload         jsonb NOT NULL,
    conflicting_metadata         jsonb NOT NULL DEFAULT '{}'::jsonb,
    first_seen_at                timestamptz NOT NULL DEFAULT clock_timestamp(),
    last_seen_at                 timestamptz NOT NULL DEFAULT clock_timestamp(),
    occurrence_count             integer NOT NULL DEFAULT 1 CHECK (occurrence_count > 0),
    UNIQUE (provider_update_journal_id, conflicting_payload_sha256, conflicting_metadata)
);

CREATE TABLE crm_runtime.provider_update_operations (
    provider_update_operation_id uuid PRIMARY KEY,
    business_id                  text NOT NULL,
    channel                      text NOT NULL,
    channel_account_id           text NOT NULL,
    operation_type               text NOT NULL
        CHECK (operation_type IN ('cursor_initialized','review_event_ignored',
                                  'original_payload_accepted','gap_advanced','dead_letter_released')),
    provider_update_id_numeric   numeric(20,0),
    from_update_id               numeric(20,0),
    to_update_id                 numeric(20,0),
    actor                        text NOT NULL,
    reason                       text NOT NULL,
    approval_reference           text NOT NULL,
    operation_metadata           jsonb NOT NULL DEFAULT '{}'::jsonb,
    occurred_at                  timestamptz NOT NULL DEFAULT clock_timestamp(),
    FOREIGN KEY (business_id, channel, channel_account_id)
        REFERENCES crm_control.channel_accounts (business_id, channel, channel_account_id),
    CHECK (reason <> '' AND approval_reference <> '' AND actor <> '')
);

CREATE OR REPLACE FUNCTION crm_runtime.initialize_provider_update_cursor(
    p_business_id text,
    p_channel text,
    p_channel_account_id text,
    p_baseline_update_id numeric,
    p_approval_reference text
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, crm_control, crm_runtime
AS $function$
DECLARE
    v_existing crm_runtime.provider_update_cursors%ROWTYPE;
BEGIN
    IF coalesce(btrim(p_business_id), '') = ''
       OR coalesce(btrim(p_channel), '') = ''
       OR coalesce(btrim(p_channel_account_id), '') = ''
       OR p_baseline_update_id IS NULL
       OR p_baseline_update_id < -1
       OR p_baseline_update_id <> trunc(p_baseline_update_id)
       OR coalesce(btrim(p_approval_reference), '') = '' THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'invalid provider cursor initialization parameters';
    END IF;

    PERFORM 1
    FROM crm_control.channel_accounts AS ca
    WHERE ca.business_id = p_business_id
      AND ca.channel = p_channel
      AND ca.channel_account_id = p_channel_account_id
      AND ca.verification_status = 'verified'
    FOR SHARE;
    IF NOT FOUND THEN
        RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'provider account is not verified';
    END IF;

    INSERT INTO crm_runtime.provider_update_cursors (
        business_id, channel, channel_account_id,
        baseline_update_id, last_contiguous_update_id, max_seen_update_id
    )
    VALUES (
        p_business_id, p_channel, p_channel_account_id,
        p_baseline_update_id, p_baseline_update_id, p_baseline_update_id
    )
    ON CONFLICT (business_id, channel, channel_account_id) DO NOTHING;

    SELECT c.* INTO v_existing
    FROM crm_runtime.provider_update_cursors AS c
    WHERE c.business_id = p_business_id
      AND c.channel = p_channel
      AND c.channel_account_id = p_channel_account_id
    FOR UPDATE;

    IF v_existing.baseline_update_id <> p_baseline_update_id THEN
        RAISE EXCEPTION USING ERRCODE = '23505', MESSAGE = 'provider cursor already initialized with a different baseline';
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM crm_runtime.provider_update_operations AS op
        WHERE op.business_id = p_business_id
          AND op.channel = p_channel
          AND op.channel_account_id = p_channel_account_id
          AND op.operation_type = 'cursor_initialized'
          AND op.to_update_id = p_baseline_update_id
    ) THEN
        INSERT INTO crm_runtime.provider_update_operations (
            provider_update_operation_id, business_id, channel, channel_account_id,
            operation_type, from_update_id, to_update_id, actor, reason, approval_reference
        )
        VALUES (
            pg_catalog.gen_random_uuid(), p_business_id, p_channel, p_channel_account_id,
            'cursor_initialized', NULL, p_baseline_update_id,
            session_user, 'owner-approved provider update cursor baseline',
            p_approval_reference
        );
    END IF;

    RETURN pg_catalog.jsonb_build_object(
        'outcome', 'ready',
        'baseline_update_id', v_existing.baseline_update_id,
        'last_contiguous_update_id', v_existing.last_contiguous_update_id
    );
END;
$function$;

CREATE OR REPLACE FUNCTION crm_runtime.record_provider_update(
    p_business_id text,
    p_channel text,
    p_channel_account_id text,
    p_provider_update_id_text text,
    p_event_type text,
    p_payload_sha256 text,
    p_canonical_payload jsonb,
    p_conversation_id text,
    p_platform_user_id text,
    p_provider_message_id text,
    p_provider_event_at timestamptz
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, crm_control, crm_runtime
AS $function$
DECLARE
    v_update_id numeric(20,0);
    v_existing crm_runtime.provider_update_journal%ROWTYPE;
    v_cursor crm_runtime.provider_update_cursors%ROWTYPE;
    v_batch crm_runtime.provider_update_batches%ROWTYPE;
    v_conflict_id uuid;
    v_account_enabled boolean;
BEGIN
    IF coalesce(btrim(p_business_id), '') = ''
       OR coalesce(btrim(p_channel), '') = ''
       OR coalesce(btrim(p_channel_account_id), '') = ''
       OR p_provider_update_id_text IS NULL
       OR p_provider_update_id_text !~ '^(0|[1-9][0-9]{0,19})$'
       OR coalesce(btrim(p_event_type), '') = ''
       OR p_payload_sha256 IS NULL
       OR p_payload_sha256 !~ '^[0-9a-f]{64}$'
       OR p_canonical_payload IS NULL
       OR jsonb_typeof(p_canonical_payload) <> 'object' THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'invalid provider update envelope';
    END IF;
    v_update_id := p_provider_update_id_text::numeric(20,0);

    SELECT ca.enabled INTO v_account_enabled
    FROM crm_control.channel_accounts AS ca
    WHERE ca.business_id = p_business_id
      AND ca.channel = p_channel
      AND ca.channel_account_id = p_channel_account_id
      AND ca.verification_status = 'verified'
    FOR SHARE;
    IF NOT FOUND THEN
        RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'provider account is not verified';
    END IF;

    SELECT c.* INTO v_cursor
    FROM crm_runtime.provider_update_cursors AS c
    WHERE c.business_id = p_business_id
      AND c.channel = p_channel
      AND c.channel_account_id = p_channel_account_id
    FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'provider update cursor is not initialized';
    END IF;
    IF v_cursor.cursor_status = 'disabled' THEN
        RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'provider update cursor is disabled';
    END IF;

    IF v_cursor.active_batch_id IS NOT NULL THEN
        SELECT b.* INTO v_batch
        FROM crm_runtime.provider_update_batches AS b
        WHERE b.provider_update_batch_id = v_cursor.active_batch_id
          AND b.business_id = p_business_id
          AND b.channel = p_channel
          AND b.channel_account_id = p_channel_account_id
        FOR UPDATE;
    END IF;

    SELECT j.* INTO v_existing
    FROM crm_runtime.provider_update_journal AS j
    WHERE j.business_id = p_business_id
      AND j.channel = p_channel
      AND j.channel_account_id = p_channel_account_id
      AND j.provider_update_id_numeric = v_update_id
    FOR UPDATE;

    IF FOUND THEN
        IF v_existing.payload_sha256 = p_payload_sha256
           AND v_existing.event_type = p_event_type
           AND v_existing.canonical_payload = p_canonical_payload
           AND v_existing.conversation_id IS NOT DISTINCT FROM p_conversation_id
           AND v_existing.platform_user_id IS NOT DISTINCT FROM p_platform_user_id
           AND v_existing.provider_message_id IS NOT DISTINCT FROM p_provider_message_id
           AND v_existing.provider_event_at IS NOT DISTINCT FROM p_provider_event_at THEN
            RETURN pg_catalog.jsonb_build_object(
                'outcome', 'duplicate_noop',
                'provider_update_journal_id', v_existing.provider_update_journal_id,
                'handling_status', v_existing.handling_status
            );
        END IF;

        INSERT INTO crm_runtime.provider_update_conflicts AS current_conflict (
            provider_update_conflict_id, provider_update_journal_id,
            conflicting_payload_sha256, conflicting_payload, conflicting_metadata
        )
        VALUES (
            pg_catalog.gen_random_uuid(), v_existing.provider_update_journal_id,
            p_payload_sha256, p_canonical_payload,
            pg_catalog.jsonb_build_object(
                'event_type', p_event_type,
                'conversation_id', p_conversation_id,
                'platform_user_id', p_platform_user_id,
                'provider_message_id', p_provider_message_id,
                'provider_event_at', p_provider_event_at
            )
        )
        ON CONFLICT (provider_update_journal_id, conflicting_payload_sha256, conflicting_metadata)
        DO UPDATE SET
            last_seen_at = clock_timestamp(),
            occurrence_count = current_conflict.occurrence_count + 1
        RETURNING provider_update_conflict_id INTO v_conflict_id;

        IF v_existing.handling_status NOT IN ('dispatched','ignored') THEN
            UPDATE crm_runtime.provider_update_journal
            SET handling_status = 'review_required',
                last_error_code = 'provider_update_id_payload_conflict'
            WHERE provider_update_journal_id = v_existing.provider_update_journal_id;
        END IF;

        -- Fence any in-flight worker on a payload conflict, including when the original
        -- update has already reached a terminal status inside the still-open batch.
        IF v_cursor.active_batch_id IS NOT NULL
           AND v_batch.batch_status = 'claimed' THEN
            UPDATE crm_runtime.provider_update_batches
            SET batch_status = 'retry_scheduled',
                worker_id = NULL,
                lease_expires_at = NULL,
                lease_heartbeat_at = NULL,
                next_attempt_at = clock_timestamp(),
                last_error_code = 'provider_update_payload_conflict'
            WHERE provider_update_batch_id = v_batch.provider_update_batch_id;
        END IF;

        UPDATE crm_runtime.provider_update_cursors
        SET cursor_status = 'review_hold',
            lease_owner = CASE
                WHEN v_cursor.active_batch_id IS NOT NULL
                 AND v_batch.batch_status = 'claimed' THEN NULL
                ELSE lease_owner
            END,
            lease_expires_at = CASE
                WHEN v_cursor.active_batch_id IS NOT NULL
                 AND v_batch.batch_status = 'claimed' THEN NULL
                ELSE lease_expires_at
            END,
            lease_heartbeat_at = CASE
                WHEN v_cursor.active_batch_id IS NOT NULL
                 AND v_batch.batch_status = 'claimed' THEN NULL
                ELSE lease_heartbeat_at
            END,
            lease_generation = lease_generation + CASE
                WHEN v_cursor.active_batch_id IS NOT NULL
                 AND v_batch.batch_status = 'claimed' THEN 1
                ELSE 0
            END,
            row_version = row_version + 1,
            updated_at = clock_timestamp()
        WHERE business_id = p_business_id
          AND channel = p_channel
          AND channel_account_id = p_channel_account_id;

        RETURN pg_catalog.jsonb_build_object(
            'outcome', 'review_required',
            'provider_update_journal_id', v_existing.provider_update_journal_id,
            'provider_update_conflict_id', v_conflict_id
        );
    END IF;

    IF NOT v_account_enabled THEN
        RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'provider account is disabled for new updates';
    END IF;

    IF v_update_id <= v_cursor.baseline_update_id THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'provider update ID is not above the approved baseline';
    END IF;

    INSERT INTO crm_runtime.provider_update_journal (
        provider_update_journal_id, business_id, channel, channel_account_id,
        provider_update_id_text, provider_update_id_numeric,
        event_type, payload_sha256, canonical_payload,
        conversation_id, platform_user_id, provider_message_id, provider_event_at
    )
    VALUES (
        pg_catalog.gen_random_uuid(), p_business_id, p_channel, p_channel_account_id,
        p_provider_update_id_text, v_update_id,
        p_event_type, p_payload_sha256, p_canonical_payload,
        p_conversation_id, p_platform_user_id, p_provider_message_id, p_provider_event_at
    )
    RETURNING provider_update_journal_id INTO v_conflict_id;

    UPDATE crm_runtime.provider_update_cursors
    SET max_seen_update_id = greatest(max_seen_update_id, v_update_id),
        last_update_received_at = clock_timestamp(),
        row_version = row_version + 1,
        updated_at = clock_timestamp()
    WHERE business_id = p_business_id
      AND channel = p_channel
      AND channel_account_id = p_channel_account_id;

    RETURN pg_catalog.jsonb_build_object(
        'outcome', 'accepted_new',
        'provider_update_journal_id', v_conflict_id,
        'provider_update_id', p_provider_update_id_text
    );
END;
$function$;

CREATE OR REPLACE FUNCTION crm_runtime.claim_provider_update_batch(
    p_business_id text,
    p_channel text,
    p_channel_account_id text,
    p_worker_id text,
    p_lease_seconds integer,
    p_max_updates integer,
    p_gap_wait_seconds integer
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, crm_control, crm_runtime
AS $function$
DECLARE
    v_cursor crm_runtime.provider_update_cursors%ROWTYPE;
    v_batch crm_runtime.provider_update_batches%ROWTYPE;
    v_enabled boolean;
    v_max_processing_attempts integer;
    v_max_lease_reclaims integer;
    v_now timestamptz := clock_timestamp();
    v_expected numeric(20,0);
    v_next numeric(20,0);
    v_last numeric(20,0);
    v_count integer := 0;
    v_status text;
    v_batch_id uuid;
    v_generation bigint;
BEGIN
    IF coalesce(btrim(p_business_id), '') = ''
       OR coalesce(btrim(p_channel), '') = ''
       OR coalesce(btrim(p_channel_account_id), '') = ''
       OR coalesce(btrim(p_worker_id), '') = ''
       OR p_lease_seconds IS NULL OR p_lease_seconds NOT BETWEEN 5 AND 3600
       OR p_max_updates IS NULL OR p_max_updates NOT BETWEEN 1 AND 500
       OR p_gap_wait_seconds IS NULL OR p_gap_wait_seconds NOT BETWEEN 1 AND 86400 THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'invalid provider batch claim parameters';
    END IF;

    SELECT ca.enabled, ca.max_processing_attempts, ca.max_lease_reclaims
    INTO v_enabled, v_max_processing_attempts, v_max_lease_reclaims
    FROM crm_control.channel_accounts AS ca
    WHERE ca.business_id = p_business_id
      AND ca.channel = p_channel
      AND ca.channel_account_id = p_channel_account_id
      AND ca.verification_status = 'verified'
    FOR SHARE;
    IF NOT FOUND OR NOT v_enabled THEN
        RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'provider channel account is not enabled and verified';
    END IF;

    SELECT c.* INTO v_cursor
    FROM crm_runtime.provider_update_cursors AS c
    WHERE c.business_id = p_business_id
      AND c.channel = p_channel
      AND c.channel_account_id = p_channel_account_id
    FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'provider update cursor is not initialized';
    END IF;

    IF v_cursor.cursor_status IN ('disabled','review_hold') THEN
        RETURN pg_catalog.jsonb_build_object('outcome', v_cursor.cursor_status);
    END IF;

    IF v_cursor.active_batch_id IS NOT NULL THEN
        SELECT b.* INTO v_batch
        FROM crm_runtime.provider_update_batches AS b
        WHERE b.provider_update_batch_id = v_cursor.active_batch_id
          AND b.business_id = p_business_id
          AND b.channel = p_channel
          AND b.channel_account_id = p_channel_account_id
        FOR UPDATE;

        IF NOT FOUND OR v_batch.batch_status = 'dead_letter' THEN
            RETURN pg_catalog.jsonb_build_object('outcome', 'dead_letter');
        END IF;
        IF v_batch.batch_status = 'completed' THEN
            UPDATE crm_runtime.provider_update_cursors
            SET cursor_status = 'review_hold',
                row_version = row_version + 1,
                updated_at = v_now
            WHERE business_id = p_business_id
              AND channel = p_channel
              AND channel_account_id = p_channel_account_id;
            RETURN pg_catalog.jsonb_build_object('outcome', 'review_hold', 'reason', 'completed_batch_still_active');
        END IF;
        IF v_batch.batch_status = 'retry_scheduled'
           AND v_batch.next_attempt_at > v_now THEN
            RETURN pg_catalog.jsonb_build_object(
                'outcome', 'retry_wait',
                'next_attempt_at', v_batch.next_attempt_at
            );
        END IF;
        IF v_batch.batch_status = 'claimed'
           AND v_batch.lease_expires_at > v_now THEN
            RETURN pg_catalog.jsonb_build_object(
                'outcome', 'busy',
                'lease_expires_at', v_batch.lease_expires_at
            );
        END IF;

        IF v_batch.batch_status = 'claimed'
           AND v_batch.lease_reclaim_count >= v_max_lease_reclaims THEN
            UPDATE crm_runtime.provider_update_batches
            SET batch_status = 'dead_letter',
                worker_id = NULL,
                lease_expires_at = NULL,
                lease_heartbeat_at = NULL,
                last_error_code = 'provider_update_lease_reclaim_limit'
            WHERE provider_update_batch_id = v_batch.provider_update_batch_id;
            UPDATE crm_runtime.provider_update_cursors
            SET cursor_status = 'review_hold',
                lease_owner = NULL,
                lease_expires_at = NULL,
                lease_heartbeat_at = NULL,
                lease_generation = lease_generation + 1,
                row_version = row_version + 1,
                updated_at = v_now
            WHERE business_id = p_business_id
              AND channel = p_channel
              AND channel_account_id = p_channel_account_id;
            RETURN pg_catalog.jsonb_build_object('outcome', 'dead_letter', 'reason', 'lease_reclaim_limit');
        END IF;

        v_generation := v_cursor.lease_generation + 1;
        UPDATE crm_runtime.provider_update_batches
        SET batch_status = 'claimed',
            worker_id = p_worker_id,
            lease_generation = v_generation,
            claimed_at = v_now,
            lease_expires_at = v_now + pg_catalog.make_interval(secs => p_lease_seconds),
            lease_heartbeat_at = v_now,
            next_attempt_at = NULL,
            lease_reclaim_count = lease_reclaim_count
                + CASE WHEN v_batch.batch_status = 'claimed' THEN 1 ELSE 0 END
        WHERE provider_update_batch_id = v_batch.provider_update_batch_id;

        -- Reclaiming an operator-resolved frozen range must re-claim every
        -- nonterminal journal row. In particular, accept_original_conflict resets
        -- review_required to received; finalize_provider_update only accepts claimed.
        UPDATE crm_runtime.provider_update_journal
        SET handling_status = 'claimed',
            last_error_code = NULL
        WHERE active_batch_id = v_batch.provider_update_batch_id
          AND business_id = p_business_id
          AND channel = p_channel
          AND channel_account_id = p_channel_account_id
          AND handling_status IN ('received','claimed');

        UPDATE crm_runtime.provider_update_cursors
        SET cursor_status = 'ready',
            lease_owner = p_worker_id,
            lease_expires_at = v_now + pg_catalog.make_interval(secs => p_lease_seconds),
            lease_heartbeat_at = v_now,
            lease_generation = v_generation,
            row_version = row_version + 1,
            updated_at = v_now
        WHERE business_id = p_business_id
          AND channel = p_channel
          AND channel_account_id = p_channel_account_id;

        RETURN pg_catalog.jsonb_build_object(
            'outcome', 'reclaimed',
            'provider_update_batch_id', v_batch.provider_update_batch_id,
            'first_update_id', v_batch.first_update_id,
            'last_update_id', v_batch.last_update_id,
            'lease_generation', v_generation
        );
    END IF;

    IF v_cursor.cursor_status = 'gap_hold' THEN
        v_expected := v_cursor.last_contiguous_update_id + 1;
        PERFORM 1
        FROM crm_runtime.provider_update_journal AS j
        WHERE j.business_id = p_business_id
          AND j.channel = p_channel
          AND j.channel_account_id = p_channel_account_id
          AND j.provider_update_id_numeric = v_expected;
        IF NOT FOUND THEN
            RETURN pg_catalog.jsonb_build_object(
                'outcome', 'gap_hold',
                'expected_update_id', v_expected,
                'max_seen_update_id', v_cursor.max_seen_update_id
            );
        END IF;
        UPDATE crm_runtime.provider_update_cursors
        SET cursor_status = 'ready',
            gap_opened_at = NULL,
            row_version = row_version + 1,
            updated_at = v_now
        WHERE business_id = p_business_id
          AND channel = p_channel
          AND channel_account_id = p_channel_account_id;
    END IF;

    v_expected := v_cursor.last_contiguous_update_id + 1;
    SELECT j.handling_status INTO v_status
    FROM crm_runtime.provider_update_journal AS j
    WHERE j.business_id = p_business_id
      AND j.channel = p_channel
      AND j.channel_account_id = p_channel_account_id
      AND j.provider_update_id_numeric = v_expected
    FOR UPDATE;

    IF NOT FOUND THEN
        IF v_cursor.max_seen_update_id >= v_expected THEN
            UPDATE crm_runtime.provider_update_cursors
            SET gap_opened_at = coalesce(gap_opened_at, v_now),
                cursor_status = CASE
                    WHEN gap_opened_at IS NOT NULL
                     AND gap_opened_at <= v_now - pg_catalog.make_interval(secs => p_gap_wait_seconds)
                    THEN 'gap_hold'
                    ELSE 'ready'
                END,
                row_version = row_version + 1,
                updated_at = v_now
            WHERE business_id = p_business_id
              AND channel = p_channel
              AND channel_account_id = p_channel_account_id
            RETURNING cursor_status INTO v_status;

            RETURN pg_catalog.jsonb_build_object(
                'outcome', CASE WHEN v_status = 'gap_hold' THEN 'gap_hold' ELSE 'gap_wait' END,
                'expected_update_id', v_expected,
                'max_seen_update_id', v_cursor.max_seen_update_id
            );
        END IF;
        RETURN pg_catalog.jsonb_build_object('outcome', 'no_work');
    END IF;

    IF v_status = 'review_required' THEN
        UPDATE crm_runtime.provider_update_cursors
        SET cursor_status = 'review_hold',
            row_version = row_version + 1,
            updated_at = v_now
        WHERE business_id = p_business_id
          AND channel = p_channel
          AND channel_account_id = p_channel_account_id;
        RETURN pg_catalog.jsonb_build_object(
            'outcome', 'review_hold',
            'expected_update_id', v_expected
        );
    ELSIF v_status <> 'received' THEN
        UPDATE crm_runtime.provider_update_cursors
        SET cursor_status = 'review_hold',
            row_version = row_version + 1,
            updated_at = v_now
        WHERE business_id = p_business_id
          AND channel = p_channel
          AND channel_account_id = p_channel_account_id;
        RETURN pg_catalog.jsonb_build_object(
            'outcome', 'review_hold',
            'reason', 'unexpected_journal_status',
            'handling_status', v_status
        );
    END IF;

    v_last := v_expected - 1;
    v_next := v_expected;
    WHILE v_count < p_max_updates LOOP
        SELECT j.handling_status INTO v_status
        FROM crm_runtime.provider_update_journal AS j
        WHERE j.business_id = p_business_id
          AND j.channel = p_channel
          AND j.channel_account_id = p_channel_account_id
          AND j.provider_update_id_numeric = v_next
        FOR UPDATE;

        EXIT WHEN NOT FOUND OR v_status <> 'received';
        v_last := v_next;
        v_next := v_next + 1;
        v_count := v_count + 1;
    END LOOP;

    v_batch_id := pg_catalog.gen_random_uuid();
    v_generation := v_cursor.lease_generation + 1;

    INSERT INTO crm_runtime.provider_update_batches (
        provider_update_batch_id, business_id, channel, channel_account_id,
        first_update_id, last_update_id, batch_status,
        worker_id, lease_generation, claimed_at, lease_expires_at, lease_heartbeat_at
    )
    VALUES (
        v_batch_id, p_business_id, p_channel, p_channel_account_id,
        v_expected, v_last, 'claimed',
        p_worker_id, v_generation, v_now,
        v_now + pg_catalog.make_interval(secs => p_lease_seconds), v_now
    );

    UPDATE crm_runtime.provider_update_journal
    SET handling_status = 'claimed',
        active_batch_id = v_batch_id
    WHERE business_id = p_business_id
      AND channel = p_channel
      AND channel_account_id = p_channel_account_id
      AND provider_update_id_numeric BETWEEN v_expected AND v_last
      AND handling_status = 'received';

    UPDATE crm_runtime.provider_update_cursors
    SET active_batch_id = v_batch_id,
        cursor_status = 'ready',
        gap_opened_at = NULL,
        lease_owner = p_worker_id,
        lease_expires_at = v_now + pg_catalog.make_interval(secs => p_lease_seconds),
        lease_heartbeat_at = v_now,
        lease_generation = v_generation,
        row_version = row_version + 1,
        updated_at = v_now
    WHERE business_id = p_business_id
      AND channel = p_channel
      AND channel_account_id = p_channel_account_id;

    RETURN pg_catalog.jsonb_build_object(
        'outcome', 'claimed',
        'provider_update_batch_id', v_batch_id,
        'first_update_id', v_expected,
        'last_update_id', v_last,
        'update_count', v_count,
        'lease_generation', v_generation
    );
END;
$function$;

CREATE OR REPLACE FUNCTION crm_runtime.read_claimed_provider_updates(
    p_business_id text,
    p_channel text,
    p_channel_account_id text,
    p_provider_update_batch_id uuid,
    p_worker_id text,
    p_lease_generation bigint
)
RETURNS TABLE (
    provider_update_id_text text,
    provider_update_id_numeric numeric,
    event_type text,
    payload_sha256 text,
    canonical_payload jsonb,
    conversation_id text,
    platform_user_id text,
    provider_message_id text,
    provider_event_at timestamptz,
    handling_status text,
    inbound_message_id uuid
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, crm_control, crm_runtime
AS $function$
DECLARE
    v_cursor crm_runtime.provider_update_cursors%ROWTYPE;
    v_batch crm_runtime.provider_update_batches%ROWTYPE;
BEGIN
    SELECT c.* INTO v_cursor
    FROM crm_runtime.provider_update_cursors AS c
    WHERE c.business_id = p_business_id
      AND c.channel = p_channel
      AND c.channel_account_id = p_channel_account_id
    FOR SHARE;
    IF NOT FOUND THEN
        RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'provider update cursor not found';
    END IF;

    SELECT b.* INTO v_batch
    FROM crm_runtime.provider_update_batches AS b
    WHERE b.provider_update_batch_id = p_provider_update_batch_id
      AND b.business_id = p_business_id
      AND b.channel = p_channel
      AND b.channel_account_id = p_channel_account_id
    FOR SHARE;
    IF NOT FOUND
       OR v_cursor.cursor_status <> 'ready'
       OR v_cursor.active_batch_id IS DISTINCT FROM p_provider_update_batch_id
       OR v_cursor.lease_owner IS DISTINCT FROM p_worker_id
       OR v_cursor.lease_generation IS DISTINCT FROM p_lease_generation
       OR v_cursor.lease_expires_at <= clock_timestamp()
       OR v_batch.worker_id IS DISTINCT FROM p_worker_id
       OR v_batch.lease_generation IS DISTINCT FROM p_lease_generation
       OR v_batch.batch_status <> 'claimed' THEN
        RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'provider update batch lease is stale';
    END IF;

    RETURN QUERY
    SELECT j.provider_update_id_text, j.provider_update_id_numeric,
           j.event_type, j.payload_sha256, j.canonical_payload,
           j.conversation_id, j.platform_user_id, j.provider_message_id,
           j.provider_event_at, j.handling_status, j.inbound_message_id
    FROM crm_runtime.provider_update_journal AS j
    WHERE j.active_batch_id = p_provider_update_batch_id
      AND j.business_id = p_business_id
      AND j.channel = p_channel
      AND j.channel_account_id = p_channel_account_id
    ORDER BY j.provider_update_id_numeric;
END;
$function$;

CREATE OR REPLACE FUNCTION crm_runtime.heartbeat_provider_update_batch(
    p_business_id text,
    p_channel text,
    p_channel_account_id text,
    p_provider_update_batch_id uuid,
    p_worker_id text,
    p_lease_generation bigint,
    p_lease_seconds integer
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, crm_control, crm_runtime
AS $function$
DECLARE
    v_now timestamptz := clock_timestamp();
    v_new_expiry timestamptz;
BEGIN
    IF p_lease_seconds IS NULL OR p_lease_seconds NOT BETWEEN 5 AND 3600 THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'invalid provider lease duration';
    END IF;

    PERFORM 1
    FROM crm_control.channel_accounts AS ca
    WHERE ca.business_id = p_business_id
      AND ca.channel = p_channel
      AND ca.channel_account_id = p_channel_account_id
      AND ca.verification_status = 'verified'
    FOR SHARE;
    IF NOT FOUND THEN
        RETURN pg_catalog.jsonb_build_object('outcome', 'account_unverified');
    END IF;

    UPDATE crm_runtime.provider_update_cursors AS c
    SET lease_expires_at = v_now + pg_catalog.make_interval(secs => p_lease_seconds),
        lease_heartbeat_at = v_now,
        row_version = row_version + 1,
        updated_at = v_now
    WHERE c.business_id = p_business_id
      AND c.channel = p_channel
      AND c.channel_account_id = p_channel_account_id
      AND c.active_batch_id = p_provider_update_batch_id
      AND c.lease_owner = p_worker_id
      AND c.lease_generation = p_lease_generation
      AND c.lease_expires_at > v_now
      AND c.cursor_status = 'ready'
    RETURNING c.lease_expires_at INTO v_new_expiry;

    IF NOT FOUND THEN
        RETURN pg_catalog.jsonb_build_object('outcome', 'stale_lease');
    END IF;

    UPDATE crm_runtime.provider_update_batches AS b
    SET lease_expires_at = v_new_expiry,
        lease_heartbeat_at = v_now
    WHERE b.provider_update_batch_id = p_provider_update_batch_id
      AND b.business_id = p_business_id
      AND b.channel = p_channel
      AND b.channel_account_id = p_channel_account_id
      AND b.worker_id = p_worker_id
      AND b.lease_generation = p_lease_generation
      AND b.batch_status = 'claimed';

    IF NOT FOUND THEN
        RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'provider batch/cursor lease state diverged';
    END IF;

    RETURN pg_catalog.jsonb_build_object('outcome', 'extended', 'lease_expires_at', v_new_expiry);
END;
$function$;

CREATE OR REPLACE FUNCTION crm_runtime.finalize_provider_update(
    p_business_id text,
    p_channel text,
    p_channel_account_id text,
    p_provider_update_batch_id uuid,
    p_provider_update_id numeric,
    p_worker_id text,
    p_lease_generation bigint,
    p_outcome text,
    p_inbound_message_id uuid,
    p_error_code text
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, crm_control, crm_runtime
AS $function$
DECLARE
    v_cursor crm_runtime.provider_update_cursors%ROWTYPE;
    v_batch crm_runtime.provider_update_batches%ROWTYPE;
    v_journal crm_runtime.provider_update_journal%ROWTYPE;
BEGIN
    IF p_outcome IS NULL OR p_outcome NOT IN ('dispatched','ignored','review_required') THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'invalid provider update terminal outcome';
    END IF;
    IF (p_outcome = 'dispatched') <> (p_inbound_message_id IS NOT NULL) THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'dispatched requires an inbound ID; other outcomes forbid one';
    END IF;

    SELECT c.* INTO v_cursor
    FROM crm_runtime.provider_update_cursors AS c
    WHERE c.business_id = p_business_id
      AND c.channel = p_channel
      AND c.channel_account_id = p_channel_account_id
    FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'provider update cursor not found';
    END IF;

    SELECT b.* INTO v_batch
    FROM crm_runtime.provider_update_batches AS b
    WHERE b.provider_update_batch_id = p_provider_update_batch_id
      AND b.business_id = p_business_id
      AND b.channel = p_channel
      AND b.channel_account_id = p_channel_account_id
    FOR UPDATE;
    IF NOT FOUND
       OR v_cursor.cursor_status <> 'ready'
       OR v_cursor.active_batch_id IS DISTINCT FROM p_provider_update_batch_id
       OR v_cursor.lease_owner IS DISTINCT FROM p_worker_id
       OR v_cursor.lease_generation IS DISTINCT FROM p_lease_generation
       OR v_cursor.lease_expires_at <= clock_timestamp()
       OR v_batch.worker_id IS DISTINCT FROM p_worker_id
       OR v_batch.lease_generation IS DISTINCT FROM p_lease_generation
       OR v_batch.batch_status <> 'claimed' THEN
        RETURN pg_catalog.jsonb_build_object('outcome', 'stale_lease');
    END IF;

    SELECT j.* INTO v_journal
    FROM crm_runtime.provider_update_journal AS j
    WHERE j.business_id = p_business_id
      AND j.channel = p_channel
      AND j.channel_account_id = p_channel_account_id
      AND j.provider_update_id_numeric = p_provider_update_id
      AND j.active_batch_id = p_provider_update_batch_id
    FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION USING ERRCODE = 'P0002', MESSAGE = 'provider update is not part of the frozen batch';
    END IF;

    IF v_journal.handling_status IN ('dispatched','ignored') THEN
        IF v_journal.handling_status = p_outcome THEN
            RETURN pg_catalog.jsonb_build_object('outcome', 'duplicate_noop');
        END IF;
        RETURN pg_catalog.jsonb_build_object('outcome', 'review_required', 'reason', 'terminal_update_outcome_conflict');
    END IF;
    IF v_journal.handling_status <> 'claimed' THEN
        RETURN pg_catalog.jsonb_build_object(
            'outcome', 'review_required',
            'reason', 'provider_update_not_claimed_or_lease_was_fenced',
            'handling_status', v_journal.handling_status
        );
    END IF;

    IF p_outcome = 'dispatched' THEN
        IF v_journal.event_type <> 'private_text_message'
           OR v_journal.conversation_id IS NULL
           OR v_journal.platform_user_id IS NULL THEN
            RAISE EXCEPTION USING ERRCODE = '23514', MESSAGE = 'only a fully routed private text update can be dispatched';
        END IF;
        IF NOT EXISTS (
            SELECT 1 FROM crm_runtime.inbound_messages AS im
            WHERE im.inbound_message_id = p_inbound_message_id
              AND im.business_id = p_business_id
              AND im.channel = p_channel
              AND im.channel_account_id = p_channel_account_id
              AND im.provider_update_id = v_journal.provider_update_id_text
              AND im.conversation_id = v_journal.conversation_id
              AND im.platform_user_id = v_journal.platform_user_id
              AND im.provider_message_id IS NOT DISTINCT FROM v_journal.provider_message_id
              AND im.provider_event_at IS NOT DISTINCT FROM v_journal.provider_event_at
        ) THEN
            RAISE EXCEPTION USING ERRCODE = '23503', MESSAGE = 'inbound message does not match provider update identity/account scope';
        END IF;
    END IF;

    UPDATE crm_runtime.provider_update_journal
    SET handling_status = p_outcome,
        inbound_message_id = p_inbound_message_id,
        handled_at = CASE WHEN p_outcome IN ('dispatched','ignored') THEN clock_timestamp() ELSE NULL END,
        last_error_code = p_error_code
    WHERE provider_update_journal_id = v_journal.provider_update_journal_id;

    IF p_outcome = 'review_required' THEN
        -- Stop this worker immediately; retain the frozen range for operator resolution.
        UPDATE crm_runtime.provider_update_batches
        SET batch_status = 'retry_scheduled',
            worker_id = NULL,
            lease_expires_at = NULL,
            lease_heartbeat_at = NULL,
            next_attempt_at = clock_timestamp(),
            last_error_code = left(coalesce(p_error_code, 'provider_update_review_required'), 200)
        WHERE provider_update_batch_id = p_provider_update_batch_id
          AND batch_status = 'claimed';
        UPDATE crm_runtime.provider_update_cursors
        SET cursor_status = 'review_hold',
            lease_owner = NULL,
            lease_expires_at = NULL,
            lease_heartbeat_at = NULL,
            lease_generation = lease_generation + 1,
            row_version = row_version + 1,
            updated_at = clock_timestamp()
        WHERE business_id = p_business_id
          AND channel = p_channel
          AND channel_account_id = p_channel_account_id;
    END IF;

    RETURN pg_catalog.jsonb_build_object('outcome', p_outcome);
END;
$function$;

CREATE OR REPLACE FUNCTION crm_runtime.complete_provider_update_batch(
    p_business_id text,
    p_channel text,
    p_channel_account_id text,
    p_provider_update_batch_id uuid,
    p_worker_id text,
    p_lease_generation bigint
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, crm_control, crm_runtime
AS $function$
DECLARE
    v_cursor crm_runtime.provider_update_cursors%ROWTYPE;
    v_batch crm_runtime.provider_update_batches%ROWTYPE;
    v_total bigint;
    v_terminal bigint;
    v_now timestamptz := clock_timestamp();
BEGIN
    SELECT c.* INTO v_cursor
    FROM crm_runtime.provider_update_cursors AS c
    WHERE c.business_id = p_business_id
      AND c.channel = p_channel
      AND c.channel_account_id = p_channel_account_id
    FOR UPDATE;
    IF NOT FOUND THEN
        RETURN pg_catalog.jsonb_build_object('outcome', 'cursor_not_found');
    END IF;

    SELECT b.* INTO v_batch
    FROM crm_runtime.provider_update_batches AS b
    WHERE b.provider_update_batch_id = p_provider_update_batch_id
      AND b.business_id = p_business_id
      AND b.channel = p_channel
      AND b.channel_account_id = p_channel_account_id
    FOR UPDATE;
    IF NOT FOUND
       OR v_cursor.cursor_status <> 'ready'
       OR v_cursor.active_batch_id IS DISTINCT FROM p_provider_update_batch_id
       OR v_cursor.lease_owner IS DISTINCT FROM p_worker_id
       OR v_cursor.lease_generation IS DISTINCT FROM p_lease_generation
       OR v_cursor.lease_expires_at <= v_now
       OR v_batch.worker_id IS DISTINCT FROM p_worker_id
       OR v_batch.lease_generation IS DISTINCT FROM p_lease_generation
       OR v_batch.batch_status <> 'claimed' THEN
        RETURN pg_catalog.jsonb_build_object('outcome', 'stale_lease');
    END IF;

    SELECT count(*),
           count(*) FILTER (WHERE j.handling_status IN ('dispatched','ignored'))
    INTO v_total, v_terminal
    FROM crm_runtime.provider_update_journal AS j
    WHERE j.active_batch_id = p_provider_update_batch_id
      AND j.business_id = p_business_id
      AND j.channel = p_channel
      AND j.channel_account_id = p_channel_account_id;

    IF v_total <> (v_batch.last_update_id - v_batch.first_update_id + 1)::bigint
       OR v_terminal <> v_total THEN
        RETURN pg_catalog.jsonb_build_object(
            'outcome', 'not_terminal',
            'journal_rows', v_total,
            'terminal_rows', v_terminal
        );
    END IF;

    UPDATE crm_runtime.provider_update_batches
    SET batch_status = 'completed',
        worker_id = NULL,
        lease_expires_at = NULL,
        lease_heartbeat_at = NULL,
        completed_at = v_now,
        next_attempt_at = NULL
    WHERE provider_update_batch_id = p_provider_update_batch_id;

    UPDATE crm_runtime.provider_update_cursors
    SET last_contiguous_update_id = v_batch.last_update_id,
        active_batch_id = NULL,
        lease_owner = NULL,
        lease_expires_at = NULL,
        lease_heartbeat_at = NULL,
        row_version = row_version + 1,
        updated_at = v_now
    WHERE business_id = p_business_id
      AND channel = p_channel
      AND channel_account_id = p_channel_account_id;

    RETURN pg_catalog.jsonb_build_object(
        'outcome', 'completed',
        'last_contiguous_update_id', v_batch.last_update_id
    );
END;
$function$;

CREATE OR REPLACE FUNCTION crm_runtime.retry_provider_update_batch(
    p_business_id text,
    p_channel text,
    p_channel_account_id text,
    p_provider_update_batch_id uuid,
    p_worker_id text,
    p_lease_generation bigint,
    p_retry_at timestamptz,
    p_error_code text
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, crm_control, crm_runtime
AS $function$
DECLARE
    v_cursor crm_runtime.provider_update_cursors%ROWTYPE;
    v_batch crm_runtime.provider_update_batches%ROWTYPE;
    v_max_attempts integer;
    v_now timestamptz := clock_timestamp();
    v_attempt integer;
BEGIN
    IF p_retry_at IS NULL OR p_retry_at < v_now THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'retry_at must be now or in the future';
    END IF;

    PERFORM 1
    FROM crm_control.channel_accounts AS ca
    WHERE ca.business_id = p_business_id
      AND ca.channel = p_channel
      AND ca.channel_account_id = p_channel_account_id
      AND ca.verification_status = 'verified'
    FOR SHARE;
    IF NOT FOUND THEN
        RETURN pg_catalog.jsonb_build_object('outcome', 'account_unverified');
    END IF;

    SELECT c.* INTO v_cursor
    FROM crm_runtime.provider_update_cursors AS c
    WHERE c.business_id = p_business_id
      AND c.channel = p_channel
      AND c.channel_account_id = p_channel_account_id
    FOR UPDATE;
    IF NOT FOUND THEN
        RETURN pg_catalog.jsonb_build_object('outcome', 'cursor_not_found');
    END IF;

    SELECT b.* INTO v_batch
    FROM crm_runtime.provider_update_batches AS b
    WHERE b.provider_update_batch_id = p_provider_update_batch_id
      AND b.business_id = p_business_id
      AND b.channel = p_channel
      AND b.channel_account_id = p_channel_account_id
    FOR UPDATE;
    IF NOT FOUND
       OR v_cursor.active_batch_id IS DISTINCT FROM p_provider_update_batch_id
       OR v_cursor.lease_owner IS DISTINCT FROM p_worker_id
       OR v_cursor.lease_generation IS DISTINCT FROM p_lease_generation
       OR v_cursor.lease_expires_at <= v_now
       OR v_batch.worker_id IS DISTINCT FROM p_worker_id
       OR v_batch.lease_generation IS DISTINCT FROM p_lease_generation
       OR v_batch.batch_status <> 'claimed' THEN
        RETURN pg_catalog.jsonb_build_object('outcome', 'stale_lease');
    END IF;

    SELECT ca.max_processing_attempts INTO v_max_attempts
    FROM crm_control.channel_accounts AS ca
    WHERE ca.business_id = p_business_id
      AND ca.channel = p_channel
      AND ca.channel_account_id = p_channel_account_id;

    v_attempt := v_batch.processing_attempt_count + 1;
    IF v_attempt >= v_max_attempts THEN
        UPDATE crm_runtime.provider_update_batches
        SET batch_status = 'dead_letter',
            processing_attempt_count = v_attempt,
            worker_id = NULL,
            lease_expires_at = NULL,
            lease_heartbeat_at = NULL,
            last_error_code = left(coalesce(p_error_code, 'provider_update_attempt_limit'), 200)
        WHERE provider_update_batch_id = p_provider_update_batch_id;

        UPDATE crm_runtime.provider_update_cursors
        SET cursor_status = 'review_hold',
            lease_owner = NULL,
            lease_expires_at = NULL,
            lease_heartbeat_at = NULL,
            lease_generation = lease_generation + 1,
            row_version = row_version + 1,
            updated_at = v_now
        WHERE business_id = p_business_id
          AND channel = p_channel
          AND channel_account_id = p_channel_account_id;

        RETURN pg_catalog.jsonb_build_object('outcome', 'dead_letter', 'attempt_count', v_attempt);
    END IF;

    UPDATE crm_runtime.provider_update_batches
    SET batch_status = 'retry_scheduled',
        processing_attempt_count = v_attempt,
        worker_id = NULL,
        lease_expires_at = NULL,
        lease_heartbeat_at = NULL,
        next_attempt_at = p_retry_at,
        last_error_code = left(coalesce(p_error_code, 'provider_update_retry'), 200)
    WHERE provider_update_batch_id = p_provider_update_batch_id;

    UPDATE crm_runtime.provider_update_cursors
    SET lease_owner = NULL,
        lease_expires_at = NULL,
        lease_heartbeat_at = NULL,
        row_version = row_version + 1,
        updated_at = v_now
    WHERE business_id = p_business_id
      AND channel = p_channel
      AND channel_account_id = p_channel_account_id;

    RETURN pg_catalog.jsonb_build_object(
        'outcome', 'retry_scheduled',
        'retry_at', p_retry_at,
        'attempt_count', v_attempt
    );
END;
$function$;

CREATE OR REPLACE FUNCTION crm_runtime.resolve_provider_update_hold(
    p_business_id text,
    p_channel text,
    p_channel_account_id text,
    p_action text,
    p_provider_update_id numeric,
    p_advance_to_update_id numeric,
    p_reason text,
    p_approval_reference text
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, crm_control, crm_runtime
AS $function$
DECLARE
    v_cursor crm_runtime.provider_update_cursors%ROWTYPE;
    v_journal crm_runtime.provider_update_journal%ROWTYPE;
    v_batch crm_runtime.provider_update_batches%ROWTYPE;
    v_now timestamptz := clock_timestamp();
    v_pending bigint;
BEGIN
    IF p_action IS NULL
       OR p_action NOT IN ('ignore_review_event','accept_original_conflict','advance_gap')
       OR coalesce(btrim(p_reason), '') = ''
       OR coalesce(btrim(p_approval_reference), '') = '' THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'invalid provider hold resolution request';
    END IF;

    SELECT c.* INTO v_cursor
    FROM crm_runtime.provider_update_cursors AS c
    WHERE c.business_id = p_business_id
      AND c.channel = p_channel
      AND c.channel_account_id = p_channel_account_id
    FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'provider update cursor not found';
    END IF;

    IF p_action IN ('ignore_review_event','accept_original_conflict') THEN
        IF p_provider_update_id IS NULL OR p_advance_to_update_id IS NOT NULL THEN
            RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'update-specific resolution requires only provider_update_id';
        END IF;

        IF v_cursor.active_batch_id IS NOT NULL THEN
            SELECT b.* INTO v_batch
            FROM crm_runtime.provider_update_batches AS b
            WHERE b.provider_update_batch_id = v_cursor.active_batch_id
            FOR UPDATE;
            IF NOT FOUND THEN
                RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'active provider update batch is missing';
            END IF;
        END IF;

        SELECT j.* INTO v_journal
        FROM crm_runtime.provider_update_journal AS j
        WHERE j.business_id = p_business_id
          AND j.channel = p_channel
          AND j.channel_account_id = p_channel_account_id
          AND j.provider_update_id_numeric = p_provider_update_id
        FOR UPDATE;
        IF NOT FOUND THEN
            RAISE EXCEPTION USING ERRCODE = 'P0002', MESSAGE = 'provider update journal row not found';
        END IF;

        IF p_action = 'ignore_review_event' THEN
            IF v_journal.handling_status <> 'review_required' THEN
                RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'only a review_required update can be intentionally ignored';
            END IF;
            UPDATE crm_runtime.provider_update_journal
            SET handling_status = 'ignored',
                handled_at = v_now,
                last_error_code = NULL
            WHERE provider_update_journal_id = v_journal.provider_update_journal_id;
        ELSE
            IF NOT EXISTS (
                SELECT 1
                FROM crm_runtime.provider_update_conflicts AS cf
                WHERE cf.provider_update_journal_id = v_journal.provider_update_journal_id
            ) THEN
                RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'no payload conflict exists for this update ID';
            END IF;
            IF v_journal.handling_status = 'review_required' THEN
                UPDATE crm_runtime.provider_update_journal
                SET handling_status = 'received',
                    handled_at = NULL,
                    last_error_code = NULL
                WHERE provider_update_journal_id = v_journal.provider_update_journal_id;
            END IF;
        END IF;

        IF v_cursor.active_batch_id IS NOT NULL
           AND v_batch.batch_status IN ('claimed','retry_scheduled') THEN
            UPDATE crm_runtime.provider_update_batches
            SET batch_status = 'retry_scheduled',
                worker_id = NULL,
                lease_expires_at = NULL,
                lease_heartbeat_at = NULL,
                next_attempt_at = v_now,
                last_error_code = 'operator_resolved_provider_update_hold'
            WHERE provider_update_batch_id = v_batch.provider_update_batch_id;
            UPDATE crm_runtime.provider_update_cursors
            SET cursor_status = 'ready',
                lease_owner = NULL,
                lease_expires_at = NULL,
                lease_heartbeat_at = NULL,
                lease_generation = lease_generation + 1,
                row_version = row_version + 1,
                updated_at = v_now
            WHERE business_id = p_business_id
              AND channel = p_channel
              AND channel_account_id = p_channel_account_id;
        ELSIF v_cursor.active_batch_id IS NOT NULL THEN
            -- Resolving one update does not release a dead-lettered or inconsistent
            -- active batch. A separate operator release procedure is still required.
            UPDATE crm_runtime.provider_update_cursors
            SET cursor_status = 'review_hold',
                lease_owner = NULL,
                lease_expires_at = NULL,
                lease_heartbeat_at = NULL,
                row_version = row_version + 1,
                updated_at = v_now
            WHERE business_id = p_business_id
              AND channel = p_channel
              AND channel_account_id = p_channel_account_id;
        ELSE
            UPDATE crm_runtime.provider_update_cursors
            SET cursor_status = 'ready',
                row_version = row_version + 1,
                updated_at = v_now
            WHERE business_id = p_business_id
              AND channel = p_channel
              AND channel_account_id = p_channel_account_id;
        END IF;

        INSERT INTO crm_runtime.provider_update_operations (
            provider_update_operation_id, business_id, channel, channel_account_id,
            operation_type, provider_update_id_numeric, actor, reason, approval_reference,
            operation_metadata
        )
        VALUES (
            pg_catalog.gen_random_uuid(), p_business_id, p_channel, p_channel_account_id,
            CASE WHEN p_action = 'ignore_review_event'
                 THEN 'review_event_ignored' ELSE 'original_payload_accepted' END,
            p_provider_update_id, session_user, p_reason, p_approval_reference,
            pg_catalog.jsonb_build_object('previous_handling_status', v_journal.handling_status)
        );

        RETURN pg_catalog.jsonb_build_object(
            'outcome', CASE
                WHEN v_cursor.active_batch_id IS NOT NULL
                 AND v_batch.batch_status NOT IN ('claimed','retry_scheduled')
                THEN 'resolved_batch_still_held'
                ELSE 'resolved'
            END,
            'action', p_action
        );
    END IF;

    IF p_provider_update_id IS NOT NULL
       OR p_advance_to_update_id IS NULL
       OR p_advance_to_update_id <= v_cursor.last_contiguous_update_id
       OR p_advance_to_update_id > v_cursor.max_seen_update_id
       OR v_cursor.cursor_status <> 'gap_hold'
       OR v_cursor.active_batch_id IS NOT NULL THEN
        RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'gap advance is not valid for the current cursor state';
    END IF;

    SELECT count(*) INTO v_pending
    FROM crm_runtime.provider_update_journal AS j
    WHERE j.business_id = p_business_id
      AND j.channel = p_channel
      AND j.channel_account_id = p_channel_account_id
      AND j.provider_update_id_numeric > v_cursor.last_contiguous_update_id
      AND j.provider_update_id_numeric <= p_advance_to_update_id
      AND j.handling_status NOT IN ('dispatched','ignored');

    IF v_pending <> 0 THEN
        RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'cannot advance gap while known updates in the range are nonterminal';
    END IF;

    UPDATE crm_runtime.provider_update_cursors
    SET last_contiguous_update_id = p_advance_to_update_id,
        cursor_status = 'ready',
        gap_opened_at = NULL,
        row_version = row_version + 1,
        updated_at = v_now
    WHERE business_id = p_business_id
      AND channel = p_channel
      AND channel_account_id = p_channel_account_id;

    INSERT INTO crm_runtime.provider_update_operations (
        provider_update_operation_id, business_id, channel, channel_account_id,
        operation_type, from_update_id, to_update_id, actor, reason, approval_reference
    )
    VALUES (
        pg_catalog.gen_random_uuid(), p_business_id, p_channel, p_channel_account_id,
        'gap_advanced', v_cursor.last_contiguous_update_id, p_advance_to_update_id,
        session_user, p_reason, p_approval_reference
    );

    RETURN pg_catalog.jsonb_build_object(
        'outcome', 'gap_advanced',
        'from_update_id', v_cursor.last_contiguous_update_id,
        'to_update_id', p_advance_to_update_id
    );
END;
$function$;


CREATE OR REPLACE FUNCTION crm_runtime.release_provider_update_dead_letter(
    p_business_id text, p_channel text, p_channel_account_id text,
    p_provider_update_batch_id uuid, p_reason text, p_approval_reference text
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, crm_control, crm_runtime
AS $function$
DECLARE
    v_cursor crm_runtime.provider_update_cursors%ROWTYPE;
    v_batch crm_runtime.provider_update_batches%ROWTYPE;
    v_total bigint;
    v_review_required bigint;
    v_account_enabled boolean;
    v_now timestamptz := clock_timestamp();
BEGIN
    IF coalesce(btrim(p_business_id), '') = ''
       OR coalesce(btrim(p_channel), '') = ''
       OR coalesce(btrim(p_channel_account_id), '') = ''
       OR p_provider_update_batch_id IS NULL
       OR coalesce(btrim(p_reason), '') = ''
       OR coalesce(btrim(p_approval_reference), '') = '' THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'invalid dead-letter release parameters';
    END IF;

    -- Preserve account -> cursor -> batch lock order used by provider runtime APIs.
    SELECT ca.enabled INTO v_account_enabled
    FROM crm_control.channel_accounts AS ca
    WHERE ca.business_id = p_business_id
      AND ca.channel = p_channel
      AND ca.channel_account_id = p_channel_account_id
      AND ca.verification_status = 'verified'
    FOR SHARE;
    IF NOT FOUND OR NOT v_account_enabled THEN
        RETURN pg_catalog.jsonb_build_object('outcome', 'account_unverified_or_disabled');
    END IF;

    SELECT c.* INTO v_cursor
    FROM crm_runtime.provider_update_cursors AS c
    WHERE c.business_id = p_business_id
      AND c.channel = p_channel
      AND c.channel_account_id = p_channel_account_id
    FOR UPDATE;
    IF NOT FOUND THEN
        RETURN pg_catalog.jsonb_build_object('outcome', 'cursor_not_found');
    END IF;
    IF v_cursor.cursor_status <> 'review_hold'
       OR v_cursor.active_batch_id IS DISTINCT FROM p_provider_update_batch_id
       OR v_cursor.lease_owner IS NOT NULL
       OR v_cursor.lease_expires_at IS NOT NULL
       OR v_cursor.lease_heartbeat_at IS NOT NULL THEN
        RETURN pg_catalog.jsonb_build_object('outcome', 'not_releasable', 'reason', 'cursor_not_held_for_this_batch');
    END IF;

    SELECT b.* INTO v_batch
    FROM crm_runtime.provider_update_batches AS b
    WHERE b.provider_update_batch_id = p_provider_update_batch_id
      AND b.business_id = p_business_id
      AND b.channel = p_channel
      AND b.channel_account_id = p_channel_account_id
    FOR UPDATE;
    IF NOT FOUND THEN
        RETURN pg_catalog.jsonb_build_object('outcome', 'batch_not_found');
    END IF;
    IF v_batch.batch_status <> 'dead_letter'
       OR v_batch.worker_id IS NOT NULL
       OR v_batch.lease_expires_at IS NOT NULL
       OR v_batch.lease_heartbeat_at IS NOT NULL THEN
        RETURN pg_catalog.jsonb_build_object('outcome', 'not_releasable', 'reason', 'batch_is_not_dead_lettered');
    END IF;

    SELECT count(*), count(*) FILTER (WHERE j.handling_status = 'review_required')
    INTO v_total, v_review_required
    FROM crm_runtime.provider_update_journal AS j
    WHERE j.active_batch_id = p_provider_update_batch_id
      AND j.business_id = p_business_id
      AND j.channel = p_channel
      AND j.channel_account_id = p_channel_account_id;

    IF v_total <> (v_batch.last_update_id - v_batch.first_update_id + 1)::bigint THEN
        RAISE EXCEPTION USING ERRCODE = '23514', MESSAGE = 'dead-letter batch journal range is incomplete';
    END IF;
    IF v_review_required > 0 THEN
        RETURN pg_catalog.jsonb_build_object('outcome', 'review_required', 'unresolved_updates', v_review_required);
    END IF;

    -- Explicit operator approval resets a fresh bounded attempt/reclaim window.
    -- It preserves the frozen range and every original provider journal payload.
    UPDATE crm_runtime.provider_update_batches
    SET batch_status = 'retry_scheduled', worker_id = NULL,
        lease_expires_at = NULL, lease_heartbeat_at = NULL,
        processing_attempt_count = 0, lease_reclaim_count = 0,
        next_attempt_at = v_now, last_error_code = 'operator_released_dead_letter'
    WHERE provider_update_batch_id = p_provider_update_batch_id;

    UPDATE crm_runtime.provider_update_cursors
    SET cursor_status = 'ready', lease_owner = NULL,
        lease_expires_at = NULL, lease_heartbeat_at = NULL,
        lease_generation = lease_generation + 1, row_version = row_version + 1,
        updated_at = v_now
    WHERE business_id = p_business_id
      AND channel = p_channel
      AND channel_account_id = p_channel_account_id;

    INSERT INTO crm_runtime.provider_update_operations (
        provider_update_operation_id, business_id, channel, channel_account_id,
        operation_type, from_update_id, to_update_id, actor, reason,
        approval_reference, operation_metadata
    )
    VALUES (
        pg_catalog.gen_random_uuid(), p_business_id, p_channel, p_channel_account_id,
        'dead_letter_released', v_batch.first_update_id, v_batch.last_update_id,
        session_user, p_reason, p_approval_reference,
        pg_catalog.jsonb_build_object(
            'provider_update_batch_id', p_provider_update_batch_id,
            'previous_error_code', v_batch.last_error_code,
            'previous_processing_attempt_count', v_batch.processing_attempt_count,
            'previous_lease_reclaim_count', v_batch.lease_reclaim_count,
            'attempt_budgets_reset', true
        )
    );

    RETURN pg_catalog.jsonb_build_object(
        'outcome', 'released',
        'provider_update_batch_id', p_provider_update_batch_id,
        'first_update_id', v_batch.first_update_id,
        'last_update_id', v_batch.last_update_id,
        'cursor_fence_generation', v_cursor.lease_generation + 1
    );
END;
$function$;

REVOKE ALL ON TABLE
    crm_runtime.provider_update_cursors,
    crm_runtime.provider_update_batches,
    crm_runtime.provider_update_journal,
    crm_runtime.provider_update_conflicts,
    crm_runtime.provider_update_operations
FROM PUBLIC, crm_runtime;

REVOKE ALL ON FUNCTION crm_runtime.initialize_provider_update_cursor(text,text,text,numeric,text) FROM PUBLIC;
REVOKE ALL ON FUNCTION crm_runtime.record_provider_update(text,text,text,text,text,text,jsonb,text,text,text,timestamptz) FROM PUBLIC;
REVOKE ALL ON FUNCTION crm_runtime.claim_provider_update_batch(text,text,text,text,integer,integer,integer) FROM PUBLIC;
REVOKE ALL ON FUNCTION crm_runtime.read_claimed_provider_updates(text,text,text,uuid,text,bigint) FROM PUBLIC;
REVOKE ALL ON FUNCTION crm_runtime.heartbeat_provider_update_batch(text,text,text,uuid,text,bigint,integer) FROM PUBLIC;
REVOKE ALL ON FUNCTION crm_runtime.finalize_provider_update(text,text,text,uuid,numeric,text,bigint,text,uuid,text) FROM PUBLIC;
REVOKE ALL ON FUNCTION crm_runtime.complete_provider_update_batch(text,text,text,uuid,text,bigint) FROM PUBLIC;
REVOKE ALL ON FUNCTION crm_runtime.retry_provider_update_batch(text,text,text,uuid,text,bigint,timestamptz,text) FROM PUBLIC;
REVOKE ALL ON FUNCTION crm_runtime.resolve_provider_update_hold(text,text,text,text,numeric,numeric,text,text) FROM PUBLIC;
REVOKE ALL ON FUNCTION crm_runtime.release_provider_update_dead_letter(text,text,text,uuid,text,text) FROM PUBLIC;

GRANT USAGE ON SCHEMA crm_runtime TO crm_runtime, crm_migrator;
GRANT EXECUTE ON FUNCTION crm_runtime.record_provider_update(text,text,text,text,text,text,jsonb,text,text,text,timestamptz) TO crm_runtime;
GRANT EXECUTE ON FUNCTION crm_runtime.claim_provider_update_batch(text,text,text,text,integer,integer,integer) TO crm_runtime;
GRANT EXECUTE ON FUNCTION crm_runtime.read_claimed_provider_updates(text,text,text,uuid,text,bigint) TO crm_runtime;
GRANT EXECUTE ON FUNCTION crm_runtime.heartbeat_provider_update_batch(text,text,text,uuid,text,bigint,integer) TO crm_runtime;
GRANT EXECUTE ON FUNCTION crm_runtime.finalize_provider_update(text,text,text,uuid,numeric,text,bigint,text,uuid,text) TO crm_runtime;
GRANT EXECUTE ON FUNCTION crm_runtime.complete_provider_update_batch(text,text,text,uuid,text,bigint) TO crm_runtime;
GRANT EXECUTE ON FUNCTION crm_runtime.retry_provider_update_batch(text,text,text,uuid,text,bigint,timestamptz,text) TO crm_runtime;
GRANT EXECUTE ON FUNCTION crm_runtime.initialize_provider_update_cursor(text,text,text,numeric,text) TO crm_migrator;
GRANT EXECUTE ON FUNCTION crm_runtime.resolve_provider_update_hold(text,text,text,text,numeric,numeric,text,text) TO crm_migrator;
GRANT EXECUTE ON FUNCTION crm_runtime.release_provider_update_dead_letter(text,text,text,uuid,text,text) TO crm_migrator;

INSERT INTO crm_control.schema_migrations (migration_id, description, checksum_sha256)
VALUES (
    '003_phase1_provider_update_ordering',
    'Account-level provider update journal, ordered batches, cursor and audited hold resolution',
    '2f1274866f61b02a90362bf83fe3a21d9300f832b130887e76b9208f0c8b0295'
);

COMMIT;
