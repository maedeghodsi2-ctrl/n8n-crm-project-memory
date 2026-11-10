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
| `poll_status` | `ready`, `gap_hold`, `disabled`; separate from Migration 003 processing cursor status. |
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
5. **Internal contiguous-receive advancement helper.** Called from the revised `record_provider_update` transaction after a new journal insert, exact replay, or a durably stored payload conflict. It advances `last_durably_received_update_id` only while the next expected journal ID exists. It never reads or advances `last_contiguous_update_id`.
6. **`resolve_provider_poll_gap(scope, approved_through_id, reason, approval_reference)` — migrator-only.** Reconciles a missing ID range, requires no active polling lease, verifies all retained journal evidence and the corresponding Migration 003 hold, writes an append-only operator record, then advances the receive cursor only by the explicitly approved range.

The poller lease is deliberately independent from Migration 003's provider-processing batch lease. Ingress capture and CRM dispatch are separate responsibilities and may run concurrently.

## 4. Ingestion and offset algorithm

For each account, run only one poller lease holder.

1. Claim `claim_provider_poll_lease`; if `busy`, exit without a provider request. If `gap_hold` or `disabled`, stop and alert.
2. Call Bale `getUpdates` with `offset = last_durably_received_update_id + 1`, `limit <= 100`, and a bounded long-poll timeout shorter than the DB lease with a safety margin.
3. Normalize every returned Update; preserve exact `update_id` text, event type, canonical payload/hash and any supported routing metadata. Sort by numeric `update_id` for journal insertion. Do not drop unsupported update types.
4. Call `record_provider_update` for every item. Its transaction must durably commit one of:
   - `accepted_new`;
   - `duplicate_noop`;
   - `review_required` after inserting the conflict evidence.
   A malformed envelope, SQL error, connection error or uncertain commit stops the page; do not send a higher offset.
5. After each successful record transaction, the internal helper advances `last_durably_received_update_id` only across the contiguous journal prefix. The next API call naturally uses that durable watermark.
6. Release the poll lease. The independent Migration 003 worker claims and processes the journal in numeric provider order, then calls `accept_inbound_message`, `finalize_provider_update` and `complete_provider_update_batch`.
7. If the poller crashes after some records commit, the next poll uses the last contiguous durable ID plus one. Already-recorded IDs reappear as exact duplicates and return `duplicate_noop`; unrecorded IDs are retried.
8. If a gap is observed, the receive watermark remains before it. A repeated page may contain later IDs, which can be journaled, but the poller must not acknowledge beyond the missing ID. Pause and route to audited gap resolution; never use a negative offset.

### Why partial-page failure is safe

Example: the provider returns IDs 100, 101, 102. Rows 100 and 101 commit, but 102 fails. The receive cursor advances only to 101. The next poll uses offset 102; the provider confirms 100–101 and returns 102 onward. The missing 102 is retried. No in-memory n8n offset is trusted.

### Why out-of-order/gap is fail-closed

Example: baseline is 100 and the provider returns IDs 101 and 103 with no 102. Both returned rows may be journaled, but the receive cursor stops at 101. Offset 102 cannot confirm 103. The poller holds until ID 102 is delivered or an operator explicitly approves a gap. This protects against silently discarding a missing customer message.

### Conflict behavior

A changed payload under an existing Update ID is stored in `provider_update_conflicts` and moves the Migration 003 processing cursor into `review_hold`. Because the conflicting bytes/metadata are now durable, the polling receive watermark may advance across that ID; processing remains held. This prevents a permanent repeated transport delivery while preserving the original row and conflict evidence. Unknown event shapes are likewise journaled before the receive watermark crosses them; the ordered worker decides `ignored` vs `review_required` under the versioned adapter policy.

## 5. Locking and fencing

Proposed row-lock order for polling operations:

`verified channel_accounts row (FOR SHARE) → provider_poll_cursors row (FOR UPDATE) → provider_update_cursors/journal rows`.

- Poll lease claim/release/heartbeat touch only `provider_poll_cursors` after validating account scope.
- `record_provider_update` keeps Migration 003's account → provider-processing-cursor → journal ordering, then updates the poll receive watermark as the final same-transaction step.
- No function may lock `provider_poll_cursors` and then wait for a provider-processing cursor if another function can lock those rows in the opposite order.
- The poller generation fences stale workers even if an HTTP long-poll returns after its DB lease expires.
- A stale poller may have durably journaled duplicate content before it discovers a stale lease; this remains idempotent. It must never move the receive watermark without the current generation.

The exact SQL lock graph must be reviewed before implementation and covered by a two-session concurrency harness. Do not edit Migration 003 itself after its current PostgreSQL CI PASS.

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
- gap in page journals known IDs but does not advance receive watermark beyond gap;
- owner-approved gap resolution advances receive cursor and processing cursor according to explicit approved range;
- two simultaneous poller claims produce one lease owner/generation;
- expired poller cannot advance offset with stale generation;
- poller and Migration 003 worker operate concurrently without deadlock or cursor conflation;
- account disabled/unverified refuses poll lease and record;
- crash after database commit but before next Bale request causes only duplicate_noop replay.

No test ID is added or modified. The existing 45-scenario register stays frozen.

## 9. Scope and safety

This is design only. No Migration 005/006 SQL or PowerShell/n8n workflow was created. No Bale API call, token read, webhook mutation, PostgreSQL local write, Google Sheets/Qdrant operation, workflow edit/activation or real message exchange occurred. The main `bale_crm 2` remains inactive/unpublished.
