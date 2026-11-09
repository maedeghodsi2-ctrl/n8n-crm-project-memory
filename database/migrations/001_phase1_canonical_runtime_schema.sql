-- Phase 1 PostgreSQL canonical runtime schema
-- Migration: 001_phase1_canonical_runtime_schema
-- Status: DESIGN DRAFT ONLY. DO NOT APPLY to the live database.
-- Target: PostgreSQL 17; execute only in an isolated synthetic database after approval.
-- Preconditions:
--   1) Roles crm_owner (NOLOGIN) and crm_migrator (controlled migration identity) exist.
--   2) The migration session is authorized to create objects owned by crm_owner.
--   3) A verified backup and isolated target have been selected.
--   4) No production workflow uses this schema yet.
-- This file intentionally creates no LOGIN role, password, credential, secret, or provider token.
-- Atomic application functions are a separate migration and are NOT implemented here.

BEGIN;

-- All objects are owned by the dedicated non-login schema owner.
SET LOCAL ROLE crm_owner;

CREATE SCHEMA crm_control AUTHORIZATION crm_owner;
CREATE SCHEMA crm_identity AUTHORIZATION crm_owner;
CREATE SCHEMA crm_runtime AUTHORIZATION crm_owner;

CREATE TABLE crm_control.schema_migrations (
    migration_id       text PRIMARY KEY,
    description        text NOT NULL,
    checksum_sha256    text NOT NULL CHECK (checksum_sha256 ~ '^[0-9a-f]{64}
    applied_at         timestamptz NOT NULL DEFAULT clock_timestamp(),
    applied_by         text NOT NULL DEFAULT session_user
);

CREATE TABLE crm_control.channel_accounts (
    business_id             text NOT NULL,
    channel                 text NOT NULL,
    channel_account_id      text NOT NULL,
    provider_account_id     text NOT NULL,
    credential_reference   text,
    enabled                 boolean NOT NULL DEFAULT false,
    verification_status     text NOT NULL DEFAULT 'unverified'
        CHECK (verification_status IN ('unverified','verified','rejected','disabled')),
    verified_at             timestamptz,
    debounce_quiet_ms       integer NOT NULL CHECK (debounce_quiet_ms >= 0),
    debounce_max_wait_ms    integer NOT NULL CHECK (debounce_max_wait_ms >= debounce_quiet_ms AND debounce_max_wait_ms <= 60000),
    max_processing_attempts integer NOT NULL CHECK (max_processing_attempts BETWEEN 1 AND 100),
    max_lease_reclaims       integer NOT NULL CHECK (max_lease_reclaims BETWEEN 0 AND 100),
    created_at              timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at              timestamptz NOT NULL DEFAULT clock_timestamp(),
    PRIMARY KEY (business_id, channel, channel_account_id),
    UNIQUE (channel, provider_account_id),
    CHECK (business_id <> '' AND channel <> '' AND channel_account_id <> '' AND provider_account_id <> ''),
    CHECK (verification_status <> 'verified' OR verified_at IS NOT NULL),
    CHECK (NOT enabled OR verification_status = 'verified')
);

CREATE TABLE crm_identity.customer_channel_identities (
    identity_id          uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    business_id          text NOT NULL,
    channel              text NOT NULL,
    channel_account_id   text NOT NULL,
    platform_user_id     text NOT NULL,
    customer_id          text NOT NULL,
    verification_status  text NOT NULL DEFAULT 'unverified'
        CHECK (verification_status IN ('unverified','verified','rejected','review_required')),
    verified_at          timestamptz,
    source_reference     text,
    created_at           timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at           timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (identity_id, business_id, channel, channel_account_id, platform_user_id, customer_id),
    FOREIGN KEY (business_id, channel, channel_account_id)
        REFERENCES crm_control.channel_accounts (business_id, channel, channel_account_id),
    CHECK (platform_user_id <> '' AND customer_id <> ''),
    CHECK (verification_status <> 'verified' OR verified_at IS NOT NULL)
);
CREATE UNIQUE INDEX customer_channel_identities_one_verified_uq
    ON crm_identity.customer_channel_identities
        (business_id, channel, channel_account_id, platform_user_id)
    WHERE verification_status = 'verified';
CREATE INDEX customer_channel_identities_customer_idx
    ON crm_identity.customer_channel_identities (business_id, customer_id);

CREATE TABLE crm_runtime.conversation_state (
    business_id             text NOT NULL,
    channel                 text NOT NULL,
    channel_account_id      text NOT NULL,
    conversation_id         text NOT NULL,
    received_sequence       bigint NOT NULL DEFAULT 0 CHECK (received_sequence >= 0),
    processed_sequence      bigint NOT NULL DEFAULT 0 CHECK (processed_sequence >= 0),
    pending_count           integer NOT NULL DEFAULT 0 CHECK (pending_count >= 0),
    first_pending_at        timestamptz,
    last_pending_at         timestamptz,
    active_batch_id         uuid,
    lease_owner             text,
    lease_expires_at        timestamptz,
    lease_heartbeat_at      timestamptz,
    lease_generation        bigint NOT NULL DEFAULT 0 CHECK (lease_generation >= 0),
    row_version             bigint NOT NULL DEFAULT 0 CHECK (row_version >= 0),
    next_attempt_at         timestamptz,
    updated_at              timestamptz NOT NULL DEFAULT clock_timestamp(),
    PRIMARY KEY (business_id, channel, channel_account_id, conversation_id),
    FOREIGN KEY (business_id, channel, channel_account_id)
        REFERENCES crm_control.channel_accounts (business_id, channel, channel_account_id),
    CHECK (processed_sequence <= received_sequence),
    CHECK ((first_pending_at IS NULL) = (last_pending_at IS NULL)),
    CHECK ((lease_owner IS NULL) = (lease_expires_at IS NULL)),
    CHECK ((active_batch_id IS NULL) = (lease_owner IS NULL))
);

CREATE INDEX conversation_state_due_idx
    ON crm_runtime.conversation_state (coalesce(next_attempt_at, updated_at), updated_at)
    WHERE pending_count > 0 OR active_batch_id IS NOT NULL;

CREATE TABLE crm_runtime.inbound_messages (
    inbound_message_id      uuid PRIMARY KEY,
    business_id             text NOT NULL,
    channel                 text NOT NULL,
    channel_account_id      text NOT NULL,
    idempotency_key         text NOT NULL,
    provider_event_key      text,
    provider_update_id      text,
    provider_message_id     text,
    provider_order_key      text,
    provider_event_at       timestamptz,
    received_at             timestamptz NOT NULL DEFAULT clock_timestamp(),
    conversation_id         text NOT NULL,
    platform_user_id        text NOT NULL,
    identity_id             uuid,
    customer_id             text,
    identity_status         text NOT NULL DEFAULT 'unresolved'
        CHECK (identity_status IN ('unresolved','verified','identity_review','rejected')),
    received_sequence       bigint NOT NULL CHECK (received_sequence > 0),
    payload_sha256          text NOT NULL CHECK (payload_sha256 ~ '^[0-9a-f]{64}$'),
    canonical_payload       jsonb NOT NULL,
    payload_reference       text,
    processing_status       text NOT NULL DEFAULT 'accepted'
        CHECK (processing_status IN ('accepted','queued','claimed','processing','completed','retry','dead_letter','identity_review','review_required')),
    attempt_count           integer NOT NULL DEFAULT 0 CHECK (attempt_count >= 0),
    next_attempt_at         timestamptz,
    last_error_code         text,
    retention_until         timestamptz,
    created_at              timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (business_id, channel, channel_account_id, idempotency_key),
    UNIQUE (business_id, channel, channel_account_id, conversation_id, received_sequence),
    UNIQUE (inbound_message_id, business_id, customer_id),
    FOREIGN KEY (business_id, channel, channel_account_id, conversation_id)
        REFERENCES crm_runtime.conversation_state
            (business_id, channel, channel_account_id, conversation_id),
    FOREIGN KEY (identity_id, business_id, channel, channel_account_id, platform_user_id, customer_id)
        REFERENCES crm_identity.customer_channel_identities
            (identity_id, business_id, channel, channel_account_id, platform_user_id, customer_id)
        DEFERRABLE INITIALLY DEFERRED,
    CHECK (idempotency_key <> '' AND conversation_id <> '' AND platform_user_id <> ''),
    CHECK ((identity_status = 'verified') = (identity_id IS NOT NULL AND customer_id IS NOT NULL))
);
CREATE INDEX inbound_messages_due_idx
    ON crm_runtime.inbound_messages (next_attempt_at, received_at)
    WHERE processing_status IN ('accepted','queued','retry');
CREATE INDEX inbound_messages_conversation_idx
    ON crm_runtime.inbound_messages
       (business_id, channel, channel_account_id, conversation_id, received_sequence);

CREATE TABLE crm_runtime.inbound_conflicts (
    inbound_conflict_id     uuid PRIMARY KEY,
    inbound_message_id      uuid NOT NULL
        REFERENCES crm_runtime.inbound_messages (inbound_message_id),
    conflicting_payload_sha256 text NOT NULL
        CHECK (conflicting_payload_sha256 ~ '^[0-9a-f]{64}$'),
    conflict_type           text NOT NULL
        CHECK (conflict_type IN ('payload_hash_mismatch','trusted_identity_mismatch','provider_key_collision','other')),
    conflicting_identity    jsonb NOT NULL DEFAULT '{}'::jsonb,
    diagnostic              jsonb NOT NULL DEFAULT '{}'::jsonb,
    first_seen_at           timestamptz NOT NULL DEFAULT clock_timestamp(),
    last_seen_at            timestamptz NOT NULL DEFAULT clock_timestamp(),
    occurrence_count        integer NOT NULL DEFAULT 1 CHECK (occurrence_count > 0),
    UNIQUE (inbound_message_id, conflicting_payload_sha256, conflict_type, conflicting_identity)
);

CREATE TABLE crm_runtime.response_batches (
    response_batch_id       uuid PRIMARY KEY,
    business_id             text NOT NULL,
    channel                 text NOT NULL,
    channel_account_id      text NOT NULL,
    conversation_id         text NOT NULL,
    first_sequence          bigint NOT NULL CHECK (first_sequence > 0),
    last_sequence           bigint NOT NULL CHECK (last_sequence >= first_sequence),
    batch_status            text NOT NULL DEFAULT 'pending'
        CHECK (batch_status IN ('pending','claimed','processing','completed','retry','dead_letter','cancelled')),
    worker_id               text,
    lease_generation        bigint,
    lease_reclaim_count     integer NOT NULL DEFAULT 0 CHECK (lease_reclaim_count >= 0),
    claimed_at              timestamptz,
    completed_at            timestamptz,
    created_at              timestamptz NOT NULL DEFAULT clock_timestamp(),
    FOREIGN KEY (business_id, channel, channel_account_id, conversation_id)
        REFERENCES crm_runtime.conversation_state
            (business_id, channel, channel_account_id, conversation_id),
    UNIQUE (response_batch_id, business_id, channel, channel_account_id, conversation_id),
    UNIQUE (business_id, channel, channel_account_id, conversation_id, first_sequence, last_sequence),
    CHECK (batch_status <> 'completed' OR completed_at IS NOT NULL)
);

ALTER TABLE crm_runtime.conversation_state
    ADD CONSTRAINT conversation_state_active_batch_fk
    FOREIGN KEY (active_batch_id, business_id, channel, channel_account_id, conversation_id)
    REFERENCES crm_runtime.response_batches
        (response_batch_id, business_id, channel, channel_account_id, conversation_id)
    DEFERRABLE INITIALLY DEFERRED;

CREATE TABLE crm_runtime.response_results (
    response_result_id      uuid PRIMARY KEY,
    response_batch_id       uuid NOT NULL UNIQUE,
    business_id             text NOT NULL,
    channel                 text NOT NULL,
    channel_account_id      text NOT NULL,
    conversation_id         text NOT NULL,
    result_status           text NOT NULL
        CHECK (result_status IN ('guard_approved','review_required','rejected','failed')),
    response_text           text,
    response_payload        jsonb NOT NULL DEFAULT '{}'::jsonb,
    guard_decision          jsonb NOT NULL DEFAULT '{}'::jsonb,
    created_at              timestamptz NOT NULL DEFAULT clock_timestamp(),
    FOREIGN KEY (response_batch_id, business_id, channel, channel_account_id, conversation_id)
        REFERENCES crm_runtime.response_batches
            (response_batch_id, business_id, channel, channel_account_id, conversation_id),
    UNIQUE (response_result_id, business_id, channel, channel_account_id, conversation_id),
    CHECK (result_status <> 'guard_approved' OR response_text IS NOT NULL)
);

CREATE TABLE crm_runtime.response_result_conflicts (
    response_result_conflict_id uuid PRIMARY KEY,
    response_result_id      uuid NOT NULL REFERENCES crm_runtime.response_results (response_result_id),
    conflicting_result_status text NOT NULL
        CHECK (conflicting_result_status IN ('guard_approved','review_required','rejected','failed')),
    conflicting_response_text text,
    conflicting_response_payload jsonb NOT NULL DEFAULT '{}'::jsonb,
    conflicting_guard_decision jsonb NOT NULL DEFAULT '{}'::jsonb,
    first_seen_at           timestamptz NOT NULL DEFAULT clock_timestamp(),
    last_seen_at            timestamptz NOT NULL DEFAULT clock_timestamp(),
    occurrence_count        integer NOT NULL DEFAULT 1 CHECK (occurrence_count > 0),
    UNIQUE NULLS NOT DISTINCT (response_result_id, conflicting_result_status, conflicting_response_text,
            conflicting_response_payload, conflicting_guard_decision)
);

CREATE TABLE crm_runtime.customer_state (
    business_id             text NOT NULL,
    customer_id             text NOT NULL,
    state_version           bigint NOT NULL DEFAULT 0 CHECK (state_version >= 0),
    state_document          jsonb NOT NULL DEFAULT '{}'::jsonb,
    state_status            text NOT NULL DEFAULT 'active'
        CHECK (state_status IN ('active','review_required','archived')),
    updated_at              timestamptz NOT NULL DEFAULT clock_timestamp(),
    PRIMARY KEY (business_id, customer_id),
    CHECK (customer_id <> '')
);

CREATE TABLE crm_runtime.customer_state_events (
    customer_state_event_id uuid PRIMARY KEY,
    business_id             text NOT NULL,
    customer_id             text NOT NULL,
    inbound_message_id      uuid NOT NULL UNIQUE
        REFERENCES crm_runtime.inbound_messages (inbound_message_id),
    expected_state_version  bigint NOT NULL CHECK (expected_state_version >= 0),
    committed_state_version bigint,
    merge_status            text NOT NULL DEFAULT 'pending'
        CHECK (merge_status IN ('pending','committed','no_change','conflict','review_required','rejected')),
    extraction_delta        jsonb NOT NULL DEFAULT '{}'::jsonb,
    field_provenance        jsonb NOT NULL DEFAULT '{}'::jsonb,
    warnings                jsonb NOT NULL DEFAULT '[]'::jsonb,
    created_at              timestamptz NOT NULL DEFAULT clock_timestamp(),
    committed_at            timestamptz,
    FOREIGN KEY (business_id, customer_id)
        REFERENCES crm_runtime.customer_state (business_id, customer_id),
    FOREIGN KEY (inbound_message_id, business_id, customer_id)
        REFERENCES crm_runtime.inbound_messages (inbound_message_id, business_id, customer_id),
    CHECK (committed_state_version IS NULL OR committed_state_version >= 0),
    CHECK (merge_status NOT IN ('committed','no_change') OR
           (committed_state_version IS NOT NULL AND committed_at IS NOT NULL))
);

CREATE TABLE crm_runtime.customer_state_event_conflicts (
    customer_state_event_conflict_id uuid PRIMARY KEY,
    customer_state_event_id uuid NOT NULL REFERENCES crm_runtime.customer_state_events (customer_state_event_id),
    conflicting_extraction_delta jsonb NOT NULL,
    conflicting_field_provenance jsonb NOT NULL,
    conflicting_warnings jsonb NOT NULL,
    first_seen_at           timestamptz NOT NULL DEFAULT clock_timestamp(),
    last_seen_at            timestamptz NOT NULL DEFAULT clock_timestamp(),
    occurrence_count        integer NOT NULL DEFAULT 1 CHECK (occurrence_count > 0),
    UNIQUE (customer_state_event_id, conflicting_extraction_delta,
            conflicting_field_provenance, conflicting_warnings)
);

CREATE TABLE crm_runtime.outbound_outbox (
    outbound_intent_id      uuid PRIMARY KEY,
    business_id             text NOT NULL,
    channel                 text NOT NULL,
    channel_account_id      text NOT NULL,
    conversation_id         text NOT NULL,
    response_result_id      uuid NOT NULL,
    send_idempotency_key    text NOT NULL,
    recipient_endpoint_id   text NOT NULL,
    message_payload         jsonb NOT NULL,
    send_status             text NOT NULL DEFAULT 'pending'
        CHECK (send_status IN ('pending','attempting','accepted','rejected','unknown','cancelled')),
    attempt_count           integer NOT NULL DEFAULT 0 CHECK (attempt_count >= 0),
    worker_id               text,
    claimed_at              timestamptz,
    attempted_at            timestamptz,
    provider_accepted_at    timestamptz,
    provider_message_id     text,
    delivered_at            timestamptz,
    read_at                 timestamptz,
    last_error_code         text,
    created_at              timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at              timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (business_id, channel, channel_account_id, send_idempotency_key),
    UNIQUE (response_result_id),
    UNIQUE (outbound_intent_id, business_id, channel, channel_account_id),
    FOREIGN KEY (business_id, channel, channel_account_id, conversation_id)
        REFERENCES crm_runtime.conversation_state
            (business_id, channel, channel_account_id, conversation_id),
    FOREIGN KEY (response_result_id, business_id, channel, channel_account_id, conversation_id)
        REFERENCES crm_runtime.response_results
            (response_result_id, business_id, channel, channel_account_id, conversation_id),
    CHECK (send_idempotency_key <> '' AND recipient_endpoint_id <> ''),
    CHECK (send_status <> 'accepted' OR provider_accepted_at IS NOT NULL)
);
CREATE INDEX outbound_outbox_claim_idx
    ON crm_runtime.outbound_outbox (created_at, outbound_intent_id)
    WHERE send_status = 'pending';
CREATE INDEX outbound_outbox_attempting_idx
    ON crm_runtime.outbound_outbox (attempted_at, outbound_intent_id)
    WHERE send_status = 'attempting';
CREATE UNIQUE INDEX outbound_outbox_provider_message_uq
    ON crm_runtime.outbound_outbox (business_id, channel, channel_account_id, provider_message_id)
    WHERE provider_message_id IS NOT NULL;

CREATE TABLE crm_runtime.outbound_intent_conflicts (
    outbound_intent_conflict_id uuid PRIMARY KEY,
    outbound_intent_id      uuid NOT NULL REFERENCES crm_runtime.outbound_outbox (outbound_intent_id),
    conflicting_response_result_id uuid NOT NULL,
    conflicting_send_idempotency_key text NOT NULL,
    conflicting_conversation_id text NOT NULL,
    conflicting_recipient_endpoint_id text NOT NULL,
    conflicting_message_payload jsonb NOT NULL,
    first_seen_at           timestamptz NOT NULL DEFAULT clock_timestamp(),
    last_seen_at            timestamptz NOT NULL DEFAULT clock_timestamp(),
    occurrence_count        integer NOT NULL DEFAULT 1 CHECK (occurrence_count > 0),
    UNIQUE (outbound_intent_id, conflicting_response_result_id, conflicting_send_idempotency_key, conflicting_conversation_id,
            conflicting_recipient_endpoint_id, conflicting_message_payload)
);

CREATE TABLE crm_runtime.outbound_delivery_receipts (
    receipt_id              uuid PRIMARY KEY,
    business_id             text NOT NULL,
    channel                 text NOT NULL,
    channel_account_id      text NOT NULL,
    provider_event_key      text NOT NULL,
    provider_message_id     text NOT NULL,
    receipt_type            text NOT NULL CHECK (receipt_type IN ('delivered','read')),
    provider_event_at       timestamptz,
    receipt_sha256          text NOT NULL CHECK (receipt_sha256 ~ '^[0-9a-f]{64}$'),
    receipt_payload         jsonb NOT NULL DEFAULT '{}'::jsonb,
    apply_status            text NOT NULL DEFAULT 'pending_link'
        CHECK (apply_status IN ('pending_link','applied','review_required')),
    outbound_intent_id      uuid,
    received_at             timestamptz NOT NULL DEFAULT clock_timestamp(),
    applied_at              timestamptz,
    UNIQUE (business_id, channel, channel_account_id, provider_event_key),
    FOREIGN KEY (business_id, channel, channel_account_id)
        REFERENCES crm_control.channel_accounts (business_id, channel, channel_account_id),
    FOREIGN KEY (outbound_intent_id, business_id, channel, channel_account_id)
        REFERENCES crm_runtime.outbound_outbox
            (outbound_intent_id, business_id, channel, channel_account_id),
    CHECK (provider_event_key <> '' AND provider_message_id <> ''),
    CHECK (apply_status <> 'applied' OR (outbound_intent_id IS NOT NULL AND applied_at IS NOT NULL))
);
CREATE INDEX outbound_delivery_receipts_pending_idx
    ON crm_runtime.outbound_delivery_receipts (business_id, channel, channel_account_id, provider_message_id)
    WHERE apply_status = 'pending_link';

CREATE TABLE crm_runtime.outbound_receipt_conflicts (
    outbound_receipt_conflict_id uuid PRIMARY KEY,
    receipt_id              uuid NOT NULL REFERENCES crm_runtime.outbound_delivery_receipts (receipt_id),
    conflicting_receipt_sha256 text NOT NULL CHECK (conflicting_receipt_sha256 ~ '^[0-9a-f]{64}$'),
    conflicting_provider_message_id text NOT NULL,
    conflicting_receipt_type text NOT NULL CHECK (conflicting_receipt_type IN ('delivered','read')),
    conflicting_receipt_payload jsonb NOT NULL,
    first_seen_at           timestamptz NOT NULL DEFAULT clock_timestamp(),
    last_seen_at            timestamptz NOT NULL DEFAULT clock_timestamp(),
    occurrence_count        integer NOT NULL DEFAULT 1 CHECK (occurrence_count > 0),
    UNIQUE (receipt_id, conflicting_receipt_sha256, conflicting_provider_message_id,
            conflicting_receipt_type, conflicting_receipt_payload)
);

CREATE TABLE crm_runtime.coordinator_events (
    coordinator_event_id    uuid PRIMARY KEY,
    business_id             text NOT NULL,
    channel                 text NOT NULL,
    channel_account_id      text NOT NULL,
    conversation_id         text NOT NULL,
    response_batch_id       uuid,
    event_type              text NOT NULL,
    event_metadata          jsonb NOT NULL DEFAULT '{}'::jsonb,
    occurred_at             timestamptz NOT NULL DEFAULT clock_timestamp(),
    FOREIGN KEY (business_id, channel, channel_account_id, conversation_id)
        REFERENCES crm_runtime.conversation_state
            (business_id, channel, channel_account_id, conversation_id),
    FOREIGN KEY (response_batch_id, business_id, channel, channel_account_id, conversation_id)
        REFERENCES crm_runtime.response_batches
            (response_batch_id, business_id, channel, channel_account_id, conversation_id)
);

INSERT INTO crm_control.schema_migrations
    (migration_id, description, checksum_sha256)
VALUES
    ('001_phase1_canonical_runtime_schema',
     'Initial canonical Phase 1 inbox, identity, conversation, state, response and outbox schema',
     'e44079516e0c75b01e8e6d31b558bd19e456316a3f85a16345ba4691eaa82713');

COMMIT;

-- IMPORTANT:
-- * This DDL is a structural baseline only. It does not implement transactional functions.
-- * accept_inbound_message must create/lock conversation_state before inserting inbound_messages.
-- * customer_state must exist before inserting customer_state_events; provisioning is handled
--   by the future atomic commit function, not by n8n multi-node logic.
-- * NULL customer_id is reserved for unresolved/review identity rows. A non-NULL customer_id
--   requires identity_status='verified' and an exact verified mapping row in customer_channel_identities.
-- * Checksum procedure: hash the complete file while this checksum field remains 64 zeroes;
--   then replace the sentinel with that digest. This normalized-file procedure avoids a
--   self-referential hash. Recompute if any other byte in this file changes.
-- * No role grants are included. Runtime permissions are to be added only with the function API.
-- * response_results/outbox/coordinator_events carry scoped composite FKs so an ID from one
--   tenant or conversation cannot be attached to another tenant/conversation.
),
    applied_at         timestamptz NOT NULL DEFAULT clock_timestamp(),
    applied_by         text NOT NULL DEFAULT session_user
);

