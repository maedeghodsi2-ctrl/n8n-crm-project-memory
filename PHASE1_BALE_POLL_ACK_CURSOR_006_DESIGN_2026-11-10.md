# Phase 1 — Bale Poll Acknowledgement Cursor and Singleton Poller Design

**Date:** 2026-11-10  
**Status:** Architecture design only. No DDL, n8n workflow, credential or Bale API call was created/changed.  
**Migration number:** **006 is provisional only**. Migration 005 remains reserved for owner-approved retention policy/purge and is not yet authored. Do not apply or freeze 006 until the migration sequence is explicitly approved.

## 1. Why a second cursor is mandatory

The provider transport journal in Migration 003 and Bale's polling acknowledgement are two different watermarks:

- `provider_update_cursors.last_contiguous_update_id` advances after every ID in a frozen provider-processing batch is terminally `dispatched` or `ignored`. It represents CRM processing completion.
- The proposed `provider_poll_cursors.safe_ack_update_id` advances after the complete contiguous prefix of a fetched Bale page has a durable journal row in `provider_update_journal`. It is the local safe-to-ack watermark, not evidence that Bale has already received the confirming offset.

The poll acknowledgement cursor is allowed to be ahead of Migration 003's processing cursor. It must never be behind an Update ID that Bale has already been told to forget. **Never reuse or alter Migration 003's processing cursor as the polling offset.**

The next Bale request uses `offset = safe_ack_update_id + 1`. When Bale receives that later request, it confirms all earlier Update IDs. If the request response is lost or times out, repeat the same offset and read the local cursor; do not infer provider confirmation from a local timeout. The owner-approved `baseline_update_id` must match Migration 003's baseline for the same account. A genuinely new, never-consumed stream may use baseline `-1`; an existing bot or receive-mode cutover needs a separately approved baseline and must never auto-anchor to the first event observed.

## 2. Proposed account-scoped state

### 2.1 `crm_runtime.provider_poll_cursors` (proposed)

Primary key and account foreign key: `(business_id, channel, channel_account_id)` → `crm_control.channel_accounts`.

Proposed fields:

| Field | Purpose |
|---|---|
| `baseline_update_id numeric(20,0)` | Explicit owner-approved poll epoch baseline; must equal Migration 003's baseline |
| `safe_ack_update_id numeric(20,0)` | Highest contiguous Update ID with a durable journal row/conflict record; safe to confirm on the next poll request |
| `poll_status` | `ready`, `gap_hold`, `review_hold`, `disabled` |
| `lease_owner` | One poller execution identity |
| `lease_expires_at`, `lease_heartbeat_at` | Bounded singleton lease |
| `lease_generation bigint` | Monotonic fencing generation |
| `last_poll_started_at`, `last_page_received_at`, `last_offset_request_at`, `last_offset_request_value`, `last_offset_response_at` | Operational observability; an uncertain response is retried at the same offset |
| `last_page_first_update_id`, `last_page_last_update_id`, `last_page_count` | Last successfully examined page boundary |
| `row_version`, timestamps | CAS/audit metadata |

Constraints:
- `safe_ack_update_id >= baseline_update_id`.
- Lease owner, expiry and heartbeat are either all present or all absent.
- `lease_generation` and `row_version` are monotonic and never reset.
- One poll cursor exists per trusted provider account, not per chat/customer.
- This lease is independent of Migration 003's provider-processing batch lease and Migration 001/002 conversation leases.

### 2.2 `crm_runtime.provider_poll_failures` (proposed protected failure ledger)

A bounded, payload-free ledger for failures that occur before an Update can be safely represented in Migration 003's journal (for example, invalid JSON response, malformed/missing update_id, or an Update ID whose exact decimal token cannot be recovered).

