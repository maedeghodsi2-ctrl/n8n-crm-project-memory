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

No additional retrieval query is justified merely to repeat the same top-rank criterion: the unfiltered sample now includes service and product targets with several distinct phrasings, and its known precision limitation is already recorded. The read-only capability recheck is complete: no supported per-node child-output mock is available, and the four Product/Service parent callers remain in nodesSkipped. Keep R-276 PARTIAL and stop runtime testing under the current scope unless a supported isolation capability or separately authorized isolated harness becomes available. Do not invoke lookup parent callers, modify workflow architecture, index records, write Sheets/CRM/Qdrant, activate/publish the main workflow, or send messages. The project is not production-ready.
