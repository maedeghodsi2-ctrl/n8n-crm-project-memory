# Phase 1 — Business Registry Migration Order and M005 Bootstrap Contract

**Date:** 2026-11-17  
**Status:** DEPENDENCY DESIGN DRAFT — NOT OWNER-APPROVED / NOT IMPLEMENTED  
**Scope:** Canonical Business Registry, M005 retention policies and provisional M006 Bale polling.  
**Purpose:** Define a migration sequence that preserves Business_ID referential integrity, avoids changing frozen migrations 001–004, and does not accept governed content before retention policy exists.

## 1. Decision summary

The reviewed architecture assigns Business_ID issuance and business lifecycle to the PostgreSQL control-plane, but M001–M004 do not physically create a canonical Business Registry. M005 is designed to create business-scoped retention policies that need a valid Business_ID reference. M006 is designed to write provider poll failure/operation records and depends on M005 retention policies.

**Preferred sequence for owner review:**

1. **M001–M004 remain frozen.**
2. Add one **separate additive Business Registry prerequisite migration after M004 and before M005**. It creates the canonical identity/lifecycle authority and the FK target; it must not rewrite the content/checksums of M001–M004.
3. **M005 remains the retention registry/purge migration**, with real FKs to the Business Registry and explicit policy classes for business lifecycle audit, Phase 4 config revision snapshots/audit and M006 poll failure/operation records.
4. **M006 remains the provisional Bale poll cursor/acknowledgement migration**, and may only accept its new durable writes when the required M005 policy classes are active/approved.
5. The later source connection/source binding/source sync registry remains downstream of the approved M005/M006 sequence; it is not the canonical Business Registry.

This keeps the existing M005-before-M006 retention dependency, does not renumber M001–M004, and provides a real FK target before M005 is authored. The exact new migration identifier/filename/order still requires the migration owner to approve it; this draft deliberately does not assign a number.

## 2. Why the additive registry migration should precede M005

M005's conceptual `crm_control.retention_policies` is business-scoped and requires:
- `business_id`;
- record class;
- owner-approved positive retention duration;
- policy version/effective interval;
- approver and approval reference.

Without a canonical Business Registry, M005 cannot enforce that a policy belongs to a real registered business. A plain text Business_ID plus application-only validation leaves orphan retention policies possible.

The new registry prerequisite supplies:
- immutable canonical Business_ID primary key;
- one business-level lifecycle value;
- controlled creation/import semantics;
- an FK target for `channel_accounts`, retention policies and later deployment/source registries.

M005 can then add a real FK from `retention_policies.business_id` to the registry, and M006 can inherit the same relationship through its existing trusted channel-account scope and its own retention assignment.

## 3. Options reviewed

| Option | Integrity | Change impact | Assessment |
|---|---|---|---|
| Add Business Registry as a separate additive migration after M004, before M005 | M005 can use real FK from first install | Requires updating the explicit sandbox migration manifest, checksum map, rollback order, CI workflow and README | **Preferred for review**: clear responsibility and dependency; M005 remains retention-only |
| Add Business Registry inside M005 | Can establish table before policy table in the same migration transaction | M005 no longer has one responsibility; rollback and tests couple business identity and retention | Technically possible, but less clean; use only if preserving numbered sequence is a stronger owner requirement |
| M005 with text-only Business_ID and future FK | Temporarily weaker; policy rows can be orphaned unless trusted API is perfect | Requires a second migration and a defined period of weaker integrity | Not recommended absent a concrete constraint and explicit risk acceptance |
| Edit M001 to add Business Registry | Would change a frozen migration and checksum/rollback baseline | Invalidates existing CI/checksum contract | Reject; do not rewrite M001–M004 |

The separate migration option is a recommendation, not an approval to author or apply it.

## 4. New migration package responsibilities

### 4.1 Business Registry prerequisite migration

