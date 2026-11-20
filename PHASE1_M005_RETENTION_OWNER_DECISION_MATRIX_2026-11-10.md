## SUPERSEDING RETENTION DEFAULTS — 2026-11-20

The prior blank owner template is retained as historical context. Use the selected three-tier V1 engineering baseline in `PHASE1_PHASE4_ENGINEERING_DEFAULTS_AND_SIMPLIFICATION_DECISIONS_V1_2026-11-20_FA.md`: 90-day terminal content, 30-day resolved diagnostics and 365-day audit metadata, with the listed clock/hold/redaction rules. Optional intake classes remain disabled. Do not ask the owner to fill every class duration. A real verified jurisdiction/contract requirement may override a tier through a versioned policy before activation; this addendum is not a legal certification.

---
# Phase 1 — Migration 005 Retention Owner Decision Matrix

**Date:** 2026-11-10  
**Status:** Owner approval template / architecture aid. No retention duration is proposed as a fact or silently defaulted. Migration 005 has not been authored or applied.  
**Purpose:** Collect the policy decisions required before designing retention DDL, purge functions and audit behavior.

## 1. Non-negotiable design constraints

1. A missing or expired policy must never mean unlimited retention. If an active approved policy is absent for a content class, new writes to that class must fail closed or be held for explicit handling.
2. Expiry metadata is not enforcement. Migration 005 must calculate expiry in PostgreSQL from an active, approved policy; callers and LLMs cannot choose arbitrary retention timestamps.
3. Generic purge redacts content, not logical identity, sequence, idempotency or state-version records. Customer erasure/archive is a separate audited operation.
4. Never purge data while its workflow is unresolved: identity_review, review_required, retryable, processing, claimed, dead-letter, ambiguous/unknown send, or a legal hold.
5. Preserve account-scoped Update IDs, message IDs, request/send idempotency keys, payload hashes, sequence watermarks and terminal outcomes only for the policy-approved period needed to keep replay/idempotency safe.
6. External copies are separate: n8n execution data, raw request logs, object storage, Docker/host backups, off-host backups and Qdrant catalog projection collections need their own controls. PostgreSQL purge cannot erase them; it must enqueue/coordinate a verified external deletion/reconciliation task where required.
7. Identity mapping history, identity-operation audit and content payloads are separate retention classes; do not delete the identity binding just because its message payload expires.
8. Migration 003/004 remain frozen. Migration 005 must be additive and get its own rollback, tests, checksum and PostgreSQL 17 CI before any local apply.

## 2. Record-class decision matrix

For each row, the owner must approve the retention duration, the event that starts the clock, the exact post-expiry action, the minimum metadata to preserve, and legal-hold applicability. The "design default" below is the technical minimum proposed for review, not an approved retention period.

