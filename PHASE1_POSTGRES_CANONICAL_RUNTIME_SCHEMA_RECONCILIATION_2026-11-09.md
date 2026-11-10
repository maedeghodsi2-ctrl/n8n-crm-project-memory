# Phase 1 — PostgreSQL Canonical Runtime Schema Reconciliation v1
Date: 2026-11-09
Status: **Architecture reconciliation proposal only. No SQL/DDL, roles, functions, tables, indexes, rows or workflow changes have been applied.**

## 1. Purpose

Reconcile the three overlapping design artifacts into one authoritative runtime model before any migration is written:

- `CONVERSATION_COORDINATOR_POSTGRES_CONTRACT_V1_2026-11-06.md`
- `PHASE1_POSTGRES_PERSISTENCE_BOUNDARY_ALIGNMENT_2026-11-08.md`
- `PHASE1_BALE_DURABLE_INBOX_OUTBOX_DESIGN_2026-11-09.md`

The earlier drafts overlap in two places: two inbox table names (`inbound_messages` and `inbound_events`) and two conversation-lock structures (`conversation_state` and `conversation_leases`). Creating both would duplicate authoritative state and make idempotency/lease behavior ambiguous.

This reconciliation selects one logical object per responsibility. It is a proposed baseline, not owner approval for DDL or writes.

## 2. Canonical decisions in this reconciliation

### 2.1 One inbound inbox: `crm_runtime.inbound_messages`

Keep the coordinator contract's `inbound_messages` as the one durable inbox table. Extend it with the fields and semantics from the Bale-specific `inbound_events` proposal:

- primary event/message row ID;
- trusted `business_id`, `channel`, `channel_account_id`;
- `provider_event_key` / adapter `idempotency_key`;
- `provider_update_id`, `provider_message_id`, `provider_order_key`, `provider_event_at`;
- `conversation_id`, `platform_user_id`, nullable canonical `customer_id` while unresolved;
- canonical/minimized event payload, SHA-256 payload fingerprint and optional short-retention payload reference;
- monotonic per-conversation `received_sequence`;
- unified processing status, attempt/retry metadata and retention metadata.

Do **not** create a second `inbound_events` table. The canonical inbox row is simultaneously the immutable accepted provider event and the queue member consumed by the conversation coordinator.

Unique idempotency scope: `(business_id, channel, channel_account_id, idempotency_key)`. Do not deduplicate by provider message ID alone unless Bale's event/message semantics establish that it is a stable unique delivery key. Keep provider update/event ID and provider message ID as separate evidence.

Required duplicate semantics:
- same scoped key + same trusted payload hash → return `duplicate_noop`; no second row, sequence, pending count, batch or CRM turn;
- same scoped key + different hash or conflicting trusted identity → `review_required`; preserve the first accepted event and append/reuse one deduplicated conflict diagnostic; do not advance customer state;
- unknown/ambiguous participant identity → persist to inbox with `identity_review` only after the receiving channel account/tenant itself has been authenticated and trusted;
- unknown/disabled receiving account or untrusted tenant binding → reject before accepting a tenant-scoped event.

### 2.2 One conversation lock: `crm_runtime.conversation_state`

Keep the coordinator's `conversation_state` as the sole conversation sequencing and lease row. It already carries:

- scoped conversation identity;
- received/processed sequence watermarks and pending count;
- active batch reference;
- lease owner, expiry, heartbeat and monotonic lease generation;
- coordinator `row_version`.

Do **not** create a second `conversation_leases` table for the same lock. A separate lease table is unnecessary while one lease per scoped conversation is the agreed model. If a future measured need requires multiple independently leased resources per conversation, that is a new architecture decision, not part of this Phase 1 migration.

Important: `conversation_state.row_version`, `lease_generation`, received sequence and CRM `customer_state.state_version` are four distinct counters and must never be substituted for one another.

### 2.3 Keep coordinator batches/results distinct from provider delivery

