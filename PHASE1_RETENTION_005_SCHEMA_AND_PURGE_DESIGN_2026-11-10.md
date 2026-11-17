# Phase 1 — Migration 005 Retention Registry and Content Redaction Design

**Date:** 2026-11-10  
**Status:** Architecture draft only. No migration 005 SQL, policy duration, database write or purge job has been created.  
**Depends on:** Canonical migrations 001–004; owner-approved retention periods, legal-hold scope and conflict-disposition rules.

## 1. Decision and scope

Migration 005 is separate from identity lifecycle Migration 004.

- Migration 004 is identity-only. Its source review is complete and aggregate CI run 42887460253 passed PostgreSQL 17.11 apply/smoke/rollback plus M004 identity and M003 provider-ordering concurrency. The owner's local Docker rehearsal and any application to the owner's crm_state database remain NOT RUN.
- Migration 005 will add the policy registry, per-record expiry metadata, legal holds, conflict disposition and bounded content redaction.
- No retention duration is selected here. Every production retention class requires an owner-approved policy row and approval reference before content is accepted under that class.
- No automatic deletion of customer snapshots, identity bindings, provider identifiers or audit trails is implied by the generic content-redaction worker.
- The original Customer_State and CRM_Final sheets stay read-only. PostgreSQL remains the proposed operational writer only after the persistence gates pass.

This document is a design checkpoint, not permission to apply DDL.

## 2. Actual content inventory in migrations 001–003

The mapping below was derived from the current SQL table definitions, not from inferred CRM field names.

| Table | Content-bearing fields | Current expiry metadata | Eligibility gate before redaction |
|---|---|---|---|
| `inbound_messages` | `canonical_payload`, `payload_reference` | `retention_until` | Only terminal completed events; unresolved identity review, retry, processing, review_required and dead-letter rows stay protected until an explicit disposition permits expiry |
| `inbound_conflicts` | `conflicting_identity`, `diagnostic` | None | Explicit conflict disposition and expiry |
| `provider_update_journal` | `canonical_payload` | `retention_until` | Only terminal dispatched/ignored updates; unresolved/review-held rows stay protected |
| `provider_update_conflicts` | `conflicting_payload`, `conflicting_metadata` | None | Provider-update hold/conflict must be explicitly resolved and expiry reached |
| `customer_state_events` | `extraction_delta`, `field_provenance`, `warnings` | None | Only committed/no_change (or a separately approved terminal disposition); pending/conflict/review_required stays protected |
| `customer_state_event_conflicts` | `conflicting_extraction_delta`, `conflicting_field_provenance`, `conflicting_warnings` | None | Explicit conflict disposition and expiry |
| `response_results` | `response_text`, `response_payload`, `guard_decision` | None | Linked outbound intent must be terminal; no pending/attempting/unknown send; review-required result needs disposition |
| `response_result_conflicts` | `conflicting_response_text`, `conflicting_response_payload`, `conflicting_guard_decision` | None | Explicit conflict disposition and expiry |
| `outbound_outbox` | `message_payload` | None | Only accepted/rejected/cancelled; pending/attempting/unknown must never be redacted |
| `outbound_intent_conflicts` | `conflicting_message_payload`, recipient/conversation detail | None | Explicit conflict disposition and expiry |
| `outbound_delivery_receipts` | `receipt_payload` | None | Only applied receipts or an explicitly resolved terminal receipt; pending_link/review_required stays protected |
| `outbound_receipt_conflicts` | `conflicting_receipt_payload` | None | Explicit conflict disposition and expiry |
| `coordinator_events` | `event_metadata` | None | Event-type-specific policy; keep operational fields required for incident/fencing review |
| `customer_state` | `state_document` | None | Not part of generic TTL redaction; use a separate customer archive/erasure workflow |
| `identity_operations` (Migration 004) | `request_payload`, `result_payload`, reason/evidence/approval references | None | Separate identity-audit class; no generic payload purge until owner/legal retention is approved |
| `provider_update_operations` | `operation_metadata`, reason and approval reference | None | Separate operator-audit class; no generic payload purge until approved |

Other structural fields such as update IDs, idempotency keys, row IDs, sequence numbers, state versions, statuses and timestamps are not automatically classified as harmless. They can still be personal or linkable identifiers and require an explicit metadata-retention decision.

## 3. Proposed schema components

### 3.1 Immutable policy registry

Proposed table: `crm_control.retention_policies`.

Required fields:

- `policy_id` UUID primary key;
- `business_id`;
- constrained `record_class`;
- positive `retention_days` (no default);
- `policy_version`;
- `effective_from`, optional `effective_until`;
- `approved_by`, `approved_at`, non-empty `approval_reference`;
- created timestamp and actor;
- immutable policy version after use.

Constraints:

1. Unique `(business_id, record_class, policy_version)`.
2. At most one current active policy per `business_id + record_class`.
3. No implicit global fallback and no default duration.
4. A policy is not active until approval metadata is complete.
5. A replacement policy closes the prior policy period and creates a new version; existing rows keep the policy version assigned at insert.

The exact class enumeration is a migration freeze decision. Initial candidates are the content classes in the inventory table above. Identity audit, provider operator audit and customer-state snapshot classes must be explicit; they must not inherit the ordinary message-content TTL.

### 3.2 Row-level retention metadata

Each supported content-bearing row receives:

- `retention_policy_id` (FK to the immutable policy version);
- `retention_until`;
- `content_purged_at`;
- optionally `content_sha256` / `detail_sha256` where the current schema does not already retain a stable fingerprint.

Migration 005 must reuse the existing `retention_until` columns in inbound_messages and provider_update_journal, adding the policy reference and purge marker rather than duplicating expiry fields.

A controlled insert-time policy resolver must calculate `retention_until` in PostgreSQL from the active policy. It must reject a new content row if that business has no approved policy for the record class. A caller, LLM or n8n expression must not choose an arbitrary expiry.

The implementation must use an explicit, reviewable table-to-class mapping. Do not silently infer record class from arbitrary JSON.

### 3.3 Conflict disposition before expiry

Most conflict tables have no explicit resolution state. Several uniqueness constraints also include the conflict JSON itself. A purge cannot safely replace those JSON fields with empty objects unless the design first preserves an immutable fingerprint and a disposition outcome.

Migration 005 must therefore define an explicit disposition record/contract for at least:

- inbound_conflicts;
- provider_update_conflicts;
- response_result_conflicts;
- customer_state_event_conflicts;
- outbound_intent_conflicts;
- outbound_receipt_conflicts.

Required disposition fields: terminal disposition status, resolved timestamp, actor, reason, approval/evidence reference, and an immutable fingerprint of the conflicting detail. Provider-update disposition must integrate with the existing Migration 003 audited hold-resolution APIs; it must not create a parallel conflict authority.

Until a conflict is terminally disposed, its detail is not purge-eligible even when a nominal expiry timestamp has passed.

### 3.4 Legal holds

Proposed hold model:

- `crm_control.retention_holds`: hold ID, business, active/released state, reason, authority/evidence reference, approved actor, issue/release timestamps and idempotency key.
- `crm_control.retention_hold_targets`: hold ID, business, target type, target key and optional record class.

The first implementation should explicitly support record, customer, conversation and business scopes. Hold creation/release must be audited and idempotent. Purge workers must fail closed when a target cannot be resolved or when hold scope is ambiguous.

A released hold is not a deletion instruction; it merely removes the hold barrier. Normal policy expiry and all other eligibility checks still apply.

### 3.5 Bounded purge run ledger

Proposed tables:

- `crm_control.retention_purge_runs`: run ID, business, actor/worker, start/end, status and bounded parameters.
- `crm_control.retention_purge_run_items`: run ID, record class/table, policy version, examined/redacted/skipped/held/error counts and completion timestamp.

No raw content, provider payload or secret should be copied into the purge ledger. A per-row audit trail is not required if the row retains `content_purged_at`, policy reference and content fingerprint; run-level aggregate evidence is sufficient unless an owner/legal rule requires individual events.

## 4. Redaction semantics and idempotency

The operation is content redaction, not deletion of the canonical event or ordering ledger.

- Non-null JSON objects become an empty object only after their original detail fingerprint is preserved.
- JSON arrays become an empty array only after their original detail fingerprint is preserved.
- Text fields may become NULL only after associated CHECK constraints are deliberately revised. For example, response_results currently requires response_text for guard_approved results; Migration 005 must explicitly permit NULL only when `content_purged_at` is set.
- Non-null payload_reference fields are cleared after external-object deletion/confirmation; the SQL purge must not claim to erase object-store copies it cannot reach.
- The original logical row ID, idempotency scope, status and ordering metadata remain unless a separate approved identifier-erasure design changes the foreign-key model.
- The purge operation sets `content_purged_at` exactly once and is safe to replay.
- The purge never changes an outcome from unknown to accepted/rejected, never changes a customer-state version, and never advances a provider cursor.

