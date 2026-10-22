# Goal–Task Completeness Audit and Implementation Gate — 2026-10-22

**Status:** DOCUMENTATION BASELINE RECONCILED; IMPLEMENTATION NOT STARTED BY THIS AUDIT  
**Canonical sources:** `01_SCOPE_AND_GOALS.md`, `03_TASK_BACKLOG_AND_ACCEPTANCE.md`, `05_DECISIONS_AND_OPEN_QUESTIONS.md`, `08_OWNER_GOALS_AND_PHASE_MAP.md`, `09_REQUIREMENTS_TRACEABILITY_AND_RELEASE_PLAN.md`, `10_PHASE1_TEST_STATUS_AND_NEXT_MATRIX.md`, `21_PHASE_COMPLETION_TRACEABILITY.md`, `22_MASTER_GOAL_AND_TASK_CLOSURE_PLAN.md`, `ANSWER_SYSTEM_COMPLETION_ROADMAP.md`.  
**Purpose:** Ensure every owner goal maps to a named task or an explicit deferral, and every task is classified by phase/priority, dependencies, acceptance and current evidence before implementation begins.

## 1. Executive findings

- The reconciled goal register contains **19 goals (G1–G19)**. Phase 3 is intentionally undefined, G18 is a future analytics/management candidate unless re-scoped, G16 (SQL alongside Qdrant) is conditional on a benchmark, and the 100–150-customer idea under G19 is not a mandatory fixed dataset size.
- The backlog now contains **62 unique task IDs**: the existing 54 headings plus eight additions made to close discovered specification gaps. Each task remains separate from its completion status; a planned or contract-only pass is not implementation completion.
- The existing documents were strong on feature areas but uneven on metadata: several older task headings have acceptance prose but no local priority/status/dependency. This audit provides a normalized register and cross-document traceability rather than rewriting all 62 task descriptions in-place.
- Recent Adapter fixtures FX-001–FX-008 exposed specification issues, not a need to harvest all 18 fixtures one pair at a time. The efficient decision is to stop that collection and use T-396 as the contract baseline; see [decision record](35_DECISION_STOP_FIXTURE_HARVEST_USE_T396_BASELINE_2026-10-22.md) and [audit evidence through FX-008](../backups/fx_adapter_fixture_audit_execution3125_2026-10-22.json).
- **No implementation or main-workflow changes are authorized by this document.** The planning baseline is ready to use, but implementation entry remains gated by physical source/schema reconciliation and the applicable owner decisions.
- Gate 1 supporting documents now include five logical drafts (37–41), [read-only graph/source findings](42_GATE1_READONLY_WORKFLOW_SOURCE_FINDINGS_2026-10-22.md) and the [DATA-002/006/007 source-of-truth crosswalk](43_DATA_002_006_007_SOURCE_OF_TRUTH_CROSSWALK_DRAFT_2026-10-22.md). They identify actual node-selection/scope gaps without changing the main workflow or any Sheet.

## 2. Goal-to-task coverage

