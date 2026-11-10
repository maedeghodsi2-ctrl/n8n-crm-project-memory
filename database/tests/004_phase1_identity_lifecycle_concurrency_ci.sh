#!/usr/bin/env bash
set -euo pipefail

: "${PGHOST:?PGHOST is required}"
: "${PGPORT:?PGPORT is required}"
: "${PGUSER:?PGUSER is required}"
: "${PGPASSWORD:?PGPASSWORD is required}"
: "${PGDATABASE:?PGDATABASE is required}"

if [[ "$PGDATABASE" != "phase1_sandbox" ]]; then
  echo "Refusing concurrency tests outside phase1_sandbox (PGDATABASE=$PGDATABASE)" >&2
  exit 2
fi

export PGOPTIONS="${PGOPTIONS:-} -c statement_timeout=30000 -c lock_timeout=20000"
tmp_dir="$(mktemp -d)"
cleanup() {
  rm -rf "$tmp_dir"
}
trap cleanup EXIT

psqlq() {
  psql -X -qAt -v ON_ERROR_STOP=1 "$@"
}

psql_role() {
  local role="$1"
  local sql="$2"
  psqlq -c "SET ROLE $role" -c "$sql"
}

json_field() {
  local raw="$1"
  local field="$2"
  python3 -c '
import json, sys
field = sys.argv[1]
lines = [line.strip() for line in sys.stdin.read().splitlines() if line.strip()]
for line in reversed(lines):
    try:
        obj = json.loads(line)
        if isinstance(obj, dict) and field in obj:
            value = obj[field]
            print("" if value is None else value)
            raise SystemExit(0)
    except json.JSONDecodeError:
        pass
raise SystemExit(f"missing JSON field: {field}; output={lines[-5:]}")
' "$field" <<<"$raw"
}

assert_json_field() {
  local raw="$1"
  local field="$2"
  local expected="$3"
  local actual
  actual="$(json_field "$raw" "$field")"
  if [[ "$actual" != "$expected" ]]; then
    echo "Expected JSON $field=$expected, got $actual; raw output: $raw" >&2
    return 1
  fi
}

assert_json_number_ge() {
  local raw="$1"
  local field="$2"
  local minimum="$3"
  python3 -c '
import json, sys
raw, field, minimum = sys.argv[1], sys.argv[2], int(sys.argv[3])
lines = [x.strip() for x in raw.splitlines() if x.strip()]
for line in reversed(lines):
    try:
        value = int(json.loads(line)[field])
        if value >= minimum:
            raise SystemExit(0)
        raise SystemExit(f"{field}={value}, expected >= {minimum}")
    except json.JSONDecodeError:
        continue
raise SystemExit(f"no JSON object contained {field}: {raw}")
' "$raw" "$field" "$minimum"
}

assert_sql_value() {
  local role="$1"
  local sql="$2"
  local expected="$3"
  local actual
  actual="$(psql_role "$role" "$sql")"
  if [[ "$actual" != "$expected" ]]; then
    echo "SQL assertion failed. Expected [$expected], got [$actual]. Query: $sql" >&2
    return 1
  fi
}

assert_blocked_for() {
  local elapsed_ms="$1"
  local scenario="$2"
  if (( elapsed_ms < 1500 )); then
    echo "$scenario did not wait on the held row/advisory lock (elapsed ${elapsed_ms}ms)" >&2
    return 1
  fi
  echo "PASS $scenario serialized; waiter elapsed ${elapsed_ms}ms"
}

wait_for_marker() {
  local marker="$1"
  local pid="$2"
  local output="$3"
  for _ in $(seq 1 150); do
    if [[ -f "$marker" ]]; then
      return 0
    fi
    if ! kill -0 "$pid" 2>/dev/null; then
      echo "Concurrency session exited before marker: $marker" >&2
      cat "$output" >&2 || true
      return 1
    fi
    sleep 0.1
  done
  echo "Timed out waiting for concurrency marker: $marker" >&2
  cat "$output" >&2 || true
  return 1
}