### Unique-key hazard

Some conflict tables use full JSON/text detail as part of their UNIQUE key. Redacting that detail can create collisions between previously distinct conflict rows. Before any redaction, Migration 005 must add immutable conflict/detail fingerprints and migrate uniqueness to those fingerprints, preserving original row identity and replay behavior. It must not simply update JSON to `{}` under the existing unique constraints.

### Identifier-retention boundary

Current foreign keys and idempotency keys include provider identifiers such as `platform_user_id` and `conversation_id`. Inbound identity binding also includes platform_user_id in its composite FK. These identifiers may be personal/linkable data, even though they also support exact identity resolution and replay detection.

Therefore:

- generic payload redaction must not be described as complete personal-data erasure;
- Migration 005 must separately define which provider identifiers are retained, pseudonymized or eligible for deletion;
- any plan to erase platform_user_id/conversation_id must first redesign the composite FK/idempotency model (for example, immutable internal identity/conversation keys plus a separately protected provider-identifier mapping);
- do not null or overwrite identifiers ad hoc; doing so would break current FKs, identity lookup and/or idempotency guarantees.

This identifier-erasure decision is a production gate, not an implementation detail to hide inside the purge worker.

## 5. Purge execution contract

The bounded purge API/job should:

1. Accept one business, one record class and a caller-supplied batch size bounded by a frozen maximum (recommended initial ceiling: 100 rows per transaction).
2. Resolve the current approved policy and require that the row's stored policy version matches its own immutable assignment.
3. Select only expired, not-yet-purged, conflict-disposed, terminal rows with `FOR UPDATE SKIP LOCKED`.
4. Exclude active legal holds, active customer/conversation workflows, unresolved identity reviews, review_required conflicts, processing/retry/dead_letter inbox items, and pending/attempting/unknown outbox sends.
5. Preserve the minimal approved metadata and immutable content fingerprints; redact only the approved content fields for that class.
6. Record aggregate counts and the policy version in the purge run ledger.
7. Return bounded results and allow safe retry after timeout or worker interruption.

No single dynamic SQL string should be allowed to choose arbitrary table names from a caller. The function must dispatch over a fixed reviewed record-class allowlist with static SQL branches or equally constrained helper functions.

## 6. Required tests before Migration 005 can be frozen

No acceptance IDs are added here. Migration 005 should have source fixtures mapped to existing persistence gates, plus its own implementation rehearsal checklist:

1. Insert with no approved policy fails closed before content persists.
2. Insert with active policy stores the exact policy ID/version and calculated expiry.
3. Policy replacement affects only new rows; existing rows retain their original policy version.
4. Expired but unresolved inbox/conflict/outbound rows are skipped.
5. Active legal hold blocks a row; releasing the hold does not bypass expiry/disposition.
6. Conflict redaction preserves fingerprints and remains unique/idempotent.
7. Concurrent purge workers using SKIP LOCKED do not double-process rows.
8. Replaying a purge request leaves content_purged_at and counts consistent.
9. Redaction preserves response/outbox/inbound/provider idempotency and ordering fields.
10. Customer-state snapshot and identity history are not touched by generic content purge.
11. External payload references are not reported deleted unless an external deletion acknowledgement exists.
12. Rollback is guarded against dropping policy/audit history or losing row-level policy assignments.

All of these remain design-only until the policy and disposition matrix is approved.

## 7. Owner decisions still required

| Decision | Why it blocks Migration 005 |
|---|---|
| Retention days for each record class and business | Required to populate approved policy rows; no duration is assumed |
| Whether policy applies from received_at, created_at, committed_at or terminal disposition time per class | Different records become eligible at different lifecycle events |
| Legal-hold scope and authorization process | Purge must not bypass a hold |
| Conflict disposition vocabulary and authorized resolver per conflict table | Open conflicts cannot be silently redacted |
| Retention of identity-operation and provider-operator audit | Audit references may contain identifiers and approvals |
| Identifier erasure/pseudonymization policy for platform_user_id, conversation_id and provider IDs | Current foreign keys and idempotency depend on these values |
| Customer-state archive/erasure policy | Current snapshot must not be reset by generic message TTL |
| External payload-reference, n8n execution-log and backup retention | PostgreSQL-only redaction does not erase those copies |

