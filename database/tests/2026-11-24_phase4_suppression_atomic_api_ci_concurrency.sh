#!/usr/bin/env bash
set -euo pipefail

PG_CONTAINER="${1:-}"
if [[ -z "$PG_CONTAINER" ]]; then
  echo "missing disposable PostgreSQL 17 container id" >&2
  exit 2
fi

LOG_A="$(mktemp)"
LOG_B="$(mktemp)"
SQL_A="$(mktemp)"
SQL_B="$(mktemp)"
cleanup() {
  rm -f "$LOG_A" "$LOG_B" "$SQL_A" "$SQL_B"
}
trap cleanup EXIT

# Seed only non-routable fixtures in the disposable database.
docker exec -i "$PG_CONTAINER" psql -U postgres -d crm_state -X -v ON_ERROR_STOP=1 <<'SQL'
BEGIN;
SET ROLE phase4_smsir_owner;
INSERT INTO phase4_smsir.installation_binding (
  binding_key,business_id,binding_version,evidence_reference,provisioned_by
) VALUES (
  'business_id','BIZ-CI-RACE-01','ci-v1','EVIDENCE-CI-RACE','CI-OWNER'
);
INSERT INTO phase4_smsir.ci_retention_context (
  policy_key,policy_id,policy_version,retain_for,
  approved,hold_checked,hold_active,refresh_on_repeat,pause_after_key_lock
) VALUES (
  'active','CI-RACE-RETENTION','ci-v1',interval '48 hours',
  true,true,false,true,true
);
INSERT INTO phase4_smsir.inbound_receipt_ledger (
  provider_name,provider_environment,provider_receive_id,source_endpoint,received_at,
  destination_line_reference,command_code,processing_status,business_id,
  claim_token,claimed_by,claim_expires_at,
  suppression_scope,recipient_token,key_version
) VALUES
(
  'SMS.ir','sandbox',8201,'latest','2026-11-24T12:00:00Z',
  'LINE-REF-RACE-01','stop_internal_opt_out','classified','BIZ-CI-RACE-01',
  'CI-RACE-CLAIM-8201','ci-race-worker-a',clock_timestamp()+interval '15 minutes',
  'internal_stop',repeat('f',64),'k-ci'
),
(
  'SMS.ir','sandbox',8202,'latest','2026-11-24T12:00:01Z',
  'LINE-REF-RACE-02','stop_internal_opt_out','classified','BIZ-CI-RACE-01',
  'CI-RACE-CLAIM-8202','ci-race-worker-b',clock_timestamp()+interval '15 minutes',
  'internal_stop',repeat('f',64),'k-ci'
);
COMMIT;
SQL

SEEDED="$(docker exec "$PG_CONTAINER" psql -U postgres -d crm_state -X -A -t -c \
  "SELECT count(*) FROM phase4_smsir.inbound_receipt_ledger WHERE provider_environment='sandbox' AND provider_receive_id IN (8201,8202);")"
if [[ "$SEEDED" != "2" ]]; then
  echo "concurrency seed failed: expected two Inbox fixtures, got $SEEDED" >&2
  exit 1
fi

cat > "$SQL_A" <<'SQL'
SET application_name = 'phase4_stop_api_ci_tx_a';
SET ROLE phase4_smsir_runtime;
SELECT phase4_smsir.record_unmatched_internal_stop_ci(
  'SMS.ir','sandbox',8201,'ci-race-worker-a','CI-RACE-CLAIM-8201',false
);
RESET ROLE;
SQL

cat > "$SQL_B" <<'SQL'
SET application_name = 'phase4_stop_api_ci_tx_b';
SET ROLE phase4_smsir_runtime;
SELECT phase4_smsir.record_unmatched_internal_stop_ci(
  'SMS.ir','sandbox',8202,'ci-race-worker-b','CI-RACE-CLAIM-8202',false
);
RESET ROLE;
SQL

docker exec -i "$PG_CONTAINER" psql -U postgres -d crm_state -X -v ON_ERROR_STOP=1 < "$SQL_A" > "$LOG_A" 2>&1 &
PID_A=$!

# Wait until transaction A is sleeping after it has acquired the logical-key
# advisory lock. Transaction B then contends for the same key from another
# PostgreSQL backend while holding a different Inbox/Provider receive row.
ready=false
for _ in $(seq 1 100); do
  ACTIVE_SLEEP="$(docker exec "$PG_CONTAINER" psql -U postgres -d crm_state -X -A -t -c \
    "SELECT count(*) FROM pg_catalog.pg_stat_activity WHERE datname='crm_state' AND application_name='phase4_stop_api_ci_tx_a' AND pid <> pg_backend_pid() AND state='active' AND wait_event='PgSleep';")"
  if [[ "$ACTIVE_SLEEP" == "1" ]]; then
    ready=true
    break
  fi
  sleep 0.1
done
if [[ "$ready" != true ]]; then
  cat "$LOG_A" >&2
  wait "$PID_A"
  echo "transaction A did not reach the post-logical-lock sleep barrier" >&2
  exit 1
