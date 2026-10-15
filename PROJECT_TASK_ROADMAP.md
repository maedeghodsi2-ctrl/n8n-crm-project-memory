# Project Task Roadmap — Base Acceptance Closure

Updated: 2026-10-15 after T-280 / paired historical Execution 2102 audit.

## Executive progress snapshot

- **Primary acceptance groups:** 18 = 13 Answer System acceptance gates + 5 Retrieval Baseline areas (A–E). The nine success principles in Answer System §1 are the cross-cutting contract, not nine additional rows to double-count.
- **Groups with scoped positive evidence:** 13/18 (72.2%): 11 of 13 Answer System gates have scoped passing evidence; Retrieval areas A and E have snapshot-/comparison-bounded passes. This is evidence coverage, not production readiness.
- **Groups still PARTIAL:** 5/18 (27.8%): Answer System gates 10 and 12, and Retrieval areas B, C, D. T-275 closes the tested combined service-field branch; T-279 closes the fixed provider-token comparison; broader applicability remains sample-bounded.
- **Executable base-phase tasks defined:** 10 (R-274 through R-283); R-274, R-275, R-279 and R-280 are PASS, with 6 tasks remaining.
- **BLOCKED / NOT_STARTED at acceptance-group level:** 0 / 0 in the source matrix. This does not mean all work is done: five acceptance groups remain partial and seven concrete tasks remain. An individual task can become BLOCKED if its read-only source or snapshot prerequisite is unavailable.
- **Progress calculation:** group-based, equally weighted evidence coverage only: 13 ÷ 18 = 72.2% of goal groups have scoped positive evidence. It is **not** a production-readiness percentage. PARTIAL groups remain in the denominator; repeated tests, assertion counts, and task count do not raise this ratio. No universal release/production pass is claimed.
- **Main dependencies:** R-274/T-274, R-275/T-275, R-279/T-279 and R-280/T-280 scoped criteria are PASS; next is R-276/T-276 caller error-vs-empty matrix; R-277/R-278 and R-281–R-283 remain open for mixed-domain coverage, genericity, semantic search breadth, filter matrix and closeout.
- **Highest-value next task:** **R-276 / T-276 — error-versus-empty matrix across in-scope lookup callers**. Reuse T-257/T-259 as regression controls and enumerate caller-by-status gaps before staging a synthetic case.

## Status vocabulary

- `NOT_STARTED`: not yet attempted.
- `IN_PROGRESS`: the exact task is being prepared/run; keep the test ID and live snapshot in the record.
- `PASS`: all DoD assertions for this named task pass on actual input/output and cleanup read-back.
- `PARTIAL`: some assertions pass but a material assertion is failed or not proved.
- `BLOCKED`: a technical prerequisite or permission is unavailable; preserve the error evidence and do not relabel it as a product/test failure.
- `DEFERRED`: intentionally waits for a future prerequisite.
- `OUT_OF_SCOPE`: explicitly excluded from the current base phase.

Task closure requires the assertion ledger, actual execution evidence, and post-cleanup graph parity; n8n execution status alone is insufficient.

## In-scope execution backlog

### R-274 — Direct inventory answer from a known record

- **Task ID:** R-274
- **Title:** Answer the recorded inventory count without converting it into a stronger availability claim.
- **Project goal:** Answer System gate 10; success principles 1, 2, 3, 7.
- **Status:** PASS (scoped, 10/10; Execution 2587; post-cleanup parity verified)
- **Existing evidence:** T-273 / Execution 2586 supplied the row but did not ask for inventory. T-274 / Execution 2587 then passed 10/10 independent assertions. Artifacts: `backups/bale_crm_2_t274_pretest_live_snapshot_2026-10-15.json`, `backups/bale_crm_2_t274_preexecution_inventory_2026-10-15.json`, `backups/bale_crm_2_t274_execution2587_precleanup_2026-10-15.json`, `backups/bale_crm_2_t274_execution2587_postcleanup_2026-10-15.json`.
- **Exact gap:** Closed for the direct source-backed Inventory=4 branch. Gate 10 remains PARTIAL for service duration/availability combinations tracked by R-275.
- **Next action:** Completed once at Execution 2587. Actual answer was «دفتر طراحی A3 موجودی ثبت‌شده 4 عدد است.» The request was covered, evidence named `SYNTH-PROD-A3.Inventory`, no price/currency claim or real-time stock guarantee was added, and partial retrieval was disclosed without leaving Inventory unresolved.
- **Definition of Done:** (1) final answer explicitly states recorded count `4`; (2) evidence points to `SYNTH-PROD-A3.Inventory`; (3) inventory request is in `covered_requests`; (4) inventory is not left unresolved when the field exists; (5) no unrelated price/currency claim; (6) no claim that four units are guaranteed operationally available beyond the supplied field; (7) if retrieval stays partial, disclose overall incompleteness without implying Inventory itself is absent/unverified; (8) answer and Guard statuses are valid; (9) no live lookup, CRM/Sheets/Qdrant write, integration, or sender executes; (10) post-cleanup nodes/connections exactly match the clean pretest baseline.
- **Dependencies:** T-273 clean baseline confirmed; no other task dependency.
- **Risk / limitation:** Static synthetic evidence tests answer-layer behavior only; not live stock accuracy or commercial availability.