CREATE TABLE crm_control.channel_accounts (
    business_id             text NOT NULL,
    channel                 text NOT NULL,
    channel_account_id      text NOT NULL,
    provider_account_id     text NOT NULL,
    credential_reference   text,
    enabled                 boolean NOT NULL DEFAULT false,
    verification_status     text NOT NULL DEFAULT 'unverified'
        CHECK (verification_status IN ('unverified','verified','rejected','disabled')),
    verified_at             timestamptz,
    debounce_quiet_ms       integer NOT NULL CHECK (debounce_quiet_ms >= 0),
    debounce_max_wait_ms    integer NOT NULL CHECK (debounce_max_wait_ms >= debounce_quiet_ms AND debounce_max_wait_ms <= 60000),
    max_processing_attempts integer NOT NULL CHECK (max_processing_attempts BETWEEN 1 AND 100),
    max_lease_reclaims       integer NOT NULL CHECK (max_lease_reclaims BETWEEN 0 AND 100),
    created_at              timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at              timestamptz NOT NULL DEFAULT clock_timestamp(),
    PRIMARY KEY (business_id, channel, channel_account_id),
    UNIQUE (channel, provider_account_id),
    CHECK (business_id <> '' AND channel <> '' AND channel_account_id <> '' AND provider_account_id <> ''),
    CHECK (verification_status <> 'verified' OR verified_at IS NOT NULL),
    CHECK (NOT enabled OR verification_status = 'verified')
);

