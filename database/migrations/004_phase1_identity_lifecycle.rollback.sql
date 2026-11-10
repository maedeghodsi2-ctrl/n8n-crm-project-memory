-- Rollback for 004_phase1_identity_lifecycle
-- Status: DESIGN DRAFT ONLY. Use only in the same approved disposable PostgreSQL 17 sandbox.
-- Stop identity-resolution and CRM worker callers first.
-- Inspect/reconcile revoked or superseded rows before rollback; old status checks cannot represent them.

BEGIN;
SET LOCAL ROLE crm_owner;

-- Never discard real identity-operation audit history or lifecycle states silently.
DO $rollback_guard$
DECLARE
    v_audit_rows bigint;
    v_closed_identities bigint;
    v_incompatible_statuses bigint;
BEGIN
    SELECT count(*) INTO v_audit_rows
    FROM crm_identity.identity_operations;

    SELECT count(*) INTO v_closed_identities
    FROM crm_identity.customer_channel_identities
    WHERE verification_status IN ('revoked','superseded');

    SELECT count(*) INTO v_incompatible_statuses
    FROM crm_identity.customer_channel_identities
    WHERE verification_status NOT IN ('unverified','verified','review_required');

    IF v_audit_rows>0 OR v_closed_identities>0 OR v_incompatible_statuses>0 THEN
        RAISE EXCEPTION USING ERRCODE='55000',
            MESSAGE='migration 004 rollback blocked: archive identity_operations and explicitly reconcile rejected/revoked/superseded identity rows before rollback',
            DETAIL=pg_catalog.jsonb_build_object(
                'identity_operation_rows',v_audit_rows,
                'revoked_or_superseded_rows',v_closed_identities,
                'incompatible_status_rows',v_incompatible_statuses
            )::text;
    END IF;
END;
$rollback_guard$;

DROP FUNCTION IF EXISTS crm_runtime.list_identity_review_inbounds(uuid,integer);
DROP FUNCTION IF EXISTS crm_runtime.rebind_customer_identity(uuid,text,text,text,text,text);
DROP FUNCTION IF EXISTS crm_runtime.revoke_customer_identity(uuid,text,text,text,text);
DROP FUNCTION IF EXISTS crm_runtime.reject_customer_identity(uuid,text,text,text,text);
DROP FUNCTION IF EXISTS crm_runtime.verify_customer_identity(uuid,text,text,text,text);
DROP FUNCTION IF EXISTS crm_runtime.provision_customer_identity(text,text,text,text,text,text,text,text,text,text);
DROP FUNCTION IF EXISTS crm_runtime.identity_pending_work_state(uuid);
DROP FUNCTION IF EXISTS crm_runtime.write_identity_operation(text,text,text,uuid,uuid,text,text,text,text,text,text,text,jsonb,jsonb);
DROP FUNCTION IF EXISTS crm_runtime.identity_operation_replay(text,text,jsonb);

DROP INDEX IF EXISTS crm_identity.identity_operations_scope_history;
DROP TABLE IF EXISTS crm_identity.identity_operations;
DROP INDEX IF EXISTS crm_identity.customer_channel_identities_customer_history;
DROP INDEX IF EXISTS crm_identity.customer_channel_identities_one_open_candidate_per_participant;

ALTER TABLE crm_identity.customer_channel_identities
 DROP CONSTRAINT IF EXISTS customer_channel_identities_lifecycle_check,
 DROP CONSTRAINT IF EXISTS customer_channel_identities_verification_status_check,
 DROP COLUMN IF EXISTS closure_reason,
 DROP COLUMN IF EXISTS closed_at,
 DROP COLUMN IF EXISTS valid_until,
 DROP COLUMN IF EXISTS valid_from;
ALTER TABLE crm_identity.customer_channel_identities
 ADD CONSTRAINT customer_channel_identities_verification_status_check
 CHECK (verification_status IN ('unverified','verified','rejected','review_required'));

