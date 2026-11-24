# Phase 4 — Suppression episode PostgreSQL atomic API and privilege contract

> **Document hierarchy — 2026-11-24:** This document is the primary expanded API/caller-security matrix and live workflow-to-function conversion reference. The supplemental `PHASE4_SUPPRESSION_LEDGER_ATOMIC_SQL_AND_PRIVILEGE_API_CONTRACT_CANDIDATE_2026-11-24.md` owns the Inbox-first lock order and PG-SE-01..PG-SE-20 database acceptance matrix. `database/functions/2026-11-24_phase4_suppression_episode_atomic_api_contract.md` is the initial static findings supplement and is superseded for API signatures/lock order. The current routing authority is `PHASE4_RESOLVER_DECISION_LOGIC_CORRECTION_CANDIDATE_2026-11-24.md`.  
> Latest storage-only PostgreSQL 17 evidence: run **45328255629**, including the immutable installation-binding trigger checks. It is a disposable CI result, not a live deployment.

**Classification:** DESIGN CONTRACT ONLY — NOT EXECUTABLE SQL, NOT OWNER-APPROVED, NOT APPLIED  
**Target:** PostgreSQL 17 / database crm_state / schema phase4_smsir  
**Purpose:** Translate the 16-case synthetic episode/event reference model into a database transaction and least-privilege API contract without assuming unresolved retention/reactivation policy.

## 1. Canonical live Inbox contract (read-only evidence)

The last documented live schema audit (workflow 2kRpcbVnRpxO6ncD, execution 5633; SELECT-only catalogs) recorded exactly 22 Inbox columns and these relevant types:

| Column | PostgreSQL type | Contract |
|---|---|---|
| provider_name | text | NOT NULL |
| provider_environment | text | NOT NULL; sandbox/production |
| provider_receive_id | bigint | NOT NULL |
| source_endpoint | text | NOT NULL; latest/live/archive/manual_test |
| received_at | timestamptz | NOT NULL |
| command_code | text | NOT NULL; includes stop_internal_opt_out |
| processing_status | text | NOT NULL; received/classified/processed/blocked/failed_retryable/failed_terminal |
| business_id | text | nullable |
| destination_line_reference | text | nullable opaque reference |
| claim_token | text | nullable |
| claim_expires_at | timestamptz | nullable |

The Inbox primary key is (provider_name, provider_environment, provider_receive_id). The other existing columns are minimized identity/provenance and processing metadata as recorded in PHASE4_POSTGRESQL_READ_ONLY_SCHEMA_AUDIT_2026-11-21.md.

Live workflow definitions corroborate this shape:
- Intake pTxJ40js8cVlNUTb inserts provider_receive_id using an exact ::bigint cast and deduplicates with the same three-column key.
- Atomic Claim uTt310wBfXonVoVc claims by this key using FOR UPDATE SKIP LOCKED and updates claim_token/status/lease in one SQL statement.
- The existing Processor is synthetic-only and must not be repurposed as the operational implementation.

**Precision rule:** preserve Provider Receive IDs as exact BIGINT/text-through-n8n until PostgreSQL casts the parameter to bigint. Never round-trip a large provider ID through a JavaScript Number. Event-journal Receive IDs must also be BIGINT.

Detailed schema evidence: PHASE4_POSTGRESQL_READ_ONLY_SCHEMA_AUDIT_2026-11-21.md.

## 2. Required database API boundary

Do not implement the operational Processor as separate Postgres nodes that independently write the episode, event and Inbox final state. These outcomes must commit or roll back together.

### 2.0 Candidate ingress API: accept_inbound_receipt

The current inactive Intake SQL uses INSERT ... ON CONFLICT (provider_name, provider_environment, provider_receive_id) DO NOTHING and returns duplicate whenever the composite key already exists. It does not compare the incoming minimized receipt with the original row. Reuse of one provider Receive ID with changed command, Business_ID, line reference, source endpoint, timestamp or token metadata is therefore indistinguishable from an exact replay at the current Inbox insert boundary. This is a current static SQL finding, not evidence that such a conflicting provider event has occurred.

### Immutable installation Business_ID binding (F10)

Candidate database object: `phase4_smsir.installation_binding`, added to the separate storage DDL draft.