CREATE TABLE crm_identity.customer_channel_identities (
    identity_id          uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    business_id          text NOT NULL,
    channel              text NOT NULL,
    channel_account_id   text NOT NULL,
    platform_user_id     text NOT NULL,
    customer_id          text NOT NULL,
    verification_status  text NOT NULL DEFAULT 'unverified'
        CHECK (verification_status IN ('unverified','verified','rejected','review_required')),
    verified_at          timestamptz,
    source_reference     text,
    created_at           timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at           timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (identity_id, business_id, channel, channel_account_id, platform_user_id, customer_id),
    FOREIGN KEY (business_id, channel, channel_account_id)
        REFERENCES crm_control.channel_accounts (business_id, channel, channel_account_id),
    CHECK (platform_user_id <> '' AND customer_id <> ''),
    CHECK (verification_status <> 'verified' OR verified_at IS NOT NULL)
);
CREATE UNIQUE INDEX customer_channel_identities_one_verified_uq
    ON crm_identity.customer_channel_identities
        (business_id, channel, channel_account_id, platform_user_id)
    WHERE verification_status = 'verified';
CREATE INDEX customer_channel_identities_customer_idx
    ON crm_identity.customer_channel_identities (business_id, customer_id);

CREATE TABLE crm_runtime.conversation_state (
    business_id             text NOT NULL,
    channel                 text NOT NULL,
    channel_account_id      text NOT NULL,
    conversation_id         text NOT NULL,
    received_sequence       bigint NOT NULL DEFAULT 0 CHECK (received_sequence >= 0),
    processed_sequence      bigint NOT NULL DEFAULT 0 CHECK (processed_sequence >= 0),
    pending_count           integer NOT NULL DEFAULT 0 CHECK (pending_count >= 0),
    first_pending_at        timestamptz,
    last_pending_at         timestamptz,
    active_batch_id         uuid,
    lease_owner             text,
    lease_expires_at        timestamptz,
    lease_heartbeat_at      timestamptz,
    lease_generation        bigint NOT NULL DEFAULT 0 CHECK (lease_generation >= 0),
    row_version             bigint NOT NULL DEFAULT 0 CHECK (row_version >= 0),
    next_attempt_at         timestamptz,
    updated_at              timestamptz NOT NULL DEFAULT clock_timestamp(),
    PRIMARY KEY (business_id, channel, channel_account_id, conversation_id),
    FOREIGN KEY (business_id, channel, channel_account_id)
        REFERENCES crm_control.channel_accounts (business_id, channel, channel_account_id),
    CHECK (processed_sequence <= received_sequence),
    CHECK ((first_pending_at IS NULL) = (last_pending_at IS NULL)),
    CHECK ((lease_owner IS NULL) = (lease_expires_at IS NULL)),
    CHECK ((active_batch_id IS NULL) = (lease_owner IS NULL))
);

