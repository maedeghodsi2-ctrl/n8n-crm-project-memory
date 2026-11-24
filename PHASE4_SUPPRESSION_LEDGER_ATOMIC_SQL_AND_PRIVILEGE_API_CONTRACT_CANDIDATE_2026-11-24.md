# Phase 4 — Suppression ledger atomic SQL and privilege/API contract candidate — 2026-11-24

**Classification:** DESIGN CONTRACT ONLY / NOT OWNER-APPROVED / NOT IMPLEMENTED / NOT EXECUTED  
**Target:** PostgreSQL 17, database crm_state, schema phase4_smsir  
**Depends on:** PHASE4_SUPPRESSION_EPISODE_AND_LIFECYCLE_AUDIT_DESIGN_CANDIDATE_2026-11-24.md  
**No change:** Inbox schema/data, role memberships/grants, workflows, credentials and provider state remain unchanged.

**Document hierarchy:** The primary expanded API/caller-security and workflow-conversion contract is `PHASE4_SUPPRESSION_POSTGRES_ATOMIC_API_AND_PRIVILEGE_CONTRACT_DRAFT_2026-11-24.md`. This file is its technical supplement for Inbox-first transaction lock ordering, fail-closed semantics and PG-SE-01..PG-SE-20 integration tests. `database/functions/2026-11-24_phase4_suppression_episode_atomic_api_contract.md` is an initial static findings supplement, superseded for API signatures and lock order. Routing decisions remain governed by `PHASE4_RESOLVER_DECISION_LOGIC_CORRECTION_CANDIDATE_2026-11-24.md`. Physical storage names in the current DDL are singular: `inbound_suppression_episode` and `inbound_suppression_event`.

## 1. Why this contract is required

The current Phase 4 runtime draft contains direct Inbox DML. The least-privilege role draft grants SELECT, INSERT and UPDATE on phase4_smsir.inbound_receipt_ledger to phase4_smsir_runtime. The live Atomic Claim SQL uses a direct FOR UPDATE SKIP LOCKED plus UPDATE. The synthetic Processor directly reads a claimed row and directly changes processing_status, clears claim fields and updates timestamps.

That access shape is not sufficient for a durable suppression lifecycle. A Runtime login with unrestricted Inbox UPDATE can mark an unmatched STOP as processed without atomically proving that its episode and provider event were persisted. Direct DML also gives the worker a route around any future lifecycle/status API.

The target design therefore moves Inbox state transitions and all suppression writes behind narrowly scoped PostgreSQL functions. One function call is one PostgreSQL transaction. n8n must not use several Postgres nodes and treat them as a single transaction.

This is a proposed API boundary, not an instruction to implement or run it. Existing workflows and grants are not changed by this document.

## 2. Reconciled physical Inbox contract

The live Inbox inventory confirms the actual source types and identity:

| Inbox field | Current type | Contract use |
|---|---|---|
| provider_name | text | Provider identity; currently SMS.ir |
| provider_environment | text | sandbox or production |
| provider_receive_id | bigint | Preserve exact PostgreSQL BIGINT; do not round-trip the authoritative value through a JavaScript Number |
| source_endpoint | text | latest, live, archive or manual_test |
| received_at | timestamptz | Immutable receive time |
| destination_line_reference | nullable text | Opaque verified provider-line reference only; never the phone/line number |
| command_code | text | Unmatched internal STOP branch requires stop_internal_opt_out |
| processing_status | text | received, classified, processed, blocked, failed_retryable, failed_terminal |
| business_id | nullable text | Compare against the fixed trusted installation identity; mere presence on Inbox does not make it authoritative |
| customer_id, sender_reference, consent_record_id | nullable text | Must all remain NULL for this unmatched-sender branch |
| permission_source_system, permission_source_record_id | nullable text | Must remain NULL for this branch |
| claim_token, claimed_by | nullable text | Exact claim ownership/fencing check |
| claim_expires_at | nullable timestamptz | Must still be live after the function obtains the Inbox row lock |
| processing_attempt_count | integer | Existing claim count |
| last_updated_at, processed_at | timestamptz | Updated only through a controlled state-transition API |

The Inbox primary key remains provider_name + provider_environment + provider_receive_id. The new provider-observation journal must preserve provider_receive_id as BIGINT and use the same three-part receipt identity.

