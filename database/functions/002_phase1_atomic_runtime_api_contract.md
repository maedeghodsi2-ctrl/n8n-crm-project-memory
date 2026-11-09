# Phase 1 — Atomic PostgreSQL Runtime API Contract v1

Date: 2026-11-09
Status: **Design contract only. No function migration has been applied.**
Target: PostgreSQL 17. The runtime API is the only permitted write boundary for n8n.

Related artifacts:
- `database/migrations/001_phase1_canonical_runtime_schema.sql`
- `database/migrations/001_phase1_canonical_runtime_schema.rollback.sql`
- `PHASE1_POSTGRES_CANONICAL_RUNTIME_SCHEMA_RECONCILIATION_2026-11-09.md`
- `PHASE1_CUSTOMER_STATE_LEGACY_COLUMN_RESOLUTION_2026-11-09.md`

## 1. Non-negotiable invariants

1. **One SQL function call = one database transaction.** n8n must not split BEGIN/COMMIT across nodes.
2. The n8n runtime login is not a table owner and has no direct INSERT/UPDATE/DELETE/DDL privileges. It receives EXECUTE only on approved `SECURITY DEFINER` functions and narrowly scoped read functions.
3. All definer functions are owned by non-login `crm_owner`, schema-qualified internally, and use a fixed safe `search_path` beginning with `pg_catalog`. No dynamic SQL.
4. Every inbound idempotency key is scoped by `business_id + channel + channel_account_id`. Provider message ID alone is not a deduplication key.
5. The server-verified channel-account mapping is checked before a tenant event is accepted. An unknown/disabled/unverified channel account is rejected before any tenant-scoped inbox row is created.
6. Unknown participant identity may be persisted only under a verified channel account, with `customer_id=NULL` and `identity_status='identity_review'`. It never reaches customer-state loading or response generation.
7. A non-NULL inbound `customer_id` must match an exact channel identity row whose status is `verified`.
8. Duplicate same-key/same-hash/same-trusted-conversation-and-user returns `duplicate_noop`; it creates no new inbox row, sequence, pending item, batch, or CRM turn.
9. Same scoped idempotency key with a changed payload hash or trusted conversation/user identity returns `review_required`; the original inbox row is immutable and one conflict record is deduplicated for each distinct conflicting payload/type/identity combination.
10. Four counters stay distinct: conversation received/processed sequence, conversation row_version, lease_generation, and customer_state.state_version.
11. A stale worker cannot heartbeat, complete, or retry a batch after its lease is expired or its generation has been fenced by a newer claim.
12. Outbound intent is persisted before provider I/O. Once send attempt becomes ambiguous, status is `unknown`; the sender must not automatically retry it.
13. Provider acceptance, delivery and read are independent evidence. `delivered_at` and `read_at` never advance `send_status` and are never inferred from acceptance or from each other.
14. A delivery/read receipt arriving before the provider-acceptance response is durably stored as `pending_link`; later acceptance links and applies it.
15. Legacy Customer_State and CRM_Final remain read-only. No migration or function writes a legacy Sheet column.

## 2. Fixed API surface

### 2.1 Trusted inbound acceptance

`crm_runtime.accept_inbound_message(...)`

Inputs:
- trusted tenant/channel/account fields from the server-side channel registry;
- provider-scoped idempotency key;
- separate provider event/update/message/order identifiers and event timestamp;
- conversation ID and platform user ID from the authenticated provider update;
- SHA-256 fingerprint of the minimized canonical payload computed by the trusted ingress adapter before any LLM call;
- minimized canonical JSON payload and optional short-retention payload reference.

The function does **not** accept a caller-supplied Customer_ID. It resolves the exact verified mapping itself from `customer_channel_identities`; the inbound row stores a stable `identity_id` reference, not the mutable verification status as part of the foreign key.

Transaction/lock order:
1. Validate required fields and SHA-256 format.
2. Lock/read the channel account and require enabled + verified.
3. Take a transaction-scoped advisory lock for the scoped idempotency key. Hash collisions only serialize unrelated keys; the unique constraint remains authoritative.
4. Check an existing scoped idempotency row before creating a conversation or incrementing sequence.
5. On exact replay, return `duplicate_noop`.
6. On payload/trusted identity conflict, upsert a deduplicated `inbound_conflicts` diagnostic and return `review_required`; preserve the original event.
7. Resolve the platform identity only from a verified exact mapping. Otherwise keep Customer_ID NULL and mark `identity_review`.
8. Create/lock `conversation_state`, increment its received_sequence once, and insert one immutable inbox row. Increment pending_count only for identity-verified rows eligible for processing.
9. Commit; only after this function returns successfully may the webhook respond 2xx.