Retain:
- `crm_runtime.response_batches`: immutable sequence watermark and worker claim lifecycle;
- `crm_runtime.response_results`: one Guard-approved/review/rejected computed response per immutable batch; this is **not** a sender queue;
- `crm_runtime.coordinator_events`: optional append-only operational transitions (claim, heartbeat, retry, reclaim, completion, dead-letter), without raw message contents or secrets.

Add:
- `crm_runtime.outbound_outbox`: one persisted provider-send intent per stable response/send idempotency key, created only after the final Guard approves the response.

The response result says what the CRM intended/approved to say. The outbox says what must be sent and what the provider confirmed. Never infer send acceptance from a response result or an HTTP node execution.

Outbox status lifecycle:
`pending → claimed → attempting → accepted | rejected | unknown`, with later independent `delivered`, `read`, or `cancelled` transitions as evidence allows.

On an ambiguous network outcome after an attempt, persist `unknown` and do not blindly resend. E06 must prove that CRM persistence recovery after provider acceptance does not invoke the sender a second time.

### 2.4 Keep customer-state versioning separate

Use a dedicated canonical customer projection, provisionally `crm_runtime.customer_state`, keyed by the approved business-scoped canonical customer identity, not a raw provider user/chat ID.

- `state_version` advances exactly once for each committed state delta.
- `state_document` is a versioned JSONB projection of the approved logical Customer_State contract.
- Customer identity scope must support multiple provider channel identities linked to one canonical customer only after verified linking.
- Never use the conversation sequence, conversation `row_version`, or lease generation as the CRM `state_version`.

Use `crm_runtime.customer_state_events` as the append-only logical event/delta journal:
- one durable logical journal entry associated with the unique accepted inbound row;
- extraction delta, field provenance, warnings and diagnostics retained before merge/conflict decisions;
- expected and committed state versions and merge status;
- unique inbound reference so replay does not append the same logical event a second time.

A retry after successful state commit reads the original event and returns `duplicate_noop`. A state-version conflict preserves the original delta, re-reads the latest projection, re-applies the same stored delta deterministically, then attempts the conditional commit once under the approved replay policy.

### 2.5 Conflict journal

Use `crm_runtime.inbound_conflicts` (or an equivalently normalized, unique diagnostic relation) for a changed payload or trusted identity under an already accepted scoped idempotency key.

Unique diagnostic identity: `(inbound_message_id, conflicting_payload_hash_sha256)`. Replaying the same conflict must not create duplicate conflict rows. Preserve the first accepted event as immutable.

## 3. Proposed object inventory after reconciliation

| Schema | Object | Responsibility |
|---|---|---|
| `crm_control` | `channel_accounts` | Server-trusted account → business/channel mapping; verified provider account ID and credential reference (not token) |
| `crm_identity` | `customer_channel_identities` | Scoped provider participant → canonical Customer_ID mapping and verification state |
| `crm_runtime` | `conversation_state` | One scoped conversation sequence/lease/fencing record |
| `crm_runtime` | `inbound_messages` | Single authoritative durable provider inbox and batch member |
| `crm_runtime` | `inbound_conflicts` | Deduplicated changed-payload/identity diagnostics |
| `crm_runtime` | `response_batches` | Immutable processing watermark ranges |
| `crm_runtime` | `response_results` | Guard-approved computed output; not a sender queue |
| `crm_runtime` | `customer_state` | Canonical versioned customer snapshot |
| `crm_runtime` | `customer_state_events` | Append-only inbound extraction delta/provenance journal |
| `crm_runtime` | `outbound_outbox` | Durable outbound intent and provider-acceptance lifecycle |
| `crm_runtime` | `coordinator_events` | Optional safe operational transition journal |

This inventory removes the duplicate `inbound_events` and `conversation_leases` proposals. It does not yet determine every SQL column/type, FK, index, enum/check constraint, retention interval or function signature.

## 4. Atomic function boundaries

Each boundary must be one PostgreSQL function or one single-statement transaction invoked by one n8n Postgres node. Never distribute BEGIN/COMMIT across multiple n8n nodes.

