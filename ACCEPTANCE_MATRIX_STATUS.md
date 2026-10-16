## Latest checkpoint — T-297–T-303 active Product Indexer verification (2026-10-16)

- **T-297 / Execution 2642 — PASS (active version, Product):** explicit `mode=search`, exact `Car="پژو 206"`, price 1,000,000–1,400,000; IDs 1001/1006/1005 returned within bounds; Qdrant upsert absent. A tool timeout was reconciled by searching and inspecting Execution 2642, without retry.
- **T-298 / Execution 2643 — PASS (expected rejection):** active version rejected whitespace-only query before HTTP.
- **T-299 / Execution 2644 — PASS (expected rejection):** active version rejected unsupported `policy_catalog` domain before HTTP.
- **T-300 / Execution 2645 — PASS (active version, Service):** exact car filter returned 10 services; Service_ID=2048 ranked #1; all returned cars matched Peugeot 206; Qdrant upsert absent.
- **T-301 / Execution 2646 — PASS:** active Product_ID exact filter returned Product_ID=1015 only; no upsert.
- **T-302 / Execution 2647 — PASS:** active Service_ID exact filter returned Service_ID=2048 only; no upsert.
- **T-303 / Execution 2648 — PASS (expected rejection):** active Loader rejected an invalid numeric filter before HTTP.
- **Release boundary:** Product Indexer draft `bd050675-c316-4084-aebf-480bf446ae15` and active `38f32a65-5c5e-456c-b565-893d197fc7e6` differ in four shared-node parameter sets, two draft-only validators, and connections. Draft changes `HTTP Qdrant1` PUT URL/body, so publishing it solely for a regex fix is not safe. The active loader defaults to `index` if mode/operation is missing; that route was not tested.
- Main `bale_crm 2` remains unchanged/inactive at `c01d0f3b-583b-4afd-86ba-aa779cdac66d`. No index/upsert, data writes, activation/publication or messages.

## Latest checkpoint — T-294–T-296 numeric normalization regression and draft safety (2026-10-16)

- **T-294 / Execution 2638 — PASS (numeric normalization scope):** Persian digits plus Persian thousands separators normalized to numeric price bounds `gte=1000000`, `lte=1400000`; search returned Product IDs 1001/1006/1005 with prices within bounds. Query relevance was not the assertion.
- **T-295 / Execution 2639 — diagnostic FAIL retained; Execution 2640 — corrective PASS:** Latin numbers grouped with spaces were initially rejected before HTTP nodes. One regex-only change in `Default Data Loader1` fixed the same input; the loader emitted the same numeric range, search returned three in-range records, and `HTTP Qdrant1` was absent from runData.
- **T-296 / Execution 2641 — PASS (numeric normalization scope):** Comma-grouped Latin numbers also normalized to the same bounds; three in-range records returned; Qdrant upsert did not run.
- Product Indexer draft now is `bd050675-c316-4084-aebf-480bf446ae15`; active version remains `38f32a65-5c5e-456c-b565-893d197fc7e6`. **The fix is draft-only.** A read-only comparison found 6 changed node entries and a different connection graph between draft and active versions; do not publish the whole draft to apply this single fix.
- Main `bale_crm 2` is still inactive/unpublished at `c01d0f3b-583b-4afd-86ba-aa779cdac66d`, 72 nodes, TEMP test nodes disabled. No main workflow changes, source writes, CRM writes, Qdrant point writes, or messages.
- Evidence: prepatch snapshot `backups/product_indexer_t295_numeric_whitespace_prepatch_2026-10-16.json`; test artifacts for T-292 through T-296 are under `backups/*t292*...` through `backups/*t296*...`.

## Latest checkpoint — T-290/T-291 malformed search-filter checks PASS (2026-10-16)