wait_for_session() {
  local pid="$1"
  local output="$2"
  if ! wait "$pid"; then
    echo "Concurrency session failed:" >&2
    cat "$output" >&2 || true
    return 1
  fi
}

elapsed_ms_since() {
  local start="$1"
  local end
  end="$(date +%s%3N)"
  echo $((end - start))
}

provision_verified_identity() {
  local participant="$1"
  local customer="$2"
  local suffix="$3"
  local provision
  local identity_id
  local verify

  provision="$(psql_role crm_migrator "SELECT crm_runtime.provision_customer_identity(
    'SYNTHETIC_IDENTITY_CI','test_channel','test_account_ci',
    '$participant','$customer','synthetic:$suffix:source',
    'concurrency CI fixture','synthetic:$suffix:evidence',
    'synthetic:$suffix:approval','ci-provision-$suffix'
  );")"
  assert_json_field "$provision" outcome provisioned
  identity_id="$(json_field "$provision" identity_id)"

  verify="$(psql_role crm_migrator "SELECT crm_runtime.verify_customer_identity(
    '$identity_id'::uuid,'concurrency CI verify','synthetic:$suffix:verify-evidence',
    'synthetic:$suffix:verify-approval','ci-verify-$suffix'
  );")"
  assert_json_field "$verify" outcome verified
  echo "$identity_id"
}

accept_synthetic_inbound() {
  local participant="$1"
  local conversation="$2"
  local suffix="$3"
  local raw
  raw="$(psql_role crm_runtime "SELECT crm_runtime.accept_inbound_message(
    'SYNTHETIC_IDENTITY_CI','test_channel','test_account_ci',
    'ci-inbound-$suffix','ci-event-$suffix','ci-update-$suffix',
    'ci-message-$suffix',NULL,clock_timestamp(),
    '$conversation','$participant',repeat('a',64),
    '{\"text\":\"synthetic identity concurrency $suffix\"}'::jsonb,NULL
  );")"
  assert_json_field "$raw" outcome accepted_new
  json_field "$raw" inbound_message_id
}

start_session() {
  local sql_file="$1"
  local output="$2"
  psql -X -qAt -v ON_ERROR_STOP=1 -f "$sql_file" >"$output" 2>&1 &
  echo $!
}

# The CI service is fresh and disposable. Only synthetic account and identities are created.
psql_role crm_owner "INSERT INTO crm_control.channel_accounts (
  business_id,channel,channel_account_id,provider_account_id,credential_reference,
  enabled,verification_status,verified_at,debounce_quiet_ms,debounce_max_wait_ms,
  max_processing_attempts,max_lease_reclaims
) VALUES (
  'SYNTHETIC_IDENTITY_CI','test_channel','test_account_ci',
  'synthetic-provider-account-ci','synthetic:no-secret',
  true,'verified',clock_timestamp(),0,0,3,3
);"

echo "Scenario A — inbound acquires participant lock first; rebind must wait and then block."
identity_a="$(provision_verified_identity race-user-a race-customer-a1 race-a)"
marker_a="$tmp_dir/a_ingress_ready"
out_a="$tmp_dir/a_ingress.out"
sql_a="$tmp_dir/a_ingress.sql"
cat >"$sql_a" <<SQL
BEGIN;
SET LOCAL ROLE crm_runtime;
SET LOCAL statement_timeout='30s';
SELECT crm_runtime.accept_inbound_message(
  'SYNTHETIC_IDENTITY_CI','test_channel','test_account_ci',
  'ci-inbound-a','ci-event-a','ci-update-a','ci-message-a',NULL,
  clock_timestamp(),'ci-conversation-a','race-user-a',repeat('a',64),
  '{"text":"A inbound holds participant lock"}'::jsonb,NULL
);
\! touch $marker_a
SELECT pg_sleep(3);
COMMIT;
SQL
pid_a="$(start_session "$sql_a" "$out_a")"
wait_for_marker "$marker_a" "$pid_a" "$out_a"
start_ms="$(date +%s%3N)"
rebind_a="$(psql_role crm_migrator "SELECT crm_runtime.rebind_customer_identity(
  '$identity_a'::uuid,'race-customer-a2','A rebind waits for inbound',
  'synthetic:a:rebind-evidence','synthetic:a:rebind-approval','ci-rebind-a'
);")"
elapsed_ms="$(elapsed_ms_since "$start_ms")"
wait_for_session "$pid_a" "$out_a"
assert_blocked_for "$elapsed_ms" "A inbound-vs-rebind"
assert_json_field "$rebind_a" outcome pending_work
assert_json_number_ge "$rebind_a" pending_messages 1
assert_sql_value crm_owner "SELECT customer_id FROM crm_identity.customer_channel_identities
  WHERE identity_id='$identity_a'::uuid" "race-customer-a1"
