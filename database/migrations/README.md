- `PHASE1_M005_RETENTION_OWNER_DECISION_MATRIX_2026-11-10.md` — owner approval matrix for every content/audit retention class; no durations prefilled.
- `PHASE1_BALE_POLL_ACK_CURSOR_006_SOURCE_REVIEW_2026-11-10.md` — provisional safe-ack, durable conflict, cross-cursor gap and poll-failure source review.
- `PHASE1_BALE_POLL_ADAPTER_N8N_WORKFLOW_DESIGN_2026-11-10.md` — separate inactive receive-only n8n workflow architecture; not implemented.

## Current V1 addition — 004a Business Registry

The source sequence is 001 → 002 → 003 → 004 → **004a_business_registry**. Migration 004a adds the Business Registry identity root, direct tenant-root foreign keys, the identity_operations composite scope foreign key, count-only reconciliation preflight and Business/Channel active-state fencing. The four foreign keys are NOT VALID for legacy rows but enforce new/updated rows; validate only after the authoritative Business_ID import manifest is reconciled.

Migration 004a inserts no real Business_ID and exposes no normal lifecycle write API. M005 still owns the retained lifecycle event ledger, Business/Platform retention namespaces, first-platform policy bootstrap and ordinary lifecycle APIs. The existing unmanifested `005_phase1_provider_update_poll_state.sql` and rollback files are **excluded**, remain untouched, and are not the planned retention M005.

---

# Phase 1 — Canonical PostgreSQL migration package

**Status: SQL draft, validated in isolated CI only. No migration has been applied to live `crm_state`. PostgreSQL 17.11 sequential apply/smoke/rollback and Migration 004 two-session concurrency have passed in ephemeral GitHub Actions services.**

## Files

| File | Purpose |
|---|---|
| `001_phase1_canonical_runtime_schema.sql` | Canonical relational schema (17 tables) |
| `001_phase1_canonical_runtime_schema.rollback.sql` | Reverse dependency-order schema rollback |
| `002_phase1_atomic_runtime_functions.sql` | Atomic runtime API (16 SECURITY DEFINER functions) |
| `002_phase1_atomic_runtime_functions.rollback.sql` | Removes only the 16 functions and migration ledger row |
| `003_phase1_provider_update_ordering.sql` | Account-level provider update journal, numeric cursor, leases and conflict/operator APIs (design draft) |
| `003_phase1_provider_update_ordering.rollback.sql` | Reverse-order rollback for migration 003 |
| `004_phase1_identity_lifecycle.sql` | Audited identity provision/verify/reject/revoke/rebind, one-current-binding constraint and ingress lock-order correction |
| `004_phase1_identity_lifecycle.rollback.sql` | Restores the baseline inbound API and removes migration 004 additions; refuses rollback while identity audit rows or rejected/revoked/superseded mappings remain |
| `../tests/003_phase1_provider_update_ordering_smoke.sql` | Rollback-only provider-ordering fixture; PASS in aggregate PostgreSQL 17.11 CI run `42887460253` |

Detailed contracts:
- `database/functions/002_phase1_atomic_runtime_api_contract.md`
- `PHASE1_POSTGRES_CANONICAL_RUNTIME_SCHEMA_RECONCILIATION_2026-11-09.md`
- `PHASE1_CUSTOMER_STATE_LEGACY_COLUMN_RESOLUTION_2026-11-09.md`
- `database/functions/003_provider_update_ordering_api_contract.md`
- `PHASE1_BALE_PROVIDER_RECEIVE_MODE_DECISION_2026-11-10.md`
- `PHASE1_IDENTITY_LIFECYCLE_AND_RETENTION_DESIGN_2026-11-09.md`
- `database/functions/004_identity_lifecycle_api_contract.md`
- `database/tests/004_phase1_identity_lifecycle_concurrency_runbook.md`
- `database/tests/004_phase1_identity_lifecycle_concurrency_ci.py` (executed by the ephemeral two-session CI job)
- `PHASE1_BALE_POLL_ACK_CURSOR_006_DESIGN_2026-11-10.md` (design only; Migration 006 number provisional, no DDL)
- `PHASE1_BALE_N8N_DURABLE_INGRESS_ADAPTER_CONTRACT_2026-11-09.md`