- **T-290 / Execution 2634 — PASS (5/5):** Service Search Webhook and request validator succeeded; the loader then rejected object-valued `filters.car` with `Filter 'car' must be a single exact value.` Only the trigger, validator and loader executed.
- **T-291 / Execution 2635 — PASS (5/5):** Product Search Webhook and request validator succeeded; the loader rejected invalid `filters.price.min="قیمت نامعتبر"` with `Numeric filter 'price.min' has an invalid value.` Only the trigger, validator and loader executed; the invalid value was not dropped into an unfiltered search.
- For both tests, HTTP Gemini, Merge, Product Operation Switch, Qdrant Search and HTTP Qdrant1 were absent from runData. Explicit `mode=search`; all HTTP nodes were supplied synthetic pins in `test_workflow`, and no HTTP node executed.
- **Post-test read-back:** Product Indexer versions unchanged (`03fdb420-b7e7-425f-a3ea-3256cfdb0a4c` draft, `38f32a65-5c5e-456c-b565-893d197fc7e6` active). Main `bale_crm 2` remains inactive/unpublished at `c01d0f3b-583b-4afd-86ba-aa779cdac66d`; 72 nodes, TEMP nodes disabled, Guard disconnected.
- Evidence: `backups/bale_crm_2_t290_service_rejects_object_car_filter_execution2634_2026-10-16.json` and `backups/bale_crm_2_t291_product_rejects_invalid_numeric_price_filter_execution2635_2026-10-16.json`. These validate only the two malformed-filter cases, not every possible filter/alias.

## Latest checkpoint — T-288/T-289 Service Search Webhook fail-closed tests PASS (2026-10-16)

- **T-288 / Execution 2632 — PASS (5/5):** A blank query was rejected by `Validate Service Search Request` with `Service search query is required.` Only the trigger and validator appeared in runData; loader, Gemini, Qdrant search and Qdrant1 were not executed.
- **T-289 / Execution 2633 — PASS (5/5):** The Service Search Webhook rejected `domain=product` with `Service Search Webhook accepts service domain only.` Again, only the trigger and validator executed; all downstream nodes and HTTP nodes were absent from runData.
- Both were isolated `test_workflow` runs with synthetic pinned HTTP outputs; their n8n execution status was `error` by design. No network request, source/CRM/Qdrant read or write, workflow definition change, or message occurred.
- **Post-test read-back:** Product Indexer draft/active versions stayed `03fdb420-b7e7-425f-a3ea-3256cfdb0a4c` / `38f32a65-5c5e-456c-b565-893d197fc7e6`. Main `bale_crm 2` remained `c01d0f3b-583b-4afd-86ba-aa779cdac66d`, inactive/unpublished, 72 nodes, TEMP nodes disabled, Response Guard disconnected.
- Evidence: `backups/bale_crm_2_t288_service_search_rejects_blank_query_execution2632_2026-10-16.json` and `backups/bale_crm_2_t289_service_search_rejects_product_domain_execution2633_2026-10-16.json`. These validate two malformed/mismatched request guards only; they do not close R-276 or R-278.

## Latest checkpoint — T-287 exact vehicle filter exclusion PASS (2026-10-16)

- **Hypothesis:** Repeat the T-284 diagnostic query with exact `filters.car="پژو 206"` to verify that same-name Service records for other vehicles are excluded, rather than merely re-proving target rank.
- **T-287 / Execution 2631 — PASS, 6/6 acceptance assertions.** Target Service_ID=2048 stayed #1/10 (score 0.8438859). All ten returned records had `Car="پژو 206"`; wrong-vehicle Service_IDs 2049 (Peugeot 207) and 2050 (Samand), present in unfiltered T-284 / Execution 2628, were absent.
- The loader emitted `operation=search`, `domain=service`, `collection=services`; actual Qdrant filter was `metadata.Car = "پژو 206"`. HTTP Qdrant Product Search and parser succeeded. **HTTP Qdrant1 PUT/upsert did not execute** (absent from runData). No source Sheet, CRM, or Qdrant point writes; no messages.
- **Live post-test read-back:** main `bale_crm 2` / `5JoiNHqrA5YFLnYS` stayed at `c01d0f3b-583b-4afd-86ba-aa779cdac66d`, inactive/unpublished, 72 nodes, zero triggers, both TEMP nodes disabled, Response Guard disconnected. Product Indexer draft/active version IDs unchanged.
- Evidence: `backups/bale_crm_2_t287_exact_vehicle_filter_diagnostic_206_execution2631_2026-10-16.json`. This establishes only this exact-filter exclusion scenario; it does not claim exhaustive filter coverage or universal semantic precision. R-276 remains PARTIAL; R-278 remains BLOCKED.

## Latest checkpoint — T-285/T-286 supplemental live Product semantic retrieval PASS (2026-10-16)

