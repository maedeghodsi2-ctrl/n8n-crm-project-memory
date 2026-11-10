# Migration 003 — Provider Update Ordering API contract

Date: 2026-11-09  
Status: **Frozen source/API contract. Migration 003, rollback and smoke fixture passed PostgreSQL 17.11 sequential CI; provider-ordering concurrency A–E also passed in isolated GitHub Actions CI. Nothing was applied to live `crm_state`.**

## 1. Purpose

This API sits before the existing Phase 1 CRM inbox. It preserves provider-level update order across all chats belonging to one bot/account. It does not replace `crm_runtime.inbound_messages` or the per-conversation response-batch lease.

Bale's documented `update_id` is unique/increasing at the bot-update stream level. The current `received_sequence` is local database commit-arrival order within one conversation. These are different ordering domains and must stay separate.

## 2. Proposed objects

### 2.1 `crm_runtime.provider_update_cursors`

Primary key: `(business_id, channel, channel_account_id)`.

Fields:

- `baseline_update_id numeric(20,0)`: owner-approved last update ID already consumed before the CRM webhook integration epoch.
- `last_contiguous_update_id numeric(20,0)`: cursor advanced only when every ID after the baseline through this value is durably terminal.
- `max_seen_update_id numeric(20,0)`: highest update ID durably observed.
- `cursor_status`: `ready`, `gap_hold`, `review_hold`, `disabled`. An uninitialized account has no cursor row. `baseline_update_id=-1` explicitly represents a genuinely new stream before update ID 0; otherwise baseline is the last provider update deliberately consumed before cutover.
- `gap_opened_at`, `last_update_received_at`, `row_version`, timestamps.
- Account-level active batch/lease tuple: `active_batch_id`, `lease_owner`, `lease_expires_at`, `lease_heartbeat_at`, `lease_generation`.

### 2.2 `crm_runtime.provider_update_journal`

One durable row for every provider Update ID, including supported, intentionally ignored, and review-required update types.

- Unique: `(business_id, channel, channel_account_id, provider_update_id_numeric)`.
- Keep `provider_update_id_text` exactly as received plus `provider_update_id_numeric numeric(20,0)` for ordered comparisons.
- `event_type`, `payload_sha256`, minimized `canonical_payload jsonb`.
- Optional `conversation_id`, `platform_user_id`, `provider_message_id`, `provider_event_at`, and `inbound_message_id`.
- `handling_status`: `received`, `claimed`, `dispatched`, `ignored`, `review_required`. Changed-payload evidence is stored separately in `provider_update_conflicts`; it does not overwrite the original canonical payload.
- `active_batch_id`, `received_at`, `handled_at`, `retention_until`.

A same update ID with the same payload hash is an exact replay. A same update ID with a different payload hash is a conflict; preserve the first record and put the account into `review_hold`.

### 2.3 `crm_runtime.provider_update_batches`

An account-level frozen range of contiguous Update IDs:

- `provider_update_batch_id`, account scope, `first_update_id`, `last_update_id`;
- `batch_status`: `claimed`, `completed`, `retry_scheduled`, `dead_letter`;
- worker ID, claim time, lease generation, lease expiry/heartbeat;
- separate bounded processing-attempt and lease-reclaim counters;
- unique account-scope + first/last range.

A retry reuses the same batch ID/range. Updates arriving after the range is frozen remain for the next batch.

## 3. API surface represented in the migration 003 SQL draft