CREATE INDEX conversation_state_due_idx
    ON crm_runtime.conversation_state (coalesce(next_attempt_at, updated_at), updated_at)
    WHERE pending_count > 0 OR active_batch_id IS NOT NULL;

CREATE TABLE crm_runtime.inbound_messages (
    inbound_message_id      uuid PRIMARY KEY,
    business_id             text NOT NULL,
    channel                 text NOT NULL,
    channel_account_id      text NOT NULL,
    idempotency_key         text NOT NULL,
    provider_event_key      text,
    provider_update_id      text,
    provider_message_id     text,
    provider_order_key      text,
    provider_event_at       timestamptz,
    received_at             timestamptz NOT NULL DEFAULT clock_timestamp(),
    conversation_id         text NOT NULL,
    platform_user_id        text NOT NULL,
    identity_id             uuid,
    customer_id             text,
    identity_status         text NOT NULL DEFAULT 'unresolved'
        CHECK (identity_status IN ('unresolved','verified','identity_review','rejected')),
    received_sequence       bigint NOT NULL CHECK (received_sequence > 0),
    payload_sha256          text NOT NULL CHECK (payload_sha256 ~ '^[0-9a-f]{64}$'),
    canonical_payload       jsonb NOT NULL,
    payload_reference       text,
    processing_status       text NOT NULL DEFAULT 'accepted'
        CHECK (processing_status IN ('accepted','queued','claimed','processing','completed','retry','dead_letter','identity_review','review_required')),
    attempt_count           integer NOT NULL DEFAULT 0 CHECK (attempt_count >= 0),
    next_attempt_at         timestamptz,
    last_error_code         text,
    retention_until         timestamptz,
    created_at              timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (business_id, channel, channel_account_id, idempotency_key),
    UNIQUE (business_id, channel, channel_account_id, conversation_id, received_sequence),
    UNIQUE (inbound_message_id, business_id, customer_id),
    FOREIGN KEY (business_id, channel, channel_account_id, conversation_id)
        REFERENCES crm_runtime.conversation_state
            (business_id, channel, channel_account_id, conversation_id),
    FOREIGN KEY (identity_id, business_id, channel, channel_account_id, platform_user_id, customer_id)
        REFERENCES crm_identity.customer_channel_identities
            (identity_id, business_id, channel, channel_account_id, platform_user_id, customer_id)
        DEFERRABLE INITIALLY DEFERRED,
    CHECK (idempotency_key <> '' AND conversation_id <> '' AND platform_user_id <> ''),
    CHECK ((identity_status = 'verified') = (identity_id IS NOT NULL AND customer_id IS NOT NULL))
);
CREATE INDEX inbound_messages_due_idx
    ON crm_runtime.inbound_messages (next_attempt_at, received_at)
    WHERE processing_status IN ('accepted','queued','retry');