- **T-285 / Execution 2629 — PASS:** Query «برای سرویس تعویض روغن پژو 405، فیلتر روغن مناسبش رو هم تهیه می‌کنم؛ کدوم فیلتر روغن به این خودرو می‌خوره؟»; target Product_ID=1015 (فیلتر روغن 405) was selected from the existing execution 2627 product records before the test. Target ranked **#1/10**, score **0.8637432**; declared top-3 criterion passed.
- **T-286 / Execution 2630 — PASS:** Query «با پژو 206 زیاد توی جاده خاکی میرم؛ چه فیلتری جلوی ورود گردوغبار به موتور رو می‌گیره؟»; target Product_ID=1002 (فیلتر هوا 206) was selected from existing execution 2627 product records before the test. Target ranked **#1/10**, score **0.7628857**; declared top-3 criterion passed.
- **Both tests:** explicit mode=search, domain=product, no filters, all 10 IDs/scores captured. Gemini embedding POST and Qdrant search POST ran; HTTP Qdrant1 PUT/upsert did not run (node absent from actual run data). No source Sheet, CRM or Qdrant records were written; no messages sent.
- **Live safety read-back:** main workflow bale_crm 2 / 5JoiNHqrA5YFLnYS remains version c01d0f3b-583b-4afd-86ba-aa779cdac66d, inactive/unpublished, 72 nodes / 91 connections, zero triggers, TEMP nodes disabled and Response Guard disconnected. Product Indexer definition and draft/active version IDs unchanged. No cleanup was needed because no graph/test-pin edits were made.
- **Evidence:** `backups/bale_crm_2_t285_product_oil_filter_405_execution2629_2026-10-16.json` and `backups/bale_crm_2_t286_product_air_filter_206_execution2630_2026-10-16.json`. This broadens R-281/T-281's PASS sample without claiming universal unfiltered precision; related product distractors still appear lower in top-10.


## Previous checkpoint — T-284 supplemental live semantic retrieval PASS (2026-10-16)

- **New query / predeclared target:** «چراغ چک پژو 206 روشن شده؛ برای پیدا کردن علت خطای خودرو چه خدمتی لازم است؟» Expected Service_ID=2048 (دیاگ خودرو / پژو 206); acceptance criterion set before execution: target within top 3.
- **PASS — Execution 2628:** target ranked **#1/10**, Qdrant score **0.8438859**, result count 10. The next two results were the same diagnostic service for Peugeot 207 (2049, #2, 0.8082228) and Samand (2050, #3, 0.7635028); related/unrelated services remain lower in the unfiltered top-10. This strengthens the declared Retrieval B sample but does not establish universal precision.
- **Route and side effects:** explicit mode=search; loader emitted operation=search, domain=service, collection=services; Gemini embedding POST and Qdrant search POST ran. HTTP Qdrant1 PUT/upsert is absent from execution run data. No Sheet, CRM, Qdrant-record writes or messages.
- **No cleanup changes needed:** main bale_crm 2 / 5JoiNHqrA5YFLnYS remains version c01d0f3b-583b-4afd-86ba-aa779cdac66d, inactive/unpublished, 72 nodes / 91 connections, zero triggers, both TEMP nodes disabled and Response Guard disconnected. Product Indexer versions/states and definition remained unchanged.
- **Evidence:** backups/bale_crm_2_t284_service_semantic_check_engine_execution2628_2026-10-16.json. R-281 remains **PASS for its defined sample, with known specificity limits**; R-276 remains PARTIAL and R-278 BLOCKED.


## Previous checkpoint — T-276 parent caller isolation audit (2026-10-16)