## Canonical data model

- `crm_control.channel_accounts`: trusted business/channel/account registry.
- `crm_identity.customer_channel_identities`: immutable versioned binding history from platform participant → canonical Customer_ID; each mapping has a stable `identity_id`, with at most one currently verified mapping per provider participant.
- `crm_runtime.inbound_messages`: the single durable inbox and sequence-bearing event record.
- `crm_runtime.conversation_state`: the single conversation sequencing/lease/fencing row.
- `crm_runtime.inbound_conflicts`: deduplicated inbound payload/identity conflict evidence.
- `crm_runtime.response_batches`, `response_results`, `response_result_conflicts`: batch execution and immutable Guard result.
- `crm_runtime.customer_state`, `customer_state_events`: versioned projection and durable extraction-delta evidence.
- `crm_runtime.outbound_outbox`, `outbound_intent_conflicts`: one send intent per Guard result plus changed-key diagnostics.
- `crm_runtime.outbound_delivery_receipts`, `outbound_receipt_conflicts`: separate provider delivery/read receipt inbox and conflict evidence.
- `crm_runtime.coordinator_events`: safe operational transition evidence.
- Migration 003 adds `provider_update_cursors`, `provider_update_batches`, `provider_update_journal`, `provider_update_conflicts`, and `provider_update_operations`. This account-level transport journal is distinct from the CRM's per-conversation sequence.

There is one inbox (not a parallel `inbound_events` table) and one conversation lease row (not a second `conversation_leases` table).

## Atomic API

Migrations 001+002 define these 16 CRM runtime functions:
1. `accept_inbound_message`
2. `resolve_inbound_identity`
3. `claim_due_conversation_batch`
4. `read_claimed_batch_messages`
5. `read_customer_state_for_inbound`
6. `read_response_result_for_active_batch`
7. `heartbeat_conversation_lease`
8. `complete_conversation_batch`
9. `retry_conversation_batch`
10. `commit_customer_state_delta`
11. `commit_response_result`
12. `create_outbound_intent`
13. `claim_outbound_intent`
14. `mark_stale_outbound_attempts_unknown`
15. `record_provider_outcome`
16. `record_delivery_receipt`

Important boundaries:
- One function call is one transaction; n8n never opens a transaction across multiple nodes.
- The inbound function validates the verified/enabled channel account, applies scoped idempotency, resolves only an exact verified identity mapping, and commits before webhook 2xx. Unmapped identity is isolated; `resolve_inbound_identity` only requeues after the exact mapping becomes verified.
- Migration 003 provides a separate provider-account cursor/journal. Its numeric Update ID cursor holds later IDs behind gaps, preserves account-level order across chats, and records known ignored/unknown event classes before acknowledgement.
- Batch claims are strictly contiguous from the next unprocessed sequence. Unresolved/noneligible prior messages block later messages instead of allowing a sequence watermark jump.
- A stale worker is fenced by active batch ID, worker ID, lease generation and lease expiry. A retried frozen range reuses its batch ID; it does not absorb newer messages. A replacement worker can read the immutable stored Guard result; pending outbound intents can be claimed by queue scope, and abandoned `attempting` rows age to `unknown` without automatic resend. State reads/commits require the same lease tuple.
- State delta evidence is stored once per inbound. State version uses compare-and-swap; conflict replay retains the original extraction evidence.
- A single Guard result can produce at most one outbound intent. The outbound destination is the trusted conversation/chat endpoint (`recipient_endpoint_id`), not the message sender's `platform_user_id`.
- `send_status` tracks provider acceptance only. `delivered_at` and `read_at` are separate evidence timestamps and do not imply each other.
- Early delivery/read receipts remain pending and are linked when provider acceptance arrives. Conflicting receipt and intent keys are retained in their own conflict journals.
- Runtime has EXECUTE-only access to the API; no direct table DML or DDL. The migration requires pre-provisioned non-login `crm_owner`, controlled `crm_migrator`, and separate least-privilege `crm_runtime`.

## Migration 003 — provider transport API

Migration 003 adds ten functions beyond the 16 CRM runtime functions listed above:

1. `initialize_provider_update_cursor` — controlled provisioning/baseline API; `crm_migrator` only.
2. `record_provider_update` — durable, account-scoped provider Update journal acceptance; `crm_runtime`.
3. `claim_provider_update_batch` — claim the next contiguous account-level Update ID range; `crm_runtime`.
4. `read_claimed_provider_updates` — read the exact frozen range in numeric Update ID order; `crm_runtime`.
5. `heartbeat_provider_update_batch` — extend the matching provider-worker lease; `crm_runtime`.
6. `finalize_provider_update` — mark one journal event dispatched/ignored or hold for review; `crm_runtime`.
7. `complete_provider_update_batch` — advance the account cursor only after the full contiguous range is terminal; `crm_runtime`.
8. `retry_provider_update_batch` — retry the same frozen range with a new fencing generation; `crm_runtime`.
9. `resolve_provider_update_hold` — audited gap/conflict/ignored-event operator decision; `crm_migrator` only.
10. `release_provider_update_dead_letter` — audited same-batch dead-letter release after review disposition; `crm_migrator` only.

Seven functions receive exact EXECUTE grants to `crm_runtime`; three operator/provisioning functions receive exact grants to `crm_migrator`. No direct table DML is granted to the workflow role. Migration 003 is a design draft until PostgreSQL 17 apply, rollback and concurrency rehearsal pass on an approved disposable target.

## Migration 004 — identity lifecycle API

Normalized checksum: `db7d87d53c93724dc2314b9c6bb29c8d45ef9d7af5ff4236ebb43573c5be37d7`. The file defines ten SECURITY DEFINER functions (nine new identity helper/operator/list functions plus a replacement of `accept_inbound_message`); all ten use fixed `search_path`.

Migration 004 extends the one canonical identity map:
- The canonical current-verified partial unique index from Migration 001 remains in force; Migration 004 does not create a duplicate.
- A new partial unique index limits each participant to one open unverified/review candidate.
- Identity operations are audited with actor role, reason, evidence, approval and idempotency.
- Controlled provision/verify/reject/revoke/rebind APIs are granted to `crm_migrator`, not the workflow runtime.
- A bounded read-only API lists unresolved identity-review inbound IDs.
- Inbound acceptance is replaced with the same signature/result contract and now takes the same participant advisory lock as identity operators before delivery-idempotency, conversation, identity and insert work. This closes the new-conversation/rebind race.
- Revoke/rebind block while pending or pre-verification identity-review messages remain for that provider participant; they also wait for any active response batch whose frozen sequence range includes that identity, even if its message rows are already marked completed.
- The pending-work helper locks identity before outbox. Matching unsent `pending` intents are cancelled atomically during revoke/rebind and the count is stored in the audited result; `attempting`/`unknown` provider sends block until reconciled.

Rejecting an identity candidate does not dispose its earlier identity-review inbound messages; those remain sequence-blocking until a separately approved disposition policy is implemented. See `database/functions/004_identity_lifecycle_api_contract.md` for exact API inputs/outcomes and this boundary.

Migration 004 does not set retention durations or implement purge. Retention is a separate release gate; no duration is invented. Migration 004 remains a draft until static review and PostgreSQL 17 execution pass.

## Synthetic smoke scripts