1. `initialize_provider_update_cursor(scope, baseline_update_id, approval_reference)` — privileged operator/provisioning API. Not granted to ordinary `crm_runtime`. It records how the integration epoch was anchored. No implicit "first received event" anchor.
2. `record_provider_update(scope, update_id_text, event_type, payload_sha256, canonical_payload, routing_metadata)` — runtime API called by ingress. Validates and stores the provider event, deduplicates exact replay, journals changed-payload conflicts, updates `max_seen_update_id`, and returns only after durable commit.
3. `claim_provider_update_batch(scope, worker_id, lease_seconds, max_updates)` — claims the next contiguous range starting at `last_contiguous_update_id + 1`. It does not cross a missing ID, review-required event or existing live lease.
4. `read_claimed_provider_updates(scope, batch_id, worker_id, lease_generation)` — returns the exact frozen range in provider update order.
5. `finalize_provider_update(scope, batch_id, update_id, worker_id, lease_generation, outcome, inbound_message_id, error_code)` — terminally records one event as `dispatched` or `ignored`; `review_required` holds the cursor and cannot be treated as terminal for cursor advancement.
6. `heartbeat_provider_update_batch(scope, batch_id, worker_id, lease_generation, lease_seconds)` — extends only the matching live lease.
7. `complete_provider_update_batch(scope, batch_id, worker_id, lease_generation)` — advances `last_contiguous_update_id` to the frozen last ID only when every update in the range is dispatched/ignored and the range is contiguous.
8. `retry_provider_update_batch(scope, batch_id, worker_id, lease_generation, retry_at, error_code)` — bounded retry of the same frozen range; it must not include later arrivals.
9. `resolve_provider_update_hold(scope, action, update_id/gap, reason, approval_reference)` — privileged, audited conflict/gap/ignored-event decision.
10. `release_provider_update_dead_letter(scope, batch_id, reason, approval_reference)` — privileged, audited requeue of the exact dead-lettered frozen range after all review-required items are resolved.

The exact PostgreSQL API is frozen in `database/migrations/003_phase1_provider_update_ordering.sql`. All functions are `SECURITY DEFINER` with fixed `search_path = pg_catalog, crm_control, crm_runtime`; n8n must not write cursor/journal tables directly.

| Function | Exact signature | Execute role |
|---|---|---|
| `initialize_provider_update_cursor` | `(text,text,text,numeric,text)` | `crm_migrator` only |
| `record_provider_update` | `(text,text,text,text,text,text,jsonb,text,text,text,timestamptz)` | `crm_runtime` |
| `claim_provider_update_batch` | `(text,text,text,text,integer,integer,integer)` | `crm_runtime` |
| `read_claimed_provider_updates` | `(text,text,text,uuid,text,bigint)` | `crm_runtime` |
| `heartbeat_provider_update_batch` | `(text,text,text,uuid,text,bigint,integer)` | `crm_runtime` |
| `finalize_provider_update` | `(text,text,text,uuid,numeric,text,bigint,text,uuid,text)` | `crm_runtime` |
| `complete_provider_update_batch` | `(text,text,text,uuid,text,bigint)` | `crm_runtime` |
| `retry_provider_update_batch` | `(text,text,text,uuid,text,bigint,timestamptz,text)` | `crm_runtime` |
| `resolve_provider_update_hold` | `(text,text,text,text,numeric,numeric,text,text)` | `crm_migrator` only |
| `release_provider_update_dead_letter` | `(text,text,text,uuid,text,text)` | `crm_migrator` only |

`resolve_provider_update_hold` supports an audited `ignore_review_event`, `accept_original_conflict`, or explicit `advance_gap`. It does not auto-skip a missing provider ID. Gap advancement requires an operator reason/reference, no active batch, and no known nonterminal journal rows in the skipped range. `provider_update_operations` preserves the actor, decision, reason, approval reference and range.

The migration creates five tables: `provider_update_cursors`, `provider_update_batches`, `provider_update_journal`, `provider_update_conflicts`, and `provider_update_operations`. The cursor/batch relationship is circular by design and both sides are constrained; rollback first drops the active-batch FK, then reverses the dependency order.

The normalized-file SHA-256 for migration 003 is `2f1274866f61b02a90362bf83fe3a21d9300f832b130887e76b9208f0c8b0295`. It is a file-integrity check only, not PostgreSQL parser/runtime evidence.

## 4. Transaction and ordering rules