| Goal | Required outcome | Task coverage | Coverage status / gate |
|---|---|---|---|
| G1 | Generic, multi-business behaviour with no vertical hard-coding or cross-tenant leakage | GEN-001/002/003, ID-001, CFG-001, QA-004/005, SEC-001, DATA-010 | Tasks defined; implementation gap confirmed. Physical mapping precedes main edits. |
| G2 | Answer every answerable part from evidence; unknown/error/conflict handled honestly | ANS-001/003/004/006, SCOPE-001, QA-002/005 | Tasks defined; broad integrated acceptance open. |
| G3 | Correct product/service/approved-domain retrieval; exact filters; empty differs from error | ANS-002/003/004, SCOPE-001, DATA-002/007, RET-001, INDEX-001/002 | Product/Service scoped tests exist; authoritative product source and approved extra-domain source remain unresolved. Indexer risk stays separately deferred. |
| G4 | Customer-appropriate tone without turning inference into fact | TONE-001, MEM-006, CTX-001, QA-005 | Tasks defined; integrated preference/supersession tests open. |
| G5 | Detect customer/request state and choose appropriate reply or clarification/handoff | STATE-001, ANS-006, SEC-001, PH2-001/002 | Tasks defined; transition/persistence integration open. |
| G6 | Keep durable memory, rolling conversation summary/current state, and recent turns separate | MEM-001–006, CTX-001–003, DATA-010, QA-005 | T-388/T-390 are scoped evidence; projection and rollover integration still open. Baseline window is five completed customer+assistant exchanges; current inbound is separate. |
| G7 | Consistent turn history/current state, provenance, idempotency and retries | DATA-002/004/005/006/009/010, ID-001, MEM-002–004 | T-391/T-396 are contract-only passes; live persistence path and physical schema remain unverified. |
| G8 | Never mark an unconfirmed response delivered/sent; reconcile unknown delivery safely | DATA-004/005/010, CHN-001, PH4-003, QA-002/005 | Contract coverage exists; no verified main sender/delivery receipt/write path. |
| G9 | Balance response quality, actual provider tokens, latency, errors and cost | TOK-001/002/003, PERF-001/002 (conditional for scale), ARCH-001, QA-002 | Selected-call measurements exist; whole-turn baseline and safe fallback remain open. Numeric thresholds must be set from a measured baseline, not invented. |
| G10 | Channel-neutral core; channel-specific identities, limits and delivery semantics | CHN-001–003, ID-001, CFG-001, SEC-001, QA-005 | Contract must be completed. First-release connector order is an explicit open decision; Telegram/Instagram rollout is staged. |
| G11 | Repeatable isolated regression and owner-importable handoff | QA-001–005, REL-001/002, SPEC-002 | Fixtures/harnesses exist, but no accepted end-to-end isolated suite or owner handoff package yet. |
| G12 | Deeper analysis in Phase 2 only after Phase 1 data commit | PH2-001/002/003, DATA-004/005/010 | Inactive partial scaffold; implementation gated on reliable Phase 1 commit. |
| G13 | Phase 3 not defined by owner | No implementation task intentionally assigned | UNDEFINED / NOT A CURRENT DELIVERABLE. Do not infer scope from numbering. |
| G14 | Choose prewritten message(s) based on online/offline purchase and inputs | PH4-001/002/003, SEC-001, QA-002 | Separate phase gate; use mock delivery. Actual sender remains off until separately authorized. |
| G15 | Known source of truth, freshness and safe indexing for product/service | DATA-002/003/007/008, DATA-006, RET-001, INDEX-001/002 | Source/schema gate open; Qdrant is treated as a derived index, not presumed master. No live index path is to be run. |
| G16 | Consider SQL/hybrid only if measured benefit over Qdrant | RET-001 | CONDITIONAL. Benchmark only after approved structured source and a fixed Qdrant baseline exist. |
| G17 | Proactively propose improvements with benefit/cost/risk/dependency, without unauthorized side effects | AI-CO-001 | Process requirement. Suggestions remain separate from owner-approved decisions. |
| G18 | Management analytics, hot leads, Knowledge Gap Finder, Channel Tracker, aggregate objection analysis | Explicit Future register in 01/05/08/22; no release-critical implementation task | Future/candidate scope; only promote an item after explicit scope decision. |
| G19 | Coherent synthetic one-month dataset and possible scale check | DATA-003, QA-001, PERF-002 (conditional) | Test seed only. 100–150 customers is an option, not a fixed requirement; derive test size from coverage/baseline. |

## 3. Eight task additions and why they are necessary

