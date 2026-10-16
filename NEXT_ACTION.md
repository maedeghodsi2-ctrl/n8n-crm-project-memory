# NEXT ACTION — continue scoped semantic retrieval coverage safely

## Latest verified state (2026-10-16)

Main workflow bale_crm 2 / 5JoiNHqrA5YFLnYS remains version c01d0f3b-583b-4afd-86ba-aa779cdac66d, inactive/unpublished, activeVersionId=null, zero triggers, 72 nodes / 91 connections, both TEMP nodes disabled and Response Guard disconnected.

Product Indexer HWl3w4iMas70Owsq remains active as it was before this test; draft version 03fdb420-b7e7-425f-a3ea-3256cfdb0a4c, active version 38f32a65-5c5e-456c-b565-893d197fc7e6. No workflow definition or activation/publication state was changed.

## Latest checkpoint — T-284 supplemental live semantic retrieval PASS (2026-10-16)

- **New query / predeclared target:** «چراغ چک پژو 206 روشن شده؛ برای پیدا کردن علت خطای خودرو چه خدمتی لازم است؟» Expected Service_ID=2048 (دیاگ خودرو / پژو 206); acceptance criterion set before execution: target within top 3.
- **PASS — Execution 2628:** target ranked **#1/10**, Qdrant score **0.8438859**, result count 10. The next two results were the same diagnostic service for Peugeot 207 (2049, #2, 0.8082228) and Samand (2050, #3, 0.7635028); related/unrelated services remain lower in the unfiltered top-10. This strengthens the declared Retrieval B sample but does not establish universal precision.
- **Route and side effects:** explicit mode=search; loader emitted operation=search, domain=service, collection=services; Gemini embedding POST and Qdrant search POST ran. HTTP Qdrant1 PUT/upsert is absent from execution run data. No Sheet, CRM, Qdrant-record writes or messages.
- **No cleanup changes needed:** main bale_crm 2 / 5JoiNHqrA5YFLnYS remains version c01d0f3b-583b-4afd-86ba-aa779cdac66d, inactive/unpublished, 72 nodes / 91 connections, zero triggers, both TEMP nodes disabled and Response Guard disconnected. Product Indexer versions/states and definition remained unchanged.
- **Evidence:** backups/bale_crm_2_t284_service_semantic_check_engine_execution2628_2026-10-16.json. R-281 remains **PASS for its defined sample, with known specificity limits**; R-276 remains PARTIAL and R-278 BLOCKED.

## Current task dispositions

- **R-279 / T-279 — PASS:** controlled pair 2614/2615, 4,419→3,830 provider prompt tokens, −589 / −13.3288%, quality 10/10 each.
- **R-280 / T-280 — PASS (historical snapshot only):** Execution 2102; 50 source rows, 50 Qdrant points, 550 checks; snapshot 2026-10-10 only.
- **R-281 / T-281 — PASS for the declared semantic sample:** original smoke set plus supplemental live searches 2616, 2625, 2626, 2627 and T-284 / Execution 2628; target-rank/top-10 criteria passed, while no-filter distractors remain a known limit.
- **R-282 / T-282 — PASS in scope:** pinned 52/52 plus live Product/Service filters and no-match tests; do not repeat unchanged.
- **R-276 / T-276 — PARTIAL:** parent callers are not safely isolated; Product/Service child lookup nodes have live HTTP POST gateways. Do not invoke those parent callers without a supported isolation boundary.
- **R-278 / T-278 — BLOCKED:** no authorized extra-domain adapter exists; do not invent one.

## Next action

Continue Retrieval B only with a genuinely new semantic query and an expected ID selected from existing project records before execution. Keep the target-rank criterion explicit, inspect all top-10 IDs/scores, and call Product Indexer only with mode=search after confirming the active routing branch. Preserve current task statuses unless new evidence changes their stated criteria. R-276 remains blocked by parent-caller safety; R-278 remains blocked by the missing adapter.

Do not activate/publish or modify the main workflow, invoke parent lookup callers, run Product/Service indexing, write Google Sheets/CRM/Qdrant, send messages, or create an extra-domain adapter. The project is not production-ready.