CREATE INDEX inbound_messages_conversation_idx
    ON crm_runtime.inbound_messages
       (business_id, channel, channel_account_id, conversation_id, received_sequence);

CREATE TABLE crm_runtime.inbound_conflicts (
    inbound_conflict_id     uuid PRIMARY KEY,
    inbound_message_id      uuid NOT NULL
        REFERENCES crm_runtime.inbound_messages (inbound_message_id),
    conflicting_payload_sha256 text NOT NULL
        CHECK (conflicting_payload_sha256 ~ '^[0-9a-f]{64}$'),
    conflict_type           text NOT NULL
        CHECK (conflict_type IN ('payload_hash_mismatch','trusted_identity_mismatch','provider_key_collision','other')),
    conflicting_identity    jsonb NOT NULL DEFAULT '{}'::jsonb,
    diagnostic              jsonb NOT NULL DEFAULT '{}'::jsonb,
    first_seen_at           timestamptz NOT NULL DEFAULT clock_timestamp(),
    last_seen_at            timestamptz NOT NULL DEFAULT clock_timestamp(),
    occurrence_count        integer NOT NULL DEFAULT 1 CHECK (occurrence_count > 0),
    UNIQUE (inbound_message_id, conflicting_payload_sha256, conflict_type, conflicting_identity)
);