| New ID | Priority / phase | Purpose | Dependencies | Definition of done |
|---|---|---|---|---|
| SPEC-002 | MUST / Gate 0, documentation | Close the objective/task traceability baseline before implementation | SPEC-001 and cross-document audit | Every goal mapped; unique task IDs; priority, phase, dependency, acceptance and evidence status recorded; undecided items explicitly deferred/open. Status: `CLOSED_DOCUMENTATION_BASELINE` for the documented map, not owner approval or release readiness. |
| SCOPE-001 | MUST / Phase 1 design | Per-domain capability and approved-source matrix | ANS-001, DATA-002/007, GEN-001 | Each domain has a source, schema, filter/evidence contract and empty/error/unsupported behaviour; unsupported domains fail closed. Domain list needs owner scope decision. |
| ID-001 | MUST / Phase 1 | Explicit Business/Channel/Platform identity bridge | DATA-006/008, GEN-002/003, CHN-001, SEC-001 | `Business_ID + Channel/Account + Platform_User_ID → Customer_ID` rules, uniqueness, collision/non-merge and missing/ambiguous rejection are tested. |
| DATA-010 | MUST / Phase 1 contract | Freeze one canonical customer-context schema and legacy adapter mapping | MEM-001/002/003/005/006, DATA-006/009, ID-001 | One versioned schema resolves casing/types, arrays vs objects, current inbound vs history, rejected output, provenance, legacy snapshots and delivery semantics. |
| QA-005 | MUST / Phase 1 isolated regression | Compact corrected regression for the uncovered identity/context/provenance gaps | DATA-010, ID-001, QA-001, DATA-004/005, MEM-005/006 | One no-I/O suite covers identity isolation, fail-closed rejection, current-inbound dedupe, actual history inputs, delivery evidence, Facts/Insights/Needs and unknown preference provenance with actual-vs-expected assertions. |
| PERF-002 | CONDITIONAL / performance | Scale benchmark without assuming a fixed customer count | DATA-003, QA-001, TOK-001/003, PERF-001 | Benchmark sizes and numeric thresholds derived from baseline and workload; or explicitly remain deferred. Not a Phase 1 entry blocker by itself. |
| CFG-001 | MUST / Phase 1 config contract | Business-specific locale, tone, currency/unit, supported domains/source and contact policy | DATA-002/006/008, GEN-002, SCOPE-001, SEC-001 | Logical configuration contract and mapping; missing/duplicate config fails closed; no cross-business leakage. |
| ARCH-001 | MUST / Phase 1 architecture contract | Role boundaries, multi-Agent orchestration, model/provider quota and budget policy | ANS-001, TOK-001/002/003, PERF-001, QA-002, SCOPE-001 | Non-overlapping role contracts, controlled parallelism/fallback, and measured call/turn budget; provider limits verified rather than guessed. |

## 4. Normalized task register (62 unique IDs)

The acceptance detail remains in `03_TASK_BACKLOG_AND_ACCEPTANCE.md`; this compact register standardizes phase/priority/dependency and the current evidence state.