Proposed fields:
- `provider_poll_failure_id uuid PRIMARY KEY`
- account scope: `business_id`, `channel`, `channel_account_id`
- `lease_generation bigint`, `request_offset numeric(20,0)` (must equal the cursor's current `safe_ack_update_id + 1`)
- `page_sha256 text` (hash of exact response bytes; no response body stored)
- `item_ordinal integer` (1-based; NULL for response-level parse errors)
- `failure_stage text` (allowlisted values such as `http_envelope`, `json_parse`, `update_id_missing`, `update_id_invalid`, `update_id_lossy_parse`, `canonicalize`)
- `update_id_token_sha256 text` (optional hash only; never store a malformed/raw token)
- `sanitized_error_code text`, `sanitized_detail varchar(240)` (allowlisted code and bounded detail; no raw response, message text, URL, headers, token or customer identifiers)
- `first_seen_at`, `last_seen_at`, `occurrence_count`
- `resolved_at`, `resolution_action`, `resolution_operation_id` (NULL until a separate audited operator disposition; the only initial action is `retry_same_offset`)
- unique replay key on `business_id + channel + channel_account_id + lease_generation + request_offset + page_sha256 + item_ordinal + failure_stage`

Runtime may append/increment an exact replay failure record through a SECURITY DEFINER API; it has no direct table DML. For a new key, the API requires the exact current lease owner/generation and an unexpired lease, verifies request_offset=safe_ack_update_id+1, inserts the failure row, changes poll_status to review_hold, and leaves safe_ack_update_id unchanged. It invalidates the active lease by clearing lease fields and incrementing lease_generation, so a late poller cannot subsequently advance the cursor. For a duplicate of an already committed failure key (the same generation, offset, page hash, item ordinal and stage), the API returns duplicate_noop and updates only the occurrence telemetry even though that generation is now stale. A retry in a later lease generation has a different idempotency key and creates a distinct failure attempt. The ledger is retained under the separately approved M005 policy; it must not become an unbounded raw-error store.

### 2.3 `crm_runtime.provider_poll_operations` (proposed audit)

An append-only operator/transition ledger for initialization, explicit gap adjudication, pause/resume/disable, and any administrative baseline change. Store account scope, operation type, from/to Update IDs, authenticated database actor, explicit reason, approval reference, idempotency key and timestamp. No token, raw authorization header or credential material.

## 3. Proposed atomic API boundary

Names/signatures below are design placeholders, not SQL promises.

| API | Role | Responsibility |
|---|---|---|
| `initialize_provider_poll_cursor` | `crm_migrator` | Create the cursor from an explicit baseline; verify the same account exists, is verified, and the Migration 003 baseline matches exactly |
| `claim_provider_poll_lease` | `crm_runtime` | Atomically acquire/renew the singleton account lease; increment generation; return `safe_ack_update_id` and computed `next_offset` |
| `heartbeat_provider_poll_lease` | `crm_runtime` | Extend only the exact owner + generation lease |
| `advance_provider_poll_safe_ack` | `crm_runtime` | Verify exact owner + generation and every numeric ID in the contiguous prefix has a durable journal row; if `last_error_code='provider_update_id_payload_conflict'`, require the matching immutable conflict row. Worker-created `review_required` for another reason is eligible because the canonical payload is already durable. Then atomically advance the local safe-to-ack watermark |
| `record_provider_poll_failure` | `crm_runtime` | Require current unexpired lease owner/generation and request_offset=safe_ack+1; append/increment sanitized failure; set poll_status=review_hold, clear/invalidate lease and generation-fence the poller; never advance safe-ack |
| `resolve_provider_poll_failure` | `crm_migrator` | Resolve one exact unresolved failure row with action `retry_same_offset`, actor/reason/approval evidence, and no active poll lease; clear `review_hold` only after every unresolved failure at that same request offset is resolved; retain `safe_ack_update_id` unchanged, append the operation audit and never skip/advance an Update ID |
| `release_provider_poll_lease` | `crm_runtime` | Release only the exact owner + generation lease; a failure API may already have invalidated it, in which case release returns stale/no-op |
| `resolve_provider_poll_review_event` | `crm_migrator` | Wrapper for M003 `ignore_review_event` / `accept_original_conflict`; calls the existing audited M003 action without granting direct access to its combined gap API |
| `resolve_provider_ingress_gap` | `crm_migrator` | One-transaction audited adjudication of a missing range across both poll and M003 cursors |



The M006 API surface lists each function once. In particular, `resolve_provider_poll_failure` resolves one exact row, preserves the safe-ack watermark, and clears the account-level review hold only when no unresolved failure remains at the same request offset. It is not a numeric gap/skip API; any verified numeric gap must use the coordinated M003+M006 `resolve_provider_ingress_gap` transaction.

Every mutating API must reject NULL required inputs before mutation, use fixed `search_path`, be idempotent where replay is possible, and fence stale owners by generation. Runtime must receive EXECUTE only; no direct table DML/DDL.

## 4. Poll page state machine

1. **Acquire.** A scheduled poller claims the one account lease. If another unexpired owner holds it, return `poller_busy`; do not start another Bale request.
2. **Read offset.** Use only `safe_ack_update_id + 1` returned under that lease generation. Never use a negative offset.
3. **Fetch one bounded page.** Call `getUpdates` using the approved managed secret and a configured `limit` in 1–100. Keep the long-poll timeout shorter than the lease lifetime by an explicit safety margin; otherwise heartbeat/renewal must be designed and tested so two long polls cannot overlap.
4. **Normalize all updates.** Preserve exact `update_id` as decimal text and validated `numeric(20,0)`; keep `chat.id` separate from optional `from.id`; compute deterministic canonical JSON and SHA-256. Known unsupported event types are still journaled and the ordered Migration 003 worker explicitly finalizes them as ignored. Unknown but well-formed event shapes are journaled and the ordered worker finalizes them as review_required; the poller does not classify CRM dispatch semantics and never drops an Update ID.
5. **Journal each item.** Call existing `record_provider_update` for every Update, ordered by numeric update_id after preserving its exact decimal text. Each call commits its own transaction. Durable per-item outcomes are `accepted_new`, exact `duplicate_noop`, and `review_required` only when the original journal row plus immutable provider_update_conflicts evidence committed successfully. A durable payload conflict holds Migration 003 processing at review_hold, but it does not erase the event: the poller may safely confirm that Update ID and continue journaling later IDs. A malformed ID, SQL/connection error, uncertain commit, disabled account/cursor state, or inability to establish durable conflict evidence stops the page and must not advance the poll offset.
6. **Advance only a contiguous prefix.** The atomic advance API verifies every numeric ID from the current safe_ack_update_id + 1 through the proposed high watermark has a durable journal row. It does not require business processing to be terminal: provider receipt is decoupled from Migration 003 dispatch. For a review_required row caused by provider_update_id_payload_conflict, it verifies the matching immutable provider_update_conflicts row; a review_required row created by the ordered worker for an unsupported/unknown event shape is already durable because its canonical payload is in the journal and does not require a payload-conflict row. A page containing a numeric gap must not be acknowledged beyond the last fully contiguous ID. On a gap, set gap_hold; never jump the offset automatically.
7. **Release.** Release the exact lease generation after the page is safely committed/acknowledged or after a recoverable error. If the process crashes, the lease expires; the next poller starts from the unchanged durable offset and exact journal replays return `duplicate_noop`.

An empty page does not advance the safe-ack watermark. It updates poll telemetry and releases/renews the lease. A durably recorded payload conflict holds Migration 003 processing but does not by itself stop polling. A numeric gap, disabled account, malformed envelope or uncertain journal commit holds poll acknowledgement until audited resolution; do not spin through the same page.



### 4.1 Malformed or lossily parsed pages

The page cannot be journaled through M003 if its Update ID is absent, malformed, or rounded by an unsafe JSON parser. In that case:

1. Do not guess/repair an Update ID from array position, neighboring IDs, timestamps or JavaScript Number output.
2. Hash the exact response bytes, identify the 1-based item position (or response-level stage), and call `record_provider_poll_failure` with only the page hash, request offset, allowlisted stage/error code and optional hash of the malformed numeric token.
3. Put the poll cursor in `review_hold`, retain the unchanged `safe_ack_update_id`, clear the lease and increment its generation in the same transaction. The old execution is fenced immediately and must not issue another provider request or an ack call; a later release call using its old generation returns stale/no-op.
4. An operator must inspect the failure using a separately controlled, non-logged provider evidence path and explicitly disposition it through the migrator-only `resolve_provider_poll_failure` API with action `retry_same_offset`, a reason and approval/evidence reference. This API requires no active poll lease, marks only the exact failure row resolved, returns poll_status to ready, and leaves safe_ack_update_id unchanged. This action only clears the hold so a corrected adapter can re-fetch the same offset; it must not alter `safe_ack_update_id` or mark the item ignored. The failure ledger itself does not contain raw Update JSON or message text. If the event truly cannot be recovered and the exact missing numeric range is established, use only the combined `resolve_provider_ingress_gap` operation; an unparseable ID with no verified numeric boundary cannot be skipped.

Transient HTTP/network errors before a response body exists do not need a page-failure row; record compact telemetry and retry the same offset under a fresh lease. A syntactically valid page with an unknown event shape is not a parse failure: journal it through M003 and let the ordered worker mark it `review_required`.



### 4.2 Failure-record transaction idempotency and resolution

`record_provider_poll_failure` must perform the exact-key replay lookup before requiring an active lease. This handles an uncertain commit: if the first call committed but the n8n node timed out, a retry with the same generation/offset/page hash/item ordinal/stage returns `duplicate_noop` and does not require the now-invalidated lease. A new failure key requires the current unexpired poll lease and the exact expected request offset.

`resolve_provider_poll_failure` is migrator-only and supports only `retry_same_offset` in the first version. It must:
- require the exact failure ID, non-empty reason and approval/evidence reference;
- require poll cursor status `review_hold`, no active lease, and failure request_offset equal to `safe_ack_update_id+1`;
- mark only that failure row resolved and append a `poll_failure_resolved` operation audit record;
- leave `safe_ack_update_id` unchanged;
- return poll_status to `ready` only after no unresolved failure remains for that account/request offset; otherwise keep `review_hold` and report remaining count.

A resolved failure never means the malformed event was accepted or ignored. It only authorizes a corrected adapter to fetch the same offset again. Any actual numeric range skip uses the separate coordinated M003+poll gap resolver and its own evidence/approval checks.

## 5. Crash and replay guarantees

| Failure point | Durable state | Recovery |
|---|---|---|
| Before provider request | No change | Lease expires/releases; next poller reuses same offset |
| During request / response lost | No page acknowledged | Retry same offset; provider may replay |
| After some page items are journaled, before all items | Partial journal rows, old ack offset | Retry same offset; rows replay as exact `duplicate_noop`; journal remaining rows |
| After all items journaled, before ack transaction | Full journal page, old ack offset | Retry same offset; all are exact duplicates; then advance once |
| Ack commit outcome uncertain | Database is source of truth | Re-read cursor under a fresh lease; never infer success from n8n node timeout |
| After ack committed, before next request | Full page journaled and ack watermark advanced | Next owner requests offset = ack + 1 |
| Changed payload under existing Update ID | Original journal plus immutable conflict evidence; Migration 003 processing account is held | Advance poll safe-ack only after the conflict row is durably verified; keep M003 in review_hold until audited resolution; never overwrite original payload |
| Numeric gap | Later IDs may be journaled but ack cannot cross missing ID | Set `gap_hold`; obtain provider evidence and explicitly adjudicate with an audited operation |

A page-level manifest table is not currently required for the first design: the cursor's exact previous ack plus the unique account-scoped journal keys and a bounded contiguous-range check can reconstruct whether the page prefix is durable. Revisit a manifest only if the real provider response proves pages can be non-repeatable or not reconstructible.

## 6. Ordering and lock protocol

- Poll APIs lock the verified channel account first, then the poll cursor. The combined gap resolver locks account → poll cursor → M003 processing cursor. No code path may lock M003 first and then request the poll cursor.
- Each `record_provider_update` call continues to use Migration 003's provider processing cursor/journal semantics. Do not hold a poll-cursor row lock across a network request.
- Do not acquire the Migration 003 provider processing cursor lock and then later request the poll cursor row in a different code path. Define and test a single order for any transaction that must touch both.
- The poller never calls CRM LLM/Sheet/customer-state logic. It only transports the provider page durably into the journal.
- A separate ordered worker continues to use Migration 003 to claim and dispatch provider updates, then M001/002/004 for the CRM inbox and shared response pipeline.

## 7. Mode and account safety

- Polling and webhook are mutually exclusive for one actual Bale bot account. Before polling, owner-controlled `getWebhookInfo` evidence is required; do not call `deleteWebhook` or change provider state automatically.
- The real Bale Bot API ID from owner-approved `getMe` evidence must match `crm_control.channel_accounts.provider_account_id`. Internal key `bale-primary` belongs in `channel_account_id`; Business_ID `A001` must come from trusted server-side account configuration, never an untrusted body field.
- Token material stays in an approved managed secret path and out of workflow-visible URLs, execution data, logs and GitHub.
- Poller alerts should fire before Bale's documented update-retention window/backlog bound is approached. Monitor oldest unacknowledged update age, highest seen ID, poll cursor gap/review status, lease expiry/reclaims, duplicate replay counts, page size and ack lag.
- No real poll, webhook or message send/receive is permitted until the owner gates are cleared.

## 8. Migration sequence decision required before DDL

Migration 003 and 004 are frozen and CI-green. Migration 005 is reserved for retention policy/purge and remains blocked until the owner approves per-class durations, audit retention, legal holds, conflict disposition and identifier-erasure rules.

Therefore this document treats **Migration 006 as a provisional slot only** for poll acknowledgement state/API. The project must explicitly choose one of these sequence policies before implementation:
1. Keep 005 as retention and implement/apply it first, then 006 polling; or
2. Formally reschedule retention and poll-ack migration numbers together, updating the finite migration manifest and checkpoint before any DDL.

Do not silently use 005 for polling, renumber a frozen migration, or write a migration file until that decision is recorded. The current design can be reviewed without touching the DB or n8n.

**Dependency recommendation (not owner-approved):** prefer option 1, M005 retention/purge followed by M006 poll acknowledgement. The M005 record-class catalogue may predeclare logical keys for `provider_poll_failure_detail` and `provider_poll_operation_audit`; these are policy identifiers, not foreign keys to M006 tables. M006 must verify the corresponding approved active policies before accepting those records. If the owner selects option 2, renumber and update the migration manifest, rollback order, policy references and all handoffs before authoring DDL.

## 9. Acceptance boundary (existing test IDs only)

Implementation rehearsal cases, mapped to existing Phase 1 persistence/ingress gates, should cover:
- first poll baseline and `offset=baseline+1`;
- single-winner poller lease, heartbeat, expiry and stale generation fencing;
- empty page;
- page with 1 and 100 updates;
- partial page journal failure followed by exact replay;
- crash after full journaling but before ack;
- ack transaction timeout and read-after-timeout recovery;
- response-level JSON parse failure, missing/malformed Update ID, unsafe Number precision loss, exact failure replay counter after uncertain commit, poll review_hold, retry_same_offset resolution only after all failures at that offset are resolved, and unchanged safe-ack;
- duplicate Update ID exact replay and changed payload conflict;
- numeric gaps and audited poll gap resolution;
- unsupported known Update type journal-before-ack and unknown event review;
- polling/webhook mode mutual exclusion;
- two independent pollers racing for one bot/account.

Do not create new acceptance IDs or change the fixed 45-scenario register. All tests must use synthetic IDs on an isolated PostgreSQL 17 target; no live Bale bot call.

## 10. Current state

This is a design document only. Migration 006 does not exist. Migration 003/004, `bale_crm 2`, credentials, channel-account rows, `crm_state`, Sheets, Qdrant and provider configuration were not changed by this design. Owner-local Docker rehearsal, real bot/account verification, token rotation, receive-mode approval and Migration 005 policy approval remain release gates.


## 11. Source-review addendum — semantics and cross-cursor safety (2026-11-10)

This review is design-only; no SQL migration, n8n workflow, provider request, credential or live database state was created or changed.

### 11.1 Safe-to-ack watermark is not a completed remote acknowledgement

The column name is now safe_ack_update_id. It means the highest contiguous update whose journal/conflict evidence is durable and therefore safe to confirm on the next getUpdates(offset=safe_ack_update_id+1) request. The provider confirms prior IDs when it receives that later request. A lost response or n8n timeout makes the remote acknowledgement outcome uncertain; retry the same offset and read the local cursor, rather than claiming the provider already acknowledged it.

### 11.2 Durable payload conflicts may be provider-acknowledged

Migration 003 record_provider_update stores the original journal payload and a separate immutable row in provider_update_conflicts, then returns review_required and places the processing cursor in review_hold. Once that transaction commits, the conflicting Update ID is durably represented. The poller may advance the safe-to-ack prefix through it after verifying the conflict row exists; it must not dispatch the event or clear M003's processing hold. The ordered worker may also set review_required for a fully journaled unknown event shape through finalize_provider_update; because the canonical payload is durable, that review state is also provider-ack eligible, while M003 processing remains held. This prevents an exact conflicting replay from permanently pinning the provider's 24-hour/2000-update receive queue. If the conflict transaction outcome is uncertain or the conflict evidence row cannot be verified, do not advance. Do not require a conflict-table row for a different review_required reason such as an unknown event shape; its immutable canonical journal payload is the durable evidence.

### 11.3 Poll gaps and M003 processing gaps must be resolved together

A gap affects both the provider acknowledgement offset and Migration 003's processing-completion cursor. A poll-only resolve_provider_ingress_gap could let the provider forget IDs while M003 still waits forever at the same missing numeric ID. The only supported numeric-gap skip must therefore be one crm_migrator API, executed in one database transaction. It must:

1. Lock the verified account, poll cursor and M003 processing cursor in one documented order; require both cursors to be in the exact expected gap state, with no active poll lease or M003 batch/lease.
2. Require explicit reason, approval reference and evidence of the missing provider range/retention loss; do not infer a gap simply from seeing a later ID.
3. Require every known journal row in the proposed skipped range to be terminal (dispatched or ignored); any received, claimed or review_required row blocks the skip.
4. Invoke the existing M003 resolve_provider_update_hold(..., 'advance_gap', ...) logic inside the same transaction, then advance safe_ack_update_id to the same approved boundary and append a poll-operation audit record.
5. Commit both cursor changes or neither. Do not expose independent poll-only and processing-only gap advancement to the runtime workflow.

Migration 006 must revoke the direct crm_migrator EXECUTE grant on M003 resolve_provider_update_hold(text,text,text,text,numeric,numeric,text,text). Leaving that grant in place would let an operator run advance_gap on M003 alone and bypass the poll safe-ack cursor. Preserve the two non-gap review actions through a new migrator-only wrapper, provisionally resolve_provider_poll_review_event, which accepts only ignore_review_event or accept_original_conflict and delegates to the original M003 audited function. The only path for advance_gap becomes resolve_provider_ingress_gap, which holds locks in account → poll cursor → M003 cursor order, verifies both cursors are in the exact expected gap state with no active leases/batches, checks all known journal rows in the range are terminal, invokes the original M003 gap logic inside the same transaction, advances the poll safe-ack cursor to the same boundary, and appends the poll-side audit record. Both cursor updates and both audit writes commit or roll back together. No runtime role receives any gap-resolution or operator EXECUTE grant.

### 11.4 Explicit bootstrap/cutover baseline

- For a genuinely new, never-consumed provider stream, the approved baseline may be -1, making the first offset 0.
- For an existing bot or a webhook-to-polling cutover, do not assume -1 and do not silently set the baseline to the first event seen. The owner must approve a cutover boundary based on existing M003 journal/cursor evidence and the prior receive mode.
- Bale's documented getWebhookInfo response schema in the reviewed reference lists the current url; it does not document a pending-update count or an acknowledged Update ID. It is therefore not enough by itself to reconstruct the next poll offset.
- A first diagnostic getUpdates call without an offset does not by itself confirm the returned page; confirmation requires a later request whose offset is greater than the update ID. If the owner explicitly approves using the first still-unconfirmed returned Update ID as the cutover boundary, record that decision and initialize both M003 and poll cursors to the exact same baseline before journaling/processing the page. If no pending Update is returned or prior acknowledgement state cannot be established, stop and obtain an explicit owner-selected baseline; never invent it.
- An initialized M003 cursor cannot be silently rebased. Migration 006 must either require both cursors to be provisioned together before any journal row exists, or add a narrowly scoped migrator-only baseline transition API that is blocked after the first journal/batch/poll operation and appends a full audit record.

### 11.5 Page ordering and stale poller behavior

Bale notes that Update IDs can help recover sequence when updates arrive out of order. The adapter must preserve the provider's exact decimal text, validate its numeric form, sort the bounded page numerically for contiguous-prefix calculation, and journal every item; it must not use array position as ordering evidence.

The poll lease generation fences only poll cursor mutations/ack advancement. A poller that loses its lease after fetching a page may still have already journaled some IDs: this is safe because M003's account-scoped Update ID uniqueness and immutable-payload conflict detection make exact retries idempotent. The stale generation must never advance safe_ack_update_id. The next owner reads the unchanged cursor, fetches the same offset and receives duplicate_noop for already stored items. Execute at most one provider page per lease generation; do not issue a second poll request after lease loss.

### 11.6 Receive-mode and backlog boundary

Polling and webhook remain mutually exclusive per bot. Bale's current documentation describes the latest 2000 updates as retained for 24 hours; operational alerts must fire before that receive window is approached. Because the published WebhookInfo schema does not expose a pending count or next offset, any provider-mode cutover must remain owner-controlled and auditable. No getMe, getWebhookInfo, deleteWebhook or getUpdates request has been made.

### 11.7 Additional synthetic rehearsal cases

Before Migration 006 can be frozen, add implementation-rehearsal coverage for: (a) durable review_required conflict with a conflict row can advance poll safe-ack while M003 remains review_hold; (b) the same response with uncertain/absent conflict evidence cannot advance; (c) a page returned out of order advances only its sorted contiguous prefix; (d) an expired stale poll generation can journal idempotent duplicates but cannot advance the cursor; (e) coordinated gap resolution either advances M003+poll cursors atomically or changes neither; and (f) fresh-stream -1 and owner-approved existing-stream cutover baselines are separately validated. These are rehearsal cases, not new acceptance IDs.

**Current decision:** Migration 006 remains provisional and no DDL is authorized. Migration 003/004 and the 45-scenario register remain frozen. Before implementation, the owner must explicitly approve the M005 retention/M006 poll migration sequence and the provider stream bootstrap/cutover baseline.


### 11.8 Lossless Update ID parsing

The public Bale reference describes update_id as an Integer but does not publish an upper bound for that field. User.id and Chat.id are documented as at most 52 bits, but this does not establish the same limit for update_id. The n8n HTTP response must therefore not be allowed to round a large JSON integer through JavaScript Number before the value is stringified. Prefer a lossless JSON parser or retain the HTTP response text and extract/validate the original decimal token. If exact decimal text cannot be preserved, record a protected parse-failure event and hold the page; never write a rounded ID into the provider journal or cursor. Chat/User IDs must likewise be converted to decimal strings immediately after safe parsing.


### 11.9 Protected poll failure ledger and hold behavior

The earlier references to a protected page-failure record are represented by the proposed `provider_poll_failures` table in §2.2. It stores only account scope, request offset, lease generation, page hash, item ordinal, allowlisted failure stage/code and an optional hash of the malformed ID token. It never stores raw page JSON, message text, full request URL, headers or token. Exact retries increment an occurrence counter on the same scoped replay key. A malformed/unrepresentable page sets poll_status=review_hold and leaves safe_ack_update_id unchanged. The initial resolution action is retry_same_offset only: an operator verifies the parser correction and authorizes a retry at the same offset, never an ID skip. Any true numeric-range skip must use the combined M003+poll ingress-gap operation. The API, its audit semantics and the failure ledger's retention remain design prerequisites, not implemented SQL.


## 12. Retention dependency

The proposed `provider_poll_failures` and `provider_poll_operations` are content/diagnostic and audit classes that must be included in Migration 005's owner-approved retention policy. The decision matrix `PHASE1_M005_RETENTION_OWNER_DECISION_MATRIX_2026-11-10.md` also covers M003 journal/conflict payloads, inbound, response, outbox, receipts, identity history and state deltas. No retention duration is assumed. Do not author M006 until the owner has approved the migration sequence and retention matrix.


## 12. Business suspension / channel-account disabled interaction — 2026-11-17 review addendum

The Phase 4 / Business Registry lifecycle review established that the existing M002/M003 channel-account `enabled` flag is the operational admission/send gate. M003 `record_provider_update` rejects a **new** Update when the verified channel account is disabled, while exact duplicate replay remains idempotent. M003 `claim_provider_update_batch` requires an enabled and verified account.

To preserve the same behavior for M006 polling, the final M006 API contract must add these explicit checks:

- `claim_provider_poll_lease`: require an exact `channel_accounts` row that is both `verification_status='verified'` and `enabled=true` before acquiring/renewing the singleton poll lease. A disabled business/channel must not start another provider getUpdates request.
- `heartbeat_provider_poll_lease`: do not extend a poll lease after the account becomes disabled. Return a bounded disabled/stale outcome and leave the generation fenced or allow the lease to expire; do not keep polling a suspended account.
- `advance_provider_poll_safe_ack`: do not advance the safe-ack watermark while the account is disabled. Previously durable journal rows remain safe and will be recognized as exact duplicates after reactivation; withholding the ack preserves unprocessed provider updates during suspension.
- `release_provider_poll_lease`: must remain callable for the exact lease owner/generation after disablement because releasing a lease does not fetch or acknowledge provider data.
- A poll execution that was already in flight when suspension commits may finish its HTTP request, but M003 `record_provider_update` will reject new Update IDs after the account is disabled, and M006 must not advance the ack watermark. The adapter must then stop and release/allow-expiry of the old lease; it must not issue another request.

Do not make `record_provider_poll_failure` require the account to remain enabled if doing so would discard a sanitized failure for a request already issued under a valid lease. It must still enforce exact lease generation, request offset, idempotency and no-ack semantics. Whether failure diagnostics are accepted after a suspension fence is a narrowly scoped policy choice; no raw provider content may be stored.

**Lock order:** preserve the existing M006 order account → poll cursor → M003 processing cursor. Business suspension already locks the channel-account row to set `enabled=false`; any future M006 lease invalidation must acquire the poll cursor after the account row, never the reverse. The Business Registry API must not introduce a poll-cursor → channel-account path.

This is a source/design correction only. M006 remains provisional and has no SQL file; no poll API, provider request, cursor, workflow or account flag was changed.