fi

docker exec -i "$PG_CONTAINER" psql -U postgres -d crm_state -X -v ON_ERROR_STOP=1 < "$SQL_B" > "$LOG_B" 2>&1
wait "$PID_A"

if ! grep -q "processed_new_episode" "$LOG_A"; then
  cat "$LOG_A" >&2
  echo "transaction A did not create the first Episode" >&2
  exit 1
fi
if ! grep -q "processed_existing_active_episode" "$LOG_B"; then
  cat "$LOG_B" >&2
  echo "transaction B did not append to the first active Episode" >&2
  exit 1
fi

STATE="$(docker exec "$PG_CONTAINER" psql -U postgres -d crm_state -X -A -t -c "
SELECT
  (SELECT count(*) FROM phase4_smsir.inbound_suppression_episode
    WHERE business_id='BIZ-CI-RACE-01' AND suppression_scope='internal_stop'
      AND channel='sms' AND key_version='k-ci' AND recipient_token=repeat('f',64))::text
  || '|' ||
  (SELECT count(*) FROM phase4_smsir.inbound_suppression_episode
    WHERE business_id='BIZ-CI-RACE-01' AND suppression_scope='internal_stop'
      AND channel='sms' AND key_version='k-ci' AND recipient_token=repeat('f',64)
      AND status='active')::text
  || '|' ||
  (SELECT count(*) FROM phase4_smsir.inbound_suppression_event
    WHERE event_type='provider_stop_observed'
      AND provider_environment='sandbox' AND provider_receive_id IN (8201,8202))::text
  || '|' ||
  (SELECT count(*) FROM phase4_smsir.inbound_receipt_ledger
    WHERE provider_environment='sandbox' AND provider_receive_id IN (8201,8202)
      AND processing_status='processed' AND claim_token IS NULL AND claimed_by IS NULL)::text
  || '|' ||
  (SELECT min(first_provider_receive_id)::text || ':' || max(last_provider_receive_id)::text
    FROM phase4_smsir.inbound_suppression_episode
    WHERE business_id='BIZ-CI-RACE-01' AND suppression_scope='internal_stop'
      AND channel='sms' AND key_version='k-ci' AND recipient_token=repeat('f',64));
")"
if [[ "$STATE" != "1|1|2|2|8201:8202" ]]; then
  echo "unexpected atomic concurrent state: $STATE" >&2
  cat "$LOG_A" >&2
  cat "$LOG_B" >&2
  exit 1
fi

# Owner-only explicit cleanup in this disposable database.
docker exec -i "$PG_CONTAINER" psql -U postgres -d crm_state -X -v ON_ERROR_STOP=1 <<'SQL'
BEGIN;
SET ROLE phase4_smsir_owner;
DELETE FROM phase4_smsir.inbound_suppression_event
WHERE provider_environment='sandbox' AND provider_receive_id IN (8201,8202);
DELETE FROM phase4_smsir.inbound_suppression_episode
WHERE business_id='BIZ-CI-RACE-01';
DELETE FROM phase4_smsir.inbound_receipt_ledger
WHERE provider_environment='sandbox' AND provider_receive_id IN (8201,8202);
DELETE FROM phase4_smsir.ci_retention_context WHERE policy_key='active';
ALTER TABLE phase4_smsir.installation_binding
  DISABLE TRIGGER installation_binding_no_row_mutation;
DELETE FROM phase4_smsir.installation_binding WHERE binding_key='business_id';
ALTER TABLE phase4_smsir.installation_binding
  ENABLE TRIGGER installation_binding_no_row_mutation;
COMMIT;
SQL

RESIDUAL="$(docker exec "$PG_CONTAINER" psql -U postgres -d crm_state -X -A -t -c "
SELECT
  (SELECT count(*) FROM phase4_smsir.installation_binding)::text || '|' ||
  (SELECT count(*) FROM phase4_smsir.ci_retention_context)::text || '|' ||
  (SELECT count(*) FROM phase4_smsir.inbound_receipt_ledger)::text || '|' ||
  (SELECT count(*) FROM phase4_smsir.inbound_suppression_episode)::text || '|' ||
  (SELECT count(*) FROM phase4_smsir.inbound_suppression_event)::text;
")"
if [[ "$RESIDUAL" != "0|0|0|0|0" ]]; then
  echo "concurrency fixture cleanup failed: $RESIDUAL" >&2
  exit 1
fi

echo "POSTGRES_CI_ATOMIC_STOP_CONCURRENCY=PASS"
echo "ONE_ACTIVE_EPISODE_TWO_PROVIDER_EVENTS=PASS"
echo "BOTH_INBOX_RECEIPTS_FINALIZED=PASS"
echo "INBOX_EPISODE_EVENT_SERIALIZATION=PASS"
echo "CI_ATOMIC_API_RESIDUAL_ROWS=$RESIDUAL"
