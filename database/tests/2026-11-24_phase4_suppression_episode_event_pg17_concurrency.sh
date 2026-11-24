#!/usr/bin/env bash
set -euo pipefail

PG_CONTAINER="$1"
if [[ -z "$PG_CONTAINER" ]]; then
  echo "missing disposable PostgreSQL container id" >&2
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

cat > "$SQL_A" <<'SQL'
SET application_name = 'phase4_suppression_concurrency_tx_a';
SET ROLE phase4_smsir_owner;
BEGIN;
INSERT INTO phase4_smsir.inbound_suppression_episode (
  business_id, suppression_scope, channel, key_version, recipient_token,
  effective_at,
  first_provider_name, first_provider_environment, first_provider_receive_id,
  first_source_endpoint, first_received_at, first_destination_line_reference,
  last_provider_name, last_provider_environment, last_provider_receive_id,
  last_source_endpoint, last_received_at, last_destination_line_reference
) VALUES (
  'BIZ-PG17-CONCURRENT', 'internal_stop', 'sms', 'k1', repeat('c', 64),
  now(),
  'SMS.ir', 'sandbox', 7001, 'manual_test', now(), 'LINE-REF-CONCURRENT-A',
  'SMS.ir', 'sandbox', 7001, 'manual_test', now(), 'LINE-REF-CONCURRENT-A'
);
SELECT pg_catalog.pg_sleep(5);
COMMIT;
SQL

cat > "$SQL_B" <<'SQL'
SET ROLE phase4_smsir_owner;
INSERT INTO phase4_smsir.inbound_suppression_episode (
  business_id, suppression_scope, channel, key_version, recipient_token,
  effective_at,
  first_provider_name, first_provider_environment, first_provider_receive_id,
  first_source_endpoint, first_received_at, first_destination_line_reference,
  last_provider_name, last_provider_environment, last_provider_receive_id,
  last_source_endpoint, last_received_at, last_destination_line_reference
) VALUES (
  'BIZ-PG17-CONCURRENT', 'internal_stop', 'sms', 'k1', repeat('c', 64),
  now(),
  'SMS.ir', 'sandbox', 7002, 'manual_test', now(), 'LINE-REF-CONCURRENT-B',
  'SMS.ir', 'sandbox', 7002, 'manual_test', now(), 'LINE-REF-CONCURRENT-B'
);
SQL

docker exec -i "$PG_CONTAINER" psql -U postgres -d crm_state -X -v ON_ERROR_STOP=1 < "$SQL_A" > "$LOG_A" 2>&1 &
PID_A=$!

# Wait until transaction A is visibly sleeping after its INSERT. It still
# holds the uncommitted partial-unique-index key while transaction B starts.
ready=false
for _ in $(seq 1 80); do
  ACTIVE_SLEEP="$(docker exec "$PG_CONTAINER" psql -U postgres -d crm_state -X -A -t -c "SELECT count(*) FROM pg_catalog.pg_stat_activity WHERE datname='crm_state' AND application_name='phase4_suppression_concurrency_tx_a' AND pid <> pg_backend_pid() AND state='active' AND query LIKE '%pg_sleep(5)%';")"
  if [[ "$ACTIVE_SLEEP" == "1" ]]; then
    ready=true
    break
  fi
  sleep 0.1
done
if [[ "$ready" != true ]]; then
  cat "$LOG_A" >&2
  wait "$PID_A"
  echo "first concurrent transaction did not reach its lock-holding sleep" >&2
  exit 1
fi

set +e
docker exec -i "$PG_CONTAINER" psql -U postgres -d crm_state -X -v ON_ERROR_STOP=1 < "$SQL_B" > "$LOG_B" 2>&1
STATUS_B=$?
set -e

wait "$PID_A"

if [[ "$STATUS_B" -eq 0 ]]; then
  cat "$LOG_B" >&2
  echo "second concurrent active episode insert unexpectedly succeeded" >&2
  exit 1
fi
if ! grep -q "inbound_suppression_episode_one_active_uq" "$LOG_B"; then
  cat "$LOG_B" >&2
  echo "second transaction failed for a reason other than the active-episode unique index" >&2
  exit 1
fi

COUNT="$(docker exec "$PG_CONTAINER" psql -U postgres -d crm_state -X -A -t -c "SELECT count(*)::text || '|' || count(*) FILTER (WHERE status='active')::text FROM phase4_smsir.inbound_suppression_episode WHERE business_id='BIZ-PG17-CONCURRENT' AND suppression_scope='internal_stop' AND channel='sms' AND key_version='k1' AND recipient_token=repeat('c',64);")"
if [[ "$COUNT" != "1|1" ]]; then
  echo "expected exactly one episode and one active episode; observed: $COUNT" >&2
  exit 1
fi

docker exec "$PG_CONTAINER" psql -U postgres -d crm_state -X -v ON_ERROR_STOP=1 -c "SET ROLE phase4_smsir_owner; DELETE FROM phase4_smsir.inbound_suppression_episode WHERE business_id='BIZ-PG17-CONCURRENT' AND suppression_scope='internal_stop' AND channel='sms' AND key_version='k1' AND recipient_token=repeat('c',64);"

echo "POSTGRES_CONCURRENT_ACTIVE_EPISODE_UNIQUENESS=PASS"
echo "ONE_ACTIVE_EPISODE=PASS"
echo "SECOND_INSERT_DENIED_BY_PARTIAL_UNIQUE_INDEX=PASS"
