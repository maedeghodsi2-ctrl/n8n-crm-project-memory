-- PHASE 4 — Business-local inbound suppression ledger
-- STATUS: DESIGN DRAFT ONLY. DO NOT RUN.
-- Creation is blocked until retention, key custody/recovery, and actual Crypto v2
-- HMAC runtime are approved and evidenced. This file contains no secret material.
--
-- One n8n workflow = one business installation. This table is local to that
-- installation's operational PostgreSQL database; it is NOT a multi-tenant
-- router or a cross-workflow/provider-wide suppression registry.
--
-- Never add raw phone numbers, canonical mobile numbers, message text, or HMAC
-- input to this table. recipient_token is an HMAC-SHA256 HEX output only.

CREATE TABLE phase4_smsir.inbound_suppression_ledger (
  business_id TEXT NOT NULL,
  suppression_scope TEXT NOT NULL
    CHECK (suppression_scope = 'internal_stop'),
  channel TEXT NOT NULL
    CHECK (channel = 'sms'),
  key_version TEXT NOT NULL
    CHECK (NULLIF(BTRIM(key_version), '') IS NOT NULL),
  recipient_token TEXT NOT NULL
    CHECK (recipient_token ~ '^[0-9a-f]{64}$'),

  status TEXT NOT NULL DEFAULT 'active'
    CHECK (status IN ('active', 'expired', 'superseded')),
  effective_at TIMESTAMPTZ NOT NULL DEFAULT now(),

  -- Retention policy is not yet approved.
  -- NULL means do not auto-expire; never interpret NULL as permission to send.
  retain_until TIMESTAMPTZ,

  source_provider TEXT NOT NULL DEFAULT 'SMS.ir'
    CHECK (source_provider = 'SMS.ir'),
  source_environment TEXT NOT NULL
    CHECK (source_environment IN ('sandbox', 'production')),
  first_provider_receive_id BIGINT NOT NULL CHECK (first_provider_receive_id > 0),
  last_provider_receive_id BIGINT NOT NULL CHECK (last_provider_receive_id > 0),
  source_endpoint TEXT NOT NULL
    CHECK (source_endpoint IN ('latest', 'live', 'archive', 'manual_test')),
  destination_line_reference TEXT NOT NULL
    CHECK (NULLIF(BTRIM(destination_line_reference), '') IS NOT NULL),

  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),

  PRIMARY KEY (
    business_id,
    suppression_scope,
    channel,
    key_version,
    recipient_token
  ),

  CHECK (NULLIF(BTRIM(business_id), '') IS NOT NULL),
  CHECK (retain_until IS NULL OR retain_until > effective_at)
);

CREATE INDEX inbound_suppression_ledger_active_lookup_idx
  ON phase4_smsir.inbound_suppression_ledger
    (business_id, suppression_scope, channel, key_version, recipient_token)
  WHERE status = 'active';

-- Required write semantics (application-side design, NOT executed here):
-- INSERT ... ON CONFLICT (business_id, suppression_scope, channel, key_version, recipient_token)
-- DO UPDATE SET
--   status = 'active',
--   last_provider_receive_id = EXCLUDED.last_provider_receive_id,
--   source_environment = EXCLUDED.source_environment,
--   destination_line_reference = EXCLUDED.destination_line_reference,
--   updated_at = now();
--
-- The Processor must then SELECT the exact composite key and verify exactly
-- one active row before finalizing the claimed Inbox receipt as processed.
--
-- Outbound lookup must fail closed:
--   active + effective_at <= now()
--   and (retain_until IS NULL OR retain_until > now())
-- => blocked. Missing table, missing row-readback certainty, key-version mismatch,
-- Crypto error, or lookup error => unavailable/blocked, NEVER "clear".
--
-- This table must not be created until the retention period and deletion/legal
-- policy have an explicit owner decision.