CREATE TABLE crm_runtime.response_batches (
    response_batch_id       uuid PRIMARY KEY,
    business_id             text NOT NULL,
    channel                 text NOT NULL,
    channel_account_id      text NOT NULL,
    conversation_id         text NOT NULL,
    first_sequence          bigint NOT NULL CHECK (first_sequence > 0),
    last_sequence           bigint NOT NULL CHECK (last_sequence >= first_sequence),
    batch_status            text NOT NULL DEFAULT 'pending'
        CHECK (batch_status IN ('pending','claimed','processing','completed','retry','dead_letter','cancelled')),
    worker_id               text,
    lease_generation        bigint,
    lease_reclaim_count     integer NOT NULL DEFAULT 0 CHECK (lease_reclaim_count >= 0),
    claimed_at              timestamptz,
    completed_at            timestamptz,
    created_at              timestamptz NOT NULL DEFAULT clock_timestamp(),
    FOREIGN KEY (business_id, channel, channel_account_id, conversation_id)
        REFERENCES crm_runtime.conversation_state
            (business_id, channel, channel_account_id, conversation_id),
    UNIQUE (response_batch_id, business_id, channel, channel_account_id, conversation_id),
    UNIQUE (business_id, channel, channel_account_id, conversation_id, first_sequence, last_sequence),
    CHECK (batch_status <> 'completed' OR completed_at IS NOT NULL)
);

ALTER TABLE crm_runtime.conversation_state
    ADD CONSTRAINT conversation_state_active_batch_fk
    FOREIGN KEY (active_batch_id, business_id, channel, channel_account_id, conversation_id)
    REFERENCES crm_runtime.response_batches
        (response_batch_id, business_id, channel, channel_account_id, conversation_id)
    DEFERRABLE INITIALLY DEFERRED;

CREATE TABLE crm_runtime.response_results (
    response_result_id      uuid PRIMARY KEY,
    response_batch_id       uuid NOT NULL UNIQUE,
    business_id             text NOT NULL,
    channel                 text NOT NULL,
    channel_account_id      text NOT NULL,
    conversation_id         text NOT NULL,
    result_status           text NOT NULL
        CHECK (result_status IN ('guard_approved','review_required','rejected','failed')),
    response_text           text,
    response_payload        jsonb NOT NULL DEFAULT '{}'::jsonb,
    guard_decision          jsonb NOT NULL DEFAULT '{}'::jsonb,
    created_at              timestamptz NOT NULL DEFAULT clock_timestamp(),
    FOREIGN KEY (response_batch_id, business_id, channel, channel_account_id, conversation_id)
        REFERENCES crm_runtime.response_batches
            (response_batch_id, business_id, channel, channel_account_id, conversation_id),
    UNIQUE (response_result_id, business_id, channel, channel_account_id, conversation_id),
    CHECK (result_status <> 'guard_approved' OR response_text IS NOT NULL)
);