### R-275 — Service duration and availability under incomplete evidence

- **Task ID:** R-275
- **Title:** Keep recorded service duration distinct from availability and missing fields.
- **Project goal:** Answer System gates 2 and 10; success principles 1–4, 7.
- **Status:** PASS (scoped, final 13/13; Execution 2590; post-cleanup verified)
- **Existing evidence:** T-107/2375 duration-present control; T-108/2377 missing-duration control; T-110/2383 and T-112/2385 missing-availability controls; T-275 Executions 2588/2589 PARTIAL exposed unresolved alias duplication; final Execution 2590 PASS 13/13 after final-stage Guard normalization. Raw and cleanup evidence are in `backups/bale_crm_2_t275_*`.
- **Exact gap:** Closed for the tested combined request: selected service duration is answered; missing Availability on that same record remains canonical unresolved; unrelated service availability does not leak. Other schema/domain combinations remain sample-bounded.
- **Next action:** Completed. Final-stage Guard canonicalization now maps `availability` to `service_availability` for service-only requests after all Guard branches and deduplicates aliases; the same fixture passed 13/13 at Execution 2590.
- **Definition of Done:** For each planned combination, assert the recorded duration exactly when present; leave missing duration unresolved; distinguish service duration, open/available status, and booking capability; never claim a booking or real-time guarantee; error never becomes a valid empty/no-match; status/disclosure/Guard and source attribution match the fixture; cleanup parity passes.
- **Dependencies:** R-274 is the immediately preceding acceptance probe for gate 10; T-266 and T-259 are existing regression controls, not tasks to repeat unchanged.
- **Risk / limitation:** Synthetic records cannot prove operational capacity or actual booking integration.

### R-276 — Error-versus-empty matrix across in-scope lookup callers

- **Task ID:** R-276
- **Title:** Expand fault-injection coverage so lookup errors cannot become no-match, fabricated results, or unavailability.
- **Project goal:** Answer System gate 5; Retrieval Baseline areas B and C; success principles 2 and 3.
- **Status:** NOT_STARTED
- **Existing evidence:** T-084, T-117/Execution 2396, T-257/Execution 2569 and T-258/T-259 (Executions 2570/2572); matrix says the six caller paths are not all individually fault-injected.
- **Exact gap:** Caller-level coverage remains incomplete even though tested product/service paths pass.
- **Next action:** Enumerate the six configured Product/Service/CRM lookup caller nodes from the live graph and the workflow's connected subworkflows; for in-scope product/service callers use synthetic/pinned success, empty, and error outcomes only where the route supports them. Do not test live CRM history or mutate external stores.
- **Definition of Done:** A caller-by-case table records actual input/status/output. For every tested error, assert no fabricated record/price, no false empty/no-match and no unsupported unavailability claim; preserve unresolved intent and review-required state where required. Valid empty stays distinct from error. Save raw node inputs/outputs and prove cleanup parity.
- **Dependencies:** Existing T-257 and T-259 outcomes are regression controls; R-280 helps describe source-coverage boundaries but does not block caller fault injection.
- **Risk / limitation:** Do not convert CRM-history or technical_specs cases into base scope; mark them DEFERRED/OUT_OF_SCOPE.

### R-277 — Mixed-domain partial/error permutations

