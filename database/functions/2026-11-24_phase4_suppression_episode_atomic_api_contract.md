# Phase 4 — Atomic suppression episode/event API contract candidate — 2026-11-24 (initial findings; superseded as canonical API contract)

**Document state:** INITIAL STATIC CONTRACT / SUPPLEMENTAL FINDINGS. For the current consolidated API signature matrix, live workflow-to-API conversion map, and Runtime/Audit security boundary, use `PHASE4_SUPPRESSION_POSTGRES_ATOMIC_API_AND_PRIVILEGE_CONTRACT_DRAFT_2026-11-24.md`. For the harmonized Inbox-first lock order and the PG-SE-01..PG-SE-20 database acceptance matrix, use `PHASE4_SUPPRESSION_LEDGER_ATOMIC_SQL_AND_PRIVILEGE_API_CONTRACT_CANDIDATE_2026-11-24.md`. Those two newer documents supersede this file as the implementation-contract references. This file remains a read-only evidence supplement for the initial Resolver/Intake/Processor review; do not derive SQL signatures or grant changes from this initial draft.



**Classification:** DESIGN CONTRACT ONLY — NOT OWNER-APPROVED, NOT SQL, NOT EXECUTED.  
**Target:** PostgreSQL 17, schema `phase4_smsir`.  
**Purpose:** Convert the episode/event candidate into an atomic and least-privilege contract before any DDL or live workflow wiring.

Related canonical artifacts:
- `PHASE4_RESOLVER_DECISION_LOGIC_CORRECTION_CANDIDATE_2026-11-24.md`
- `PHASE4_HMAC_NODE_IO_AND_CALLER_ALLOWLIST_CHANGE_PLAN_2026-11-24.md`
- `PHASE4_INBOUND_ROUTING_AND_HMAC_HANDOFF_CONTRACT_CANDIDATE_2026-11-24.md`
- `PHASE4_SUPPRESSION_EPISODE_AND_LIFECYCLE_AUDIT_DESIGN_CANDIDATE_2026-11-24.md`
- `PHASE4_SUPPRESSION_EPISODE_LIFECYCLE_REFERENCE_MODEL_EVIDENCE_2026-11-24.md`
- `PHASE4_POSTGRES_LEAST_PRIVILEGE_ROLES_PROVISIONING_2026-11-23.md`
- `PHASE4_AUDIT_ROLE_READONLY_WORKFLOW_COMPATIBILITY_2026-11-23.md`
- `database/schemas/2026-11-21_phase4_inbound_suppression_ledger_draft.sql`
- `database/migrations/2026-11-21_phase4_inbox_hmac_token_columns_draft.sql`
- `database/schemas/2026-11-24_phase4_suppression_episode_event_draft.sql`
- `PHASE4_SUPPRESSION_EPISODE_EVENT_PG17_DISPOSABLE_SCHEMA_SMOKE_EVIDENCE_2026-11-24.md`

## 1. Verified integration facts that constrain this design

The live schema/workflow evidence recorded on 2026-11-21 and 2026-11-23 establishes:

- Existing Inbox table: `phase4_smsir.inbound_receipt_ledger`.
- Provider idempotency primary key: `(provider_name TEXT, provider_environment TEXT, provider_receive_id BIGINT)`.
- Relevant columns include `source_endpoint TEXT`, `received_at TIMESTAMPTZ`, `destination_line_reference TEXT`, `command_code TEXT`, `processing_status TEXT`, `business_id TEXT`, claim fields, and customer/consent references.
- Current allowed Inbox statuses include `received`, `classified`, `processed`, `blocked`, `failed_retryable`, and `failed_terminal`.
- Current Atomic Claim SQL locks the receipt with `FOR UPDATE SKIP LOCKED` and issues a claim token, worker ID and expiry.
- Current Intake SQL uses `ON CONFLICT (provider_name,provider_environment,provider_receive_id) DO NOTHING`.
- The suppression-token columns `suppression_scope`, `recipient_token`, and `key_version` are still only in an unapplied migration draft.
- The suppression ledger does not exist in the live database according to the latest recorded read-only schema audit.
- The provisioned `phase4_smsir_runtime` role currently has direct Inbox SELECT/INSERT/UPDATE only; the `phase4_smsir_audit` role has Inbox SELECT only. Both remain NOLOGIN/passwordless in the latest recorded evidence. Their grants do not extend to a not-yet-created suppression ledger.