- Ingress verifies the provider-account route from trusted server-side context. Never accept business/account/recipient scope from the webhook body.
- Every well-formed Update ID is inserted into the journal before the webhook returns 2xx. A duplicate exact update can be acknowledged idempotently after the committed row is confirmed.
- A same-ID/different-hash event is durably conflicted and held for review; it must not replace the original row.
- The account-level cursor serializes the transport stream. A claimed batch is a contiguous numeric range. A batch retry keeps that exact range and uses a newer lease generation.
- For a supported private text event, the worker calls the existing `accept_inbound_message` with idempotency key derived from account + exact update ID. It then finalizes that journal item as `dispatched` with the resulting inbound ID. If the worker crashes between those calls, replay is safe because `accept_inbound_message` is idempotent.
- For a known, deliberately unsupported event type (group, edit, callback or payment event outside the current CRM feature set), the worker records `ignored` and advances the provider cursor only after that decision is durable. Unknown event types default to `review_required`, not silent ignore.
- The provider cursor is global to the bot account; existing `conversation_state.received_sequence` remains independently scoped to one chat.
- A database commit failure must never map to webhook 2xx. The current Bale webhook retry/backoff behavior is not documented; do not assume Telegram retry timing.

## 5. Baseline and gap recovery

- Do not anchor the cursor to the first webhook event automatically. If the first delivered item is out of order, it can conceal an earlier missing ID.
- Before webhook cutover, inspect `getWebhookInfo`. Never overwrite an existing webhook without owner approval. If historical backlog is to be excluded, use a controlled pre-cutover polling/offset operation to record the last acknowledged Update ID, then register the approved webhook. Polling and webhook are separate methods; `deleteWebhook` is required to switch back to polling.
- If the next expected ID is missing while a larger ID is present, buffer the later rows and enter `gap_hold` when the configured wait is exceeded. Do not advance to `max_seen_update_id`.
- If a missing update is still in Bale's documented retention window, recovery may require a deliberate operator-controlled switch to polling and then a controlled webhook restoration. This operation is not automatic and must not overwrite an existing integration unknowingly.
- If the provider can no longer supply the missing event, keep the account held until an audited operator decision exists. Migration 003 includes an explicit, audited manual `advance_gap` operator action; there is no automatic gap skip.

## 6. Initial supported/ignored event classification

- Supported initially: a new private-chat text message with validated `update_id`, `message.chat.id`, `message.from.id`, `message.message_id`, `message.date` and text.
- Known ignored after durable journaling: group/channel messages (current CRM scope is private chat only), edited messages, callback queries and pre-checkout events until those features are intentionally implemented.
- Review-required: missing/malformed update ID, ambiguous sender/chat mapping, unknown future Update shape, changed-payload replay for an existing update ID, and events whose identity cannot be safely classified.

This classification must be versioned; adding support for a new event type is a deliberate adapter change.

## 7. Required synthetic scenarios (no new acceptance IDs)

Map the following into the existing frozen register where a direct mapping exists; do not invent or change test IDs:

- baseline initialization and first expected update;
- in-order update and exact duplicate;
- same update ID with changed payload -> durable conflict + review hold;
- two chats interleaved under one bot account;
- arrival 102 before 101 -> 102 buffered, no CRM processing; 101 later arrives -> 101 then 102 dispatched;
- gap timeout -> account hold, later IDs stay pending;
- known ignored update ID advances cursor only after durable ignored record;
- unknown event type holds the cursor for review;
- worker crash/reclaim reuses the exact batch range and fencing generation;
- webhook 2xx is emitted only after durable journal commit; DB failure must not return false 2xx;
- duplicate webhook delivery creates no second CRM inbound turn.

Migration 003, its rollback and a rollback-only smoke fixture now exist as design drafts:
- `database/migrations/003_phase1_provider_update_ordering.sql`
- `database/migrations/003_phase1_provider_update_ordering.rollback.sql`
- `database/tests/003_phase1_provider_update_ordering_smoke.sql`

Static review at that checkpoint had nine provider functions. The current fifth-pass migration now has ten functions, ten exact rollback signatures and ten exact grants (seven runtime, three migrator); all ten use SECURITY DEFINER and the fixed search path. These are static checks only: no PostgreSQL 17 parser, migration apply, function invocation, rollback or concurrency test has been run.


## Third-pass implementation reconciliation — 2026-11-09