1. **`accept_inbound_message`** — verify trusted channel account; resolve canonical scoped conversation; lock conversation row; insert once under scoped idempotency; compare payload hash on conflict; assign monotonic received sequence only for a new row; update pending/batch schedule; commit; then and only then return HTTP 2xx.
2. **`claim_due_conversation_batch`** — `FOR UPDATE SKIP LOCKED`; freeze watermark and immutable sequence range; increment fencing generation; claim/reclaim the same uncompleted batch without duplicating its events.
3. **`heartbeat_conversation_lease`** — renew only matching conversation, batch, worker and generation; stale worker must stop.
4. **`commit_customer_state_delta`** — append/verify one event per inbound; perform duplicate/hash/version checks; atomically update projection and event committed version; on version conflict preserve delta for explicit replay.
5. **`create_outbound_intent`** — persist one Guard-approved outbox command under stable send idempotency before provider I/O.
6. **`claim_outbound_intent`** — claim and mark the exact intent attempting before HTTP.
7. **`record_provider_outcome`** — persist accepted/rejected/unknown and provider evidence. Retry policy must distinguish definite rejection from ambiguous acceptance.
8. **`record_delivery_receipt`** — persist delivery/read evidence separately from accepted.

## 5. Commit-before-ack webhook contract

The current Bale Webhook is confirmed as POST at:
`/webhook/bale-crm-inbound-7c249380f5a5cbe4872cae0f34f64bc1`

It currently uses `responseMode=onReceived` and acknowledges immediately, before persistence. This must not be used for live Bale registration.

Target sequence:
1. validate request/account and create minimized canonical envelope;
2. compute trusted SHA-256 hash before any LLM call;
3. execute `accept_inbound_message`;
4. map `accepted_new` and `duplicate_noop` to HTTP 2xx only after transaction commit;
5. map untrusted/disabled account to a deliberate 4xx; database/transaction failure to 5xx so provider retry can occur;
6. never let an unknown participant reach Customer_State loading; preserve it as identity review after trusted account acceptance.

Only after this boundary is tested should Webhook response mode move from `onReceived` to `responseNode` (or a proven equivalent response-at-last-node setting).

## 6. Identity and source contracts still blocked

These are not resolved by table naming:

1. Actual Bale provider bot/account identity has not yet been verified. `channel_account_id=bale-primary` is provisional.
2. Trusted business/customer bridge `Business_ID + Channel + Channel_Account_ID + Platform_User_ID → Customer_ID` has no approved operational source. Current main path still uses `A001` and first-match `User_ID` lookup; do not treat it as the canonical identity source.
3. Canonical Customer_ID uniqueness scope and cross-channel account-link policy require an owner-approved source. Unknown/ambiguous mappings must stop before customer state load.
4. The legacy Sheets tabs do not have Business_ID, Channel, Channel_Account_ID or canonical Customer_ID fields. Do not infer them from User_ID or username.

## 7. Physical Customer_State and event-source contract — logical decision resolved

The owner-approved logical contract is in `PHASE1_CUSTOMER_STATE_LEGACY_COLUMN_RESOLUTION_2026-11-09.md`. C01/C02/C04 no longer require another owner/Gemini decision; their registered implementation/acceptance evidence remains separate.

- **Nine duplicate pairs:** equal/single-populated text/status values may be mapped; conflicts are preserved as raw positional variants and quarantined; valid same-semantic timestamps use the latest value; AC/AX maximum is a legacy counter only and never PostgreSQL State_Version.
- **AD/BD/BE:** AD stays raw/unmapped; BD is not consent; BE is not Opt_Out. Only typed `Automation_State.opt_out` is a hard suppression; missing/null remains unknown and proactive outreach stays fail-closed. `contact_preference` is separate.
- **Legacy Sheets:** `Customer_State` and `CRM_Final` remain read-only. No duplicate physical Sheet column is overwritten and no live Sheet write precedence is inferred.
- **Canonical event store:** PostgreSQL `inbound_messages` is the durable accepted-event inbox; `customer_state_events` is the append-only extraction/state-delta journal; `response_results` stores Guard outcomes; `outbound_outbox` stores send intent/provider outcome. `CRM_Final` is not the canonical event ledger.
- **Physical evidence limitation:** the supplied 58-position map and limited sample are not a fresh all-row Google Sheets audit. That limitation does not block the PostgreSQL-first logical runtime because the legacy tabs are read-only; any future import must preserve original cells positionally and quarantine conflicts.