**Type rule:** `provider_receive_id` must remain PostgreSQL `BIGINT` end-to-end. Never coerce it through JavaScript `Number`/IEEE-754 or scientific notation. If n8n must pass it as text, preserve its exact base-10 decimal digits and cast the parameter to PostgreSQL `BIGINT`; read-back must preserve the same exact value.

These are read-only recorded facts, not a new live database read in this design step.
## 1.1 Current workflow handoff gaps

The live workflow metadata review of inactive workflows `pTxJ40js8cVlNUTb` and `KVcYjDlzmSp90ebx` found:

- The resolver has a pure canonicalizer and branches unmatched `stop_internal_opt_out` as `stop_unmatched_sender_suppression`, preserving customer_id as NULL and returning an opaque line reference.
- The resolver's final `inbound_resolution` output does not contain a normalized mobile, HMAC token, or key version. Its node inventory contains no Crypto/HMAC node.
- The parent Intake then maps only the PII-minimized resolver fields and inserts no `suppression_scope`, `recipient_token`, or `key_version` values.
- Thus, after privacy-safe mobile discard, the current path has no token handoff to the future Processor. HMAC generation must occur inside the trusted resolver path after canonicalization and before the normalized mobile is discarded; only token + key version may leave that narrow stage. The raw/canonical mobile must never be written to Inbox or output to the parent workflow.
- Both inspected workflows currently set `saveExecutionProgress=false`, `saveManualExecutions=false`, `saveDataErrorExecution='none'`, and `saveDataSuccessExecution='none'`. Preserve and verify these settings before any synthetic or live test; they reduce execution-history exposure but do not replace data-minimization or credential controls.

Actual Crypto v2 credential/runtime validation and the physical token handoff remain open gates.



## 2. Candidate data model contract

This section specifies logical requirements, not executable DDL.

### 2.1 Episode projection

Candidate object: `phase4_smsir.inbound_suppression_episode`.

Required attributes:

| Attribute | Type intent | Rule |
|---|---|---|
| `suppression_id` | UUID | Surrogate primary key; one row per lifecycle episode |
| `business_id` | TEXT | Exact immutable installation scope, not caller-selected |
| `suppression_scope` | TEXT | V1 fixed to `internal_stop` |
| `channel` | TEXT | V1 fixed to `sms` |
| `key_version` | TEXT | Required HMAC key version |
| `recipient_token` | TEXT | Lowercase 64-hex HMAC-SHA256 only; never raw/canonical phone |
| `status` | TEXT | At minimum `active` and an explicitly authorized non-active transition; final vocabulary awaits owner decision |
| `effective_at` | TIMESTAMPTZ | Trusted database receipt time for the episode; not a caller clock |
| `retain_until` | TIMESTAMPTZ | Data-retention deadline only; cannot turn an active STOP into clear |
| `retention_policy_id/version` | opaque reference(s) | Identifies the exact approved policy used for the deadline |
| `first_event_id / last_event_id` | UUID references | Provenance/read-back pointers |
| `created_at / updated_at` | TIMESTAMPTZ | Database-generated audit timestamps |

Uniqueness rule: a partial unique index must enforce at most one `active` episode for the exact tuple `(business_id, suppression_scope, channel, key_version, recipient_token)`. Historical non-active episodes remain addressable by `suppression_id`; a later STOP after a separately authorized transition inserts a new episode rather than changing the prior one back to active.

Do not retain the old composite logical key as the episode primary key. Do not implement a generic upsert that can set `status='active'` on a historical row.

### 2.2 Append-only event journal

Candidate object: `phase4_smsir.inbound_suppression_event`.

Every event has a surrogate UUID, a foreign key to its episode, event type, trusted DB event time, and opaque provenance references. Event types must distinguish at least:
- `provider_stop_observed` — a specific Provider STOP observation;
- `lifecycle_transition` — an authenticated, evidence-backed state transition;
- an independently reviewed retention/purge event, only if the owner-approved retention design requires one.

For a provider STOP observation, retain the exact source identity fields with the types already used by Inbox:
- `provider_name TEXT`;
- `provider_environment TEXT`;
- `provider_receive_id BIGINT`;
- `source_endpoint TEXT`;
- `received_at TIMESTAMPTZ`;
- `destination_line_reference TEXT` as the opaque line reference.

A partial unique index must enforce one `provider_stop_observed` event per `(provider_name, provider_environment, provider_receive_id)`. Provider event identifiers must not be treated as globally unique across providers/environments, and no string/float coercion is permitted.

