# Master Goal & Task Closure Plan — CRM Answer System

**Updated:** 2026-10-22  
**Purpose:** Canonical crosswalk between owner goals, task IDs, existing evidence, remaining work, blockers and release gates.  
**Status:** Goal/task baseline reconciled across G1–G19 and 62 unique task IDs; Gate 1 contracts and implementation/release remain incomplete. This is not a production-readiness statement.

## 1. Executive status

**Gate 1 source crosswalk (2026-10-22):** [43_DATA_002_006_007_SOURCE_OF_TRUTH_CROSSWALK_DRAFT_2026-10-22.md](43_DATA_002_006_007_SOURCE_OF_TRUTH_CROSSWALK_DRAFT_2026-10-22.md) separates GRAPH-READ, owner-returned GEMINI-REPORT and proposal. [Read-only node constraints](42_GATE1_READONLY_WORKFLOW_SOURCE_FINDINGS_2026-10-22.md) identify no-filter first-row business config, User_ID-only state/CRM retrieval, and context projection gaps. These are design blockers; no live reads or edits were performed.

**Completeness audit (2026-10-22):** The full goal-to-task crosswalk, normalized 62-task register, new gap tasks and Definition of Ready/Done are in [36_GOAL_TASK_COMPLETENESS_AUDIT_2026-10-22.md](36_GOAL_TASK_COMPLETENESS_AUDIT_2026-10-22.md). Eight task additions close the explicit specification gaps: SPEC-002, SCOPE-001, ID-001, CFG-001, ARCH-001, DATA-010, QA-005 and conditional PERF-002. This closes the documentation baseline only; open owner decisions, physical schema/source gaps and all implementation remain open.

The product goal is now consolidated from the owner’s stated requirements and the existing project records. The remaining uncertainty is not whether the system should be generic, answer grounded questions, adapt tone and track customer state; those are confirmed goals. The open questions are primarily physical source/schema reconciliation, exact connector scope for the first handoff, and evidence required to prove the implementation.

**Do not collapse these different statuses:**
- A design or contract document exists.
- An isolated synthetic contract test passed.
- The current n8n draft implements the behavior.
- An end-to-end isolated path passed with dependency stubs.
- The owner imported and manually accepted a handoff package.
- A production workflow is authorised to run.

Only the status actually evidenced may be reported. No project-wide percentage is valid until goal acceptance boundaries are reconciled and every requirement is mapped to an acceptance test without double counting.

## 2. Boundaries that apply throughout this plan

1. Main answer workflow `bale_crm 2` (`5JoiNHqrA5YFLnYS`) must remain inactive/unpublished during this phase of testing.
2. Do not run the old `bale_crm` workflow (`AmF6qbmcUcx46BqE`).
3. No real customer message or sender, no production parent/caller execution, no live CRM/Google Sheets/DataTable write, no Qdrant PUT/upsert, no Product Indexer webhook and no indexing-mode test on the active endpoint during answer-system contract work.
4. Synthetic harnesses must be isolated, inactive/unpublished after testing, have no unintended I/O nodes, and receive post-run read-back.
5. Product Indexer fail-open behavior is a known HIGH risk, but its mitigation is deliberately deferred pending the project’s scope order and separate authorization. Never invoke its live endpoint to test it.
6. Current Google Sheets are test seed data, not an approved final schema. Gemini has Sheets-only visibility and must not be expected to audit n8n. The reported physical column counts differ from the proposed normalized TEST_ contracts (e.g. original Customer_State 58 vs TEST_Customer_State 21; Business_Config_Master 20 vs TEST version 15; product 8 vs TEST catalog 15; Services 11 vs TEST catalog 16). TEST_ tabs are test fixtures, not drop-in replacements for physical n8n source tabs.
7. Never infer that missing, empty, null, zero, false, retrieval error, delivery unknown or unconfirmed delivery mean the same thing.
8. No actual schema or write-path changes until DATA-008 and the logical/physical mapping gates are resolved.

## 3. Reconciled product goals and acceptance outcomes

### Phase 1 — answer, customer context and safe persistence (release-critical)

