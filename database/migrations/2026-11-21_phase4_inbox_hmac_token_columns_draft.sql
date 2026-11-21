-- PHASE 4 — Inbox HMAC token handoff columns
-- STATUS: DRAFT ONLY — DO NOT RUN.
-- Preconditions:
--   1. Full n8n database/volume backup and isolated restore are proven.
--   2. Crypto v2 HMAC runtime and dedicated credential pass synthetic vectors.
--   3. Key custody, fixed initial key version, retention and recovery rules are approved.
--
-- Additive only. Existing receipt rows retain NULL in all three new fields.
-- No raw phone, raw message, canonical mobile, or secret is stored here.
-- destination_line_reference is the existing opaque Provider_Line_Reference,
-- not the provider line number.

BEGIN;

DO $preflight$
DECLARE
  missing_columns TEXT;
BEGIN
  IF to_regclass('phase4_smsir.inbound_receipt_ledger') IS NULL THEN
    RAISE EXCEPTION 'Required table phase4_smsir.inbound_receipt_ledger does not exist';
  END IF;

  SELECT string_agg(required.column_name, ', ')
    INTO missing_columns
  FROM (
    VALUES
      ('business_id'),
      ('customer_id'),
      ('consent_record_id'),
      ('sender_reference'),
      ('permission_source_system'),
      ('permission_source_record_id'),
      ('destination_line_reference'),
      ('command_code')
  ) AS required(column_name)
  WHERE NOT EXISTS (
    SELECT 1
    FROM information_schema.columns c
    WHERE c.table_schema = 'phase4_smsir'
      AND c.table_name = 'inbound_receipt_ledger'
      AND c.column_name = required.column_name
  );

  IF missing_columns IS NOT NULL THEN
    RAISE EXCEPTION 'Inbox schema does not match the reviewed Phase 4 contract; missing columns: %', missing_columns;
  END IF;
END
$preflight$;

ALTER TABLE phase4_smsir.inbound_receipt_ledger
  ADD COLUMN IF NOT EXISTS suppression_scope TEXT,
  ADD COLUMN IF NOT EXISTS recipient_token TEXT,
  ADD COLUMN IF NOT EXISTS key_version TEXT;

DO $types$
DECLARE
  bad_columns TEXT;
BEGIN
  SELECT string_agg(column_name || ':' || data_type, ', ')
    INTO bad_columns
  FROM information_schema.columns
  WHERE table_schema = 'phase4_smsir'
    AND table_name = 'inbound_receipt_ledger'
    AND (
      (column_name = 'suppression_scope' AND data_type <> 'text')
      OR (column_name = 'recipient_token' AND data_type <> 'text')
      OR (column_name = 'key_version' AND data_type <> 'text')
    );

  IF bad_columns IS NOT NULL THEN
    RAISE EXCEPTION 'Unexpected existing suppression column types: %', bad_columns;
  END IF;
END
$types$;

DO $constraint$
DECLARE
  existing_definition TEXT;
BEGIN
  SELECT pg_get_constraintdef(oid)
    INTO existing_definition
  FROM pg_constraint
  WHERE conrelid = 'phase4_smsir.inbound_receipt_ledger'::regclass
    AND conname = 'inbound_receipt_ledger_suppression_token_shape_chk';

  IF existing_definition IS NULL THEN
    ALTER TABLE phase4_smsir.inbound_receipt_ledger
      ADD CONSTRAINT inbound_receipt_ledger_suppression_token_shape_chk
      CHECK (
        (
          suppression_scope IS NULL
          AND recipient_token IS NULL
          AND key_version IS NULL
        )
        OR
        (
          suppression_scope IS NOT NULL
          AND recipient_token IS NOT NULL
          AND key_version IS NOT NULL
          AND suppression_scope = 'internal_stop'
          AND recipient_token ~ '^[0-9a-f]{64}$'
          AND NULLIF(BTRIM(key_version), '') IS NOT NULL
          AND command_code = 'stop_internal_opt_out'
          AND NULLIF(BTRIM(business_id), '') IS NOT NULL
          AND NULLIF(BTRIM(destination_line_reference), '') IS NOT NULL
          AND customer_id IS NULL
          AND sender_reference IS NULL
          AND consent_record_id IS NULL
          AND permission_source_system IS NULL
          AND permission_source_record_id IS NULL
        )
      ) NOT VALID;
  ELSIF position('recipient_token' IN existing_definition) = 0
     OR position('destination_line_reference' IN existing_definition) = 0
     OR position('stop_internal_opt_out' IN existing_definition) = 0 THEN
    RAISE EXCEPTION 'An existing suppression-token constraint has a conflicting definition: %', existing_definition;
  END IF;
END
$constraint$;

ALTER TABLE phase4_smsir.inbound_receipt_ledger
  VALIDATE CONSTRAINT inbound_receipt_ledger_suppression_token_shape_chk;

COMMIT;

-- Post-migration read-only verification:
-- SELECT column_name, data_type
-- FROM information_schema.columns
-- WHERE table_schema = 'phase4_smsir'
--   AND table_name = 'inbound_receipt_ledger'
--   AND column_name IN ('suppression_scope', 'recipient_token', 'key_version')
-- ORDER BY column_name;
--
-- SELECT conname, convalidated, pg_get_constraintdef(oid)
-- FROM pg_constraint
-- WHERE conrelid = 'phase4_smsir.inbound_receipt_ledger'::regclass
--   AND conname = 'inbound_receipt_ledger_suppression_token_shape_chk';
