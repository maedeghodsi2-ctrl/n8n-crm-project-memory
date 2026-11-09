# Phase 1 PostgreSQL — second-pass architecture and consistency review

Date: 2026-11-09  
Status: **Design package / static review only. NOT approved for application.**  
Scope: GitHub artifacts only. No database, n8n workflow, Google Sheets, Qdrant, provider webhook, or outbound message was changed.

## 1. Current canonical files

- `database/migrations/001_phase1_canonical_runtime_schema.sql`
- `database/migrations/001_phase1_canonical_runtime_schema.rollback.sql`
- `database/migrations/002_phase1_atomic_runtime_functions.sql`
- `database/migrations/002_phase1_atomic_runtime_functions.rollback.sql`
- `database/tests/002_phase1_atomic_runtime_api_smoke.sql`
- `database/migrations/README.md`
- `database/functions/002_phase1_atomic_runtime_api_contract.md`

The two migration checksums are normalized-file SHA-256 values. The hashing implementation was checked against the standard SHA256("test") test vector, and both values were reverified after re-fetching the GitHub files:

| Migration | SHA-256 |
|---|---|
| 001 canonical schema | `650049acae5b11dadaa72acbed77264f858b6e8836997a9ca5625d9208ad38ee` |
| 002 atomic runtime functions | `c8092a2f6aa3bc102164cc6c10af64b15908eea27c6057480fbc8bf5b798e328` |

Any future byte-level change to either migration requires recalculating its checksum.

## 2. Second-pass findings that were corrected

### Schema integrity and identity lifecycle
- The original schema file had an appended duplicate tail and a broken checksum constraint line. The duplicate section was removed; the schema now has one transaction and 17 actual table definitions.
- The old inbound-to-identity foreign key included mutable `verification_status`. That could stop a mapping being revoked once old messages referenced it. Identity mappings now have stable `identity_id` values and are kept as history; a partial unique index allows only one current verified mapping per platform participant/account.
- Historical inbound records retain their original identity reference. A new verified mapping does not silently reassign old messages to another Customer_ID. Current verification is rechecked at state read/commit, batch claim/reclaim, Guard approval, outbox creation and sender claim.
- Identity and Customer_ID references must be either both null or both populated. Verified inbound rows require the stable identity binding.

### Conversation sequencing, worker fencing and retries
- A retry reclaims the same `response_batch_id` and exact frozen sequence range. Newer inbound messages remain queued for the next batch; a uniqueness constraint protects the range.
- Processing retries and Worker-crash lease reclaims have separate per-channel limits. Exhausted batches are dead-lettered as a unit; pending unsent child intents are cancelled; the fencing generation advances; later sequence numbers remain blocked pending operator action.
- Only successful reclaims increment `lease_reclaim_count`. The terminal over-limit attempt is recorded in coordinator evidence, not counted as a successful reclaim.
- Exact retry/completion replays are idempotent after a lost database response.
- Retry is prohibited after an immutable response result exists. Recovery must resume from that saved result and its outbound intent, not reopen the batch for processing.
- Customer State increments `State_Version` only when the candidate projection differs from the stored projection. No-change events are journaled with `no_change`.

### Lock order and immutable result handling
- Guard-result commit now locks `conversation_state → response_batches → response_results`. Replay/conflict evidence is accepted only from the current lease or the exact worker/generation that completed that batch; stale generations are fenced.
- Customer-state terminal replay/conflict is also scoped by conversation, batch and worker generation; an inbound UUID alone is not sufficient.
- Batch completion locks inbound rows before identity rows, matching the state-commit order: `conversation → batch → inbound → identity → customer_state/event`. This removes a previously identified opposite lock order that could deadlock concurrent completion and state commit.
- A batch cannot advance the processed watermark until every inbound in its frozen range has a terminal `committed` or `no_change` state event.

### Outbox and provider evidence
- The send destination is the trusted conversation/chat endpoint (`conversation_id`), not the sender's `platform_user_id`.
- A matching existing outbound intent is returned as `duplicate_noop` even after batch completion. Creating a new intent on a closed batch remains prohibited.
- Outbound candidate selection skips intents whose parent batch has a revoked/unverified identity; one blocked conversation does not stall unrelated eligible conversations.
- Provider message IDs are unique per business/channel/channel-account. Reusing an ID for another intent returns `review_required`.
- A read receipt is also delivery evidence. A read receipt received before provider acceptance remains `pending_link`; when acceptance arrives it is linked and both delivered/read timestamps are populated. If it arrives after acceptance, both timestamps are updated in the same transaction.
- Outbox table constraints now require attempt timestamps for attempted/accepted/rejected/unknown states; accepted requires provider message ID and acceptance time; delivered/read evidence requires acceptance; read requires delivered evidence.