The remaining database/source blockers are not duplicate-column policy questions: actual Bale bot/account identity and trusted route; canonical Customer_ID source for explicit manual mapping; PostgreSQL 17 apply/rollback and persistent acceptance; least-privilege runtime role/credential; retention durations/legal hold/disposition (Migration 005); and explicit synthetic sandbox approval.

## 8. Role and credential separation

- Existing `crm_app` / credential `CRM PostgreSQL - Local` is the bootstrap superuser. It is only for isolated administration/migration after approval; never use it in routine customer workflow executions.
- Create a non-login schema owner/migration role or a separately controlled migrator, and a dedicated least-privilege `crm_runtime` login.
- Prefer runtime access through narrowly scoped `SECURITY DEFINER` functions with a fixed safe `search_path`, explicit input validation and no dynamic SQL. Grant only required EXECUTE and minimal read access; no arbitrary DDL, role creation or broad schema ownership.
- The n8n credential list currently exposes only `CRM PostgreSQL - Local` for this database; no `crm_runtime` credential was found.
- Do not put secrets in workflow JSON, URLs, execution data, GitHub or this document. The Bale token is currently literal in the main workflow's HTTP Request URL parameter and remains a release blocker for wider rollout.

## 9. Readiness and permitted next work

Confirmed:
- PostgreSQL 17.11 is healthy in Docker; database `crm_state`; network is internal-only; persistent volume remains in place.
- n8n credential `CRM PostgreSQL - Local` completed read-only SELECT in execution 4664; execution 4665 confirmed its connected role is superuser.
- n8n main workflow after the Bale adapter work: 79 nodes, version `29891f5a-6702-43e5-a485-e6567da7a465`, inactive/unpublished.
- Synthetic public POST test: execution 4689 confirms webhook-test URL/body parsing. Controlled synthetic manual execution 4690 reached the normalizer; group payload yielded 0 outputs as designed. No downstream CRM/LLM/sender node ran.
- The current public request test was made from the owner's Windows host; Bale-side connectivity and webhook verification contract are not yet independently proven.

Not done:
- No PostgreSQL DDL, roles, functions, tables, indexes, data rows or transactional tests.
- No Sheets writes, Qdrant writes, Bale webhook registration, private-message real bot test, outbound send, activation or publication.
- No main workflow graph mutation during these ingress tests.

### Next steps (dependency-ordered, bounded)
1. Obtain the owner decision on the canonical identity source and Customer_ID scope.
2. Obtain the owner decision on C01/C02/C04 physical field/event semantics, or explicitly approve a PostgreSQL-first runtime where the ambiguous legacy Sheet fields are not written during Phase 1.
3. Freeze a single versioned SQL migration/rollback specification using the one-inbox/one-lease model above; this document is not SQL and is not approval to apply it.
4. Approve isolated synthetic database target/write scope.
5. Create separate migration/runtime roles and a new n8n runtime credential. Keep `crm_app` out of normal workflows.
6. Implement the atomic acceptance/state/outbox functions and then make webhook response wait for committed acceptance.
7. Run only registered D01/D06/D07, E06, F02 and G01–G03 when prerequisites are satisfied. Do not add IDs or repeat green candidates.
8. Verify Bale bot account identity and provider-specific registration/verification contract; only then register setWebhook and test owner-controlled private inbound and outbound separately.
9. Keep main `bale_crm 2` inactive/unpublished until every gate has passed and explicit release approval is given.

## 10. Explicit non-claims

This is architecture reconciliation only. It does not claim the live database was inspected for table absence in this session, it does not prove any transaction/locking behavior, and it does not authorize SQL execution, Sheets changes, live provider traffic, or publication.