The unexecuted HMAC hand-off migration adds nullable suppression_scope, recipient_token and key_version TEXT fields. Its CHECK contract requires all-or-none values; suppression_scope internal_stop; lowercase 64-hex token; nonblank key version; exact STOP command; nonblank Business_ID and opaque line reference; and NULL customer/sender/consent/permission-source fields. This migration remains unapplied.

## 3. Target data model (candidate only)

### 3.1 Episode projection

Candidate table: phase4_smsir.inbound_suppression_episode.

- Primary key: suppression_id UUID, one value per historical suppression episode.
- Logical identity: business_id + suppression_scope + channel + key_version + recipient_token.
- Status: active or an explicitly authorized non-active lifecycle status. Final status vocabulary remains owner-controlled.
- effective_at: database-assigned time at first episode creation; never inferred from a client clock.
- retain_until: retention/purge deadline only. It must never clear an active STOP.
- created_at, updated_at and optionally a monotonic row_version for lifecycle replay fencing.
- First and subsequent provider source observations live in the append-only journal; the episode should not mutate its first-source provenance.
- No raw mobile, canonical phone, provider line number, SMS body, HMAC input or HMAC key is stored.

Required uniqueness:
- Primary key on suppression_id.
- Partial unique index on the logical identity WHERE status='active'.
- Non-active historical episodes do not collide with a later episode for the same logical token, subject to an approved retention/purge policy.

The partial unique active-episode index is the final invariant even if every caller uses advisory locks. It prevents a committed state with two active episodes for the exact logical identity.

### 3.2 Append-only event journal

Candidate table: phase4_smsir.inbound_suppression_event.

- Primary key: event_id UUID.
- Episode link: suppression_id UUID NOT NULL, FK to the episode projection using ON DELETE RESTRICT unless an approved archival design replaces it.
- Event types are constrained, not free-form. At minimum: provider_stop_observed and lifecycle_transition.
- Provider-source fields for a STOP: provider_name, provider_environment, provider_receive_id BIGINT, source_endpoint, received_at and opaque destination_line_reference.
- Lifecycle fields: unique operation_id UUID, previous/resulting status, trusted actor reference and actor class, reason code, evidence reference, policy reference, hold reference/result and database effective time.
- Retention-policy evidence on provider observations: approved policy ID/version, policy evaluation timestamp and computed retention deadline once those owner choices exist.
- No arbitrary message/phone/token/secret JSON payload field. Prefer typed columns and strict constraints.
- No ON DELETE CASCADE from episode to event. Event history must not disappear when an episode row is deleted or archived.

Uniqueness/idempotency:
- Unique provider receipt key (provider_name, provider_environment, provider_receive_id) for provider_stop_observed events. One Inbox receipt can create at most one STOP observation.
- Unique non-NULL operation_id for lifecycle transitions.
- A second unique key is not a substitute for payload equality. On conflict, the function reads the immutable prior event and compares the exact semantic source/operation fingerprint. Exact equality returns replay/no-op; changed fields return a typed conflict and fail closed.
- Event rows have no normal UPDATE/DELETE/TRUNCATE API. Runtime and Audit receive no such grants.

Do not add an FK from journal provider keys to Inbox if approved Inbox retention must purge Inbox rows earlier than suppression-event history. The function verifies the Inbox row under lock at event creation and copies only minimum safe source metadata. If a later retention design requires an FK, both retention lifetimes and deletion order must be designed together.

## 4. Atomic transaction/API surface

The exact function signatures and return composite types require PostgreSQL parser/server review before implementation. The following names describe responsibilities, not executable signatures.

### 4.1 accept_inbound_receipt(...)

Purpose:
- Validate the fixed installation configuration and verified inbound-line result.
- Accept only an explicit allowlist of minimized receipt fields; do not accept caller-supplied mutable processing state, raw mobile, canonical phone, raw message or arbitrary JSON.
- Preserve provider_receive_id as a base-10 decimal string through n8n and cast/validate it as PostgreSQL BIGINT only at the SQL boundary. Reject JavaScript Number, non-decimal strings, zero/negative IDs and values outside signed BIGINT range.
- Insert one Inbox row using the actual provider composite key.
- On a provider-key conflict, lock/read the existing receipt and compare the exact persisted minimized projection: provider identity/environment/Receive ID; source endpoint/time; command; fixed Business_ID; opaque line reference; existing customer/sender/consent/permission-source references; and the suppression scope/token/key-version tuple when present.
- Exact projection equality returns duplicate_noop. Any changed persisted projection returns review_required with only safe conflicting field names. Never overwrite the original Inbox receipt or silently classify a changed payload as an exact duplicate.
- A rejected/conflicting duplicate does not create a second Inbox row or make the existing row actionable.
- Return accepted_new, duplicate_noop, review_required or unavailable without raw message/mobile/token values.