Outcomes: `accepted_new`, `identity_review`, `duplicate_noop`, `review_required`.
Untrusted account: permission/validation error → webhook 4xx.
Database/transaction failure: propagate → webhook 5xx.

### 2.2 Conversation claim, read, heartbeat and completion

- `resolve_inbound_identity(inbound_message_id)` — resolve a review row only when an exact verified channel mapping now exists.
- `claim_due_conversation_batch(worker_id, lease_seconds, max_messages)`
- `read_claimed_batch_messages(scope, conversation_id, batch_id, worker_id, lease_generation)`
- `read_response_result_for_active_batch(scope, conversation_id, batch_id, worker_id, lease_generation)`
- `heartbeat_conversation_lease(scope, conversation_id, batch_id, worker_id, lease_generation, lease_seconds)`
- `complete_conversation_batch(scope, conversation_id, batch_id, worker_id, lease_generation)`
- `retry_conversation_batch(scope, conversation_id, batch_id, worker_id, lease_generation, retry_at, error_code)`

Rules:
- Claim one conversation row with `FOR UPDATE SKIP LOCKED`; only one live lease exists per scoped conversation.
- New claim freezes an immutable [first_sequence,last_sequence] range and marks only those inbox rows claimed.
- An expired lease with an active incomplete batch reclaims that **same** batch ID/range and increments lease_generation. It does not create another batch for the same work.
- An explicit retry releases the lease, returns the batch's claimed messages to retry, increments pending_count, and permits a new attempt batch. Therefore different attempts may share a sequence range; the schema intentionally does not enforce unique batch ranges.
- Heartbeat/complete/retry require exact owner, active batch and generation, and a still-live lease. Stale workers receive `stale_lease` and must stop.
- Complete marks only that batch's claimed messages completed, records batch completion, advances processed_sequence through the batch watermark, and clears the active lease.
- The reader function returns only rows in that active batch after validating the exact lease tuple.

### 2.3 Customer state delta commit/replay

`crm_runtime.commit_customer_state_delta(inbound_message_id, expected_state_version, extraction_delta, field_provenance, warnings, candidate_state_document)`

- Customer_ID is derived from the persisted verified inbound row, never supplied independently by the caller.
- Only identity-verified inbound messages are eligible.
- The first call creates exactly one `customer_state_events` row per inbound ID, preserving the original extracted delta/provenance/warnings.
- The function creates an empty state row if none exists, locks it, and compares expected_state_version.
- If versions differ, the event is retained with `merge_status='conflict'`; the projection and state_version do not change.
- A replay may submit a newly merged candidate document against the latest expected version, but the stored extraction_delta/provenance/warnings must exactly match the first attempt. The function cannot replace the original evidence.
- Successful commit updates the projection and increments state_version exactly once, then marks the event committed in the same transaction.
- Replaying a committed inbound returns `duplicate_noop` and never increments the version again.
- Candidate document must be a JSON object; field-specific merge policy remains deterministic adapter logic, not model-authored SQL.

### 2.4 Outbound intent, attempt and provider evidence

- `create_outbound_intent(response_result_id, send_idempotency_key)`
- `claim_outbound_intent(business_id, channel, channel_account_id, worker_id)` — atomically claim the next pending intent in that tenant/channel-account queue.
- `mark_stale_outbound_attempts_unknown(business_id, channel, channel_account_id, attempted_before, limit)` — fail closed when a sender disappears after an attempt has started; this marks unknown and never requeues.
- `record_provider_outcome(business_id, channel, channel_account_id, outbound_intent_id, outcome, provider_message_id, provider_accepted_at, error_code)`
- `record_delivery_receipt(scope, conversation_id, provider_event_key, provider_message_id, receipt_type, provider_event_at, receipt_sha256, receipt_payload)`

