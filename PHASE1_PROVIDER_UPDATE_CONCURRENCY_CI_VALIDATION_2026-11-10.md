# Phase 1 — Provider Update Ordering Two-Session CI Validation (Migration 003)

**Result: PASS — PostgreSQL 17.11, isolated GitHub Actions service**  
**Workflow run:** 42846452845 (run number 18)  
**Commit:** `a4419922c13b4619574f8e6df1835cebcc5b4d1e`  
**Concurrency job:** `postgres-17-identity-concurrency` / job ID `129935093746`  
**Run URL:** https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/actions/runs/42846452845

## Environment and safety boundary

- PostgreSQL image: `postgres:17.11`.
- Database: `phase1_sandbox`.
- Synthetic account: `SYNTHETIC_PROVIDER_CI / bale / bale-provider-ci-001`.
- Channel account was created inside the ephemeral job database; cursor baseline was initialized at -1 through the migrator API.
- The workflow also re-applied migrations 001–004 and ran smoke fixtures 002/003/004 before both two-session harnesses.
- The provider test committed synthetic journal, conflict and operator-audit rows by design. It did not attempt a destructive row-by-row cleanup; the whole ephemeral PostgreSQL service was destroyed when the job ended.
- No live `crm_state`, real provider account/payload, n8n workflow, sheet, Qdrant collection, or production credential was used or changed.

## Executed provider-ordering scenarios

| Scenario | Concurrent activity | Required outcome | Result |
|---|---|---|---|
| A — duplicate delivery | Two sessions submit the same provider Update_ID 0 with identical payload hash, JSON, metadata and timestamp | First returns `accepted_new`; second waits for cursor lock then returns `duplicate_noop`; exactly one journal row exists | PASS |
| B — competing claims | Two workers claim the same account cursor at the same time | First receives one frozen batch and lease; second waits then returns `busy`; it cannot receive a second batch/lease | PASS |
| C — payload conflict | A changed payload is submitted for Update_ID 0 while its batch is claimed | Conflict returns `review_required`; cursor enters `review_hold`; batch is `retry_scheduled`; old worker finalization returns `stale_lease` | PASS |
| D — audited resolution/reclaim | Operator accepts the original immutable payload for Update_ID 0; new worker claims again | Resolution returns `resolved`; same batch UUID is reclaimed with a strictly newer lease generation; update finalizes `ignored`; batch completes; watermark advances to 0 | PASS |
| E — account-wide numeric ordering | Update_ID 2 is journaled before Update_ID 1; they belong to different chats | One batch is frozen as 1..2; reader returns `{1,2}`; both finalize `ignored`; batch completes; contiguous watermark becomes 2 | PASS |

## Observed PostgreSQL lock waits

The job log explicitly recorded:
- Scenario A: `phase1-provider-a-replay waited on Lock|transactionid`.
- Scenario B: `phase1-provider-b-worker-b waited on Lock|transactionid`.

These waits occurred at the account-level cursor serialization boundary; after the first transaction committed, the second session re-evaluated current state and returned the required duplicate/busy outcome.

## Final assertions

- Scenario A: one provider journal row exists for Update_ID 0.
- Scenario B: one active batch/lease exists; second worker result is `busy`.
- Scenario C: conflict evidence holds the cursor; old generation is rejected as `stale_lease`.
- Scenario D: same batch UUID is retained, lease generation is higher, terminal state advances to update 0.
- Scenario E: read order is exactly `[1,2]`; final cursor is `2|ready|` with no active batch; exactly three journal rows exist for updates 0, 1 and 2.
- Terminal harness output: `PASS: Migration 003 provider-ordering two-session scenarios A/B/C/D/E.`
- Final job output: `PASS: concurrency tests completed on the disposable PostgreSQL 17 service`.

## Combined CI result

In the same run, Migration 004 identity/ingress/outbox scenarios A/B/C/D1/D2 also passed:
- inbound-first vs rebind
- rebind-first vs inbound
- concurrent exact provision replay / changed-request conflict
- outbox claim-first vs rebind
- rebind-first vs outbox claim

The other job in this workflow completed the sequential checksum/apply/smoke/reverse-rollback rehearsal. Both workflow jobs ended with conclusion `success`.

## What this establishes

- Provider update ingress serializes duplicate/replayed Update_ID submissions at the account cursor.
- Two workers cannot claim separate leases for one active account stream.
- A conflicting immutable payload fences the prior worker and holds the cursor for operator review.
- An explicitly adjudicated conflict can resume the same frozen batch/range under a newer lease generation.
- Cursor progress is account-wide and numeric across different chats; the stream drains 1 then 2 even when 2 arrived first.

## Remaining limitations

1. The two-session harness uses a disposable PostgreSQL service and synthetic values only; it does not exercise real provider retry delivery or actual Bale HTTP/webhook behavior.
2. The manual two-terminal PowerShell runbook remains unexecuted on the owner's Windows Docker environment.
3. Provider account ID/Business_ID trust mapping, real payload envelope and n8n response-code behavior remain separate integration gates.
4. Retention Migration 005 remains design-only pending owner-approved durations, legal hold, conflict disposition and identifier-erasure policy.
5. No registered acceptance-test IDs or statuses were changed. The fixed register remains 45 scenarios (32 PASS_CANDIDATE, 11 BLOCKED, 2 NOT RUN).

**Decision:** Migration 003 provider update ordering and Migration 004 identity/ingress/outbox now both have PASS evidence for PostgreSQL 17.11 sequential validation and their automated two-session concurrency rehearsals. Neither has been deployed to the live database.
