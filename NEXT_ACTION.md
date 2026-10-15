# NEXT ACTION — scoped live retrieval benchmark closed; continue remaining safe gap

## Latest verified state (2026-10-15)

Main workflow `bale_crm 2` / `5JoiNHqrA5YFLnYS`: version `c01d0f3b-583b-4afd-86ba-aa779cdac66d`, updated `2026-10-15T18:06:03.026Z`; inactive and unpublished, `activeVersionId=null`, zero triggers, 72 nodes / 91 connections, both TEMP nodes disabled, original TEMP route restored and Response Guard disconnected. Search executions did not modify this workflow.

Product Indexer `HWl3w4iMas70Owsq` remains at draft `03fdb420-b7e7-425f-a3ea-3256cfdb0a4c` / active version `38f32a65-5c5e-456c-b565-893d197fc7e6`; its definition was not changed. All new live retrieval requests explicitly set `mode=search`; in executions 2616–2627 the Qdrant read/search branch ran and the HTTP Qdrant1 PUT/upsert branch did not.

## Task dispositions

- **R-279 / T-279 — PASS (scoped controlled pair):** Executions 2614/2615, provider promptTokens 4,419→3,830; 589 fewer / 13.3288%; quality 10/10 each.
- **R-280 / T-280 — PASS (historical paired snapshot only):** Execution 2102, 50 service source rows/50 Qdrant points, 550 field comparisons, zero mismatches; read window 2026-10-10. Do not claim post-snapshot freshness.
- **R-281 / T-281 — PASS for the declared baseline sample, with specificity limits:** the prior 4 Product + 3 Service smoke set plus supplemental live executions 2616, 2625, 2626, 2627 meet the stated target-rank/top-10 target-coverage criteria. Targets rank #1 on the three single-target probes (Service_ID 2042, Service_ID 2045, Product_ID 1009); both expected products 1013/1015 appear #1/#2 for «فیلتر برای پژو 405». Full top-10 lists and explicit limitation are in `backups/bale_crm_2_t281_t282_live_search_suite_executions2616_2627_2026-10-15.json`. This does not claim universal semantic precision; adjacent/other-vehicle hits still appear lower down.
- **R-282 / T-282 — PASS within the scoped live baseline matrix:** 52/52 pinned contract assertions, plus live Product brand, vehicle+category, numeric price-range and no-match tests; live Service vehicle, vehicle+category, vehicle+specification and no-match tests. Do not replay these cases unchanged.
- **R-276 / T-276 — PARTIAL:** parent Execute Workflow caller invocations are not safely mocked and may reach real HTTP gateways. Do not call these until supported child-call isolation is proven.
- **R-278 / T-278 — BLOCKED:** no existing authorized non-Product/Service adapter was found.

## Next action

Only R-276 remains as a partial executable task. Continue with read-only inspection of existing test/pin capability and the four parent Execute Workflow caller definitions to see whether an already-supported isolated harness exists. Do not invoke parent callers while children may execute live HTTP. If no such route exists, preserve PARTIAL and document the boundary—do not add test nodes, create an adapter, or redesign architecture.

Do not modify or activate the main workflow, run Product/Service Indexer in index mode, write Sheets/CRM/Qdrant, publish, send messages, or create an extra-domain adapter. CRM history remains DEFERRED; `technical_specs` and production/external actions remain OUT_OF_SCOPE. The project is not production-ready.