- It stores exactly one owner-provisioned row with binding key `business_id`, the immutable Business_ID, non-secret config version, administrative evidence reference, provisioned-by reference and database timestamp.
- The DDL creates the protected table and an UPDATE/DELETE/TRUNCATE guard, but inserts no real value. A separate owner-approved provisioning operation must insert exactly one real binding once; the Business_ID itself must never be committed to GitHub or sent in chat.
- PUBLIC, Runtime and Audit receive no direct table access. The NOLOGIN owner/read functions may read it. Any replacement/change is a break-glass administrative migration with evidence, not an n8n API.
- Missing, empty, duplicate/ambiguous or unavailable binding is unavailable and blocks. Do not infer the expected Business_ID from SMS.ir, line row, caller, customer, request payload or LLM.
- The inbound Resolver obtains the fixed value through `read_installation_business_binding()`, compares the DataTable line row's Business_ID to it before declaring the line unique/HMAC-ready, and constructs the HMAC input with that fixed value.
- `accept_inbound_receipt` compares the Resolver-supplied business scope to the DB binding before inserting the Inbox receipt; direct Runtime Inbox INSERT remains revoked in the target architecture.
- `record_unmatched_internal_stop` re-reads the Inbox Business_ID and checks it against the same binding before Episode/Event writes.
- `lookup_internal_stop` obtains the expected Business_ID from the binding internally; Primary/JIT cannot select another business by passing a caller-controlled ID.

The actual Business_ID, evidence reference and configuration version are intentionally not recorded in this document.

A future ingress API must first compare the caller-supplied matched-line Business_ID against the single DB-resident installation_binding row, then compare the complete approved minimized receipt projection against the existing Inbox row before returning duplicate_noop:
- The exact provider/environment/Receive BIGINT key;
- source endpoint and received_at;
- command_code and validated processing/actionability classification;
- trusted fixed Business_ID and opaque destination_line_reference;
- all minimized identity/consent provenance fields;
- suppression scope/token/key version when this is a token-ready unmatched STOP.

Outcomes:
- accepted_new: no existing row; insert one minimized immutable receipt.
- duplicate_noop: exact same key and exact same approved projection; do not create a second receipt or increment counters.
- review_required: same provider key but any approved field differs; preserve the original Inbox row and do not make the conflicting receipt actionable.
- unavailable/error: schema, type, validation or transaction failure; no false 2xx acknowledgement.

The function should return only the typed outcome and safe field-name conflict diagnostics. It must never return differing values, raw/canonical mobile, message text, HMAC input, token or secret. Any durable conflict journal and its retention policy require separate privacy/schema review; do not silently persist raw or hashed full provider payloads.

Compare only immutable ingress fields: provider/environment/Receive key, source endpoint, received_at, command_code, trusted Business_ID and opaque line reference, minimized identity/consent provenance, and optional suppression scope/token/key version. Do NOT include mutable processing_status, processing_attempt_count, last_error_code, claim_token, claimed_by, claim_expires_at, processed_at or last_updated_at in the replay fingerprint. These legitimately change after ingestion; an exact provider replay must remain duplicate_noop after the receipt has been claimed or processed.

A minimal in-memory reference test now covers this rule: exact minimized projection replay returns duplicate_noop; a differing allowed field returns review_required with field names only and does not mutate the original receipt. The Receive ID is retained as decimal text and validated against PostgreSQL BIGINT bounds; JavaScript Number input and BIGINT overflow are rejected. Latest model CI run 45327626488 is 16/16 scenarios and 63 assertions; it is synthetic model evidence only, not a PostgreSQL ingress-function test.

Receive ID stays BIGINT end to end. In n8n it is passed as a decimal text value and cast to bigint inside PostgreSQL; never round-trip through JavaScript Number.

### Additional Inbox APIs required by the F8 boundary

Because Runtime must not retain direct Inbox INSERT/UPDATE, the complete future API inventory must also include:

#### claim_inbound_receipt

Replace the current direct SQL claim CTE in workflow uTt310wBfXonVoVc.

- Input: exact Provider/Environment/Receive BIGINT key or a bounded due-work selector, worker label and lease duration.
- In one transaction: select one eligible row FOR UPDATE SKIP LOCKED; validate current state/lease; generate or assign a fresh claim token; update classified/claimed_by/claim_expires_at/attempt count; return the exact row key plus claim token and expiry.
- No direct UPDATE grant for Runtime is needed.
- Claim token must be unguessable and treated as a short-lived capability; it is not an authorization to bypass command/business/consent gates.

#### read_claimed_inbound_receipt

- Input: exact Inbox key and claim token.
- Return only the minimized allowlist for that still-live claim; reject stale, expired or mismatched claim tokens.
- Never return raw mobile, message body, provider numeric line, HMAC input, secret or event token.

#### finalize_known_command_receipt

- Used only after the known START/STOP command handler has completed its own separately verified permission/invitation operation.
- Lock the exact Inbox row; require current live claim token; allow only approved command/result pairs and safe terminal statuses; update processed_at/processing_status and clear the lease atomically.
- It must not finalize unmatched internal STOP. That path must use record_unmatched_internal_stop so episode, event and Inbox finalization share one transaction.