## Addendum — Customer_State legacy field ambiguity resolved (2026-11-09)

The exact resolver and evidence are in [PHASE1_CUSTOMER_STATE_LEGACY_COLUMN_RESOLUTION_2026-11-09.md](PHASE1_CUSTOMER_STATE_LEGACY_COLUMN_RESOLUTION_2026-11-09.md). The earlier C01/C02/C04 physical ambiguity is no longer a request for another Gemini audit.

Working implementation contract:
- Google Sheets Customer_State and CRM_Final are legacy read-only sources. PostgreSQL is the single operational writer/source after migration. No duplicate physical Sheet column is written.
- All nine duplicate pairs have deterministic rules. Text/status duplicates: equal or one populated value may be mapped; conflicting values are preserved in raw positional evidence and quarantined with no canonical winner. Same-semantic timestamps use the latest valid timestamp. AC/AX may yield a maximum numeric legacy memory counter, never State_Version.
- AD is raw/unmapped; BD is not consent; BE is not Opt_Out. BE is a suspected AW timestamp alias only when equal to AW in the same row. Structured Automation_State.opt_out and contact_preference remain distinct typed fields; missing/null opt_out is unknown.
- CRM_Final is not repurposed as a canonical event log. PostgreSQL inbound_messages, customer_state_events and outbound_outbox are the source of truth for events and delivery lifecycle.
- No all-row live Sheet read is claimed. The contract is intentionally fail-closed when legacy copies conflict, so the unavailable all-row writer history no longer blocks the Phase 1 PostgreSQL runtime model.
- A local deterministic resolver check passed 14/14 assertions. Registered C01/C02/C04 still require the bounded implementation/acceptance checks in Spec 119; no new test IDs were added.

## Addendum — concrete migration, atomic API and rollback package drafted (2026-11-09)

The prior architecture reconciliation is now represented by a versioned SQL package in GitHub:

- `database/migrations/001_phase1_canonical_runtime_schema.sql`
- `database/migrations/001_phase1_canonical_runtime_schema.rollback.sql`
- `database/migrations/002_phase1_atomic_runtime_functions.sql`
- `database/migrations/002_phase1_atomic_runtime_functions.rollback.sql`
- `database/functions/002_phase1_atomic_runtime_api_contract.md`
- `database/tests/002_phase1_atomic_runtime_api_smoke.sql`
- package guide: `database/migrations/README.md`

Current draft inventory:
- 17 schema tables, including one inbox, one conversation lease/sequence record, versioned customer state + event journal, immutable response results, outbox intent, separate receipt inbox and conflict journals.
- 16 SECURITY DEFINER functions, all with fixed `search_path`: inbound acceptance, verified identity resolution, contiguous batch claim/read, lease heartbeat, batch complete/retry, lease-fenced customer-state read/commit, immutable Guard-result commit, one-intent-per-result creation, outbound attempt claim, provider outcome record and delivery/read receipt record.
- Explicit reverse-order rollback files cover all 17 tables and all 16 function signatures. The smoke script is transaction-wrapped, rolls back synthetic writes, and then performs a read-only cleanup assertion.

Important implementation refinements:
- Batch claims start only at `processed_sequence + 1` and take a contiguous prefix. An earlier unresolved/noneligible identity row blocks later sequence processing rather than allowing a watermark jump. `resolve_inbound_identity` requeues only after an exact verified channel identity mapping exists; it does not accept a caller-supplied Customer_ID.
- Worker reads and state commits require the active batch, worker ID, unexpired lease and current fencing generation.
- Exact customer-state and Guard-result commit replays return `duplicate_noop` even after the lease is complete.
- Outbound recipient is derived from verified inbound rows for the Guard-approved response result. The provider acceptance state is separate from delivered/read evidence; early receipts remain pending until a matching provider acceptance is recorded.
- A Guard result is immutable per batch; a changed replay is preserved in a result conflict journal. A changed send/receipt idempotency key has its own conflict journal.