- **R-276 / T-276 remains PARTIAL; no supported safe parent-caller mock route was found.** The fresh main-workflow pin preparation places all four in-scope Product/Service `Execute Workflow` nodes under `nodesSkipped`, meaning they execute normally rather than being pinned. The declared `test_workflow` interface has no per-node override; the Execute Sub-workflow node schema has no mock-output parameter.
- **Why not execute:** Product Lookup and Service Lookup both contain live HTTP POST gateways (retry enabled). Running parent callers could invoke those child requests; CRM callers are separately out of scope and their child reads Google Sheets.
- **Existing harness is not a caller harness:** `TEMP T-086 Answer System Integration (synthetic)` has 23 nodes and zero Execute Workflow, HTTP Request, Google Sheets, Qdrant or sender nodes. Searches for caller/mock/T-276 found no matching existing harness.
- **Read-only safety:** main `bale_crm 2` / `5JoiNHqrA5YFLnYS` remains `c01d0f3b-583b-4afd-86ba-aa779cdac66d`, inactive/unpublished, zero triggers, 72 nodes / 91 edges, both TEMP nodes disabled and Response Guard disconnected. No workflow execution or mutation occurred during this capability audit; no newer runs appeared after the preceding T-281/T-282 suite.
- **Evidence:** `backups/bale_crm_2_t276_parent_caller_mock_capability_audit_2026-10-16.json`. Earlier isolated Product/Service subworkflow probes (Executions 2596–2601, 13/13) remain parser-contract evidence, but do not prove parent-caller exception recovery.
- **Project status is unchanged:** 15/18 goal groups (83.3%) have scoped positive evidence; 3/18 remain PARTIAL (Answer System gates 10/12 and Retrieval D). Tasks: 8 PASS, 1 PARTIAL (R-276), 1 BLOCKED (R-278). This is not production readiness.


## Previous checkpoint — T-281 scoped semantic benchmark PASS; T-282 scoped live filter PASS (2026-10-15)

- **T-281 / R-281 — PASS for the declared baseline sample, with specificity limits.** Four supplemental live queries pass declared target-rank/coverage criteria: Execution 2616 Service_ID=2042 #1; 2625 Service_ID=2045 #1; 2626 Product_ID=1009 #1; 2627 expected product IDs 1013/1015 at #1/#2. Existing Product T-2168–T-2171 and Service T-2172/T-2174/T-2175 smoke queries remain included. Narrow unfiltered top-10 precision can be 0.1; related/other-vehicle items appear below the target. Universal ranking quality is not claimed.
- **T-282 / R-282 — PASS within the scoped live filter matrix.** Executions 2617–2624 verify Product brand, vehicle+category, numeric price range; Service vehicle, vehicle+category, vehicle+specification; plus genuine no-match in both collections. Price bounds returned 1001/1006/1005 and correctly excluded 1004 below minimum. Pinned builder/parser remains 52/52 (2606–2613).
- **Safety:** Every new run explicitly used `mode=search`; Qdrant search POST and Gemini embedding POST ran, but Qdrant PUT/upsert did not. No workflow definitions, Sheets, CRM or Qdrant records were written. Main workflow remains version `c01d0f3b-583b-4afd-86ba-aa779cdac66d`, inactive/unpublished, 72 nodes / 91 connections, TEMP disabled and Response Guard disconnected.
- Evidence: `backups/bale_crm_2_t281_t282_live_search_suite_executions2616_2627_2026-10-15.json`. Overall 15/18 goal groups (83.3%) have scoped positive PASS evidence; 3/18 remain PARTIAL (Answer System gates 10/12 and Retrieval D). Tasks: 8 PASS, 1 PARTIAL (R-276), 1 BLOCKED (R-278). Not production readiness.


# Acceptance Matrix Status — CRM Answer System

Updated: 2026-10-16 after T-285/T-286 supplemental live Product semantic retrieval executions 2629–2630.

## Status definitions

- **PASS (scoped):** the cited recorded scenario met its assertions; it does not prove all variants of that scenario.
- **PARTIAL:** there is useful runtime evidence but at least one stated branch or quality condition remains open.
- **DEFERRED / OUT OF SCOPE:** explicitly excluded until its prerequisite or a separate approval is present.
- Acceptance closure requires input, expected output, actual output, Test ID, Execution ID and cleanup/read-back evidence. A successful execution status alone is not a PASS.

## Latest cross-gate closeout — T-283 PASS (2026-10-15)

See `BASE_PHASE_ACCEPTANCE_CLOSEOUT.md` for the amended 18-group ledger, nine-principle crosswalk and R-274–R-283 status reconciliation. **15/18 goal groups (83.3%)** now have scoped positive PASS evidence (11 Answer System gates plus Retrieval A, B, C and E); three remain PARTIAL (Answer System gates 10/12 and Retrieval D). Gate 10 remains partial beyond tested subcases; Gate 12 remains partial because R-278 is blocked for lack of an extra-domain adapter. Retrieval B passes the declared target-rank/top-10 sample with no-filter specificity limits; C passes the scoped live filter/no-match matrix. T-279 closes gate 13/Retrieval E on a controlled fixed-input pair.