-- Restore the exact 002 inbound acceptance function before removing the additive 004 layer.
CREATE OR REPLACE FUNCTION crm_runtime.accept_inbound_message(
    p_business_id text,
    p_channel text,
    p_channel_account_id text,
    p_idempotency_key text,
    p_provider_event_key text,
    p_provider_update_id text,
    p_provider_message_id text,
    p_provider_order_key text,
    p_provider_event_at timestamptz,
    p_conversation_id text,
    p_platform_user_id text,
    p_payload_sha256 text,
    p_canonical_payload jsonb,
    p_payload_reference text
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, crm_control, crm_identity, crm_runtime
AS $function$
DECLARE
    v_existing record;
    v_customer_id text;
    v_identity_id uuid;
    v_identity_status text;
    v_inbound_id uuid;
    v_sequence bigint;
    v_conflict_type text;
    v_conflicting_identity jsonb;
    v_quiet_ms integer;
    v_max_wait_ms integer;
    v_account_enabled boolean;
    v_now timestamptz := pg_catalog.clock_timestamp();
BEGIN
    IF coalesce(btrim(p_business_id), '') = ''
       OR coalesce(btrim(p_channel), '') = ''
       OR coalesce(btrim(p_channel_account_id), '') = ''
       OR coalesce(btrim(p_idempotency_key), '') = ''
       OR coalesce(btrim(p_conversation_id), '') = ''
       OR coalesce(btrim(p_platform_user_id), '') = '' THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'required inbound scope/key fields are missing';
    END IF;
    IF p_payload_sha256 IS NULL OR p_payload_sha256 !~ '^[0-9a-f]{64}$'
       OR p_canonical_payload IS NULL OR jsonb_typeof(p_canonical_payload) <> 'object' THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'invalid payload fingerprint or canonical payload';
    END IF;

    SELECT ca.debounce_quiet_ms, ca.debounce_max_wait_ms, ca.enabled
    INTO v_quiet_ms, v_max_wait_ms, v_account_enabled
    FROM crm_control.channel_accounts AS ca
    WHERE ca.business_id = p_business_id
      AND ca.channel = p_channel
      AND ca.channel_account_id = p_channel_account_id
      AND ca.verification_status = 'verified'
    FOR SHARE;
    IF NOT FOUND THEN
        RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'channel account is not trusted, verified and enabled';
    END IF;

    PERFORM pg_catalog.pg_advisory_xact_lock(
        pg_catalog.hashtextextended(
            p_business_id || chr(31) || p_channel || chr(31) ||
            p_channel_account_id || chr(31) || p_idempotency_key, 0
        )
    );

    SELECT im.inbound_message_id, im.payload_sha256, im.conversation_id,
           im.platform_user_id, im.received_sequence, im.identity_status,
           im.provider_event_key, im.provider_update_id, im.provider_message_id,
           im.provider_order_key, im.provider_event_at
    INTO v_existing
    FROM crm_runtime.inbound_messages AS im
    WHERE im.business_id = p_business_id
      AND im.channel = p_channel
      AND im.channel_account_id = p_channel_account_id
      AND im.idempotency_key = p_idempotency_key
    FOR UPDATE;

    IF FOUND THEN
        IF v_existing.payload_sha256 = p_payload_sha256
           AND v_existing.conversation_id = p_conversation_id
           AND v_existing.platform_user_id = p_platform_user_id
           AND v_existing.provider_event_key IS NOT DISTINCT FROM p_provider_event_key
           AND v_existing.provider_update_id IS NOT DISTINCT FROM p_provider_update_id
           AND v_existing.provider_message_id IS NOT DISTINCT FROM p_provider_message_id
           AND v_existing.provider_order_key IS NOT DISTINCT FROM p_provider_order_key
           AND v_existing.provider_event_at IS NOT DISTINCT FROM p_provider_event_at THEN
            RETURN pg_catalog.jsonb_build_object(
                'outcome', 'duplicate_noop',
                'inbound_message_id', v_existing.inbound_message_id,
                'received_sequence', v_existing.received_sequence,
                'identity_status', v_existing.identity_status
            );
        END IF;

        v_conflict_type := CASE
            WHEN v_existing.conversation_id IS DISTINCT FROM p_conversation_id
              OR v_existing.platform_user_id IS DISTINCT FROM p_platform_user_id
            THEN 'trusted_identity_mismatch'
            WHEN v_existing.provider_event_key IS DISTINCT FROM p_provider_event_key
              OR v_existing.provider_update_id IS DISTINCT FROM p_provider_update_id
              OR v_existing.provider_message_id IS DISTINCT FROM p_provider_message_id
              OR v_existing.provider_order_key IS DISTINCT FROM p_provider_order_key
              OR v_existing.provider_event_at IS DISTINCT FROM p_provider_event_at
            THEN 'provider_key_collision'
            ELSE 'payload_hash_mismatch'
        END;
        v_conflicting_identity := pg_catalog.jsonb_build_object(
            'conversation_id', p_conversation_id,
            'platform_user_id', p_platform_user_id,
            'provider_event_key', p_provider_event_key,
            'provider_update_id', p_provider_update_id,
            'provider_message_id', p_provider_message_id,
            'provider_order_key', p_provider_order_key,
            'provider_event_at', p_provider_event_at
        );

        INSERT INTO crm_runtime.inbound_conflicts AS current_conflict (
            inbound_conflict_id, inbound_message_id, conflicting_payload_sha256,
            conflict_type, conflicting_identity, diagnostic
        )
        VALUES (
            pg_catalog.gen_random_uuid(), v_existing.inbound_message_id, p_payload_sha256,
            v_conflict_type, v_conflicting_identity,
            pg_catalog.jsonb_build_object('source', 'accept_inbound_message')
        )
        ON CONFLICT (
            inbound_message_id, conflicting_payload_sha256, conflict_type, conflicting_identity
        )
        DO UPDATE SET
            last_seen_at = pg_catalog.clock_timestamp(),
            occurrence_count = current_conflict.occurrence_count + 1;

        RETURN pg_catalog.jsonb_build_object(
            'outcome', 'review_required',
            'inbound_message_id', v_existing.inbound_message_id,
            'received_sequence', v_existing.received_sequence,
            'conflict_type', v_conflict_type
        );
    END IF;

    -- A previously accepted delivery remains idempotently acknowledgeable after account
    -- disablement. Disablement blocks only creation of a new inbox event.
    IF NOT v_account_enabled THEN
        RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'channel account is disabled for new inbound events';
    END IF;

    SELECT ci.identity_id, ci.customer_id
    INTO v_identity_id, v_customer_id
    FROM crm_identity.customer_channel_identities AS ci
    WHERE ci.business_id = p_business_id
      AND ci.channel = p_channel
      AND ci.channel_account_id = p_channel_account_id
      AND ci.platform_user_id = p_platform_user_id
      AND ci.verification_status = 'verified'
    FOR SHARE;

    IF FOUND THEN
        v_identity_status := 'verified';
    ELSE
        v_identity_id := NULL;
        v_customer_id := NULL;
        v_identity_status := 'identity_review';
    END IF;

    INSERT INTO crm_runtime.conversation_state (
        business_id, channel, channel_account_id, conversation_id
    )
    VALUES (p_business_id, p_channel, p_channel_account_id, p_conversation_id)
    ON CONFLICT (business_id, channel, channel_account_id, conversation_id) DO NOTHING;

    UPDATE crm_runtime.conversation_state AS cs
    SET received_sequence = cs.received_sequence + 1,
        pending_count = cs.pending_count + CASE WHEN v_customer_id IS NULL THEN 0 ELSE 1 END,
        first_pending_at = CASE
            WHEN v_customer_id IS NULL THEN cs.first_pending_at
            ELSE coalesce(cs.first_pending_at, v_now)
        END,
        last_pending_at = CASE
            WHEN v_customer_id IS NULL THEN cs.last_pending_at
            ELSE v_now
        END,
        next_attempt_at = CASE
            WHEN v_customer_id IS NULL THEN cs.next_attempt_at
            ELSE least(
                v_now + pg_catalog.make_interval(secs => v_quiet_ms::double precision / 1000.0),
                coalesce(cs.first_pending_at, v_now)
                    + pg_catalog.make_interval(secs => v_max_wait_ms::double precision / 1000.0)
            )
        END,
        row_version = cs.row_version + 1,
        updated_at = v_now
    WHERE cs.business_id = p_business_id
      AND cs.channel = p_channel
      AND cs.channel_account_id = p_channel_account_id
      AND cs.conversation_id = p_conversation_id
    RETURNING cs.received_sequence INTO v_sequence;

    v_inbound_id := pg_catalog.gen_random_uuid();
    INSERT INTO crm_runtime.inbound_messages (
        inbound_message_id, business_id, channel, channel_account_id,
        idempotency_key, provider_event_key, provider_update_id,
        provider_message_id, provider_order_key, provider_event_at,
        conversation_id, platform_user_id, identity_id, customer_id, identity_status,
        received_sequence, payload_sha256, canonical_payload,
        payload_reference, processing_status
    )
    VALUES (
        v_inbound_id, p_business_id, p_channel, p_channel_account_id,
        p_idempotency_key, p_provider_event_key, p_provider_update_id,
        p_provider_message_id, p_provider_order_key, p_provider_event_at,
        p_conversation_id, p_platform_user_id, v_identity_id, v_customer_id, v_identity_status,
        v_sequence, p_payload_sha256, p_canonical_payload,
        p_payload_reference,
        CASE WHEN v_customer_id IS NULL THEN 'identity_review' ELSE 'queued' END
    );

    RETURN pg_catalog.jsonb_build_object(
        'outcome', CASE WHEN v_customer_id IS NULL THEN 'identity_review' ELSE 'accepted_new' END,
        'inbound_message_id', v_inbound_id,
        'received_sequence', v_sequence,
        'identity_status', v_identity_status
    );
END;
$function$;


DELETE FROM crm_control.schema_migrations
WHERE migration_id = '004_phase1_identity_lifecycle';
COMMIT;