#### retry_or_release_inbound_claim

- Lock the exact Inbox row and require the current claim token.
- Move only to approved retryable/blocked terminal states; write a controlled error code; clear or expire the claim fields according to the lease policy.
- It cannot mark a receipt processed or alter provider/business/command/token identity fields.

**Workflow conversion inventory:**
- Current Intake pTxJ40js8cVlNUTb: replace direct Inbox INSERT/ON CONFLICT SQL with accept_inbound_receipt.
- Current Atomic Claim uTt310wBfXonVoVc: replace direct claim CTE UPDATE with claim_inbound_receipt.
- New Processor must use read_claimed_inbound_receipt, then either record_unmatched_internal_stop or the approved known-command operation followed by finalize_known_command_receipt/retry_or_release_inbound_claim.
- Existing Processor FBj2RpyGHzu9bnmT is synthetic-only and remains unchanged; do not repurpose it as the operational Processor.
- Existing direct-SQL versions remain inactive and must be converted before the future restricted Runtime credential is bound.

### Current live workflow-to-API conversion map

The following mappings come from fresh read-only workflow definitions; none of these nodes was edited or run:

| Current workflow/node | Existing behavior | Required future boundary |
|---|---|---|
| Intake pTxJ40js8cVlNUTb / Atomically Insert Latest Receive ID into Phase4 Inbox | Direct INSERT; ON CONFLICT DO NOTHING | accept_inbound_receipt |
| Atomic Claim uTt310wBfXonVoVc / Atomically Claim One Inbound Receipt (SKIP LOCKED) | Direct CTE SELECT FOR UPDATE SKIP LOCKED + UPDATE claim fields | claim_inbound_receipt |
| Inbound Receipt Processor FBj2RpyGHzu9bnmT / Read Claimed Inbound Receipt | Direct Inbox SELECT plus LEFT JOIN to inbound_action_confirmation | Do not reuse; future operational processor uses read_claimed_inbound_receipt or narrower command-specific functions |
| Inbound Receipt Processor FBj2RpyGHzu9bnmT / Finalize Inbound Receipt Under Claim Token | Direct Inbox UPDATE processing status/error/claim fields | finalize_known_command_receipt or retry_or_release_inbound_claim; unmatched STOP finalization stays inside record_unmatched_internal_stop |
| Inbound Receipt Processor FBj2RpyGHzu9bnmT / Expire Stale Stop Confirmation Requests | Direct UPDATE to inbound_action_confirmation | Synthetic-only path; any future operational confirmation-expiry API needs its own narrow table/function/actor review |
| Processor Acceptance aU3vPUFBROQ6hmuY | Synthetic INSERT/SELECT/DELETE on Inbox and inbound_action_confirmation | Keep isolated as test-only; never bind to Runtime or repurpose as production Processor |
| Inbox fixture cleanup s8h6dc2LWMVQj173 | DELETE from Inbox fixtures | Test-only/admin cleanup; no Runtime DELETE grant |
| Inbox/setup and Blue confirmation setup/update workflows | DDL/ALTER/CREATE | Controlled admin migration path only |

The existing Processor FBj2RpyGHzu9bnmT is explicitly synthetic-only. It is not the operational Processor and is not approved for conversion/reuse. Its action-confirmation table access is a separate privilege boundary; do not solve it by widening phase4_smsir_runtime or phase4_smsir_audit. The future operational Processor graph must be designed as a new workflow after the API and owner-policy gates pass.

### 2.1 Candidate write API: record_unmatched_internal_stop

One function call = one PostgreSQL transaction.

The caller provides only the exact claimed Inbox key and claim capability:
- provider name/environment/Receive BIGINT;
- short-lived Inbox claim token.

The function itself reads the trusted Business_ID, opaque destination-line reference, suppression scope, key version and HMAC token from the claimed Inbox row. It does not accept these values from the caller, and it never returns the token. This prevents a caller from swapping the token or business scope between claim and persistence.

The only workflow that supplies a token is the earlier ingress call accept_inbound_receipt, which receives it transiently from the PII-isolated Resolver after Crypto v2 HMAC. That ingress function writes it into the token columns beside the exact Inbox receipt and returns no token. Execution-data retention remains disabled.

The caller must NOT provide raw/canonical mobile, message text, HMAC input, HMAC secret, arbitrary retention duration, arbitrary retain_until, caller-selected Business_ID/token, or an unverified actor/policy approval.