## Static validation boundary — superseded by the latest read-back below

A read-back of the current GitHub files passed these static checks:
- 16/16 created tables have a corresponding rollback drop; no extra/missing table drops.
- 16/16 function signatures have corresponding rollback entries; no extra/missing function signatures.
- All 16 functions use `SECURITY DEFINER` and the fixed `pg_catalog, crm_control, crm_identity, crm_runtime` search path.
- Lexical scan reported balanced parentheses and quotes/dollar-quoted blocks, with one BEGIN/COMMIT pair in each migration/rollback and a ROLLBACK-only fixture transaction followed by a separate read-only cleanup transaction.
- No unresolved internal helper-function calls were found.

This is **not** PostgreSQL parser/server validation. The current execution environment did not expose `psql`, `postgres`, `pg_ctl` or a PostgreSQL SQL parser package, so no claim is made that either migration has been executed or accepted by PostgreSQL. The smoke script was written but **not run**.

No database objects, roles, grants, functions, rows, n8n credentials/workflows, Sheets, Qdrant or provider state were changed. The current SQL hashes are now populated and verified using the normalized-file procedure: 001 = `650049acae5b11dadaa72acbed77264f858b6e8836997a9ca5625d9208ad38ee`; 002 = `c8092a2f6aa3bc102164cc6c10af64b15908eea27c6057480fbc8bf5b798e328`. Any later SQL byte change requires recalculation. Applying the package remains blocked until a disposable PostgreSQL 17 target, backup/rollback scope and explicit synthetic-write authorization are approved. Main `bale_crm 2` remains inactive/unpublished.


## Second-pass review addendum — identity, retry, ordering and completion invariants (2026-11-09)

The SQL package received a second structural pass after comparing schema, functions, rollback files and the frozen Phase 1 coordinator contract.

- The original inbound→identity foreign key incorrectly included mutable `verification_status`; it could prevent revocation of an identity mapping after historical messages referenced it. The schema now assigns each mapping a stable `identity_id`; inbound records reference that ID and the immutable tenant/account/platform-user/customer tuple. Current status is checked at every sensitive processing/send boundary.
- Batch completion cannot advance the sequence watermark unless every inbound message in the frozen range has one terminal `committed` or `no_change` state event. A non-approved answer may be completed only after CRM event persistence is complete.
- A retry uses the same response_batch_id and the same sequence range. A unique range constraint prevents a second batch row for the same frozen range. Newer messages remain queued until the retry range completes.
- Completion and retry are safe to replay after a lost DB response. Exact repeated transition returns `duplicate_noop`; a mismatched worker/generation remains fenced.
- `record_provider_outcome` now requires explicit tenant/channel/account scope. Outbound queue claim rechecks both channel-account enablement and current identity-map verification.
- Disabling a channel account blocks new inbound, new batches and new send attempts, but it does not strand an already-active batch or prevent recording late provider evidence.
- The outbound destination is the provider conversation/chat endpoint, not the sender's platform user ID.

### Remaining hard gates

1. No live Bale provider update sample/contract has been used to prove event ordering, chat/thread ID semantics, provider outcome and receipt semantics. Sequence assignment is database commit-arrival order only.
2. Message payload retention is not yet enforced. A `retention_until` column exists but purge/deletion workers for inbox, response, receipt and conflict data are not implemented.
3. No PostgreSQL parser or server is available in the local authoring environment; neither SQL migration nor the rollback-only smoke script has been executed. Static checks cannot replace PostgreSQL 17 parse/apply/concurrency evidence.

No DDL has been applied to `crm_state`; no role, grant, row, function, workflow activation, Google Sheets write, Qdrant write or provider send occurred.


## Second-pass follow-up — policy locking, queue fairness and scoped grants