### Least privilege
- The 16 runtime functions are SECURITY DEFINER and have the fixed `pg_catalog, crm_control, crm_identity, crm_runtime` search path.
- PUBLIC function execution is revoked. Runtime EXECUTE is granted to the `crm_runtime` role on the 16 exact reviewed signatures only; no blanket grant for future functions is used.
- The 002 rollback removes the exact same 16 signatures.

## 3. Final static crosswalk

The current GitHub files passed these structural checks:

| Check | Result |
|---|---:|
| Schema table definitions | 17 |
| Matching reverse-order table drops | 17 / 17 exact |
| Runtime function definitions | 16 |
| Matching rollback signatures | 16 / 16 exact |
| Explicit runtime EXECUTE grants | 16 / 16 exact |
| SECURITY DEFINER functions with fixed search_path | 16 / 16 |
| Unresolved internal `crm_runtime` function/table references in the static crosswalk | 0 |
| Migration/schema/test lexical delimiter scan | No unbalanced parentheses, quotes, comments or dollar-quoted blocks |
| Smoke fixture transactions | 1 rollback-only fixture transaction + 1 separate read-only cleanup transaction |

The rollback scripts contain no `DROP SCHEMA ... CASCADE`. The smoke SQL has cases for identity revocation/reassignment, no-change CRM state, immutable Guard results, retry range preservation, retry after final-result rejection, lease reclaim exhaustion/stale-worker fencing, outbound idempotency, provider-message-ID collision and receipt-before-accept behavior. **This is test coverage prepared in a SQL file, not test execution evidence.**

## 4. Not validated — hard release gates

1. **PostgreSQL 17 parser/server validation.** The available authoring environment did not expose `psql`, `postgres`, `pg_ctl`, Docker CLI or a PostgreSQL SQL parser package. Neither migration was applied; neither rollback nor smoke SQL was executed. Lexical scans are not a SQL parser.
2. **Disposable test target and explicit authorization.** A separately identified disposable PostgreSQL database, backup/rollback scope and explicit synthetic-write approval are still required before running DDL.
3. **Bale provider semantics.** The actual bot/account identity, webhook authentication, update ordering/gap behavior, idempotency key semantics, chat/thread destination, send acceptance, message IDs and delivery/read receipts must be verified from authoritative provider documentation and sanitized actual examples. Database `received_sequence` is commit-arrival order only; it does not reorder out-of-order provider updates.
4. **Operator controls.** No operator-facing API/process exists yet to approve/revoke identity mappings, rebind a historical inbound, adjudicate inbound conflicts, resolve a `review_required` result or release a dead-lettered sequence. The current behavior deliberately fails closed; do not substitute direct table writes.
5. **Retention/deletion.** The `retention_until` field is not a purge mechanism. Deletion/retention jobs and policies for inbound canonical payloads, response payloads, outbound payloads, receipt payloads and conflict evidence remain unimplemented.
6. **Trusted ingress mapping.** A trusted adapter must derive Business_ID and channel-account scope from server-side routing/verified provider credential context. Tenant/account/user/chat IDs must not be trusted merely because they appear in an untrusted webhook body.
7. **Workflow integration.** The current `bale_crm 2` workflow remains inactive/unpublished and its immediate-ack webhook must not be registered for live use until durable persistence-before-ack and the registered integration gates pass.

## 5. Explicit non-actions

- No migration or rollback SQL was executed.
- No table, index, function, role, grant, credential or data row was created in the live `crm_state` database.
- No n8n workflow or credential was changed or activated.
- No Google Sheets or Qdrant business data was modified.
- No Bale webhook was registered and no real message was sent or received.
- No frozen acceptance-test IDs or counts were changed.

**Conclusion:** the previous structural inconsistencies identified in this second pass have been corrected in the GitHub draft package and cross-checked statically. The package is not PostgreSQL-execution validated and is not ready to apply to the existing database. The next legitimate gate is a separately approved disposable PostgreSQL 17 parse/apply/rollback and concurrency rehearsal, followed by provider and operator-control work.