- **Task ID:** R-277
- **Title:** Preserve every successful sub-answer while independently exposing failed or empty domains.
- **Project goal:** Answer System gates 3 and 6; success principles 1, 3, 4, 7.
- **Status:** NOT_STARTED
- **Existing evidence:** T-096/Execution 2359, T-127, T-269/Execution 2582 (workspace success + course_session error), T-271/Execution 2584 (8-part success), T-272/Execution 2585 (truncated product evidence).
- **Exact gap:** Successful and error cases pass in specific combinations, but complementary mixed-domain status permutations remain sampled.
- **Next action:** Use known synthetic ground truth; add only combinations not already established (domain A success with domain B empty, partial, or error and the complementary ordering). Reuse prior cases as controls instead of rerunning unchanged fixtures.
- **Definition of Done:** Every explicit request part is exactly covered once or explicitly unresolved; each successful field is attributed to the correct domain/record/field; failed fields remain unresolved; no cross-domain leakage or false global success/no-match; top-level status and Guard reflect the least-complete required branch; no invented values; cleanup parity passes.
- **Dependencies:** R-274/R-275 establish field-level semantics. R-276 may contribute error fixtures but is not a reason to duplicate accepted T-269/T-272 cases.
- **Risk / limitation:** Passing permutations are bounded to recorded configured domains; not all possible task combinations.

### R-278 — Additional configured-domain genericity

- **Task ID:** R-278
- **Title:** Verify field mapping, aliases, units, and relations remain driven by configuration outside product/service-specific assumptions.
- **Project goal:** Answer System gate 12; Retrieval Baseline area D; success principles 2, 4, 7.
- **Status:** NOT_STARTED
- **Existing evidence:** T-202–T-205 source/config checks; T-231–T-256 relation enforcement; T-256/Execution 2568 tested `policy_catalog`; T-264–T-271 exercised `workspace` and `course_session` in the answer layer.
- **Exact gap:** Different parts of genericity have passed separately, but end-to-end alias/source/field/unit/relation behavior across an additional configured domain/adapter is not established.
- **Next action:** Select a configured synthetic domain with an existing adapter and declared schema; use fields, units, and alias keys drawn solely from its config. Avoid product/service/automotive vocabulary in both the fixture and expected output where the selected domain does not use it.
- **Definition of Done:** Query-to-domain ownership correct; only configured fields/aliases and relation targets emitted; values/units/source IDs preserved; unsupported filters removed; no product/service-specific prompt keys or wording leaked; negative unsupported-domain control fails closed; cleanup parity passes.
- **Dependencies:** Use accepted Enforcer tests T-250–T-256 and answer-layer tests T-264–T-271 as controls; new fixture/schema selection must be verified before execution.
- **Risk / limitation:** Generic contracts do not automatically prove every adapter or external data source is connected.

### R-279 — Controlled context reduction with true token measurement

- **Task ID:** R-279
- **Title:** Demonstrate lower provider-reported input-token use without a response-quality regression.
- **Project goal:** Answer System gate 13; Retrieval Baseline area E; success principles 8 and 9.
- **Status:** PASS (scoped fixed four-part comparison; Candidate D Execution 2595; 9/9; cleanup verified)
- **Existing evidence:** T-268/Execution 2581 failed its end-to-end size criterion (writer context 9540→9794 chars; reported prompt tokens 4255→4304); Task Generator and Query Builder character-proxy reductions in Retrieval Baseline; T-2191/T-2200 context gating and T-2197/T-2212 follow-up behavior.
- **Exact gap:** Closed for the fixed four-part comparison; broader performance across future prompt shapes is not claimed.
- **Next action:** Completed. Candidate D recorded 4,382→3,830 provider prompt tokens (−12.60%), with all requested values/evidence/status and Guard quality preserved. Candidate A/B/C remain diagnostic sub-threshold attempts. Ten `backups/bale_crm_2_t279_*` artifacts preserve baseline, candidate and cleanup evidence.
- **Definition of Done:** At least 10% fewer provider-reported input tokens on a like-for-like comparison; no loss in requested-part coverage, evidence attribution, uncertainty/unresolved handling, language/style, answer status, or Guard checks; record prompt/context bytes and token usage on both sides; if token usage cannot be obtained, set BLOCKED for measurement instead of using character count as a substitute; rollback if quality fails; cleanup parity passes.
- **Dependencies:** Provider token usage must be readable; accepted fixed scenario and exact before snapshot required.
- **Risk / limitation:** Character count is not token count; upstream LLM variability can invalidate an uncontrolled one-pair comparison.

