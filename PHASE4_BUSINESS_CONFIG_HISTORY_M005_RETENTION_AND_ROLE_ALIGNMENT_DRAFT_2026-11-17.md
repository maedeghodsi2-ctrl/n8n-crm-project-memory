# Phase 4 Business Config History — M005 Retention and Least-Privilege Alignment

**Date:** 2026-11-17  
**Status:** DESIGN ADDENDUM — NOT OWNER-APPROVED / NOT IMPLEMENTED  
**Scope:** Proposed PostgreSQL configuration revision history only, conditional on PostgreSQL being selected as the authoritative history store.  
**Purpose:** Align the proposed immutable business-configuration revision ledger with Phase 1 Migration 005 retention controls, provisional Migration 006 sequencing and the existing least-privilege database model.

## 1. Newly identified dependency

The existing Phase 4 revision/history draft proposes an immutable configuration revision ledger, snapshots, approval/provenance metadata and a current-revision pointer in the PostgreSQL control-plane.

The Phase 1 Migration 005 owner matrix already defines separate retention classes for message/provider payloads, conflict details, customer-state deltas, identity history/audit, source-binding/sync records and external catalog projections. It does **not** currently name business-configuration revision snapshots or their administrative audit trail as separate classes.

This is a real coverage gap if the proposed revision ledger is stored in PostgreSQL. The M005 design requires every durable content/audit class to have an owner-approved policy (duration, clock start, expiry action, retained metadata and legal-hold behavior); no default duration is allowed. A missing, inactive or unapproved policy is fail-closed for new writes to that class. Therefore the configuration history ledger must not be added after M005 has been finalized without an explicit retention-policy extension or equivalent independently governed control.

If a different canonical store is selected for the revision ledger, it still needs an equivalent separately approved retention, legal-hold, redaction/archive, audit and access-control contract. Moving storage does not remove the dependency.

## 2. Retention classes to add to the owner matrix

The following are logical class candidates only. No retention duration or expiry action is selected.

| Proposed policy key | Data covered | Why it must be separate | Required owner decisions |
|---|---|---|---|
| `business_config_revision_snapshot` | Immutable validated `Config_Snapshot` content (including business-owned settings and versioned JSON values) | Snapshot content has different sensitivity and rollback value from ordinary customer-message content. It must not inherit message TTL or generic audit retention. | Duration; clock start (created, superseded, deactivated, or another approved event); expiry action (redact, archive-then-redact, or other approved action); legal-hold scope; metadata/hash retained; whether current/active snapshots are exempt until superseded |
| `business_config_revision_audit` | Revision lifecycle and administrative change evidence: actor/approver references, reason, approval/evidence references, status transitions, validation/activation/redaction operations | Audit evidence must not be deleted just because the corresponding configuration snapshot is redacted. Evidence pointers may themselves have retention/privacy constraints. | Duration; audit clock start; retained actor/evidence fields; external evidence-pointer handling; legal-hold and erasure behavior |
| `business_config_projection` (conditional) | Non-authoritative current-state projection/mirror in Sheets or other admin interface, if it stores a separately retained snapshot rather than only a reproducible pointer | A projection must not silently become an ungoverned duplicate history store. | Whether the projection is a separate class or treated as a derived copy; expiry/refresh/deletion reconciliation; external-copy controls |

Do not create policy rows or tables from this proposal. If the current configuration is only a pointer to a ledger snapshot, decide explicitly whether the pointer is part of the revision audit class or a distinct minimal operational metadata class.

## 3. Immutability vs retention redaction

The word **immutable** must not be interpreted as an exemption from approved retention or erasure controls.

Recommended semantic boundary for review:

- While a snapshot is within its approved retention period and is not legally eligible for redaction, its content is append-only and cannot be silently replaced or edited.
- Once the exact policy says the snapshot is eligible and all hold/workflow/current-pointer checks pass, a controlled retention operation may redact/archive the snapshot content without deleting the logical revision identity.
- Preserve the approved minimum metadata and a stable content fingerprint/hash when the policy and applicable law permit it.
- Record the redaction operation, policy version, actor/worker, timestamp, counts/outcome and evidence in the approved purge/audit mechanism.
- Redaction is not rollback. A redacted snapshot is no longer a valid rollback source. Rollback may only create a new revision from an intact, eligible prior snapshot.
- Never redact a currently selected/active snapshot, a snapshot still referenced by a pending activation/rollback operation, or any record under an active/unknown legal hold.
- Do not promise full personal-data erasure from a snapshot until its JSON schema has excluded customer/recipient data and an independent erasure contract covers every copy.

