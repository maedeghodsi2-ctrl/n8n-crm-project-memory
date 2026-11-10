# Migration 004 — Identity/Ingress Concurrency Runbook

**Status:** Manual two-terminal steps below remain unexecuted by an operator; equivalent A/B/C/D1/D2 scenarios have been executed automatically and passed in GitHub Actions run `42845176747`.  
**Target:** Only the disposable `phase1_sandbox` PostgreSQL 17 database after migrations 001–004 are installed and checksummed. Never use `crm_state`.  
**Purpose:** Rehearse participant-level serialization between inbound acceptance and identity provision/verify/revoke/rebind, including two-session order races. Automated CI harness: `database/tests/004_phase1_identity_lifecycle_concurrency_ci.py`. This is a technical runbook, not a new acceptance-test ID.

## Lock protocol under test

All operations for the same scoped participant use the same transaction-scoped advisory key:

`business_id + channel + channel_account_id + platform_user_id`, seed 41.

- Inbound acceptance: verified account row → participant advisory lock → inbound delivery-idempotency advisory lock → conversation row → current identity row → new inbound insert.
- Identity operator APIs: verified account row → participant advisory lock → business/idempotency advisory lock → relevant conversation rows → relevant inbound rows → identity row.
- Worker/resolver row locks begin with conversation state; batch/inbound/identity locks follow their documented order.
- Existing duplicate inbound deliveries take the inbound-idempotency fast path and return without later requesting a conversation row lock.

The participant advisory lock closes the race where an inbound arrives in a new conversation while revoke/rebind scans currently visible conversations. The two sides now serialize before either can make the identity/queue decision.

## One-time sandbox setup

Run from two PowerShell terminals on the same host using the repository sandbox instructions. Use synthetic values only.

1. Confirm the database is exactly `phase1_sandbox` on PostgreSQL 17 and all four migration checksums match.
2. Confirm the synthetic channel account `SYNTHETIC_IDENTITY_RACE/test_channel/test_account_race` exists, is `verified`, and is enabled. If absent, create it in the sandbox as `crm_owner` with non-secret placeholder credential reference and zero debounce timings.
3. Set `statement_timeout='30s'` in both terminals. Use `SET LOCAL ROLE crm_migrator` for operator calls and `SET LOCAL ROLE crm_runtime` for ingress calls. Superuser `postgres` is only a sandbox bootstrap identity.

Provision and verify two unique synthetic participants using the API. Capture each returned `identity_id` for the paired session test:

```sql
BEGIN;
SET LOCAL ROLE crm_migrator;
SELECT crm_runtime.provision_customer_identity(
  'SYNTHETIC_IDENTITY_RACE','test_channel','test_account_race',
  'race-user-a','race-customer-a1','synthetic:race-source-a',
  'race setup','synthetic:evidence-a','synthetic:approval-a','race-provision-a'
);
-- Capture identity_id from outcome=provisioned.
SELECT crm_runtime.verify_customer_identity(
  '<IDENTITY_A>'::uuid,'race setup verify','synthetic:evidence-a-verify',
  'synthetic:approval-a-verify','race-verify-a'
);
-- Repeat with race-user-b / race-customer-b1 and idempotency keys ending in -b.
COMMIT;
```

## Scenario A — inbound wins; rebind must see the committed pending message

Use participant `race-user-a` and its current identity ID.

**Terminal A:**
```sql
BEGIN;
SET LOCAL ROLE crm_runtime;
SET LOCAL statement_timeout='30s';
SELECT crm_runtime.accept_inbound_message(
  'SYNTHETIC_IDENTITY_RACE','test_channel','test_account_race',
  'race-inbound-a-001','race-event-a-001','race-update-a-001',
  'race-message-a-001',NULL,clock_timestamp(),
  'race-conversation-a-new','race-user-a',repeat('a',64),
  '{"text":"synthetic concurrency race A"}'::jsonb,NULL
);
-- Keep the transaction open while the participant and delivery advisory locks are held.
SELECT pg_sleep(8);
COMMIT;
```

Start Terminal A, then immediately run Terminal B during its sleep:

**Terminal B:**
```sql
BEGIN;
SET LOCAL ROLE crm_migrator;
SET LOCAL statement_timeout='30s';
SELECT crm_runtime.rebind_customer_identity(
  '<IDENTITY_A>'::uuid,'race-customer-a2','race A inbound-first rebind',
  'synthetic:evidence-a-rebind','synthetic:approval-a-rebind','race-rebind-a-001'
);
COMMIT;
```

Expected: Terminal B waits for the same participant advisory lock. After A commits, rebind returns `pending_work` with at least one pending message; it must not change the current mapping. The accepted inbox event remains linked to `race-customer-a1`.

## Scenario B — rebind wins; inbound must use the new current mapping

Use participant `race-user-b` and its current identity ID.

**Terminal A:**
```sql
BEGIN;
SET LOCAL ROLE crm_migrator;
SET LOCAL statement_timeout='30s';
SELECT crm_runtime.rebind_customer_identity(
  '<IDENTITY_B>'::uuid,'race-customer-b2','race B rebind-first',
  'synthetic:evidence-b-rebind','synthetic:approval-b-rebind','race-rebind-b-001'
);
-- Keep the participant advisory lock through the transaction.
SELECT pg_sleep(8);
COMMIT;
```

Start Terminal A, then during its sleep run Terminal B:

**Terminal B:**
```sql
BEGIN;
SET LOCAL ROLE crm_runtime;
SET LOCAL statement_timeout='30s';
SELECT crm_runtime.accept_inbound_message(
  'SYNTHETIC_IDENTITY_RACE','test_channel','test_account_race',
  'race-inbound-b-001','race-event-b-001','race-update-b-001',
  'race-message-b-001',NULL,clock_timestamp(),
  'race-conversation-b-new','race-user-b',repeat('b',64),
  '{"text":"synthetic concurrency race B"}'::jsonb,NULL
);
COMMIT;
```

Expected: Terminal B waits for Terminal A. After rebind commits, acceptance returns `accepted_new` and links the message to the new current identity/customer `race-customer-b2`; it must not attach to the superseded identity or fall back to the old customer.

## Scenario C — exact concurrent provision replay

Use a fresh participant `race-user-c`.

**Terminal A:**
```sql
BEGIN;
SET LOCAL ROLE crm_migrator;
SET LOCAL statement_timeout='30s';
SELECT crm_runtime.provision_customer_identity(
  'SYNTHETIC_IDENTITY_RACE','test_channel','test_account_race',
  'race-user-c','race-customer-c1','synthetic:race-source-c',
  'race provision replay','synthetic:evidence-c','synthetic:approval-c','race-provision-c'
);
SELECT pg_sleep(8);
COMMIT;
```

While A sleeps, Terminal B issues the exact same function call with the same participant, Customer_ID, all evidence fields and the same `idempotency_key`.

Expected: exactly one candidate row and one corresponding successful audit row. One session returns `provisioned`; the other returns `duplicate_noop` with the original identity_id. A changed Customer_ID under the same key must return `idempotency_conflict`.

## Read-only assertions after each scenario

Inspect only the isolated synthetic tenant as `crm_owner` or `postgres`:

- Scenario A: the A participant still has one current verified mapping to `race-customer-a1`; the new inbound is queued/pending and references that mapping.
- Scenario B: the B participant has one current verified mapping to `race-customer-b2`; the inbound row references the new identity_id/customer_id, not the superseded identity.
- Scenario C: one candidate for `race-user-c`; exactly one successful provision audit row for the idempotency key.
- No lock wait exceeds the configured timeout; no deadlock error occurs; no second current mapping exists.

## Cleanup and reporting