## 8. Current boundary

Migration 005 remains unimplemented. Do not create SQL using placeholder durations or a silent unlimited-retention default. Do not mark purge/retention acceptance as passed.

Next sequence: obtain the owner-approved policy matrix and identifier-erasure decision; freeze the exact class/hold/disposition schema; draft additive Migration 005 and matching guarded rollback; then run static review and the isolated PostgreSQL 17 rehearsal. The live `crm_state` database and its Docker volume are not targets.


## 9. Freeze-level details before drafting SQL

### 9.1 Policy activation and ingestion readiness

The absence of a policy must be prevented at channel enablement, not discovered only after a message has arrived.

Proposed readiness contract:

1. Define a fixed required record-class set per enabled adapter/feature bundle. For example, a channel that writes provider update journal and canonical inbound content requires both corresponding policy classes before it can be enabled.
2. A controlled account-enable operation verifies that every required class has exactly one approved active policy for that business and that the row-level policy assignment path exists.
3. A content-writing function independently fails closed if its class has no active approved policy. The account readiness check is not a substitute for per-write enforcement.
4. If a policy is absent or expired, do not persist raw content and do not acknowledge the provider update as durably accepted. Return a distinct `retention_policy_missing`/not-ready outcome to the adapter and keep the account disabled. Do not create an unbounded retry loop by accepting and acknowledging content without policy.
5. The exact provider response/retry action for this condition is an adapter contract gate. Do not invent a Telegram/Bale HTTP status or provider retry behavior in the generic SQL layer.

This is deliberately fail-closed: a missing policy must not silently become unlimited retention.

### 9.2 Policy version assignment and clock origin

Every content-bearing row stores the exact `retention_policy_id` selected when its content is first persisted. A later policy version affects new rows only. It must not recompute the expiry of existing rows unless a separately approved retroactive policy migration is carried out and audited.

Each record class also needs one explicitly approved expiry anchor:

- ingestion-time anchor (e.g. `received_at`);
- terminal-state anchor (e.g. `committed_at`, `handled_at`, provider acceptance time);
- conflict-disposition anchor (e.g. `resolved_at`);
- another specifically named timestamp approved for that class.

For classes whose policy starts at terminal disposition, `retention_until` remains NULL until the terminal event occurs; it is then calculated from the stored policy version and that terminal timestamp. An unresolved row never becomes purge-eligible merely because time elapsed since receipt. The selected anchor must be stored or deterministically derivable from immutable timestamps; do not use a mutable `updated_at` field as the sole clock origin.

The policy record should include or reference the approved `clock_basis` for its class. The database must validate the policy's class/basis combination against a fixed allowlist; a caller cannot choose a different anchor at insert time.

### 9.3 Policy immutability and overlap

Policy administration must serialize changes per `business_id + record_class` with a transaction advisory lock or equivalent row lock. A policy version becomes immutable once assigned to a content row.

The only permitted changes to a used policy version are controlled lifecycle closure fields (such as `effective_until`/retired timestamp) that stop it being selected for new records. Its class, duration, clock basis and approval evidence remain unchanged.

Activation must reject overlapping active/effective periods for the same business/class. A partial unique index on `active` alone is not enough when future-dated policies or scheduled transitions are supported. The final SQL must check the full effective interval, serialize competing activations, and record the exact old/new policy IDs in an audit event.

### 9.4 Legal-hold target integrity

A generic `target_type + target_key` hold table is flexible but does not provide a real foreign-key guarantee. A typo or mismatched tenant could cause a hold to be silently ignored.

Before implementation choose one of these approaches:

- preferred: normalized scope tables for business, customer, conversation and record scopes, each with tenant-scoped keys and real composite FKs wherever the target table has a compatible key; or
- controlled polymorphic scope with an allowlisted target-type enum, strict tenant validation in SECURITY DEFINER hold APIs, a fail-closed target resolver, and a mandatory audit event when a target cannot be resolved.

The purge worker must never interpret a missing target row as “no hold”. A malformed or unresolved hold blocks the affected purge batch and returns an explicit review count/error.

### 9.5 Conflict fingerprint migration

For each conflict table whose UNIQUE key contains JSON/text detail, Migration 005 must:

1. Add a non-null immutable fingerprint column derived from the canonical conflict detail using a documented deterministic canonicalization.
2. Check that any duplicate fingerprints are the same logical conflict under the currently defined uniqueness semantics; do not merge rows automatically.
3. Add the new fingerprint-based uniqueness constraint while preserving old row IDs.
4. Only then allow redaction of the JSON/text detail fields.
5. Keep the original payload hash fields where they already exist; do not substitute a hash of a hash or change provider/inbound idempotency keys.