The decisive controlled T-279 pair used identical pinned `Build Response Planning Context` and `Response Strategy Agent` outputs, the same `openai/gpt-oss-120b` model and temperature 0.1; only `Build Response Writer Context.parameters.jsCode` differed. Baseline Execution 2614 used 4,419 provider prompt tokens; Candidate D Execution 2615 used 3,830: 589 fewer tokens (13.3288%). The four requested values, correct evidence domains/IDs/fields, configured units, `complete` status, empty unresolved list and Guard `passed` were preserved; corrected quality ledger 10/10 on each run. Cleanup parity passed. See `backups/bale_crm_2_t279_controlled_*_2026-10-15.json` and `backups/bale_crm_2_t279_t280_revalidation_2026-10-15.json`. T-280 / historical Execution 2102 remains PASS for the paired 2026-10-10 snapshot: 50 rows/50 points, 550 field comparisons, zero mismatches. T-276 remains partial. CRM history stays DEFERRED; `technical_specs` and production/external actions remain OUT_OF_SCOPE.

Fresh live main-workflow read after controlled-pair cleanup: version `c01d0f3b-583b-4afd-86ba-aa779cdac66d`, inactive/unpublished, zero triggers, 72 nodes / 91 connections, both TEMP nodes disabled and Response Guard disconnected. Canonical deep comparison confirms all node definitions and connection data match the pretest graph.

## Answer System acceptance matrix v0.1 — 13 gates