The Phase 4 reference model's receipt allowlist is explicit: providerName, environment, receiveId-as-decimal-text, sourceEndpoint, receivedAt, commandCode, businessId, lineRef, senderReference, customerId, consentRecordId, permissionSourceSystem, permissionSourceRecordId, suppressionScope, recipientToken and keyVersion. A future SQL API must map those names to the real Inbox columns and exact types; this list is not a JSON payload field. The model rejects an extra rawMobile or processingStatus field and preserves the first projection immutably when a conflict is detected.

The function must not trust a caller/provider/line-row/LLM-supplied Business_ID. It must compare the event against one deployment-fixed, database-verifiable installation identity. Until that trusted configuration source is provisioned and checked inside the database trust boundary, no unmatched STOP may become actionable.

### 4.2 claim_inbound_receipt(...)

Purpose:
- Replace the current direct Atomic Claim UPDATE node.
- Lock one eligible Inbox row with FOR UPDATE SKIP LOCKED.
- Claim/fence it by setting processing_status=classified, unique claim token, worker reference, lease deadline, attempt count and update time.
- Use database time. After obtaining the row lock, validate deadlines with clock_timestamp() rather than relying on transaction-start time.
- Return only the exact provider key and opaque short-lived claim tuple; do not return suppression token, mobile or message data.

A successful call returns one authoritative claim. A stale worker cannot later process or finalize using an old claim token.

### 4.2a read_claimed_inbound_receipt(...)

Purpose:
- Read the exact claimed Inbox row only after revalidating the provider composite key, claim token, worker reference and still-live claim deadline.
- Return a strictly minimized allowlist needed to classify/dispatch the command, but never return recipient_token, HMAC input, raw/canonical mobile, message text, or provider numeric line.
- Any stale, expired or mismatched claim returns no receipt and no mutation.

The unmatched STOP recorder reads its token tuple directly from the locked Inbox row inside its own transaction; a general read node must not leak it into n8n execution output.


### 4.3 record_unmatched_internal_stop(...)

Purpose:
- The only Runtime-callable write boundary for unmatched internal STOP.
- Accept provider Environment, BIGINT Receive ID, claim token and worker reference. Do not accept caller-supplied Business_ID, HMAC token, status, event timestamp, retention deadline or lifecycle authorization as authoritative input.
- Lock and read the exact Inbox row; require exact provider identity, command_code stop_internal_opt_out, live matching claim, no customer/sender/consent/permission-source references, valid opaque line reference, complete token triplet and approved installation scope.
- Validate the one configured Business_ID against a trusted installation identity. A value copied only from Inbox or line row is insufficient authority.
- Load the currently approved retention policy from an owner-controlled source. Do not accept client-provided retain_until or invent a duration/clock rule.
- Acquire a transaction-scoped lock for the exact logical suppression key, then perform the episode/event operation.
- Create a new episode only when no active episode exists for the exact key. If one active episode exists, append the new distinct provider observation to that same episode and preserve its original effective time/first provenance.
- For a distinct Receive ID, append a new event. For the same Receive ID and exact source fingerprint, return duplicate replay without a second event. Same provider tuple with different logical key, source endpoint, opaque line reference or received timestamp is a conflict and fails closed.
- Insert the event and create/update the episode in the same transaction.
- Finalize Inbox as processed and clear its claim only after event, episode, policy evidence and exact readback all succeed inside the same transaction.
- Any validation, expired claim, missing key/policy/installation configuration, conflicting uniqueness, event/episode mismatch or database error aborts the transaction. Inbox must not be finalized as processed.

Return only bounded, non-sensitive statuses such as recorded, duplicate_noop, blocked, unavailable or conflict, plus suppression_id where useful. Never return raw mobile, canonical phone, HMAC input, HMAC token, HMAC secret or message content.