Rules:
- Intent creation requires a matching response_result with `result_status='guard_approved'` and exact tenant/channel/account/conversation scope.
- Same send key and same intent content is `duplicate_noop`; same key with changed result/recipient/payload is `review_required`.
- Claim transitions `pending → attempting` and increments attempt_count **before** HTTP. Do not hold a DB transaction open during provider I/O.
- Definite provider rejection is `rejected`; clear positive acknowledgement is `accepted`; timeout/connection ambiguity is `unknown`. `unknown` is not auto-claimable.
- Reconciliation may move `unknown → accepted/rejected` only with provider evidence. Never infer accepted from the n8n HTTP-node execution status alone.
- Bale `message_id` is unique only within a chat. Outbound provider message IDs are unique within `business_id + channel + channel_account_id + conversation_id`; two different conversations may reuse the same numeric ID.
- Delivery/read receipt events are independently idempotent by scoped provider_event_key. Same key with changed receipt hash becomes `review_required`, preserving first receipt.
- If no accepted outbox row matches provider message ID yet, receipt remains `pending_link`. Provider acceptance later links it and applies delivered_at/read_at separately.
- A read receipt does not fabricate delivered_at; a delivered receipt does not fabricate read_at.

## 3. Function ownership and grants

Migration preconditions:
- Non-login `crm_owner` owns the three application schemas and all definer functions.
- Controlled `crm_migrator` may `SET ROLE crm_owner` only during an approved migration.
- Separate `crm_runtime` login has no ownership, DDL, role-management, or direct table-write privileges.
- Runtime receives EXECUTE only on the approved API functions. Read access is via the lease-checked batch-reader and approved customer-state read function.
- No bootstrap superuser credential is used by a message workflow.

All function migrations must:
- `REVOKE ALL ON FUNCTION ... FROM PUBLIC`;
- explicitly grant EXECUTE to `crm_runtime` only after the role exists;
- use `SECURITY DEFINER`, fixed search_path and schema-qualified table references;
- reject malformed or cross-scope IDs with explicit outcomes/errors.

## 4. Required ordering and idempotency

- Inbound lock order: channel_account row → scoped idempotency advisory lock → existing inbound row → conversation_state row.
- Conversation worker lock order: conversation_state row → response_batches row → inbound rows in sequence order.
- State merge lock order: inbound row → customer_state row → customer_state_events row; do not acquire conversation locks from state functions.
- Outbound/receipt reconciliation shares an advisory lock keyed by tenant/channel/account/conversation/provider_message_id before it locks the outbox/receipt rows. Receipt event idempotency remains scoped by tenant/channel/account. This prevents the provider-response and early-receipt paths from racing each other.
- No function performs network calls, LLM calls, Sheets writes, Qdrant writes, or HTTP provider sends.

## 5. Acceptance mapping (existing register only)

No new Phase 1 test IDs are introduced.

| Existing scenario | API evidence required |
|---|---|
| D01 | Atomic inbox transaction creates one accepted row and conversation sequence |
| D06 | Commit-before-ack: 2xx only after acceptance transaction commit; rollback/error yields non-2xx |
| D07 | Exact read-back, same-event duplicate replay is no-op, sequence/pending counts unchanged |
| E06 | Accepted outbox intent survives CRM-side retry without a second sender invocation |
| F02 | Every review/conflict/retry/unknown branch stops before sender unless explicit Guard-approved intent exists |
| G01 | Synthetic identity only, one committed state/event through isolated adapter |
| G02 | Read-back and duplicate retry prove one event and one state_version increment |
| G03 | Rollback removes only synthetic test objects/data and main workflow remains inactive/unpublished |

## 6. Known design decisions still requiring implementation validation

1. The current normalized-file SHA-256 values are populated and re-verified: 001 = `650049acae5b11dadaa72acbed77264f858b6e8836997a9ca5625d9208ad38ee`; 002 = `c8092a2f6aa3bc102164cc6c10af64b15908eea27c6057480fbc8bf5b798e328`. Any future edit requires recalculation.
2. Run DDL/function migrations on a disposable PostgreSQL 17 database and rehearse rollback before any non-synthetic target.
3. Confirm provider-specific semantics for idempotency keys, accepted response, webhook auth, message IDs, delivery and read receipts. Do not assume Telegram semantics for Bale.
4. Confirm safe retention/partitioning and privacy deletion policy for canonical_payload, response_text, message_payload and receipt_payload.
5. Review that candidate_state_document merge is always produced by deterministic, provenance-aware merge code; never let the LLM submit a full authoritative snapshot.
6. Define the exact exception-to-HTTP mapping in the webhook adapter; unexpected SQL errors must not return a false 2xx.
7. The current n8n main workflow still uses immediate acknowledgement and remains inactive/unpublished; it must not be registered/live until D01/D06/D07 and the provider gates pass.