| Record class / current source | Content subject to expiry | Minimum technical metadata to preserve after content redaction | Earliest purge condition | Owner decision still required |
|---|---|---|---|---|
| `provider_update_payload` — `crm_runtime.provider_update_journal.canonical_payload` | Full raw/canonical Bale Update envelope and any payload reference | Business/channel/account scope, exact Update ID text/numeric value, event_type, payload hash, handling status, inbound link, received/handled timestamps | Event is terminal (`dispatched`/`ignored`) or explicitly adjudicated; no active M003 batch; no legal hold | Duration and whether selected event classes require encrypted archive before redaction |
| `provider_update_conflict_detail` — `provider_update_conflicts.conflicting_payload/conflicting_metadata` | Conflicting payload and identifying/diagnostic detail | Original journal reference, conflicting hash, conflict type, occurrence count, first/last seen | Conflict is explicitly resolved and retention period elapsed; no active review/hold | Duration after resolution; whether dispute evidence is archived or redacted |
| `inbound_canonical_payload` — `inbound_messages.canonical_payload/payload_reference` | Incoming customer text and attached payload reference (current adapter is text-only, but schema is generic) | Scoped inbound key, provider Update/message IDs, payload hash, sequence, customer/conversation link subject to identity policy, terminal status and timestamps | Inbound processing is terminal; no retry/review/active batch; no legal hold | Duration; whether text and attachment references use separate classes |
| `inbound_conflict_detail` — `inbound_conflicts` payload/detail fields | Conflicting inbound payload and diagnostic content | Conflict key, hashes, status, occurrence counters, timestamps, linked inbound reference | Explicit conflict disposition and no unresolved review | Duration after disposition and archive/redaction choice |
| `response_content` — `response_results.response_text` and content-bearing Guard evidence | Generated customer-facing answer and any retained Guard explanation/content | Response-result ID, batch/account scope, Guard outcome, response hash, timestamps and terminal status | Response/Guard review terminal and retention elapsed; no unresolved complaint/retry | Duration and whether response text must be retained separately from Guard metadata |
| `outbound_message_content` — `outbound_outbox.message_payload` | Text/media body prepared for provider send | Send idempotency key, response-result reference, recipient endpoint reference subject to identity policy, provider message ID, send status, accepted/rejected/cancelled timestamps | Status is `accepted`, `rejected` or `cancelled`; never while `attempting`/`unknown`; no legal hold | Duration after terminal provider result; content vs recipient-reference separation |
| `provider_receipt_detail` — `delivery_receipts` payload/detail | Raw provider receipt body or detailed error (if retained) | Receipt ID, linked outbound intent, provider message ID, normalized receipt type/status, received timestamp | Receipt is normalized/terminal and expiry elapsed | Duration and whether raw body is stored at all; normalized status may have a different class |
| `customer_state_delta_detail` — `customer_state_events.extraction_delta/field_provenance/warnings` | Extracted delta values, provenance and model warnings | Event ID, customer/business scope subject to identity policy, inbound link, expected/committed State_Version, outcome and timestamps | Event is `committed` or `no_change`; not while pending/retry/review/conflict | Duration; whether provenance is separately retained from extracted values |
| `customer_state_event_conflict_detail` — `customer_state_event_conflicts` content | Competing state delta and diagnostic detail | Conflict ID, event reference, hashes, resolution status, counters and timestamps | Explicit conflict disposition and retention elapsed | Duration after resolution and archive/redaction behavior |
| `identity_history` — `customer_channel_identities` revoked/superseded history | Historical provider-participant-to-canonical-customer binding and evidence references | Only the minimum mapping state needed to prevent historical reassignment/replay, subject to identity policy | No pending inbound/outbox/receipt reference; no audit/legal hold; separately approved identity-history disposition | Duration; whether tokenized/anonymized linkage can be retained; cross-channel implications |
| `identity_operation_audit` — `crm_identity.identity_operations` | Evidence/approval references and any operation metadata containing identifiers | Operation type, actor principal, timestamp, reason, outcome, idempotency reference and minimum audit fields | Separate audit-retention/erasure rule; not governed by message-payload TTL | Audit duration, approver evidence retention, whether evidence references are externalized |
| `provider_update_operation_audit` — `crm_runtime.provider_update_operations` | Operator reason/evidence/approval references and operation metadata | Action, actor principal, range/update ID, outcome and timestamp | Separate audit policy and any legal hold resolved | Audit duration and whether evidence material is stored internally or only by reference |
| `provider_poll_failure_detail` — proposed M006 `provider_poll_failures` | Sanitized parser/transport diagnostic detail and malformed-token hash | Account scope, request offset, page hash, failure stage/code, occurrence count, resolution status and timestamp | Failure resolved and retention elapsed; not while cursor remains review-held | Duration; whether page hashes and sanitized errors have distinct lifetimes |
| `provider_poll_operation_audit` — proposed M006 `provider_poll_operations` | Operator reason/evidence and cutover/gap/baseline transition metadata | Actor, operation, from/to cursor, approval/evidence reference and timestamp | Separate audit-retention rule; no deletion while needed to explain an active cursor boundary | Audit duration and archive mechanism |
| `purge_operation_audit` — proposed M005 purge ledger | Purge run counts/errors and policy version references | Run ID, record class, policy version, actor, counts, start/end and outcome | Separate audit policy; retain enough to prove what was redacted | Audit duration and external archive requirements |
| `customer_state_snapshot` — `customer_state` active snapshot | Current customer profile/preferences/facts and identity-linked derived data | Only if a separate approved archive/erasure procedure defines it | Never by generic TTL; only after explicit customer archive/erasure, legal-hold and reference checks | Separate snapshot/archive/erasure duration and approved irreversibility controls |
| `source_event_receipt` — proposed source-ingestion nonce/event ledger | Source event nonce, canonical body hash, source revision and bounded diagnostic/disposition data (no raw Sheet row) | Source principal ID, connection/domain scope, event/nonce ID, body hash, received/processed timestamps, terminal outcome and replay/idempotency marker | Source event has a terminal projection outcome; no retry/review/active sync; the approved replay-protection window has elapsed; no legal hold | Idempotency/replay window, clock start (receive vs terminal sync), whether hash/nonce tombstone persists longer than event diagnostics |
| `source_binding_audit` — proposed source connection/binding/principal lifecycle journal | Evidence references and metadata for source bind/verify/disable/revoke, workbook/tab remap, credential-profile change and tenant ownership approval | Binding/connection/principal IDs, Business_ID, domain, actor, operation, old/new fingerprint/reference, approval reference and timestamp | No active binding references the record; no pending source sync/delete task; audit/legal hold resolved | Audit duration; whether revoked principal IDs and binding fingerprints remain as anti-replay/ownership evidence |
| `source_sync_job` — proposed scheduled snapshot/reconciliation job ledger | Job lifecycle/status, lease and fencing metadata, bounded source/schema/snapshot fingerprints, counts, projection version and sanitized diagnostics; no raw Sheet rows or credentials | Sync_Job_ID, source binding/connection IDs, Business_ID/domain, mode, worker ID, lease generation, attempt count, timestamps, approval reference, hashes, row/upsert/readback/tombstone counts and terminal outcome | Job is terminal, no active lease/retry/review, all linked projection delete/reconcile tasks completed and read back, no legal hold | Duration and clock start (creation vs terminal outcome); post-expiry treatment of job IDs, hashes, lease/fence and sanitized diagnostics; legal-hold scope |
| `catalog_projection_content` — external Qdrant product/service collections | Source-derived product/service payload text, vectors and technical attributes; Qdrant is an external content copy not covered by PostgreSQL row purge | Business_ID, domain, deterministic point ID, local Source_Record_ID, source fingerprint/schema version, projection/deletion task state and timestamps | Confirmed source-row deletion or owner-approved source-data expiry/offboarding; no active reindex/sync; delete task completed and read-back verified; no legal hold | Whether removal is immediate after verified source delete; retention of vectors/text vs tombstone/hash; treatment of backups/snapshots and rollback collections |


