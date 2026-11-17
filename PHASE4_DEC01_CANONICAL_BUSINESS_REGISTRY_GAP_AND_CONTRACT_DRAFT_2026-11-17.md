# DEC-01 — Canonical Business Registry Gap and Contract Draft

**Date:** 2026-11-17  
**Status:** ARCHITECTURE GAP / DESIGN DRAFT — NOT OWNER-APPROVED / NOT IMPLEMENTED  
**Scope:** Phase 1 control-plane identity and Phase 4 business configuration references.  
**Purpose:** Determine whether the canonical authority for Business_ID is physically defined by the current PostgreSQL draft, and specify the minimum contract still needed without changing frozen migrations.

## 1. Finding

The architecture contract assigns canonical Business_ID and business lifecycle to the PostgreSQL control-plane. The Business Deployment contract also requires a control-plane registry linking Business_ID, lifecycle, channel accounts, workflow bundle/template versions and source bindings.

However, a static read of the current SQL migration files shows:

- Migration 001 creates `crm_control`, `crm_identity` and `crm_runtime`.
- Migration 001 creates `crm_control.channel_accounts`, with `business_id text NOT NULL` as part of its composite primary key.
- The `channel_accounts.business_id` column is not declared as a foreign key to a business registry table.
- The 17-table Migration 001 schema has no separate `business_registry` (or equivalent canonical business table).
- Migrations 002–004 add runtime APIs, provider ordering and customer identity lifecycle; they do not add a canonical business registry table or Business_ID issuance/lifecycle API.
- The existing `channel_accounts` registry therefore binds a provider channel account to a Business_ID value, but does not itself establish where that Business_ID was issued, whether the business exists, or the authoritative business lifecycle.

**Conclusion:** DEC-01 has an architecture-level direction, but its physical control-plane authority is not yet implemented in the reviewed migrations. It must not be treated as closed merely by changing the Data_Dictionary description of the Sheet column.

## 2. Evidence and limits

### 2.1 Canonical contracts

`PHASE1_BUSINESS_DEPLOYMENT_CONFIGURATION_CONTRACT_2026-11-11.md` explicitly places Business_ID and lifecycle status in the PostgreSQL control-plane registry and treats Business_Profile / behavior configuration separately. It also separates:
1. Business behavior configuration.
2. Business resource / authorization registry.
3. Business workflow deployment manifest.

`PHASE1_BUSINESS_TEMPLATE_INSTANCE_AND_SCALING_DESIGN_2026-11-11.md` says each Business_ID receives a dedicated workflow bundle materialized from reusable templates. A control-plane registry links the Business_ID/lifecycle, channel/source resources and workflow bundle. It does not require a shared multi-tenant workflow bundle.

### 2.2 Existing SQL

Migration 001's `channel_accounts` table uses `business_id text NOT NULL`; it constrains provider/channel account identity and requires a verified account before enablement. It does not reference a canonical business table.

Migrations 002–004 use trusted `channel_accounts` bindings and tenant-scoped keys. Those controls prevent callers from supplying their own Business_ID at runtime, but they do not define the original issuance/registration lifecycle for a Business_ID.

This is a static source review of committed migration drafts, not a read of the live PostgreSQL database. It does not prove what objects may or may not exist in any separately deployed database.

## 3. Minimum canonical registry contract to approve

A future additive control-plane migration should define one authoritative business identity/lifecycle record. Candidate logical shape:

| Attribute | Required semantic contract | Still open |
|---|---|---|
| `Business_ID` | Immutable canonical identifier; primary key; opaque value allocated by trusted onboarding/control-plane process | Exact format, generation method and whether existing IDs such as A001 are imported unchanged |
| `Business_Status` | Business/deployment eligibility lifecycle, independent of config revision status and deployment revision status | Exact enum, transitions, who may suspend/reactivate/terminate, effective semantics |
| `Created_At` | Server-generated creation instant in UTC | Exact actor/evidence fields and audit reference |
| `Updated_At` | Server-generated last registry mutation instant | Which mutation classes update it |
| `Lifecycle_Changed_At` | Server-generated instant for latest business lifecycle transition | Whether maintained on the row, derived from a lifecycle ledger, or both |
| `Source/Approval_Reference` | Safe evidence pointer for creation or lifecycle change, not a credential or raw secret | Required evidence schema and retention class |

The exact table name, physical schema, full column list and lifecycle enum are not approved by this draft.

