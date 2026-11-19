# Phase 1 + Phase 4 — Cross-Package Static Consistency Review

**Date:** 2026-11-19  
**Status:** STATIC DOCUMENT REVIEW COMPLETE — PHYSICAL / LIVE INTEGRATION NOT TESTED  
**Scope:** Reconcile Packages A/B/C/D, implementation plans, owner decision packet and dependency roadmap after the 2026-11-19 consolidation.  
**Method:** Read back current GitHub files and source contracts; inspect dependency order, lifecycle/audit ownership, file references, retention class names and runtime/implementation gates. No database, n8n, Sheet, source, Qdrant or provider operation was performed by this review.

## 1. Result

The four logical packages and their release plans now share one dependency model. Two material ordering hazards found during the final static review have been corrected:

1. **Business Registry versus M005 lifecycle audit:** The Registry prerequisite creates identity roots and FK relationships only. It does not write normal Business lifecycle events or enable ordinary lifecycle transitions before M005's lifecycle ledger and exact retention assignments exist. First operational Business bootstrap waits until the Platform policy is seeded and the full Business policy set + initial lifecycle event can commit atomically.
2. **Config / Source Binding / Money Unit / Sync cycle:** Config Engine infrastructure and synthetic CAS/schema tests can be built independently; C1 Source Connection/Binding can be staged under authenticated operator verification in PENDING_VERIFICATION/disabled state; Package D validates the price source/profile/evidence and implements the price-aware Guard; only then can a real Config revision be activated with its required Price_Currency_Unit; only after active Config and Binding gates can C2 Source Sync / runtime source use proceed.

The dependency cycle is now explicit and fail-closed. If the restricted operator-verification path or source permission is unavailable, C1 remains pending; a normal Source Reader job cannot be used as a verification bypass.

## 2. Canonical package artifacts

| Package | Canonical baseline | Physical release plan | Static read-back |
|---|---|---|---|
| A — Business Registry / lifecycle / M005 / M006 | PHASE1_PHASE4_BUSINESS_REGISTRY_M005_M006_CANONICAL_IMPLEMENTATION_BASELINE_V1_2026-11-19.md | docs/superpowers/plans/2026-11-19-business-registry-m005-m006-physical-release-plan.md | Verified |
| B — Business Profile / Behavior Config Revision Engine | PHASE1_PHASE4_BUSINESS_CONFIG_REVISION_ENGINE_CANONICAL_BASELINE_V1_2026-11-19.md | docs/superpowers/plans/2026-11-19-business-config-revision-engine-release-plan.md | Verified |
| C — Resource Binding / Resolver / Source Sync / Qdrant | PHASE1_PHASE4_RESOURCE_BINDING_REGISTRY_RESOLVER_CANONICAL_BASELINE_V1_2026-11-19.md | docs/superpowers/plans/2026-11-19-resource-binding-resolver-source-sync-release-plan.md | Verified |
| D — Money Unit / Verified Price / Price Guard | PHASE1_PHASE4_MONEY_UNIT_PROFILE_PRICE_EVIDENCE_AND_GUARD_CANONICAL_BASELINE_V1_2026-11-19.md | docs/superpowers/plans/2026-11-19-money-unit-profile-price-evidence-guard-release-plan.md | Verified |

Integrated references:
- PHASE1_PHASE4_CANONICAL_SHARED_RUNTIME_CONTRACT_V1_FINAL_2026-11-18.md — user-approved logical architecture baseline.
- PHASE1_PHASE4_IMPLEMENTATION_BASELINES_AND_GATED_EXECUTION_ROADMAP_V1_2026-11-19.md — corrected A/B/C/D sequence.
- PHASE1_PHASE4_PLATFORM_OWNER_RELEASE_DECISION_PACKET_V1_2026-11-19.md — consolidated owner decisions.

All 11 package/roadmap/decision files were fetched again from the canonical repository and their expected headings/content were read back. Current source-artifact references were checked against the repository tree. Placeholder migration filenames and test files in physical plans are intentional future outputs, not missing source artifacts. No untracked/assumed files were treated as existing implementation.

## 3. Corrected dependency model