## 7. Explicit non-claims

This contract is not SQL execution evidence. No PostgreSQL function, grant, role, workflow, customer record, Google Sheet, Qdrant collection or provider state was changed by creating this document.


## Implementation addendum — draft function migration 002

The concrete SQL draft in `database/migrations/002_phase1_atomic_runtime_functions.sql` refines the contract above:

- The implemented API currently has 16 functions: fourteen write/coordination/recovery boundaries plus two lease-checked reader functions.
- `commit_response_result` is required before a batch can be completed. A result is immutable per batch; changed replays are recorded in `response_result_conflicts`.
- `commit_customer_state_delta` and `read_customer_state_for_inbound` require `inbound_message_id + response_batch_id + worker_id + lease_generation`; both validate the active, unexpired lease and the message's batch sequence range.
- The lock order for state work is now conversation row → batch row → inbound row → customer_state row → state event. This fences stale workers before they can write customer state.
- `create_outbound_intent` now takes only `response_result_id + send_idempotency_key`. It derives the recipient from verified inbound rows in that result's batch and uses the stored Guard-approved response payload. It does not accept a caller-selected recipient or arbitrary replacement message body.
- The schema enforces at most one outbound intent per response result. Reuse of a result or send key with different content is written to `outbound_intent_conflicts`.
- Outbox `send_status` is acceptance-only (`pending/attempting/accepted/rejected/unknown/cancelled`); delivery/read are independent timestamps. Receipts have their own inbox and changed-event diagnostics.
- Channel-account verification reads use a row-share lock so concurrent account disable/revocation cannot race the acceptance check. Verified identity status participates in the inbound composite FK.
- Conversation completion refuses to advance the processed watermark until a response_result row has been committed. Explicit retry creates a fresh attempt batch; expired lease recovery reclaims the same active batch and advances the fencing generation.

The API is still a draft pending PostgreSQL 17 parser/server validation, transaction/concurrency tests and rollback rehearsal. No SQL was executed.


### Canonical signature update

The concrete SQL is authoritative for the current draft signatures:
- `commit_response_result` takes the exact business/channel/account/conversation, batch ID, worker ID, lease generation, final result status, response text/payload and Guard decision.
- `create_outbound_intent` takes only `response_result_id` and `send_idempotency_key`. It derives recipient and approved response body from the persisted result's exact batch. Do not use the earlier illustrative wider argument list in §2.4 as an implemented signature.
- `read_customer_state_for_inbound` takes inbound ID, batch ID, worker ID and lease generation.
- `commit_customer_state_delta` takes inbound ID, batch ID, worker ID, generation, expected state version, original extraction delta/provenance/warnings and deterministic candidate state document.


### Identity review and strict conversation ordering

The SQL function migration includes `resolve_inbound_identity(inbound_message_id)`. It never accepts a caller-supplied Customer_ID: it reads the inbound row's trusted tenant/channel/account/platform-user scope and resolves only an exact `verification_status='verified'` mapping. On success it requeues that same inbound row and increments the conversation's pending counter once. Repeating the resolution is a no-op.

Batch claims are contiguous from `processed_sequence + 1`. A prior `identity_review`/noneligible sequence blocks later messages in the same conversation; the worker may not jump the watermark over it. Once the verified mapping is available, resolve the earlier row and the ordered prefix becomes claimable. An unexplained sequence gap fails closed.


### SQL implementation details added after the contract freeze

- The SQL migration includes `resolve_inbound_identity(inbound_message_id)`. It only requeues a reviewed inbound if the already-registered exact platform identity is now verified; the function never accepts a Customer_ID supplied by n8n.
- New batches are limited to a contiguous prefix beginning at `processed_sequence + 1`. A noneligible earlier message blocks later sequences; the system must resolve or explicitly triage that message rather than skip it.
- Exact customer-state and Guard-result commit replays return `duplicate_noop` even after the original batch lease is completed. The immutable committed versions/results remain the source of truth.
- The rollback-only smoke script contains a post-rollback read-only assertion over all tenant runtime tables. This is a draft test script, not execution evidence.


### SQL implementation details added after the contract freeze