The function must:
1. Lock the exact Inbox row using the provider composite key FOR UPDATE.
2. Require the exact claim token and a still-valid claim/processing status before accepting work.
3. Read and revalidate provider/environment/source, exact internal STOP command, opaque destination-line reference, token tuple format/key version and all required NULL identity/permission fields for an unmatched sender. The token tuple is read from Inbox inside the function; it is not a caller argument.
4. Read the single DB-resident installation binding and require Inbox Business_ID to equal it; missing/ambiguous/mismatched binding returns blocked/unavailable.
5. Acquire a transaction advisory lock for the provider/environment/Receive source idempotency tuple.
6. Acquire a transaction advisory lock for the exact logical suppression key, then resolve/lock the active episode row.
7. Resolve the active retention policy and legal/hold result from an owner-managed server-side source. Do not trust a policy ID or deadline supplied by n8n as proof of approval. Missing/ambiguous policy or hold evaluation returns unavailable and leaves Inbox unprocessed.
8. Check the provider source idempotency key and exact immutable event fingerprint. Exact replay is a no-op; reuse with changed logical key or source metadata is a conflict.
9. If an active episode exists, append the new provider observation and refresh retention metadata only from the approved policy while preserving first-seen provenance/effective time. Otherwise create a new episode UUID; prior non-active history is never reactivated or overwritten.
10. Append the provider observation event using its unique source key.
11. Read back exactly one active episode and its event.
12. Finalize the same Inbox row to processed under the same claim token only after the episode/event readback passes.
13. Return only typed disposition/status, opaque episode/event IDs if needed, and safe timestamps. Never return token, mobile, message or secret.

Any error before finalization rolls back the episode/event write and leaves the Inbox claim available to the existing retry/lease policy. No partial commit is acceptable.

### 2.2 Candidate read API: lookup_internal_stop

Primary and JIT checks must use the exact same Business_ID, scope, channel, key version and HMAC derivation as inbound.

Allowed outward result only:
- clear: every required key and ledger query succeeded; no active effective episode matched;
- blocked: at least one active effective episode matched;
- unavailable: missing key, unsupported version, query/schema/readback error, ambiguous result or policy/clock uncertainty.

Rules:
- Read the one configured Business_ID from `installation_binding` inside the function. Do not accept a Business_ID selector from the caller or infer it from request/provider/line/customer/LLM data.
- An active episode with effective_at <= trusted database now blocks irrespective of retain_until.
- A past retain_until never converts active STOP into clear.
- Missing key, schema, readback, database certainty or HMAC result is unavailable/blocked.
- No token, raw/canonical mobile, HMAC input, secret, provider line number, message or database row is returned.
- The function must not produce a sendable recipient destination; JIT returns destination only after exact clear in its PII-isolated resolver.

### 2.3 Separate privileged API: transition_suppression_episode

This is a separate lifecycle operation, not part of the general Runtime STOP upsert.

It must lock one exact active episode; verify actor/role, event/source, evidence reference, operation ID, owner-approved lifecycle policy, legal/retention hold result and effective timestamp; append one lifecycle event; update only the episode projection status; and read both back in one transaction.

- Same operation ID with exactly matching semantic fingerprint is idempotent.
- Same operation ID with changed actor/authorization context, target status, evidence, policy/hold reference/result or effective time fails closed.
- No timestamp-only expiry; retain_until passing cannot perform this transition.
- Ordinary Runtime must not invoke this function merely by choosing an actor ID in its inputs. Authentication must be checked inside the function using the actual database login/role or an independently verified authorization capability.
- Exact authorized transition source, actor classes, evidence standard and final status vocabulary remain owner policy decisions.



### Immutable ingress replay-field rule

The SE-16 reference model compares only an explicit immutable allowlist. Mutable Inbox processing state (status, attempt count, errors, claim token/owner/expiry, processed_at and update timestamp) is excluded. This matters because a replay can arrive after the original receipt has already been claimed or processed; processing-state differences must not turn an exact same provider event into a conflict. Conversely, a change in immutable source/command/business/line/identity/token metadata must return review_required without mutating the original row.

## 2.4 Candidate API signature and caller-security matrix

The following signatures are conceptual contract shapes, not final SQL signatures. All are intended to be SECURITY DEFINER functions owned by a dedicated NOLOGIN Phase 4 owner, with a fixed safe search_path. Runtime arguments are never treated as proof of business identity or lifecycle authorization.