| # | Acceptance scenario | Status | Existing evidence and remaining gap |
|---:|---|---|---|
| 1 | Simple product request with one or more valid records | **PASS (scoped)** | T-114 generic retail request; T-141 known-price regression; T-128–T-131 multi-product attribution. This is not a full product-catalog coverage claim. |
| 2 | Simple service request with required fields | **PASS (scoped)** | T-107 service price + duration; T-094 mixed-domain service attribution; relation preservation/enforcement tests T-2188 onward. Service source coverage is separately governed by Retrieval Baseline A. |
| 3 | Product + service request, every explicit sub-question covered | **PASS WITH LIMITATIONS** | T-094/T-095 mixed-domain baselines; T-096/T-127 partial/error variants; T-267 four-part positive control; **T-277 / Executions 2602–2604:** successful course_session facts retained across workspace error, valid-empty, and partial/truncated outcomes (35/35 across three cases). Partial variant returned all four sourced values once with correct IDs/fields; failed/empty workspace fields stayed unresolved in their cases; Guard status matched each case. Bounded to workspace/course_session, not exhaustive combinations. |
| 4 | Exact filter with no matching product/service; empty explained correctly | **PASS (scoped)** | Retrieval-level product empty T-083; product answer-level empty/no-match T-116; service-only answer-level empty/no-match T-257 / Execution 2569 (13/13). Other filters/domains still rely on representative-sample coverage; this is not an exhaustive universal claim. |
| 5 | Lookup error must not become fabricated result or empty/no-match | **PASS (scoped; caller coverage partial)** | T-084 controlled product retrieval error; T-117→Execution 2396 product answer-level error; service error T-258/Execution 2570 exposed no-match wording; T-259/Execution 2572 deterministic Response Guard scrub passed 15/15. Remaining limitation: individual fault injection for all six lookup callers is not complete. |
| 6 | One domain succeeds while another is error/empty; valid portion retained | **PASS WITH LIMITATIONS** | T-096 / Execution 2359 product success + service error; T-127 source facts under partial service retrieval; T-269 / Execution 2582 workspace success + course_session error (17/17). **T-277 / Executions 2602–2604** adds reverse ordering: workspace error (12/12), valid-empty (11/11), and partial/truncated (12/12) while course_session remains successful. Source facts/IDs are preserved, statuses remain distinct, no error-to-empty collapse. Other domains/orderings remain sampled, not exhaustive. |
| 7 | Short follow-up such as «قیمتش؟» with one clear prior referent | **PASS (narrow)** | Query-builder T-080 and answer-level T-097 demonstrate clear-reference cases. Broad reference types and longer histories remain open. |
| 8 | Genuinely ambiguous follow-up with several possible referents asks clarification rather than guessing | **PASS (narrow)** | T-098 ambiguous reference; T-113 / Execution 2388 asked one clarification without exposing candidate prices. More variants are still useful. |
| 9 | Social/greeting message replies naturally without unnecessary retrieval | **PASS (scoped)** | T-260/Execution 2573 exposed a correct direct_reply classification but no response; T-261/2574 exposed stale formatter data and an unnecessary Knowledge Builder/answer path. T-262/Execution 2575 verified «سلام، در خدمتم.» without Knowledge Builder/retrieval/sender (14/14); T-263/2576 verified planner-positive control still works (10/10). Existing T-099/T-105/T-132 issues are now covered for the scoped greeting-only path, though broader casual intent variations and actual messaging remain out of scope. |
| 10 | Currency, inventory, duration/availability and unconfirmed booking/scheduling capability claims | **PARTIAL (currency-unit, direct-inventory, and tested service-field subcases PASS)** | T-266/2579 PASS 16/16 booking-capability boundary; T-273/2586 PASS 15/15 missing currency-unit boundary; T-274/2587 PASS 10/10 direct `Inventory=4` answer. **T-275 / final Execution 2590 PASS 13/13:** selected `Service_ID=6601` answered `Duration=25 دقیقه`, kept missing `Availability` unresolved exactly once as `service_availability`, did not leak `Availability=موجود` from unrelated `6602`, and returned partial / Guard review_required. Earlier T-275 executions 2588 and 2589 remain PARTIAL diagnostic attempts documenting the duplicate-alias defect and insufficient first patch; 2590 verifies the final fix. Gate remains PARTIAL for broader boundary coverage; booking/payment/scheduling execution is outside base scope. |
| 11 | Long/multipart request covers all explicit parts with low duplication | **PASS (scoped; representative cases)** | T-100 multipart product+service; T-130 complementary missing fields; T-264/Execution 2577 PASS 15/15 on two parts; T-267/Execution 2580 PASS 20/20 on four parts; T-270/Execution 2583 PASS 20/20 on six parts; T-271/Execution 2584 PASS 21/21 on eight parts across `workspace`+`course_session`; T-272/Execution 2585 PASS 16/16 replays the exact truncated T142/T143 fixture. Eight-part facts were each covered once; truncated retrieval preserved partial/incomplete_coverage, no unrelated question, Strategy/Writer partial, Guard review_required, omitted price not invented. Additional unbounded request shapes remain representative-sample risk, not a known open defect. |
| 12 | Varied language and request structures without domain/business hardcoding | **PARTIAL — extra-domain end-to-end sub-scope BLOCKED** | T-101 English two-product request; T-104 unpunctuated Persian; T-123 localized number formats; T-202–T-205 source/domain config checks; T-256 `policy_catalog` terminal Enforcer alias mapping (`POLICY_CATALOG_NAME`→`Name=Policy Z1`) on a synthetic fixture; T-264 Answer System genericity across `workspace` and `course_session` (15/15). Read-only T-278 audit found no existing non-Product/Service adapter; Product Indexer supports Product/Service only. See `backups/bale_crm_2_t278_domain_adapter_inventory_2026-10-15.json`. Broader domain adapter/config combinations remain unproven and would require new architecture. |
| 13 | Context reduction with response quality preserved in a controlled repeat | **PASS (controlled fixed-input comparison)** | T-279 Baseline / Execution 2614 vs Candidate D / Execution 2615: provider `promptTokens` 4,419→3,830 (−589 / −13.3288%); identical pinned upstream outputs, only Writer Context code differed; 10/10 quality assertions each and exact post-cleanup graph parity. Artifacts: `backups/bale_crm_2_t279_controlled_*_2026-10-15.json`. |

## Retrieval Baseline acceptance areas A–E