Do not delete individual journal/audit rows manually to make a test pass. These scenarios intentionally commit identity-operation audit rows and, in Scenario B/D2, revoked/superseded identity history. Therefore Migration 004's guarded SQL rollback is expected to refuse this concurrency database. Retain synthetic evidence until read-only assertions are captured, then destroy only this disposable tmpfs cluster with `Stop-Phase1Sandbox.ps1`; do not bypass the rollback guard. A separate fresh sandbox run must already have verified 004→001 SQL rollback after rollback-only smoke fixtures. Report the exact migration checksum, session outputs, wait/outcome, read-only assertions, and distinguish SQL rollback verification from tmpfs container disposal. The manual PowerShell execution of this runbook remains NOT EXECUTED. The equivalent scripted PostgreSQL A/B/C/D1/D2 race cases have PASS evidence in run `42845176747`; report: `PHASE1_IDENTITY_CONCURRENCY_CI_VALIDATION_2026-11-10.md`.


## Scenario D — outbound claim vs revoke/rebind

### D0 — create two complete sender fixtures through the real intent API

Use two fresh verified participants `race-user-d1` and `race-user-d2`; do not reuse A/B participants because their earlier scenarios have pending inbox or superseded identity state.

Provision and verify both mappings as the operator role:

```sql
BEGIN;
SET LOCAL ROLE crm_migrator;
SELECT crm_runtime.provision_customer_identity(
  'SYNTHETIC_IDENTITY_RACE','test_channel','test_account_race',
  'race-user-d1','race-customer-d1','synthetic:race-source-d1',
  'outbox race setup D1','synthetic:evidence-d1','synthetic:approval-d1','race-provision-d1'
);
SELECT crm_runtime.provision_customer_identity(
  'SYNTHETIC_IDENTITY_RACE','test_channel','test_account_race',
  'race-user-d2','race-customer-d2','synthetic:race-source-d2',
  'outbox race setup D2','synthetic:evidence-d2','synthetic:approval-d2','race-provision-d2'
);
COMMIT;

-- Read identity_id values from the provision results above; crm_migrator intentionally has no direct table SELECT.
BEGIN;
SET LOCAL ROLE crm_migrator;
SELECT crm_runtime.verify_customer_identity(
  '<IDENTITY_D1>'::uuid,'verify D1','synthetic:evidence-d1-verify',
  'synthetic:approval-d1-verify','race-verify-d1'
);
SELECT crm_runtime.verify_customer_identity(
  '<IDENTITY_D2>'::uuid,'verify D2','synthetic:evidence-d2-verify',
  'synthetic:approval-d2-verify','race-verify-d2'
);
COMMIT;
```

Accept one synthetic inbound into each new conversation as the runtime role:

```sql
BEGIN;
SET LOCAL ROLE crm_runtime;
SELECT crm_runtime.accept_inbound_message(
  'SYNTHETIC_IDENTITY_RACE','test_channel','test_account_race',
  'race-inbound-d1','race-event-d1','race-update-d1','race-message-d1',NULL,
  clock_timestamp(),'race-conversation-d1','race-user-d1',repeat('d',64),
  '{"text":"synthetic D1 outbound fixture"}'::jsonb,NULL
);
SELECT crm_runtime.accept_inbound_message(
  'SYNTHETIC_IDENTITY_RACE','test_channel','test_account_race',
  'race-inbound-d2','race-event-d2','race-update-d2','race-message-d2',NULL,
  clock_timestamp(),'race-conversation-d2','race-user-d2',repeat('e',64),
  '{"text":"synthetic D2 outbound fixture"}'::jsonb,NULL
);
COMMIT;
```

Create each completed batch and Guard-approved response through the existing outbound-intent API. The SQL below runs as the sandbox owner because it creates only synthetic coordinator fixtures; `create_outbound_intent` itself performs the production-path identity checks and creates the pending outbox rows.