| Goal ID | Confirmed goal | Acceptance outcome | Main tasks | Current evidence/status |
|---|---|---|---|---|
| G1 | Generic, multi-business operation; no automotive/store-specific hardcoding | Business configuration selected by explicit Business_ID; customer state keyed by business + customer/channel identity; no cross-business leakage; unknown/duplicate config fails closed | GEN-001/002/003, ID-001, CFG-001, QA-004/005, SEC-001, DATA-010 | T-395 passed 10/10 cases and 30/30 assertions in memory. Main graph still hardcodes A001, takes first business-profile item and filters Customer_State by User_ID only. Contract PASS, implementation GAP. |
| G2 | Answer every answerable part of a request from available evidence | Every explicit question/field is accounted for; known parts answered; missing/conflicting/error parts disclosed or clarified; no unsupported claim; evidence/covered/unresolved/Guard outputs agree | ANS-001/002/003/004/006, SCOPE-001, QA-002/005 | Historic 15/18 Base-Phase goal groups have scoped evidence; AS-10 remains PARTIAL. Multiple Guard regressions exist, but broad answer-path integration is not accepted. |
| G3 | Accurate product/service/business retrieval | Source error differs from valid empty; explicit filters stay exact; evidence must belong to the selected record/entity; preserve known facts under partial retrieval; no cross-record borrowing | ANS-002/003/004, SCOPE-001, DATA-002/007/010, RET-001, R-274–R-282 | Many scoped Product/Service tests pass; generic extra-domain R-278 remains BLOCKED. Product source-of-truth remains unresolved. |
| G4 | Customer-appropriate language and brand tone | Explicit preference wins; inferred preference remains labelled as inference; contradictory/stale preference is not silently overwritten; unknown preference uses safe business default | TONE-001, MEM-006, CTX-001 | Partial design/model evidence only; durable preference updates and an integrated style regression remain open. |
| G5 | Detect customer/request status and react appropriately | Distinguish new/returning, open/resolved question, complaint/objection, ambiguity, retrieval failure and potential human handoff; hard opt-out/contact restrictions win | STATE-001, ANS-006, SEC-001 | Specialized agent paths exist; complete state transition and persistence behavior is not certified. |
| G6 | Maintain three separate context layers | Durable sourced customer memory; rolling Conversation_Summary/Current_State; Recent_Turns as five completed customer+assistant exchanges; current inbound stays separate | MEM-001–006, CTX-001–003, DATA-010, QA-005 | T-388 structural and T-390 scoped LLM checks passed; summary rollover, prompt projections, preference persistence and integration remain open. |
| G7 | Keep turn history and customer state consistent | Append each inbound/paired response with stable IDs, timestamps, provenance, lifecycle status and idempotency; explicit append/update/supersede semantics; no duplicate retry | DATA-002/004/005/006/009/010, ID-001, MEM-002–004 | T-391: 12/12 cases and 48/48 assertions in-memory. T-396: 15/15 cases and 41/41 assertions for a synthetic legacy-row-to-context adapter. Neither proves live Sheet compatibility or write path. |
| G8 | Do not call a response sent before confirmed delivery | Delivery pending/confirmed/failed/unknown is separate from processing and response preparation; unknown is reconciled safely; persistence retry does not resend a confirmed message | DATA-004/005/010, CHN-001, QA-002/005 | Contract-only evidence in T-391; main graph lacks a verified sender/receipt and state write path. |
| G9 | Keep answer quality, provider-token usage, latency and error rate balanced | Measure per-agent prompt/completion tokens where provided, aggregate tokens/retries/latency per turn, answer completeness and quota/timeout degradation; optimize only with controlled comparisons | TOK-001–003, PERF-001, ARCH-001, PERF-002 (conditional) | T-279 controlled prompt-token comparison and T-389/T-390 selected-call usage exist; total-turn budget and latency/error fallback are not proven. |
| G10 | Support channel-neutral logic, extensible to Telegram, Instagram, Bale and others | Canonical inbound/outbound envelope; explicit identity/channel-account mapping; per-channel limits, receipts, opt-out, retries and capabilities; test adapters separately | CHN-001–003, ID-001, CFG-001, SEC-001 | Contract/design only; no channel rollout or identity mapping is certified. First-release connector order remains open. |
| G11 | Provide a repeatable isolated regression and owner-testable package | Stable synthetic fixtures, expected business assertions, rollback/read-back, sanitised export and configuration checklist; owner can import and test without auto-publication | QA-001–005, REL-001/002, SPEC-002 | Fixtures/harnesses and per-test cleanup evidence exist; shared end-to-end test path and release package remain NOT READY. |