A separate append-only `business_lifecycle_events` logical record may be required for actor, reason, previous/new state, approval evidence and idempotency. If implemented, it needs its own owner-approved M005 retention class; do not assume the existing identity/provider audit TTL applies.

## 4. Required relationship to existing control-plane entities

After a canonical business registry exists and existing Business_ID values have been reconciled:

- `channel_accounts.business_id` must reference exactly one registered Business_ID through an FK or an equivalently enforced trusted API boundary.
- Channel-account verification remains separate: existence of a business does not verify a provider account.
- A verified channel account maps to exactly one Business_ID; the inbound body, customer text, LLM output and workflow payload cannot choose or override it.
- Source connections and business source bindings are separately authorized resources; they must reference the canonical Business_ID but do not create it.
- Workflow deployment manifests/bundles reference the same Business_ID, but workflow IDs/names are not the identity authority.
- Business configuration and its `Business_Profile.Business_ID` / `Pilot_Business_Config.Business_ID` cells are references/consistency checks, not Business_ID issuers or tenant-selection authorities.

### 4.1 Three distinct lifecycle dimensions

Do not collapse these into one `Status` field:

1. **Business lifecycle:** whether the business account/tenant may operate, owned by the canonical business registry.
2. **Configuration revision lifecycle:** whether one immutable configuration revision is draft, validated, approved, active or superseded, subject to the approved revision state machine.
3. **Workflow deployment lifecycle:** whether a particular dedicated business bundle/revision is draft, validating, active, draining, suspended or retired, subject to its separate deployment contract.

Candidate values above are illustrative semantic labels only. No runtime enum or transition is approved here.

## 5. Dedicated workflow requirement remains intact

The control-plane registry is an administrative and identity authority; it does not imply one shared business-processing workflow.

The target remains:
- reusable, versioned workflow templates maintained centrally;
- a dedicated workflow bundle for each Business_ID, with business-specific configuration, channel/source binding and fixed credential references;
- shared n8n installation/execution infrastructure as the default capacity layer, unless an individual business has an approved stronger isolation requirement;
- no arbitrary runtime Business_ID/resource/credential selector from a caller or LLM;
- independent customer-state and source ownership per business, with tenant verification at database and Qdrant boundaries.

Therefore “central Business Registry” and “dedicated business workflows” are compatible and should be treated as separate architecture dimensions.

## 6. Data Dictionary scope reconciliation

The reviewed Data_Dictionary records describe:
- `Business_Profile.Business_ID` as GLOBAL;
- `Pilot_Business_Config.Business_ID` as BUSINESS_SCOPED.

Both Sheet fields should reference the same canonical Business_ID, but the difference in Scope must be explicitly explained. Scope may describe the physical row model or logical visibility; it must not imply two different identifier authorities.

Before metadata changes, define:
- whether Business_Profile is one record per Business_ID or a global catalog with multiple Business_ID rows;
- whether Pilot_Business_Config is one current configuration projection per Business_ID;
- whether the one-row-per-business constraints are enforced by the sheet convention, database, or controlled API;
- the exact source/owner label representing a control-plane-issued reference.

Do not change either existing Scope value solely from assumption.

## 7. Migration and implementation dependencies

Do not edit M001–M004. They are frozen migration inputs and have reviewed checksum/rollback expectations.

Before any additive migration:
1. Owner approves the Business_ID issuer, format/import behavior and business lifecycle semantics.
2. Confirm whether A001 or other existing identifiers need controlled backfill/registration; do not infer a live database inventory from Sheet rows.
3. Review M005 retention: if a business lifecycle audit record is created, add its separate policy key, clock, duration, expiry action, legal-hold behavior and retained metadata before writes are accepted.
4. Respect the approved M005/M006 sequence; do not assign a migration number or reorder them here.
5. Design exact least-privilege functions for register, read, suspend/reactivate and lifecycle audit; no direct runtime table DML/DDL and no blanket function grants.
6. Define how the trusted channel-account creation/verification API checks that the Business_ID exists before an account can be enabled.
7. Add a preflight for duplicate/orphan existing `channel_accounts.business_id` values, then add FK/constraints in a new additive migration only after owner approval and isolated CI.
8. Update the migration manifest, checksums, rollback and PostgreSQL 17 concurrency/permission tests.

## 8. What this closes and what it does not

This review closes one factual question: **the current M001–M004 SQL drafts do not physically define a canonical business registry table or Business_ID issuance API.**

