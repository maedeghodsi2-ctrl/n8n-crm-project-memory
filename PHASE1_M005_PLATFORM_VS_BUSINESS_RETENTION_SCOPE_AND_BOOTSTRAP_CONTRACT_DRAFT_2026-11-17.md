# Phase 1 M005 — Platform vs Business Retention Scope and Bootstrap Contract

**Date:** 2026-11-17  
**Status:** DESIGN CORRECTION — NOT OWNER-APPROVED / NOT IMPLEMENTED  
**Scope:** M005 retention policy registry, platform governance audit and first-business policy bootstrap.  
**Purpose:** Prevent platform-level retention governance from being attached to a fake Business_ID or becoming an implicit global fallback for tenant content.

## 1. Gap identified

The existing M005 schema draft describes `crm_control.retention_policies` as a **per-business** registry with a required `business_id`, and unique policy versions by Business_ID + record class. The 2026-11-17 class-extension proposal also introduced `retention_governance_audit`, which is a **platform-scoped** record class.

These scopes cannot be collapsed safely:
- A platform governance event may affect multiple businesses or the retention system itself and is not owned by one tenant.
- Creating a fake/system Business_ID solely to hold platform policy would pollute the canonical Business Registry and risk accidental tenant semantics.
- A platform policy must never become a fallback for a missing per-business content policy.
- A single nullable `business_id` column with ambiguous resolution rules would invite accidental cross-scope fallback unless the schema and APIs make scope explicit.

This addendum separates the scopes explicitly.

## 2. Recommended model: two policy namespaces

### 2.1 Business retention policies

Keep `crm_control.retention_policies` strictly BUSINESS-scoped:
- `business_id NOT NULL`, FK to the canonical Business Registry;
- `record_class`;
- positive explicit `retention_days` (no default);
- immutable `policy_version`;
- effective interval;
- owner approval principal/reference and timestamp;
- exact clock-start and expiry-disposition codes;
- legal-hold applicability and schema version.

Constraints:
- unique `(business_id, record_class, policy_version)`;
- at most one approved active policy per `(business_id, record_class)`;
- no row with missing/unknown Business_ID;
- no platform/global record class in this table;
- no automatic lookup fallback to platform policy, another Business_ID or a default duration.

This table governs business-owned content/audit classes, including inbound/provider/customer-state content, Business Registry lifecycle audit, Phase 4 config revision snapshot/audit, M006 poll records, source binding/sync jobs and catalog projection content when applicable.

### 2.2 Platform retention policies

Add a distinct logical table/namespace for platform governance records, candidate name:
`crm_control.platform_retention_policies`.

Logical attributes:
- `platform_policy_id`;
- `record_class` constrained initially to the explicit platform governance set (e.g. `retention_governance_audit`);
- positive `retention_days` (no default);
- immutable `policy_version`;
- effective interval;
- platform owner/approver and approval reference;
- clock-start and expiry-disposition codes;
- legal-hold applicability;
- server-generated created/approved timestamps.

Constraints:
- unique `(record_class, policy_version)`;
- at most one approved active policy per platform record class;
- no Business_ID column and no relation to a fake tenant;
- exact platform-specific policy resolver only;
- no Business content table/API can call this resolver.

A separate table is recommended over one nullable Business_ID column because it makes the platform-vs-tenant boundary visible in DDL and makes accidental fallback harder.

## 3. Platform governance audit

Candidate `crm_control.retention_governance_audit` table:

| Attribute | Contract |
|---|---|
| `governance_event_id` | Immutable UUID primary key |
| `platform_policy_id` | Required FK to the exact platform retention policy version assigned at insert |
| `affected_business_id` | Optional FK to Business Registry when one business is affected; NULL for platform-wide governance actions |
| `object_type` / `object_reference` | Allowlisted target class and safe opaque reference (no raw payload) |
| `operation_type` | Allowlisted action: policy proposed/approved/activated/retired, hold placed/released, conflict disposition, purge control, correction |
| `actor_principal` | Trusted authenticated DB/session/application principal reference; a free-form caller string is not proof |
| `approval_reference` | Non-empty pointer to owner approval evidence |
| `reason_code` | Bounded reason code; any free-text reason is bounded and separately classified |
| `idempotency_key` | Unique replay key for the governance action |
| `request_fingerprint` | Hash of canonical request; no secret/raw business payload |
| `result_code` | Bounded success/denial/conflict outcome |
| `occurred_at` | Server-generated UTC instant |
| `retention_until` / `content_purged_at` | Assigned from platform policy; exact purge/redaction behavior requires approval |