- Channel-account configuration is share-locked while a claim is made. New batches are blocked if the account is disabled; an already active frozen batch can still be reclaimed/completed for durable recovery. New outbound claims remain blocked until the account is enabled and verified.
- New and retry batch selection excludes participants whose current verified identity mapping is absent/revoked, then locks current mapping rows and rechecks after locking to close revocation races. A revoked mapping does not cause the inbound to be silently attached to a replacement Customer_ID.
- Outbound queue candidate selection skips an identity-blocked pending intent, allowing unrelated conversations in the same account to proceed. The blocked intent stays pending/non-sendable.
- Runtime EXECUTE is granted to the 16 reviewed signatures explicitly; there is no blanket grant on all current/future functions.
- `create_outbound_intent` cannot create a new intent after a batch is closed/retried/dead-lettered; exact replay of an existing intent remains idempotent.
- Changed Guard-result replay after completion is written to `response_result_conflicts`, rather than being lost as a generic stale-lease response.

The manual identity-rebind/requeue process for a previously accepted but subsequently revoked inbound is not implemented. The safe current behavior is to hold it, not infer a new Customer_ID. This remains a pre-live operational gate.


## Latest cross-file static inventory — 2026-11-09

The latest GitHub read-back confirms:
- 17/17 schema tables are present in migration 001 and 17/17 are dropped by rollback 001, with exact name parity.
- 16/16 function definitions are present in migration 002; 16/16 exact signatures are dropped by rollback 002.
- 16/16 exact function signatures, and no others, receive runtime EXECUTE grants.
- All 16 definitions are `SECURITY DEFINER` with the exact fixed `search_path = pg_catalog, crm_control, crm_identity, crm_runtime`.
- PUBLIC execute is explicitly revoked on all runtime functions, and default privileges for future owner-created runtime functions revoke PUBLIC execute.
- No unresolved internal table/function references were found by the static name scan.
- Synthetic fixture contains two transactions: one writes only synthetic data and rolls it back; a second read-only transaction checks fixture absence.
- The smoke script remains **NOT EXECUTED**. This was a source/read-back inventory, not a PostgreSQL server/parser test.

This supersedes the earlier 16-table/14-function counts in the original checkpoint text. The current package contains 17 tables and 16 functions.


## Final second-pass addendum — 2026-11-09

The migration/function/test bundle is now internally cross-checked for counts and signatures:
- 17 schema tables ↔ 17 reverse-order table drops.
- 16 runtime function definitions ↔ 16 rollback signatures ↔ 16 explicit EXECUTE grants.
- No blanket EXECUTE-on-all-functions grant.
- Provider message ID has a scoped unique index; read receipt establishes both delivered and read timestamps.
- Final Guard-result replay/conflict and CRM state-event replay/conflict are fenced by batch scope and worker/lease generation.
- Retry cannot reopen a batch after immutable response result exists; unchanged Customer_State projection journals `no_change` without incrementing State_Version.

The smoke SQL has been expanded for these cases but remains **unexecuted**. A lexical scan checks quote/dollar-block/parenthesis balance; it is not a PostgreSQL parser or a runtime/concurrency test.

Operator APIs/process remain absent for identity binding approval/revocation, historical rebind, inbound conflict adjudication, review-result handling and dead-letter release. These remain deliberate fail-closed gates. Provider authentication/account identity and event order must come from verified Bale adapter semantics, not from untrusted inbound body fields. Retention/deletion enforcement is also not implemented.

## Final integrity supplement — receipt, attempt and replay boundaries (2026-11-09)

- The schema enforces heartbeat for active conversation leases and worker/generation/claim time for claimed or processing batches.
- Outbox constraints require attempt timestamps for attempting/accepted/rejected/unknown states; accepted requires provider message ID and acceptance time; read requires accepted and delivered evidence.
- A read receipt is delivery evidence even when it arrives before provider acceptance. It remains pending_link until accepted; acceptance links it and records delivered/read timestamps.
- Provider message ID is unique within Business_ID/Channel/Channel_Account_ID. Conflicting reuse is returned as review_required.
- Existing outbox intent replay is idempotent after batch completion; creating a new intent after completion is blocked. Retry is prohibited once an immutable response result exists.
- Customer State no-op deltas do not increase State_Version when the candidate projection is identical.