- The SQL migration includes `resolve_inbound_identity(inbound_message_id)`. It only requeues a reviewed inbound if the already-registered exact platform identity is now verified; the function never accepts a Customer_ID supplied by n8n.
- New batches are limited to a contiguous prefix beginning at `processed_sequence + 1`. A noneligible earlier message blocks later sequences; the system must resolve or explicitly triage that message rather than skip it.
- Exact customer-state and Guard-result commit replays return `duplicate_noop` even after the original batch lease is completed. The immutable committed versions/results remain the source of truth.
- The rollback-only smoke script contains a post-rollback read-only assertion over all tenant runtime tables. This is a draft test script, not execution evidence.


### Outbox recovery completion

The first draft had a recovery gap: claiming required an intent ID, so a replacement worker could not discover pending intents after losing the create-intent response; and an attempt could remain `attempting` forever after a process crash. The API now:
- claims the next pending intent by trusted tenant/channel/account scope with `FOR UPDATE SKIP LOCKED`, persists `attempting` before provider I/O, and returns the full send payload;
- changes stale `attempting` rows to `unknown` after a caller-defined cutoff; it never resets them to pending or automatically resends;
- exposes the already-persisted Guard result under the new active batch lease so a replacement worker can recover the exact response and finish intent creation without regenerating content.

These functions require a bounded periodic sweeper in n8n. Provider-specific reconciliation remains a separate adapter decision; an unknown outcome stays non-sendable until authoritative provider evidence resolves it.


## Additional second-pass corrections — debounce and outbound destination

- Quiet-window/max-wait timestamps are maintained through inbound acceptance, identity resolution, claim, completion and retry. A conversation has a first-pending and last-pending timestamp; next-attempt time is the earlier of `last_pending_at + quiet_window` and `first_pending_at + max_wait`, then bounded by any per-message retry deadline.
- Candidate values (1.5-second quiet window, 4-second max wait) are not hard-coded defaults. The schema requires an explicit channel-account configuration; the rollback-only fixture sets both to zero so it does not sleep.
- A send target is the provider conversation/chat endpoint, not the individual sender's platform user ID. The outbox field is `recipient_endpoint_id`, derived from the batch's trusted `conversation_id`. The channel adapter owns any provider-specific transformation of that endpoint into the provider's send request. For Bale private chat this must be grounded in the inbound chat/conversation field, not `from.id`.
- Completion/retry must update exactly the full contiguous batch range; any row-count mismatch aborts the transaction rather than allowing the processed watermark to jump.
- Provider-native ordering remains an unresolved channel adapter gate. Database received_sequence alone orders commit arrival, not provider event order. Do not claim strict provider-order preservation until Bale's update_id semantics and the required account-level gap/reorder handling are verified.


## Second-pass integrity and recovery refinements

- **Identity binding:** `customer_channel_identities.identity_id` is a stable immutable mapping reference. `inbound_messages.identity_id` references that mapping plus tenant/channel/account/platform-user/customer scope. `verification_status` is deliberately excluded from the FK, so an identity can be revoked after historical messages reference it. State reads, state commits, Guard approval, outbox creation and outbound claim re-check that the current mapping remains verified. A revoked mapping therefore blocks further customer-specific processing/sending without rewriting the historical inbound evidence.
- **No silent CRM skips:** batch completion requires one terminal `customer_state_events` record for every inbound in its frozen sequence range, with status `committed` or `no_change`. This applies even when the final response is review_required/rejected/failed. A missing or unresolved state event cannot advance the conversation watermark.
- **Stable retry watermark:** the unique conversation/first/last-sequence constraint permits only one batch row for a frozen range. A retry re-claims the same batch ID and exact range; later messages stay queued for the next batch. Exact replay of a completed or scheduled-retry transition returns `duplicate_noop` after a lost database response.
- **Retry bound:** the channel-account row must specify `max_processing_attempts`. Once the full batch reaches the limit, it is dead-lettered as a unit and later sequence numbers remain blocked pending operator action. Lease reclaim does not increment the message processing-attempt count.
- **Provider outcome scope:** `record_provider_outcome` requires explicit Business_ID, Channel and Channel_Account_ID together with the outbound intent ID; an intent UUID alone is not a sufficient API scope.
- **Account disablement:** disabled accounts cannot accept new inbound events, open new batches or begin new sends. Previously committed exact inbound duplicates can still be acknowledged idempotently; an already-active batch can be recovered/completed; provider outcomes and receipts can still be recorded. Outbound claim stays blocked until the account is enabled again.
- **Destination:** `recipient_endpoint_id` is derived from the trusted conversation/chat endpoint, not the sender's `platform_user_id`. The Bale adapter must map this canonical endpoint to the provider request field using an actual sanitized update example before any send is enabled.