| Task ID | Phase / priority | Primary goal(s) | Dependencies / gates | Current status |
|---|---|---|---|---|
| SPEC-001 | Gate 0 / MUST | G1–G19 | Owner goal sources | Reconciled baseline |
| DATA-001 | Gate 1 / MUST | G11, G15 | Exact inventory, read-only scope | PARTIAL; full row-quality scan not independently proven |
| DATA-002 | Gate 1 / MUST | G1, G3, G7, G15 | DATA-007/008/010 | Draft logical source map in 43; source ownership/freshness/physical semantics still open |
| DATA-003 | Gate 1 / MUST for fixtures | G11, G19 | DATA-006/008 | QA reported 47/47; source rows/itemized evidence still limited |
| DATA-001A | Gate 1 / support | G11, G15 | DATA-001 | Closed only for identified inventory contradictions |
| MEM-001 | Phase 1 / MUST | G6, G7 | DATA-006/008/010 | Draft; canonical field contract |
| MEM-002 | Phase 1 / MUST | G6, G7 | MEM-001, ID-001 | Draft; split state/history |
| MEM-003 | Phase 1 / MUST | G7, G8 | MEM-001, DATA-004/010 | Contract acceptance required |
| MEM-004 | Phase 1 / MUST | G6, G7, G8 | MEM-003, DATA-004/005 | Contract-only pass; real update path open |
| MEM-005 | Phase 1 / MUST | G6 | MEM-001, DATA-010 | Scoped 5/10 shape pass; history source/projection still open |
| MEM-006 | Phase 1 / MUST | G4, G6, G7 | MEM-001, DATA-010 | Draft; provenance/supersession needed |
| ANS-001 | Phase 1 / MUST | G2, G3 | SCOPE-001, GEN-001 | Contract/implementation acceptance open |
| ANS-002 | Phase 1 / MUST | G2, G3 | DATA-007, SCOPE-001 | Scoped retrieval coverage; source gaps remain |
| ANS-003 | Phase 1 / MUST | G2, G3 | ANS-002, DATA-010 | Scoped evidence; missing/null/empty/error and unresolved regression open |
| ANS-004 | Phase 1 / MUST | G2, G3 | ANS-003, ANS-006 | Scoped Guard regressions; remaining Gate 10 partial |
| ANS-005 | Phase 1 / MUST | G11 | QA-002; safe child-call stub boundary | PARTIAL/BLOCKED for safe parent-caller isolation |
| CTX-001 | Phase 1 / MUST | G4, G6, G9 | MEM-001/005/006 | Scoped structure; per-agent projections open |
| CTX-002 | Phase 1 / MUST | G6 | CTX-001, MEM-005 | Scoped pass; broad language coverage open |
| CTX-003 | Phase 1 / MUST | G6 | CTX-001/002 | Scoped clarification pass; broad coverage open |
| TOK-001 | Phase 1 / MUST | G9 | Provider usage availability | Partial; selected actual calls only |
| TOK-002 | Phase 1 / MUST | G9 | TOK-001, CTX-001 | Controlled comparisons partial |
| TOK-003 | Phase 1 / MUST | G9 | TOK-001, PERF-001 | Open; all-agent total budget/fallback |
| QA-001 | Gate 1–3 / MUST | G11, G19 | DATA-003, DATA-010 | Reusable fixtures exist; dedup/coverage consolidation needed |
| QA-002 | Gate 3 / MUST | G2, G7, G8, G11 | QA-001, ANS tasks, DATA-004/005/010 | Not ready; common end-to-end no-I/O harness needed |
| QA-003 | All test gates / MUST | G11 | Every changed candidate/version | Partial; needs consolidated rollback/regression checklist |
| REL-001 | Gate 6 / MUST | G11 | QA-002, QA-003 and release gates | Not ready |
| REL-002 | Gate 6 / owner action | G11 | REL-001 | Not started; owner manual import/acceptance |
| GEN-001 | Phase 1 / MUST | G1 | GEN-002/003, ID-001 | Contract pass scoped; main implementation gap |
| ANS-006 | Phase 1 / MUST | G2, G5 | ANS-001/003/004, SCOPE-001 | Scoped tests; full multi-part integration open |
| TONE-001 | Phase 1 / MUST | G4 | MEM-006, CTX-001, QA-005 | Partial; explicit/inferred/conflict regression open |
| STATE-001 | Phase 1 / MUST | G5 | ANS-006, SEC-001, DATA-010 | Partial; integrated state transitions open |
| DATA-004 | Phase 1 / MUST | G7, G8 | DATA-006/008/010, MEM-003/004 | Implementation gap; contract first |
| RET-001 | Gate 4 / MUST for retrieval baseline; SQL conditional | G3, G15, G16 | DATA-007; Qdrant baseline | Partial; SQL only if fixed benchmark justifies it |
| CHN-001 | Phase 1 / MUST contract | G8, G10 | ID-001, SEC-001, DATA-010 | Design only; per-channel receipt/id mapping needed |
| PERF-001 | Phase 1 / MUST | G9 | TOK-001/002/003, QA-002 | Planned; total-turn measurement open |
| PH2-001 | Phase 2 / MUST for Phase 2 | G12 | DATA-004/005 and Phase 1 commit | Inactive partial scaffold |
| PH4-001 | Phase 4 / MUST for Phase 4 | G14 | PH4-002/003 | Inactive partial scaffold; no observed sender |
| AI-CO-001 | Cross-phase process | G17 | Ongoing design/review | Process requirement |
| CHN-002 | Channel rollout / SHOULD | G10 | CHN-001, channel approval | Not started |
| CHN-003 | Channel rollout / SHOULD | G10 | CHN-001, platform capabilities/permissions | Not started |
| PH2-002 | Phase 2 / MUST for Phase 2 | G12 | PH2-001, DATA-010 | Output contract incomplete |
| PH2-003 | Phase 2 / MUST for Phase 2 | G12 | PH2-002, confirmed Phase 1 commit | Integration gap |
| PH4-002 | Phase 4 / MUST for Phase 4 | G14 | Purchase-event/input definition | Partial scaffold; mapping acceptance open |
| PH4-003 | Phase 4 / MUST before any send | G8, G14 | PH4-002, CHN-001 | Mock consent/dedup/delivery acceptance open |
| DATA-005 | Phase 1 / MUST | G7, G8 | DATA-004, DATA-010 | Contract model pass; implementation not started |
| SEC-001 | Phase 1 / MUST | G1, G5, G10 | ID-001, GEN-002/003, QA-005 | Design/test gap |
| DATA-006 | Gate 1 / MUST | G7, G15 | DATA-008, DATA-010 | 49-field logical draft plus source crosswalk available; physical/schema semantics pending. See 14 and 43 |
| DATA-007 | Gate 1 / MUST | G3, G15, G16 | Approved source/owner evidence | Source crosswalk draft in 43; authoritative Product/Service source and freshness still unresolved |
| INDEX-001 | Separate safety gate / HIGH | G15 | Separate explicit authorization | Known active fail-open gap, deferred; no live endpoint test |
| INDEX-002 | Separate safety gate / HIGH, conditional authorization | G15 | INDEX-001, exact snapshot, approved source/schema | Design draft; no candidate yet |
| DATA-008 | Gate 1 / MUST | G1, G7, G15 | Read-only source evidence | Ordered headers reported; duplicate-header conflict and physical crosswalk open; read-only graph implications documented in 42 |
| GEN-002 | Phase 1 / MUST | G1 | DATA-008, ID-001 | Implementation gap confirmed |
| GEN-003 | Phase 1 / MUST | G1, G6, G7 | DATA-008, ID-001 | Implementation gap confirmed |
| QA-004 | Phase 1 / MUST | G1 | GEN-002/003, ID-001 | T-395 contract pass scoped; main gap remains |
| DATA-009 | Phase 1 / MUST contract baseline | G6, G7 | DATA-006, DATA-010 | T-396 scoped contract pass; no live Sheet mapping proved |
| SPEC-002 | Gate 0 / MUST documentation | G1–G19 | SPEC-001 and cross-document audit | CLOSED_DOCUMENTATION_BASELINE; not owner scope approval |
| SCOPE-001 | Phase 1 / MUST design | G2, G3 | ANS-001, DATA-002/007, GEN-001 | Draft created; approved source and first-release domain decisions remain open. See 38_SCOPE_001_DOMAIN_SOURCE_CAPABILITY_MATRIX_DRAFT_2026-10-22.md |
| ID-001 | Phase 1 / MUST | G1, G7, G8, G10 | DATA-006/008, GEN-002/003, CHN-001, SEC-001 | Draft created; physical map source and mapping approval remain open. See 39_ID_001_IDENTITY_BRIDGE_CONTRACT_DRAFT_2026-10-22.md |
| DATA-010 | Phase 1 / MUST contract | G1, G6, G7, G8 | MEM-001/002/003/005/006, DATA-006/009, ID-001 | Draft created; physical mapping and output-shape review remain open. See 37_DATA_010_CANONICAL_CONTEXT_SCHEMA_DRAFT_2026-10-22.md |
| QA-005 | Phase 1 / MUST test | G1, G2, G4, G6, G7, G8 | DATA-010, ID-001, QA-001, DATA-004/005 | Planned after contract freeze |
| PERF-002 | Conditional benchmark | G9, G19 | DATA-003, QA-001, TOK-001/003, PERF-001 | Deferred until baseline/scope supports a scale test |
| CFG-001 | Phase 1 / MUST | G1, G3, G4, G10 | DATA-002/006/008, GEN-002, SCOPE-001, SEC-001 | Logical draft created; exact physical headers and approved per-business values remain open. See 40_CFG_001_BUSINESS_CONFIG_CONTRACT_DRAFT_2026-10-22.md |
| ARCH-001 | Phase 1 / MUST | G2, G9, G11 | ANS-001, TOK-001/002/003, PERF-001, QA-002, SCOPE-001 | Role/orchestration draft created; provider quota/usage baseline remains open. See 41_ARCH_001_MULTI_AGENT_ORCHESTRATION_BUDGET_CONTRACT_DRAFT_2026-10-22.md |