The synthetic smoke script contains assertions for these invariants; it remains unexecuted.


## Current file-integrity status — 2026-11-09

Both stored migration hashes were independently verified after refetching the GitHub files, using a SHA-256 implementation checked against the standard test vector. Structural crosswalk now confirms exactly 17 schema tables with 17 rollback drops and 16 functions with 16 rollback signatures and 16 explicit runtime grants. Lexical scans found balanced SQL string/dollar/comment delimiters and parentheses.

No PostgreSQL 17 parser or server was available. These checks do not prove that the SQL parses or executes. Neither migrations nor rollback/smoke scripts have run. All artifacts remain design-only.


## Addendum — identity lifecycle and retention contract (2026-11-09)

The static review of migrations 001–003 found two additional implementation gaps. Their design is now recorded in [PHASE1_IDENTITY_LIFECYCLE_AND_RETENTION_DESIGN_2026-11-09.md](PHASE1_IDENTITY_LIFECYCLE_AND_RETENTION_DESIGN_2026-11-09.md).

- The current identity map does not enforce a single current verified mapping for each scoped provider participant. Its existing composite UNIQUE includes the identity UUID and does not enforce the participant key.
- The current package has only lookup/attachment behavior for unresolved identities. Audited provision, verify, revoke and rebind lifecycle operations are still missing.
- Retention timestamps exist on inbound/provider journal records, but there is no approved retention policy registry or bounded purge/redaction API. Several conflict, state-delta and outbound-content records have no complete retention path.
- Preserve migrations 001–003 and their existing normalized checksums. Identity lifecycle corrections are drafted in additive Migration 004; retention policy/content purge is separated into Migration 005 after record-class durations and legal-hold/disposition are approved.
- Phase 1 v1 keeps unknown participant handling code-fixed to identity_review. Migration 004 supports only explicit migrator-controlled mapping to a supplied canonical Customer_ID; it does not auto-create customers or map legacy Sheet IDs. Cross-channel linking or mapping to a legacy customer always requires verified evidence.
- No retention duration is invented. Every persisted content class needs an owner-approved duration and a purge disposition before production use.

No test status or test ID changed. No migration was applied, no database row was written, and no n8n workflow or provider state was changed.


## Addendum — Migration 004 identity lifecycle draft and Migration 005 retention gate (2026-11-10)

Migration 004 is now authored as a separate additive identity lifecycle package. It adds the existing current-verified index from Migration 001 plus one new open-candidate partial unique index, an append-only identity operation audit, migrator-only provision/verify/reject/revoke/rebind APIs, a read-only bounded identity-review inbox list, and a replacement inbound acceptance function that takes a shared participant advisory lock before conversation lookup, then follows conversation-before-identity row locking. Revoke/rebind consider unresolved pre-verification identity_review events (including NULL identity_id), completed messages inside any still-open active batch and linked outbox state. Pending unsent intents are cancelled; attempting/unknown provider sends block until reconciled. The companion rollback restores the original Migration 002 inbound acceptance function.

- Normalized Migration 004 checksum: `db7d87d53c93724dc2314b9c6bb29c8d45ef9d7af5ff4236ebb43573c5be37d7`.
- Static source scan: ten SECURITY DEFINER definitions with ten fixed search_path clauses; nine newly introduced helper/API functions plus the replacement inbound API; rollback contains nine function drops plus restoration of the baseline inbound function.
- Identity lifecycle smoke: rollback-only fixture drafted; it covers two inbound messages arriving before identity verification, and explicitly asserts revoke is blocked while one is still identity_review with NULL identity_id. It remains NOT EXECUTED.
- Sandbox scripts now include 004 apply, smoke, checksum and reverse rollback ordering. No container or SQL has been run.
- No existing migration 001–003 was edited; their prior checksums remain unchanged.

Migration 004 does not implement retention. Exact retention durations and legal-hold/conflict disposition remain owner-approved prerequisites for Migration 005. No duration is hard-coded. Neither migration 004 nor 005 has been applied to the live crm_state database or the disposable sandbox.