### R-280 — Full Service source/index reconciliation for a single snapshot

- **Task ID:** R-280
- **Title:** Reconcile Service source rows against indexed points and relevant key fields.
- **Project goal:** Retrieval Baseline area A; supporting Answer System gate 2.
- **Status:** PASS (scoped historical paired snapshot; Execution 2102; 11/11; artifact saved)
- **Existing evidence:** Service snapshot was reported as 50 source rows / 50 Qdrant points, `Service_ID` 2001–2050, with no mismatch across 11 key fields; Product IDs 1001–1020 have already passed their read-back.
- **Exact gap:** Closed for the paired 2026-10-10 read. Source and index each have 50 unique Service_IDs 2001–2050, zero missing/extra/duplicate IDs, point.id/payload ID parity, and zero mismatch across 550 key-field comparisons. Freshness after that historical read remains unverified.
- **Next action:** Completed using the raw source rows and Qdrant audit payloads from historical Execution 2102. The raw paired dataset and independent ledger are saved at `backups/bale_crm_2_t280_service_source_index_audit_execution2102_2026-10-15.json`. Do not run index mode or mutate source/index records.
- **Definition of Done:** Unique Service_ID sets compared; source count, point count, missing IDs, extra IDs, duplicate IDs, and mismatches for each selected key field are listed; exact equality asserted only if sets and fields agree; snapshot timestamp/boundary and read paths recorded; cleanup/no-write constraint proven.
- **Dependencies:** Read access to service source and Qdrant payloads. Reuse product ID coverage evidence; do not replay the 20 product IDs without contradictory evidence.
- **Risk / limitation:** This proves a bounded snapshot, not perpetual index freshness.

### R-281 — Broaden unfiltered semantic retrieval

- **Task ID:** R-281
- **Title:** Extend semantic ranking validation with diverse, grounded product and service requests.
- **Project goal:** Retrieval Baseline area B; supporting Answer System gate 1/2.
- **Status:** NOT_STARTED
- **Existing evidence:** Product T-2168–T-2171 (four query smoke set) and service T-2172/T-2174/T-2175 (three query smoke set) put known targets near the top but show limited specificity and narrow query breadth.
- **Exact gap:** The baseline minimum is met, but lexical/semantic variety and broad-request candidate coverage are not exhaustively tested; irrelevant lower-ranked matches persist.
- **Next action:** Add at least three new grounded queries per domain, each tied to explicit source IDs; use empty structured filters; record the full top-10 and irrelevant candidates. Do not change query expansion, embedding, topK, and score threshold together.
- **Definition of Done:** For each single-target query, target appears in top 3; for broad requests with at most 10 expected IDs, all expected IDs appear in top 10; record precision/recall against stated ground truth and all notable irrelevant hits; distinguish ranking defects from source/index defects; no data/config writes; snapshot parity/safety checks preserved.
- **Dependencies:** R-280 can confirm the service ground-truth snapshot; it does not justify repeating the existing accepted queries.
- **Risk / limitation:** Ranking results are measured on the chosen sample and should not be represented as exhaustive semantic truth.

### R-282 — Expand exact structured-filter matrix

- **Task ID:** R-282
- **Title:** Establish strict filter handling across Product and Service without silently softening constraints.
- **Project goal:** Retrieval Baseline area C and D; Answer System gate 12; success principles 2 and 4.
- **Status:** NOT_STARTED
- **Existing evidence:** Product brand/vehicle/category/numeric cases and Service vehicle/category/attribute/related_product cases; T-250–T-256 tested relation scoring, alias canonicalization, and unknown-key removal. Matrix item 4's service no-match boundary is a related open control.
- **Exact gap:** Existing individual examples do not prove the minimum structured-filter coverage over varied supported filters and no-match outcomes.
- **Next action:** Fill an explicit matrix with at least three product cases (brand, vehicle/category, numeric Price/Inventory when configured) and three service cases (vehicle, category/related product, exact attribute). Include one valid empty/no-match case from a supported exact filter.
- **Definition of Done:** Every emitted result satisfies all explicit supported filter constraints; no filter is relaxed to fetch a result; unsupported keys are removed and recorded; valid configured filters survive canonicalization; exact no-match stays empty rather than semantically broadening; expected IDs and all actual IDs are compared; no source/index writes; cleanup parity passes.
- **Dependencies:** Reuse T-250–T-256 as regression controls, not fresh proof; use source/index ground truth from R-280 where relevant.
- **Risk / limitation:** Only source-supported/configured filter fields can be asserted.