assert_sql_value crm_owner "SELECT customer_id FROM crm_runtime.inbound_messages
  WHERE idempotency_key='ci-inbound-a'" "race-customer-a1"

echo "Scenario B — rebind acquires participant lock first; later inbound must use replacement mapping."
identity_b="$(provision_verified_identity race-user-b race-customer-b1 race-b)"
marker_b="$tmp_dir/b_rebind_ready"
out_b="$tmp_dir/b_rebind.out"
sql_b="$tmp_dir/b_rebind.sql"
cat >"$sql_b" <<SQL
BEGIN;
SET LOCAL ROLE crm_migrator;
SET LOCAL statement_timeout='30s';
SELECT crm_runtime.rebind_customer_identity(
  '$identity_b'::uuid,'race-customer-b2','B rebind wins before inbound',
  'synthetic:b:rebind-evidence','synthetic:b:rebind-approval','ci-rebind-b'
);
\! touch $marker_b
SELECT pg_sleep(3);
COMMIT;
SQL
pid_b="$(start_session "$sql_b" "$out_b")"
wait_for_marker "$marker_b" "$pid_b" "$out_b"
rebind_b="$(cat "$out_b")"
assert_json_field "$rebind_b" outcome rebound
new_identity_b="$(json_field "$rebind_b" identity_id)"
start_ms="$(date +%s%3N)"
inbound_b="$(psql_role crm_runtime "SELECT crm_runtime.accept_inbound_message(
  'SYNTHETIC_IDENTITY_CI','test_channel','test_account_ci',
  'ci-inbound-b','ci-event-b','ci-update-b','ci-message-b',NULL,
  clock_timestamp(),'ci-conversation-b','race-user-b',repeat('b',64),
  '{\"text\":\"B inbound waits for replacement mapping\"}'::jsonb,NULL
);")"
elapsed_ms="$(elapsed_ms_since "$start_ms")"
wait_for_session "$pid_b" "$out_b"
assert_blocked_for "$elapsed_ms" "B rebind-vs-inbound"
assert_json_field "$inbound_b" outcome accepted_new
assert_json_field "$inbound_b" identity_status verified
inbound_b_id="$(json_field "$inbound_b" inbound_message_id)"
assert_sql_value crm_owner "SELECT identity_id::text || '|' || customer_id
  FROM crm_runtime.inbound_messages WHERE inbound_message_id='$inbound_b_id'::uuid" "$new_identity_b|race-customer-b2"
assert_sql_value crm_owner "SELECT count(*) FROM crm_identity.customer_channel_identities
  WHERE business_id='SYNTHETIC_IDENTITY_CI' AND channel='test_channel'
    AND channel_account_id='test_account_ci' AND platform_user_id='race-user-b'
    AND verification_status='verified'" "1"

