# Phase 1 — Bale Polling Acknowledgement Cursor and Lease Design

**Date:** 2026-11-10  
**Status:** Architecture/API proposal only. No SQL migration, n8n poller workflow, account credential, or provider call has been created/performed.  
**Depends on:** Migration 003 provider-update journal; the receive-mode evidence in `PHASE1_BALE_PROVIDER_RECEIVE_MODE_DECISION_2026-11-10.md`.

## 1. Problem being solved

Bale documents that `getUpdates(offset)` confirms an update when a later request uses an offset greater than that update's `update_id`. Therefore the CRM must only move the provider's next offset past Update IDs whose canonical payloads (or durable conflict evidence) are already committed to the provider journal.

Migration 003 already has two related but different values:

- `max_seen_update_id`: the largest ID durably observed in `provider_update_journal`; it can jump over a missing ID.
- `last_contiguous_update_id`: the ordered-processing watermark advanced by `complete_provider_update_batch` only after every update in the frozen batch is terminally dispatched/ignored.

Neither field alone is the poller's acknowledgement watermark. Reusing `last_contiguous_update_id` would make transport acknowledgement wait for all downstream CRM processing and could repeatedly return already-journaled pages while the LLM/CRM worker is still processing them. Reusing `max_seen_update_id` could acknowledge past a missing ID. Both are unsafe.

## 2. Proposed separate account-scoped poll cursor

Create a distinct `crm_runtime.provider_poll_cursors` relation in a new additive migration (ordinal intentionally not assigned yet).

Primary key: `(business_id, channel, channel_account_id)`, with a foreign key to the verified channel account.

Proposed fields:

| Field | Purpose |
|---|---|
| `baseline_update_id numeric(20,0)` | Owner-approved last ID already consumed before this polling epoch; `-1` means a genuinely new stream before update ID 0. No implicit first-event baseline. |
| `last_durably_received_update_id numeric(20,0)` | Highest contiguous Update ID whose canonical journal row or durable conflict evidence is committed. This is the only value used to compute next provider offset. |
| `poll_status` | `ready`, `gap_observed`, `disabled`; separate from Migration 003 processing cursor status. `gap_observed` does not block retrying the unchanged next offset. |
| `lease_owner`, `lease_expires_at`, `lease_heartbeat_at` | One active polling execution per provider account. |
| `lease_generation bigint` | Monotonic poller fencing generation; stale pollers cannot advance the offset. |
| `row_version`, timestamps, `last_poll_at`, `last_page_at`, `last_error_code` | Safe operational diagnostics, without raw payload or token. |

Check constraints should enforce:
- `last_durably_received_update_id >= baseline_update_id`;
- lease owner/expiry/heartbeat are all null or all present;
- generation is non-negative;
- account is currently verified/enabled at initialization and each lease claim.

`next_offset = last_durably_received_update_id + 1`. It may be returned from the claim API; it need not be independently writable by n8n.

## 3. Proposed API boundaries

These are API names and responsibilities, not frozen signatures or SQL.

1. **`initialize_provider_poll_cursor(scope, baseline_update_id, approval_reference)` — migrator-only.** Creates the poll cursor once. It must reconcile the chosen baseline with the existing provider journal/cursor and require an explicit approval reference. It never chooses the first observed event as baseline.
2. **`claim_provider_poll_lease(scope, worker_id, lease_seconds)` — runtime.** Locks the poll cursor, returns `busy` if another live poller owns it, otherwise increments generation and returns the fenced lease plus `next_offset`.
3. **`heartbeat_provider_poll_lease(scope, worker_id, generation, lease_seconds)` — runtime.** Extends only the matching current generation.
4. **`release_provider_poll_lease(scope, worker_id, generation)` — runtime.** Releases only the matching lease; stale releases are no-ops.
5. **`advance_provider_poll_cursor(scope, worker_id, lease_generation)` — runtime, separate transaction.** Call only after `record_provider_update` has returned `accepted_new`, `duplicate_noop`, or durable-conflict `review_required`. It validates the current poll lease/generation, then advances only across a contiguous prefix already present in the committed Migration 003 journal. It never updates or locks Migration 003 processing cursors/batches and never changes Migration 003 source.
6. **`resolve_provider_poll_gap(scope, from_update_id, to_update_id, reason, approval_reference)` — migrator-only.** Pair the receive-offset decision with an already-committed Migration 003 `gap_advanced` operation for the exact same range and approval reference. Require no active poll lease. The poll API records its own append-only operation and advances the receive watermark only after the processing-gap decision is evidenced.