### R-283 — Evidence-based acceptance closeout

- **Task ID:** R-283
- **Title:** Reconcile all Answer System gates, Retrieval areas, task statuses and scope limits into one readiness decision.
- **Project goal:** All 9 success principles; all 13 Answer System gates; Retrieval Baseline A–E.
- **Status:** NOT_STARTED
- **Existing evidence:** `ACCEPTANCE_MATRIX_STATUS.md`, this roadmap, `TEST_INDEX.md`, `SESSION_LOG.md`, all linked execution and snapshot artifacts.
- **Exact gap:** The project has scoped passes and partial branches; there is no final evidence-based closure review resolving each open task and recording remaining limitations.
- **Next action:** Reconcile completed tasks to actual raw execution outputs/assertions and cleanup snapshots; update the acceptance matrix, task roadmap, current state and test index without inflating status based solely on execution count.
- **Definition of Done:** Every one of the 18 goal groups has a PASS/PARTIAL/BLOCKED/DEFERRED/OUT_OF_SCOPE status and linked evidence; every partial item has a concrete residual gap or explicit accepted limitation; every in-scope test has Test ID, Execution ID, assertion results, cleanup status, and baseline parity; CRM history remains deferred until real data exists; technical_specs and prohibited external actions remain out of scope; no workflow publication or real send is implied.
- **Dependencies:** All in-scope R-274–R-282 tasks resolved or explicitly BLOCKED/accepted as limits.
- **Risk / limitation:** Closeout is evidence readiness for the current base phase, not authorization to publish or send messages.

## Explicitly deferred / outside the current base phase

### ROADMAP-CRM-HISTORY — Real customer history

- **Task ID:** ROADMAP-CRM-HISTORY
- **Title:** Validate CRM-dependent answers using genuine customer history.
- **Project goal:** Answer System CRM-history/follow-up principles and CRM parts of Retrieval Baseline only when approved inputs are available.
- **Status:** DEFERRED
- **Existing evidence:** Synthetic CRM context and follow-up tests only; no acceptable proof of real purchase/service history.
- **Exact gap:** Real CRM records, permissions and an authorized validation scope are not currently part of base-phase evidence.
- **Next action:** Wait for usable real CRM history and a separate authorized test scope; do not seed synthetic history as if it were genuine.
- **Definition of Done:** Approved read-only sample of real CRM history, field/identity consistency checks, redacted evidence, task-specific follow-up tests and a separately recorded approval. No fabricated commercial validation.
- **Dependencies:** Real CRM data access and explicit scope authorization.
- **Risk / limitation:** Intentionally not a base-phase completion blocker until the prerequisite is provided.

### ROADMAP-TECH-SPECS — technical_specs domain

- **Task ID:** ROADMAP-TECH-SPECS
- **Title:** Technical specifications domain expansion.
- **Project goal:** Future domain expansion; not a current base-phase acceptance goal.
- **Status:** OUT_OF_SCOPE
- **Existing evidence:** The source design explicitly places technical_specs in future scope.
- **Exact gap:** None for the current release baseline; this is an intentional scope boundary.
- **Next action:** Do not build or test in the current phase.
- **Definition of Done:** Only reopen under a separately approved future-phase scope and acceptance matrix.
- **Dependencies:** Explicit future-phase authorization and configured data source/adapter.
- **Risk / limitation:** Must not be counted as a failed current-phase criterion.

### ROADMAP-PROD-ACTIONS — Publication, delivery and unapproved writes

