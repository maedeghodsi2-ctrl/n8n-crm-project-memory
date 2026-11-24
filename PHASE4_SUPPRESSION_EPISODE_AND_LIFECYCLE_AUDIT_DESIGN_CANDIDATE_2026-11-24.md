# Phase 4 — Suppression episode and append-only lifecycle audit design candidate — 2026-11-24

**Classification:** DOCS-ONLY DESIGN CANDIDATE / STATIC CONSISTENCY REVIEW  
**Status:** PROPOSED — NOT OWNER-APPROVED, NOT IMPLEMENTED, NOT EXECUTED  
**Scope:** Business-local unknown-sender internal STOP suppression, repeated STOP events, explicit reactivation/supersession, and retention/lifecycle evidence.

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

## 4. Least-privilege boundary to design before DDL

The existing `phase4_smsir_runtime` role is only documented with Inbox SELECT/INSERT/UPDATE. It has no grant on a suppression ledger (which does not yet exist) and no access to `inbound_action_confirmation`.

Do not simply grant the future Runtime role unrestricted UPDATE on the episode table: that would let the worker directly change lifecycle status. Before DDL, define one of these controlled interfaces and test it:

- narrow column-level privileges that allow provider metadata/approved retention refresh but not lifecycle status changes, plus a separately authorized transition path; or
- a carefully reviewed database routine with fixed search path, constrained ownership, explicit inputs, row locking, idempotency, append-only event insertion and no broad table privileges to the caller.

The lifecycle audit journal should not be UPDATE/DELETE accessible to ordinary Runtime or Audit roles. Any cleanup/purge worker must be separately authorized by the retention policy and must produce auditable purge evidence. Do not widen the existing Audit role beyond its reviewed Inbox SELECT boundary.

No role, grant, function, table, index or credential is created by this candidate.

## 5. Minimum synthetic acceptance matrix for the candidate

These are **proposed, unexecuted** tests, not T-series passes:

| Case | Scenario | Required result |
|---|---|---|
| SE-01 | First STOP for an unseen token | One active episode and one unique provider event |
| SE-02 | Same provider receive ID replayed | No duplicate event/episode; original receipt result returned |
| SE-03 | New receive ID, same active token | Same active episode; append observation; first provenance preserved |
| SE-04 | Same token after a verified prior supersession/reactivation | New episode ID; old episode/event history unchanged |
| SE-05 | Two concurrent new STOPs for the same key | Exactly one active episode; both distinct provider observations auditable |
| SE-06 | Generic STOP upsert attempts to reactivate a non-active episode | Rejected; no status mutation |
| SE-07 | Generic worker attempts active → non-active status change | Rejected; no lifecycle event/state mutation |
| SE-08 | Lifecycle operation replay with same operation ID | Idempotent; one transition event |
| SE-09 | Same operation ID with conflicting actor/evidence/target | Fail closed; no second transition |
| SE-10 | Active row is past `retain_until` | Still blocked/unavailable; never clear |
| SE-11 | Retention policy/clock/hold is missing on a new or repeated STOP | Inbox is not finalized as processed; no stale deadline is accepted |
| SE-12 | Lifecycle journal update/delete attempted by Runtime/Audit role | Permission denied |
| SE-13 | One retained HMAC key is missing during lookup | unavailable; no send |
| SE-14 | Different Business_ID has same token string | No cross-business suppression; only exact installation scope is queried |
| SE-15 | Same provider receive tuple is replayed with changed source endpoint, opaque line reference, time or logical key | Conflict; no new episode/event and no silent replay acceptance |

All tests must use synthetic non-routable fixtures, run with execution-data retention disabled, and verify exact fixture cleanup. No provider request or message send.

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