### Phase 2 — deeper analysis after a successful Phase 1 data commit

| Goal ID | Confirmed scope | Acceptance outcome | Main tasks | Status |
|---|---|---|---|---|
| G12 | Run deeper customer/request analysis separately from the latency-sensitive answer | Only consume a committed event/version; output structured and sourced analysis with computed_at, explicit/inferred distinction and supersession rules; retry-safe; stale analysis cannot overwrite newer state; failure cannot damage a delivered answer | PH2-001/002/003 | Workflow is inactive and incomplete: current analysis path ends at a contract builder and history/upsert nodes are disconnected. Integration GAP; do not start before Phase 1 persistence. |

### Phase 3

| Goal ID | Confirmed scope | Acceptance outcome | Status |
|---|---|---|---|
| G13 | The owner has not defined Phase 3 yet | Do not invent work from the phase number; leave deliberately undefined until the owner defines it | UNDEFINED / NOT A CURRENT DELIVERABLE |

### Phase 4 — purchase-triggered, pre-written messaging

| Goal ID | Confirmed scope | Acceptance outcome | Main tasks | Status |
|---|---|---|---|---|
| G14 | Choose pre-written message(s) based on online or in-person purchase and its available inputs | Deterministic trigger/template map; required/missing input handling; consent/opt-out; permitted timing/channel; idempotent event/message; mock delivery receipts and safe retry; human review where configured | PH4-001/002/003 | Inactive partial scaffold; queue/safety branches exist but no outbound sender was found in the inspected graph. Separate acceptance gate; real sending remains disabled. |

### Cross-phase / conditional goals

| Goal ID | Goal | Priority and acceptance boundary |
|---|---|---|
| G15 | Product/service source of truth, freshness and safe indexing | MUST resolve source/ownership/schema before claiming complete retrieval. Product Indexer’s HIGH fail-open gap remains separate and deferred; do not invoke its live endpoint. |
| G16 | Consider SQL alongside Qdrant | CONDITIONAL: run a fixed benchmark only after the current Qdrant baseline/source contract is clear; add SQL only if measured accuracy, latency or cost improves. Not an assumed implementation requirement. |
| G17 | Offer better approaches, edge cases and trade-offs proactively | Process requirement: label proposals separately from confirmed decisions; include benefit, risk, cost, dependency and priority; never apply side effects without authorization. |
| G18 | Management analytics, hot leads, Knowledge Gap Finder, Channel Tracker and aggregate objection reporting | FUTURE / Phase 2 candidate unless the owner explicitly brings an item into scope. Not a hidden Phase 1 release gate. |
| G19 | 100–150 customer scale test | CONDITIONAL sizing idea, not a fixed minimum dataset size. Derive fixture volume from coverage, coherence and execution budget. |

## 4. Task status register (authoritative summary, 2026-10-21)

The detailed acceptance statements remain in `03_TASK_BACKLOG_AND_ACCEPTANCE.md`; evidence lives in `TEST_INDEX.md`, `CURRENT_STATE.md`, `ANSWER_SYSTEM_COMPLETION_ROADMAP.md` and per-test artifacts.

