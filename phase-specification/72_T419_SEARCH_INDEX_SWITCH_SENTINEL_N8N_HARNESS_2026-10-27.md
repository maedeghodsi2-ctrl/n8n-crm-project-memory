# T-419 — Search-vs-Index Switch Isolation with In-Memory Sentinels

**Date:** 2026-10-27  
**Status:** PASS_SCOPED_N8N_NO_IO_SEARCH_INDEX_SWITCH  
**Accepted executions:** 3370 (product route), 3371 (service route), 3372 (synthetic index probe)

## Workflow and wiring

- Workflow: [CRM T-419 Search vs Index Switch Sentinel — No I/O](https://desktop-60tp8ff.tail10f800.ts.net/workflow/8WR2MqkOp6LEfZ1j)
- ID: `8WR2MqkOp6LEfZ1j`; version `2faa38bb-649c-419d-aad3-0738f3d7e0e2`.
- Nine nodes, inactive/unpublished after runs, no credentials and no HTTP, embedding, Qdrant, Google Sheets, sender or Execute Workflow nodes.
- Product route and service route each flow through the exact hardened validator source from T-417/T-418 into the real n8n Switch node.
- Switch output 0 (`operation=search`) connects only to `Search Path Sentinel — In-Memory`.
- Switch output 1 (`operation=index`) connects only to `Index Path Block Sentinel — In-Memory`.
- A separate Manual Trigger generates an explicit synthetic `operation=index` probe to prove the index branch's block sentinel is reachable without invoking production ingestion.

## Results

**Three executions succeeded; all seven scenario checks passed.**

| Execution | Input cases | Verified result |
|---|---|---|
| 3370 — Product | Valid search; `mode=index` attempt on search route; wrong domain | Only the valid product request reached the search sentinel. The other two were blocked before the Switch. Index sentinel did not run. |
| 3371 — Service | Valid search; `mode=index` attempt on search route; wrong domain | Only the valid service request reached the search sentinel. The other two were blocked before the Switch. Index sentinel did not run. |
| 3372 — Explicit index probe | Synthetic `operation=index` envelope | Only the Index Block Sentinel ran; `indexWriteExecuted=false`, `qdrantWrite=false`, `externalIO=false`. Search sentinel did not run. |

Observed valid search sentinel output includes `test_sentinel=search_branch_only`, route-fixed `domain/collection`, and `indexBranchReached=false`. Search route outputs and blocked inputs explicitly retain `qdrantWrite=false`.

## Safety read-back

After execution, the workflow remained `active=false`, `activeVersionId=null`, at the same nine-node version. No credentials or I/O nodes were added. The active Product Indexer and main `bale_crm 2` workflow were not executed or changed. No Qdrant, Sheet, CRM, HTTP or embedding operation occurred.

## Release boundaries

1. T-419 is a real n8n Switch-path test, but all endpoints are simulated by in-memory Code nodes. It is not retrieval end-to-end acceptance.
2. The candidate webhooks currently have `authentication=none`; keep the candidate inactive until an approved authentication/source policy is designed and read-back verified.
3. The active Product Indexer remains a separate workflow with an active/draft divergence and unsafe missing-mode-to-index fallback (T-413). Do not publish its divergent draft wholesale.
4. Do not connect this harness to production Qdrant, HTTP, embedding, caller, sender or Sheet/CRM write nodes while testing response-system logic.

## Evidence

- Exact Code-node sources: [tests/t419_search_index_switch_sentinel_nodes.js](../tests/t419_search_index_switch_sentinel_nodes.js)
- Structured report: [backups/t419_search_index_switch_sentinel_2026-10-27.json](../backups/t419_search_index_switch_sentinel_2026-10-27.json)
- Preceding filter contract: [T-418 spec 71](71_T418_SEARCH_ROUTE_FILTER_HARDENING_2026-10-27.md)
- Preceding route graph: [T-417 spec 70](70_T417_ACTIVE_BASED_SEARCH_ROUTE_CANDIDATE_2026-10-27.md)

## Next gate

The next safe technical step is an active-based candidate integration review with approved webhook auth and a path contract that guarantees search never connects to upsert. Physical DATA-008/ID-001 source mapping and the request-part ledger integration remain separate release blockers. No publication or activation is authorized by T-419.
