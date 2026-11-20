# Phase 1 — M005 V1 Retention + Business Lifecycle Implementation Slice

**Date:** 2026-11-20
**Status:** SELECTED ENGINEERING SLICE — ready for additive DDL/test authoring in a disposable PostgreSQL 17.11 branch; not applied to any live database.
**Parent:** `PHASE1_PHASE4_ENGINEERING_DEFAULTS_AND_SIMPLIFICATION_DECISIONS_V1_2026-11-20_FA.md`
**Scope:** Complete the minimum control-plane Business lifecycle and retention enforcement required before any real Business/Answer Core runtime data is enabled. M006 polling is explicitly out of this slice.

## 1. V1 design rules

- One PostgreSQL policy registry per Business record class and a physically separate Platform policy registry. No fake/system Business_ID and no cross-scope fallback.
- Policy defaults come from a migration-owned fixed class catalog. The caller/LLM cannot choose record class, retention days, clock-start event, expiry action, table, column or policy ID.
- Every retained Business row receives a database-generated `retention_policy_id` plus fixed `retention_record_class`; enforce the composite FK `(retention_policy_id, business_id, retention_record_class)`.
- Use one generic SECURITY DEFINER assignment trigger pattern, invoked with a fixed migration-owned class key per table. The trigger derives Business_ID from the row or its trusted parent row; child conflict rows must also receive a composite parent-scope FK.
- If a required active same-Business/same-class policy is missing, the write fails closed. A legal hold blocks purge, not normal evidence creation. Unknown hold state is treated as held.
- Expiry redacts content fields only. Keep logical row IDs, tenant scope, idempotency, sequence, provider keys, payload hashes, terminal state, timestamps and approved audit metadata. Never cascade-delete Business identity or state history.
- All purge operations are bounded, idempotent and class-allowlisted. No caller-provided SQL/table/column or arbitrary retention timestamp.

## 2. Active V1 Business classes

| Class key | Tier | Clock start | V1 handling |
|---|---:|---|---|
| `inbound_canonical_payload` | 90 days | first durable `processing_status=completed` timestamp | redact canonical payload and payload reference; keep scoped IDs/hash/sequence/status |
| `inbound_conflict_detail` | 30 days | parent inbound explicit completion/resolution | redact conflicting identity/diagnostic; unresolved parent holds |
| `provider_update_payload` | 90 days | `provider_update_journal.handled_at` | redact canonical payload; keep Update ID text/numeric, hash, account scope and handling status |
| `provider_update_conflict_detail` | 30 days | parent journal terminal handling after audited disposition | redact conflicting payload/metadata; unresolved conflict remains held |
| `response_content` | 90 days | linked outbound terminal outcome, or explicit review closure when no send exists | redact response text/payload/Guard content; do not purge while Outbox is pending/attempting/unknown |
| `outbound_message_content` | 90 days | first terminal accepted/rejected/cancelled timestamp | redact message payload; pending/attempting/unknown rows remain held |
| `provider_receipt_detail` | 30 days | receipt applied/normalized timestamp | redact receipt payload; pending-link/review rows remain held |
| `customer_state_delta_detail` | 90 days | `committed_at` or explicit terminal rejection time | redact delta/provenance/warnings; keep State_Version and outcome |
| `customer_state_event_conflict_detail` | 30 days | parent event committed/no_change or explicit resolution | redact conflicting delta/provenance; unresolved event remains held |
| `identity_operation_audit` | 365 days | `occurred_at` | redact request/result detail only; keep operation, actor, time, reason/evidence references and idempotency |
| `provider_update_operation_audit` | 365 days | `occurred_at` | redact verbose metadata only; keep operation/range/actor/time and evidence reference |
| `coordinator_event_detail` | 365 days | `occurred_at` | redact event metadata; keep event type, scope and time |
| `business_lifecycle_audit` | 365 days | `occurred_at` | preserve minimum lifecycle/audit fields; redact optional free-text detail only |
| `purge_operation_audit` | 365 days | `occurred_at` | preserve actor/class/policy/count/outcome; redact diagnostic detail only |

## 3. Platform class

- `retention_governance_audit` is Platform-scoped with its own `platform_retention_policies` table and exact policy FK. The first policy is seeded in M005 and its first audit row references the migration ID/checksum bootstrap evidence. Later policy/hold/purge administration uses that active policy.
- Platform audit is never assigned a Business policy and never uses a fake Business_ID.

## 4. Classes intentionally inactive in V1

- `business_intake_answer_snapshot` and `business_intake_decision_audit`: OFF. Intake answer text is transient; persist only normalized approved Profile/Config output and normal revision/audit metadata.
- `business_config_projection`: OFF as a separate content class while projection is pointer/hash-only. If it later stores an independent copy, map it to the Config snapshot class.
- `business_config_revision_snapshot` and `business_config_revision_audit`: reserve class keys for Package B; seed only when those persistent records are actually introduced.
- `source_event_receipt`, `source_binding_audit`, `source_sync_job`, `catalog_projection_content`: reserve for Package C; do not create source/Qdrant retention rows before the feature and verified deletion/read-back path exist.
- `provider_poll_failure_detail` and `provider_poll_operation_audit`: defer with M006. M006 is not part of initial webhook V1.
- `customer_state_snapshot`: no generic TTL. Explicit customer erasure/archive only after cross-reference, legal hold and backup checks.
- `identity_history`: do not conflate revoked/superseded identity mapping with message TTL. Keep until dependent replay/audit references are terminal; separate erasure policy later.

