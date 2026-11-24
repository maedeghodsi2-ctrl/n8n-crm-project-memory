# Phase 4 — Suppression episode and append-only lifecycle audit design candidate — 2026-11-24

**Classification:** DOCS-ONLY DESIGN CANDIDATE / STATIC CONSISTENCY REVIEW  
**Status:** PROPOSED — NOT OWNER-APPROVED, NOT IMPLEMENTED, NOT EXECUTED  
**Scope:** Business-local unknown-sender internal STOP suppression, repeated STOP events, explicit reactivation/supersession, and retention/lifecycle evidence.

Inbound route/HMAC contract: `PHASE4_INBOUND_ROUTING_AND_HMAC_HANDOFF_CONTRACT_CANDIDATE_2026-11-24.md`. Corrected route-decision contract: `PHASE4_RESOLVER_DECISION_LOGIC_CORRECTION_CANDIDATE_2026-11-24.md`. Primary API/caller matrix: `PHASE4_SUPPRESSION_POSTGRES_ATOMIC_API_AND_PRIVILEGE_CONTRACT_DRAFT_2026-11-24.md`. Supplemental lock-order and PG-SE test matrix: `PHASE4_SUPPRESSION_LEDGER_ATOMIC_SQL_AND_PRIVILEGE_API_CONTRACT_CANDIDATE_2026-11-24.md`. The older `database/functions/2026-11-24_phase4_suppression_episode_atomic_api_contract.md` is retained as an initial static findings supplement. All are non-executable design candidates.

## 1. Confirmed conflict in the current physical draft

The current draft `database/schemas/2026-11-21_phase4_inbound_suppression_ledger_draft.sql` defines the primary key as:

`(business_id, suppression_scope, channel, key_version, recipient_token)`

The SQL comment also sketches an `INSERT ... ON CONFLICT ... DO UPDATE SET status='active'` operation.

This combination supports one physical row per logical token for the entire lifetime of the database. It does **not** preserve multiple suppression episodes for that same token.

Counterexample:

1. Unknown sender issues STOP; logical key K creates row R1 with status active.
2. A future, separately authorized lifecycle event moves R1 to `superseded` (or another non-active state) while retaining its history.
3. The same sender later issues another STOP. HMAC, business, channel and key version produce the exact same logical key K.
4. The old composite primary key conflicts with the new episode. A generic upsert that changes R1 back to active destroys the historical meaning of the prior transition and can overwrite its state without a separate lifecycle event. Refusing the conflict instead means the new STOP cannot be recorded as a new episode.

Therefore the current composite primary key is incompatible with a durable historical lifecycle **unless** the system permanently forbids a later episode or deletes/rewrites historical rows. Neither behavior is authorized or acceptable as an implicit implementation.

This finding is independent of the unresolved retention duration.

## 2. Recommended data-model direction (candidate only)

Separate the **current suppression episode** from the **immutable event history**.

### A. Episode/projection table

Candidate logical fields:

- `suppression_id UUID PRIMARY KEY` — identity of one suppression episode.
- `business_id`, `suppression_scope`, `channel`, `key_version`, `recipient_token` — exact business-local matching key; no raw/canonical mobile or message.
- `status` — active state plus only those non-active states later approved by the owner. Do not implement timestamp-derived expiry.
- `effective_at` — time this particular episode became effective.
- `retain_until` — retention deadline only; never a STOP expiry or outbound-clearance rule.
- `retention_policy_id` and `retention_policy_version` — immutable reference to the exact policy that produced the stored deadline.
- `retention_clock_started_at` — the exact timestamp used as the policy clock anchor, once that anchor is approved.
- First/last provider provenance: provider/environment/receive ID/source endpoint/opaque destination-line reference.
- `created_at` and `updated_at`.

Candidate uniqueness:

`UNIQUE (business_id, suppression_scope, channel, key_version, recipient_token) WHERE status = 'active'`

This is a **partial unique index**, not a primary key. It allows old non-active episodes to remain auditable and a later STOP to create a new episode, while still preventing two concurrently active episodes for the same exact HMAC key/version.

The exact status vocabulary and whether the initial release needs any non-active status remain policy decisions. A fail-closed first release may retain only active episodes and defer reactivation/supersession entirely.

### B. Append-only suppression event journal

Store each distinct provider STOP receipt and each authorized lifecycle action as a durable event linked to the episode. Candidate fields:

- `event_id UUID PRIMARY KEY`
- `suppression_id UUID` (nullable only for a rejected/unresolved event that must itself be audited; if such events are not retained, omit that behavior)
- `event_kind` (e.g. provider STOP observed, duplicate STOP observed, authorized lifecycle transition)
- `idempotency_key` and a unique source constraint
- Provider provenance for inbound events: provider name, environment, receive ID, source endpoint and opaque destination-line reference
- Lifecycle provenance for a state transition: previous status, resulting status, authenticated actor ID, actor class, reason code, evidence reference, authorization/policy reference, retention/hold evaluation reference, effective timestamp and recorded timestamp
- No raw phone, canonical mobile, raw message, HMAC input, secret, or routable destination.

Recommended source idempotency boundaries:

1. Provider observation: unique `(provider_name, provider_environment, provider_receive_id)`. Replaying the same provider receive ID must not create a second event or episode.
2. Lifecycle action: unique owner/administrative `operation_id`. Retrying the same authorized operation must return the prior result, not apply the transition twice.

The event journal must be append-only for application roles. Corrections should be compensating events, not mutation of old evidence rows. Retention/deletion of the journal itself remains subject to the still-unapproved retention policy and legal holds; "append-only" does not silently imply indefinite storage.

## 3. Required transaction behavior

### First STOP for an unseen token

1. Validate the fixed installation Business_ID, line, exact command and canonicalizer result.
2. Generate the HMAC transiently and sanitize the output.
3. Resolve the active retention policy and hold state. If unavailable/ambiguous, fail closed and do not finalize the Inbox receipt as processed.
4. Insert a new episode with active status, policy/version and calculated retention metadata.
5. Insert the provider event with its unique receive ID.
6. Read back the exact episode and event keys.
7. Finalize the claimed Inbox receipt only after the transaction/readback is verified.

### Repeated STOP while an episode is already active

- Same provider receive ID: Inbox/event uniqueness makes the replay a no-op.
- Different provider receive ID but same HMAC key: append one new provider-observation event; update only last-seen/provider metadata and refresh `retain_until` according to the then-active approved policy. Preserve the episode ID, first-seen provenance and original effective time.
- No active retention policy, ambiguous clock anchor, or failed hold evaluation: do not finalize the Inbox receipt. Never keep a stale deadline while claiming the replay was accepted.

### STOP after a prior authorized lifecycle transition

- Do not reactivate or overwrite the old non-active episode.
- Create a new episode ID for the new STOP, using the same logical HMAC key.
- The partial unique active index ensures only one active episode per logical key/version.
- Append a new provider event linked to the new episode.
- If a concurrent STOP wins the active-index race, the losing transaction must re-read the existing active episode, append its observation idempotently and verify the exact active episode; it must not create a second active row or mutate old lifecycle evidence.

### Authorized lifecycle transition

- A generic STOP upsert is never allowed to set an inactive episode back to active or move an active episode to a non-active state.
- Transition must lock the exact active episode, verify the approved reactivation source/actor/evidence, verify current retention policy and legal-hold result, insert the lifecycle event, update the projection, and read both back in one transaction.
- No timestamp-only transition. `retain_until` passing does not itself change status and never makes an outbound check clear.
- Missing actor/evidence/policy/hold result, stale operation, ambiguous readback or duplicate conflicting operation returns unavailable/blocked.

## 4. Idempotency fingerprint hardening

The reference model includes two exact-replay rules that should be carried into a future database implementation:

1. A provider event is not an exact replay merely because `provider_name + environment + receive_id` matches. The saved immutable source fingerprint must also match the logical suppression key, source endpoint, opaque destination-line reference and received timestamp. Reuse of a provider receive tuple with conflicting material must fail closed; it must not silently return the earlier event as if the payload were identical.
2. A lifecycle operation replay is exact only when the semantic operation fingerprint matches, including episode ID, target status, authorization context, actor ID/class, reason, evidence reference, policy/hold references, hold result and effective transition timestamp. Reuse of an operation ID with changed evidence, actor/authorization state, hold outcome or effective time must fail closed.

The fingerprint is metadata derived from already-approved opaque/event fields; it must not include raw mobile, message text, canonical phone, HMAC input, secret or token values in logs. The exact database representation and canonical serialization remain implementation details for the later SQL/API review.

### 4.1 Least-privilege boundary to design before DDL