The poller lease is deliberately independent from Migration 003's provider-processing batch lease. Ingress capture and CRM dispatch are separate responsibilities and may run concurrently.

## 4. Ingestion and offset algorithm

For each account, run only one poller lease holder.

1. Claim `claim_provider_poll_lease`; if `busy`, exit without a provider request. If `disabled`, stop and alert. If `gap_observed`, keep polling the unchanged `next_offset`; never acknowledge beyond the gap.
2. Call Bale `getUpdates` with `offset = last_durably_received_update_id + 1`, `limit <= 100`, and a bounded long-poll timeout shorter than the DB lease with a safety margin.
3. Normalize every returned Update; preserve exact `update_id` text, event type, canonical payload/hash and any supported routing metadata. Sort by numeric `update_id` for journal insertion. Do not drop unsupported update types.
4. Call the **unchanged** `record_provider_update` function once for every item. Each call is its own durable transaction and must return one of:
   - `accepted_new`;
   - `duplicate_noop`;
   - `review_required` after inserting durable conflict evidence.
   A malformed envelope, SQL error, connection error or uncertain commit stops processing the remaining page; do not advance the offset.
5. Only after the record call has returned, call `advance_provider_poll_cursor` in a **separate transaction** using the current worker ID and lease generation. It verifies the live generation and scans the committed journal from `last_durably_received_update_id + 1`. It advances only through the contiguous prefix. It does not lock/update the Migration 003 processing cursor or batch.
6. Keep the singleton poll lease while continuing the bounded polling loop; heartbeat it before/through long-poll waits. Stop issuing new provider requests if heartbeat/lease verification fails. An already in-flight HTTP response may still be journaled idempotently, but a stale generation cannot advance the poll offset.
7. The independent Migration 003 worker claims and processes the journal in numeric provider order, then calls `accept_inbound_message`, `finalize_provider_update` and `complete_provider_update_batch`. Poll acknowledgement may progress while CRM processing remains pending or held.
8. If the poller crashes after some records commit but before offset advancement, the next lease holder requests from the old offset. Already-recorded IDs return `duplicate_noop`; unrecorded IDs are retried; then the current holder calls `advance_provider_poll_cursor`. This also recovers an ambiguous database commit: never infer success from a dropped response.
9. If a gap is observed, the receive watermark remains before it. A repeated page may journal later IDs, but the poller continues bounded long-poll/backoff calls with the same `next_offset`; it does not stop merely because `gap_observed` is set. If the missing ID later arrives, `advance_provider_poll_cursor` detects the contiguous prefix and clears `gap_observed`. Migration 003's existing `claim_provider_update_batch` also clears processing `gap_hold` automatically once its expected journal row appears. If the gap persists beyond an owner-approved recovery window, resolve it through Migration 003's audited `advance_gap`, then call the poll-specific gap resolver for the **same from/to range and approval reference**. Never use a negative offset.

### Why partial-page failure is safe

Example: the provider returns IDs 100, 101, 102. Rows 100 and 101 commit; the call for 102 fails. The separate advance call can move the receive cursor only to 101. The next poll uses offset 102; the provider confirms 100–101 and returns 102 onward. If 102 actually committed but its response was lost, replay returns `duplicate_noop`, after which the current poller advances. No in-memory n8n offset or assumed commit is trusted.

### Why out-of-order/gap is fail-closed

Example: baseline is 100 and the provider returns IDs 101 and 103 with no 102. Both returned rows may be journaled, but the receive cursor stops at 101. The poller keeps requesting offset 102 using bounded long polling/backoff; it does not confirm 103. If 102 arrives later, the journal becomes contiguous through 103 and the receive cursor advances automatically. If 102 never arrives, the poller remains before the gap until an explicitly approved paired gap resolution. This protects against silently discarding a missing customer message.

### Conflict behavior