| API function | Intended caller | Input boundary | Safe result | Table authority |
|---|---|---|---|---|
| accept_inbound_receipt | Phase 4 Intake / Runtime | Exact Provider/Environment/Receive BIGINT-as-decimal-text, source endpoint/time, command and allowlisted minimized identity/line/business references; optional HMAC scope/token/version only for verified token-ready unknown STOP | accepted_new / duplicate_noop / review_required / unavailable; changed field names only | Inserts Inbox inside function; no direct Runtime INSERT |
| claim_inbound_receipt | Phase 4 worker / Runtime | Exact provider key or bounded due selector, worker label, bounded lease seconds | claimed/not_claimed + short-lived claim token/expiry/attempt count | Performs SKIP LOCKED claim/update inside function |
| read_claimed_inbound_receipt | Phase 4 worker / Runtime | Exact provider key + claim token | Minimized claim-bound row; no HMAC token, mobile, message or secret | SELECT after exact live-claim verification |
| record_unmatched_internal_stop | Phase 4 Processor / Runtime | Exact provider key + claim token only | processed/blocked/unavailable + opaque episode/event IDs | Reads HMAC tuple from Inbox internally; atomically writes Episode/Event and finalizes Inbox |
| finalize_known_command_receipt | Phase 4 Processor / Runtime | Exact provider key + claim token + allowlisted typed outcome | processed/blocked/unavailable | Updates only approved processing/finalization fields; cannot finalize unmatched token-ready STOP |
| retry_or_release_inbound_claim | Phase 4 worker / Runtime | Exact provider key + claim token + allowlisted retry/error enum | retryable/blocked/unavailable | Clears or advances only claim/retry fields under live lease |
| read_installation_business_binding | Inbound Resolver / Primary / JIT | No business selector | One fixed Business_ID + binding version, or unavailable | SELECT one binding row; no base-table access |
| lookup_internal_stop | Primary/JIT PII-isolated resolver | Scope/channel + key version + transient 64-hex HMAC token; Business_ID is derived inside DB | clear/blocked/unavailable + checked_at and safe match count | SELECT only; checks fixed binding internally; does not return token or recipient |
| transition_suppression_episode | Separate owner-approved lifecycle operator | Episode ID + operation UUID + evidence/policy references; actor derived from authenticated DB role, not trusted caller text | transitioned/replay/conflict/unavailable | Separate lifecycle authority; not executable by ordinary Runtime |
| read_suppression_audit_view | Audit role | Bounded safe query filters | Redacted status/provenance fields only | SELECT on reviewed view; no base-table writes |

Additional signature constraints:
- All BIGINT identifiers enter as decimal text and are cast inside PostgreSQL; do not let JavaScript Number hold them.
- The claim token is generated/validated within the database API and is returned only to the worker that owns the claim. Treat it as a short-lived capability and never persist it in logs or public outputs.
- record_unmatched_internal_stop does not accept Business_ID, line reference, HMAC token or key version from the caller. It reads them from the exact locked Inbox row after claim verification.
- accept_inbound_receipt may accept the HMAC token transiently from the sanitized Resolver output because the Crypto step is outside PostgreSQL; it must write the token but never echo it in its result.
- lookup_internal_stop accepts a transient HMAC token from the PII-isolated Primary/JIT resolver but returns no token/mobile/destination.
- No generic table update function, generic status setter, dynamic table name, caller-selected schema, SQL text argument or arbitrary JSON patch is permitted.
- `read_installation_business_binding` returns the fixed Business_ID and non-secret binding version only; Runtime/Resolver/Primary/JIT may EXECUTE it but cannot read or update the table directly.
- `accept_inbound_receipt` checks the Resolver's matched-line Business_ID against the DB binding before storing a row; it never treats the caller's ID as authority.
- `record_unmatched_internal_stop` and `lookup_internal_stop` re-read the DB binding internally; no business ID is accepted as a selector in the suppression API.
- Known-command permission/invitation side effects remain a separate workflow/API concern. Inbox finalization occurs only after the command-specific operation reports an approved typed result.
- inbound_action_confirmation is outside the Runtime/Audit grant set. The current synthetic Processor's access is not precedent for a new production grant; any future operational two-step STOP confirmation API needs a separate narrow contract.

## 3. Candidate physical shape and uniqueness

### A. Episode projection table

Required structural properties:
- Surrogate suppression_id UUID PRIMARY KEY for each distinct STOP episode.
- Exact logical key: business_id + suppression_scope + channel + key_version + recipient_token.
- HMAC token stored as lowercase 64-hex only. Never store raw/canonical mobile or HMAC input.
- Current status and effective timestamp; status vocabulary remains subject to owner policy.
- Retention deadline plus exact policy identifier/version and clock anchor, once approved. No duration or deadline is invented here.
- First/last provider provenance must preserve Receive IDs as BIGINT and opaque destination-line references; first-seen/effective fields are immutable on repeats.
- No general-purpose mutable status field exposed to Runtime.