The existing `phase4_smsir_runtime` role is only documented with Inbox SELECT/INSERT/UPDATE. It has no grant on a suppression ledger (which does not yet exist) and no access to `inbound_action_confirmation`.

The consolidated API/privilege contract now selects the **API-only Inbox write boundary**; do not treat the earlier column-limited alternative as a second approved path. The existing Runtime role's table-level Inbox INSERT/UPDATE grants are not compatible with atomic Episode/Event finalization.

Required target:
- All operational Inbox writes (accept receipt, claim/recovery, known-command completion/retry and unmatched STOP Episode/Event/finalization) move behind narrowly typed PostgreSQL functions owned by a dedicated NOLOGIN Phase 4 role.
- Runtime has no direct Inbox INSERT/UPDATE, no Episode/Event DML and no direct token-bearing table SELECT. It receives EXECUTE only on approved API functions plus narrowly scoped safe reads.
- Audit receives only a reviewed redacted/sanitized view or aggregate APIs; never raw recipient_token or base-table write permissions.
- Lifecycle transition remains separate from ordinary Runtime, with an authenticated owner-approved operator boundary.
- Event history is not UPDATE/DELETE/TRUNCATE accessible to Runtime or Audit; any purge path is separately authorized and auditable.
- Keep existing inactive direct-SQL Intake/Claim workflows unchanged until replacement APIs are built, tested and the workflow graphs are converted; do not rebind them to the limited Runtime role in their current form.

Canonical expanded contract: `PHASE4_SUPPRESSION_POSTGRES_ATOMIC_API_AND_PRIVILEGE_CONTRACT_DRAFT_2026-11-24.md`. It defines the candidate API signature matrix, DB installation binding, Inbox API conversion map and current grant gap. The supplementary SQL/locking/test contract is `PHASE4_SUPPRESSION_LEDGER_ATOMIC_SQL_AND_PRIVILEGE_API_CONTRACT_CANDIDATE_2026-11-24.md`; use its Inbox-first lock order and PG-SE-01..20 API integration matrix. Both are design candidates; neither creates or authorizes a live change.

The storage-only DDL/CI result is bounded to PostgreSQL 17 storage/index/selected direct-privilege smoke, not the atomic functions. See `PHASE4_SUPPRESSION_EPISODE_EVENT_PG17_DISPOSABLE_SCHEMA_SMOKE_EVIDENCE_2026-11-24.md`.

No role, grant, function or persistent database object is created by this candidate.

## 5. Synthetic reference-model acceptance matrix and CI evidence

The model is **synthetic reference-model evidence only**, not T-series/production acceptance.

| Case | Scenario | Model result |
|---|---|---|
| SE-01 | First STOP creates one active episode and one source event | PASS |
| SE-02 | Same provider receive ID and exact source fingerprint replay | PASS — idempotent |
| SE-03 | New receive ID while active | PASS — append event, keep first provenance, refresh test retention |
| SE-04 | STOP after authorized supersession | PASS — create a new episode; preserve old episode |
| SE-05 | Two serialized/interleaved unique STOP receives | PASS — one active episode, two source events |
| SE-06 | Missing/unapproved retention policy or incomplete hold evaluation | PASS — unavailable, no mutation |
| SE-07 | Active episode past `retain_until` | PASS — blocked, never clear |
| SE-08 | Lifecycle transition missing actor/evidence/policy/hold proof | PASS — rejected |
| SE-09 | Caller attempts to inject lifecycle status through generic STOP | PASS — rejected |
| SE-10 | Exact lifecycle operation replay | PASS — one transition event |
| SE-11 | Reused lifecycle operation ID with changed evidence/effective time/authorization context | PASS — conflict rejected |
| SE-12 | Event-journal mutation/deletion through the reference API | PASS — no API path |
| SE-13 | Business-scoped HMAC lookup | PASS — no cross-business suppression |
| SE-14 | Provider receive ID reused for a different logical HMAC key | PASS — fail closed |
| SE-15 | Same provider receive tuple replayed with changed line provenance | PASS — fail closed |
| SE-16 | Inbox receipt replay with same Provider key | Exact immutable minimized projection is duplicate_noop; changed immutable field is review_required with safe field names only; preserve original; reject Number/overflow/PII extras |

