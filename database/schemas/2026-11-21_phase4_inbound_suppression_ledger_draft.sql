-- PHASE 4 — Business-local inbound suppression ledger
-- STATUS: DESIGN DRAFT ONLY — DO NOT RUN.
-- Review hardening (2026-11-21): table + index creation are transactional,
-- existing table name fails closed, and PUBLIC receives no table privileges.
-- Creation is blocked until full backup/restore, actual Crypto v2 HMAC runtime,
-- key custody/recovery, and owner-approved retention/deletion policy are proven.
--
-- One workflow installation = one business. This is not a multi-tenant router
-- or a cross-business registry.
--
-- recipient_token is HMAC-SHA256 HEX. Do not store raw phone, canonical mobile,
-- provider line number, raw message text, or HMAC input in this table.
-- destination_line_reference is the opaque Provider_Line_Reference from the
-- unique verified inbound line row, never the provider's actual line number.

BEGIN;

DO $preflight$
BEGIN
  IF to_regnamespace('phase4_smsir') IS NULL THEN
    RAISE EXCEPTION 'Required schema phase4_smsir does not exist';
  END IF;
  IF to_regclass('phase4_smsir.inbound_suppression_ledger') IS NOT NULL THEN
    RAISE EXCEPTION
      'Table phase4_smsir.inbound_suppression_ledger already exists; inspect its complete definition and privileges before proceeding';
  END IF;
END
$preflight$;

CREATE TABLE phase4_smsir.inbound_suppression_ledger (
  business_id TEXT NOT NULL
    CHECK (NULLIF(BTRIM(business_id), '') IS NOT NULL),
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

  -- Data-retention/purge deadline, not suppression expiry.
  -- NULL is not a send grant. Do not populate until retention is approved.
  -- An active row remains blocking after this deadline until an audited
  -- reactivation/supersession lifecycle permits otherwise.
  retain_until TIMESTAMPTZ,

  provider_name TEXT NOT NULL DEFAULT 'SMS.ir'
    CHECK (provider_name = 'SMS.ir'),
  first_provider_environment TEXT NOT NULL
    CHECK (first_provider_environment IN ('sandbox', 'production')),
  first_provider_receive_id BIGINT NOT NULL
    CHECK (first_provider_receive_id > 0),
  first_source_endpoint TEXT NOT NULL
    CHECK (first_source_endpoint IN ('latest', 'live', 'archive', 'manual_test')),
  first_destination_line_reference TEXT NOT NULL
    CHECK (NULLIF(BTRIM(first_destination_line_reference), '') IS NOT NULL),

  last_provider_environment TEXT NOT NULL
    CHECK (last_provider_environment IN ('sandbox', 'production')),
  last_provider_receive_id BIGINT NOT NULL
    CHECK (last_provider_receive_id > 0),
  last_source_endpoint TEXT NOT NULL
    CHECK (last_source_endpoint IN ('latest', 'live', 'archive', 'manual_test')),
  last_destination_line_reference TEXT NOT NULL
    CHECK (NULLIF(BTRIM(last_destination_line_reference), '') IS NOT NULL),

  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),

  PRIMARY KEY (
    business_id,
    suppression_scope,
    channel,
    key_version,
    recipient_token
  ),

  CHECK (retain_until IS NULL OR retain_until > effective_at)
);

CREATE INDEX inbound_suppression_ledger_active_lookup_idx
  ON phase4_smsir.inbound_suppression_ledger
    (business_id, suppression_scope, channel, key_version, recipient_token)
  WHERE status = 'active';

-- Keep this table inaccessible through PUBLIC. Only explicitly created
-- least-privilege Phase 4 roles may receive later, reviewed grants.
REVOKE ALL PRIVILEGES
  ON TABLE phase4_smsir.inbound_suppression_ledger
  FROM PUBLIC;

-- Application write semantics — design only, not executed here:
-- INSERT ... ON CONFLICT
--   (business_id, suppression_scope, channel, key_version, recipient_token)
-- DO UPDATE SET
--   status = 'active',
--   last_provider_environment = EXCLUDED.last_provider_environment,
--   last_provider_receive_id = EXCLUDED.last_provider_receive_id,
--   last_source_endpoint = EXCLUDED.last_source_endpoint,
--   last_destination_line_reference = EXCLUDED.last_destination_line_reference,
--   updated_at = now();
--
-- This is intentionally incomplete until retention is approved: the final
-- upsert must atomically derive/refresh retain_until from the exact active
-- policy. It must never set status='active' while carrying a past retain_until.
-- If the current policy/clock/hold lookup is missing or ambiguous, do not
-- finalize the Inbox receipt; return blocked/unavailable.
--
-- Keep first_provider_receive_id unchanged on duplicate STOP replay.
-- The Processor must read back the exact composite key and verify one active
-- row before finalizing the claimed Inbox receipt as processed.
--
-- Outbound lookup:
--   status = 'active' AND effective_at <= trusted_database_now
-- means blocked, regardless of retain_until.
-- retain_until is a DATA RETENTION / PURGE deadline, NOT a STOP expiry or
-- consent event. An active row past retain_until is blocked/unavailable, never
-- clear. Do not purge an active token until a separately approved lifecycle
-- proves that the old STOP was explicitly superseded/reactivated and all
-- retention/hold conditions are satisfied.
-- A missing table/row certainty, key mismatch, Crypto error, missing retained
-- key, DB error, retention-policy uncertainty, or ambiguous readback means
-- unavailable and blocked — NEVER "clear".
--
-- Do not create this table until the retention period and deletion/legal
-- policy has an explicit owner decision.

COMMIT;