The executable draft in migration 003 has now received a third static review. The following protections were added to the SQL, rollback-compatible API signatures remain unchanged, and the smoke fixture was extended:

- A changed-payload replay fences an active provider batch even when the original update was already marked `dispatched` or `ignored`. The account enters `review_hold`, the old worker lease is cleared, and the lease generation advances.
- Finalizing an update as `review_required` now fences that worker immediately and preserves the same frozen batch for audited resolution/reclaim.
- Read, heartbeat, finalize and complete operations require the provider cursor to remain `ready`; a held account cannot continue through an already claimed worker.
- A provider update can be finalized as `dispatched` only for a fully routed `private_text_message`, and its CRM inbox row must match the exact account, provider update ID, conversation, platform user, provider message ID and provider event timestamp.
- An operator decision about one update does not itself release an active dead-lettered/inconsistent batch. It returns `resolved_batch_still_held`. The current fifth-pass migration closes this gap with `release_provider_update_dead_letter`, which only requeues the exact frozen batch after all review-required events are adjudicated and records the explicit operator approval.

Current migration 003 normalized-file SHA-256 (the ledger value is excluded by replacing it with 64 zeroes before hashing):

`2f1274866f61b02a90362bf83fe3a21d9300f832b130887e76b9208f0c8b0295`.

Current static counts: five table definitions/five reverse-order drops; ten functions/ten rollback signatures/ten exact grants (seven `crm_runtime`, three `crm_migrator`); ten SECURITY DEFINER functions with the fixed search path. The updated smoke fixture is rollback-only and has **not** been executed. PostgreSQL 17 parser/application, rollback and concurrency behavior remain unverified.


## Final reclaim-state correction — 2026-11-09

A further edge-case review found that `accept_original_conflict` intentionally resets a nonterminal journal item from `review_required` to `received`, but the existing-batch reclaim path did not restore that item to `claimed`. Migration 003 now reclaims every nonterminal journal row (`received` or prior `claimed`) inside the exact frozen batch before returning the new worker lease. Terminal `dispatched`/`ignored` rows remain terminal and are not reprocessed. This preserves the same batch ID/range and makes the next finalize valid only for the new fencing generation.

The rollback-only smoke now tests both payload-conflict shapes: (a) a changed replay after the original item was dispatched, and (b) a changed replay while a later item is still nonterminal. Both fence the old worker; the latter verifies audited resolution, same-batch reclaim, re-claim of the row, and successful later processing. It also asserts that `review_required` finalization fences the worker.

Final normalized migration 003 SHA-256: `2f1274866f61b02a90362bf83fe3a21d9300f832b130887e76b9208f0c8b0295`. Static crosswalk after this correction: five tables/five rollback drops; ten functions/ten rollback signatures/ten explicit grants; ten fixed-search-path SECURITY DEFINER functions; 67 smoke `RAISE EXCEPTION` assertions; lexical delimiter checks balanced. PostgreSQL parser/apply/rollback/concurrency execution remains NOT RUN.


## Null-argument validation addendum — 2026-11-09

The provider runtime API explicitly rejects NULL enum/required numeric inputs before mutating state:
- finalize_provider_update: NULL p_outcome is rejected as an invalid terminal outcome.
- claim_provider_update_batch: NULL p_lease_seconds, p_max_updates, or p_gap_wait_seconds are rejected.
- heartbeat_provider_update_batch: NULL p_lease_seconds is rejected.
- resolve_provider_update_hold: NULL p_action is rejected, so it cannot fall through to the audited gap-advance branch.

The rollback-only smoke file contains negative checks for these cases and verifies no corresponding cursor, lease, journal, or batch mutation. These remain unexecuted until an isolated PostgreSQL 17 target is approved.

Latest normalized migration 003 checksum: `2f1274866f61b02a90362bf83fe3a21d9300f832b130887e76b9208f0c8b0295`.


## Latest validation hardening and disposable test package — 2026-11-09