### 4.4 finalize_known_command_receipt(...)

Purpose:
- Replace the current Processor's direct generic Inbox UPDATE only after the separate known-command handler has completed its verified permission/invitation operation.
- Validate exact provider composite key, claim token, worker reference and still-live lease.
- Accept only an allowlisted typed result for the exact command branch (for example, verified START invitation or known-contact STOP result); it must not accept free-form processing_status.
- It must never finalize a token-ready unmatched internal STOP. That outcome is exclusive to record_unmatched_internal_stop, which commits Episode/Event/read-back and Inbox finalization in one transaction.
- A disallowed result or stale claim returns a typed denial and changes no row.

### 4.4a retry_or_release_inbound_claim(...)

Purpose:
- Validate exact provider key, claim token, worker reference and live/expired lease according to the reviewed recovery rule.
- Accept only a small allowlist of retryable/blocked reason codes and target states.
- It cannot mark a receipt processed, alter the immutable ingress projection or mutate suppression status.
- Clear/expire claim metadata and update attempt/retry fields atomically; return a safe typed result.

No generic status setter is permitted. The current broad Runtime Inbox UPDATE grant is incompatible with the API-only target and must be revoked only after all direct-SQL workers are converted and tested.

### 4.5 read_installation_business_binding(...)

Purpose:
- Return exactly one immutable, owner-provisioned Business_ID and non-secret binding version, or unavailable.
- Accept no business selector and no caller-supplied expected value.
- No Runtime/Resolver/Primary/JIT direct table SELECT; callers use EXECUTE on this narrow read function only.
- Missing, duplicate, empty, or malformed binding is unavailable and must block any receipt acceptance, HMAC construction or outbound suppression lookup.

### 4.6 read_suppression_audit_view(...)

Purpose:
- Provide the Audit role a bounded read-only projection (or aggregate query interface) of Episode/Event state.
- Expose only approved, redacted metadata such as opaque episode ID, scope/channel/status, timestamps, event-type counts and policy/evidence references where approved.
- Do not expose recipient_token, HMAC inputs/secrets, raw/canonical mobile, message text, provider numeric line or customer data.
- Do not grant Audit direct SELECT on token-bearing Episode/Event base tables; no write or lifecycle function grants.

### 4.7 lookup_internal_stop(...)

Purpose:
- One read-only pre-send decision over every retained HMAC key version required by the approved key-version manifest.
- Inputs are only already-computed (key_version, token) candidates plus scope/channel. The Business_ID is always derived inside PostgreSQL from the single installation binding; no secret or raw phone is sent to PostgreSQL.
- Validate that candidate versions exactly match the approved required version set (no missing, duplicate or unexpected version). The expected set must come from a protected owner-controlled manifest, not the caller's own list.
- Check all required versions in a consistent database snapshot.
- blocked means an active matching episode exists for any required version.
- clear is permitted only after every required version is present/valid, every ledger read succeeds, fixed Business_ID/scope match, and no active match exists.
- Missing/ambiguous manifest, missing key candidate, malformed token, DB/table/index/read failure or ambiguous active rows returns unavailable, never clear.
- retain_until is not used to clear or ignore an active episode.
- Return only blocked, clear or unavailable, release_allowed boolean and a safe reason code. Never return matched token or destination.


### 4.8 transition_suppression_episode(...)

Purpose:
- A separate privileged lifecycle API, not part of Runtime message processing.
- Require an existing active episode, exact operation_id, allowed target status, authenticated actor identity/class, reason, evidence reference, approved lifecycle-policy reference, legal/business-hold evaluation and effective time.
- Discover the episode's immutable logical key without locking the episode row, then acquire the same logical-key advisory lock used by STOP.
- Acquire a separate transaction-scoped lifecycle operation-ID lock after the logical-key lock and before locking the episode row. This serializes identical operation IDs without reversing lock order.
- Re-read/lock the target episode after both locks, then revalidate status/version and actor/authorization. Append the lifecycle event and update episode projection in one transaction.
- Exact operation_id plus identical semantic fingerprint is a no-op replay. Reuse with changed actor, authorization result, evidence, policy, hold outcome, target or effective timestamp is a conflict and fails closed.
- Timestamp alone, elapsed retain_until, شروع, 12, provider/operator 11, LLM output or ordinary Runtime message is not lifecycle authority.
- Do not grant this function to phase4_smsir_runtime or phase4_smsir_audit. Actor identity/reactivation authority remain unresolved; until approved and independently authenticated, no application workflow may call it.