## 3. Cross-class policy decisions required

### 3.1 Clock start

For each class, choose exactly one clock start (or an explicitly defined composite):
- first durable receipt;
- transition to terminal processing status;
- explicit conflict disposition;
- provider acceptance/rejection/cancellation;
- identity revoke/supersede timestamp;
- other owner-specified event.

The chosen event must be represented by a durable timestamp in PostgreSQL. Do not start a content-retention clock from an n8n execution time or an LLM response timestamp.

### 3.2 Expiry action

For each class, approve one of:
- redact selected content columns and retain the logical row/idempotency metadata;
- encrypt/archive selected content, then redact the live row;
- delete a content object while preserving a tombstone/hash and reference;
- retain longer under an explicitly approved legal hold.

Do not use cascading delete for inbound/provider journal/outbox/identity/State_Version records. A logical-row deletion or customer erasure requires a separate audited plan.

### 3.3 Legal hold

Owner must specify:
- who may place/release a hold;
- the evidence/approval reference required;
- which record classes and related rows inherit the hold;
- whether the hold pauses the expiry clock or overrides an already-due purge;
- who can view the hold marker;
- how hold release is audited.

Unknown legal-hold state must be treated as held, not as permission to purge.

### 3.4 Identity and erasure

Identity history and content TTL must not be conflated. Revoke/supersede does not itself mean erase. A future erasure API must account for inbound IDs, provider journal, response and outbox references, state deltas, conflict/audit history, backups and cross-channel mappings before it mutates canonical Customer_ID or deletes linkage.

## 4. Policy registry and enforcement contract (provisional)

Migration 005 is expected to add a per-business/per-record-class policy registry containing at minimum:
- positive `retention_days` (owner-approved, no default);
- `policy_version`, active/effective timestamps;
- `approved_by`, `approved_at`, non-empty approval reference;
- explicit expiry-start rule and post-expiry disposition;
- legal-hold applicability and release control.

At write time, SECURITY DEFINER APIs resolve the active policy and calculate `retention_until` inside PostgreSQL. A missing/inactive/unapproved policy blocks new durable acceptance for that class. Callers cannot supply an arbitrary `retention_until`.

