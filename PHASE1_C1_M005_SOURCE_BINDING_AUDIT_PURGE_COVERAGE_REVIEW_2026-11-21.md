# Phase 1 — C1 / M005 Source Binding Audit Retention Coverage Review

**Date:** 2026-11-21  
**Operation:** P1-019  
**Classification:** DOCS-ONLY / STATIC-M005-SOURCE-REVIEW / NO_DDL  
**Status:** Review report only. M005, C1 proposal, database, role, workflow and policy rows were not changed.

## 1. Finding

The logical retention class `source_binding_audit` is already listed as a candidate in the canonical M005 class catalog, and Engineering Defaults v1 supplies a V1 audit/governance retention baseline. But the frozen M005 SQL does **not** physically register this class, its table-assignment trigger does not know a C1 audit-event table, and its Business purge function has a fixed allowlist that does not include the class.

Therefore adding only a class row or Business policy would not prove that C1 events receive an expiry clock or can be redacted. C1 needs an additive, tested retention-assignment and redaction path in its own future release package (candidate 009). M005 itself must remain frozen.

This narrows the former “retention duration unknown” wording: Engineering Defaults v1 selects **365 days from the event timestamp with REDACT_CONTENT** for audit/governance metadata. This is an engineering default, not legal advice or a compliance certification. A verified jurisdiction/business-specific requirement may override it through a versioned policy before the affected Business is activated. The remaining blocker is implementation coverage and a verified deletion/read-back path, not a need to invent an arbitrary duration.

## 2. Exact repository evidence

### 2.1 M005 physical catalog and policy registries

Frozen SQL: `database/migrations/005_phase1_retention_policy_and_purge.sql`, blob `337077dd507c1f1321d81f40076b9cfb897c2392`.

The physical `crm_control.retention_record_class_catalog` stores `record_scope`, exact `record_class`, positive `retention_days`, `clock_start_rule`, `expiry_action` (currently constrained to `REDACT_CONTENT`) and `v1_enabled`.

The actual M005 seed does **not** include `source_binding_audit` or `source_sync_job`. Their presence in the logical catalog is not a physical seed, an active policy or purge capability.

Business policies are scoped to an exact Business_ID and class, use a composite policy/Business/class key, and enforce one active policy per Business/class. M005's `bootstrap_business_retention()` dynamically seeds every Business class with `v1_enabled=true`; so a new C1 class must not be marked enabled before its assignment and redaction path exists. Existing Business rows require a separate idempotent policy seed/backfill when the class is activated.

### 2.2 The existing assignment trigger is table-aware

M005's `crm_control.assign_business_retention_policy()` resolves the active Business policy, fixes the Business_ID/class/policy fields, and computes expiry from a database-owned terminal timestamp. Its parent map and terminal-time CASE are explicit. A new C1 audit-event table is not in that map.

On INSERT, the trigger resets caller-supplied retention timestamps and derives the terminal time only from known table names/fields. Attaching the existing trigger unchanged would therefore leave a new C1 audit table without a terminal timestamp/expiry.

C1 needs a dedicated fixed-class assignment trigger (or a separately reviewed additive extension) that:
- derives Business_ID from the trusted Resource Claim / Connection / Binding relationship, not from caller or event JSON;
- resolves the one active Business policy for `source_binding_audit`, failing closed if missing/ambiguous;
- sets `retention_record_class='source_binding_audit'`;
- sets `retention_terminal_at=occurred_at` and computes `retention_expires_at=occurred_at + retention_days` inside PostgreSQL;
- makes scope, class, policy and lifecycle timestamps immutable after insertion, except the authorized redaction marker.

### 2.3 The existing Business purge is a fixed allowlist

M005's `crm_control.purge_business_retention(p_business_id,p_record_class,p_limit)` requires `crm_retention_worker`, bounds batch size to 1–500, checks active Business holds, and uses `FOR UPDATE SKIP LOCKED`. It dispatches through an explicit class-to-table/columns redaction CASE and records results in `retention_purge_operations`.

The CASE has no `source_binding_audit` branch. Unknown classes raise an error (“record class is not enabled for Business purge”). Thus class registration and a policy do not provide redaction. The smallest isolated C1 design is a new exact function such as `crm_control.purge_source_binding_audit`, granted only to `crm_retention_worker`, or a fully reviewed additive extension to the fixed allowlist. It must preserve the M005 controls: 1–500 hard limit, row locking, hold check, fixed redaction columns, idempotent read-back and a purge audit result. Missing/ambiguous policy or hold state is blocked/held, never permission to purge.

## 3. V1 engineering retention default

Canonical source: `PHASE1_PHASE4_ENGINEERING_DEFAULTS_AND_SIMPLIFICATION_DECISIONS_V1_2026-11-20_FA.md`, blob `533d99255b8ae5b242ef61eb354ea50a04bb8c47`, §A4.