### 4.9 Receipt duplicate conflict boundary

The current saved Intake SQL uses INSERT ... ON CONFLICT(provider_name, provider_environment, provider_receive_id) DO NOTHING and then reports only inserted/duplicate. That is insufficient to distinguish an exact replay from reuse of the same provider key with changed minimized source data.

The replacement acceptance function must not stop at the unique conflict. It must lock and compare the existing row against the incoming allowlisted projection. At minimum, the comparison covers source endpoint, received_at, command_code, Business_ID, destination_line_reference, customer/sender/consent/permission-source references and the suppression scope/token/key_version tuple, as applicable. Exact equality is duplicate_noop; changed values are review_required and the prior receipt remains immutable. Only safe field names may be returned in diagnostics. A later conflict-history table may be considered only if it stores safe conflict metadata and does not retain raw input.

The in-memory SE-16 contract additionally rejects JavaScript Number for Receive ID. This protects the PostgreSQL BIGINT boundary from precision loss before the SQL cast. The database function must revalidate the decimal string and BIGINT range; n8n-side validation is not the only enforcement.

## 5. Locking, isolation and conflict order

Use one lock order for all writes touching a suppression logical identity:

1. Lock exact Inbox receipt by provider_name + provider_environment + provider_receive_id FOR UPDATE (the shared first lock for every processor touching this receipt).
2. Verify claim ownership and live deadline with clock_timestamp() after lock acquisition.
3. Acquire a transaction-scoped provider-source advisory lock derived from provider_name + provider_environment + BIGINT Receive ID. This serializes exact source-event replay/conflict checks after the common Inbox-first lock.
4. Acquire a transaction-scoped advisory lock derived only from business_id, scope, channel, key_version and recipient_token. Use deterministic server-side construction; HMAC token is already a pseudonymous value. Hash collisions may serialize unrelated keys but must not weaken uniqueness.
5. Read/lock the active episode for the exact logical key.
6. Insert provider observation or lifecycle event.
7. Insert/update episode projection as permitted by partial unique index.
8. Verify exact expected rows and values.
9. Finalize Inbox claim in the same transaction, then commit.

Lifecycle transitions first resolve immutable logical key without taking a row lock, acquire the same advisory key lock, then re-read the episode FOR UPDATE and compare version/status. This avoids lock inversion against STOP processing.

The partial unique active-episode index remains authoritative even when advisory locking is used. The function must handle a unique violation safely: roll back or retry the complete deterministic operation inside a bounded, reviewed database retry boundary. Never fall back to generic ON CONFLICT DO UPDATE SET status='active'.

Provider receipt idempotency is separate from suppression identity:
- Receipt key: provider_name + provider_environment + provider_receive_id.
- Suppression logical key: business_id + suppression_scope + channel + key_version + recipient_token.
- Lifecycle replay key: operation_id.
Do not merge these namespaces or convert BIGINT Receive IDs to JavaScript floating-point numbers.

This candidate does not assume SERIALIZABLE as a substitute for explicit lock/index design. The implementation review must select and prove the actual PostgreSQL isolation/locking strategy with real concurrent sessions. The reference model's serialized/interleaved case is not PostgreSQL evidence.

## 6. Append-only and least-privilege boundary

### 6.1 Owner and function properties

Candidate non-login owner: phase4_smsir_owner (or an equivalently isolated existing owner after membership/ownership review).

- NOLOGIN, NOSUPERUSER, NOCREATEDB, NOCREATEROLE, NOREPLICATION, NOBYPASSRLS; no inherited login memberships.
- Owns only new suppression tables and approved SECURITY DEFINER functions. Do not transfer ownership of existing Inbox or unrelated schemas.
- Receives only schema/table rights needed by its function implementation.
- SECURITY DEFINER functions use a fixed safe search_path beginning with pg_catalog, schema-qualified object references, no dynamic SQL unless separately reviewed, and exact typed input validation.
- Revoke EXECUTE from PUBLIC; explicitly grant only required functions.

### 6.2 Runtime

The current draft GRANT SELECT, INSERT, UPDATE on inbound_receipt_ledger is too broad for this atomic lifecycle contract.