It does not close DEC-01. Remaining owner decisions are:
- confirm the PostgreSQL control-plane as the canonical issuer and lifecycle authority;
- approve identifier format/import semantics;
- approve business lifecycle enum, transitions and approval authority;
- clarify Business_Profile GLOBAL vs Pilot_Business_Config BUSINESS_SCOPED semantics;
- approve the separate migration, retention and least-privilege contract.

## 9. Current state

This is a design-only artifact. No SQL migration, PostgreSQL object, role/grant, Data_Dictionary row, Crosswalk row, Sheet value, Registry row, workflow, credential, Qdrant point, Provider/SMS setting, Docker file or runtime state was changed. No Business_ID was issued, imported or backfilled. Existing Phase 4 and SMS safety locks remain unchanged.

## 10. Source artifacts reviewed

- `PHASE1_BUSINESS_DEPLOYMENT_CONFIGURATION_CONTRACT_2026-11-11.md`
- `PHASE1_BUSINESS_TEMPLATE_INSTANCE_AND_SCALING_DESIGN_2026-11-11.md`
- `PHASE1_BUSINESS_SOURCE_BINDING_DESIGN_2026-11-10.md`
- `database/migrations/001_phase1_canonical_runtime_schema.sql`
- `database/migrations/002_phase1_atomic_runtime_functions.sql`
- `database/migrations/003_phase1_provider_update_ordering.sql`
- `database/migrations/004_phase1_identity_lifecycle.sql`
- `PHASE4_BUSINESS_CONFIGURATION_DECISION_REGISTER_2026-11-17.md`


## 11. Migration-order coupling with M005/M006

A further dependency must be resolved before any SQL is authored:

- M005's proposed retention policy registry is scoped by Business_ID and record class, but the current M005 design is conceptual and does not yet define the exact FK/authority check that guarantees its Business_ID belongs to a registered business.
- M006's poll cursor/failure/operation records also use Business_ID and are expected to depend on approved M005 retention classes.
- The source-binding design places the later source connection/binding/sync registry after the owner-approved M005/M006 sequence. That source registry is not the same thing as the canonical Business Registry needed to issue/validate Business_ID.
- M001–M004 have no canonical Business Registry table today, so there is no existing FK target to reference from a future retention policy table.

Before M005 SQL is authored, the migration owner must choose and document one coherent option:

1. **Canonical Business Registry precedes M005:** add an additive registry migration first, seed/reconcile known Business_IDs under an approved process, then M005 can enforce a Business_ID FK for policy rows; or
2. **Registry and retention policy introduced together:** define the business registry and retention tables/policies in one reviewed additive migration/transaction with explicit creation order and rollback; or
3. **Temporary logical reference:** M005 initially stores Business_ID as a constrained opaque logical reference and validates it through a trusted API, with an explicitly planned later FK addition. This weakens referential enforcement temporarily and must be consciously approved, bounded and tested.

This draft recommends avoiding option 3 unless there is a specific migration constraint. It does not choose between options 1 and 2, assign a migration number, or reorder M005/M006. The final sequence must include checksums, rollback order, backfill/preflight, PostgreSQL 17 CI and explicit policy/role grants. Do not edit frozen M001–M004.

**Critical implication:** “M005 before M006” remains the current dependency-safe recommendation for retention before Bale poll writes, but it is not a complete migration plan until the Business_ID authority/FK dependency is resolved. The Business Registry work may need to precede M005 or be part of its additive migration package; the later source-binding registry remains downstream.


## 12. M005 class extension and bootstrap reference

The M005 retention design must include a separate `business_lifecycle_audit` class before business lifecycle transition APIs accept writes. The platform retention-governance audit (policy version changes, hold creation/release, conflict disposition and purge control) must be explicitly scoped and retained separately; it is not a global fallback for tenant content. The full proposed class list and first-business bootstrap transaction are in `PHASE1_M005_POLICY_CLASS_EXTENSION_BUSINESS_REGISTRY_AND_PHASE4_CONFIG_DRAFT_2026-11-17.md`.


## 13. Business lifecycle audit retention scope

The per-business Business Registry lifecycle event history uses the Business retention-policy namespace (key `business_lifecycle_audit`). Policy creation/approval and platform-wide lifecycle governance actions use the separate platform `retention_governance_audit` namespace. Do not use a platform policy as a fallback for the per-business lifecycle audit. The first-business atomic bootstrap is specified in `PHASE1_M005_PLATFORM_VS_BUSINESS_RETENTION_SCOPE_AND_BOOTSTRAP_CONTRACT_DRAFT_2026-11-17.md`.