A bounded purge API/job must:
- use `FOR UPDATE SKIP LOCKED`;
- accept a small, hard-bounded maximum batch size;
- apply only active policy version;
- be idempotent and safe under concurrent workers;
- skip all unresolved/retryable/claimed/dead-letter/review/unknown-send/held records;
- redact content while preserving the approved replay/idempotency/sequence metadata;
- append a purge audit record containing class, policy version, actor, counts and outcome;
- return bounded per-class counts without returning raw content.

## 5. Approval status — intentionally blank

No duration or disposition is preselected here. Before Migration 005 is authored, the owner must approve every row in §2 and all four cross-class decisions in §3. Until then:
- Migration 005 is blocked;
- no TTL value is invented;
- no automatic purge is authorized;
- content-bearing classes remain release-blocked for production;
- the local/CI sandbox may use synthetic retention values only after the disposable test policy is explicitly approved and never in production data.

## 6.1 Relationship to the proposed source-binding/indexing registry

The source-binding/snapshot design proposes additive control-plane tables and APIs after the owner-approved M005/M006 sequence:
- `source_connections` and `business_source_bindings` hold verified control-plane metadata, not raw secrets.
- `source_sync_jobs` holds the binding-scoped scheduled job, lease/fencing state and bounded result; its new `source_sync_job` retention class is listed in §2.
- `source_principals` and `source_event_receipt` support a later authenticated incremental-notification path with replay protection; that path is not required for the first scheduled snapshot mode.
- Scheduled snapshot reconciliation uses separate `crm_source_scheduler` and `crm_source_reader` capabilities: the scheduler enqueues only against an enabled/verified binding, while the reader claims/resolves only a job fenced to its authenticated database login/worker identity. The worker must never accept arbitrary Business_ID/source_binding_id/mode from an untrusted caller.
- The Qdrant product/service payload is an external content copy. A verified source deletion, connection revoke or approved offboarding must create a tenant-scoped delete/reconciliation task and exact read-back. An incomplete/failed Sheet snapshot must never be treated as a deletion instruction.

Before M005 is finalized, the owner must approve retention for the proposed source event receipt, source binding audit, and external catalog projection classes above. Do not implement the source registry migration before these record classes and external-copy rules have an approved policy.

## 6.2 Migration dependency and ordering note

The record-class rows in §2 are **logical policy keys**, not foreign keys to the operational tables named in the descriptions. Migration 005 may register policy keys for future M006 poll-failure/poll-operation records and the later source-sync job ledger without referencing those not-yet-created tables in DDL. Each later migration must bind its new record writes to the already approved active policy key and fail closed when that policy is absent.

**Dependency-safe recommendation (not owner-approved):** retain the existing numbering and sequence M005 retention registry/purge first, then M006 poll acknowledgement. M006 must not accept poll-failure or poll-operation writes until both corresponding retention policies are active and approved. The later source registry/source-sync-job migration follows the approved M005/M006 sequence and uses its predeclared `source_sync_job` policy key. Its migration number remains unassigned.

The owner must explicitly approve the sequence. If a different order or renumbering is selected, update the migration manifest, design references, checksum/rollback plan and acceptance handoff before authoring DDL. No migration sequence is authorized by this recommendation alone.

## 6. Relationship to the provisional Bale poller

Migration 006's `provider_poll_failures` and `provider_poll_operations` are also content/audit classes. Their page hashes, failure stages, resolution records and operation evidence must be included in the M005 policy review before M006 is implemented. In particular, no raw Update body is stored in the poll-failure table; it stores only a response hash and sanitized parser metadata. Retention for that metadata must still be approved.

**Current status:** decision matrix only. No Migration 005/006 SQL, n8n workflow or live retention action was created.


## 7. Canonical record-class key reconciliation — 2026-11-17

The complete candidate class list is consolidated in `PHASE1_M005_CANONICAL_RETENTION_RECORD_CLASS_CATALOG_DRAFT_2026-11-17.md`. It preserves all existing logical keys in this owner matrix and adds Business Registry / Phase 4 config classes plus a separate Platform-scoped `retention_governance_audit` class.

Naming correction: earlier design addenda used both `provider_poll_failure` and `provider_poll_failure_detail` for the same M006 sanitized-failure record. Use only `provider_poll_failure_detail` as the canonical candidate key; the physical table may remain `provider_poll_failures`. Do not add both policy keys. This does not select retention values or approve the matrix.