Required target:
- No direct INSERT/UPDATE/DELETE/TRUNCATE on episode table.
- No direct INSERT/UPDATE/DELETE/TRUNCATE on event journal.
- No direct UPDATE on Inbox. The current broad UPDATE must be removed before Runtime LOGIN.
- Prefer no direct Inbox INSERT either; use accept_inbound_receipt(...) so fixed installation identity and minimized receipt constraints are checked inside the database trust boundary.
- No direct SELECT on token-bearing ledger/event columns. Read through bounded status functions.
- EXECUTE only on receipt acceptance, claim, safe read, unmatched STOP record and ordinary command finalization functions actually required by the workflow.
- No EXECUTE on lifecycle transition.
- No schema CREATE, ownership, role memberships, BYPASSRLS, table TRUNCATE or policy/key-manifest administration.

If an interim design retains direct Inbox SELECT/INSERT for a verified reason, document exactly which workflow needs each privilege and still revoke direct UPDATE before Runtime LOGIN. Broad table UPDATE is incompatible with this contract.

### 6.3 Audit

- phase4_smsir_audit remains read-only.
- No direct SELECT of recipient tokens or event-level pseudonymous identifiers unless an audit-purpose decision approves that exposure.
- Prefer aggregate/schema-audit functions returning counts, index/constraint state and safe lifecycle status counts without token values.
- No INSERT/UPDATE/DELETE/TRUNCATE, ownership, SECURITY DEFINER lifecycle function, action-confirmation grant or schema CREATE.

### 6.4 Lifecycle operator

No lifecycle operator login/group grant is approved. It must not be inferred from Runtime or Audit. After owner approves actor classes and evidence, a separately authenticated controlled administrative path may be defined. The function must not trust a free-form actor string supplied by a Runtime node.

## 7. Important live-workflow consequence

The current synthetic Processor draft has a direct node named Finalize Inbound Receipt Under Claim Token with an UPDATE against Inbox. The current Atomic Claim workflow likewise performs direct Inbox UPDATE. The current least-privilege role draft grants Runtime table-level UPDATE on Inbox. Those three facts must be reconciled before any Runtime LOGIN/credential or workflow binding:

- Convert claim/finalize updates into the functions above or equivalent narrowly scoped atomic API.
- Ensure unmatched STOP has no path to processed except the transaction that persists episode and event.
- Keep current workflows inactive; do not repurpose the synthetic-only Processor as production runtime.
- Do not bulk-rebind existing workflows to Runtime.
- DDL/setup remains on a controlled admin path.

This is a newly documented design requirement, not a live access change.

## 8. Required PostgreSQL 17 acceptance tests before non-synthetic promotion

A future isolated PostgreSQL 17 test database must execute these with at least two independent concurrent sessions where specified. Use synthetic non-routable fixtures only, unique run IDs, bounded timeouts and exact cleanup/readback. Proposed tests; not registered T-series passes.

| Test | Database behavior to prove |
|---|---|
| PG-SE-01 | First valid claimed unmatched STOP commits exactly one episode, one provider event and one processed Inbox row |
| PG-SE-02 | Exact retry of same claim/receipt is idempotent; no duplicate event or episode |
| PG-SE-03 | Distinct Receive ID for same active logical key appends second event, keeps one episode and preserves first effective time |
| PG-SE-04 | After separately authorized lifecycle transition, later STOP creates new suppression_id; old episode/event remain unchanged |
| PG-SE-05 | Two independent sessions process different STOP Receive IDs for same logical key concurrently; exactly one active episode and two provider events |
| PG-SE-06 | Same provider receipt key replayed with changed source fingerprint fails closed; no second event |
| PG-SE-07 | Same provider receipt key paired with a different logical token/business scope conflicts; no second episode/event |
| PG-SE-08 | Competing lifecycle transition and STOP obey one lock order; no deadlock, lost STOP or stale lifecycle overwrite |
| PG-SE-09 | Stale/expired/wrong claim token cannot create event/episode or mark Inbox processed |
| PG-SE-10 | Runtime cannot UPDATE Inbox directly; direct table DML on episode/event is denied |
| PG-SE-11 | Runtime can execute only approved functions; it cannot execute lifecycle transition or owner-policy administration |
| PG-SE-12 | Audit can read approved aggregate output but cannot read token columns or mutate Phase 4 state |
| PG-SE-13 | Missing/ambiguous retention policy or active/legal hold fails closed and rolls back Inbox finalization |
| PG-SE-14 | Active STOP past retain_until remains blocked; purge eligibility never becomes consent/release |
| PG-SE-15 | Outbound check requires exact approved retained-key-version set; missing/duplicate/unavailable version yields unavailable |
| PG-SE-16 | Concurrent duplicate lifecycle operation ID with identical payload yields one event; conflicting payload is rejected |
| PG-SE-17 | Event journal UPDATE/DELETE/TRUNCATE denied to Runtime/Audit; approved retention archival preserves event integrity |
| PG-SE-18 | Full transaction rollback leaves no partial episode/event and does not mark Inbox processed |
| PG-SE-19 | Fixed installation Business_ID mismatch, missing config or unverified inbound-line scope prevents actionable STOP record |
| PG-SE-20 | Provider/operator 11 and 12 remain distinct from internal STOP lifecycle state |

