# Migration 003 — bounded two-session concurrency rehearsal

Date: 2026-11-09  
Status: **Runbook only. Not executed. Use only inside the disposable `phase1_sandbox` PostgreSQL 17.11 container.**

## Preconditions

1. Apply migrations 001 → 002 → 003 using `database/sandbox/Apply-Phase1Migrations.ps1`.
2. Run both rollback-only SQL smoke fixtures using `database/sandbox/Run-Phase1SmokeTests.ps1`; require success before this runbook.
3. Use two separate PowerShell terminals connected to the same sandbox database. The database name must be `phase1_sandbox`, PostgreSQL major version 17, host port 55432. Never point these commands at `crm_state`.
4. Use only the synthetic business/account values below. Do not paste real customer or provider payloads.

Open two PowerShell terminals at the local repository root. In each one, open an interactive psql session inside the isolated container:
```powershell
docker compose -p phase1-pg17-sandbox -f .\database\sandbox\compose.yaml exec db psql -X -U postgres -d phase1_sandbox
```
The command connects over the container's local Unix socket; host password entry is not needed. This also avoids requiring a separately installed Windows `psql` client.

## 1. Create one synthetic provider account and cursor

Run once in either terminal:

```sql
BEGIN;
SET LOCAL ROLE crm_owner;

INSERT INTO crm_control.channel_accounts (
    business_id, channel, channel_account_id, provider_account_id,
    credential_reference, enabled, verification_status, verified_at,
    debounce_quiet_ms, debounce_max_wait_ms,
    max_processing_attempts, max_lease_reclaims
) VALUES (
    'PHASE1_CONCURRENCY', 'bale', 'bale-concurrency-001',
    'synthetic-provider-concurrency-001', 'synthetic:no-secret',
    true, 'verified', clock_timestamp(), 0, 0, 3, 3
);

COMMIT;

SET ROLE crm_migrator;
SELECT crm_runtime.initialize_provider_update_cursor(
    'PHASE1_CONCURRENCY', 'bale', 'bale-concurrency-001',
    -1, 'approved-local-sandbox-baseline'
);
RESET ROLE;
```

The baseline -1 makes update ID 0 the first expected event. The synthetic payload hash values below are fixed test strings; they test equality/conflict handling and are not production hashes.

## 2. Race two deliveries of the same Update ID

**Terminal A** — start this first. The transaction deliberately holds the cursor lock for eight seconds after the first insert:

```sql
SET ROLE crm_runtime;
BEGIN;
SELECT crm_runtime.record_provider_update(
    'PHASE1_CONCURRENCY', 'bale', 'bale-concurrency-001',
    '0', 'group_message', repeat('a',64),
    '{"message":{"chat":{"id":"group-zero","type":"group"},"text":"synthetic"}}'::jsonb,
    'group-zero', NULL, 'msg-zero', NULL
);
SELECT pg_sleep(8);
COMMIT;
RESET ROLE;
```

**Terminal B** — execute while Terminal A is sleeping:

```sql
SET ROLE crm_runtime;
SELECT crm_runtime.record_provider_update(
    'PHASE1_CONCURRENCY', 'bale', 'bale-concurrency-001',
    '0', 'group_message', repeat('a',64),
    '{"message":{"chat":{"id":"group-zero","type":"group"},"text":"synthetic"}}'::jsonb,
    'group-zero', NULL, 'msg-zero', NULL
);
RESET ROLE;
```

Expected: Terminal A returns `accepted_new`; Terminal B waits for A's commit and then returns `duplicate_noop`. There must be exactly one journal row for update 0.

## 3. Race two worker claims

**Terminal A**:

```sql
SET ROLE crm_runtime;
BEGIN;
SELECT crm_runtime.claim_provider_update_batch(
    'PHASE1_CONCURRENCY', 'bale', 'bale-concurrency-001',
    'worker-A', 120, 10, 1
);
SELECT pg_sleep(8);
COMMIT;
RESET ROLE;
```

Record the returned `provider_update_batch_id` and `lease_generation`.

**Terminal B**, while A is sleeping:

```sql
SET ROLE crm_runtime;
SELECT crm_runtime.claim_provider_update_batch(
    'PHASE1_CONCURRENCY', 'bale', 'bale-concurrency-001',
    'worker-B', 120, 10, 1
);
RESET ROLE;
```

