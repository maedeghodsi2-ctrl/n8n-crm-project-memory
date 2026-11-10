# Phase 1 PostgreSQL — fifth-pass provider dead-letter operator API review

Date: 2026-11-09  
Status: **GitHub SQL/design and static review only. No PostgreSQL runtime execution.**

## Scope

This pass closes the previously documented dead-letter recovery gap in Migration 003. It adds one privileged operator API, corresponding rollback, a synthetic rollback-only test path, and updated API/sandbox handoff documentation.

No PostgreSQL container was started. No SQL was parsed by a PostgreSQL server, applied, invoked or rolled back. No database, n8n workflow, credential, Bale webhook, Google Sheet, Qdrant record or real message was changed.

## New operator API

`crm_runtime.release_provider_update_dead_letter(text,text,text,uuid,text,text)` is a SECURITY DEFINER function with fixed search path and exact EXECUTE grant to `crm_migrator` only.

It requires:
- a verified and enabled provider account;
- the account cursor in `review_hold` and still pointing to the exact batch;
- no remaining cursor worker lease;
- the exact batch in `dead_letter` with no worker lease;
- complete journal coverage for the frozen range;
- no `review_required` journal rows.

If unresolved review exists, it returns `review_required` without releasing anything. The operator must explicitly resolve the event first through `resolve_provider_update_hold`. That per-event adjudication does not itself release the dead-lettered batch.

After reason and approval reference, the release function:
- requeues the exact same batch ID and numeric range;
- resets attempt and lease-reclaim counters for a fresh bounded retry window;
- increments the cursor fencing generation;
- records previous error/counters and approval reference in `provider_update_operations` under `dead_letter_released`;
- leaves original provider journal payloads unchanged and does not advance/skip the cursor.

Lock order is account row → provider cursor → provider batch, consistent with the ingress/worker lock order.

## Test extension

The provider smoke fixture now tests:
1. a synthetic one-attempt batch reaching `dead_letter`;
2. changed-payload replay under the same update ID while dead-lettered;
3. release refusal while the conflict remains unresolved, with held batch/cursor unchanged;
4. audited operator acceptance of the immutable original payload;
5. explicit dead-letter release with approval reference;
6. zeroed attempt/reclaim counters and cleared lease fields;
7. same batch ID/range reclaimed under a strictly newer lease generation;
8. finalization and completion through update 107.

Static source count: **67 `RAISE EXCEPTION` assertions**. This is not a pass count; the fixture has not been executed.

## Current package counts

- Schema 001: 17 tables and 17 rollback drops.
- Functions 002+003: 26 functions total (16 CRM runtime + 10 provider ordering); all have matching rollback signatures and exact grants.
- Migration 003: 5 provider tables / 5 reverse-order table drops; 10 provider functions / 10 exact rollback signatures / 10 grants (7 runtime, 3 migrator-only).
- All 10 provider functions use SECURITY DEFINER with fixed `pg_catalog, crm_control, crm_runtime` search path.

Current normalized Migration 003 SHA-256 (replace the ledger checksum with 64 zeroes before hashing the full UTF-8 file):

`2f1274866f61b02a90362bf83fe3a21d9300f832b130887e76b9208f0c8b0295`

## Prepared PostgreSQL 17 sandbox

The disposable PostgreSQL 17.11 sandbox package is in `database/sandbox/`. It uses a separate Compose project/database, loopback-only port 55432, tmpfs data, read-only mounts for migration/test source, sandbox-only NOLOGIN roles, file checksum preflight, apply/smoke/partial-rollback/stop scripts, and a finite two-session concurrency runbook.

No Docker container, PowerShell script, PostgreSQL parser, migration, smoke fixture, concurrency test or rollback has been executed from this authoring session.

## Remaining release gates

- Verify PostgreSQL 17 parser/apply, synthetic runtime and rollback behavior in the isolated sandbox.
- Implement retention/purge policy with owner-approved durations.
- Establish operator processes for identity-map lifecycle and historical inbound rebind/requeue.
- Verify Bale bot identity, trusted ingress routing, webhook authentication/retry behavior and response mapping before changing the webhook.
- Implement n8n commit-before-ack ingress and a separate provider-order worker.
- Keep `crm_state` and `bale_crm 2` unchanged; the latter stays inactive/unpublished.

No existing acceptance-test ID or status was changed.


## Return-value naming correction

The dead-letter release JSON result now calls the returned generation `cursor_fence_generation`, accurately describing the cursor generation immediately after release. The next worker claim increments that value again to create the actual lease generation. The migration checksum was refreshed and reverified.