Acceptance requires exact row counts, uniqueness/index reads, transaction outcomes, negative privilege assertions, and proof raw mobile/message/secret/token values are absent from returned diagnostics. Run a full rollback-only rehearsal before any production schema change.

## 9. Open policy/implementation gates — do not guess

The following block final SQL signatures/DDL:
1. Retention basis, exact duration, clock start, whether repeated STOP refreshes deadline, hold semantics, archival and deletion.
2. Authorized reactivation sources, actor classes, authentication method and evidence sufficiency.
3. Final non-active status vocabulary; do not define expired as a timestamp outcome.
4. Provider/operator 11 semantics and whether it stays separate from internal STOP.
5. Trusted physical source for immutable Configured_Business_ID: the storage draft now defines `phase4_smsir.installation_binding` with a single owner-provisioned `business_id` key and UPDATE/DELETE/TRUNCATE guard, but deliberately inserts no real value and defines no `read_installation_business_binding()` or API comparison function. The disposable PG17 run seeded only a synthetic binding and rolled it back (zero residual rows). A real value/evidence reference remains an owner-controlled out-of-band provisioning gate; no operational check is deployed.
6. Approved retained HMAC key-version manifest and key rotation/restore policy.
7. Whether event history must survive Inbox purge and the coordinated retention/deletion order.
8. Safe audit visibility of token-bearing/event-level metadata.
9. Final Runtime migration plan for existing direct claim/finalize/insert Postgres nodes.

Until resolved, no Inbox token-column migration, suppression ledger/event DDL, role grant, n8n credential creation/binding, operational HMAC wiring, Primary/JIT integration, Processor promotion or customer dispatch is authorized by this candidate.

## 9.1 Reconciliation to the current storage draft and its evidence

The currently present storage-only SQL candidate uses the physical names:
- phase4_smsir.inbound_suppression_episode
- phase4_smsir.inbound_suppression_event

Its episode projection stores both first_* and last_* provider-source references; the event journal remains the per-observation history. The partial unique active index is named inbound_suppression_episode_one_active_uq. The contract above uses those names.

The current storage draft's retention policy ID/version/clock tuple sits on the episode projection. It does not yet add those policy-evaluation fields to provider event rows. Before implementation, decide whether retention-policy evaluation/refresh itself needs a separate append-only event; if so, add a typed event/columns and tests. Do not claim that the present storage smoke validates a retention-policy event journal.

The storage draft also has no API functions or triggers. Its Runtime/Audit table-level denials prove that those two roles receive no direct access to the new base tables in the disposable test. They do not prevent the table owner or a sufficiently privileged administrator from altering them; production tamper-resistance depends on keeping the owner NOLOGIN, tightly restricting SET ROLE/membership and not using the owner in n8n.

## 10. Non-actions and status

- This document contains a proposed API/privilege contract only.
- No SQL was applied or executed against crm_state.
- No database table, column, index, function, trigger, role, membership or grant was created or changed.
- No n8n workflow/node/credential was created, modified, rebound, activated, published or executed.
- No provider call, customer send, SMS, production mobile, raw message, HMAC secret, HMAC token or customer row was accessed.
- No Phase 1 or n8n Stage workflow/database resource was changed.

**Decision:** candidate for static design review only. Preserve the current operational lock.
