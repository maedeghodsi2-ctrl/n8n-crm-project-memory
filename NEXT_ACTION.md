# NEXT ACTION — continue from live Product/Service filter proof

## Latest verified state (2026-10-15)

Main workflow `bale_crm 2` / `5JoiNHqrA5YFLnYS`: version `c01d0f3b-583b-4afd-86ba-aa779cdac66d`, updated `2026-10-15T18:06:03.026Z`; inactive and unpublished, `activeVersionId=null`, zero triggers, 72 nodes / 91 connections, both TEMP nodes disabled, original TEMP route restored and Response Guard disconnected. Latest live read after tests confirmed these safety values. No main-workflow nodes were changed.

Product Indexer `HWl3w4iMas70Owsq` remains at draft `03fdb420-b7e7-425f-a3ea-3256cfdb0a4c` / active version `38f32a65-5c5e-456c-b565-893d197fc7e6`; its definition was not changed. Explicit webhook inputs with `mode=search` safely exercised only the live Qdrant read/search branch. In all executions 2616–2624, `HTTP Qdrant1` PUT/upsert did not execute.

## Task dispositions

- **R-279 / T-279 — PASS (scoped controlled pair):** Executions 2614/2615, provider promptTokens 4,419→3,830; 589 fewer / 13.3288%; quality 10/10 each.
- **R-280 / T-280 — PASS (historical paired snapshot only):** Execution 2102, 50 service source rows/50 Qdrant points, 550 field comparisons, zero mismatches; read window 2026-10-10. Do not claim post-snapshot freshness.
- **R-282 / T-282 — PASS within the scoped baseline matrix:** Prior pinned cases passed 52/52; new live tests 2617–2624 verified three Product filter types, three Service filter types and live no-match in each collection. Full evidence: `backups/bale_crm_2_t281_t282_live_search_suite_executions2616_2624_2026-10-15.json`. This is not an exhaustive alias/field/domain matrix.
- **R-281 / T-281 — PARTIAL:** Execution 2616 ranked Service_ID=2042 first for an additional unfiltered query. Broader diverse query/top-k and specificity coverage remains open. Continue with genuinely new, source-grounded unfiltered semantic queries; do not replay the accepted smoke queries unchanged.
- **R-276 / T-276 — PARTIAL:** Parent Execute Workflow caller invocations are not safely mocked and may reach real HTTP gateways. Do not call these until supported child-call isolation is proven.
- **R-278 / T-278 — BLOCKED:** No existing authorized non-Product/Service adapter was found.

## Next action

Continue R-281 using an additional unfiltered query with a single source-grounded target and predeclared top-3 criterion, ideally from an untested service or product category. Record the full top-10, target ranks, precision/recall where defined, and any irrelevant top hits. Keep the route in explicit `mode=search`; confirm search output ran, index output did not, and no workflow/source/index/CRM writes occurred. R-282's scoped filter cases are done; do not replay them unchanged.

Do not modify or activate the main workflow, run Product/Service Indexer in index mode, write Sheets/CRM/Qdrant, publish, send messages, or create an extra-domain adapter. CRM history remains DEFERRED; `technical_specs` and production/external actions remain OUT_OF_SCOPE. The project is not production-ready.