## 5. Open owner decisions — recorded, not silently guessed

These are bounded choices, not reasons to repeat already-known goals with the owner:

1. **Phase 1 domains:** SCOPE-001 must propose a capability/source matrix. The safe baseline is product, service, business configuration/rules and customer/CRM context where an approved source exists. Other technical/general knowledge domains should be enabled only when source, limits and fallback are explicit.
2. **First-release connectors:** CHN-001 is MUST; Telegram and Instagram are staged CHN-002/003. Current Bale context does not automatically authorize live sending. Connector order remains a deliberate owner decision.
3. **Physical store/schema:** Google Sheets are current test seeds, not an approved final schema. DATA-006/008/010 block main workflow mapping until exact header ambiguity and target schema are resolved.
4. **Performance numeric targets:** measure baseline first; do not invent latency/token/cost targets.
5. **Phase 3:** undefined until the owner defines it; no task will be fabricated.
6. **SQL and dataset scale:** conditional on measured value/coverage; neither SQL nor 100–150 test customers is a fixed requirement.
7. **Product Indexer:** HIGH safety gap, separately deferred. No active endpoint or Qdrant write should be used to test or fix it under the current answer-system boundary.
8. **Phase 2/Phase 4:** their task definitions exist but their acceptance gates are separate from Phase 1; actual sending remains disabled.