| Task / group | Status | Evidence or completion blocker |
|---|---|---|
| SPEC-001 | RECONCILED_BASELINE | Owner goals are consolidated in this file and `08_OWNER_GOALS_AND_PHASE_MAP.md`; exact release gates are now proposed. Do not ask the owner to restate known goals. |
| DATA-001 | PARTIAL | Updated Gemini report confirms six original tabs and reports zero blank/duplicate headers, but exact original ordered header strings are not printed and all-row quality coverage is not proven. See `24_GEMINI_SHEETS_AUDIT_REPORT_2026-10-21.md`. |
| DATA-001A | CLOSED | Prior tab/header/date contradictions reconciled to the extent of the reports received. This does not upgrade DATA-001. |
| DATA-002 | OPEN / SOURCE-DEPENDENT | Tab names/counts are now reported; exact physical headers/semantics and authoritative product/source freshness still need verification. |
| DATA-003 | SYNTHETIC LAYER + QA REPORTED PASS 47/47; ITEMIZED EVIDENCE PENDING | Gemini reports 9 TEST_ tabs, the expected header counts/order, and 47/47 QA checks PASS with zero FAIL/not-checkable. This remains owner-returned evidence because the exact ordered original headers and per-check assertion list were not printed. |
| MEM-001/002/006 | DESIGN DRAFT | Canonical field, state/history split and provenance/supersession rules need final alignment with DATA-006 and the reconciled schema. |
| MEM-003/004 | CONTRACT PASS ONLY | T-391 synthetic persistence model passed; live append/upsert and delivery-gated state update are not implemented/verified. |
| MEM-005 / CTX-001 | PASS_SCOPED STRUCTURE; PROJECTION OPEN | T-388 checked 5/10 shape, but downstream agents slice history again; exact effective projection and summary freshness need role-by-role acceptance. |
| CTX-002/003 | PASS_SCOPED | T-390 resolved one near reference within the five-exchange window and clarified when outside/uncertain. Expand language/task coverage later. |
| ANS-001/002/003/004/006 | SCOPED EVIDENCE / PARTIAL GOAL ACCEPTANCE | Existing product/service, multipart and Guard tests are valuable; full generic/multi-business integration and remaining Gate 10 matrix are open. |
| ANS-005 / R-276 | PARTIAL / BLOCKED FOR PARENT ISOLATION | Child return shapes were tested; safely mocking parent Execute Workflow results is not available. Do not execute a parent caller that can reach a live HTTP gateway. |
| R-274/275/277/279/280/281/282/283 | PASS WITH DECLARED SCOPE | See project status reconciliation for exact limits; historical snapshot and sample-bounded results are not universal claims. |
| R-278 | BLOCKED | No approved real non-Product/Service source + schema. T-387’s five cases are contract-only evidence, not an end-to-end adapter. |
| GEN-001 / QA-004 | CONTRACT PASS_SCOPED; MAIN GAP OPEN | T-395, Execution 3020, 10/10 cases and 30/30 assertions; implementation still hardcodes A001 and does not scope state by Business_ID. |
| GEN-002/003 | IMPLEMENTATION GAP CONFIRMED | Need explicit config selection and Business_ID + customer identity key after DATA-008; duplicate/missing config must fail closed. |
| TONE-001 / STATE-001 | PARTIAL / DESIGN-TO-INTEGRATION OPEN | Need synthetic regression groups for explicit/inferred preference, new/returning customer, complaint, human handoff, ambiguity and opt-out. |
| TOK-001/002 | PARTIAL MEASUREMENT | T-279 and T-389/T-390 report real provider usage for bounded calls, not every agent or total turn. |
| TOK-003 / PERF-001 | OPEN | Need fixed multi-intent fixture, total tokens, latency, retries, provider quota/rate-limit and safe degradation measures. |
| QA-001/003 | PARTIAL, REUSABLE ARTIFACTS EXIST | Multiple synthetic fixtures and cleanups exist; consolidate into a deduplicated regression suite and release gate. |
| QA-002 / REL-001/002 | NOT READY | No accepted end-to-end isolated path or owner handoff package yet. No automatic activation/publication. |
| DATA-004/005 | MODEL PASS, IMPLEMENTATION GAP | T-391 does not prove live persistence; graph audit found no visible append/state-upsert path. |
| DATA-006 | DRAFT AVAILABLE / HEADER CROSSWALK PENDING | The report confirms CRM_Final has 49 columns and reports 49 headers copied to TEST_Legacy_CRM_Final, but does not list their exact names/order in the returned report. Obtain the exact ordered header lists and reconcile each legacy field to the canonical map before implementation. |
| DATA-007 | OPEN | Service Indexer draft source path was read, but product authoritative source, input schema, freshness and owner remain unresolved. |
| DATA-008 | INVENTORY COUNTS REPORTED; HEADER ENUMERATION PENDING | Six original tabs, row/column counts, zero blank/duplicate headers, and nine TEST_ header checks are reported. The literal ordered header list for each of the six original tabs is still absent, preventing field-level physical crosswalk. Run `26_GEMINI_EXACT_HEADER_INVENTORY_PROMPT.md`; no n8n mapping changes until then. |
| DATA-009 | PASS_SCOPED | T-396 / Execution 3021: 15/15 cases, 41/41 assertions for synthetic legacy-row-to-context adapter. No Sheet reads/writes and no physical mapping proved. |
| RET-001 | PARTIAL / CONDITIONAL SQL | Current query/search tests are sample-bounded; no SQL work until a benchmark proves value. |
| CHN-001 | DESIGN ONLY | Canonical channel-neutral adapter contract needs concrete field schema and delivery/identity acceptance. |
| CHN-002/003 | SHOULD / NOT STARTED | Telegram and Instagram integration are staged, separate acceptance items; first-release order is open. |
| PH2-001/002/003 | PARTIAL SCAFFOLD / BLOCKED ON PHASE 1 COMMIT | Disconnected history persistence prevents acceptance of after-commit analysis. |
| PH4-001/002/003 | PARTIAL SCAFFOLD / SEPARATE GATE | Queue/safety branches are not proof of correct event/template handling or actual delivery; test with mock delivery only. |
| SEC-001 | DESIGN/TEST GAP | Data minimization, identity separation and hard opt-out must be included in integration acceptance. |
| INDEX-001/002 | HIGH OPEN / DEFERRED | T-392 and T-393 are synthetic/copy-only. Active Product Indexer’s fail-open mode gap is not fixed; candidate requires separate authorization and mock-only tests. |
| AI-CO-001 | PROCESS REQUIREMENT / NOT AN IMPLEMENTATION GATE | Continue recording improvement suggestions and trade-offs without applying unapproved changes. |
| SPEC-002 | CLOSED_DOCUMENTATION_BASELINE | [36_GOAL_TASK_COMPLETENESS_AUDIT_2026-10-22.md](36_GOAL_TASK_COMPLETENESS_AUDIT_2026-10-22.md) maps G1–G19 to 62 unique task IDs, records new gaps and defines Ready/Done gates. This is not owner approval or implementation completion. |
| SCOPE-001 | DRAFT_CREATED_PENDING_SOURCE_APPROVAL | [38_SCOPE_001_DOMAIN_SOURCE_CAPABILITY_MATRIX_DRAFT_2026-10-22.md](38_SCOPE_001_DOMAIN_SOURCE_CAPABILITY_MATRIX_DRAFT_2026-10-22.md); approve exact domain/source coverage and freshness limits before enabling. |
| ID-001 | DRAFT_CREATED_PENDING_MAPPING_SOURCE | [39_ID_001_IDENTITY_BRIDGE_CONTRACT_DRAFT_2026-10-22.md](39_ID_001_IDENTITY_BRIDGE_CONTRACT_DRAFT_2026-10-22.md); physical map source and uniqueness/ownership remain open. |
| DATA-010 | DRAFT_CREATED_PENDING_CROSSWALK_AND_REVIEW | [37_DATA_010_CANONICAL_CONTEXT_SCHEMA_DRAFT_2026-10-22.md](37_DATA_010_CANONICAL_CONTEXT_SCHEMA_DRAFT_2026-10-22.md) defines one candidate envelope plus the current-builder compatibility projection. Physical schema, identity mapping, and source-of-truth crosswalk remain open; no implementation was changed. |
| QA-005 | PLANNED_AFTER_DATA-010 | Small corrected no-I/O regression for identity, rejected-context fail-closed, real history input, current inbound separation, delivery evidence and fact/preference provenance. |
| PERF-002 | CONDITIONAL_DEFERRED | Scale benchmark only after DATA-003 and baseline justify it; do not treat 100–150 customers as a mandatory minimum. |
| CFG-001 | DRAFT_CREATED_PENDING_PHYSICAL_CROSSWALK | [40_CFG_001_BUSINESS_CONFIG_CONTRACT_DRAFT_2026-10-22.md](40_CFG_001_BUSINESS_CONFIG_CONTRACT_DRAFT_2026-10-22.md); physical header mapping and approved config values remain open. |
| ARCH-001 | DRAFT_CREATED_PENDING_PROVIDER_BASELINE | [41_ARCH_001_MULTI_AGENT_ORCHESTRATION_BUDGET_CONTRACT_DRAFT_2026-10-22.md](41_ARCH_001_MULTI_AGENT_ORCHESTRATION_BUDGET_CONTRACT_DRAFT_2026-10-22.md); current provider quotas/turn-level budget measurement remain open. |