## 5. Core M005 objects and APIs

### Static catalogs and policies

- `crm_control.retention_record_class_catalog`: fixed Business/Platform class key, tier, clock rule, expiry action and V1-enabled flag. DML is migration-owner-only.
- `crm_control.retention_policies`: Business_ID + record_class + policy version + positive days + effective interval + fixed clock/action + approval principal/evidence; one active policy per Business_ID/class.
- `crm_control.platform_retention_policies`: same minimal policy fields but no Business_ID column, only Platform class keys.
- `crm_control.retention_holds` and `crm_control.platform_retention_holds`: separate scope, reason/evidence, actor and audited release fields.

### Lifecycle and audit

- `crm_control.business_lifecycle_events`: append-only event ledger; composite FK to the exact Business lifecycle retention policy.
- `crm_control.retention_governance_audit`: append-only Platform audit; FK only to Platform policy.
- `crm_control.retention_purge_operations`: bounded purge run counts/policy version/actor/outcome; Business scope and exact purge audit policy.

### Minimal functions

1. `crm_control.register_business(request_key, creation_reference)`: admin-only, generates UUID v4 TEXT inside PostgreSQL, stores request-key idempotency, inserts REGISTERED, seeds all currently enabled V1 Business policies and appends both Platform policy-bootstrap audit and initial Business lifecycle event in one transaction.
2. `crm_control.transition_business_lifecycle(...)`: admin-only, exact state graph, expected lifecycle-version CAS, idempotency; SUSPENDED/OFFBOARDING atomically disable enabled channel accounts before writing event and state. Reactivation never enables accounts or modifies consent.
3. `crm_control.place_retention_hold(...)` / `release_retention_hold(...)`: admin-only, exact Business/class or Platform/class scope, evidence and actor recorded; no arbitrary policy/timestamp input.
4. `crm_control.purge_expired_retention(...)`: retention-worker-only, fixed class allowlist, batch size 1–500, expiry + active-policy + no-hold + no-unresolved-work checks, redacts only approved columns and appends a purge operation record.

All functions use fixed `search_path`, schema-qualified names, exact EXECUTE grants, and no direct table access for `crm_runtime`. Authenticated actor comes from the session/principal mapping, never from a request-body actor label.

## 6. Lifecycle defaults

- States: `REGISTERED`, `ACTIVE`, `SUSPENDED`, `OFFBOARDING`, `TERMINATED`.
- Allowed transitions: REGISTERED→ACTIVE/OFFBOARDING; ACTIVE→SUSPENDED/OFFBOARDING; SUSPENDED→ACTIVE/OFFBOARDING; OFFBOARDING→TERMINATED. TERMINATED has no outgoing transition.
- SUSPENDED/OFFBOARDING use `GRACEFUL_DRAIN`: account fence, state/version update and lifecycle event commit atomically. Already-attempting provider calls remain unknown until reconciled, never falsely cancelled.
- One authenticated platform admin may request/apply in V1; actor/request/decision evidence fields remain separate for later multi-operator governance. No dual-approval workflow in this release.

## 7. Required synthetic acceptance before merge

1. UUID v4 Business_ID is server-generated and stored as canonical lowercase 36-character TEXT; the caller cannot choose it.
2. Same registration idempotency key + same request returns the original Business_ID; changed request under the same key conflicts.
3. `A001` trusted import is preserved exactly; import is not inferred from workflow constants or operational table values. No legacy import occurs in the CI sandbox.
4. Missing, inactive, wrong-Business, wrong-class, expired or unapproved policy blocks a retained row write.
5. Cross-Business policy assignment and Business/Platform namespace crossover fail at the composite FK/resolver.
6. Every selected row class gets a DB-assigned policy ID/class; caller-supplied assignment values cannot override it.
7. Content expiry redacts only allowlisted columns and preserves all replay/sequence/tenant/idempotency/terminal metadata.
8. Every unresolved/retryable/claimed/dead-letter/review/attempting/unknown or held record is excluded from purge.
9. Place/release hold is scoped, idempotent and audited; unknown hold prevents purge.
10. Lifecycle invalid transitions and stale expected versions conflict; concurrent suspension is atomic with channel disable; reactivation does not re-enable.
11. Runtime cannot read/write policy/hold/audit tables directly or execute admin/purge functions.
12. Disposable apply → smoke → reverse SQL rollback on clean Run 1; fresh sandbox Run 2 for committed two-session concurrency, then container disposal (no forced data deletion).

## 8. Release boundaries

- Author and test only on a feature branch through disposable PostgreSQL 17.11 CI.
- M001–M004 and 004a SQL/checksum remain frozen.
- Do not add M006 to the initial manifest. Keep `005_phase1_provider_update_poll_state.sql` unchanged and excluded.
- No live `crm_state`, real Business_ID import, customer payload, Google Sheet/source, Qdrant, provider, credential, Docker, n8n workflow, activation or deployment mutation.
- Local Remote Desktop currently has no connected device; GitHub-hosted PostgreSQL 17.11 Actions is the current accessible isolated validation environment.

