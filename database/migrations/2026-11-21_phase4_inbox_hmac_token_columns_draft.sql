-- PHASE 4 — Inbox HMAC token handoff columns
-- STATUS: DRAFT ONLY. DO NOT RUN until:
--   1) full n8n/DB backup and isolated restore are evidenced,
--   2) Crypto v2 HMAC runtime + dedicated credential are proven with synthetic vectors,
--   3) the HMAC key version/custody/retention plan is approved.
--
-- This migration is additive. It does not create the suppression ledger,
-- does not write receipt rows, and does not modify existing customer data.
-- It deliberately contains no raw phone/message fields and no secret material.

BEGIN;

DO $preflight$
BEGIN
  IF to_regclass('phase4_smsir.inbound_receipt_ledger') IS NULL THEN
    RAISE EXCEPTION 'Required table phase4_smsir.inbound_receipt_ledger does not exist';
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
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint
    WHERE conrelid = 'phase4_smsir.inbound_receipt_ledger'::regclass
      AND conname = 'inbound_receipt_ledger_suppression_token_shape_chk'
  ) THEN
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
          AND recipient_token ~ '^[0-9a-f]{64}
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
  END IF;
END
$constraint$;

ALTER TABLE phase4_smsir.inbound_receipt_ledger
  VALIDATE CONSTRAINT inbound_receipt_ledger_suppression_token_shape_chk;

COMMIT;

-- Post-migration read-only verification:
-- SELECT column_name, data_type
-- FROM information_schema.columns
-- WHERE table_schema='phase4_smsir'
--   AND table_name='inbound_receipt_ledger'
--   AND column_name IN ('suppression_scope','recipient_token','key_version')
-- ORDER BY column_name;
--
-- SELECT conname, convalidated
-- FROM pg_constraint
-- WHERE conrelid='phase4_smsir.inbound_receipt_ledger'::regclass
--   AND conname='inbound_receipt_ledger_suppression_token_shape_chk';

          AND NULLIF(BTRIM(key_version), '') IS NOT NULL
          AND command_code = 'stop_internal_opt_out'
          AND NULLIF(BTRIM(business_id), '') IS NOT NULL
          AND customer_id IS NULL
          AND sender_reference IS NULL
          AND consent_record_id IS NULL
          AND permission_source_system IS NULL
          AND permission_source_record_id IS NULL
        )
      ) NOT VALID;
  END IF;
END
$constraint$;

ALTER TABLE phase4_smsir.inbound_receipt_ledger
  VALIDATE CONSTRAINT inbound_receipt_ledger_suppression_token_shape_chk;

COMMIT;

-- Post-migration read-only verification:
-- SELECT column_name, data_type
-- FROM information_schema.columns
-- WHERE table_schema='phase4_smsir'
--   AND table_name='inbound_receipt_ledger'
--   AND column_name IN ('suppression_scope','recipient_token','key_version')
-- ORDER BY column_name;
--
-- SELECT conname, convalidated
-- FROM pg_constraint
-- WHERE conrelid='phase4_smsir.inbound_receipt_ledger'::regclass
--   AND conname='inbound_receipt_ledger_suppression_token_shape_chk';