## 4A. Exact-ID completeness supplements

The entries below are called out separately so that no task is hidden inside an ID range or a broader goal row.

| Task ID | Status | Remaining evidence / dependency |
|---|---|---|
| ANS-003 | SCOPED EVIDENCE; BROADER ACCEPTANCE OPEN | Evidence/unresolved ledgers have many scoped Guard tests; complete field-presence, missing/null/empty/error distinctions and writer-empty-evidence regression in the deduplicated suite. |
| ANS-004 | SCOPED REGRESSIONS; GATE 10 PARTIAL | T-372–T-386 and related Guard work improve selected-row facts and unsupported-claim removal; finish only the unique positive/negative combinations not already evidenced. |
| CHN-003 | SHOULD / NOT STARTED | Instagram capability/permission and identity/receipt contract plus mock acceptance; not a Phase 1 blocker for the core answer harness until connector rollout is selected. |
| CTX-003 | PASS_SCOPED | T-390 supports clarification when the referent is outside the reliable five-exchange window or remains ambiguous; broad language coverage remains unproven. |
| DATA-005 | CONTRACT MODEL PASS; IMPLEMENTATION NOT STARTED | T-391 covered write failure, unknown delivery and retry in memory. Prove the recovery contract with isolated mock persistence and read-back only after DATA-008/schema mapping. |
| GEN-003 | IMPLEMENTATION GAP CONFIRMED | Scope Customer_State by Business_ID + customer identity; current main read uses User_ID only. DATA-008 precedes the physical mapping. |
| INDEX-002 | DESIGN_DRAFT / DEFERRED_NOT_STARTED | No candidate workflow exists. Requires separate authorization, exact active snapshot, mock sink and pre-write rejection controls; never execute live indexing paths. |
| MEM-004 | CONTRACT PASS ONLY | T-391 modeled summary/state rollover after confirmed delivery; real write path and main-workflow update are absent/unverified. |
| PH2-002 | DESIGN / IMPLEMENTATION GAP | Structured, versioned analysis output must preserve source event/version, computed_at and explicit-vs-inferred status; gated on Phase 1 commit contract. |
| PH2-003 | IMPLEMENTATION GAP | After-commit trigger, retry idempotency, stale-event ordering and failure isolation are unproven; keep Phase 2 separate/inactive until Phase 1 persistence passes. |
| PH4-002 | PARTIAL SCAFFOLD / ACCEPTANCE OPEN | Define online vs in-person purchase inputs, missing-input behavior and deterministic template mapping; test only with synthetic events. |
| PH4-003 | ACCEPTANCE OPEN / NO REAL SEND | Consent/opt-out, idempotency, permitted timing, unknown delivery and retry must pass mock-delivery scenarios before any actual sender can be authorized. |
| QA-003 | PER-TEST CLEANUP EVIDENCE EXISTS; SUITE-LEVEL REGRESSION OPEN | Each candidate needs snapshot/version/read-back and restoration. Consolidate a deduplicated regression suite and prove rollback across the integrated candidate. |
| REL-002 | NOT STARTED | Requires a complete sanitized package and owner-facing checklist first; owner's manual import/acceptance is a later separate gate. |
| TOK-002 | PARTIAL CONTROLLED COMPARISONS | T-279 compared writer context/token use; T-388–T-390 compared window/projection and measured selected calls. Complete the fixed-input comparison with answer quality, evidence, clarification, aggregate token usage and latency. |