NULL values are explicitly rejected for the following required inputs: `resolve_provider_update_hold.p_action`, `finalize_provider_update.p_outcome`, `claim_provider_update_batch.p_lease_seconds`, `.p_max_updates`, `.p_gap_wait_seconds`, and `heartbeat_provider_update_batch.p_lease_seconds`. The smoke fixture now includes negative cases and verifies no cursor, lease, journal or batch change. The fixture contains 67 `RAISE EXCEPTION` assertions and remains NOT RUN.

Current normalized migration 003 SHA-256: `2f1274866f61b02a90362bf83fe3a21d9300f832b130887e76b9208f0c8b0295`.

The prepared disposable PostgreSQL 17.11 harness is in `database/sandbox/`; the two-session concurrency sequence is in `database/tests/003_phase1_provider_update_ordering_concurrency_runbook.md`. These are owner-run local scripts only. No PostgreSQL container, migration, smoke test, concurrency test or rollback has been executed by this session.


## Audited dead-letter release — 2026-11-09

Migration 003 adds `crm_runtime.release_provider_update_dead_letter(text,text,text,uuid,text,text)`, granted only to `crm_migrator`.

The release operation requires a verified, enabled provider account; the account cursor must be `review_hold` on the exact active batch, the batch must be `dead_letter` with all worker lease fields cleared, the journal range must be complete, and no event may remain `review_required`. If unresolved review events remain, the function returns `review_required` without releasing anything. The operator must first resolve each event through `resolve_provider_update_hold`; resolving an event does not itself release a dead-lettered batch.

After an explicit reason and approval reference, the function requeues the same batch ID and frozen range, resets the bounded processing/reclaim counters to start a new bounded attempt window, increments the cursor fencing generation, and appends `dead_letter_released` to `provider_update_operations` with the previous error/counters and approval reference. It does not skip an update ID, alter journal payloads, or create a new batch.

The rollback-only smoke fixture covers the one-attempt dead-letter path, proves release is blocked while a payload conflict remains unresolved, records explicit original-payload adjudication, releases only after that resolution, verifies budget/lease reset, reclaims the exact same batch under a newer lease generation, and completes update 107. This fixture remains unexecuted.


## Fifth-pass current package status — 2026-11-09

Current migration 003 contains ten functions, ten exact rollback signatures and ten explicit grants: seven runtime functions and three operator/provisioning functions restricted to `crm_migrator`. All ten provider functions are `SECURITY DEFINER` with the fixed safe search path. The five provider tables have five reverse-order rollback drops. The smoke fixture now contains 67 `RAISE EXCEPTION` assertions, including dead-letter release refusal before review adjudication, audited release, counter/lease reset, same-batch reclaim under a newer generation and update 107 completion. The fixture remains NOT RUN.

Latest normalized migration 003 SHA-256: `2f1274866f61b02a90362bf83fe3a21d9300f832b130887e76b9208f0c8b0295`.


### Return value clarification

The `release_provider_update_dead_letter` result field `cursor_fence_generation` is the cursor's fencing generation immediately after release. The subsequent `claim_provider_update_batch` creates the new worker lease using a still higher generation. This avoids confusing the operator-release fence with the next worker lease generation.

Latest normalized Migration 003 SHA-256: `2f1274866f61b02a90362bf83fe3a21d9300f832b130887e76b9208f0c8b0295`.


## Receive-mode integration note — 2026-11-10

Bale's official `getUpdates` offset acknowledgement is separate from this migration's processing cursor. `last_contiguous_update_id` advances only after `complete_provider_update_batch` confirms all updates in a frozen batch are terminally dispatched/ignored. It must not be treated as the provider's poll offset, which may advance after the full provider page is safely committed to the journal even while CRM processing continues.

A polling adapter needs a separate durable poll-ack watermark and per-account poller lease/generation. It must advance only after every Update ID represented in the fetched page has a durable journal row/conflict record and the numeric range is safe; a gap or uncertain commit holds the offset. Do not modify Migration 003 after its CI PASS. Add the polling cursor/lease in a distinct additive migration after migration-sequence approval. Full evidence: `PHASE1_BALE_PROVIDER_RECEIVE_MODE_DECISION_2026-11-10.md`.