\`\`\`text
A — Business Registry + M005 retention foundation
        |
        +------------------------------+
        |                              |
        v                              v
B — Config Engine core             C1 — Source Connection/Binding
(schema / revision / CAS)              (operator-approved, pending/disabled)
        |                              |
        +---------------+--------------+
                        |
                        v
D — Money Unit profile + evidence + adapter + price-aware Guard
                        |
                        v
B — real Config revision activation (required profile + evidence)
                        |
                        v
C2 — normal Resource Resolver / Source Sync / Qdrant projection
                        |
                        v
Separate main Answer Core / Gateway / Outbox integration plan
                        |
                        v
Separate provider/channel receive/send release
\`\`\`

Important qualifications:
- The C1 operator verification path is not the customer Resource Resolver, Source Scheduler/Reader job, LLM or Qdrant projection path.
- C1 must remain pending if the exact source read permission or restricted verifier is not approved.
- The latest verified Data_Dictionary snapshot marked Price_Currency_Unit required/non-nullable STRING. Preserve this as the current engineering constraint until a fresh exact Data_Dictionary read proves otherwise. Do not activate a real Config revision using null, a guessed scalar or an unverified placeholder.
- Non-price answer behavior may only run when its own Config/domain/source gates are satisfied; it must not inherit an unverified price.
- Package C2 can only run after a real current Config revision and exact active binding exist.

## 4. Key consistency assertions

| Assertion | Outcome | Basis |
|---|---|---|
| One canonical Business_ID authority | CONSISTENT | Package A + shared contract; Sheets are references, not issuers |
| Business lifecycle distinct from Config revision/channel/source/deployment/consent state | CONSISTENT | A/B/C boundaries |
| Business lifecycle event requires M005 retention assignment | CORRECTED / CONSISTENT | A baseline and plan addenda |
| Business and Platform retention namespaces do not fallback to each other | CONSISTENT | A/M005 policy contract |
| M005 Business row assignment binds same policy_id + Business_ID + record_class | CONSISTENT | A baseline |
| Canonical poll failure class key is provider_poll_failure_detail | CONSISTENT | M005 catalog/scope/extension references |
| Legacy unmanifested migration 005 poll prototype stays excluded | CONSISTENT | A baseline/plan |
| Config revision vs Schema_Version vs Profile_Version vs Revision_ID are separate | CONSISTENT | B baseline |
| Config JSON does not grant source/External-AI/Provider/Qdrant rights | CONSISTENT | B/C/shared contract |
| Resource Binding exact source authority is separate from logical Data_Sources alias | CONSISTENT | C baseline |
| C1 pending verification does not authorize runtime source use | CORRECTED / CONSISTENT | C baseline/plan addenda |
| Customer Search resolver is separate from Source Sync resolver | CONSISTENT | C baseline and source contracts |
| Qdrant tenant predicate is server-derived and mandatory on every operation | CONSISTENT | C/shared T491/T492 contract |
| Money-unit profile is separately verified, versioned and source-bound | CONSISTENT | D/shared contract |
| Legacy scalar Guard cannot consume money-unit/v1 JSON | CONSISTENT | D + static compatibility audit |
| Price facts do not imply stock, availability, purchase or send permission | CONSISTENT | D/shared contract |
| Main integration follows physical contract/adapter tests | CONSISTENT | Shared roadmap |

## 5. Existing reference evidence retained without inflation

- Shared Runtime Conformance Harness: 12/12 synthetic reference fixtures PASS, workflow OUxUYccgfxxBjqyf, manual/no-I/O and inactive/unpublished. This is not DB/Sheets/Qdrant/provider integration.
- V3 intake/open-text bias reference cases: 38/38 synthetic decisions accepted.
- Money-unit reference outcomes: MU 28/28 + Guard compatibility CG 12/12 + operator evidence CE 8/8 = 48/48 synthetic decisions.
- Product Qdrant tenant projection candidate used source-shaped fixtures and did not prove a complete live Product source-to-Qdrant integration.
- Service Qdrant candidate read the actual Services Sheet under its prior candidate setup; it did not activate production Service integration.
- T-491 production tenant-safe integration remains open. Existing untagged products/services collections remain unchanged.
- No reference suite was rerun during this static consolidation. No new global T-series ID was created.

## 6. Remaining implementation blockers

### Platform authority and migration
- Approved Business_ID issuer/legacy import manifest and exact TEXT format.
- Business lifecycle five-state/transition approval, requester/approver principal map and GRACEFUL_DRAIN race behavior.
- M005 per-class positive durations, clock starts, expiry disposition, retained metadata and legal-hold rules; separate first Platform policy bootstrap approval.
- Final additive migration ID/filename and exact disposition of unmanifested database/migrations/005_phase1_provider_update_poll_state.sql.
- Exact role names/authenticated principals/function grants and global lock ordering.
- Full explicit Apply/Rollback/checksum/smoke/CI manifest only after migration IDs/checksums are approved.

### Config
- Fresh live Data_Dictionary headers/row IDs/current controlled token vocabulary.
- Business_Config_Master source ownership and one-time no-dual-writer/no-fallback cutover.
- Pilot Status enum semantics (legacy active/draft/deprecated vs description active/suspended/expired).
- Seven JSON Schemas and domain/transform/relation catalogues.
- Revision ledger API/role/approval quorum/retention policy physical design.
- Profile schema/version/cardinality and Locale/Timezone ownership.

### Source / Resource Binding
- Dedicated workbook per business vs shared workbook with authoritative row-level Business_ID. Current Product/Services sources have no Business_ID column.
- Exact current source workbook/tab/headers, source owner/principal and permission evidence.
- Restricted platform-verifier path for C1 pending bindings.
- Static Google service-account Drive ACL or approved fixed-credential adapter/broker.
- Source field/operation/filter allowlists and separately approved External-AI permission.
- Dedicated scheduler/reader roles, session_user → worker mapping and lease fencing.
- Fresh live Qdrant version/collection/payload/index audit, candidate collection and rollback.

### Money / price
- Exact inventory/price source and amount field under independent source Read permission.
- Fresh Data_Dictionary row/tokens and approved money-unit/v1 serialization for required Price_Currency_Unit.
- Trusted operator verifier/evidence process mapped into existing Source Binding/Config audit retention; no new currency-only registry.
- Exact amount grammar, freshness policy, decimal precision and rounding rules.
- Profile-aware Price Evidence Adapter and final Guard; legacy scalar guard remains incompatible.

### Main integration / live state
- Gateway trusted tenant/resource resolver integration not yet proven.
- Customer_State currently uses a User_ID-only legacy lookup path; canonical identity/Business_ID integration remains open.
- Existing sender path is direct rather than canonical response-result/Outbox transaction.
- Old hard-coded A001 → Toman fallback remains in the main workflow until a separately tested migration removes it.
- A fresh live n8n status read timed out during final review. The last successful read showed main bale_crm 2 inactive/unpublished; status was not independently re-confirmed in this pass.

## 7. Verification limits and non-actions

This review was static documentation/repository verification only:
- No SQL/DDL or migration was authored/applied to any database.
- No live PostgreSQL schema/data/role/grant was read or modified.
- No Google Sheets/Data_Dictionary/Crosswalk record was read/written in this pass; prior metadata revalidation failed with DNS EAI_AGAIN.
- No source/customer/price/inventory row was read.
- No Source Binding or Google Reader credential was created/enabled.
- No Qdrant collection/point was read/written/deleted in this pass.
- No n8n workflow was edited/executed/activated/published in this pass.
- No Provider/Bale/SMS call, credential change, Docker or deployment operation occurred.
- Main bale_crm 2 and Phase 4 remain under their existing inactive/paused safety boundaries.

**Review result:** Package A/B/C/D documentation and dependency sequencing are internally consistent at the logical level after the recorded addenda. Physical readiness remains gated by the evidence/owner decisions in section 6.


## 8. Final evidence-hash ordering correction — Package D

## 8. Final evidence-hash ordering correction — Package D

A further static pass found a potential self-reference if Operator Verification Evidence contained the final Config Snapshot_Hash while the Config snapshot itself stored the evidence_ref. This has been removed:

1. Allocate Config draft Revision_ID and canonical Money Unit Profile.
2. Hash the profile independently.
3. Create evidence bound to Business_ID + Config_Version + Revision_ID + Source_Binding/source schema + profile hash + unit identifiers + effective period + trusted verifier/time/evidence reference.
4. Add evidence_ref to the Config draft.
5. Compute the final Config Snapshot_Hash over the completed snapshot.
6. Approve/activate that exact final hash.
7. Record the final snapshot hash as a one-way audit link if needed.

The evidence/Config hash contract now avoids a circular dependency. The Package D baseline and physical plan contain the matching addenda.