**Required index:** partial unique index on the exact logical key WHERE status = 'active'. This permits prior non-active episode history while enforcing at most one active episode per logical HMAC key.

This is an index requirement, not a primary key. Keep the existing composite Inbox primary key unchanged.

### B. Append-only suppression event journal

Required structural properties:
- event_id UUID PRIMARY KEY.
- suppression_id UUID foreign key to the episode with deletion restricted; never cascade-delete event history.
- Discriminated event type: provider STOP observation vs authorized lifecycle transition.
- Provider observation fields: provider/environment/Receive BIGINT/source endpoint/opaque destination-line reference/received timestamp.
- Lifecycle fields: operation UUID, previous/resulting status, actor ID/class, reason code, evidence reference, lifecycle-policy reference, hold-evaluation reference/result, and effective/recorded timestamps.
- No raw mobile, canonical mobile, message body, HMAC input, secret or routable destination.
- Partial unique source index for provider observations on provider_name + provider_environment + provider_receive_id when event type is provider STOP.
- Partial unique lifecycle operation ID index for lifecycle transitions.
- Event rows are insert-only for application roles. No UPDATE/DELETE grant to Runtime or Audit. Any purge path must be separately approved by the still-open retention/legal policy.

A provider source replay fingerprint must include the logical key plus source endpoint, opaque line reference and received timestamp; an identical provider tuple with changed metadata is not an exact replay.

A lifecycle operation fingerprint must include episode/target, actor and authorization context, evidence, policy/hold references/result and effective transition timestamp.

## 4. Transaction lock order and concurrency contract

Use these explicit lock orders; no function may reverse the order within a transaction.

**Ingress (accept_inbound_receipt):**
1. Insert using the unique provider/environment/Receive BIGINT key with conflict handling that does not mutate the existing row.
2. On conflict, lock/read the existing Inbox row FOR UPDATE and compare only the immutable ingress projection; return duplicate_noop or review_required.
3. If no existing row was present, insert one minimized receipt after validating the DB-resident installation binding.
4. Commit before any worker claims the row. No separate advisory lock is required at ingress; the Inbox primary key plus row lock serializes this source identity.

**Claim (claim_inbound_receipt):**
1. Select one eligible Inbox row FOR UPDATE SKIP LOCKED.
2. Set claim token/owner/expiry/attempt count and return the short-lived claim.
3. Do not take provider-source or logical-key locks in the claim transaction; commit promptly.

**Unmatched STOP processing (record_unmatched_internal_stop):**
1. Lock the exact Inbox row by provider/environment/Receive BIGINT; verify command and live claim token.
2. Revalidate the database-resident installation binding against the Inbox Business_ID.
3. Acquire a transaction advisory lock for the provider/environment/Receive source identity.
4. Acquire a transaction advisory lock for the exact logical suppression key.
5. Lock the active episode row, if it exists.
6. Insert/update the episode projection.
7. Append the event row.
8. Read back the exact active episode/event.
9. Finalize the Inbox row under the same claim token.
10. Return from the function, committing the one transaction.

**Lifecycle transition (transition_suppression_episode):**
1. Acquire the exact logical-key advisory lock.
2. Acquire the lifecycle operation-ID advisory lock.
3. Lock the target active episode row.
4. Append the lifecycle event, update projection status and read both back in one transaction.

No path may acquire the Inbox row after it has already acquired the logical-key lock. Lifecycle must never acquire an Inbox row.

Design constraints:
- The partial unique active index is the final database invariant; advisory locks serialize expected same-key writers.
- Provider event source uniqueness is separate from the logical HMAC key. The same sender may issue multiple STOPs with different Receive IDs; these become distinct observation events on one active episode.
- Two different Receive IDs arriving concurrently for the same token must serialize to one active episode and two provider observation events.
- A new STOP after an authorized lifecycle transition creates a new episode UUID; the old row and lifecycle event remain unchanged.
- Same Receive ID replayed with changed fingerprint fails closed.
- Do not rely on client-side read-then-write or multiple n8n Postgres nodes for uniqueness/atomicity.

Advisory-lock hash collisions may serialize unrelated keys, but unique constraints remain authoritative. The final choice between advisory locks and SERIALIZABLE transaction isolation, plus retry mapping for serialization/deadlock errors, must be validated on PostgreSQL 17 in a disposable test database before deployment.

## 5. Least-privilege ownership and grants