### New exact IDs added by the 2026-10-22 completeness audit
- **SPEC-002** — Gate 0 documentation baseline closed; this does not authorise implementation or mark owner decisions approved.
- **SCOPE-001** — approved domain/source capability matrix; open prerequisite.
- **ID-001** — cross-business/channel identity bridge; open prerequisite.
- **DATA-010** — versioned canonical Context schema; open prerequisite.
- **QA-005** — minimal corrected identity/context/provenance regression suite; after DATA-010/ID-001.
- **PERF-002** — optional conditional scale benchmark, not current release-critical.

### Additional task IDs introduced in the 2026-10-22 audit
- **CFG-001:** business-specific configuration contract (currency/unit, tone/locale, domain/source and contact policy).
- **ARCH-001:** multi-Agent role boundaries, orchestration and provider/token budget contract.

## 5. Remaining response-system regression inventory

The current roadmap has six groups totaling **46 planned scenario slots**: A=5 (Gate 10), B=10 (R-278/domain adapter), C=12 (history/preferences), D=8 (token/context/quality), E=5 (caller output), F=6 (integration). These are scenario slots, not guaranteed execution count; one scenario may need a positive control, preflight and cleanup runs. On the current conservative classification, 7 slots have an explicit scoped pass that maps directly to a slot (B2/B6/B7 and C1–C4); **39 of 46 are not yet closed at exact-slot level** and still need evidence mapping, test, implementation, or resolution of a blocker. A1/A2 are deliberately not counted closed until existing artifacts are mapped to their exact acceptance assertions.

