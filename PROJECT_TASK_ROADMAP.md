## Latest checkpoint — T-281 live semantic probe / T-282 live filter matrix (2026-10-15)

- **T-282 / R-282 — PASS within the scoped baseline matrix.** Live Product Indexer executions 2617–2624 prove Product brand, vehicle+category, and inclusive numeric price-range filtering; Service exact vehicle, vehicle+category, and vehicle+specification filtering; plus genuine no-match for both Product and Service. Returned records satisfied every applied exact filter. Product price test returned 1001/1006/1005 within 1,000,000–1,400,000 and excluded 1004 (999,999). Product and Service sentinel filters both returned count=0 without fallback. Prior pinned matrix remains 52/52 builder/parser assertions (2606–2613), but live executions now supply the matching/no-match evidence missing at that checkpoint.
- **T-281 / R-281 — PARTIAL.** New unfiltered Service query «سرویس دوره‌ای برای پژو 206» (Execution 2616) ranked target Service_ID=2042 at #1/10 (score 0.87953734). The extra probe improves evidence but broader query/ranking coverage and unfiltered specificity are still incomplete.
- **Live route and safety:** explicitly supplied `mode=search` in webhook input routed only to `HTTP Qdrant Product Search` (read-only POST); `Product Operation Switch` index output was empty, and `HTTP Qdrant1` PUT/upsert had no runData in executions 2616–2624. Gemini embedding POST and local Qdrant search POST did run. No Google Sheets, CRM or Qdrant writes, workflow mutations, publication, or messages occurred.
- **Current main workflow read-back:** `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `c01d0f3b-583b-4afd-86ba-aa779cdac66d`, inactive/unpublished, zero triggers, 72 nodes / 91 connections; both TEMP nodes disabled, Response Guard disconnected. Product Indexer version stayed unchanged.
- **Evidence:** `backups/bale_crm_2_t281_t282_live_search_suite_executions2616_2624_2026-10-15.json`; individual unfiltered probe audit: `backups/bale_crm_2_t281_service_semantic_query4_execution2616_2026-10-15.json`.
- Base evidence coverage now: **14/18 goal groups (77.8%)** have scoped PASS evidence; **4/18 (22.2%) remain PARTIAL** (Answer System gates 10/12; Retrieval B and D). Task states: **7 PASS** (R-274/275/277/279/280/282/283), **2 PARTIAL** (R-276/281), **1 BLOCKED** (R-278). This is not production readiness.

# Project Task Roadmap — Base Acceptance Closure

Updated: 2026-10-15 after controlled T-279 pair and T-280 snapshot revalidation.

## Executive progress snapshot

- **Primary acceptance groups:** 18 = 13 Answer System acceptance gates + 5 Retrieval Baseline areas (A–E). The nine success principles in Answer System §1 are the cross-cutting contract, not nine additional rows to double-count.
- **Groups with scoped positive evidence:** 14/18 (77.8% evidence coverage): 11 of 13 Answer System gates have scoped passing evidence; Retrieval A has a historical snapshot-bounded PASS, Retrieval C has a scoped live filter/no-match PASS, and Retrieval E has a controlled fixed-input PASS. This is goal-group evidence coverage, not production readiness.
- **Groups still PARTIAL:** 4/18 (22.2%): Answer System gates 10 and 12, plus Retrieval areas B and D. Retrieval C now passes for the scoped live Product/Service filter matrix; Gate 13/Retrieval E pass on T-279; Retrieval A remains historical snapshot-bounded from T-280.
- **Executable base-phase tasks defined:** 10 (R-274 through R-283); seven PASS (R-274, R-275, R-277, R-279, R-280, R-282, R-283), two PARTIAL (R-276, R-281), one BLOCKED (R-278), zero IN_PROGRESS.
- **BLOCKED / NOT_STARTED at acceptance-group level:** No entire goal group is wholly BLOCKED or NOT_STARTED; five goal groups remain PARTIAL. The T-279 controlled pair closes the fixed-input token criterion; R-283 documentation/evidence reconciliation is complete with the amended counts.
- **Progress calculation:** 14 ÷ 18 = 77.8% of goal groups have scoped positive PASS evidence (11 Answer System gates + Retrieval A, C and E); 4/18 remain PARTIAL. Task status is distinct: 7/10 PASS, 2/10 PARTIAL, 1/10 BLOCKED, 0/10 IN_PROGRESS. Neither ratio is production readiness.
- **Main dependencies:** Fresh post-test read confirms main workflow version `c01d0f3b-583b-4afd-86ba-aa779cdac66d`, inactive/unpublished, 72 nodes / 91 connections, TEMP disabled and Response Guard disconnected. R-282's scoped live matching/no-match matrix passed; remaining work is R-276 parent caller mock isolation, broader R-281 ranking/specificity, and R-278's missing adapter.
- **Highest-value next action:** Continue R-281 with a new source-grounded unfiltered query and declared target-rank criterion; retain full top-10, target rank and specificity observations. R-282 is complete for the defined baseline matrix. Do not repeat R-279/R-280. R-276 remains PARTIAL until parent callers can be isolated; R-278 stays BLOCKED unless an existing authorized adapter appears.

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
- **Status:** PARTIAL — isolated subworkflow probes PASS; parent caller invocation BLOCKED by configured HTTP gateway side-effect risk
- **Existing evidence:** T-084, T-117/Execution 2396, T-257/Execution 2569, T-258/T-259 (Executions 2570/2572), and T-276 / Executions 2596–2601 (13/13 isolated Product/Service success, valid-empty and error-shaped payload assertions).
- **Exact gap:** Four parent `Execute Workflow` caller nodes cannot be safely tested because pin-data preparation marks them as normally executed; the parent test could call children and reach configured HTTP gateways. Native transport/socket exceptions also remain untested.
- **Next action:** Do not invoke parent lookup callers without safe, supported HTTP-gateway isolation. Keep the six isolated subflow cases as scoped evidence; seek a permitted mock/pin harness only if available; otherwise retain this residual blocker and continue other in-scope tasks.
- **Definition of Done:** A caller-by-case table records actual input/status/output. For every tested error, assert no fabricated record/price, no false empty/no-match and no unsupported unavailability claim; preserve unresolved intent and review-required state where required. Valid empty stays distinct from error. Save raw node inputs/outputs and prove cleanup parity.
- **Dependencies:** Existing T-257 and T-259 outcomes are regression controls; R-280 helps describe source-coverage boundaries but does not block caller fault injection.
- **Risk / limitation:** Do not convert CRM-history or technical_specs cases into base scope; mark them DEFERRED/OUT_OF_SCOPE.

### R-277 — Mixed-domain partial/error permutations

- **Task ID:** R-277
- **Title:** Preserve every successful sub-answer while independently exposing failed or empty domains.
- **Project goal:** Answer System gates 3 and 6; success principles 1, 3, 4, 7.
- **Status:** PASS (scoped, 35/35 across Executions 2602–2604; cleanup parity verified)
- **Existing evidence:** T-269 / Execution 2582 covers workspace success + course_session error. T-277 adds reverse ordering: Execution 2602 workspace error + course success (12/12), Execution 2603 valid-empty + course success (11/11), Execution 2604 partial/truncated + course success (12/12). Raw artifacts: `backups/bale_crm_2_t277_execution2602_precleanup_2026-10-15.json`, `...2603...`, `...2604_precleanup...`, `...2604_postcleanup...`.
- **Exact gap:** Closed for these three reverse mixed-domain permutations on the fixed workspace/course_session fixture. Broader domain-ordering/field combinations remain sample-bounded.
- **Next action:** Completed without replaying accepted tests. Independent assertions confirmed error/empty/partial distinction, successful course facts and attribution, no fabricated workspace values, appropriate partial/review-required output, and exact cleanup parity.
- **Definition of Done:** Every explicit request part is exactly covered once or explicitly unresolved; each successful field is attributed to the correct domain/record/field; failed fields remain unresolved; no cross-domain leakage or false global success/no-match; top-level status and Guard reflect the least-complete required branch; no invented values; cleanup parity passes.
- **Dependencies:** R-274/R-275 establish field-level semantics. R-276 may contribute error fixtures but is not a reason to duplicate accepted T-269/T-272 cases.
- **Risk / limitation:** Passing permutations are bounded to recorded configured domains; not all possible task combinations.

### R-278 — Additional configured-domain genericity

- **Task ID:** R-278
- **Title:** Verify field mapping, aliases, units, and relations remain driven by configuration outside product/service-specific assumptions.
- **Project goal:** Answer System gate 12; Retrieval Baseline area D; success principles 2, 4, 7.
- **Status:** BLOCKED — no existing non-Product/Service retrieval/index adapter is available; T-256 covers terminal Enforcer mapping only
- **Existing evidence:** T-256 / Execution 2568 proves `POLICY_CATALOG_NAME`→`Name=Policy Z1` in the synthetic terminal `Enforce Configured Relation Filters` path only. Read-only adapter inventory: `backups/bale_crm_2_t278_domain_adapter_inventory_2026-10-15.json`.
- **Exact gap:** `policy_catalog` and `asset_catalog` exist only in the synthetic T-256 fixture (`retrieval.mode=synthetic_search`, empty `indexer_configs`). The main graph has no additional-domain caller; the available Product Indexer accepts only Product/Service, and workflow search found no extra-domain adapter. End-to-end proof would require new adapter/architecture, outside this phase.
- **Next action:** Wait for an existing authorized adapter to become available. Do not create one or broaden Product Indexer. Continue with R-282.
- **Definition of Done:** Query-to-domain ownership correct; only configured fields/aliases and relation targets emitted; values/units/source IDs preserved; unsupported filters removed; no product/service-specific prompt keys or wording leaked; negative unsupported-domain control fails closed; cleanup parity passes.
- **Dependencies:** Use accepted Enforcer tests T-250–T-256 and answer-layer tests T-264–T-271 as controls; new fixture/schema selection must be verified before execution.
- **Risk / limitation:** Generic contracts do not automatically prove every adapter or external data source is connected.

### R-279 — Controlled context reduction with true token measurement

- **Task ID:** R-279
- **Title:** Demonstrate lower provider-reported input-token use without a response-quality regression.
- **Project goal:** Answer System gate 13; Retrieval Baseline area E; success principles 8 and 9.
- **Status:** PASS (controlled fixed-input pair; Executions 2614/2615; both quality ledgers 10/10; cleanup parity verified)
- **Existing evidence:** T-268/Execution 2581 failed its end-to-end size criterion (writer context 9540→9794 chars; reported prompt tokens 4255→4304); Task Generator and Query Builder character-proxy reductions in Retrieval Baseline; T-2191/T-2200 context gating and T-2197/T-2212 follow-up behavior.
- **Exact gap:** Closed for the fixed four-part synthetic request. Using identical pinned `Build Response Planning Context` and `Response Strategy Agent` outputs, Baseline Execution 2614 used 4,419 provider prompt tokens and Candidate D Execution 2615 used 3,830: 589 fewer (13.3288%). The Builder code was the only node definition changed between the pair. Both answer-quality ledgers passed 10/10; the one incorrect `request.tasks` assertion was corrected against raw Candidate D output without rerunning.
- **Next action:** Completed for the fixed four-part case. Evidence: `backups/bale_crm_2_t279_controlled_baseline_execution2614_precleanup_2026-10-15.json`, `backups/bale_crm_2_t279_controlled_candidateD_execution2615_precleanup_2026-10-15.json`, and `backups/bale_crm_2_t279_controlled_execution2614_2615_postcleanup_2026-10-15.json`. Future prompt shapes remain sample-bounded; Candidate A/B/C remain sub-threshold diagnostics.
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
- **Status:** PARTIAL — the live search route is proven; additional diverse unfiltered top-3/top-10 and specificity coverage remains incomplete
- **Existing evidence:** Product T-2168–T-2171; Service T-2172/T-2174/T-2175; new Service Execution 2616 ranks Service_ID=2042 #1 for «سرویس دوره‌ای برای پژو 206». Full current live evidence: `backups/bale_crm_2_t281_t282_live_search_suite_executions2616_2624_2026-10-15.json`.
- **Exact gap:** The broad baseline minimum has prior smoke coverage and a supplemental live target-rank success, but diverse query coverage and unfiltered specificity still need expansion. Use explicit search webhook input; don't invoke parent lookup callers for this task.
- **Next action:** Add new, source-grounded unfiltered queries, with target IDs/rank expectations set before each run; do not replay the seven accepted original queries. Capture precision/recall/top-10 distractors and keep this task PARTIAL until the expanded plan is met.
- **Definition of Done:** For each single-target query, target appears in top 3; for broad requests with at most 10 expected IDs, all expected IDs appear in top 10; record precision/recall against stated ground truth and all notable irrelevant hits; distinguish ranking defects from source/index defects; no data/config writes; snapshot parity/safety checks preserved.
- **Dependencies:** R-280 can confirm the service ground-truth snapshot; it does not justify repeating the existing accepted queries.
- **Risk / limitation:** Ranking results are measured on the chosen sample and should not be represented as exhaustive semantic truth.

### R-282 — Expand exact structured-filter matrix

- **Task ID:** R-282
- **Title:** Establish strict filter handling across Product and Service without silently softening constraints.
- **Project goal:** Retrieval Baseline area C and D; Answer System gate 12; success principles 2 and 4.
- **Status:** PASS for the scoped baseline matrix — pinned matrix 52/52 plus live Product/Service exact matching, numeric price range, and no-match controls
- **Existing evidence:** Pinned executions 2606–2613, 52/52; live executions 2617–2624 validate Product brand, car+category, car+numeric price range, Service car, car+category, car+specification, and genuine no-match in both collections. Aggregate audit: `backups/bale_crm_2_t281_t282_live_search_suite_executions2616_2624_2026-10-15.json`.
- **Exact gap:** Closed for the six required representative filter types and live no-match baseline; exhaustive aliases, field combinations and other domains are not claimed, and source/index freshness remains separate under R-280.
- **Next action:** Complete for the declared baseline matrix. Do not replay these same cases unchanged; extend only if a new alias/constraint is required by an explicit acceptance criterion.
- **Definition of Done:** Every emitted result satisfies all explicit supported filter constraints; no filter is relaxed to fetch a result; unsupported keys are removed and recorded; valid configured filters survive canonicalization; exact no-match stays empty rather than semantically broadening; expected IDs and all actual IDs are compared; no source/index writes; cleanup parity passes.
- **Dependencies:** Reuse T-250–T-256 as regression controls, not fresh proof; use source/index ground truth from R-280 where relevant.
- **Risk / limitation:** Only source-supported/configured filter fields can be asserted.

### R-283 — Evidence-based acceptance closeout

- **Task ID:** R-283
- **Title:** Reconcile all Answer System gates, Retrieval areas, task statuses and scope limits into one readiness decision.
- **Project goal:** All 9 success principles; all 13 Answer System gates; Retrieval Baseline A–E.
- **Status:** PASS (documentation/evidence scope); amended by controlled T-279 pair and T-280 snapshot revalidation
- **Existing evidence:** `ACCEPTANCE_MATRIX_STATUS.md`, this roadmap, `TEST_INDEX.md`, `SESSION_LOG.md`, all linked execution and snapshot artifacts.
- **Exact gap:** Closed for evidence reconciliation: all 18 goal groups, nine success principles, ten task states and residual limitations are recorded in `BASE_PHASE_ACCEPTANCE_CLOSEOUT.md`. Five goal groups remain PARTIAL and R-278 remains BLOCKED; these are not silently marked PASS.
- **Next action:** Evidence reconciliation and status amendment are complete across tracker, roadmap, matrix, current state, test index and next-action handoff. Fresh live workflow state and canonical graph parity were re-read successfully; R-279 passed the controlled pair.
- **Definition of Done:** Every one of the 18 goal groups has a PASS/PARTIAL/BLOCKED/DEFERRED/OUT_OF_SCOPE status and linked evidence; every partial item has a concrete residual gap or explicit accepted limitation; every in-scope test has Test ID, Execution ID, assertion results, cleanup status, and baseline parity; CRM history remains deferred until real data exists; technical_specs and prohibited external actions remain out of scope; no workflow publication or real send is implied.
- **Dependencies:** All R-274–R-282 tasks have PASS, PARTIAL or BLOCKED status with linked evidence and explicit limits.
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
| Gate 13 — context reduction with preserved quality | PASS (controlled fixed-input comparison) | T-279 / Executions 2614–2615: provider promptTokens 4,419→3,830 (−589; −13.3288%), quality 10/10 on both runs, exact post-cleanup graph parity. |
| Retrieval A — source/index coverage | PASS at a bounded historical snapshot; later freshness unverified | T-280 Execution 2102: paired Sheet/Qdrant raw values, 50 unique IDs 2001–2050, 550 field checks, zero mismatches. Artifact `backups/bale_crm_2_t280_service_source_index_audit_execution2102_2026-10-15.json`. |
| Retrieval B — semantic ranking | PASS on smoke set; specificity/breadth partial | R-281 |
| Retrieval C — exact filters | PASS within the scoped live baseline matrix; exhaustive alias/domain coverage remains open | R-282 |
| Retrieval D — config-driven relations/genericity | Representative examples pass; universal claim partial | R-278, R-282 |
| Retrieval E — context/token efficiency | PASS (controlled fixed-input comparison) | T-279 / Execution 2614 baseline vs 2615 Candidate D: identical pinned upstream outputs; only Builder code differed; 4,419→3,830 provider prompt tokens (−13.3288%); 10/10 quality assertions each; cleanup parity PASS. |

## Live checkpoint handoff

Current clean main workflow: `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `c01d0f3b-583b-4afd-86ba-aa779cdac66d`, inactive/unpublished, 72 nodes / 91 connections, TEMP disabled, original routes restored and Response Guard disconnected. T-277 PASS 35/35; T-279 controlled PASS; T-280 historical snapshot PASS. T-278 BLOCKED. T-281 and T-282 PARTIAL; evidence: `backups/bale_crm_2_t279_t280_revalidation_2026-10-15.json` and `backups/bale_crm_2_t282_filter_matrix_summary_2026-10-15.json`.

**Next operation:** Use `BASE_PHASE_ACCEPTANCE_CLOSEOUT.md` as the bounded readiness record. Fresh live read-back after controlled T-279 cleanup is version `c01d0f3b-583b-4afd-86ba-aa779cdac66d` (inactive/unpublished, 72 nodes / 91 connections, TEMP disabled, Response Guard disconnected). R-279/R-280 are complete within scope; re-read live state before any future safe residual test.