The 2026-11-23 baseline documents:
- phase4_smsir_runtime: NOLOGIN/passwordless; SELECT/INSERT/UPDATE on Inbox only; no DELETE/TRUNCATE/DDL/ownership/membership; no access to inbound_action_confirmation.
- phase4_smsir_audit: NOLOGIN/passwordless; SELECT only on Inbox.
- Neither role has a suppression-ledger grant (the table does not exist).
- Legacy CRM PostgreSQL - Local remains superuser-level and must not be used by new operational workers.

Use the established Phase 1 atomic API pattern as an architectural reference only; do not edit Phase 1 files or DB objects:
- A dedicated non-login Phase 4 owner role owns new tables and SECURITY DEFINER functions.
- Fixed safe search_path beginning with pg_catalog; fully schema-qualify Phase 4 tables; no dynamic SQL.
- REVOKE ALL from PUBLIC on tables and functions.
- Runtime has no direct INSERT/UPDATE/DELETE on Episode/Event tables; it gets EXECUTE only on approved STOP-write and suppression-check functions.
- Runtime cannot invoke lifecycle transition unless a separate owner-approved lifecycle authorization mechanism and database role boundary are provisioned.
- Audit receives SELECT only on a reviewed view/approved safe fields. No write.
- Event journal UPDATE/DELETE denied to Runtime and Audit.
- Migration/admin role remains separate and controlled; no operational workflow uses the old superuser credential.
- Do not widen either role to inbound_action_confirmation for this design.

Candidate function owner, exact role name, and whether lifecycle uses a separate NOLOGIN owner plus controlled operator login remain design gates. Do not create roles or grants from this document.

### Critical existing-grant constraint — Runtime currently has direct Inbox DML

The latest role provisioning report records that phase4_smsir_runtime currently has table-level SELECT, INSERT and UPDATE on the entire inbound_receipt_ledger. Existing inactive Intake and Atomic Claim SQL nodes use that direct access.

Therefore the API contract above is **not enforceable** if those direct grants remain in place:
- A caller could INSERT an Inbox receipt without passing the approved sanitizer/line/business/token contract.
- A caller with UPDATE could mark a receipt processed, alter command/business/token/claim fields, or bypass the episode/event transaction.
- Restricting only the new Episode/Event tables does not protect the Inbox half of the atomic invariant.

**Required future release model (not applied now):**
1. Move every operational Inbox write behind SECURITY DEFINER functions owned by a dedicated NOLOGIN Phase 4 database owner.
2. Provide narrow API functions for minimized idempotent receipt ingestion, exact claim acquisition, known-customer command finalization/retry and unmatched-STOP episode/event/finalization. Each call owns its complete transaction.
3. Runtime receives EXECUTE on the approved functions only, plus SELECT only on a reviewed safe view or narrow read functions. Revoke direct table INSERT/UPDATE/DELETE/TRUNCATE from Runtime only after replacement APIs and converted workflow definitions are ready and tested together.
4. A worker must not be able to update processing_status, claim_token, business_id, command_code or suppression token columns directly. Claim ownership and finalization conditions are checked inside the function against the database row.
5. Convert the current Intake and Atomic Claim workflows from direct SQL nodes to these function calls before creating or using the restricted Runtime credential. The current direct-SQL versions remain inactive and must not be rebound to the restricted Runtime role unchanged.
6. Synthetic setup/cleanup remains separate. Never give Runtime DELETE for test cleanup; use a disposable database or separately scoped test-only role/function and verify exact cleanup.

The old broad Runtime grants are the current provisioned state, not the target architecture. Do not revoke them now because the current inactive workflows still contain direct SQL and the replacement APIs have not yet been built or validated. No existing role/grant is modified by this design document.

### Receipt-ingress idempotency acceptance (required)

The disposable PostgreSQL suite must prove:
- First exact provider key inserts one minimized Inbox row.
- Same provider/environment/BIGINT Receive ID with the exact same approved projection returns duplicate_noop and performs no mutation.
- Same provider key with changed Business_ID, command, opaque line reference, source endpoint, received_at, identity evidence or token metadata returns review_required; preserves the original row and never makes the conflict actionable.
- A conflict diagnostic, if persisted later, stores only safe field names and opaque provider key references; no incoming values, raw payload or full-payload hash is silently persisted.
- Receive ID at PostgreSQL BIGINT maximum remains exact; BIGINT overflow, floating-point/JavaScript Number inputs, zero, negative and non-decimal text fail closed.

## 6. Isolated SQL and privilege acceptance required before live DDL

