# T-417 — Active-Based Product/Service Search Route Candidate Graph

**Date:** 2026-10-27  
**Status:** PASS_SCOPED_N8N_NO_IO_ROUTE_GRAPH  
**Accepted runs:** Product Execution 3342; Service Execution 3344

## Candidate graph

- Workflow: [CRM T-417 Active-Based Search Route Candidate — No I/O](https://desktop-60tp8ff.tail10f800.ts.net/workflow/7AhfVC7Cow8n818j)
- ID: `7AhfVC7Cow8n818j`; version `45eff5e3-870a-4bfd-aa4d-a9c9ff00234d`.
- Four nodes: two POST Webhook triggers with **unique candidate-only paths** and two directly connected Code validators.
- Post-run read-back: `active=false`, `activeVersionId=null`, four nodes, no credential nodes, no HTTP/Sheets/Qdrant/sender nodes.

## Results

**15/15 cases PASS; 30/30 assertions PASS.**

| Route | Execution | Cases | Result |
|---|---:|---:|---|
| Product Search candidate path | 3342 | 8/8 | PASS |
| Service Search candidate path | 3344 | 7/7 | PASS |
| Total | — | 15/15 | PASS |

Product route cases establish that the exact Product Lookup caller shape stays bound to `product/products` even when it passes `lookup_type=service_search`; missing/wrong mode, index operation, caller domain/collection override, conflicting operation, empty query and non-object filters are blocked.

Service route cases establish that the exact Service Lookup caller shape stays bound to `service/services`, even when no domain is present but `lookup_type=product_search`; cross-domain/domain collection overrides, index operation, conflicting operation and empty query are blocked.

All outputs remain in-memory and report `externalIO=false` and `qdrantWrite=false`.

## Reproducible source

- Product validator: [`tests/t417_product_search_route_validator_candidate.js`](../tests/t417_product_search_route_validator_candidate.js)
- Service validator: [`tests/t417_service_search_route_validator_candidate.js`](../tests/t417_service_search_route_validator_candidate.js)
- Structured report: [`backups/t417_route_binding_candidate_exec3342_3344_2026-10-27.json`](../backups/t417_route_binding_candidate_exec3342_3344_2026-10-27.json)

## Evidence boundary and next step

This is **n8n runtime evidence for a separate candidate graph with simulated/pinned Webhook inputs**, not a call to a live endpoint. The candidate has no shared loader, embeddings, Merge, Switch or Qdrant branches, and the generic UUID ingestion route is intentionally omitted. The active Product Indexer and its divergent draft were not modified; main `bale_crm 2` remains inactive/unpublished. Do not publish this candidate.

Next: separately review an active-based candidate that replaces the direct-to-loader path with equivalent route-bound validators, proves no search route can reach upsert, and preserves no ingestion path until the existing generic caller and trusted auth/source contract are established. Compare the complete candidate graph with the active version before any publication decision.


## Follow-on revision — T-418 filter hardening

T-417's original graph-topology result above refers to version `45eff5e3-870a-4bfd-aa4d-a9c9ff00234d` and executions 3342/3344 (15/15 cases). The same inactive four-node candidate was then hardened without adding any I/O nodes. The **current candidate version** is `e573275d-b4bb-4ef0-bb75-df5cdd294fca`; T-418 passes **33/33 cases** in executions 3363/3364 and adds ID normalization, malformed/unknown filter rejection and numeric/range validation. See [spec 71](71_T418_SEARCH_ROUTE_FILTER_HARDENING_2026-10-27.md), [report](../backups/t418_search_route_filter_hardening_2026-10-27.json), and [current Code-node source snapshot](../tests/t417_active_based_search_route_nodes.js).

Do not treat T-418 as endpoint authentication or retrieval end-to-end acceptance. The candidate webhook authentication remains `none`, so the candidate stays inactive/unpublished until the approved auth/source policy is implemented.