For lifecycle events, store a unique `operation_id UUID` and the actor/evidence/policy/hold references necessary to explain the transition. Reusing an operation ID with a changed semantic fingerprint must return conflict/unavailable, never a successful replay.

The journal must not store raw mobile, canonical mobile, sender phone, provider line number, message text, raw webhook payload, HMAC secret, or HMAC input. The token belongs only in the episode projection; event rows refer to the episode UUID.

The ordinary Runtime and Audit roles must have no UPDATE/DELETE/TRUNCATE privilege on the journal. An eventual retention purge is a separate, audited, owner-authorized path, not a general-purpose event mutation permission. Foreign keys should not silently cascade-delete retained event history.

## 3. Required atomic Runtime API

n8n must call a single PostgreSQL function for the internal STOP processing unit. It must not split episode creation, event append, read-back and Inbox finalization across independent Postgres nodes and assume they share a transaction.

Candidate signature (illustrative only; exact types/signature require review):

```sql
phase4_smsir.process_internal_stop(
  p_provider_name text,
  p_provider_environment text,
  p_provider_receive_id bigint,
  p_worker_id text,
  p_claim_token text
) RETURNS jsonb
```

The function must read authoritative source fields from the claimed Inbox row rather than accepting mutable provenance values from n8n as arguments. It must validate the exact row and the active claim tuple before processing.

### Required transaction sequence

1. **Lock the Inbox receipt:** select the exact provider/environment/receive BIGINT key `FOR UPDATE`; validate its command is the internal STOP code; validate that claim token, claimed_by and claim expiry match the calling worker and are still valid.
2. **Validate installation scope:** read Business_ID from the Inbox receipt and compare it against the one owner-provisioned immutable row in `phase4_smsir.installation_binding`. The expected ID is never a function argument or caller-selected value. Missing/ambiguous binding or mismatch fails closed.
3. **Validate privacy/provenance preconditions:** require nonblank opaque destination-line reference, correct source endpoint/environment, valid internal STOP row shape, and NULL customer/sender/consent/permission-source references. Do not infer a customer identity from the unknown sender.
4. **Validate the HMAC handoff:** read `suppression_scope`, `recipient_token` and `key_version` from that exact locked Inbox row. Require internal_stop, an approved key version and lowercase 64-hex token. The function signature does not accept the token or Business_ID as caller arguments and returns neither. Canonicalization and Crypto v2 runtime happen in the trusted Resolver upstream and remain separate open gates. SQL does not re-create HMAC or accept raw mobile.
5. **Serialize exact Provider-event idempotency:** acquire a transaction-scoped lock for the provider/environment/receive tuple. Check an existing journal event for that exact source identity. Exact semantic replay is a no-op. Same provider tuple with a changed logical key, source endpoint, received timestamp or opaque line reference is a conflict and fails closed.
6. **Serialize the logical suppression key:** acquire a transaction-scoped advisory lock over business/scope/channel/key-version/token. Hash collisions may cause extra serialization only; the partial unique index remains the authoritative uniqueness guard.
7. **Create or observe the active episode:** lock any matching active episode. If none exists, create a new surrogate episode. If one exists, keep its `suppression_id`, original `effective_at`, first-event and first-provenance fields unchanged; update only expressly approved last-observation/retention projection fields. The exact repeated-STOP retention refresh behavior remains an owner-policy choice; the function must not invent it.
8. **Append the provider event:** insert one immutable event linked to the episode. A new Receive ID while an episode is active creates an additional event observation, not another active episode.
9. **Read-back assertions:** verify exactly one active episode for that exact logical key and exactly one journal event for the Provider identity. Verify the event points to the intended episode and the projected first/last provenance is consistent.
10. **Finalize the Inbox receipt last:** only after all previous writes and read-back assertions succeed may the function transition the claimed Inbox row to its approved terminal processing status and clear the claim fields. The exact Inbox status mapping must be reviewed against the current state machine.
11. **Return a safe result:** return typed outcome, opaque episode/event UUIDs, and non-sensitive state. Never return token, HMAC input, raw/canonical mobile, provider payload or secret.

All steps 1–10 execute inside the single function-call transaction. An exception/rollback must leave no partially created event/episode and must not falsely mark the Inbox receipt processed.

### Required outcome distinctions