```sql
BEGIN;
SET LOCAL ROLE crm_owner;
DO $outbox_fixture$
DECLARE
  v_d1_inbound uuid;
  v_d2_inbound uuid;
  v_d1_batch uuid:=pg_catalog.gen_random_uuid();
  v_d2_batch uuid:=pg_catalog.gen_random_uuid();
  v_d1_result uuid:=pg_catalog.gen_random_uuid();
  v_d2_result uuid:=pg_catalog.gen_random_uuid();
  v_out jsonb;
BEGIN
  SELECT inbound_message_id INTO STRICT v_d1_inbound FROM crm_runtime.inbound_messages
  WHERE business_id='SYNTHETIC_IDENTITY_RACE' AND idempotency_key='race-inbound-d1';
  SELECT inbound_message_id INTO STRICT v_d2_inbound FROM crm_runtime.inbound_messages
  WHERE business_id='SYNTHETIC_IDENTITY_RACE' AND idempotency_key='race-inbound-d2';

  UPDATE crm_runtime.inbound_messages SET processing_status='completed'
  WHERE inbound_message_id IN (v_d1_inbound,v_d2_inbound);
  UPDATE crm_runtime.conversation_state
  SET processed_sequence=received_sequence,pending_count=0,
      first_pending_at=NULL,last_pending_at=NULL,next_attempt_at=NULL,
      updated_at=clock_timestamp()
  WHERE business_id='SYNTHETIC_IDENTITY_RACE' AND channel='test_channel'
    AND channel_account_id='test_account_race'
    AND conversation_id IN ('race-conversation-d1','race-conversation-d2');

  INSERT INTO crm_runtime.response_batches(
    response_batch_id,business_id,channel,channel_account_id,conversation_id,
    first_sequence,last_sequence,batch_status,worker_id,lease_generation,claimed_at
  ) VALUES
    (v_d1_batch,'SYNTHETIC_IDENTITY_RACE','test_channel','test_account_race',
     'race-conversation-d1',1,1,'processing','race-worker-d1',1,clock_timestamp()),
    (v_d2_batch,'SYNTHETIC_IDENTITY_RACE','test_channel','test_account_race',
     'race-conversation-d2',1,1,'processing','race-worker-d2',1,clock_timestamp());

  UPDATE crm_runtime.conversation_state
  SET active_batch_id=CASE conversation_id
        WHEN 'race-conversation-d1' THEN v_d1_batch ELSE v_d2_batch END,
      lease_owner=CASE conversation_id
        WHEN 'race-conversation-d1' THEN 'race-worker-d1' ELSE 'race-worker-d2' END,
      lease_expires_at=clock_timestamp()+interval '60 seconds',
      lease_heartbeat_at=clock_timestamp(),lease_generation=1,
      updated_at=clock_timestamp()
  WHERE business_id='SYNTHETIC_IDENTITY_RACE' AND channel='test_channel'
    AND channel_account_id='test_account_race'
    AND conversation_id IN ('race-conversation-d1','race-conversation-d2');

  INSERT INTO crm_runtime.response_results(
    response_result_id,response_batch_id,business_id,channel,channel_account_id,
    conversation_id,result_status,response_text
  ) VALUES
    (v_d1_result,v_d1_batch,'SYNTHETIC_IDENTITY_RACE','test_channel','test_account_race',
     'race-conversation-d1','guard_approved','synthetic D1 Guard-approved response'),
    (v_d2_result,v_d2_batch,'SYNTHETIC_IDENTITY_RACE','test_channel','test_account_race',
     'race-conversation-d2','guard_approved','synthetic D2 Guard-approved response');

  v_out:=crm_runtime.create_outbound_intent(v_d1_result,'race-send-d1');
  IF v_out->>'outcome'<>'created' THEN
    RAISE EXCEPTION 'D1 create_outbound_intent failed: %',v_out;
  END IF;
  v_out:=crm_runtime.create_outbound_intent(v_d2_result,'race-send-d2');
  IF v_out->>'outcome'<>'created' THEN
    RAISE EXCEPTION 'D2 create_outbound_intent failed: %',v_out;
  END IF;

  UPDATE crm_runtime.response_batches
  SET batch_status='completed',completed_at=clock_timestamp(),
      worker_id=NULL,lease_generation=NULL,claimed_at=NULL
  WHERE response_batch_id IN (v_d1_batch,v_d2_batch);
  UPDATE crm_runtime.conversation_state
  SET active_batch_id=NULL,lease_owner=NULL,lease_expires_at=NULL,
      lease_heartbeat_at=NULL,processed_sequence=received_sequence,
      updated_at=clock_timestamp()
  WHERE business_id='SYNTHETIC_IDENTITY_RACE' AND channel='test_channel'
    AND channel_account_id='test_account_race'
    AND conversation_id IN ('race-conversation-d1','race-conversation-d2');
END;
$outbox_fixture$;
COMMIT;
```