For a conflict table without a pre-existing payload hash, add a stable detail fingerprint and preserve its algorithm/version identifier. A plain digest is an integrity/replay token, not automatic anonymization; low-entropy identifiers remain linkable.

### 9.6 Redaction contract by SQL constraint

The final migration must enumerate every field/check affected by redaction:

- `provider_update_journal.canonical_payload` is currently NOT NULL and constrained to a JSON object. Redaction to `{}` preserves its type check; the row still needs `content_purged_at` and the assigned policy reference.
- `inbound_messages.canonical_payload` is currently NOT NULL. Redaction to `{}` preserves the row and its payload SHA-256, while `payload_reference` may be cleared only after external-object deletion is confirmed.
- `response_results.response_text` is required when `result_status='guard_approved'`. Migration 005 must replace that check with an explicit rule allowing NULL only when `content_purged_at IS NOT NULL`; do not relax the check for unpurged Guard-approved results.
- Other non-null conflict JSON fields can become `{}` only after the new fingerprint uniqueness migration has been installed and verified.
- Outbox `message_payload`, delivery `receipt_payload`, and state-event deltas/provenance/warnings can be redacted only for rows that pass their class-specific terminal/disposition/hold gates.
- Content redaction must preserve immutable hashes, row IDs, idempotency keys, state versions, provider watermarks, send outcomes and foreign-key relationships.

These are schema-level constraints, not application conventions.

### 9.7 Lock order and purge isolation

The purge worker must document its lock order against existing runtime writers and conflict-resolution APIs. It must not lock a parent row and then request a child row in an order opposite the normal writer path.

Initial safe direction:

- process one record class per transaction;
- take the policy/hold scope SHARE locks first;
- select eligible content rows in stable primary-key order using `FOR UPDATE SKIP LOCKED`;
- never request conversation, customer identity, customer state or outbound locks after acquiring the content-row lock unless the normal writer path is proven to use the same order;
- redact the selected row and write aggregate run counts in the same transaction;
- commit frequently, with the configured batch ceiling.

For classes where eligibility depends on parent state (e.g. active conversation, identity review, linked outbox status), precompute a candidate set using read-only predicates, then recheck all eligibility and hold predicates in the same transaction after locking the target row. If a safe lock order cannot be demonstrated for a class, use a separate class-specific helper or exclude that class from the first purge release.

### 9.8 Audit and actor semantics

The current identity audit's `actor` records PostgreSQL `session_user`, not a verified human. Migration 005 must keep this distinction. Policy approval evidence must identify the owner approval record; a database role name alone is not proof of a human approver.

Retention policy changes, hold creation/release, conflict disposition, purge execution and retroactive policy correction each require an audit event. Purge ledgers themselves are a retention class and must have an explicitly approved retention rule; they cannot be assumed to live forever without policy.

## 10. Remaining architecture questions — not safe to decide in SQL

1. Does each business have separate durations for each content class, or may a signed owner-approved policy bundle group classes with the same duration?
2. For each class, does expiry start from receipt, first processing, terminal disposition, provider acceptance, or another timestamp?
3. Are unresolved conflicts retained until disposition regardless of nominal age, or may a separate maximum-review period trigger an explicit escalation/closure?
4. Which scopes can legal holds target, and who can issue/release them?
5. Must erasure of provider identifiers be supported in Phase 1, or can identifiers be retained under a separately approved security/retention basis while payload content is redacted?
6. What is the approved retention/deletion process for external payload objects, n8n execution data, Docker backups and off-host backups?
7. Which least-privilege role is allowed to manage policies/holds, and which separate role may execute the bounded purge worker?

No SQL should be frozen until these decisions are resolved and represented as a versioned, approved matrix.


## 11. Canonical class-key inventory addendum — 2026-11-17

Use `PHASE1_M005_CANONICAL_RETENTION_RECORD_CLASS_CATALOG_DRAFT_2026-11-17.md` as the reconciled key inventory when M005 is prepared. In particular, the M006 sanitized failure ledger uses the single candidate key `provider_poll_failure_detail` (not a second `provider_poll_failure` alias), and Platform governance audit remains outside the Business retention namespace. All values/holds/dispositions remain owner decisions.