After owner policy and credential gates close, validate on a disposable PostgreSQL 17 database:
1. Parse/apply complete schema and index DDL; verify existing Inbox composite key unchanged.
2. Verify partial unique index accepts prior superseded history plus one new active episode; rejects a second simultaneous active episode.
3. Two concurrent distinct Receive IDs for same logical key => one active episode + two unique provider events.
4. Same Receive ID exact replay => no second event; changed endpoint/line reference/time/token => conflict.
5. Active STOP after retain_until => blocked; no timestamp expiry.
6. Authorized lifecycle transition and exact replay => one transition event; changed actor/evidence/hold/effective time with same operation UUID => rejected.
7. Generic Runtime direct UPDATE of episode status => permission denied.
8. Runtime direct INSERT/UPDATE/DELETE of event journal => permission denied; approved STOP function can insert only.
9. Runtime/Audit direct DDL and DELETE => permission denied; Audit SELECT allowed only on approved projection/view.
10. Failed STOP function transaction leaves Inbox not processed and creates neither episode nor event.
11. Successful STOP function commits episode, provider event and Inbox finalization atomically.
12. Restore rehearsal verifies key version/custody and data readback before operational release.

Tests must use synthetic non-routable identifiers, synthetic tokens and disposable DB state; no provider request or message send.

### Implemented disposable storage-only PostgreSQL subset — evidence, not API closure

The current storage-only draft has been applied in an ephemeral PostgreSQL 17 CI service container. The latest run **45328255629**, job **138222948846**, head commit `3049dda3312851a513ebc01c0c4a6b892cad436d`, completed successfully.

- The DDL includes the candidate immutable `phase4_smsir.installation_binding` table, with UPDATE/DELETE row trigger and TRUNCATE statement trigger. DDL inserts no real Business_ID.
- A synthetic binding was inserted only inside a rollback-only test. UPDATE, DELETE and TRUNCATE were rejected; Runtime and Audit have no direct access to this table.
- The partial unique active-episode index rejected the second concurrent same-key insert under two independent sessions; one active episode remained.
- Runtime direct writes to Episode/Event and Audit direct reads/writes to Episode/Event were denied by the disposable-role test.
- BIGINT max/overflow, event-source uniqueness, supersession history and retention tuple CHECK were also exercised.
- Cleanup proved `residual_installation_binding_rows=0`, `residual_episode_rows=0`, `residual_event_rows=0`.
- [Open the latest disposable PostgreSQL 17 CI run](https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/actions/runs/45328255629).
- Detailed report: `PHASE4_SUPPRESSION_EPISODE_EVENT_PG17_DISPOSABLE_SCHEMA_SMOKE_EVIDENCE_2026-11-24.md`.

This closes only storage/schema/index/selected base-table privilege checks. It does **not** test `accept_inbound_receipt`, claim/read/finalize APIs, `record_unmatched_internal_stop`, PostgreSQL ingress immutable-projection comparison, a single Inbox+Episode+Event transaction, lock-order/lifecycle races, function EXECUTE grants, actual n8n authentication, or real installation Business_ID provisioning. The synthetic binding is rolled back. PG-SE-01..PG-SE-12 remain open as an atomic API acceptance suite; none of this is a T-series registration or permission to apply DDL to operational `crm_state`.

The model CI is a separate evidence layer: **16/16 scenarios / 63 assertions** on run 45326275260, with unchanged-source confirmation run 45327626488. Do not combine those counts with the PostgreSQL run.

## 7. Owner-policy and infrastructure blockers still open

No SQL schema can decide these policy questions:
1. Retention/legal basis, duration, clock start, repeated STOP refresh rule, holds, archive and deletion disposition.
2. Which verified source may authorize reactivation/supersession; whether internal START, operator 12, provider confirmation or manual evidence are independent requirements.
3. Authorized actor identities/classes and evidence standard for lifecycle operations.
4. Non-active status vocabulary and whether expired is ever needed; no timestamp-only transition.
5. Provider/operator 11 remains separate from internal STOP in the current contract; any wider scope needs separate provider evidence and explicit approval.
6. HMAC Crypto v2 runtime credential and key custody/recovery.
7. PostgreSQL Runtime/Audit passwords and actual n8n credential authentication; credentials do not yet exist. Actual Audit login and write-denial must pass before future rebinding.
8. Disposable PostgreSQL 17 parser, privilege, concurrency and rollback rehearsal.

Until these close, do not run Inbox token-column migration or Ledger DDL; do not bind Intake/Processor; do not wire operational HMAC into inbound/Primary/JIT; do not activate or dispatch customers.

## 8. Non-actions

- No SQL was executed against crm_state; no table/index/function/role/grant/password was created or changed.
- No n8n workflow, node, credential, activation or execution changed.
- No Inbox/customer row, raw mobile, message, HMAC input, production token or credential secret was read.
- No provider GET/POST, SMS/customer send, Docker restart, migration/cutover, Phase 1 or Stage change occurred.