| Area | Status | Evidence / open condition |
|---|---|---|
| A. Source/index data coverage and freshness | **PASS with historical snapshot boundary** | Product IDs 1001–1020 remain a previously accepted read-back. T-280 / Execution 2102 independently recomputed paired source/index results for 2026-10-10: 50 rows/points, exact IDs 2001–2050, no missing/extra/duplicate IDs, point IDs match payload Service_ID, 0 mismatches across 550 field comparisons. Full data/ledger: `backups/bale_crm_2_t280_service_source_index_audit_execution2102_2026-10-15.json`. Does not prove freshness after the paired read. |
| B. Semantic search without filters | **PASS for declared target-rank/top-10 sample; specificity limits recorded** | Product T-2168–T-2171 and Service T-2172/T-2174/T-2175 plus supplemental live executions 2616/2625/2626/2627 meet criteria: targets 2042/2045/1009 rank #1; broad targets 1013/1015 rank #1/#2. Related and other-vehicle hits remain lower in some top-10 lists. Audit `backups/bale_crm_2_t281_t282_live_search_suite_executions2616_2627_2026-10-15.json`. |
| C. Exact structured filters | **PASS for the scoped live baseline matrix** | Live Executions 2617–2624 verify Product brand, car+category and car+price-range; Service car exact, car+category and car+specification; plus true no-match in both collections. Results satisfy live Qdrant constraints; upsert node did not execute. Audit `backups/bale_crm_2_t281_t282_live_search_suite_executions2616_2627_2026-10-15.json`; pinned matrix 2606–2613 remains 52/52. Exhaustive aliases/domains are not claimed. |
| D. Config-driven relation rules and genericity | **PASS on examples / PARTIAL universal genericity** | Original relation scenarios T-2188/T-2194/T-2203; relation tests T-231–T-256. T-256 added a policy_catalog alias test. Future domain/adapter combinations are not proven by these cases. |
| E. Context/token optimization | **PASS (controlled fixed-input comparison)** | T-279 Executions 2614/2615: identical pinned upstream planning/strategy outputs; only Writer Context code differed; promptTokens 4,419→3,830 (−13.3288%); four-part answer quality preserved and cleanup parity passed. |

## Latest status update — T-281 scoped rank benchmark PASS; T-282 live filter matrix PASS

T-282 / R-282 passes the defined live baseline matrix. Executions 2617–2624 exercised the actual active Product Indexer search branch with explicit `mode=search`: Product brand, car+category, numeric price range, and no-match; Service car, car+category, car+specification, and no-match. All exact constraints were in the real Qdrant request and matched the returned records. `HTTP Qdrant1` PUT/upsert did not execute. Pinned contract suite 2606–2613 remains 52/52. Aggregate: `backups/bale_crm_2_t281_t282_live_search_suite_executions2616_2627_2026-10-15.json`.

T-281 passes for the declared benchmark sample. Supplemental executions 2616/2625/2626 ranked Service_ID=2042, Service_ID=2045 and Product_ID=1009 at #1; Execution 2627 returned both expected Peugeot 405 filter products 1013/1015 at #1/#2. Full top-10 IDs/ranks are stored in the current audit. No-filter specificity remains limited, and universal ranking is not claimed.

## Prior status update — T-278 BLOCKED: additional configured-domain adapter unavailable

T-256 / Execution 2568 is terminal Enforcer-only synthetic evidence: it maps `POLICY_CATALOG_NAME` to configured `Name=Policy Z1`; it did not invoke a policy_catalog lookup or indexer. Read-only inventory found no existing non-Product/Service adapter. Product Indexer accepts only product/service, and the available main-workflow lookup callers are Product/Service/CRM. No workflow was changed or executed during the audit. R-278 remains BLOCKED for end-to-end genericity unless an existing permitted adapter becomes available. Evidence: `backups/bale_crm_2_t278_domain_adapter_inventory_2026-10-15.json`.

## Prior gate update — T-277 PASS: mixed-domain error/empty/partial permutations

T-277 passed 35/35 independent assertions across executions 2602–2604. Workspace error (2602) retained successful course_session facts with workspace fields unresolved and Guard review_required; valid-empty (2603) remained distinct from error and did not imply real unavailability; partial/truncated (2604) retained all four source-backed values once and disclosed incomplete workspace coverage. Cleanup restored exact baseline graph; workflow remains inactive/unpublished, TEMP disabled and Response Guard disconnected. Raw evidence and post-cleanup snapshot are in `backups/bale_crm_2_t277_*`. Gates 3 and 6 remain sample-bounded PASS, not exhaustive proof.

## Prior gate update — T-280 PASS: paired Service source/index snapshot reconciled