A slot is not closed merely because a related test passed. The existing evidence must be mapped to the exact input, output assertion, source/version and cleanup criteria. Based on the latest matrix:
- **A / Gate 10:** A1/A2 require artifact-level coverage confirmation; A3 unsupported booking claim negative and A4 explicit-source positive control remain open if booking is in scope; A5 field-combination matrix remains partial.
- **B / retrieval adapter:** T-387 supports scoped contract cases for normalized record, unsupported domain, valid empty, error-vs-empty and rejection of indexing mode. Real approved source is still absent; B1/B4/B5 are blocked, B3 and B8 remain open, B9 is a known active ID-digit gap, and B10 is only partial.
- **C / customer context:** C1–C4 have scoped structural/LLM evidence. C5–C12 remain open or partial for provenance, explicit-vs-inferred preference, supersession, business/customer isolation, empty-vs-error, current-intent/opt-out, summary rollover and delivery-gated persistence.
- **D / token and response quality:** all-agent total turn budget, compact-by-relevance quality, distractor removal, provenance preservation, output reserve and safe quota/timeout fallback remain partially or not proven.
- **E / caller errors:** E1–E5 remain blocked until a parent harness can safely stub child calls without reaching the live HTTP gateway.
- **F / end-to-end integration:** F1–F6 remain NOT READY pending a common no-I/O harness with mock retrieval, mock delivery, persistence simulation and cleanup/read-back.

**Count rule:** the planning ledger currently has 39/46 slots not closed at exact-slot level; this is a count of scenario slots needing further work/evidence, not a prediction of 39 executions. After A1/A2 artifact-level review and deduplication, the precise execution plan may shrink or split into paired controls. Never count T-387/T-391/T-395/T-396 contract assertions as production-path passes.

## 6. Dependency-ordered closure plan

### Gate 0 — goals, priorities and traceability (documentation-first)
1. Keep this document as the crosswalk; align scope/backlog/test matrix with it.
2. Mark every goal Must / Should / Conditional / Future; keep Phase 3 undefined.
3. Keep every blocker visible; no global completion percentage.

**Exit:** no known owner goal is missing, tasks are not duplicated as separate goals, each Must has owner-facing acceptance and task/evidence references.

### Gate 1 — physical source/tab and data-contract reconciliation
1. Run the read-only Gemini tab reconciliation prompt and return exact tabs, header lists, aggregate counts and the requested limitations.
2. Reconcile configured n8n tab names (`Business_Config_Master`, `Customer_State`, `CRM_Final`, `Services`, `product`) with the report; never assume a tab exists just because a node refers to it.
3. Set data source of truth and freshness/uniqueness rules for product/service, CRM history and derived memory.
4. Finalize DATA-006 canonical field mapping and DATA-003 synthetic dataset plan only when mapping is evidence-based.

**Exit:** physical source map signed off in documentation; no live Sheet modified.