The audit row is append-only while retained. Policy versions, hold transitions and purge operations are not allowed to silently update or delete prior audit events.

If a governance event is about a particular business's retention policy, `affected_business_id` points to that Business_ID, but the audit retention policy remains platform-scoped. This does not make the audit row a tenant content class.

## 4. Separate resolvers and fail-closed behavior

The code/API contract must make policy scope explicit:

- `resolve_business_retention_policy(Business_ID, record_class)` resolves only an exact active business policy for that Business_ID and class.
- `resolve_platform_retention_policy(record_class)` resolves only an exact platform policy for an allowlisted platform class.
- No resolver tries the other namespace if its exact row is missing.
- A tenant content insert with no approved Business policy is rejected/held; a platform policy cannot authorize it.
- A platform governance audit insert with no approved platform policy is rejected/held; no per-business policy can authorize it.
- Unknown scope/class, multiple active policy rows, overlapping validity windows, missing approval evidence or ambiguous legal hold all fail closed.

The platform-scoped policy is solely for the retention governance audit/control plane. It must not be applied to Business Registry lifecycle records, config snapshots, message payloads, M006 poll logs or source-sync rows.

## 5. Bootstrap sequence — no circular retention dependency

### 5.1 M005 installation bootstrap

Before the platform governance audit API is enabled, M005 installation must receive one explicit owner-approved platform retention policy for the `retention_governance_audit` class.

That seed must be:
- inserted by a controlled migration path, not a runtime caller;
- populated only with an owner-approved positive duration, clock start, expiry disposition and hold behavior;
- linked to a concrete approval reference;
- verified in the migration ledger/read-back;
- protected by exact role grants.

If the owner has not approved this platform policy, the governance-audit write/administration API remains disabled; do not silently retain the audit forever or use a fake Business_ID.

### 5.2 First business onboarding after M005

After canonical Business Registry and M005 exist:

1. Authenticate the owner/onboarding principal and validate request idempotency/evidence.
2. Allocate/import a canonical Business_ID under the approved policy.
3. Insert the business registry row as non-operational.
4. Insert the complete owner-approved initial set of business-specific M005 retention policies; validate exactly one active policy for every required class.
5. Record each policy administration event in `retention_governance_audit` under the platform policy.
6. Append the initial `BUSINESS_REGISTERED` event under the newly active `business_lifecycle_audit` business policy.
7. Commit the registry, business policy set and lifecycle event together. Any failure rolls all business-scope steps back. Platform governance audit records the attempted operation/outcome through its separately controlled transaction model; the exact cross-transaction semantics must be finalized before SQL.
8. Keep the business non-operational until channel, configuration, resource and deployment readiness gates pass.

A policy creation event does not need a pre-existing business policy to be retained: it is a platform governance event. The business lifecycle event is only written after its per-business policy exists.

### 5.3 First platform policy event

The first creation/approval of the platform policy itself cannot be audited through a policy that does not yet exist. The bootstrap event must be evidenced by the signed/approved migration artifact and `schema_migrations` record, or by another explicitly approved platform bootstrap audit channel. The first platform policy is then used for every subsequent policy activation/change event.

The owner must approve whether the migration artifact + migration ledger is sufficient evidence for this one bootstrap event. Do not invent an infinite retention period for the bootstrap event.

## 6. Platform purge and legal-hold separation

Do not mix platform governance audit purge into a per-business purge run using a fake Business_ID.

Options:
- separate `platform_retention_purge_runs` / items and platform hold records; or
- a shared purge ledger with an explicit `scope_type` and strict CHECK/partial-FK constraints.

**Recommendation:** separate platform purge-run/hold tables if platform governance audit is the only platform content class. This keeps tenant purge worker APIs unable to select platform audit rows. Any platform hold requires its own authority, approval/evidence, actor and release audit.

A platform governance audit retention policy cannot place/release a tenant content hold by itself; tenant hold APIs remain Business-scoped and exact target-scoped.

## 7. M005 class mapping — final separation