echo "Scenario C — concurrent exact provision replay must produce one candidate and one audit row."
marker_c="$tmp_dir/c_provision_ready"
out_c="$tmp_dir/c_provision.out"
sql_c="$tmp_dir/c_provision.sql"
cat >"$sql_c" <<SQL
BEGIN;
SET LOCAL ROLE crm_migrator;
SET LOCAL statement_timeout='30s';
SELECT crm_runtime.provision_customer_identity(
  'SYNTHETIC_IDENTITY_CI','test_channel','test_account_ci',
  'race-user-c','race-customer-c1','synthetic:race-c:source',
  'concurrent provision replay','synthetic:race-c:evidence',
  'synthetic:race-c:approval','ci-provision-c'
);
\! touch $marker_c
SELECT pg_sleep(3);
COMMIT;
SQL
pid_c="$(start_session "$sql_c" "$out_c")"
wait_for_marker "$marker_c" "$pid_c" "$out_c"
provision_c_a="$(cat "$out_c")"
assert_json_field "$provision_c_a" outcome provisioned
identity_c="$(json_field "$provision_c_a" identity_id)"
start_ms="$(date +%s%3N)"
provision_c_b="$(psql_role crm_migrator "SELECT crm_runtime.provision_customer_identity(
  'SYNTHETIC_IDENTITY_CI','test_channel','test_account_ci',
  'race-user-c','race-customer-c1','synthetic:race-c:source',
  'concurrent provision replay','synthetic:race-c:evidence',
  'synthetic:race-c:approval','ci-provision-c'
);")"
elapsed_ms="$(elapsed_ms_since "$start_ms")"
wait_for_session "$pid_c" "$out_c"
assert_blocked_for "$elapsed_ms" "C concurrent exact provision"
assert_json_field "$provision_c_b" outcome duplicate_noop
assert_json_field "$provision_c_b" identity_id "$identity_c"
provision_c_conflict="$(psql_role crm_migrator "SELECT crm_runtime.provision_customer_identity(
  'SYNTHETIC_IDENTITY_CI','test_channel','test_account_ci',
  'race-user-c','race-customer-c2','synthetic:race-c:source',
  'concurrent provision replay','synthetic:race-c:evidence',
  'synthetic:race-c:approval','ci-provision-c'
);")"
assert_json_field "$provision_c_conflict" outcome idempotency_conflict
assert_sql_value crm_owner "SELECT count(*) FROM crm_identity.customer_channel_identities
  WHERE business_id='SYNTHETIC_IDENTITY_CI' AND channel='test_channel'
    AND channel_account_id='test_account_ci' AND platform_user_id='race-user-c'
    AND verification_status IN ('unverified','review_required')" "1"
assert_sql_value crm_owner "SELECT count(*) FROM crm_identity.identity_operations
  WHERE business_id='SYNTHETIC_IDENTITY_CI' AND idempotency_key='ci-provision-c'" "1"