### Gate 2 — finish Phase 1 contracts and isolated behavior
1. Scope GEN-002/003 and ID-001 after the tab inventory is resolved; then freeze DATA-010 canonical context schema.
2. Validate adapter projections and summary/current-state rollover after confirmed delivery; keep inbound separate; prove idempotency and provenance.
3. Finish the deduplicated Gate 10 tests, including paired negative/positive controls.
4. Build a safe parent/caller isolation path or document R-276 as blocked if tools cannot mock it.
5. Test token budget, latency, provider quota and safe fallback on a fixed multi-domain suite.

**Exit:** every required positive/negative case has actual outputs + business assertions + cleanup/read-back; no live I/O.

### Gate 3 — integrated isolated answer + persistence regression
1. One no-I/O copy integrates validation → planning → mocked retrieval → evidence → Writer/Guard → mock delivery receipt → persistence model.
2. Test confirmed, failed, and unknown delivery; write failure after delivery; safe retry; no duplicate turns; no cross-business leak.
3. Run regression over prior accepted field/availability and multipart cases against the candidate version.

**Exit:** business invariants hold end-to-end in the isolated candidate. Main workflow stays inactive/unpublished.

### Gate 4 — source correctness, indexer and optional search comparison
1. Resolve authoritative product/service source first (DATA-007).
2. Handle INDEX-001/002 only under separately authorised, isolated candidate scope; no live mode/index calls or Qdrant PUT.
3. Evaluate SQL only if RET-001 benchmark criteria and a trusted structured source exist.

**Exit:** source schema, freshness, index/search boundary and failure behavior are documented and tested. This gate must not be used to shortcut the current answer/persistence tasks.

### Gate 5 — Phase 2 and Phase 4, separate from Phase 1 acceptance
1. Phase 2: structured versioned analysis only after successful Phase 1 commit; idempotent and stale-event-safe.
2. Phase 4: online/in-person purchase inputs, templates, consent/opt-out, review gates and mock delivery lifecycle.
3. Keep actual sender disabled until the owner explicitly authorizes its separate manual testing.

### Gate 6 — handoff to owner
Provide sanitized, versioned workflow exports; credential placeholders; environment/configuration checklist; fixture and expected output suite; known limitations; import/test/reset/rollback steps. The owner’s manual import and acceptance are separate from our documentation and harness passes.

## 7. Next action and owner dependency

The goal/task documentation baseline is now reconciled and tracked in `phase-specification/36_GOAL_TASK_COMPLETENESS_AUDIT_2026-10-22.md`; 62 unique task IDs exist, with unresolved items assigned to explicit tasks or intentional deferrals. Do not continue collecting FX-009–FX-018 from Gemini one pair at a time; FX-001–FX-008 already exposed systemic expected-schema/input defects. Use T-396 as the baseline and proceed in documentation-first order: resolve DATA-008 header ambiguity, complete DATA-006/002/007 source mapping, freeze DATA-010 canonical context and ID-001 identity rules, then define the compact QA-005 suite. No main workflow or original Sheets changes until those gates are satisfied.

## 8. Core references

- `phase-specification/01_SCOPE_AND_GOALS.md`
- `phase-specification/03_TASK_BACKLOG_AND_ACCEPTANCE.md`
- `phase-specification/08_OWNER_GOALS_AND_PHASE_MAP.md`
- `phase-specification/09_REQUIREMENTS_TRACEABILITY_AND_RELEASE_PLAN.md`
- `phase-specification/10_PHASE1_TEST_STATUS_AND_NEXT_MATRIX.md`
- `phase-specification/11_LIVE_WORKFLOW_READONLY_AUDIT_2026-10-20.md`
- `phase-specification/12_DATA_PERSISTENCE_CONTRACT_DRAFT.md`
- `phase-specification/14_CRM_FINAL_TO_CANONICAL_FIELD_MAP_DRAFT.md`
- `phase-specification/20_T396_LEGACY_CUSTOMER_CONTEXT_ADAPTER_HARNESS.md`
- `phase-specification/21_PHASE_COMPLETION_TRACEABILITY.md`
- `phase-specification/24_GEMINI_SHEETS_AUDIT_REPORT_2026-10-21.md`
- `phase-specification/26_GEMINI_EXACT_HEADER_INVENTORY_PROMPT.md`
- `ANSWER_SYSTEM_COMPLETION_ROADMAP.md`
- `TEST_INDEX.md`, `CURRENT_STATE.md`, `NEXT_ACTION.md`