Candidate logical contents:
- create the canonical business registry table;
- constrain Business_ID as immutable primary key;
- define initial business lifecycle column only after the owner approves its exact semantics/enums;
- add minimal immutable creation metadata/approval reference;
- create the append-only lifecycle-event table only if its first-write retention/bootstrap behavior is resolved (see §6);
- add FK from `crm_control.channel_accounts.business_id` to the canonical registry only after an approved preflight/backfill proves every existing channel-account Business_ID has exactly one registry row;
- expose only the minimum registration/read/lifecycle APIs that are safe before M005; defer governed lifecycle-event writes or gate them until M005 policy exists;
- define exact rollback that refuses to drop registry rows/references or audit evidence once used.

Do not add business profile, response settings, price, locale, timezone, data source IDs, credentials, workflow IDs, customer state or provider/template authority to the registry row.

### 4.2 Migration 005 — retention only

M005 remains responsible for:
- immutable per-business/per-record-class retention policy versions;
- expiry metadata and controlled insert-time policy assignment;
- legal holds and hold targets;
- conflict disposition/fingerprints;
- bounded purge runs and exact redaction behavior;
- policy/hold/disposition/purge audit;
- retention classes for the new business-registry lifecycle audit, Phase 4 config snapshots/audit and M006 poll failure/operation ledgers.

All values for duration, clock start, expiry action and legal-hold rules remain owner-approved inputs; none is prefilled here.

### 4.3 Migration 006 — poll acknowledgement

M006 remains responsible for:
- separate safe-ack cursor and singleton poll lease;
- payload-free poll-failure ledger;
- poll-operation audit;
- strict account/lease-generation fencing and coordinated M003/M006 gap resolution.

M006 must require active M005 policy keys for both poll-failure and poll-operation classes before writes are accepted. No provider API request or poller workflow is authorized by this sequence.

## 5. Bootstrap and first-business registration — avoid a retention circular dependency

A critical circular dependency exists if business lifecycle audit is required to have a per-business M005 policy, while M005 policy rows themselves require a pre-existing Business_ID.

Recommended onboarding transaction after both the registry prerequisite and M005 are installed:

1. Validate the trusted owner/onboarding actor, request idempotency key and evidence.
2. Allocate or import the canonical Business_ID under the approved immutable ID policy.
3. Insert the Business Registry row in a non-operational setup state (exact state name/value owner-approved).
4. Insert the first owner-approved set of per-business M005 retention-policy rows, including the required `business_lifecycle_audit` class, and validate their approval metadata.
5. Append the initial `BUSINESS_REGISTERED` lifecycle event under the now-active lifecycle-audit policy.
6. Validate that every required record class for the requested feature/bundle has exactly one approved active policy.
7. Commit the registry row, policy set and lifecycle event in one transaction; otherwise roll back all three.
8. Keep the business non-operational until channel account, configuration, source bindings and deployment bundle independently pass their readiness/approval gates.

No customer/message/provider/config snapshot is accepted during the bootstrap transaction. If the business row is seeded before M005 for a controlled migration/backfill, it remains a non-operational registry row and no lifecycle event is accepted unless a separate approved platform bootstrap audit mechanism exists.

Do not solve the circularity with an implicit global retention fallback. M005 explicitly prohibits such fallback. If the owner wants platform-wide onboarding audit retention instead, it must be a distinct explicitly approved policy scope/class, not a hidden default.

## 6. Lifecycle audit table timing

Two safe design options remain for the lifecycle-event entity:

**Option A — Create the table in the Business Registry migration, but do not expose lifecycle-transition writes until M005 is active.** The schema is ready early; M005 adds row-level retention metadata/policy assignment and enables exact transition functions only after the class is approved.

**Option B — Create the lifecycle-event table and its APIs within M005 after the retention policy structures exist.** The Business Registry prerequisite migration creates only the master identity/lifecycle row and creation metadata. M005 adds the event ledger and controlled lifecycle-transition APIs.