CREATE TABLE crm_runtime.response_result_conflicts (
    response_result_conflict_id uuid PRIMARY KEY,
    response_result_id      uuid NOT NULL REFERENCES crm_runtime.response_results (response_result_id),
    conflicting_result_status text NOT NULL
        CHECK (conflicting_result_status IN ('guard_approved','review_required','rejected','failed')),
    conflicting_response_text text,
    conflicting_response_payload jsonb NOT NULL DEFAULT '{}'::jsonb,
    conflicting_guard_decision jsonb NOT NULL DEFAULT '{}'::jsonb,
    first_seen_at           timestamptz NOT NULL DEFAULT clock_timestamp(),
    last_seen_at            timestamptz NOT NULL DEFAULT clock_timestamp(),
    occurrence_count        integer NOT NULL DEFAULT 1 CHECK (occurrence_count > 0),
    UNIQUE NULLS NOT DISTINCT (response_result_id, conflicting_result_status, conflicting_response_text,
            conflicting_response_payload, conflicting_guard_decision)
);

CREATE TABLE crm_runtime.customer_state (
    business_id             text NOT NULL,
    customer_id             text NOT NULL,
    state_version           bigint NOT NULL DEFAULT 0 CHECK (state_version >= 0),
    state_document          jsonb NOT NULL DEFAULT '{}'::jsonb,
    state_status            text NOT NULL DEFAULT 'active'
        CHECK (state_status IN ('active','review_required','archived')),
    updated_at              timestamptz NOT NULL DEFAULT clock_timestamp(),
    PRIMARY KEY (business_id, customer_id),
    CHECK (customer_id <> '')
);

CREATE TABLE crm_runtime.customer_state_events (
    customer_state_event_id uuid PRIMARY KEY,
    business_id             text NOT NULL,
    customer_id             text NOT NULL,
    inbound_message_id      uuid NOT NULL UNIQUE
        REFERENCES crm_runtime.inbound_messages (inbound_message_id),
    expected_state_version  bigint NOT NULL CHECK (expected_state_version >= 0),
    committed_state_version bigint,
    merge_status            text NOT NULL DEFAULT 'pending'
        CHECK (merge_status IN ('pending','committed','no_change','conflict','review_required','rejected')),
    extraction_delta        jsonb NOT NULL DEFAULT '{}'::jsonb,
    field_provenance        jsonb NOT NULL DEFAULT '{}'::jsonb,
    warnings                jsonb NOT NULL DEFAULT '[]'::jsonb,
    created_at              timestamptz NOT NULL DEFAULT clock_timestamp(),
    committed_at            timestamptz,
    FOREIGN KEY (business_id, customer_id)
        REFERENCES crm_runtime.customer_state (business_id, customer_id),
    FOREIGN KEY (inbound_message_id, business_id, customer_id)
        REFERENCES crm_runtime.inbound_messages (inbound_message_id, business_id, customer_id),
    CHECK (committed_state_version IS NULL OR committed_state_version >= 0),
    CHECK (merge_status NOT IN ('committed','no_change') OR
           (committed_state_version IS NOT NULL AND committed_at IS NOT NULL))
);

CREATE TABLE crm_runtime.customer_state_event_conflicts (
    customer_state_event_conflict_id uuid PRIMARY KEY,
    customer_state_event_id uuid NOT NULL REFERENCES crm_runtime.customer_state_events (customer_state_event_id),
    conflicting_extraction_delta jsonb NOT NULL,
    conflicting_field_provenance jsonb NOT NULL,
    conflicting_warnings jsonb NOT NULL,
    first_seen_at           timestamptz NOT NULL DEFAULT clock_timestamp(),
    last_seen_at            timestamptz NOT NULL DEFAULT clock_timestamp(),
    occurrence_count        integer NOT NULL DEFAULT 1 CHECK (occurrence_count > 0),
    UNIQUE (customer_state_event_id, conflicting_extraction_delta,
            conflicting_field_provenance, conflicting_warnings)
);

CREATE TABLE crm_runtime.outbound_outbox (
    outbound_intent_id      uuid PRIMARY KEY,
    business_id             text NOT NULL,
    channel                 text NOT NULL,
    channel_account_id      text NOT NULL,
    conversation_id         text NOT NULL,
    response_result_id      uuid NOT NULL,
    send_idempotency_key    text NOT NULL,
    recipient_endpoint_id   text NOT NULL,
    message_payload         jsonb NOT NULL,
    send_status             text NOT NULL DEFAULT 'pending'
        CHECK (send_status IN ('pending','attempting','accepted','rejected','unknown','cancelled')),
    attempt_count           integer NOT NULL DEFAULT 0 CHECK (attempt_count >= 0),
    worker_id               text,
    claimed_at              timestamptz,
    attempted_at            timestamptz,
    provider_accepted_at    timestamptz,
    provider_message_id     text,
    delivered_at            timestamptz,
    read_at                 timestamptz,
    last_error_code         text,
    created_at              timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at              timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (business_id, channel, channel_account_id, send_idempotency_key),
    UNIQUE (response_result_id),
    UNIQUE (outbound_intent_id, business_id, channel, channel_account_id),
    FOREIGN KEY (business_id, channel, channel_account_id, conversation_id)
        REFERENCES crm_runtime.conversation_state
            (business_id, channel, channel_account_id, conversation_id),
    FOREIGN KEY (response_result_id, business_id, channel, channel_account_id, conversation_id)
        REFERENCES crm_runtime.response_results
            (response_result_id, business_id, channel, channel_account_id, conversation_id),
    CHECK (send_idempotency_key <> '' AND recipient_endpoint_id <> ''),
    CHECK (send_status <> 'accepted' OR provider_accepted_at IS NOT NULL)
);
CREATE INDEX outbound_outbox_claim_idx
    ON crm_runtime.outbound_outbox (created_at, outbound_intent_id)
    WHERE send_status = 'pending';
CREATE INDEX outbound_outbox_attempting_idx
    ON crm_runtime.outbound_outbox (attempted_at, outbound_intent_id)
    WHERE send_status = 'attempting';
CREATE UNIQUE INDEX outbound_outbox_provider_message_uq
    ON crm_runtime.outbound_outbox (business_id, channel, channel_account_id, provider_message_id)
    WHERE provider_message_id IS NOT NULL;