At minimum the function contract distinguishes:
- `processed_new_episode`;
- `processed_existing_active_episode`;
- `duplicate_noop` (exact Provider event replay);
- `provider_event_conflict` (same Provider tuple with changed semantic payload/provenance);
- `claim_lost_or_expired`;
- `installation_scope_mismatch`;
- `invalid_hmac_handoff`;
- `policy_or_hold_unavailable`;
- `ledger_invariant_violation`.

Transient database/key/provider-independent availability errors must not become a `clear` or `processed` outcome. Exact mapping to Inbox `blocked`, `failed_retryable` or `failed_terminal` is a separate state-machine review; no new Inbox statuses are implied here.

## 4. Existing synthetic Processor is not the unmatched-sender suppression worker

The live metadata/read of workflow `FBj2RpyGHzu9bnmT` (inactive, synthetic acceptance only) confirms it is a customer/consent-state Processor, not an internal unknown-sender suppression implementation:

- `Classify Claimed Inbound Command` requires non-empty `business_id`, `customer_id` and `sender_reference`, then requires exactly one matching CRM Contact permission row for that business/customer/channel/recipient reference.
- For `stop_internal_opt_out`, it changes the matched Contact permission to revoked/opt-out/suppressed. This is a known-customer CRM consent mutation path, not an unknown-sender privacy suppression ledger.
- The same Processor includes `inbound_action_confirmation` reads/writes for a customer-bound flow. The new internal STOP branch must not read/write that table, create a challenge, or resolve a customer identity.
- `Read Claimed Inbound Receipt` does not currently select `destination_line_reference` or the draft HMAC fields. Those are not yet deployed; the new SECURITY DEFINER function should read the opaque line reference and source fields from the Inbox row itself, while the HMAC token/key version must arrive only from the separately approved Crypto v2 handoff.
- The current Finalizer executes `SET processing_status=$4::text`; it trusts an upstream status parameter and does not verify a completed suppression episode/event/read-back. A valid claim token alone is not authorization to set `processed`.

Therefore do not add unmatched STOP behavior by extending the present customer/consent branch. Create a separate explicit branch/API that identifies a verified internal STOP before customer-contact lookup; it must be safe with `customer_id=NULL`, must not touch CRM contact/consent or `inbound_action_confirmation`, and must finalize only through the atomic episode/event function. Keep the existing customer-consent path and provider/operator 11/12 semantics separate.

The workflow remains inactive and synthetic-only; this was a metadata/query inspection, not an execution. No workflow edits or database writes were made.

## 5. Intake ingress: exact idempotency and immutable installation scope

The currently stored Intake SQL uses `ON CONFLICT ... DO NOTHING` and returns only `inserted` or `duplicate`. It also inserts `business_id` directly from the upstream resolver result (`$9::text`). A separate resolver reads the business line registry from an n8n Data Table and returns the matched row's Business_ID. This is not yet the same thing as an immutable installation Business_ID guard.

This creates two distinct ingress requirements:

### 4.1 Exact Provider tuple conflict

Before live Intake is allowed, its conflict branch must:
1. lock/read the already-stored Inbox row for the exact provider/environment/receive BIGINT key;
2. compare immutable provider metadata that the provider contract says must remain stable, including source endpoint, received_at, opaque destination-line reference and command classification, plus any approved minimized payload fingerprint if one is added;
3. return exact duplicate only when the immutable fingerprint matches;
4. otherwise emit a privacy-safe conflict outcome/diagnostic and prevent overwrite/reclassification/finalization as an ordinary duplicate.

### 4.3 Installation-binding read API (candidate)

Candidate function: `phase4_smsir.read_installation_business_binding()`.

- No caller-supplied Business_ID or selector.
- Reads exactly one `installation_binding` row for `binding_key='business_id'`.
- Returns only the Business_ID and non-secret binding version, or a typed `unavailable` outcome if absent, duplicate or malformed.
- Caller gets EXECUTE only; it receives no direct SELECT/UPDATE/DELETE/TRUNCATE on the binding table.
- Intended callers: trusted inbound Resolver before it returns a line as unique/token-ready; Intake ingress to compare the line-row Business_ID before Inbox insert; Primary/JIT suppression checks to derive the installation scope internally.
- Processor independently reads the same binding and compares it with the locked Inbox Business_ID; it does not trust a previously returned resolver value as the final database authority.
- The trigger in the storage draft rejects UPDATE/DELETE/TRUNCATE, but it does not protect against table owner/superuser disabling/dropping the guard. Owner membership and break-glass migration controls remain part of deployment design.
- The real Business_ID and evidence reference must be provisioned out-of-band by the approved owner process; never commit them to GitHub/chat.