Option B gives tighter single-migration ownership for audit retention and may be simpler to reason about. Option A permits earlier schema relationship checks but requires a hard write gate. The migration owner should choose one before SQL is authored.

Whichever option is selected:
- lifecycle audit records must have a durable policy reference and calculated expiry;
- actor/approver evidence is not inferred from `session_user` alone;
- one transaction appends the event and updates the current business lifecycle state;
- missing/inactive policy fails closed before the transition commits;
- event retention is distinct from master Business_ID retention.

## 7. Existing data and channel-account FK preflight

Do not infer the live PostgreSQL state from GitHub SQL or Google Sheets. Before adding the FK, use only an explicitly approved disposable target and follow this read-only/controlled sequence:

1. Verify the migration ledger contains expected M001–M004 IDs/checksums and nothing unexpected.
2. Inspect channel-account row counts and the exact distinct Business_ID values; do not expose unnecessary provider/account values.
3. Obtain the owner-approved authoritative Business_ID import list from the provisioning source; do not use `SELECT DISTINCT business_id FROM channel_accounts` as the authority for creating businesses.
4. Reconcile every channel-account row to exactly one approved Business Registry row.
5. Report missing, duplicate, malformed or ambiguous Business_ID mappings and stop if any remain.
6. Confirm all current rows are non-operational or otherwise handled by an approved backfill policy before the FK and lifecycle gates are applied.
7. Add/validate the FK in the new additive migration; do not use `NOT VALID` as a permanent substitute for reconciliation.
8. Verify the FK blocks orphan channel accounts and that exact trusted registration/provisioning APIs still work.

No live database has been queried or changed in this design step.

## 8. Migration tooling impact

The current sandbox tooling explicitly enumerates migrations 001–004 and pins four normalized checksums. It does not discover new migration files automatically.

Once an owner-approved new migration identifier is chosen, the implementation package must update, in one reviewed change:
- `database/sandbox/Apply-Phase1Migrations.ps1`: exact apply order;
- `database/sandbox/Sandbox.Common.ps1`: expected checksum/path map and installed-ledger list;
- `database/sandbox/Verify-Phase1MigrationFiles.ps1`: checksum preflight behavior if needed;
- `database/sandbox/Rollback-Phase1.ps1`: strict reverse order and dependency checks;
- `.github/workflows/phase1-postgres-validation.yml`: apply/smoke/rollback CI sequence;
- `database/migrations/README.md`: manifest, migration IDs, ownership and dependency order;
- matching SQL rollback and rollback-only smoke tests;
- concurrency and exact grant-denial tests for registry lifecycle and Business_ID/FK behavior.

Do not modify the current scripts or checksum map while the migration identifier and owner decisions remain open. The explicit enumeration is a safety feature, not a reason to auto-apply every `.sql` file.

## 9. Proposed final migration dependency graph

```text
M001 canonical base schema
  ↓
M002 atomic runtime API
  ↓
M003 provider update ordering
  ↓
M004 customer identity lifecycle
  ↓
[NEW ADDITIVE BUSINESS REGISTRY PREREQUISITE — exact migration ID OPEN]
  ↓
M005 retention policy registry + content redaction/purge + required new retention classes
  ↓
M006 provisional Bale polling safe-ack cursor and failure ledger
  ↓
Later source connection / source binding / source sync registry
```

M003/M004 are already present in the current draft chain; their content/checksums stay frozen. The new prerequisite is a proposal only. Whether a separate additive migration is placed immediately after M004 or the registry is co-introduced within M005 requires owner/migration-owner approval.

## 10. Required tests for the new dependency

Add targeted, rollback-only synthetic tests (do not rerun unrelated Phase 1/Phase 4 suites):