`database/tests/002_phase1_atomic_runtime_api_smoke.sql` is a transaction-wrapped, rollback-only fixture. It maps to existing acceptance scenarios and passed in isolated PostgreSQL 17.11 CI run `42832849433` (not run on the owner's local Docker). It covers inbound deduplication/conflicts, lease/state commit and replay, immutable Guard-result recovery, one outbound intent, pending-queue claim, abandoned-attempt-to-unknown recovery, early read receipt followed by acceptance, independent delivery receipt, and late identity resolution. It rolls back all fixture writes, then opens a second read-only transaction to assert that no synthetic tenant rows remain. Its SQL assertions cannot prove the webhook's actual HTTP 2xx/5xx behavior; that remains an n8n integration requirement.

`database/tests/003_phase1_provider_update_ordering_smoke.sql` is a separate rollback-only fixture with 67 assertions for baseline, out-of-order gaps, duplicates, changed-payload conflicts, hold/reclaim fencing and exact CRM dispatch linkage. It passed in isolated PostgreSQL 17.11 CI run `42832849433` (not run on the owner's local Docker). Migration 003 two-session concurrency A–E also passed in run `42846452845`.

`database/tests/004_phase1_identity_lifecycle_concurrency_runbook.md` is a two-session runbook for inbound-vs-rebind ordering and concurrent provision idempotency. It is **NOT EXECUTED**.

`database/tests/004_phase1_identity_lifecycle_smoke.sql` is a rollback-only fixture with 38 source-level `RAISE EXCEPTION` assertions for unknown identity review, provisioning, verification/rejection, idempotency, late resolution, revoke/rebind blocking for queued/unresolved messages, completed messages inside an open batch, attempting/unknown outbound holds and pending-intent cancellation on both revoke and rebind, historical binding preservation, uniqueness and role-grant checks. It passed in isolated PostgreSQL 17.11 CI run `42832849433` (not run on the owner's local Docker).

## Explicitly excluded

- No database login roles, passwords, n8n credentials, provider tokens or secrets are created or stored.
- No live or synthetic database was changed.
- No Google Sheets import or write-back. The legacy Customer_State and CRM_Final tabs remain read-only.
- No Qdrant changes, workflow edits, provider HTTP calls, webhook registration, sender activation or publication.
- No provider-specific behavior is inferred from Telegram; Bale acceptance, authentication, idempotency and receipt semantics remain to be verified.

## Mandatory review and validation gates

1. The normalized-file SHA-256 values were re-fetched and verified against the standard SHA256("test") vector: 001 = `612c6dd617aca0fc2f63825557e2b49854d0cd50eccffa688c23611f51fdf941`; 002 = `f037aaeb75b667ce7956e7a903512f59af529ce7d270991b47ad97ef7307e350`; 003 = `2f1274866f61b02a90362bf83fe3a21d9300f832b130887e76b9208f0c8b0295`; 004 = `db7d87d53c93724dc2314b9c6bb29c8d45ef9d7af5ff4236ebb43573c5be37d7`. Recompute after any byte-level edit.
2. Verify roles exist and `crm_migrator` may `SET ROLE crm_owner`; confirm `crm_runtime` has no table, schema-owner, role-management or DDL privileges.
3. Run migrations 001→002→003→004 on a separately approved disposable PostgreSQL 17 database and validate all constraints/functions. A static delimiter scan is not a PostgreSQL parser check.
4. Run rollbacks 004→003→002→001 against the same disposable database and verify all introduced objects and migration ledger rows are gone.
5. Exercise registered D01/D06/D07, E06, F02 and G01–G03 only when their prerequisites are met; do not add IDs or rerun green candidate suites.
6. Review retention and deletion for canonical inbound payload, response payload, message payload, receipt payload and conflict evidence.
7. Verify Bale bot/account identity and actual provider webhook/auth/acceptance/receipt semantics before live registration.
8. Keep `bale_crm 2` inactive/unpublished and the current `onReceived` immediate-ack webhook unregistered until migration 003, the durable journal commit-before-ack receiver, and the ordered worker pass their registered integration gates.

## Checksum and rollback policy

The embedded checksum for migration 004 and the three earlier normalized sentinels are verified against the values listed above. A checksum match proves file integrity only; it does not prove PostgreSQL parser acceptance or runtime correctness. Do not use `DROP SCHEMA ... CASCADE`. Stop all callers, retain any required synthetic evidence, validate the target identity, and only then use the matching rollback.


Debounce values are mandatory per channel account and have no default; the documented 1.5-second quiet window / 4-second max-wait are simulation candidates only. Outbound destination is derived from the conversation endpoint, not the sender user ID. Bale's account-level Update ID ordering is represented by migration 003; it is still a design draft pending PostgreSQL execution and provider cutover proof. The CRM `received_sequence` remains per-conversation database commit-arrival order, not the provider's global sequence.


Second-pass guarantees now in the draft:
- Identity revocation is possible after historical inbound messages exist; current verification is rechecked on CRM read/commit, Guard approval, outbox creation and sender queue claim.
- All batch completions require a terminal customer-state event for each inbound; Guard-approved batches additionally require exactly one outbox intent.
- Retry preserves the exact original batch ID/range; completed/retry transitions are idempotent after lost DB responses.
- `record_provider_outcome` is explicitly tenant/channel/account scoped.
- Existing accepted batches can be reclaimed after account disablement, but no new inbound/new batch/new sender attempt can start while disabled.

Provider-order handling is now drafted in migration 003, but remains unexecuted. Before live use, execute/validate it and implement payload/response/receipt/conflict retention and purge. Both SQL smoke fixtures are still NOT EXECUTED.


Identity history is append-preserving: reassigning a platform user means revoking the old mapping and inserting a new mapping with a new identity_id. Historical inbound messages are not silently moved to the new Customer_ID. There is not yet an operator-authorized historical-inbound rebind/requeue API; do not use direct table updates as a workaround. Treat this as a release blocker where reassignment or revocation occurs before CRM state commit.


Further second-pass protections:
- Each channel account must explicitly set both `max_processing_attempts` and `max_lease_reclaims`; processing Retry and Worker-crash reclaim are bounded independently.
- Claim/reclaim takes a share lock on the channel policy row and current verified identity rows. New/retry batch claims do not process a participant whose current mapping has been revoked.
- Outbound queue selection skips intents whose completed batch contains a revoked/unverified identity, so one held conversation does not stall unrelated sendable conversations in the same channel account. The blocked intent remains pending and cannot be sent.
- Runtime `EXECUTE` privileges are granted on the 16 exact function signatures only; broad `GRANT EXECUTE ON ALL FUNCTIONS` is not used.
- A changed Guard-result replay after completion is retained in the result-conflict journal; exact replay remains `duplicate_noop`.
- A new identity binding does not automatically rebind earlier inbound messages. A privileged operator rebind/requeue operation is not included yet; that scenario remains a release blocker.


## Final second-pass consistency addendum — 2026-11-09

- The canonical schema is 17 tables. Its rollback drops exactly those 17 tables in reverse dependency order.
- The runtime migration defines 16 functions. The matching rollback drops exactly 16 signatures, and the migration grants EXECUTE on exactly those 16 signatures; no blanket future-function grant is used.
- Failed processing is not a terminal response-result status. The API accepts only `guard_approved`, `review_required`, or `rejected`; transient processing failure uses `retry_conversation_batch`. Once an immutable result exists, the batch must recover through that result/outbox and cannot re-enter processing Retry.
- Customer State only increments `State_Version` when the candidate projection changes. A non-empty extraction that leaves the projection unchanged is journaled as `no_change`.
- Bale `message_id` is unique within a chat. Outbox uniqueness and receipt linking are scoped by business/channel/channel-account/conversation; the same numeric ID may be reused in another chat. Provider update/event keys remain account-scoped.
- A read receipt is also delivery evidence. The outbox constraint requires `delivered_at` whenever `read_at` is set; this applies whether the read receipt arrives before or after provider acceptance.
- The rollback-only smoke file contains tests for these boundaries, immutable result conflicts after completion, identity revocation/reassignment, bounded retries, frozen sequence ranges, bounded lease reclaim and receipt-before-accept ordering. It is **not executed**.

## Remaining live-release gates

1. PostgreSQL 17 server/parser execution and rollback rehearsal on a separately approved disposable database.
2. Privileged operator APIs/process for identity-map verification/revocation, historical identity rebind, inbound conflict review, `review_required` results and dead-letter resolution. Current runtime functions deliberately fail closed rather than infer operator decisions.
3. Provider-specific Bale authentication, bot/account mapping, event ordering, chat destination, idempotency, send acceptance and delivery/read receipt semantics verified from sanitized real provider contract/examples.
4. Automated retention/deletion for inbound canonical payload, response payload, outbound payload, receipt payload and conflict evidence. `retention_until` alone does not enforce deletion.
5. Trusted ingress adapter must resolve Business_ID/channel-account from authenticated server-side routing/credential context. Never accept tenant or recipient IDs directly from untrusted webhook body fields.

## Final consistency addendum — 2026-11-09

The schema and runtime API also enforce these state invariants:

- Conversation leases require a heartbeat; active response batches require a worker ID, lease generation and claim timestamp.
- Outbound attempting/accepted/rejected/unknown states require an attempt timestamp. Accepted requires provider message ID and acceptance timestamp. Delivered/read timestamps require acceptance, and read implies delivered.
- A read receipt is delivery evidence even when the receipt arrives before provider acceptance; it remains pending_link until acceptance, then both timestamps are recorded.
- Provider message ID is unique per business/channel/channel-account. Reuse by another outbound intent returns review_required.
- A matching existing outbox intent can be replayed as duplicate_noop after batch completion. Only a new intent is prohibited on a closed batch.
- Retry is rejected after an immutable response result exists; recovery must reuse that result/outbox.
- A candidate customer-state document identical to the current projection is journaled as no_change and does not increment State_Version.

The synthetic smoke script has assertions for these cases; it has not been executed.


## Current second-pass checkpoint — 2026-11-09

Current migration hashes were recomputed with a SHA-256 implementation checked against the standard `SHA256("test")` vector, and each stored value was independently re-fetched and verified by restoring its sentinel to 64 zeroes:

- 001 schema: `612c6dd617aca0fc2f63825557e2b49854d0cd50eccffa688c23611f51fdf941`
- 002 functions: `f037aaeb75b667ce7956e7a903512f59af529ce7d270991b47ad97ef7307e350`

Latest static crosswalk:
- 17 CREATE TABLE definitions ↔ 17 exact table drops.
- 16 function definitions ↔ 16 exact rollback signatures ↔ 16 explicit runtime EXECUTE grants.
- 16/16 functions are SECURITY DEFINER with the fixed search_path.
- The SQL lexical scan found balanced parentheses, quotes, comments and dollar-quoted blocks; the smoke script has one rollback-only fixture transaction followed by a separate read-only cleanup transaction.

Still not validated: PostgreSQL 17 parsing, applying DDL, invoking functions, concurrency, deadlock behavior or rollbacks. The files remain design drafts only.


## Bale adapter contract notes

- Keep the provider's monotonically increasing `update_id` separate from the database `received_sequence`; an account-level cursor/reorder-and-gap policy is required before claiming strict provider order.
- Bale `message_id` is chat-scoped, not bot-account-scoped. The receipt API therefore requires `conversation_id` and links only inside that chat.
- The currently published Bale `setWebhook` docs expose the URL setting but do not document a `secret_token` or Telegram-compatible secret header. Never infer Telegram webhook authentication or receipt semantics for Bale.
- Bale delivery/read receipt processing is not enabled until provider documentation or controlled sanitized examples establish its event type and identifiers.
- Reference: https://docs.bale.ai/.


The receipt table also has a composite foreign key to the canonical conversation and to the exact outbox intent **including conversation_id**. This prevents a pending or applied receipt from being attached to an outbound intent in a different chat, independently of the API's scoped lookup logic.


The account-level provider transport journal/cursor and gap policy are now defined in migration 003 as design-draft objects; they are not installed in any database.


Provider event ordering API contract: `database/functions/003_provider_update_ordering_api_contract.md`. These functions remain unavailable at runtime until migration 003 is applied and validated on an approved disposable PostgreSQL 17 target.


## Migration 003 — provider update ordering (third-pass review, 2026-11-09)

The account-level provider update journal/cursor is now present as a design-draft migration, with matching rollback and rollback-only smoke fixture:

- `003_phase1_provider_update_ordering.sql`
- `003_phase1_provider_update_ordering.rollback.sql`
- `../tests/003_phase1_provider_update_ordering_smoke.sql`
- API contract: `../functions/003_provider_update_ordering_api_contract.md`

Normalized SHA-256 for migration 003: `2f1274866f61b02a90362bf83fe3a21d9300f832b130887e76b9208f0c8b0295` (replace the ledger digest with 64 zeroes before hashing the complete UTF-8 file).

Static review: 5 tables ↔ 5 rollback drops; 9 functions ↔ 9 rollback signatures ↔ 9 explicit grants (7 runtime and 2 migrator); all 9 functions use SECURITY DEFINER and fixed `pg_catalog, crm_control, crm_runtime` search_path. Lexical quote/comment/dollar-block/parenthesis scan is balanced. The rollback-only smoke contains 67 exception assertions after the latest fencing additions; no SQL was run.

Third-pass protections: account-level provider cursor remains distinct from per-chat CRM sequence; duplicate-payload conflict fences an in-flight worker even after the original event is terminal; `review_required` immediately fences the worker; read/heartbeat/finalize/complete reject a held cursor; dispatch validates the full provider-to-inbox identity tuple; single-event adjudication does not release a dead-lettered active batch.

**Still design/static only.** No PostgreSQL 17 parser, apply, rollback, runtime-function, HTTP acknowledgement, or concurrency test has been performed. Do not apply to live `crm_state`. A separately approved disposable PostgreSQL 17 target and write scope are still required.


## Final reclaim-state correction — 2026-11-09

A further edge-case review found that `accept_original_conflict` intentionally resets a nonterminal journal item from `review_required` to `received`, but the existing-batch reclaim path did not restore that item to `claimed`. Migration 003 now reclaims every nonterminal journal row (`received` or prior `claimed`) inside the exact frozen batch before returning the new worker lease. Terminal `dispatched`/`ignored` rows remain terminal and are not reprocessed. This preserves the same batch ID/range and makes the next finalize valid only for the new fencing generation.

The rollback-only smoke now tests both payload-conflict shapes: (a) a changed replay after the original item was dispatched, and (b) a changed replay while a later item is still nonterminal. Both fence the old worker; the latter verifies audited resolution, same-batch reclaim, re-claim of the row, and successful later processing. It also asserts that `review_required` finalization fences the worker.

Final normalized migration 003 SHA-256: `2f1274866f61b02a90362bf83fe3a21d9300f832b130887e76b9208f0c8b0295`. Static crosswalk after this correction: five tables/five rollback drops; ten functions/ten rollback signatures/ten explicit grants; ten fixed-search-path SECURITY DEFINER functions; 67 smoke `RAISE EXCEPTION` assertions; lexical delimiter checks balanced. PostgreSQL parser/apply/rollback/concurrency execution remains NOT RUN.


### Migration 003 second-pass correction — 2026-11-09

A static review found that `resolve_provider_update_hold` did not explicitly reject a NULL `p_action`. Because SQL three-valued logic can make `NULL NOT IN (...)` evaluate to NULL, the validation IF could be bypassed and the call could fall through to the gap-advance branch. Migration 003 now explicitly checks `p_action IS NULL`, and the rollback-only smoke fixture includes a negative assertion that the NULL action is rejected without moving the cursor or recording a gap advance. This is a source-level correction only; the fixture remains unexecuted.

Updated normalized SHA-256 for migration 003: `2f1274866f61b02a90362bf83fe3a21d9300f832b130887e76b9208f0c8b0295`.


### Provider API null-argument validation — 2026-11-09

The next static pass found SQL three-valued-logic gaps in the provider worker API: NULL p_outcome in finalize_provider_update, and NULL duration/range parameters in claim_provider_update_batch and heartbeat_provider_update_batch. These are now rejected explicitly with SQLSTATE 22023 before any row mutation. The provider-ordering rollback-only smoke fixture asserts all four rejection paths and verifies that neither the cursor, active lease, journal row nor provider batch is changed. The earlier explicit NULL-action rejection in resolve_provider_update_hold remains covered.

Updated normalized migration 003 SHA-256: `2f1274866f61b02a90362bf83fe3a21d9300f832b130887e76b9208f0c8b0295`.


## Current provider API hardening and sandbox package — 2026-11-09

Migration 003 now explicitly rejects NULL `p_action`, NULL `p_outcome`, NULL `p_lease_seconds`, NULL `p_max_updates`, and NULL `p_gap_wait_seconds` before state changes. The rollback-only provider smoke fixture contains 67 `RAISE EXCEPTION` assertions, including negative tests for each nullable input class and state-preservation checks. Latest normalized SHA-256: `2f1274866f61b02a90362bf83fe3a21d9300f832b130887e76b9208f0c8b0295`.

Disposable execution package: `database/sandbox/` pins the image to PostgreSQL 17.11, binds only `127.0.0.1:55432`, stores database data in container-local tmpfs, creates sandbox-only NOLOGIN roles, and includes guarded apply/smoke/rollback/stop scripts. The bounded two-session test procedure is `database/tests/003_phase1_provider_update_ordering_concurrency_runbook.md`. These files are preparation only; no container or SQL has been executed from this authoring session.


## Fifth-pass provider-operator API — 2026-11-09

Migration 003 now defines ten provider API functions with ten matching rollback signatures and ten exact grants (seven runtime, three privileged operator/provisioning). The added `release_provider_update_dead_letter` function requeues only the exact active dead-lettered batch; it requires a verified/enabled account, cleared worker lease, complete journal range and no `review_required` rows. It resets retry/reclaim counters only with a recorded operator reason/approval reference, increments the cursor fence, and writes a `dead_letter_released` audit operation. The rollback-only smoke fixture now covers a blocked release before conflict adjudication, audited acceptance of the immutable original payload, same-batch release/reclaim under a newer lease generation and completion through update 107. The fixture contains 67 `RAISE EXCEPTION` assertions and remains NOT RUN.

Latest normalized Migration 003 SHA-256: `2f1274866f61b02a90362bf83fe3a21d9300f832b130887e76b9208f0c8b0295`.


## Fifth-pass current provider API and recovery package — 2026-11-09

Current Migration 003 has ten provider functions with ten matching rollback signatures and ten exact grants (seven runtime, three `crm_migrator` only). The new operator-only `release_provider_update_dead_letter` API requires a verified/enabled account, the cursor held on the exact active batch, cleared lease, complete journal range, and zero unresolved `review_required` events. It records reason and approval reference, previous counters/error, and resets bounded retry/reclaim counters only as an explicit audited release of the same batch/range under a new fencing generation. The updated rollback-only provider smoke has 67 assertions and now verifies the blocked-review and same-batch dead-letter recovery path. It remains unexecuted.

Latest normalized Migration 003 SHA-256: `2f1274866f61b02a90362bf83fe3a21d9300f832b130887e76b9208f0c8b0295`.


The dead-letter release response field is `cursor_fence_generation`: it reports the cursor generation immediately after the operator release. The next provider worker claim increments it again for its new lease. Latest normalized Migration 003 checksum: `2f1274866f61b02a90362bf83fe3a21d9300f832b130887e76b9208f0c8b0295`.

## Automated validation

`.github/workflows/phase1-postgres-validation.yml` runs the four migrations, the 002/003/004 rollback-only smoke fixtures and reverse rollback against an ephemeral PostgreSQL 17.11 service on relevant pushes/PRs. It also validates normalized UTF-8 migration checksums. Run `42832849433` on commit `ff4347a1196e782da8b0e2588e2b7d6702c05dc9` passed checksum validation, apply 001–004, smoke 002/003/004 and reverse rollback 004→001. A separate ephemeral two-session job in run `42845176747` on commit `e2a81db1023c31e2199ccc7da96d508de8` also passed scenarios A/B/C/D1/D2 for identity/ingress/outbox ordering. Detailed concurrency report: `PHASE1_IDENTITY_CONCURRENCY_CI_VALIDATION_2026-11-10.md`. Migration 003 provider-ordering concurrency and local Windows PowerShell scripts remain NOT RUN.

## Provisional Bale polling extension

`PHASE1_BALE_POLL_ACK_CURSOR_006_DESIGN_2026-11-10.md` defines a separate provider polling acknowledgement cursor and singleton poller lease. It explicitly does not change Migration 003's processing cursor. Migration 005 remains reserved for retention; Migration 006 is a provisional future slot and no SQL file exists yet. The migration sequence must be approved before any DDL.

## Latest aggregate validation — 2026-11-10

The current source package (Migration 004 checksum `db7d87d53c93724dc2314b9c6bb29c8d45ef9d7af5ff4236ebb43573c5be37d7`) passed aggregate GitHub Actions run [42887460253](https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/actions/runs/42887460253), commit `f60ccc7a629f22cc22d89e2649dd6503ee19b073`:
- PostgreSQL 17.11 apply 001→004, smoke 002/003/004 and reverse rollback 004→001: PASS.
- Two-session M004 identity/ingress/outbox A/B/C/D1/D2 and M003 provider-ordering A–E: PASS.
- Windows PowerShell 5.1 syntax plus PowerShell 5.1/7 checksum preflight: PASS.

The Windows job did not start Docker Compose. Owner-local Windows Docker rehearsal remains open; nothing was applied to live `crm_state`. See `PHASE1_POSTGRES_17_CI_VALIDATION_2026-11-10.md` for the full run/job IDs.