## Remaining release blockers (not SQL parser failures)

- The actual Bale provider ordering/update semantics have not been verified. Database `received_sequence` is transaction-commit arrival order; it is not a claim that out-of-order provider updates are reordered correctly.
- `retention_until` is stored, but automated payload purge/deletion and response/receipt/conflict-retention jobs are not implemented. Do not ingest real customer content until retention periods and deletion behavior are selected and tested.
- The current smoke script is a rollback-only fixture; it is not PostgreSQL execution evidence. The local tool environment has no `psql`, `postgres`, `pg_ctl` or PostgreSQL parser package.


## Identity history and revocation policy

`customer_channel_identities` is a history table, not an updatable one-row alias map. Every binding has its own stable `identity_id`; the partial unique index permits only one currently verified binding for a given tenant/channel/account/platform-user scope. A revoked/reviewed mapping remains in history and inbound rows continue referencing its original `identity_id`. A newly approved mapping is inserted as a new row with a new ID.

No old inbound message is silently reassigned when a new Customer_ID mapping appears. A revoked historical inbound fails the current-identity checks and cannot enter state processing or sending. The current package does **not** yet provide an operator-authorized rebind/requeue function for that case. Do not solve it with direct table writes; identity reassignment of a queued historical event is a separate controlled review operation and a remaining release blocker.

New and retry batch claims lock the channel-account policy row and the currently verified identity rows before changing message/batch state. A revoked mapping therefore blocks claim/reclaim; a concurrent revocation waits for the short claim transaction to finish. Outbound claim likewise locks and rechecks current mappings before switching an outbox row to `attempting`.


## Queue fairness and bounded recovery

- `max_processing_attempts` limits deliberate batch retries. `max_lease_reclaims` independently limits Worker-crash recoveries; lease reclaim does not increment the message processing-attempt count. Once exhausted, the full frozen range is dead-lettered, unsent child intents are cancelled, the lease generation advances, and later sequence numbers remain blocked.
- A pending outbound intent whose parent completed batch has a revoked/currently unverified participant is skipped by the queue candidate selector. It remains pending and is not marked attempting; unrelated eligible conversations can continue.
- Runtime grants enumerate each of the 16 function signatures explicitly. New future functions receive no runtime EXECUTE grant by default.


## Final second-pass decision notes — 2026-11-09

- `commit_response_result` uses the lock order `conversation_state → response_batches → response_results`. Exact replay or changed-result conflict is permitted only for the current active lease generation or the exact worker/generation that completed the batch. Stale generations are fenced before returning result data or writing conflict evidence.
- `commit_customer_state_delta` terminal replay applies the same conversation/batch/worker-generation fence before returning `duplicate_noop` or recording changed-extraction conflict evidence.
- `retry_conversation_batch` is only for processing failure before a final result exists. Once `response_results` has a row, the function returns `response_result_already_finalized`; recovery must re-read that immutable result, create/replay its outbox intent if Guard-approved, and complete the same batch.
- `commit_response_result` rejects `failed` as a terminal status. Failed extraction/response work is represented by bounded retry/dead-letter, not by completing and consuming the user message.
- A customer-state candidate identical to the current projection is journaled as `no_change`, even when the extraction delta is non-empty; State_Version advances only when the projection changes.
- Bale outbound provider message ID has one owner within Business_ID/Channel/Channel_Account_ID/Conversation_ID. The same numeric message ID may exist in a different chat. A second intent in the same chat attempting to claim the ID receives `review_required` and cannot overwrite the first mapping.
- A provider `read` receipt proves that delivery occurred. When read arrives before acceptance, it remains `pending_link`; once accepted, both read and delivered timestamps are populated. When it arrives after acceptance, both timestamps are applied in one transaction.

### Operator and provider boundaries not implemented here

The package intentionally does not invent or auto-resolve human decisions. It has no operator-facing API yet to approve a new identity binding, rebind a historical inbound, adjudicate inbound conflicts, release a dead-lettered sequence, or consume/resolve a `review_required` result. These are pre-live gates, not permission to write tables directly.