This preserves append-only revision identity and audit semantics while acknowledging that retained configuration content may have an approved finite lifetime.

## 4. Clock, expiry and hold requirements

The configuration owner must decide, independently for snapshot and audit classes:

1. The durable timestamp that starts retention (e.g. revision creation vs supersession/deactivation for the snapshot; operation time for audit). Do not use n8n execution time or LLM timestamps.
2. Whether an active/current revision is not eligible for purge until a later transition, and what happens when a business is suspended or offboarded.
3. Whether an approved legal hold pauses the clock or only blocks the purge after expiry.
4. Whether an expiry action is irreversible redaction, encrypted archive followed by redaction, or another controlled disposition.
5. Which metadata remains after snapshot redaction (revision ID, Business_ID, version, schema version, status history, effective/expiry timestamps, hash, actor/evidence references) and for how long.
6. How policy changes apply: existing revisions retain their assigned policy version unless a controlled migration explicitly changes it; a new policy must not silently rewrite historical expiry timestamps.

A policy row for `business_config_revision_snapshot` must be active before a new durable revision snapshot is committed if PostgreSQL M005's fail-closed acceptance rule applies. If no valid policy exists, the Config Engine must reject/hold that revision write; it must not assign an arbitrary TTL or create a history-only/current-only partial state.

## 5. Least-privilege boundary

Existing Phase 1 SQL drafts establish:
- `crm_owner` as a dedicated NOLOGIN schema owner;
- `crm_migrator` as a controlled migration/operator identity;
- `crm_runtime` as a separate least-privilege runtime identity;
- runtime access through EXECUTE on exact reviewed SECURITY DEFINER functions, not direct table DML/DDL;
- fixed search_path for SECURITY DEFINER functions;
- no blanket `GRANT EXECUTE ON ALL FUNCTIONS` grants.

The proposed business-config revision ledger must preserve these boundaries:

| Capability | Recommended boundary for review |
|---|---|
| Create/validate a draft revision | A separately authorized configuration-administration API, bound to trusted Business_ID and expected current revision |
| Approve/activate a revision | A controlled human/business approval API requiring a trusted approver reference and evidence |
| Read current config for runtime use | A narrow read API that resolves the canonical current pointer for the trusted business context and returns only the approved projection |
| Read historical snapshots | Restricted audit/configuration-management capability; not automatically available to normal runtime or LLM consumers |
| Append revision/audit records | Exact controlled APIs only; no direct table INSERT/UPDATE from n8n nodes |
| Redact/archive expired snapshots | Dedicated retention/purge worker capability under M005's exact bounded API, not runtime or ordinary config-editor access |
| Schema ownership / DDL | `crm_owner` ownership and controlled `crm_migrator` migration path; no runtime DDL |

Do not invent a new role name or grant. The physical role(s), API signatures, tenant scoping, approver identity, read projection, audit visibility and grants must be specified in the final privilege matrix. The normal `crm_runtime` role must not receive direct writes to config history or permission to approve/activate settings. Config contents cannot grant their own read, write, external-AI, Qdrant, channel, consent, provider, template or send permissions.

## 6. M005/M006 sequencing impact

The current Phase 1 design states that M005 is the retention registry/purge migration and M006 is a provisional Bale poll acknowledgement migration. It recommends M005 before M006, because M006's poll-failure and poll-operation records need approved retention classes before M006 accepts writes.

Implications for Phase 4 configuration history, if it uses the same PostgreSQL control-plane:

1. Add the two required configuration-history classes (snapshot and audit) to the M005 owner decision matrix before M005 is finalized.
2. Do not place the Phase 4 ledger in a post-M005 migration unless M005 already defines a compatible policy key or the retention policy is extended through a separately approved migration.
3. Keep M006 poll-failure/poll-operation classes distinct from business-config revision classes.
4. Do not renumber or reorder M005/M006 based on Phase 4 convenience. Migration order is an owner decision and must update the migration manifest/checksum/rollback/CI plan before DDL.
5. Review the Phase 1 least-privilege matrix and any M005/M006 function grants before the config-ledger API is designed.

## 7. Updated gates for DEC-08

DEC-08 cannot be treated as closed by choosing a ledger table and transaction alone. Add these sub-gates:

- **DEC-08A — storage and atomicity:** approved canonical store, immutable revision identity, current pointer, compare-and-swap, atomic activation and rollback.
- **DEC-08B — retention:** explicit M005 policy classes for snapshot and audit, owner-approved duration/clock/expiry/hold decisions, and no retention gap.
- **DEC-08C — privilege:** exact API surface and least-privilege role matrix for draft, approve, activate, runtime read, history read and purge.
- **DEC-08D — projection:** whether a Sheet/current projection is a read-only mirror, how drift is reconciled, and how mirror copies are governed.

All four must pass before automated revision writes or runtime consumption are enabled. A design-only approval does not authorize migration DDL, Sheets edits, workflow changes or data access.

## 8. Evidence reviewed

- `PHASE1_M005_RETENTION_OWNER_DECISION_MATRIX_2026-11-10.md`
- `PHASE1_RETENTION_005_SCHEMA_AND_PURGE_DESIGN_2026-11-10.md`
- `PHASE1_IDENTITY_LIFECYCLE_AND_RETENTION_DESIGN_2026-11-09.md`
- `PHASE1_BALE_POLL_ACK_CURSOR_006_DESIGN_2026-11-10.md`
- `PHASE1_BALE_POLL_ACK_CURSOR_006_SOURCE_REVIEW_2026-11-10.md`
- `database/migrations/001_phase1_canonical_runtime_schema.sql`
- `database/migrations/README.md`
- `PHASE4_BUSINESS_CONFIG_REVISION_LIFECYCLE_AND_HISTORY_DRAFT_2026-11-17.md`

## 9. Current state

This is a review-only addendum. No M005/M006 SQL, Data_Dictionary row, Crosswalk row, registry entry, database object, role/grant, workflow, credential, Qdrant point, Provider/SMS setting, Docker file or runtime was created or changed. No retention duration, legal-hold policy, physical store, role name or permission has been approved.


## 10. Read-only verification of the existing role/grant pattern

A static read of migrations 001–004 confirms the following implementation pattern:

- Migration 001 requires pre-provisioned `crm_owner` as NOLOGIN and a controlled `crm_migrator`; it creates the `crm_control`, `crm_identity` and `crm_runtime` schemas as `crm_owner`. It does not create LOGIN roles, passwords or credentials.
- Migration 002 revokes table access from PUBLIC and `crm_runtime`, revokes broad function access, then grants `crm_runtime` USAGE on the runtime schema and EXECUTE on the exact 16 reviewed runtime functions. It does not use a blanket future-function grant.
- Migration 003 grants the exact provider-journal operational functions to `crm_runtime`, and only selected initializer/operator functions to `crm_migrator`.
- Migration 004 explicitly revokes sensitive identity operator functions from PUBLIC and `crm_runtime`, then grants only the reviewed provision/verify/reject/revoke/rebind functions to `crm_migrator`. Supporting helper functions are revoked from both runtime and migrator.
- The M006 source review further requires that the migrator not retain an unsafe direct gap-advance path once polling is enabled; only the coordinated poll/M003 wrapper should be available for that operation.

**Phase 4 consequence:** Do not assign routine business configuration editing/approval to `crm_migrator` merely because it already exists. Keep schema migration, business configuration administration/approval, normal runtime reads and retention/purge execution as distinct capabilities. Whether a new narrowly scoped config-administration principal/role is needed, its exact name, credentials and grants remain unselected. Runtime should receive only a bounded current-config read API (if required), never direct access to revision tables or historical snapshots by default. A separately authorized configuration editor and approver should not be treated as the same identity unless an owner-approved separation-of-duties policy explicitly permits it.

This was a static source review only. No SQL, grants, credentials or role changes were made.


## 11. Consolidated M005 policy-class extension

The fuller M005 extension now includes `business_lifecycle_audit`, `business_config_revision_snapshot`, `business_config_revision_audit`, conditional `business_config_projection`, and platform-scoped `retention_governance_audit`. The platform governance audit is a bootstrap/admin-audit class only; it must never be used as a global fallback for per-business content retention. See `PHASE1_M005_POLICY_CLASS_EXTENSION_BUSINESS_REGISTRY_AND_PHASE4_CONFIG_DRAFT_2026-11-17.md` for the owner decision fields and atomic first-business bootstrap sequence.


## 12. Retention scope correction

The config revision snapshot/audit policies are per-Business rows in the Business retention namespace. `retention_governance_audit` is not a per-Business policy class: it belongs to a distinct platform retention namespace and resolver. A platform policy must never substitute for a missing config snapshot/audit policy. Do not use a fake/system Business_ID. See `PHASE1_M005_PLATFORM_VS_BUSINESS_RETENTION_SCOPE_AND_BOOTSTRAP_CONTRACT_DRAFT_2026-11-17.md`.