| Class | Scope | Policy namespace |
|---|---|---|
| `business_lifecycle_audit` | Per Business_ID | business retention policies |
| `business_config_revision_snapshot` | Per Business_ID | business retention policies |
| `business_config_revision_audit` | Per Business_ID | business retention policies |
| `business_config_projection` (conditional) | Per Business_ID | business retention policies |
| `provider_poll_failure_detail` | Per Business_ID/channel account | business retention policies |
| `provider_poll_operation_audit` | Per Business_ID/channel account | business retention policies |
| `source_event_receipt` | Per Business_ID/source binding | business retention policies |
| `source_binding_audit` | Per Business_ID/source binding | business retention policies |
| `source_sync_job` | Per Business_ID/source binding | business retention policies |
| `catalog_projection_content` | Per Business_ID/domain | business retention policies |
| `retention_governance_audit` | Platform | platform retention policies |

All existing M005 tenant content/audit classes remain business-scoped unless their owner-approved data model explicitly identifies a platform-level record class. The platform namespace must never be a tenant fallback.

## 7.1 Canonical class-key alignment (2026-11-19)

Use `PHASE1_M005_CANONICAL_RETENTION_RECORD_CLASS_CATALOG_DRAFT_2026-11-17.md` as the sole candidate key inventory. The M006 sanitized failure class is `provider_poll_failure_detail`; the former `provider_poll_failure` label is superseded. The conditional `business_intake_answer_snapshot` and `business_intake_decision_audit` keys are candidates only and require separate platform approval before durable intake storage.

## 8. Required tests after owner approval

1. Business policy resolver never reads a platform policy row.
2. Platform resolver never reads a business policy row.
3. Missing Business policy blocks tenant content insert even when a platform policy is active.
4. Missing platform policy blocks governance audit insert even when a Business policy is active.
5. Business policy cannot exist for an unregistered Business_ID.
6. Platform policy cannot be assigned a Business_ID.
7. Multiple active/overlapping policy versions fail closed.
8. First platform policy activation is backed by the approved migration bootstrap artifact.
9. First business onboarding atomically inserts Business Registry + initial business policies + initial lifecycle event.
10. Business policy admin events are recorded under platform governance policy, with affected Business_ID as an optional reference.
11. Purge worker for a Business_ID cannot purge platform governance audit.
12. Platform purge worker cannot purge tenant message/customer/config content.
13. Legal-hold scope mismatch or unknown hold state blocks purge.
14. Rollback cannot drop either policy namespace while assigned rows/audit evidence remain.

These are new targeted tests, not existing PASS evidence.

## 9. Owner decisions still required

- Approve two separate policy namespaces vs one explicitly scoped table; this draft recommends two namespaces.
- Approve platform governance policy retention duration, clock start, expiry disposition and legal-hold rules.
- Approve bootstrap evidence for the first platform policy event.
- Approve whether platform retention purge/hold ledgers use separate tables.
- Approve exact operation/record-class allowlists and role/API separation.
- Approve the first-business transaction boundary and how platform audit outcome is captured if the business-specific transaction rolls back.

No duration, hold rule, role or physical table is selected by this draft.

## 10. Current state

Design correction only. No M005 SQL, table, policy row, duration, Business_ID, platform system tenant, legal hold, purge job, role/grant, registry row, workflow, source binding, Qdrant, Provider/SMS operation, Docker or runtime change occurred.

## 11. Source artifacts

- `PHASE1_M005_RETENTION_OWNER_DECISION_MATRIX_2026-11-10.md`
- `PHASE1_RETENTION_005_SCHEMA_AND_PURGE_DESIGN_2026-11-10.md`
- `PHASE1_M005_POLICY_CLASS_EXTENSION_BUSINESS_REGISTRY_AND_PHASE4_CONFIG_DRAFT_2026-11-17.md`
- `PHASE4_DEC01_CANONICAL_BUSINESS_REGISTRY_GAP_AND_CONTRACT_DRAFT_2026-11-17.md`
- `PHASE1_BUSINESS_REGISTRY_MIGRATION_ORDER_AND_M005_BOOTSTRAP_CONTRACT_DRAFT_2026-11-17.md`


## 12. Composite policy assignment integrity

Every Business-scoped row must reference its retention policy through a composite FK that includes the same Business_ID and exact record_class, not only policy_id. The business policy registry must expose a unique candidate key on (policy_id, business_id, record_class). Platform governance rows use the separate platform_policy_id/record_class key. No cross-scope or cross-business assignment is permitted. See `PHASE1_M005_RETENTION_POLICY_ASSIGNMENT_COMPOSITE_FK_AND_TENANT_ISOLATION_DRAFT_2026-11-17.md`.