The webhook adapter is trusted code: it must bind each request to a verified provider account using server-side route/credential context. Business_ID, Channel_Account_ID, platform-user ID and conversation destination must not be trusted merely because they appear in the webhook body.

## Final consistency addendum — 2026-11-09

- create_outbound_intent checks for an existing intent before rejecting a closed batch. Exact replay remains duplicate_noop after completion; creation of a new intent is limited to a claimed/processing batch.
- retry_conversation_batch returns response_result_already_finalized when an immutable result exists. The worker must re-read the saved result, replay/create its matching outbox intent where permitted, and complete the same batch.
- Failed extraction/composition/Guard work is not a terminal response-result status. The result API permits guard_approved, review_required and rejected only; transient failure uses bounded retry and eventual dead-letter.
- Database constraints mirror runtime state transitions: active leases require heartbeat; active batches require worker/generation/claim time; attempted send states require attempted_at; accepted requires provider message ID and accepted timestamp; read requires accepted and delivered evidence.
- A matching existing Outbox intent replays idempotently even after batch completion. A changed intent is recorded as conflict; no second intent is created.
- A candidate Customer_State projection identical to the current state is journaled as no_change, even when extraction evidence is non-empty. State_Version changes only when the persisted projection changes.


## Current validation status — 2026-11-09

The final byte-normalized SHA-256 values are populated and independently verified after re-fetching both files. The hash routine was checked against the standard SHA256("test") vector. Structural crosswalk confirms 17 tables/17 reverse-order drops and 16 function definitions/16 rollback signatures/16 explicit runtime grants. Lexical delimiter checks show balanced quote/comment/dollar blocks and parentheses.

This does **not** establish PostgreSQL 17 parser acceptance. No PostgreSQL server/parser is available in this environment; migrations and rollback scripts remain unexecuted. No live database, workflow, Sheet, Qdrant or provider state was changed.


## Bale provider-contract reconciliation — 2026-11-09

- The official Bale Bot API documents `Update.update_id` as unique and increasing, and explicitly calls out duplicate suppression and recovery from out-of-order updates. Preserve this as a provider cursor/order key; do not confuse it with the database commit-arrival `received_sequence`.
- The official Bale API documents `Message.message_id` as unique within the chat. Accordingly, outbox message-ID uniqueness, locks and receipt-to-outbox matching include `conversation_id`. The provider event/update key remains unique within the channel account.
- The current published `setWebhook` method documents a URL parameter but no `secret_token` or Telegram-compatible secret header. Do not assume Telegram webhook authentication semantics. Treat an opaque webhook path as endpoint obscurity only, not cryptographic authentication.
- Published Update types do not establish Bale delivery/read receipts. Do not enable receipt processing for Bale without an authoritative provider contract/example.
- Provider ordering/gap handling, retry semantics, bot identity, and the exact webhook authentication mechanism remain channel-adapter gates. Unsupported update types must still advance/participate in the account-level update cursor; dropping them before durable ingress can create apparent sequence gaps.

Official reference: https://docs.bale.ai/ (Bot API overview, Update, Message, setWebhook, getMe and sendMessage sections).

### Receipt referential integrity after chat-scoped ID reconciliation

- `outbound_delivery_receipts.conversation_id` references the canonical `conversation_state` key.
- The outbox exposes a composite key including `outbound_intent_id + business_id + channel + channel_account_id + conversation_id`; the receipt foreign key uses all five fields. A receipt cannot reference an intent belonging to another chat even through direct table-level mistakes.
- `provider_event_key` remains unique within the channel account. Message-ID lookup/uniqueness and advisory locks additionally include conversation_id because Bale message IDs are only chat-scoped.


Provider-global update ordering is not implemented by the current 001/002 API. Bale's account-level `update_id` requires a distinct durable provider transport journal/cursor as proposed in `PHASE1_BALE_UPDATE_ORDERING_POLICY_2026-11-09.md`; the per-conversation `received_sequence` remains local commit-arrival order. Do not claim cross-chat provider ordering until migration 003 and its gap/reorder tests pass.


The account-level provider cursor/journal/batch API is not in this 002 contract. Its proposed future interface is documented separately at `database/functions/003_provider_update_ordering_api_contract.md`; migration 003 is not executable or present yet.
