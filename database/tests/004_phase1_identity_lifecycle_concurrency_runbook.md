# Migration 004 — Identity/Ingress Concurrency Runbook

**Status:** Draft. NOT EXECUTED.  
**Target:** Only the disposable `phase1_sandbox` PostgreSQL 17 database after migrations 001–004 are installed and checksummed. Never use `crm_state`.  
**Purpose:** Rehearse participant-level serialization between inbound acceptance and identity provision/verify/revoke/rebind, including two-session order races. This is a technical runbook, not a new acceptance-test ID.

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

Do not delete individual journal/audit rows manually to make a test pass. Retain synthetic evidence until the read-only assertions are captured, then use the approved sandbox rollback/recreate procedure. Report the exact migration checksum, session outputs, wait/outcome, and read-only assertions. The runbook remains NOT EXECUTED until those results are captured.


## Scenario D — outbound claim vs revoke/rebind

Use a verified identity with a completed Guard-approved batch and a linked `pending` outbox intent.

**D1 — claim wins:** Terminal A begins a transaction as `crm_runtime`, calls `claim_outbound_intent('SYNTHETIC_IDENTITY_RACE','test_channel','test_account_race','race-sender-a')`, sleeps for eight seconds, then commits. During the sleep, Terminal B calls `revoke_customer_identity` or `rebind_customer_identity` for the same participant as `crm_migrator`.

Expected: the claim holds identity SHARE before updating outbox. The operator waits, then sees `attempting` and returns `pending_work` with `ambiguous_outbound_intents=1`; the identity mapping is unchanged.

**D2 — operator wins:** Reset the synthetic fixture to a fresh participant and one pending outbox intent. Terminal A begins an operator rebind, sleeps eight seconds before commit; Terminal B concurrently calls `claim_outbound_intent`.

Expected: rebind cancels the pending intent and commits the new mapping. The waiting claim cannot verify the historical identity and must not return an `attempting` intent. Read-only assertions confirm outbox `cancelled` and no send attempt.

This scenario is NOT EXECUTED. The rollback-only smoke fixture separately covers attempting/unknown holds and pending cancellation.