1. Registry primary key rejects duplicate Business_ID.
2. Business_ID is immutable after registration.
3. `channel_accounts` rejects orphan Business_ID once FK is enabled.
4. Every existing channel-account row is reconciled before FK validation; orphan preflight stops apply.
5. A business cannot be operationally enabled until required M005 policies are active.
6. Initial registration + first policy set + initial lifecycle event commit atomically, or all roll back.
7. Missing lifecycle-audit policy blocks lifecycle transition before status changes.
8. Stale expected lifecycle version returns conflict; concurrent same-version transition has one winner.
9. Exact registration/transition idempotency retry returns original result and creates no duplicate event.
10. Runtime cannot register/suspend/reactivate/terminate a business or write lifecycle audit tables directly.
11. Ordinary config editor cannot access migration/retention admin APIs.
12. M005 policy rows reject non-existent Business_ID and duplicate active policies.
13. M006 poll-failure/operation writes are rejected without their exact active M005 policy assignments.
14. Rollback stops rather than deleting registry rows, policy references or lifecycle audit history.

These are new targeted implementation tests to define after approval; they are not claims of existing PASS evidence and do not change the frozen acceptance register.

## 11. Owner decisions required before SQL

- Canonical Business_ID issuer and ID format/import policy.
- Initial Business Registry lifecycle state and exact state machine.
- Business Registry vs lifecycle audit schema and choice of Option A/B in §6.
- Business Profile GLOBAL vs Pilot Config BUSINESS_SCOPED scope meanings.
- Policy classes and owner-approved durations/clock starts/dispositions/legal-hold rules for business lifecycle, config snapshots/audit and M006 poll records.
- Exact role/API/approver separation and authenticated actor semantics.
- New migration identifier, apply/rollback/CI order and preflight/backfill source.
- Whether onboarding can atomically provide all initial per-business M005 policy approvals before operational activation.

No one of these decisions is silently selected by this draft.

## 12. Current state

This is a dependency design draft only. No migration SQL, rollback, table, FK, index, policy row, Business_ID, backfill, role/grant, credential, workflow, Sheet value, Data_Dictionary/Crosswalk edit, Qdrant point, Provider/SMS call, Docker change or runtime mutation occurred. M001–M004 remain unchanged, M005 remains unauthored/unapplied, M006 remains provisional, and all Phase 4 operational locks remain in place.

## 13. Source artifacts

- `PHASE4_DEC01_CANONICAL_BUSINESS_REGISTRY_GAP_AND_CONTRACT_DRAFT_2026-11-17.md`
- `PHASE4_CANONICAL_BUSINESS_REGISTRY_API_AND_MIGRATION_PREFLIGHT_DRAFT_2026-11-17.md`
- `PHASE4_BUSINESS_CONFIG_HISTORY_M005_RETENTION_AND_ROLE_ALIGNMENT_DRAFT_2026-11-17.md`
- `PHASE1_BUSINESS_DEPLOYMENT_CONFIGURATION_CONTRACT_2026-11-11.md`
- `PHASE1_BUSINESS_TEMPLATE_INSTANCE_AND_SCALING_DESIGN_2026-11-11.md`
- `PHASE1_M005_RETENTION_OWNER_DECISION_MATRIX_2026-11-10.md`
- `PHASE1_RETENTION_005_SCHEMA_AND_PURGE_DESIGN_2026-11-10.md`
- `PHASE1_BALE_POLL_ACK_CURSOR_006_DESIGN_2026-11-10.md`
- `database/migrations/README.md`
- `database/sandbox/Apply-Phase1Migrations.ps1`
- `database/sandbox/Sandbox.Common.ps1`
- `database/sandbox/Rollback-Phase1.ps1`
- `.github/workflows/phase1-postgres-validation.yml`


## 14. Additional tenant-root FK coverage found in M001–M004

A second static table-by-table scan found that adding a Business Registry FK only to `channel_accounts` is insufficient. Three existing tables contain tenant-root Business_ID values without a direct FK to a canonical Business Registry in the current drafts:

| Table | Current Business_ID relationship | Required future control-plane relationship |
|---|---|---|
| `crm_control.channel_accounts` | Composite PK includes Business_ID; currently no Business Registry FK | FK Business_ID → canonical registry |
| `crm_runtime.customer_state` | PK is (Business_ID, Customer_ID); no FK to channel account or Business Registry | FK Business_ID → canonical registry. Customer state may exist without a channel identity, but not without a registered business |
| `crm_identity.identity_operations` (M004) | Stores Business_ID/channel/account and identity_id; identity_id FK exists, but no direct Business Registry FK and no composite consistency FK for the repeated tenant/account columns | At minimum FK Business_ID → canonical registry; separately review a composite FK tying identity_id to the same Business_ID/channel/account tuple. Do not edit frozen M004; add only through a later reviewed additive migration if preflight passes |

Other M001/M003 child tables derive their tenant/account scope through composite FKs to `channel_accounts`, `conversation_state`, `inbound_messages`, `response_batches`, `customer_state` or provider cursors. They should not each receive arbitrary duplicate FKs merely for appearance; the migration should document the exact FK chain and add a direct Business Registry FK only to true tenant roots or tables whose independent Business_ID field must be integrity-checked.

This broadens the preflight from a channel-account-only check to a **tenant-root inventory**:
1. `channel_accounts` distinct Business_IDs;
2. `customer_state` distinct Business_IDs;
3. `identity_operations` distinct Business_IDs and consistency of identity_id with its repeated scope columns;
4. all future policy/audit/registry tables containing a Business_ID.

Every distinct value must reconcile to the approved canonical Business Registry import list before FK validation. Report only bounded counts and sanitized orphan keys in the approved sandbox. Never create Business Registry rows by blindly selecting distinct values from these operational tables.

The M004 identity_operations consistency issue is an additional source-level observation; M004 remains frozen and is not edited by this design.


## 15. Consolidated M005 class-extension reference

The M005 owner-review set is broader than the three initial new business/config keys. It must also decide a separately scoped platform `retention_governance_audit` for policy/hold/disposition/purge administration, to avoid recursive per-business retention requirements when the first policy is created. This is a platform audit scope only and is not a global content-policy fallback. See `PHASE1_M005_POLICY_CLASS_EXTENSION_BUSINESS_REGISTRY_AND_PHASE4_CONFIG_DRAFT_2026-11-17.md`.


## 16. Complete tenant-FK lineage map

The table-by-table root/child FK inventory is now documented in `PHASE1_BUSINESS_ID_TENANT_FK_LINEAGE_MATRIX_DRAFT_2026-11-17.md`. The canonical registry prerequisite must cover direct Business_ID relationships on `channel_accounts`, `customer_state` and `identity_operations`; other M001/M003 children generally inherit tenant validity through existing composite FKs. M004 `identity_operations` also needs a separate review of tuple consistency between identity_id and its repeated tenant/account columns. M004 remains frozen.


## 17. Business lifecycle integration with M002/M003/M006

The Business Registry migration's suspension API should atomically transition the approved Business_Status and set all currently enabled channel-account rows to `enabled=false`. This leverages existing M002/M003 new-admission and send gates while preserving exact duplicate replay and provider outcome/receipt reconciliation. Existing active conversation batches may drain under current M002 semantics; this is graceful suspension, not a hard stop.

M006 must be authored with the same operational gate: poll lease claim requires verified+enabled account; heartbeat and safe-ack cannot progress after disablement; exact release remains allowed. A network request already in flight may return, but no new M003 journal row or M006 safe-ack may commit after the account has been disabled.

Reactivating Business_Status must not restore `enabled=true` automatically on any channel account. Explicit per-account enablement must re-check readiness and preserve accounts independently disabled before suspension.


## 18. Suspension race and consent separation

A business suspension can prevent new send claims by disabling accounts, but any outbound intent already returned by `claim_outbound_intent` as `attempting` may still reach the provider after the suspension commits. It must not be reported as cancelled; uncertain outcomes remain unknown and provider outcome/receipt reconciliation stays available. A stronger hard-stop requires a separately coordinated sender/poller final dispatch fence and cannot recall a provider-accepted request.