F10 remains open until the actual row is owner-provisioned, the function exists with least privilege, and Resolver/Intake/Processor/Primary/JIT enforce the same binding.

### 4.2 Immutable installation scope at ingress

The unique verified business-line Data Table record is useful source validation, but it is not a server-enforced installation binding. Before Inbox INSERT:
- derive the expected Business_ID from an owner-controlled immutable value within the trusted database boundary;
- compare the resolver's matched business-line Business_ID against that value;
- reject a mismatch before storing the Inbox receipt;
- re-check the same scope inside the Processor function as defense in depth;
- prevent direct Runtime INSERT from bypassing this check, either by moving Intake to a narrowly scoped SECURITY DEFINER `accept_inbound_receipt` function or by a database trigger/constraint whose trusted expected ID cannot be changed by Runtime.

The existing table-level Runtime INSERT privilege means a resolver-side comparison alone is not a database enforcement boundary. A storage-only DDL candidate now defines `phase4_smsir.installation_binding` with a singleton key, non-empty Business_ID/version/evidence/provisioned-by fields, and UPDATE/DELETE/TRUNCATE mutation guards. The DDL deliberately inserts no real Business_ID. Its preflight requires `phase4.allow_ephemeral_schema_smoke='yes'`, which only the disposable CI job sets; this is an accidental-execution guard, not a privilege boundary. Disposable PostgreSQL 17 CI run 45329221460 (job 138226058902) successfully applied the draft, inserted only a synthetic binding inside a rollback-only transaction, verified the mutation guards, denied direct Runtime/Audit access, and ended with zero residual binding rows. Evidence: `PHASE4_SUPPRESSION_EPISODE_EVENT_PG17_DISPOSABLE_SCHEMA_SMOKE_EVIDENCE_2026-11-24.md`.

This closes only the storage-shape/parser/selected-privilege smoke. The live operational database still has no verified installation-binding row; no `read_installation_business_binding()` function or live Resolver/Intake/Processor/Primary/JIT check is implemented; the owner provisioning/update policy is not approved. F10 remains OPEN.

**Storage candidate and bounded test evidence — 2026-11-24:**

- The separate storage DDL now defines `phase4_smsir.installation_binding`: exactly one row keyed by `binding_key='business_id'`, carrying Business_ID, non-secret binding version, administrative evidence reference, provisioned-by reference and timestamp.
- UPDATE/DELETE row trigger and TRUNCATE statement trigger reject mutation; PUBLIC, Runtime and Audit are explicitly revoked from the table and guard function.
- DDL inserts no value. The only row used so far is the synthetic `BIZ-PG17-SYNTHETIC` inside a rollback-only test. The operational database still has no verified binding row.
- PostgreSQL 17 disposable run **45329221460**, job **138226058902**, passed parser/apply, synthetic binding readback, mutation guards, Runtime/Audit access denial, Episode/Event constraints and a real two-session partial-unique-index race. Residual binding/Episode/Event rows were all zero.
- Full evidence: `PHASE4_SUPPRESSION_EPISODE_EVENT_PG17_DISPOSABLE_SCHEMA_SMOKE_EVIDENCE_2026-11-24.md`.

**Required API surface (not yet implemented):**
- `read_installation_business_binding()` returns the one Business_ID + non-secret binding version or unavailable; it does not grant direct table SELECT.
- The Resolver must compare its matched line row to this returned ID before it emits unique/token-ready.
- `accept_inbound_receipt` must compare the resolver-supplied Business_ID to the same DB row before any Inbox insert.
- The Processor and `lookup_internal_stop` must independently check the DB binding again.
- Runtime/Resolver callers may receive only EXECUTE on the read function, never INSERT/UPDATE/DELETE/TRUNCATE on the binding table.

**Remaining status:** F10 is still open. No real installation value or owner-provisioning operation exists in the live database; the live resolver/Intake/Processor/Primary/JIT paths do not yet call the function, and actual HMAC/caller allowlist requirements remain open.

No raw message or mobile should be added to solve either issue. The conflict diagnostic schema and provider guarantees must be reviewed before implementation. Neither requirement is closed by the synthetic SE-15 model or the 39/39 business-scope reference model alone.

## 6. Initial lock-order findings (superseded by consolidated contract)

One consistent lock order is required across the STOP processor and lifecycle API:

- STOP processor: Inbox receipt row → Provider receive idempotency advisory lock → logical suppression-key advisory lock → matching active episode row → append event.
- Lifecycle API: perform an unlocked read only to discover the logical lock key → logical suppression-key advisory lock → re-read/lock episode row and revalidate it → append lifecycle event.
- No API may acquire a lock earlier in the chain after taking a later lock.
- Advisory hash collisions are acceptable only as harmless extra serialization; constraints remain the final correctness authority.
- The partial unique active-episode index protects against missing/incorrect advisory locking.
- The provider-event unique partial index protects exact provider-source uniqueness.
- A lifecycle transition cannot race a new STOP into reviving a historical episode. Both paths serialize on the same logical suppression-key lock.

The current reference model's SE-05 is not proof of these PostgreSQL semantics. Required database tests must use independent concurrent sessions/transactions against a disposable PostgreSQL 17 instance, force interleavings, and read back both active count and event/episode linkage after commit.

## 7. Lifecycle API and journal integrity

Candidate API: `phase4_smsir.transition_suppression_episode(...)`.

Required behavior:
- Discover the target episode and exact logical key, acquire the same logical-key advisory lock as STOP, then re-read/lock and validate the active episode.
- Require authenticated actor identity/class, approved transition reason, evidence reference, approved lifecycle policy reference, explicit legal/business-hold evaluation and an exact target status allowed by the owner-approved vocabulary.
- Require a unique operation UUID and canonical semantic fingerprint. Exact replay returns the original result; changed actor, authority, target, evidence, policy, hold outcome or effective timestamp fails closed.
- Append the lifecycle event and update only the episode's projection status in the same transaction.
- Do not accept timestamp-only transitions. `retain_until` never triggers a state transition.
- There is no general Runtime function to reactivate an arbitrary episode or write a caller-selected status. The exact allowed transition(s), actor classes, evidence source, and final status names are owner decisions still open.

## 8. Initial least-privilege findings (superseded by consolidated contract)

### Runtime role

The new episode and event base tables must have no direct Runtime INSERT/UPDATE/DELETE/TRUNCATE grants.

The inspected synthetic Processor's current node `Finalize Inbound Receipt Under Claim Token` executes `SET processing_status=$4::text` and takes the status from the upstream payload; its WHERE clause verifies the claim but does not independently authorize the requested status against a suppression-ledger read-back. The claim token prevents stale/unclaimed writes, but it is not authorization for an arbitrary terminal status.

**Inbox bypass condition — mandatory to resolve before using the atomic API:** the currently provisioned `phase4_smsir_runtime` has table-level `SELECT, INSERT, UPDATE` on `inbound_receipt_ledger`. That is broader than the proposed atomic completion boundary: it would allow a Runtime-connected workflow to set `processing_status='processed'` directly and bypass the episode/event/read-back function. Therefore the function contract is not enforceable while this table-level UPDATE grant remains.

Before any live Processor binding, choose and verify one of these enforcement approaches:
1. **Preferred API-only write boundary:** move Intake insert, Atomic Claim, claim recovery and terminal Inbox status transitions behind narrowly scoped `SECURITY DEFINER` functions; revoke direct Runtime table-level INSERT/UPDATE and grant EXECUTE only on the required function signatures.
2. **Transitional constrained boundary:** revoke table-level Inbox UPDATE, grant only the exact claim/heartbeat columns required by the existing claim worker, and add a non-SECURITY-DEFINER trigger guard so a Runtime direct statement cannot transition an Inbox row to `processed`; only the dedicated non-login function-owner execution context can perform the terminal transition. Intake duplicate-conflict handling must still be made atomic and privacy-safe.

Do not treat a column-level UPDATE grant on `processing_status` alone as sufficient: without the trigger/API restriction, Runtime could still forge `processed`. The actual grants, trigger execution identity and function-owner role must be verified with both positive and expected-denial tests under separate real logins. Do not widen the current Audit role.



- Runtime receives EXECUTE only on the reviewed STOP processing function and any separately approved narrow read/check function.
- The SECURITY DEFINER function owner should be a dedicated NOLOGIN role with only the minimum underlying object privileges. Do not use the existing superuser `crm_app` as an ordinary function owner or Runtime identity.
- Revoke default PUBLIC execute on functions and explicitly grant the approved function signature to `phase4_smsir_runtime`.
- Do not expose a caller-controlled function that accepts an arbitrary status or raw event JSON.
- Existing direct Inbox permissions and claim/Intake flows are not silently redesigned by this proposal; their interaction with the new atomic finalization API must be resolved before binding the function to live workers.

