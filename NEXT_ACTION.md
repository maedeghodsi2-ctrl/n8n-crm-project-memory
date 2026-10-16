# NEXT ACTION — no safe remaining runtime route under current scope

## Latest verified state (2026-10-16)

Main workflow `bale_crm 2` / `5JoiNHqrA5YFLnYS`: version `c01d0f3b-583b-4afd-86ba-aa779cdac66d`, inactive and unpublished, `activeVersionId=null`, zero triggers, 72 nodes / 91 connections, both TEMP nodes disabled, original TEMP route restored and Response Guard disconnected. Read-only inspection found no change since the latest approved search suite.

Product Indexer `HWl3w4iMas70Owsq` remains at draft `03fdb420-b7e7-425f-a3ea-3256cfdb0a4c` / active version `38f32a65-5c5e-456c-b565-893d197fc7e6`; its definition was not changed. Live semantic runs 2616/2625/2626/2627 met the declared sample criteria. Live filter runs 2617–2624 plus the pinned 52/52 matrix established the scoped Product/Service filter and no-match criteria. `HTTP Qdrant1` PUT/upsert did not run in executions 2616–2627.

## Task dispositions

- **R-279 / T-279 — PASS (scoped controlled pair):** Executions 2614/2615, provider promptTokens 4,419→3,830; 589 fewer / 13.3288%; quality 10/10 each.
- **R-280 / T-280 — PASS (historical paired snapshot only):** Execution 2102, 50 Service source rows/50 Qdrant points, 550 field comparisons, zero mismatches; read window 2026-10-10. Do not claim post-snapshot freshness.
- **R-281 / T-281 — PASS for the declared semantic baseline sample, with specificity limits:** original 4 Product + 3 Service smoke queries plus 2616/2625/2626/2627 pass their target-rank/top-10 target-coverage criteria. Not universal ranking assurance.
- **R-282 / T-282 — PASS within the scoped live filter matrix:** pinned 52/52 plus live Product/Service filter tests and live no-match for both collections. Do not repeat unchanged.
- **R-276 / T-276 — PARTIAL, safe route unavailable:** read-only capability audit found all four parent Product/Service Execute Workflow nodes unpinnable through the current interface and no existing isolated caller harness. Audit: `backups/bale_crm_2_t276_parent_caller_mock_capability_audit_2026-10-16.json`. Do not invoke those parents until a supported mock/pin boundary exists.
- **R-278 / T-278 — BLOCKED:** no existing authorized non-Product/Service adapter was found.

## Next action

There is **no justified runtime test left under the current restrictions**. Preserve R-276 as PARTIAL until one of these prerequisites is met: (a) the connected n8n tooling supports pinning/mocking Execute Workflow child outputs, or (b) the project scope explicitly authorizes an isolated caller harness/reversible target override. Do not assume a supplied `pinData` entry will be honored by a node reported in `nodesSkipped`; that would risk a real HTTP gateway call.

Do not modify or activate the main workflow, invoke the four parent lookup callers, run Product/Service Indexer in index mode, write Sheets/CRM/Qdrant, publish, send messages, or create an extra-domain adapter. CRM history remains DEFERRED; `technical_specs` and production/external actions remain OUT_OF_SCOPE. The project is not production-ready.