CREATE TABLE crm_runtime.outbound_intent_conflicts (
    outbound_intent_conflict_id uuid PRIMARY KEY,
    outbound_intent_id      uuid NOT NULL REFERENCES crm_runtime.outbound_outbox (outbound_intent_id),
    conflicting_response_result_id uuid NOT NULL,
    conflicting_send_idempotency_key text NOT NULL,
    conflicting_conversation_id text NOT NULL,
    conflicting_recipient_endpoint_id text NOT NULL,
    conflicting_message_payload jsonb NOT NULL,
    first_seen_at           timestamptz NOT NULL DEFAULT clock_timestamp(),
    last_seen_at            timestamptz NOT NULL DEFAULT clock_timestamp(),
    occurrence_count        integer NOT NULL DEFAULT 1 CHECK (occurrence_count > 0),
    UNIQUE (outbound_intent_id, conflicting_response_result_id, conflicting_send_idempotency_key, conflicting_conversation_id,
            conflicting_recipient_endpoint_id, conflicting_message_payload)
);

CREATE TABLE crm_runtime.outbound_delivery_receipts (
    receipt_id              uuid PRIMARY KEY,
    business_id             text NOT NULL,
    channel                 text NOT NULL,
    channel_account_id      text NOT NULL,
    provider_event_key      text NOT NULL,
    provider_message_id     text NOT NULL,
    receipt_type            text NOT NULL CHECK (receipt_type IN ('delivered','read')),
    provider_event_at       timestamptz,
    receipt_sha256          text NOT NULL CHECK (receipt_sha256 ~ '^[0-9a-f]{64}$'),
    receipt_payload         jsonb NOT NULL DEFAULT '{}'::jsonb,
    apply_status            text NOT NULL DEFAULT 'pending_link'
        CHECK (apply_status IN ('pending_link','applied','review_required')),
    outbound_intent_id      uuid,
    received_at             timestamptz NOT NULL DEFAULT clock_timestamp(),
    applied_at              timestamptz,
    UNIQUE (business_id, channel, channel_account_id, provider_event_key),
    FOREIGN KEY (business_id, channel, channel_account_id)
        REFERENCES crm_control.channel_accounts (business_id, channel, channel_account_id),
    FOREIGN KEY (outbound_intent_id, business_id, channel, channel_account_id)
        REFERENCES crm_runtime.outbound_outbox
            (outbound_intent_id, business_id, channel, channel_account_id),
    CHECK (provider_event_key <> '' AND provider_message_id <> ''),
    CHECK (apply_status <> 'applied' OR (outbound_intent_id IS NOT NULL AND applied_at IS NOT NULL))
);
CREATE INDEX outbound_delivery_receipts_pending_idx
    ON crm_runtime.outbound_delivery_receipts (business_id, channel, channel_account_id, provider_message_id)
    WHERE apply_status = 'pending_link';

CREATE TABLE crm_runtime.outbound_receipt_conflicts (
    outbound_receipt_conflict_id uuid PRIMARY KEY,
    receipt_id              uuid NOT NULL REFERENCES crm_runtime.outbound_delivery_receipts (receipt_id),
    conflicting_receipt_sha256 text NOT NULL CHECK (conflicting_receipt_sha256 ~ '^[0-9a-f]{64}$'),
    conflicting_provider_message_id text NOT NULL,
    conflicting_receipt_type text NOT NULL CHECK (conflicting_receipt_type IN ('delivered','read')),
    conflicting_receipt_payload jsonb NOT NULL,
    first_seen_at           timestamptz NOT NULL DEFAULT clock_timestamp(),
    last_seen_at            timestamptz NOT NULL DEFAULT clock_timestamp(),
    occurrence_count        integer NOT NULL DEFAULT 1 CHECK (occurrence_count > 0),
    UNIQUE (receipt_id, conflicting_receipt_sha256, conflicting_provider_message_id,
            conflicting_receipt_type, conflicting_receipt_payload)
);

CREATE TABLE crm_runtime.coordinator_events (
    coordinator_event_id    uuid PRIMARY KEY,
    business_id             text NOT NULL,
    channel                 text NOT NULL,
    channel_account_id      text NOT NULL,
    conversation_id         text NOT NULL,
    response_batch_id       uuid,
    event_type              text NOT NULL,
    event_metadata          jsonb NOT NULL DEFAULT '{}'::jsonb,
    occurred_at             timestamptz NOT NULL DEFAULT clock_timestamp(),
    FOREIGN KEY (business_id, channel, channel_account_id, conversation_id)
        REFERENCES crm_runtime.conversation_state
            (business_id, channel, channel_account_id, conversation_id),
    FOREIGN KEY (response_batch_id, business_id, channel, channel_account_id, conversation_id)
        REFERENCES crm_runtime.response_batches
            (response_batch_id, business_id, channel, channel_account_id, conversation_id)
);

INSERT INTO crm_control.schema_migrations
    (migration_id, description, checksum_sha256)
VALUES
    ('001_phase1_canonical_runtime_schema',
     'Initial canonical Phase 1 inbox, identity, conversation, state, response and outbox schema',
     'e44079516e0c75b01e8e6d31b558bd19e456316a3f85a16345ba4691eaa82713');

COMMIT;

-- IMPORTANT:
-- * This DDL is a structural baseline only. It does not implement transactional functions.
-- * accept_inbound_message must create/lock conversation_state before inserting inbound_messages.
-- * customer_state must exist before inserting customer_state_events; provisioning is handled
--   by the future atomic commit function, not by n8n multi-node logic.
-- * NULL customer_id is reserved for unresolved/review identity rows. A non-NULL customer_id
--   requires identity_status='verified' and an exact verified mapping row in customer_channel_identities.
-- * Checksum procedure: hash the complete file while this checksum field remains 64 zeroes;
--   then replace the sentinel with that digest. This normalized-file procedure avoids a
--   self-referential hash. Recompute if any other byte in this file changes.
-- * No role grants are included. Runtime permissions are to be added only with the function API.
-- * response_results/outbox/coordinator_events carry scoped composite FKs so an ID from one
--   tenant or conversation cannot be attached to another tenant/conversation.
