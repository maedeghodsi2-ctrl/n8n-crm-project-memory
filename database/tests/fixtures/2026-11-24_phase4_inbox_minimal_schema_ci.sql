-- CI FIXTURE ONLY — minimal Inbox clone for the disposable Phase 4 API prototype.
-- Never apply to crm_state or any persistent database.
SET ROLE phase4_smsir_owner;

CREATE TABLE phase4_smsir.inbound_receipt_ledger (
  provider_name TEXT NOT NULL DEFAULT 'SMS.ir',
  provider_environment TEXT NOT NULL CHECK (provider_environment IN ('sandbox','production')),
  provider_receive_id BIGINT NOT NULL CHECK (provider_receive_id > 0),
  source_endpoint TEXT NOT NULL CHECK (source_endpoint IN ('latest','live','archive','manual_test')),
  received_at TIMESTAMPTZ NOT NULL,
  sender_reference TEXT,
  destination_line_reference TEXT,
  command_code TEXT NOT NULL CHECK (command_code IN (
    'start_opt_in','stop_internal_opt_out','carrier_stop_11',
    'carrier_resubscribe_12','unrecognized','not_classified'
  )),
  processing_status TEXT NOT NULL DEFAULT 'received' CHECK (processing_status IN (
    'received','classified','processed','blocked','failed_retryable','failed_terminal'
  )),
  processing_attempt_count INTEGER NOT NULL DEFAULT 0 CHECK (processing_attempt_count >= 0),
  last_error_code TEXT,
  first_seen_at TIMESTAMPTZ NOT NULL DEFAULT clock_timestamp(),
  last_updated_at TIMESTAMPTZ NOT NULL DEFAULT clock_timestamp(),
  business_id TEXT,
  customer_id TEXT,
  consent_record_id TEXT,
  permission_source_system TEXT,
  permission_source_record_id TEXT,
  claim_token TEXT,
  claimed_by TEXT,
  claim_expires_at TIMESTAMPTZ,
  processed_at TIMESTAMPTZ,
  suppression_scope TEXT,
  recipient_token TEXT,
  key_version TEXT,
  PRIMARY KEY (provider_name, provider_environment, provider_receive_id),
  CHECK (
    (suppression_scope IS NULL AND recipient_token IS NULL AND key_version IS NULL)
    OR
    (
      suppression_scope='internal_stop'
      AND recipient_token ~ '^[0-9a-f]{64}$'
      AND NULLIF(btrim(key_version),'') IS NOT NULL
      AND command_code='stop_internal_opt_out'
      AND NULLIF(btrim(business_id),'') IS NOT NULL
      AND NULLIF(btrim(destination_line_reference),'') IS NOT NULL
      AND customer_id IS NULL
      AND sender_reference IS NULL
      AND consent_record_id IS NULL
      AND permission_source_system IS NULL
      AND permission_source_record_id IS NULL
    )
  )
);