T-280 PASS 11/11 from historical Execution 2102, with paired Sheets rows and Qdrant `services` payloads from one run. Source and index each had 50 unique IDs 2001–2050; missing/extra/duplicate=0; `point.id`/payload ID mismatch=0; 550 comparisons across 11 fields and 50 records produced zero field mismatches. Full data and computed ledger are at `backups/bale_crm_2_t280_service_source_index_audit_execution2102_2026-10-15.json`. The read window is 2026-10-10, so this closes snapshot parity but not later freshness.

## Historical uncontrolled result — T-279 Candidate D / Execution 2595 (superseded for acceptance by controlled Executions 2614/2615)

Candidate D / Execution 2595 passed its raw candidate assertions and recorded a 12.60% token reduction, but upstream-generated `customer_analysis` and `strategy` fields varied from baseline. This pair remains historical diagnostic evidence only. The strict acceptance decision is based on controlled Executions 2614 and 2615, which used identical pinned planning/strategy outputs and showed a 13.3288% provider-token reduction with quality 10/10 on each run. Current task disposition: **PASS (scoped fixed-input comparison)**; see `backups/bale_crm_2_t279_t280_revalidation_2026-10-15.json` and the two controlled execution artifacts.


## Prior gate update — T-275 PASS

T-275 final confirmation Execution 2590 passed 13/13 independent assertions. Selected service row 6601 had Duration=25 دقیقه and no Availability; unrelated row 6602 had Availability=موجود. The answer reported the selected duration, disclosed inability to confirm Availability for that record, and never reused unrelated availability as evidence. Guard left exactly one canonical unresolved item `service_availability`, `answer_status=partial`, and `review_required`. Executions 2588/2589 retain earlier partial failures; Execution 2590 confirms the final-stage normalization. Cleanup PASS; only the intended Guard code correction persists. This closes the tested mixed duration/availability branch, not every variant of gate 10.

## Prior gate update — T-274 PASS

T-274 / Execution 2587 passed 10/10 independently computed assertions on a synthetic source row. The answer gave the recorded Inventory=4, covered `inventory_count`, attributed evidence to `SYNTH-PROD-A3.Inventory`, made no unrelated price/currency claim and no real-time availability guarantee. The partial-retrieval disclosure remained; Inventory was neither omitted nor marked unresolved. Cleanup restored exact node/connection parity with a fresh pretest baseline. This closes only the direct-inventory branch of gate 10; service duration/availability remain open. See the four `backups/bale_crm_2_t274_*` snapshots.

## Prior gate update — T-273 PASS

T-273 / Execution 2586 passed 15/15 on the exact stored T-124 test envelope: one source-backed product row with Price=89000 and Inventory=4, partial required retrieval and no currency unit. Guard preserved the numeric price, invented no currency, disclosed the missing unit, kept `price` covered and `price_currency_unit` unresolved, returned `partial` / `review_required`, and did not say the known numeric price itself was unverified. This closes only the missing-currency-unit subcase of gate 10; the gate remains **PARTIAL** for explicit inventory-answer and service duration/availability variants. Next T-274 targets the known Inventory=4 response.

## Historical gate update — T-268 PARTIAL FAIL

Acceptance item 5 now passes on the tested product/service answer path, including an explicit regression where the Writer emitted a no-match phrase despite required retrieval status error. Response Guard replaced it; see the T-259 evidence snapshots.

## Nine base success principles

The base contract is defined in `ANSWER_SYSTEM_DESIGN.md` §1: answer or disclose every explicit part; use only supported evidence; distinguish success/empty/error/missing_result/partial/not_requested; keep domains correctly attributed; clarify genuinely ambiguous references; follow customer language and business style; preserve record/field traceability; give each agent only sufficient relevant context; and keep the workflow reversible and inactive until separately authorized.

The 13 gates and A–E are finite goal groups, but they do **not** imply a fixed number of executions: some gates require controlled variants or regression repeats. Do not mark the project finished until open PARTIAL items are closed or explicitly accepted as limitations.

## Explicitly deferred / outside the base phase

- CRM resolution based on real customer history: **DEFERRED** until real CRM history is available; synthetic sheet data is not commercial validation.
- `technical_specs`: future scope.
- Workflow publication, real Bale delivery, unsupported reservation/purchase/payment/scheduling claims, and unapproved Sheets/CRM/Qdrant writes: outside base phase.