**GitHub Actions result — latest model revision:**
- Workflow: `.github/workflows/phase4-suppression-episode-lifecycle-reference-model.yml`
- Model: `tests/phase4_suppression_episode_lifecycle_reference_model_v1.js`
- Run **45326275260**, job **138216510741** — success: **16/16 scenarios, 63 assertions, zero failures**.
- Unchanged-source repeat confirmation: run **45327626488**, job **138220909900** — success, **16/16 and 63 assertions**; source blob SHA at the run commit equals current model SHA `ce0d4171bd94b806baa9f3e91932f2e2b35dbfcd`. Do not aggregate the two identical-source runs.
- [Open the repeat-confirmation CI run](https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/actions/runs/45327626488).
- Detailed scope and evidence limits: `PHASE4_SUPPRESSION_EPISODE_LIFECYCLE_REFERENCE_MODEL_EVIDENCE_2026-11-24.md`.

The 14/48, 15/53 and 16/62 runs are historical/superseded by the 16/63 revision; do not add results across runs.

**Evidence limits:** SE-05 is only serialized/interleaved in-memory logic, not a PostgreSQL concurrent transaction test. SE-12 validates the reference API surface, not database permissions or triggers. The model does not test PostgreSQL partial unique indexes, advisory locks, FKs, role grants, n8n Crypto credential/runtime, legal retention, approved reactivation authority, provider APIs or real dispatch. The synthetic policy fixture is not an owner-approved retention policy.

### PostgreSQL 17 disposable storage/index/privilege evidence — bounded pass

The storage-only DDL candidate was applied solely to an ephemeral GitHub Actions PostgreSQL 17 service container, followed by a two-session same-key race and rollback-only base-table privilege checks.

- Latest run **45328255629**, job **138222948846** — success, head commit `3049dda3312851a513ebc01c0c4a6b892cad436d`. It reran the corrected two-session storage test after the installation-binding DDL addition.
- Two independent sessions raced to insert the same active logical key; the second insert was denied by `inbound_suppression_episode_one_active_uq`, and readback confirmed exactly one episode/one active episode.
- The updated DDL includes `phase4_smsir.installation_binding`; a synthetic row was inserted in a rollback-only test and UPDATE/DELETE/TRUNCATE were rejected by its trigger. Runtime and Audit have no direct access to that table.
- Runtime direct DML (INSERT/UPDATE/DELETE/TRUNCATE) on the new episode/event tables and Audit direct SELECT/DML/TRUNCATE were denied.
- BIGINT maximum/overflow and the tested retention tuple CHECK were validated; final rollback readback showed zero residual installation-binding, Episode and Event rows.
- [Open the latest disposable PostgreSQL 17 run](https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/actions/runs/45328255629).
- Detailed evidence: `PHASE4_SUPPRESSION_EPISODE_EVENT_PG17_DISPOSABLE_SCHEMA_SMOKE_EVIDENCE_2026-11-24.md`.

**Scope boundary:** this is real PostgreSQL 17 storage/index/selected base-table privilege evidence in a disposable database. It does not prove atomic SECURITY DEFINER function behavior, Inbox+Episode+Event finalization, PostgreSQL ingress duplicate comparison, lifecycle-vs-STOP locking, function EXECUTE grants, actual n8n authentication, owner tamper-resistance, retention policy or any operational schema deployment. Do not treat it as closure of PG-SE-01..PG-SE-20 or production readiness.

## 6. Owner-policy choices still deliberately unresolved

This candidate does not invent:

1. Retention basis, duration, clock start, repeated-STOP refresh rule, legal/business hold, archive and deletion schedule.
2. Which exact evidence source can reactivate or supersede a STOP: verified `شروع`, external provider/operator re-subscription, manually evidenced owner decision, or a combination. These must not be conflated.
3. Which actor identities/classes can authorize lifecycle transitions and what evidence reference is sufficient.
4. Whether non-active status should be called `superseded`, `released`, or another state; `expired` must not be interpreted as a timestamp outcome.
5. Whether provider/operator `11` remains wholly separate from this internal STOP ledger in V1 (current contract says it does); no broadening is proposed here.

Until these are approved, physical Inbox/Ledger migration, operational Processor/Primary/JIT HMAC wiring and customer dispatch remain blocked.

## 7. Non-actions

- No SQL was executed against `crm_state`; no schema, table, index, function, role or grant was changed.
- No n8n workflow/node/credential was modified or executed.
- No credential secret, key, phone/mobile, customer row, message, HMAC input or production token was read.
- No provider GET/POST, SMS/customer dispatch, workflow activation/publication, container restart, migration/cutover or Phase 1/Stage change occurred.