Read-only preflight as `crm_owner`: exactly two pending outbox rows, both linked to completed Guard-approved batches and a completed inbound row whose identity is still verified. Capture the two identity IDs for D1/D2.

```sql
SELECT oo.conversation_id,oo.send_status,oo.attempt_count,
       rb.batch_status,rr.result_status,im.processing_status,
       ci.verification_status,ci.customer_id
FROM crm_runtime.outbound_outbox oo
JOIN crm_runtime.response_results rr ON rr.response_result_id=oo.response_result_id
JOIN crm_runtime.response_batches rb ON rb.response_batch_id=rr.response_batch_id
JOIN crm_runtime.inbound_messages im
  ON im.business_id=oo.business_id AND im.channel=oo.channel
 AND im.channel_account_id=oo.channel_account_id
 AND im.conversation_id=oo.conversation_id
 AND im.received_sequence BETWEEN rb.first_sequence AND rb.last_sequence
JOIN crm_identity.customer_channel_identities ci
  ON ci.identity_id=im.identity_id AND ci.business_id=im.business_id
 AND ci.channel=im.channel AND ci.channel_account_id=im.channel_account_id
 AND ci.platform_user_id=im.platform_user_id AND ci.customer_id=im.customer_id
WHERE oo.business_id='SYNTHETIC_IDENTITY_RACE'
  AND oo.channel='test_channel' AND oo.channel_account_id='test_account_race'
ORDER BY oo.conversation_id;
```

Expected preflight: two rows, `race-conversation-d1` and `race-conversation-d2`; both `pending`, attempt_count 0, batch `completed`, result `guard_approved`, inbound `completed`, and identity `verified`.

### D1 — claim wins

Terminal A:

```sql
BEGIN;
SET LOCAL ROLE crm_runtime;
SET LOCAL statement_timeout='30s';
SELECT crm_runtime.claim_outbound_intent(
  'SYNTHETIC_IDENTITY_RACE','test_channel','test_account_race','race-sender-d1'
);
-- Require outcome=attempting, then keep the identity SHARE lock alive.
SELECT pg_sleep(8);
COMMIT;
```

While A sleeps, Terminal B calls `rebind_customer_identity('<IDENTITY_D1>'::uuid,...)` as `crm_migrator`.

Expected: the sender holds identity SHARE before changing outbox to `attempting`. The operator waits; after A commits it sees `ambiguous_outbound_intents=1` and returns `pending_work`. The D1 identity remains verified and the outbox remains `attempting`.

### D2 — operator wins

Use the separate D2 fixture, which must still have a `pending` intent.

Terminal A:

```sql
BEGIN;
SET LOCAL ROLE crm_migrator;
SET LOCAL statement_timeout='30s';
SELECT crm_runtime.rebind_customer_identity(
  '<IDENTITY_D2>'::uuid,'race-customer-d2-rebound','race D2 operator-first rebind',
  'synthetic:evidence-d2-rebind','synthetic:approval-d2-rebind','race-rebind-d2'
);
-- Require outcome=rebound and cancelled_outbound_intents=1.
SELECT pg_sleep(8);
COMMIT;
```

While A sleeps, Terminal B calls `claim_outbound_intent` for the same account as `crm_runtime`.

Expected: operator's identity FOR UPDATE wins, the D2 pending intent is cancelled, and the new mapping commits. The waiting claim rechecks identity after the lock is released and returns `identity_not_currently_verified` or `no_pending_intent`; it must never return `attempting`. Read-only assertions confirm the old identity is `superseded`, the replacement identity is `verified`, the D2 outbox row is `cancelled`, and attempt_count remains zero.

After D1 and D2, run the same joined read-only query again. D1 must show `attempting` with attempt_count 1 and the original identity still `verified`; D2 must show `cancelled` with attempt_count 0 and the original identity `superseded`. Confirm exactly one replacement verified identity exists for `race-user-d2`.

This scenario is NOT EXECUTED. The rollback-only smoke fixture separately covers attempting/unknown holds and pending cancellation.