### Audit role

- Audit remains SELECT-only. It receives no DML or lifecycle function execution.
- Prefer a sanitized audit view that exposes opaque episode/event IDs, status, timestamps, event type and policy/evidence references without returning `recipient_token` or any phone/message data.
- Any raw-token forensic access needs a separate explicit policy and is not implied by the existing Audit role.

### Retention/purge authority

A future purge path must be a separate owner-authorized operation, check approved retention and legal/business holds, append a purge/audit record, and delete only eligible records in a deterministic transaction. Neither Runtime nor Audit gets purge permissions. This contract does not define retention duration or deletion timing.

## 9. Initial PostgreSQL 17 integration test plan

After owner policy decisions and a separate isolated PostgreSQL test database exist:

| Test | Required proof |
|---|---|
| PG-SE-01 | First STOP commits one episode, one provider event, and exactly one Inbox terminal update |
| PG-SE-02 | Exact receive replay commits no duplicate event/episode and returns the original safe result |
| PG-SE-03 | Same provider tuple with different source/logical fingerprint fails closed with no partial mutation |
| PG-SE-04 | Different receive IDs for the same active key serialize to one active episode and append both events |
| PG-SE-05 | Two truly concurrent STOP transactions for one key preserve the partial unique active index and both event rows |
| PG-SE-06 | STOP racing lifecycle transition has a deterministic serial outcome; no active-history overwrite |
| PG-SE-07 | Failed read-back or injected constraint/transaction error leaves Inbox unprocessed and no partial ledger state |
| PG-SE-08 | Missing key/retention/hold/installation binding returns unavailable/blocked, never clear |
| PG-SE-09 | Runtime can EXECUTE approved API but cannot directly mutate/delete episode or event base tables |
| PG-SE-10 | Audit can read only approved sanitized view and cannot mutate or execute lifecycle APIs |
| PG-SE-11 | Lifecycle exact replay is idempotent; conflicting operation-ID reuse is denied |
| PG-SE-12 | Retention purge path cannot run without explicit policy approval and a clear hold result |

The CI should create/discard a disposable Postgres 17 cluster or database, use independent connections for concurrency tests, and never connect to `crm_state`, n8n operational SQLite, SMS.ir, or a customer line. Fixture cleanup must be verified.

### Disposable PostgreSQL 17 storage/index/privilege smoke — bounded evidence only

The storage-only draft was applied in an ephemeral PostgreSQL 17 service, not the operational database:
- Run **45329221460**, job **138226058902**, success.
- Applied the candidate `installation_binding`, Episode and Event objects in a disposable database/schema with temporary NOLOGIN owner/Runtime/Audit roles.
- Verified synthetic binding insert/read, UPDATE/DELETE/TRUNCATE guard, Runtime/Audit no direct binding access, one-active partial unique index, superseded history plus new active episode, Provider event uniqueness, lifecycle CHECK, partial retention tuple rejection, and BIGINT maximum/overflow.
- Two independent psql sessions raced for one logical key; one inserted and held its transaction, the other was rejected by `inbound_suppression_episode_one_active_uq`. Final readback showed one row/one active episode; test fixture cleanup succeeded.
- Post-rollback residual counts: installation binding **0**, Episode **0**, Event **0**.
- Evidence: `PHASE4_SUPPRESSION_EPISODE_EVENT_PG17_DISPOSABLE_SCHEMA_SMOKE_EVIDENCE_2026-11-24.md`.

**Limit:** no atomic SECURITY DEFINER APIs exist yet; this does not prove Inbox/episode/event transaction atomicity, advisory-lock execution, lifecycle-vs-STOP race, real Runtime/Audit authentication, a real Business_ID row or resolver wiring. F8/F10/F11/F12 remain open. This is neither migration approval nor a T-series test.



The storage-only draft was applied and tested in ephemeral PostgreSQL 17, not the operational database:
- Run **45329221460**, job **138226058902**, success.
- Applied the candidate installation_binding, Episode and Event tables/indexes/guard in a disposable crm_state/phase4_smsir schema.
- Verified synthetic singleton binding insert/read, UPDATE/DELETE/TRUNCATE rejection, Runtime/Audit base-table access denial, one-active partial unique invariant, preserved superseded history/new active episode, Provider event uniqueness, lifecycle event CHECK, retention tuple CHECK, BIGINT max and overflow.
- Two actual psql sessions raced for the same logical active key; one inserted and held the transaction, the second was rejected by `inbound_suppression_episode_one_active_uq`. Final state was one row/one active; test fixture was then deleted.
- Final readback after rollback/cleanup: `residual_installation_binding_rows=0`, `residual_episode_rows=0`, `residual_event_rows=0`.
- Evidence: `PHASE4_SUPPRESSION_EPISODE_EVENT_PG17_DISPOSABLE_SCHEMA_SMOKE_EVIDENCE_2026-11-24.md`.