A changed payload under an existing Update ID is stored in `provider_update_conflicts` and moves the Migration 003 processing cursor into `review_hold`. Because the conflicting bytes/metadata are now durably committed when `record_provider_update` returns `review_required`, the separate poll cursor may advance across that ID; processing remains held. This avoids a permanent repeated transport delivery while preserving the original row and conflict evidence. Unknown event shapes are likewise journaled before the receive watermark crosses them; the ordered worker decides `ignored` vs `review_required` under the versioned adapter policy.



### Gap observation versus poller stop

A journal gap is not itself a reason to disable the poller. The poll cursor uses `gap_observed`, not a lease-blocking `gap_hold`: the worker may keep calling Bale with the same positive `next_offset` and bounded long-poll timeout/backoff. Later IDs can be journaled idempotently while the offset remains before the missing ID. When the missing ID finally arrives, `advance_provider_poll_cursor` sees the contiguous prefix and returns the poll cursor to `ready`. Migration 003's existing claim API also auto-clears processing `gap_hold` when its expected journal row subsequently appears.

Only a gap that persists beyond an owner-defined recovery window should be considered for skipping. A skip requires two matching decisions: Migration 003's audited `advance_gap` and the poll-specific gap-advance operation, with no active poller lease. Do not invent a timeout or automatically discard an update.

## 4.1 Transaction boundary and recovery invariant (required correction)

Migration 003 is frozen. The polling design must **not** revise `record_provider_update` or add a call from inside that function to a new poll-cursor helper.

The transaction sequence is deliberately:

1. n8n calls existing `record_provider_update`; PostgreSQL commits the journal row or conflict evidence.
2. Only after that call returns a durable outcome does n8n call the new `advance_provider_poll_cursor(scope, worker_id, lease_generation)` in a second transaction.
3. If the second transaction fails, offset does not move. A later current lease holder may replay the provider page: exact events become `duplicate_noop`, then the separate advance API discovers the already-committed contiguous journal prefix.

The separate advance API takes the current poll-cursor row lock and reads the journal without row locks. It must not lock or update Migration 003's processing cursor/batch. It validates the account is verified/enabled, the poll lease owner/generation matches, and the lease has not expired. A stale poller may finish an in-flight request and add an idempotent journal record, but only the current lease generation can advance the provider offset.

### Bounded contiguous-prefix calculation

Do not advance to `max_seen_update_id` directly. Given current receive watermark `R`, order all journal IDs greater than `R` and compare each ID to `R + row_number()`. Advance to the ID immediately before the first mismatch; if there is no mismatch, advance to the highest journal ID. This uses the unique ordered index and stops at the first gap without enumerating an arbitrarily large missing numeric range.

Examples:
- `R=100`, journal IDs `101,102,104,105` → advance only to `102`.
- `R=100`, journal IDs `103,104` → stay at `100`.
- `R=100`, journal IDs `101,102,103` → advance to `103`.

A durable `review_required` conflict is transport-acknowledgeable because both the original journal row and conflict evidence have committed. The processing cursor may remain in `review_hold`; this does not change the receive-cursor rule.

### Coordinated explicit gap resolution

An absent Update ID is different from a conflict: there is no journal row for it. The poll receive cursor must remain before the gap until a human-approved skip is recorded in both ordering domains. First the operator resolves Migration 003's `gap_hold` using its existing `resolve_provider_update_hold(...,'advance_gap',...)` operation. Then `resolve_provider_poll_gap(scope, from_id, to_id, reason, approval_reference)` verifies the exact committed `gap_advanced` operation/range and same approval reference, requires no active poll lease, appends its own poll-operation audit and advances the receive cursor to the same `to_id`. It must reject a range mismatch, an absent provider-operation audit, a current poll lease, or an unverified/disabled account. It must never silently fill a hole.

The poll and processing baselines must be initialized to the **same owner-approved last-consumed Update ID**. Poll initialization must verify an existing Migration 003 provider cursor and its exact baseline; it must not invent an independent baseline.

## 5. Locking and fencing

Proposed row-lock order for polling operations:

- `record_provider_update` stays entirely inside the frozen Migration 003 lock graph: verified `channel_accounts` (FOR SHARE) → `provider_update_cursors` (FOR UPDATE) → active processing batch (if any) → existing journal row (if replay/conflict).
- Poll lease claim/heartbeat/release and `advance_provider_poll_cursor`: verified/enabled `channel_accounts` (FOR SHARE) → `provider_poll_cursors` (FOR UPDATE) → **read-only, non-locking** ordered scan of `provider_update_journal`. The poll API must not SELECT ... FOR UPDATE on Migration 003 cursors, batches or journal rows.
- This allows Migration 003 record/worker operations to keep their existing locks while poll-ack advancement reads already-committed journal evidence; no lock is acquired in the reverse order.
- A stale poller may still commit a legitimate journal row through the unchanged idempotent Migration 003 API after its HTTP call returns late. That is safe durable evidence. Its expired lease generation cannot advance the receive cursor; the current holder later observes the committed row and advances it.
- For contiguous-prefix calculation, use the journal's ordered unique IDs (e.g. row-number/gap detection from the current receive watermark), not `max_seen_update_id` alone and not `last_contiguous_update_id`. A large missing range must not cause an unbounded `generate_series` scan.
- The poller lease generation fences offset advancement, not the immutable fact that a valid provider update was received. An in-flight stale request may contribute a journal row, but never provider acknowledgement.

The exact SQL lock graph must be reviewed before implementation and covered by two-session concurrency tests. Do not edit Migration 003 itself after its PostgreSQL CI PASS.

## 6. Account initialization and cutover

- Obtain the actual bot identity with read-only `getMe` using the newly rotated, managed credential. Capture only non-secret `User.id` and `username`.
- Confirm an owner-provisioned `crm_control.channel_accounts` row maps the actual `getMe().id` (text) to `Business_ID=A001`, `channel=bale`, internal `channel_account_id=bale-primary`, and `credential_reference`; status must be verified and enabled.
- Read `getWebhookInfo` before enabling polling. If a URL is present, stop for owner review; do not silently call `deleteWebhook`.
- Set the baseline explicitly. Use `-1` only for a genuinely new stream before ID 0; otherwise use the owner-approved last consumed Update ID. Do not infer it from the first returned event.
- Do not use negative `getUpdates` offset; Bale documents that it forgets previous updates.
- Monitor `now - last_poll_at`, backlog and poll lease failures. Bale docs state retention of up to the latest 2000 messages for 24 hours, so alert well before that window is exhausted.

## 7. Migration-sequence decision

Migration 003 is frozen and remains unchanged. The existing design assigns Migration 005 to retention, but that policy is blocked pending owner decisions. If polling is approved as the first Bale POC, the receive cursor/lease is an operational prerequisite and should be a distinct additive migration. The owner must explicitly choose the sequence before any DDL:

- **Option A (recommended for operational ordering):** Migration 005 = provider polling receive cursor/lease; retention design moves to Migration 006 and remains unimplemented until its policy approvals.
- **Option B:** retain Migration 005 for retention and assign polling cursor/lease to Migration 006; this delays the polling-mode adapter until retention migration is frozen/applied.
- Do not combine polling and retention in one migration. Do not silently renumber the existing retention design. No migration number is finalized by this document.

## 8. Required synthetic tests (no new acceptance IDs)

- exact replay after crash between partial page commits;
- page with 100 contiguous updates advances receive watermark only after every item is durable;
- changed payload same Update ID persists conflict then safely advances receive watermark but keeps processing cursor in review hold;
- gap in page journals known IDs but does not advance receive watermark beyond gap; later arrival at the missing ID auto-recovers without an operator skip;
- owner-approved gap resolution first advances Migration 003 processing through its audited `advance_gap`, then advances the poll receive cursor only for the exact same range and approval reference;
- two simultaneous poller claims produce one lease owner/generation;
- expired poller cannot advance offset with stale generation;
- poller and Migration 003 worker operate concurrently without deadlock or cursor conflation;
- account disabled/unverified refuses poll lease and record;
- crash after database commit but before next Bale request causes only duplicate_noop replay.

No test ID is added or modified. The existing 45-scenario register stays frozen.

## 9. Scope and safety

This is design only. No Migration 005/006 SQL or PowerShell/n8n workflow was created. No Bale API call, token read, webhook mutation, PostgreSQL local write, Google Sheets/Qdrant operation, workflow edit/activation or real message exchange occurred. The main `bale_crm 2` remains inactive/unpublished.