For the C1 lifecycle event journal use the audit/governance tier:
- **Duration:** 365 days.
- **Clock start:** the durable PostgreSQL `occurred_at` for each event.
- **Expiry action:** REDACT_CONTENT; retain the logical event row.
- **Hold:** reuse existing Business-scoped manual holds. Unknown/unavailable hold state means held.
- **Qualification:** engineering default only, not a legal-compliance claim. A verified jurisdiction/contract override must be a versioned Business policy before activation.

Suggested logical class values once the C1 migration is authorized and the redaction path is part of the accepted package:

`record_scope=BUSINESS`  
`record_class=source_binding_audit`  
`retention_days=365`  
`clock_start_rule=source_binding_audit_event_occurred_at`  
`expiry_action=REDACT_CONTENT`

Keep the class `v1_enabled=false` until the C1 event table, policy assignment, worker redaction function, hold behavior and synthetic read-back tests are present and accepted. Only then activate it and seed one policy per existing Business. New Business rows then receive it through M005's existing bootstrap trigger. Do not seed/enable `source_sync_job` in this package; it belongs to the later C2 Source Sync feature and its own purge path.

## 4. Bounded C1 audit event contract

One append-only Business-scoped event relation should cover Resource Claim, Source Connection and Business Source Binding lifecycle transitions. It is separate from mutable registry rows.

Minimum candidate metadata:
- event ID, Business_ID, database-generated `occurred_at`, session-derived actor principal;
- fixed event type and exact subject type / Resource_Claim_ID / Source_Connection_ID / Source_Binding_ID;
- previous/new lifecycle states and finite release mode/reason code;
- prior/new claim references for cross-Business transfer;
- non-secret source/schema/field-map fingerprints or opaque evidence references;
- bounded reason/evidence references and bounded metadata;
- fixed retention policy ID, exact class key and retention lifecycle timestamps.

No raw Sheet rows, customer messages, product/price values, access tokens, OAuth secrets, n8n credential IDs, HMAC secrets, email/display names or unbounded diagnostics belong in this relation.

After expiry preserve only the approved minimum proof metadata: Business/event/subject IDs, occurred_at, actor, event type, prior/new states, release mode/reason code, transfer references, non-secret fingerprints and a safe opaque evidence reference/digest. Redact free-text reason detail and any nonessential identifying/content fields. Exact retained/redacted columns must be fixed in C1 and tested; generic M005 purge cannot infer them.

Retention redaction must never change Resource Claim status, Connection/Binding status, an active unique reservation or prior/new transfer references needed to prove ownership ordering. Purging audit content is not a source-claim release or lifecycle transition.

## 5. Required C1 retention acceptance cases

Before class activation/verifier enablement, the C1 disposable PostgreSQL 17.11 CI package should cover:
1. Missing active Business policy blocks an audit event and its associated authority transition.
2. Wrong-Business/wrong-class policy reference is rejected.
3. Event timestamp and expiry are database-owned; caller timestamps cannot move the clock.
4. New-Business bootstrap receives the class only after v1_enabled=true; an existing Business receives exactly one idempotent policy.
5. Duplicate policy seeding cannot create two active Business policies.
6. Purge skips future-expiry rows, active holds, unknown hold state, unresolved review and missing/ambiguous policy.
7. Purge respects the 1–500 hard limit, FOR UPDATE SKIP LOCKED, concurrent workers and idempotent redaction.
8. Only approved detail columns are redacted; preserved IDs/state/hash/replay metadata remain.
9. Purge writes one scoped purge_operation_audit result with Business_ID, class, policy, actor, count and outcome.
10. Redaction never mutates Claim/Connection/Binding states or their uniqueness/transfer history.

These are proposed C1 implementation cases, not executed tests. The existing C1↔D matrix remains frozen; no existing 13-case or 48/48 suite is rerun.

## 6. Gates and non-actions

Before a C1 source verifier can be enabled:
- exact source-owner Resource Claim manifest and explicit source Read permission;
- an accepted canonical domain-data schema contract/reference (separate from M006 Config-settings schema);
- C1 append-only lifecycle event relation, fixed retention assignment and C1-specific redaction path;
- active per-Business `source_binding_audit` policy after the purge path passes synthetic PostgreSQL acceptance;
- verified hold behavior, minimum retained metadata and exact redaction/read-back.

This review does not authorize source reads, Binding rows, Source Reader, Config activation, Qdrant projection, External-AI disclosure, customer-state persistence, Outbox or dispatch. M005 remains unchanged. No SQL/rollback, migration/manifest, CI, database, role/grant, credential, Sheet, Qdrant, n8n workflow, Docker/host/volume or provider state was changed.

**Conclusion:** Engineering Defaults v1 supplies a simple 365-day event-based audit tier. The concrete C1 retention blocker is that M005 lacks the class and the fixed C1 event assignment/redaction handlers. Candidate 009 must deliver and test these together before enabling the verifier.