prepare_outbox_fixture() {
  local suffix="$1"
  local participant="$2"
  local conversation="$3"
  local idem="$4"
  local send_key="$5"
  local inbound_id="$6"
  local sql_file="$tmp_dir/prepare-$suffix.sql"
  cat >"$sql_file" <<SQL
SET ROLE crm_owner;
DO \$prepare_outbox\$
DECLARE
  v_inbound uuid;
  v_batch uuid:=pg_catalog.gen_random_uuid();
  v_result uuid:=pg_catalog.gen_random_uuid();
  v_out jsonb;
BEGIN
  SELECT inbound_message_id INTO STRICT v_inbound
  FROM crm_runtime.inbound_messages WHERE idempotency_key='$idem';

  UPDATE crm_runtime.inbound_messages SET processing_status='completed'
  WHERE inbound_message_id=v_inbound;
  UPDATE crm_runtime.conversation_state
  SET processed_sequence=received_sequence,pending_count=0,
      first_pending_at=NULL,last_pending_at=NULL,next_attempt_at=NULL,
      updated_at=clock_timestamp()
  WHERE business_id='SYNTHETIC_IDENTITY_CI' AND channel='test_channel'
    AND channel_account_id='test_account_ci' AND conversation_id='$conversation';

  INSERT INTO crm_runtime.response_batches(
    response_batch_id,business_id,channel,channel_account_id,conversation_id,
    first_sequence,last_sequence,batch_status,worker_id,lease_generation,claimed_at
  ) VALUES (
    v_batch,'SYNTHETIC_IDENTITY_CI','test_channel','test_account_ci',
    '$conversation',1,1,'processing','ci-worker-$suffix',1,clock_timestamp()
  );
  UPDATE crm_runtime.conversation_state
  SET active_batch_id=v_batch,lease_owner='ci-worker-$suffix',
      lease_expires_at=clock_timestamp()+interval '60 seconds',
      lease_heartbeat_at=clock_timestamp(),lease_generation=1,
      updated_at=clock_timestamp()
  WHERE business_id='SYNTHETIC_IDENTITY_CI' AND channel='test_channel'
    AND channel_account_id='test_account_ci' AND conversation_id='$conversation';

  INSERT INTO crm_runtime.response_results(
    response_result_id,response_batch_id,business_id,channel,channel_account_id,
    conversation_id,result_status,response_text
  ) VALUES (
    v_result,v_batch,'SYNTHETIC_IDENTITY_CI','test_channel','test_account_ci',
    '$conversation','guard_approved','synthetic Guard-approved $suffix response'
  );

  v_out:=crm_runtime.create_outbound_intent(v_result,'$send_key');
  IF v_out->>'outcome'<>'created' THEN
    RAISE EXCEPTION 'create_outbound_intent failed for $suffix: %',v_out;
  END IF;

  UPDATE crm_runtime.response_batches
  SET batch_status='completed',completed_at=clock_timestamp(),
      worker_id=NULL,lease_generation=NULL,claimed_at=NULL
  WHERE response_batch_id=v_batch;
  UPDATE crm_runtime.conversation_state
  SET active_batch_id=NULL,lease_owner=NULL,lease_expires_at=NULL,
      lease_heartbeat_at=NULL,processed_sequence=received_sequence,
      updated_at=clock_timestamp()
  WHERE business_id='SYNTHETIC_IDENTITY_CI' AND channel='test_channel'
    AND channel_account_id='test_account_ci' AND conversation_id='$conversation';
END;
\$prepare_outbox\$;
SQL
  psql -X -v ON_ERROR_STOP=1 -f "$sql_file"
}

echo "Scenario D1 — sender claim holds identity SHARE; rebind must wait and observe attempting."
identity_d1="$(provision_verified_identity race-user-d1 race-customer-d1 race-d1)"
inbound_d1="$(accept_synthetic_inbound race-user-d1 ci-conversation-d1 d1)"
prepare_outbox_fixture d1 race-user-d1 ci-conversation-d1 ci-inbound-d1 ci-send-d1 "$inbound_d1"
marker_d1="$tmp_dir/d1_claim_ready"
out_d1="$tmp_dir/d1_claim.out"
sql_d1="$tmp_dir/d1_claim.sql"
cat >"$sql_d1" <<SQL
BEGIN;
SET LOCAL ROLE crm_runtime;
SET LOCAL statement_timeout='30s';
SELECT crm_runtime.claim_outbound_intent(
  'SYNTHETIC_IDENTITY_CI','test_channel','test_account_ci','ci-sender-d1'
);
\! touch $marker_d1
SELECT pg_sleep(3);
COMMIT;
SQL
pid_d1="$(start_session "$sql_d1" "$out_d1")"
wait_for_marker "$marker_d1" "$pid_d1" "$out_d1"
claim_d1_a="$(cat "$out_d1")"
assert_json_field "$claim_d1_a" outcome attempting
start_ms="$(date +%s%3N)"
rebind_d1="$(psql_role crm_migrator "SELECT crm_runtime.rebind_customer_identity(
  '$identity_d1'::uuid,'race-customer-d1-new','D1 rebind waits for sender claim',
  'synthetic:d1:rebind-evidence','synthetic:d1:rebind-approval','ci-rebind-d1'
);")"
elapsed_ms="$(elapsed_ms_since "$start_ms")"
wait_for_session "$pid_d1" "$out_d1"
assert_blocked_for "$elapsed_ms" "D1 sender-claim-vs-rebind"
assert_json_field "$rebind_d1" outcome pending_work
assert_json_field "$rebind_d1" ambiguous_outbound_intents 1
assert_sql_value crm_owner "SELECT send_status || '|' || attempt_count::text
  FROM crm_runtime.outbound_outbox WHERE send_idempotency_key='ci-send-d1'" "attempting|1"