Business suspension is not customer opt-out and must not update `Phase4_Contact_Permissions` or START/STOP state. The contact-permission registry, business lifecycle, channel-account enablement and Provider/template gates are separate controls.


## 19. Platform vs Business M005 policy namespace correction

M005 must not put `retention_governance_audit` into the per-Business `retention_policies` table using a fake Business_ID or ambiguous NULL. Keep business content/audit classes under Business_ID + record_class policies and use a separate platform policy namespace/resolver for platform governance audit. This avoids global fallback and makes platform purge access separable from tenant purge. See `PHASE1_M005_PLATFORM_VS_BUSINESS_RETENTION_SCOPE_AND_BOOTSTRAP_CONTRACT_DRAFT_2026-11-17.md`.

For first-business onboarding, the platform governance event describing creation/activation of the initial Business retention-policy set can be written in the same transaction because the platform policy exists from the M005 migration bootstrap; the newly inserted Business_ID can be referenced once created. The initial `BUSINESS_REGISTERED` lifecycle event is written only after its own Business-scoped policy row is inserted. The registry row, initial business policy set, governance audit rows and initial lifecycle event commit atomically. A failed transaction creates no committed state-change event; failed-attempt security logging, if required, is a separate owner decision.


## 20. Consolidated technical implementation specification

Use `PHASE1_BUSINESS_REGISTRY_M005_M006_CONSOLIDATED_TECHNICAL_IMPLEMENTATION_SPEC_DRAFT_2026-11-17.md` as the implementation-facing entry point. This migration-order document remains the detailed Business Registry/M005/M006 dependency and bootstrap source.


## 21. Working migration identifier and lifecycle candidate

For discussion only, `004a_business_registry` is a candidate identifier for the additive migration after frozen M004 and before M005; it avoids renumbering the reserved retention/poll migrations. It is not approved and must not be written into scripts/checksums yet. The compatible Business_ID/Business_Status candidate (TEXT, immutable, REGISTERED/ACTIVE/SUSPENDED/TERMINATED, GRACEFUL_DRAIN) is in `PHASE1_BUSINESS_ID_TEXT_FORMAT_AND_LIFECYCLE_STATE_MACHINE_CANDIDATE_DRAFT_2026-11-17.md`.


## 22. Canonical M005 record-class key reference

Before M005 DDL, reconcile its full class allowlist against `PHASE1_M005_CANONICAL_RETENTION_RECORD_CLASS_CATALOG_DRAFT_2026-11-17.md`. The M006 sanitized failure record has the single logical key `provider_poll_failure_detail`; do not add a duplicate alias. Business and Platform policy scopes remain separate.


## 23. Legacy migration-005 poll-state SQL — compatibility correction (2026-11-17)

The repository contains an unmanifested file `database/migrations/005_phase1_provider_update_poll_state.sql`. Its function `read_provider_update_poll_state` reads the M003 `provider_update_cursors` processing cursor and derives its next offset from `last_contiguous_update_id + 1`. If the next expected journal row is present but remains `received`, it returns `journal_pending` and blocks another poll until CRM processing completes.

This is incompatible with the current M006 contract, which introduces a separate `safe_ack_update_id` and poll lease/generation. M006 safe-ack is based on durable contiguous journal/conflict evidence, not the completion of business processing. The M003 processing cursor and M006 provider-confirmation watermark must remain separate.

**Recommended disposition (not owner-approved):** classify the 005 SQL file as a superseded legacy prototype, quarantine it outside all executable migration manifests, and do not execute, renumber/rename directly to M006, or transplant its function. If a read API is needed, author a new one against the M006 poll cursor and safe-ack contract. Keep the original file unchanged until the migration owner approves archive/removal. M005 remains the retention/purge migration; M006 remains the provisional independent poll safe-ack migration.