Expected: after A commits, B returns `busy`. It must not receive a second batch or a second lease.

## 4. Prove that a payload conflict fences the old worker

In either terminal, submit a changed payload under the already claimed update ID:

```sql
SET ROLE crm_runtime;
SELECT crm_runtime.record_provider_update(
    'PHASE1_CONCURRENCY', 'bale', 'bale-concurrency-001',
    '0', 'group_message', repeat('b',64),
    '{"message":{"chat":{"id":"group-zero","type":"group"},"text":"changed-synthetic"}}'::jsonb,
    'group-zero', NULL, 'msg-zero', NULL
);
RESET ROLE;
```

Expected: `review_required`, one conflict evidence row, cursor `review_hold`, old batch moved to retry scheduling, and the old lease generation fenced.

Back in Terminal A, call finalize using the exact batch ID and generation captured in Step 3:

```sql
SET ROLE crm_runtime;
SELECT crm_runtime.finalize_provider_update(
    'PHASE1_CONCURRENCY', 'bale', 'bale-concurrency-001',
    '<BATCH_UUID_FROM_TERMINAL_A>', 0, 'worker-A', <OLD_GENERATION>,
    'ignored', NULL, 'stale-worker-probe'
);
RESET ROLE;
```

Replace only the two placeholders with the values returned by the sandbox. Expected: `stale_lease`.

## 5. Audited resolution and same-batch reclaim

In Terminal B:

```sql
SET ROLE crm_migrator;
SELECT crm_runtime.resolve_provider_update_hold(
    'PHASE1_CONCURRENCY', 'bale', 'bale-concurrency-001',
    'accept_original_conflict', 0, NULL,
    'Accept original immutable synthetic payload for concurrency rehearsal',
    'sandbox-approval-conflict-001'
);
RESET ROLE;
```

Expected: `resolved`.

Then claim as a new worker:

```sql
SET ROLE crm_runtime;
SELECT crm_runtime.claim_provider_update_batch(
    'PHASE1_CONCURRENCY', 'bale', 'bale-concurrency-001',
    'worker-C', 120, 10, 1
);
RESET ROLE;
```

Expected: `reclaimed`, with the **same** batch UUID and the same frozen range 0..0, but a strictly newer lease generation. Record the new generation.

Complete the known-ignored group event and batch:

```sql
SET ROLE crm_runtime;
SELECT crm_runtime.finalize_provider_update(
    'PHASE1_CONCURRENCY', 'bale', 'bale-concurrency-001',
    '<SAME_BATCH_UUID>', 0, 'worker-C', <NEW_GENERATION>,
    'ignored', NULL, 'known_group_event_out_of_scope'
);
SELECT crm_runtime.complete_provider_update_batch(
    'PHASE1_CONCURRENCY', 'bale', 'bale-concurrency-001',
    '<SAME_BATCH_UUID>', 'worker-C', <NEW_GENERATION>
);
RESET ROLE;
```

Expected: finalize `ignored`, complete `completed`, cursor contiguous watermark 0.

## 6. Prove account-level ordering across two different chats

In either terminal, record update 2 first, then update 1. They deliberately belong to different chat IDs:

```sql
SET ROLE crm_runtime;
SELECT crm_runtime.record_provider_update(
    'PHASE1_CONCURRENCY', 'bale', 'bale-concurrency-001',
    '2', 'group_message', repeat('2',64),
    '{"message":{"chat":{"id":"chat-B","type":"group"},"text":"synthetic-B"}}'::jsonb,
    'chat-B', NULL, 'msg-2', NULL
);
SELECT crm_runtime.record_provider_update(
    'PHASE1_CONCURRENCY', 'bale', 'bale-concurrency-001',
    '1', 'group_message', repeat('1',64),
    '{"message":{"chat":{"id":"chat-A","type":"group"},"text":"synthetic-A"}}'::jsonb,
    'chat-A', NULL, 'msg-1', NULL
);
SELECT crm_runtime.claim_provider_update_batch(
    'PHASE1_CONCURRENCY', 'bale', 'bale-concurrency-001',
    'worker-D', 120, 10, 1
);
RESET ROLE;
```

Expected batch range: 1..2, not 2..2. Record the returned batch UUID and generation.

Read order:

```sql
SET ROLE crm_runtime;
SELECT array_agg(provider_update_id_text ORDER BY provider_update_id_numeric)
FROM crm_runtime.read_claimed_provider_updates(
    'PHASE1_CONCURRENCY', 'bale', 'bale-concurrency-001',
    '<BATCH_UUID>', 'worker-D', <GENERATION>
);
RESET ROLE;
```

Expected array: `{1,2}`.

Finalize both as known ignored events in numeric order and complete the batch:

```sql
SET ROLE crm_runtime;
SELECT crm_runtime.finalize_provider_update(
    'PHASE1_CONCURRENCY', 'bale', 'bale-concurrency-001',
    '<BATCH_UUID>', 1, 'worker-D', <GENERATION>,
    'ignored', NULL, 'known_group_event_out_of_scope'
);
SELECT crm_runtime.finalize_provider_update(
    'PHASE1_CONCURRENCY', 'bale', 'bale-concurrency-001',
    '<BATCH_UUID>', 2, 'worker-D', <GENERATION>,
    'ignored', NULL, 'known_group_event_out_of_scope'
);
SELECT crm_runtime.complete_provider_update_batch(
    'PHASE1_CONCURRENCY', 'bale', 'bale-concurrency-001',
    '<BATCH_UUID>', 'worker-D', <GENERATION>
);
RESET ROLE;
```

Expected: both finalize calls return `ignored`; completion returns `completed`; cursor watermark becomes 2.

## 7. Verify and clean the synthetic fixture

Verify expected final state before cleanup:

```sql
SELECT last_contiguous_update_id, cursor_status, active_batch_id
FROM crm_runtime.provider_update_cursors
WHERE business_id = 'PHASE1_CONCURRENCY'
  AND channel = 'bale'
  AND channel_account_id = 'bale-concurrency-001';

SELECT provider_update_id_text, handling_status
FROM crm_runtime.provider_update_journal
WHERE business_id = 'PHASE1_CONCURRENCY'
ORDER BY provider_update_id_numeric;
```

Expected cursor: watermark 2, status `ready`, no active batch. Updates 0, 1 and 2 must be `ignored`.

Clean only this synthetic account, in one transaction:

```sql
BEGIN;
SET LOCAL ROLE crm_owner;
SET CONSTRAINTS ALL DEFERRED;

DELETE FROM crm_runtime.provider_update_conflicts
WHERE provider_update_journal_id IN (
    SELECT provider_update_journal_id
    FROM crm_runtime.provider_update_journal
    WHERE business_id = 'PHASE1_CONCURRENCY'
      AND channel = 'bale'
      AND channel_account_id = 'bale-concurrency-001'
);
DELETE FROM crm_runtime.provider_update_journal
WHERE business_id = 'PHASE1_CONCURRENCY'
  AND channel = 'bale'
  AND channel_account_id = 'bale-concurrency-001';
DELETE FROM crm_runtime.provider_update_batches
WHERE business_id = 'PHASE1_CONCURRENCY'
  AND channel = 'bale'
  AND channel_account_id = 'bale-concurrency-001';
DELETE FROM crm_runtime.provider_update_cursors
WHERE business_id = 'PHASE1_CONCURRENCY'
  AND channel = 'bale'
  AND channel_account_id = 'bale-concurrency-001';
DELETE FROM crm_runtime.provider_update_operations
WHERE business_id = 'PHASE1_CONCURRENCY'
  AND channel = 'bale'
  AND channel_account_id = 'bale-concurrency-001';
DELETE FROM crm_control.channel_accounts
WHERE business_id = 'PHASE1_CONCURRENCY'
  AND channel = 'bale'
  AND channel_account_id = 'bale-concurrency-001';

COMMIT;
```

Verify that all synthetic rows are gone:

```sql
SELECT count(*) FROM crm_control.channel_accounts
WHERE business_id = 'PHASE1_CONCURRENCY';
```

Expected: 0.

## Bounded stop condition

This runbook is complete after the duplicate race, worker-claim race, stale-worker fence, same-batch reclaim and interleaved-chat ordering checks all produce the expected outcomes and the synthetic cleanup query returns 0. Do not loop or increase load indefinitely. Capture the SQL outputs and any SQLSTATE/error text in the rehearsal record. The runbook does not test Bale's real delivery retries or n8n HTTP response behavior; those remain a separate integration gate.