assert_sql_value crm_owner "SELECT verification_status FROM crm_identity.customer_channel_identities
  WHERE identity_id='$identity_d1'::uuid" "verified"

echo "Scenario D2 — rebind holds identity UPDATE; sender must not claim the cancelled intent."
identity_d2="$(provision_verified_identity race-user-d2 race-customer-d2 race-d2)"
inbound_d2="$(accept_synthetic_inbound race-user-d2 ci-conversation-d2 d2)"
prepare_outbox_fixture d2 race-user-d2 ci-conversation-d2 ci-inbound-d2 ci-send-d2 "$inbound_d2"
marker_d2="$tmp_dir/d2_rebind_ready"
out_d2="$tmp_dir/d2_rebind.out"
sql_d2="$tmp_dir/d2_rebind.sql"
cat >"$sql_d2" <<SQL
BEGIN;
SET LOCAL ROLE crm_migrator;
SET LOCAL statement_timeout='30s';
SELECT crm_runtime.rebind_customer_identity(
  '$identity_d2'::uuid,'race-customer-d2-new','D2 operator wins before sender claim',
  'synthetic:d2:rebind-evidence','synthetic:d2:rebind-approval','ci-rebind-d2'
);
\! touch $marker_d2
SELECT pg_sleep(3);
COMMIT;
SQL
pid_d2="$(start_session "$sql_d2" "$out_d2")"
wait_for_marker "$marker_d2" "$pid_d2" "$out_d2"
rebind_d2_a="$(cat "$out_d2")"
assert_json_field "$rebind_d2_a" outcome rebound
assert_json_field "$rebind_d2_a" cancelled_outbound_intents 1
new_identity_d2="$(json_field "$rebind_d2_a" identity_id)"
start_ms="$(date +%s%3N)"
claim_d2_b="$(psql_role crm_runtime "SELECT crm_runtime.claim_outbound_intent(
  'SYNTHETIC_IDENTITY_CI','test_channel','test_account_ci','ci-sender-d2'
);")"
elapsed_ms="$(elapsed_ms_since "$start_ms")"
wait_for_session "$pid_d2" "$out_d2"
assert_blocked_for "$elapsed_ms" "D2 rebind-vs-sender-claim"
claim_d2_outcome="$(json_field "$claim_d2_b" outcome)"
if [[ "$claim_d2_outcome" != "identity_not_currently_verified" && "$claim_d2_outcome" != "no_pending_intent" ]]; then
  echo "D2 claim must fail closed after rebind, got: $claim_d2_b" >&2
  exit 1
fi
assert_sql_value crm_owner "SELECT send_status || '|' || attempt_count::text
  FROM crm_runtime.outbound_outbox WHERE send_idempotency_key='ci-send-d2'" "cancelled|0"
assert_sql_value crm_owner "SELECT verification_status FROM crm_identity.customer_channel_identities
  WHERE identity_id='$identity_d2'::uuid" "superseded"
assert_sql_value crm_owner "SELECT customer_id FROM crm_identity.customer_channel_identities
  WHERE identity_id='$new_identity_d2'::uuid AND verification_status='verified'" "race-customer-d2-new"

# Retain the committed synthetic audit/history until the ephemeral Actions PostgreSQL service is destroyed.
assert_sql_value crm_owner "SELECT count(*) FROM crm_identity.identity_operations
  WHERE business_id='SYNTHETIC_IDENTITY_CI' AND operation_type='rebound'" "2"
echo "PASS: identity/ingress/provision/outbox multi-session races completed on disposable PostgreSQL 17"
