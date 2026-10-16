## Latest checkpoint — T-322 provider-connection block after Guard patch (Execution 2676; 2026-10-16)

- T-321 passed on the existing isolated synthetic harness. The exact tested current-main Guard code, with scoped Duration alias normalization, was then installed in the existing Response Guard node of bale_crm 2; the workflow remains inactive and unpublished.
- Main workflow current draft version: b3bb22ac-0737-4796-b408-ddf744d5f3e4; activeVersionId=null; 72 nodes. Node names/types/positions/disabled states and all connections stayed unchanged. Only the existing Guard jsCode changed.
- T-321 / Execution 2675 — PASS: answer partial, no duration leakage from Service_ID 6702, exactly one service_duration unresolved item, Guard review_required, diagnostic requested_service_duration_missing_from_source.
- T-320 / Execution 2674 — PARTIAL FAIL: current Guard did detect missing Duration and set review_required, but retained the writer alias duration while adding service_duration, leaving two unresolved items. This drove the T-321 targeted patch.
- T-322 / Execution 2676 — BLOCKED, assertions not evaluated: complementary T-275 regression execution stopped in Customer State & Style Analyst with EAI_AGAIN api.groq.com; Guard did not execute. History was read; the same run was not repeated.
- Cleanup confirmed the existing 23-node synthetic harness was restored to its original fixture/Guard and remains inactive/unpublished; no HTTP, Sheets, Qdrant, caller, or sender nodes exist in that harness. No main workflow execution, external business-data reads/writes, or messages were made.
- Evidence: backups/answer_system_t321_guard_canonicalization_execution2675_2026-10-16.json and backups/answer_system_t322_complementary_guard_regression_execution2676_2026-10-16.json; pretest snapshots: backups/answer_system_t321_guard_canonicalization_pretest_snapshot_2026-10-16.json and backups/answer_system_t322_complementary_guard_regression_pretest_snapshot_2026-10-16.json.
- R-276 remains PARTIAL; R-278 remains BLOCKED. Do not activate/publish workflows or claim production readiness.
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

# NEXT ACTION — continue only with justified, safe work

## Latest verified state (2026-10-16)

Main workflow bale_crm 2 / 5JoiNHqrA5YFLnYS remains version c01d0f3b-583b-4afd-86ba-aa779cdac66d, inactive/unpublished, activeVersionId=null, zero triggers, 72 nodes / 91 connections, both TEMP nodes disabled and Response Guard disconnected.

Product Indexer HWl3w4iMas70Owsq remains at draft version 03fdb420-b7e7-425f-a3ea-3256cfdb0a4c / active version 38f32a65-5c5e-456c-b565-893d197fc7e6. Its definition and activation/publication state were not changed by these searches.

## Previous checkpoint — T-285/T-286 supplemental live Product semantic retrieval PASS (2026-10-16)

- **T-285 / Execution 2629 — PASS:** Query «برای سرویس تعویض روغن پژو 405، فیلتر روغن مناسبش رو هم تهیه می‌کنم؛ کدوم فیلتر روغن به این خودرو می‌خوره؟»; target Product_ID=1015 (فیلتر روغن 405) was selected from the existing execution 2627 product records before the test. Target ranked **#1/10**, score **0.8637432**; declared top-3 criterion passed.
- **T-286 / Execution 2630 — PASS:** Query «با پژو 206 زیاد توی جاده خاکی میرم؛ چه فیلتری جلوی ورود گردوغبار به موتور رو می‌گیره؟»; target Product_ID=1002 (فیلتر هوا 206) was selected from existing execution 2627 product records before the test. Target ranked **#1/10**, score **0.7628857**; declared top-3 criterion passed.
- **Both tests:** explicit mode=search, domain=product, no filters, all 10 IDs/scores captured. Gemini embedding POST and Qdrant search POST ran; HTTP Qdrant1 PUT/upsert did not run (node absent from actual run data). No source Sheet, CRM or Qdrant records were written; no messages sent.
- **Live safety read-back:** main workflow bale_crm 2 / 5JoiNHqrA5YFLnYS remains version c01d0f3b-583b-4afd-86ba-aa779cdac66d, inactive/unpublished, 72 nodes / 91 connections, zero triggers, TEMP nodes disabled and Response Guard disconnected. Product Indexer definition and draft/active version IDs unchanged. No cleanup was needed because no graph/test-pin edits were made.
- **Evidence:** `backups/bale_crm_2_t285_product_oil_filter_405_execution2629_2026-10-16.json` and `backups/bale_crm_2_t286_product_air_filter_206_execution2630_2026-10-16.json`. This broadens R-281/T-281's PASS sample without claiming universal unfiltered precision; related product distractors still appear lower in top-10.

## Latest checkpoint — R-276 read-only pin/mock capability recheck (2026-10-16)

- Fresh `prepare_test_pin_data` read on main workflow `bale_crm 2` / `5JoiNHqrA5YFLnYS` still marks the four in-scope Product/Service parent callers as `nodesSkipped`: `Call 'Product Lookup'`, `Call 'Service Lookup'`, `Call 'Product Lookup'1`, and `Call 'Service Lookup'1`. They would execute normally, not use simulated child outputs.
- The connected test interface accepts `pinData` and `triggerNodeName`, but provides no per-node override for Execute Workflow child outputs. Product Lookup and Service Lookup both still contain enabled HTTP POST gateways to the Product/Service Search Webhooks.
- **Decision: no safe parent-caller run.** R-276 remains PARTIAL; do not invoke these callers, add nodes, or change the architecture under current scope. This was a read-only capability inspection; no workflow execution or definition mutation occurred.
- Evidence: `backups/bale_crm_2_t276_safe_pin_capability_recheck_2026-10-16.json`.

## Current task dispositions

- **R-279 / T-279 — PASS:** controlled pair 2614/2615, 4,419→3,830 provider prompt tokens, −589 / −13.3288%, quality 10/10 each.
- **R-280 / T-280 — PASS (historical snapshot only):** Execution 2102; 50 source rows, 50 Qdrant points, 550 checks; snapshot 2026-10-10 only.
- **R-281 / T-281 — PASS for the declared semantic sample:** baseline plus live runs 2616, 2625, 2626, 2627, 2628, 2629 and 2630 meet their predeclared target-rank/top-10 coverage criteria. No-filter precision is not universal; related/other-car hits remain a documented limitation.
- **R-282 / T-282 — PASS in scope:** pinned 52/52 plus live Product/Service filters and no-match tests; do not repeat unchanged.
- **R-276 / T-276 — PARTIAL:** parent callers are not safely isolated; Product/Service child lookup nodes have live HTTP POST gateways. Do not invoke those parent callers without a supported isolation boundary.
- **R-278 / T-278 — BLOCKED:** no authorized extra-domain adapter exists; do not invent one.

## Next action

**T-322 — complementary Guard regression control (blocked; do not relaunch unchanged yet).** Execution 2676 failed before Guard in Customer State & Style Analyst because the Groq endpoint lookup returned EAI_AGAIN api.groq.com. The run history was inspected and no test assertions were evaluated. When provider connectivity has a credible reason to be restored, reread the latest execution history first and then run the complementary T-275 fixture once in the existing inactive synthetic harness with the current bale_crm 2 Guard source staged temporarily. Verify Duration=25 دقیقه is attributed only to Service_ID 6601, no Availability is borrowed from unrelated 6602, exactly one service_availability unresolved item remains, status is partial / review_required, and no price/booking/upsell is added. Restore exact harness fixture/Guard and verify graph parity. Do not execute the main workflow or invoke caller/I-O/sender nodes.
