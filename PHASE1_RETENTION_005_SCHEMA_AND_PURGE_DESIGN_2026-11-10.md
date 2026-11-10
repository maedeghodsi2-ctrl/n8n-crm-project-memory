# Phase 1 — Migration 005 Retention Registry and Content Redaction Design

**Date:** 2026-11-10  
**Status:** Architecture draft only. No migration 005 SQL, policy duration, database write or purge job has been created.  
**Depends on:** Canonical migrations 001–004; owner-approved retention periods, legal-hold scope and conflict-disposition rules.

## 1. Decision and scope

Migration 005 is separate from identity lifecycle Migration 004.

- Migration 004 is identity-only. It is reviewed as source, but PostgreSQL 17 apply/smoke/concurrency/rollback is still NOT RUN.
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