- **Task ID:** ROADMAP-PROD-ACTIONS
- **Title:** Production publication, real Bale delivery, booking/payment/scheduling, or unapproved external writes.
- **Project goal:** Success principle 9 is to remain reversible and inactive until separate authorization.
- **Status:** OUT_OF_SCOPE
- **Existing evidence:** Clean draft snapshots verify inactive/unpublished, zero triggers, disabled TEMP nodes and disconnected Response Guard.
- **Exact gap:** These actions intentionally have no authorization in the current base phase.
- **Next action:** Keep the workflow inactive; do not execute these operations as part of acceptance testing.
- **Definition of Done:** No in-phase execution. Any later proposal requires a separate explicit authorization and safety review; it is not implied by passing this roadmap.
- **Dependencies:** Separate authorization and a new deployment/delivery plan.
- **Risk / limitation:** Any accidental activation, real sender run, booking/payment side effect or unapproved Sheets/CRM/Qdrant write is a stop condition, not a backlog completion.

## Goal-to-task crosswalk

| Existing goal | Current evidence status | Remaining work |
|---|---|---|
| Answer System gate 1 — simple product | PASS (scoped) | Regression only if a related shared path changes |
| Gate 2 — simple service | PASS (scoped) | R-275; Retrieval A reconciliation by R-280 |
| Gate 3 — mixed-domain coverage | PASS with sampled limitations | R-277 |
| Gate 4 — exact empty/no-match | PASS (scoped) | R-282 includes an exact-filter no-match control; don't replay T-116/T-257 unchanged without cause |
| Gate 5 — error vs empty | PASS on tested paths; caller coverage partial | R-276 |
| Gate 6 — retain valid facts under mixed statuses | PASS with sampled limitations | R-277 |
| Gate 7 — clear follow-up | PASS (narrow) | Keep prior exact examples as controls |
| Gate 8 — ambiguous follow-up | PASS (narrow) | Keep prior exact examples as controls; expand only if higher-risk gaps close |
| Gate 9 — greeting without retrieval | PASS (scoped) | Regression control if routing changes; real messaging remains out of scope |
| Gate 10 — currency, inventory, duration/availability/capability | PARTIAL; T-273 currency subcase passes | R-274, R-275 |
| Gate 11 — multipart coverage | PASS on 2/4/6/8 part and truncated examples | No redundant replay without a changed variable |
| Gate 12 — varied structures, generic configuration | PARTIAL | R-278, R-282 |
| Gate 13 — context reduction with preserved quality | PASS (scoped fixed comparison; generalization sample-bounded) | R-279 Candidate D met the ≥10% provider-token threshold with quality preserved. |
| Retrieval A — source/index coverage | PASS at a bounded historical snapshot; later freshness unverified | T-280 Execution 2102: paired Sheet/Qdrant raw values, 50 unique IDs 2001–2050, 550 field checks, zero mismatches. Artifact `backups/bale_crm_2_t280_service_source_index_audit_execution2102_2026-10-15.json`. |
| Retrieval B — semantic ranking | PASS on smoke set; specificity/breadth partial | R-281 |
| Retrieval C — exact filters | Tested cases pass; broader matrix partial | R-276, R-282 |
| Retrieval D — config-driven relations/genericity | Representative examples pass; universal claim partial | R-278, R-282 |
| Retrieval E — context/token efficiency | PASS (scoped fixed provider-token comparison; broader prompt coverage still sample-bounded) | R-279 Candidate D / Execution 2595. |

## Live checkpoint handoff

At current handoff, the clean live baseline is workflow `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `f0bffdbd-68f9-46cc-a1e5-9d63d2ac1a27`, inactive/unpublished, 72 nodes / 91 edges, both TEMP nodes disabled, Response Guard disconnected. T-274 / Execution 2587 PASS 10/10; cleanup matches the exact T-274 pretest graph and the T-273 clean graph. Raw evidence is stored in the four `backups/bale_crm_2_t274_*` snapshots.

**Next operation:** R-276/T-276. Audit the live main workflow's in-scope Product/Service lookup callers against T-257/T-259 success/empty/error evidence. Stage only remaining synthetic/pinned cases after a caller-by-status matrix; no external writes, sender, publish, or indexing/upsert. Current main workflow version `600eb1c8-c4db-4d9b-903e-a69a08ca1226` remains inactive/unpublished, 72 nodes / 91 edges, TEMP disabled, Response Guard disconnected. T-275 Guard normalization and T-279 Writer-context projection are the only intentional retained code changes.
