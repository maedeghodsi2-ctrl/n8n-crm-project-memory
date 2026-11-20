## SUPERSEDING V1 SIMPLIFICATION — M006 is conditional, not an initial prerequisite

The initial Phase 1 receive mode remains webhook-based. M006's independent poll safe-ack cursor is only required for a polling adapter or webhook-to-polling cutover. Therefore remove M006 from the critical path for the first V1 platform/Answer Core. Preserve its design as a future contract and build it only when polling is introduced.

Current core order: existing 004a Registry → M005 retention/lifecycle → B Config → C1 disabled Source Binding → D Money Unit/evidence/Guard → B real Config activation → C2 Resolver/Sync/Qdrant → separate durable webhook Answer Core/Gateway/Customer State/Outbox integration. M006 comes later only for a polling release.

The durable webhook early-ack defect must be solved by commit-before-ack through the existing inbound PostgreSQL API; M006 does not solve it. The unmanifested legacy 005 poll prototype remains excluded and unchanged.

---
## SUPERSEDING ENGINEERING DEFAULTS — 2026-11-20

The platform owner has instructed engineering to choose routine technical defaults from the existing architecture and structural constraints, selecting the simplest effective V1 without removing required capability. This document's older wording that sends routine A1–A6 settings, retention tiers, role names or migration labels back to the owner is superseded by `PHASE1_PHASE4_ENGINEERING_DEFAULTS_AND_SIMPLIFICATION_DECISIONS_V1_2026-11-20_FA.md`.

Do not ask the owner to complete a technical decision form. Use the selected defaults in that addendum. Only evidence-dependent items (especially a trusted legacy Business_ID import manifest) or a real external legal/business requirement remain gates. No live migration, purge, source access, production activation or provider send/receive is implied.

---
# Phase 1 + Phase 4 — Shared Architecture Implementation Roadmap v1

**Date:** 2026-11-19  
**Status:** DESIGN PACKAGE COMPLETE — PHYSICAL EXECUTION NOT AUTHORIZED  
**Purpose:** One index and dependency map for the user-approved shared runtime architecture and the three implementation packages consolidated after the Phase 4 pause.

## 1. Canonical authority and precedence

1. Explicit user/platform-owner decisions.
2. PHASE1_PHASE4_CANONICAL_SHARED_RUNTIME_CONTRACT_V1_FINAL_2026-11-18.md — approved logical architecture for all agents/phases.
3. Package A: PHASE1_PHASE4_BUSINESS_REGISTRY_M005_M006_CANONICAL_IMPLEMENTATION_BASELINE_V1_2026-11-19.md.
4. Package B: PHASE1_PHASE4_BUSINESS_CONFIG_REVISION_ENGINE_CANONICAL_BASELINE_V1_2026-11-19.md.
5. Package C: PHASE1_PHASE4_RESOURCE_BINDING_REGISTRY_RESOLVER_CANONICAL_BASELINE_V1_2026-11-19.md.
6. Supporting Phase 4 DEC register / accepted DEC-22..25 and prior source contracts.
7. Supporting drafts, static audits and source migrations.

A lower-level draft cannot silently override a higher-level contract. Where physical schema, Status enum, exact allowed token, role, retention value, source ownership or migration ID is still OPEN, it remains OPEN.

## 2. Three packages and deliverables

| Package | Canonical baseline | Gated physical plan | Completion level |
|---|---|---|---|
| A — Business Registry / Lifecycle / M005 / M006 | PHASE1_PHASE4_BUSINESS_REGISTRY_M005_M006_CANONICAL_IMPLEMENTATION_BASELINE_V1_2026-11-19.md | docs/superpowers/plans/2026-11-19-business-registry-m005-m006-physical-release-plan.md | Logical/design reconciliation complete; physical approval and implementation remain gated |
| B — Business Profile / Behavior Config Revision Engine | PHASE1_PHASE4_BUSINESS_CONFIG_REVISION_ENGINE_CANONICAL_BASELINE_V1_2026-11-19.md | docs/superpowers/plans/2026-11-19-business-config-revision-engine-release-plan.md | Logical/design reconciliation complete; live source/schema/role/retention/cutover remain gated |
| C — Resource Binding / Resolver / Source Sync / Qdrant | PHASE1_PHASE4_RESOURCE_BINDING_REGISTRY_RESOLVER_CANONICAL_BASELINE_V1_2026-11-19.md | docs/superpowers/plans/2026-11-19-resource-binding-resolver-source-sync-release-plan.md | Logical/design reconciliation complete; source ownership/credentials/registry/Qdrant cutover remain gated |

## 3. Dependency graph

The packages are not three independent implementation streams. The intended physical dependency is:

\`\`\`text
Approved Business_ID issuance / import authority
                  |
                  v
A1 — Additive Business Registry prerequisite
                  |
                  v
A2 — M005 Business + Platform retention namespaces
                  |
          +-------+----------------+
          |                        |
          v                        v
B — Config revision ledger   A3 — M006 poll safe-ack
    + current pointer                  |
          |                            |
          v                            |
C1 — Source Connection / Binding / Resolver
          |
          v
C2 — Source Sync Job / Scheduler / Reader / lease
          |
          v
C3 — Isolated Qdrant tenant-safe projection candidate
          |
          v
Separate integration release plan for Catalog Search / Product-Service adapters
          |
          v
Separate Outbox/provider/channel receive-send release gates
\`\`\`

Notes:
- Package B requires the canonical Business Registry and its M005 revision-snapshot/audit retention classes before its persistent ledger is enabled.
- Package C requires Business Registry + M005 source-binding/source-sync/catalog-projection policy classes, and a usable approved current Config revision to decide which domain is configured.
- M006 provider poll safe-ack is a separate provider-ingress concern; it does not replace Source Sync Jobs or the Source Reader.
- No package creates a one-size-fits-all multi-tenant processing workflow. Each Business still receives a dedicated workflow bundle materialized from common templates.
- The shared six-role Answer Core remains intact; context adapters and output/persistence boundaries are the integration surfaces.

## 4. Frozen architectural invariants

- Business_ID is immutable, exact-match TEXT and is issued/imported only by the trusted Business Registry.
- Business lifecycle, Config revision lifecycle, channel-account state, source connection/binding state, deployment lifecycle, contact consent and retention policy state remain independent.
- Behavior Config stores business intent and bounded schemas, not credentials/resources/permissions.
- Source Binding stores exact physical resource/operation/field authority and is resolved server-side.
- Customer-triggered Catalog Search uses accepted inbound + active response-batch/worker context; scheduled Source Sync uses a database-owned single-binding job; optional signed incremental-source events are a later separate path.
- Business suspension uses GRACEFUL_DRAIN as the V1 recommendation; new admissions/claims are fenced, pending outbound intents held, but an already-attempting external send may still reach the provider and cannot be labelled cancelled without proof.
- Every Business retention row assignment uses the same Business_ID + record_class composite policy relation. Platform governance has a separate namespace and no fake/system Business_ID fallback.
- Config revision uses immutable snapshot/hash, unique per-Business revision labels, schema version separate from Config_Version, expected-current CAS and one current pointer; rollback creates a new revision.
- Qdrant always enforces a server-derived root Business_ID predicate. Point identity includes Business_ID + Domain + Source_Record_ID; raw Product_ID/Service_ID is not shared-collection point identity.
- No unscoped query; no partial snapshot tombstones; no delete on timeout/403/partial/schema drift/unknown empty result.
- No direct Runtime DML/DDL or broad/future-function grants; exact function-level capability grants only.
- Phase 1 and Phase 4 are not separate rule systems; all agents share these same contracts and phase/channel differences stay in bounded adapters.

## 5. Existing synthetic reference evidence — what it proves and does not prove

### Shared runtime contract harness
- n8n workflow: TEMP - Shared Runtime Contract Conformance (No I/O), ID OUxUYccgfxxBjqyf.
- 12/12 individual manual executions passed (5115–5126).
- Exactly 3 nodes, manual-only, no credentials/external I/O, final active=false and activeVersionId=null.
- Report: SHARED_RUNTIME_CONFORMANCE_HARNESS_EXECUTION_REPORT_2026-11-18.md.
- Proves only a limited set of logical boundaries with synthetic fixtures. It does not prove physical API, database, Sheet, Qdrant, Gateway or provider integration.

### Phase 4 respondent and money-unit references
- V3 open-vocabulary/bias cases: 38/38 synthetic reference cases.
- Money unit MU 28/28 + guard compatibility CG 12/12 + operator evidence CE 8/8 = 48/48 synthetic reference cases.
- DEC-24/25: verified internal inventory/price source is value authority; Pilot Config field is controlled projection; money-unit unit_definition_id must be versioned and evidence-matched; legacy scalar Guard is not compatible with money-unit/v1 JSON.
- These are not live metadata/source/price/n8n integration evidence.

### Qdrant tenant and technical attribute candidates
- Prior T491/T492 isolated candidate tests showed that deterministic composite point identity and Business_ID tenant filters are technically feasible.
- T-491 production tenant isolation remains FAIL/OPEN: existing shared collections were historically observed without a root Business_ID index and raw local IDs; no integrated active search/ingestion route is proven tenant-safe.
- Product candidate 4491 used source-shaped Product fixtures, not a complete live source-to-Qdrant integration.
- Service candidate 4504 read the actual 50-row Services source plus a synthetic second tenant and passed candidate assertions; this is still a candidate, not current active Service integration.
- Reuse unchanged candidate evidence; do not rerun exploratory tests or add global T-series IDs without a register change.

## 6. Cross-package release gates

| Gate | Required proof | Until then |
|---|---|---|
| G-A1 Business_ID authority | Approved issuer/import manifest, exact TEXT rules and orphan/duplicate preflight | No Registry backfill/root FK activation |
| G-A2 lifecycle/bootstrap | Approved Business lifecycle transitions/actor map, GRACEFUL_DRAIN, first Platform policy bootstrap and Business policy values | No Business lifecycle API/first-business bootstrap |
| G-A3 migration toolchain | Approved migration ID/order and coherent Apply/Rollback/checksum/CI set | No migration authoring/apply |
| G-B1 source/cutover | Fresh exact Sheets read, source owner, legacy mapping, one-time cutover, no dual-write/fallback | No Config source migration/current projection write |
| G-B2 Config contract | Approved JSON schemas, Status semantics, Profile/Config separation, actor approvals and M005 retention values | No Config ledger/API or live JSON field use |
| G-C1 Resource authority | Approved workbook/source ownership model, exact resource/schema/principal and read field allowlists | No source binding activation or source read |
| G-C2 credential/worker | Static credential/Drive ACL or approved broker; scheduler/reader identities and worker lease mapping | No Source Reader worker credential or scheduled sync |
| G-C3 Qdrant | Fresh version/collection audit, versioned candidate, tenant payload index, composite IDs, cross-tenant test and rollback | No existing products/services collection mutation/cutover |
| G-D1 main response integration | Trusted Context, pinned Config, Resource Resolver, evidence guard, state/event transaction, Outbox API contracts and bounded synthetic integration | No edits/execution/activation/publication of main bale_crm 2 |
| G-E1 channel/provider release | Independent verified provider account, receive/send mode, retry/unknown reconciliation and send authorization | No real send/receive or provider call |

## 7. Global non-actions and current safety posture

- Phase 4 agent remains paused.
- Main bale_crm 2 (5JoiNHqrA5YFLnYS) remains inactive/unpublished and unchanged.
- T-086, deterministic extractor harness, Persian extractor probe and all existing test harnesses remain untouched.
- New shared contract harness remains inactive/unpublished.
- No live Google Sheets/Data_Dictionary/Crosswalk read/write was performed in this design batch. Latest revalidation had EAI_AGAIN; all 148 Crosswalk Read/Write flags remain false.
- No live PostgreSQL query or SQL apply, no migration/role/grant/permission change, no Qdrant collection/point change, no Provider/Bale/SMS call, no customer/price/source row read, no credential, Docker or deployment change.
- Legacy unmanifested database/migrations/005_phase1_provider_update_poll_state.sql remains excluded; do not execute/rename/transplant.
- Price-dependent behavior remains fail-closed until actual source binding, source schema, unit profile and metadata contract are verified.

## 8. Current next execution

The design/consolidation batch is complete. No further architecture drafting should be repeated unless a real conflict/evidence change appears.

Next physical execution, only after the compact owner/platform gate packet is approved:
1. Package A Task 0 → Business Registry + M005/M006 additive migration/sandbox gates.
2. Package B Task 0 → Config source/JSON schema/Status/retention/actor gates; implement only after A registry/M005 foundation.
3. Package C Task 0 → source ownership/credential/Qdrant gates; implement only after A and usable B current Config projection.
4. Bounded disposable PostgreSQL and isolated Qdrant tests.
5. Separate n8n adapter / main integration plan after all physical contracts and candidate APIs are tested.
6. Only then consider provider receive/send and Outbox release.

See PHASE1_PHASE4_PLATFORM_OWNER_RELEASE_DECISION_PACKET_V1_2026-11-19.md for the consolidated decision/approval items. User/Platform owner decisions do not need to be repeated per agent; all agents must consume the same approved record.

**Classification:** Documentation-only roadmap. No runtime, schema, permission or source change was made.


## 9. Package D — Money Unit Profile / Verified Price / Guard and corrected staged dependency

The Money Unit package is now a separate implementation stream; do not bury it inside generic Config or Source Binding work.

- Canonical baseline: PHASE1_PHASE4_MONEY_UNIT_PROFILE_PRICE_EVIDENCE_AND_GUARD_CANONICAL_BASELINE_V1_2026-11-19.md.
- Physical plan: docs/superpowers/plans/2026-11-19-money-unit-profile-price-evidence-guard-release-plan.md.
- Existing reference evidence is MU 28/28 + CG 12/12 + CE 8/8 = 48/48 synthetic decisions only. Legacy scalar Guard is incompatible with money-unit/v1 JSON.

The corrected dependency sequence is:
1. Package A Registry + M005 foundation.
2. Package B Config Engine infrastructure/schema/CAS using synthetic snapshots; no real activation yet.
3. Package C1 Source Connection/Binding registration and exact operator verification in PENDING_VERIFICATION/disabled state, with explicit read permission and restricted platform verifier. This does not authorize customer/LLM/source-sync/Qdrant use.
4. Package D verifies source, money-unit profile and evidence, builds the decimal-safe adapter and price-aware Guard.
5. Package B activates a real Config revision only after the required Price_Currency_Unit satisfies the freshly verified schema and matching evidence.
6. Package C2 operational Resource Resolver / Source Sync / Qdrant projection is enabled only after current Config + relevant domain + verified active Binding gates pass.
7. Separate main Answer Core integration follows only after all relevant adapter/evidence/Guard/DB tests pass.

This staging resolves the apparent cycle between a required Config money-unit field, Source Binding verification and Config-gated Source Sync. If restricted platform-source verification is not approved, C1 remains pending and the chain stops; no normal Reader bypass is allowed.