**Scope limit:** no atomic SECURITY DEFINER API function exists yet; no end-to-end Inbox/Episode/Event transaction, advisory-lock processor behavior, lifecycle-vs-STOP race, actual Runtime/Audit n8n authentication, real Business_ID binding, HMAC runtime or production role grants were tested. This is not migration approval and does not close F8/F10/F11/F12.



A separate GitHub Actions workflow applied the current storage-only DDL to an ephemeral PostgreSQL 17 service container. This did not connect to operational `crm_state`.

- Latest run **45329221460**, job **138226058902**, head commit `55e43b1c3e9c8bc63607b7179eab89340fc7fe81` — success. It reran the corrected storage/concurrency suite after the installation-binding DDL addition.
- Two independent sessions raced to insert the same active logical key. The second INSERT was rejected by `inbound_suppression_episode_one_active_uq`; readback proved exactly one episode and one active row.
- The updated DDL adds `phase4_smsir.installation_binding`. The smoke inserted a synthetic row inside a rollback-only transaction and verified UPDATE/DELETE/TRUNCATE are rejected by the immutable-binding trigger.
- Runtime had no direct SELECT/INSERT/UPDATE/DELETE/TRUNCATE privilege on `installation_binding`; Audit had no direct SELECT/DML/TRUNCATE privilege on it. Runtime direct DML on Episode/Event and Audit direct SELECT/DML/TRUNCATE on Episode/Event were also denied.
- The tested BIGINT maximum/overflow boundary and retention tuple CHECK behaved as expected.
- Final cleanup/readback: zero residual installation-binding, episode and event rows.
- [Open the latest disposable PostgreSQL 17 CI run](https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/actions/runs/45329221460).
- Detailed log/evidence report: `PHASE4_SUPPRESSION_EPISODE_EVENT_PG17_DISPOSABLE_SCHEMA_SMOKE_EVIDENCE_2026-11-24.md`.

This closes only the storage/index/selected base-table privilege smoke. It does **not** implement or execute `accept_inbound_receipt`, `record_unmatched_internal_stop`, claim/finalize APIs, Inbox+Episode+Event atomicity, PostgreSQL ingress fingerprint comparison, advisory lock order, lifecycle-vs-STOP races, function EXECUTE grants or actual n8n credential authentication. The PG-SE-01..PG-SE-12 API integration plan remains open; no persistent DDL is authorized by this result.

The in-memory reference model separately passed **16/16 scenarios / 63 assertions** on run 45326275260 and was rerun unchanged at 45327626488. These are separate evidence layers; do not combine counts.

## 10. Unresolved gates — do not assume

1. Owner-approved retention basis, duration, start clock, repeated STOP refresh rule, legal/business holds, archive and deletion.
2. Exact reactivation/supersession evidence sources and authorized actor classes; status vocabulary.
3. Key custody, backup, recovery, rotation and retirement policy.
4. Immutable installation Business_ID binding: the storage draft now defines a one-row table and UPDATE/DELETE/TRUNCATE guard, but it deliberately seeds no real value; the owner-controlled provisioning step and safe DB read/check functions remain unimplemented.
5. Provider contract guarantees for SMS.ir Receive ID, environment/source scope, immutable receipt fields, and line reference semantics.
6. Whether provider/operator `11` remains wholly separate from this internal STOP ledger (current V1 contract says it does).
7. Actual n8n Crypto v2 HMAC runtime credential test.
8. PostgreSQL Runtime/Audit independent passwords, LOGIN enablement, n8n credential creation and real connection/deny probes.

Until those gates close, do not apply either existing Phase 4 draft SQL file, create the new episode/event objects, grant Runtime access to them, rebind Intake/Claim/Processor, or activate/publish any workflow.

## 11. Non-actions

- No SQL migration or function was created/executed against any database.
- No n8n workflow, node or credential was changed, bound, activated, published or executed.
- No role, grant, table, row or customer data changed.
- No provider request, SMS or customer send occurred.
- No Phase 1/Stage resource was changed.