## 6. Definition of Ready — no implementation before these gates

A task may enter implementation only when:
- its goal, priority, phase and dependencies are explicit;
- its input/output schema and source-of-truth are approved or synthetic-only by design;
- exact positive and negative business assertions exist;
- null/missing/empty/unknown/error and delivery states are distinguished where relevant;
- the test harness has a known no-I/O boundary, rollback and post-run read-back;
- the physical source/tab dependency is either resolved or explicitly mocked;
- any owner-dependent choice is resolved for that task, not silently assumed.

## 7. Definition of Done

A task closes only with:
- real actual outputs from the declared candidate or harness;
- its acceptance assertions, with case and assertion totals;
- named source/workflow version and artifact evidence;
- relevant regression and failure controls;
- cleanup/read-back and accurate scope limitations;
- explicit status: design complete, contract tested, candidate integrated, owner accepted, or release-authorized. These statuses are not interchangeable.

## 8. Recommended order after the documentation baseline

1. **Finish Gate 1 documentation:** DATA-008 non-destructive header ambiguity resolution; DATA-006 physical/logical map; DATA-002/007 source-of-truth; DATA-010 canonical schema; SCOPE-001 domain capability matrix; ID-001 identity bridge. Keep original Sheets and main workflow unchanged.
2. **Focused contract suite:** use T-396 as baseline; build QA-005 with corrected inputs, not the inconsistent Gemini expected pack. No need to collect FX-009–FX-018 unless one of those rows is proven to cover a unique missing requirement.
3. **Phase 1 isolated integration design:** GEN-002/003, DATA-004/005, summary rollover after delivery, retrieval stubs, writer/Guard and mock delivery. Parent callers with live HTTP gateways remain blocked until safely isolated.
4. **Remaining scoped answer tests:** finish unique Gate 10, unsupported domain/source contract, context/provenance, and token/latency fallback gaps without rerunning unchanged passes.
5. **After Phase 1 contract acceptance:** separate Phase 2 and Phase 4 work, then channel-specific rollout and owner handoff.

**Current decision:** goal/task design is now represented by a 62-task backlog and the crosswalk above. We do not begin changing the main workflow while Gate 1 contracts/physical schema are unresolved. This is completion of the plan baseline—not a claim that the product has been implemented or released.
