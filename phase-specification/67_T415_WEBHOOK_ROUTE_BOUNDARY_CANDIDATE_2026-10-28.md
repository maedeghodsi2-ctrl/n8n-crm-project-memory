# T-415 — Webhook Route Boundary Policy (Synthetic No I/O)

**Date:** 2026-10-28  
**Status:** PASS_SCOPED_N8N_WEBHOOK_ROUTE_BOUNDARY_NO_IO  
**Accepted execution:** 3426

## Workflow and result

- Harness: [CRM T-415 Webhook Route Boundary — Synthetic No I/O](https://desktop-60tp8ff.tail10f800.ts.net/workflow/KRi8dYyUGYMwNSEi)
- Version `fb3ec689-ad36-44fc-895a-33a85d6ac115`; two nodes; inactive/unpublished after run; no credentials/I/O nodes.
- **22/22 cases PASS; 44/44 assertions PASS.**

## Route contract candidate

| Active entrypoint name | Candidate policy |
|---|---|
| `Webhook` | Legacy generic **search only**; requires explicit `domain=product` or `domain=service` |
| `Product Search Webhook` | Product search only; domain and collection are server-derived |
| `Service Search Webhook` | Service search only; domain and collection are server-derived |
| All three public webhooks | Reject missing/invalid mode, `index`, conflicting mode/operation, incorrect domain or collection override, missing query and malformed filters |

The tests include valid product/service search cases, all three route paths rejecting `index`, unknown route rejection, missing/unsupported mode, conflict, fixed-route domain mismatch, collection override, empty query, invalid filter array and Persian/Arabic-Indic numeric ID normalization.

Read-only historical executions support classifying the generic `Webhook` as a search entrypoint: Execution 2999 produced product search; 2669 and 2668 produced service search; 2667 produced product search. These are historical observations, not proof of every intended API guarantee.

## Limits

- No public webhook was called. No HTTP, embedding API, Qdrant, Sheet, CRM or sender I/O occurred.
- This policy has **not** been connected to the active workflow; it is a runnable candidate only.
- Do not create an ingestion route from the existing public webhook paths based on assumption. If ingestion is needed, require an independently documented server-side authorization/source contract.

## Evidence

- Code: [`tests/t415_webhook_route_boundary_candidate.js`](../tests/t415_webhook_route_boundary_candidate.js)
- JSON result: [`backups/t415_webhook_route_boundary_execution3426_2026-10-28.json`](../backups/t415_webhook_route_boundary_execution3426_2026-10-28.json)
- Selected workflow snapshot: [`backups/product_indexer_active_draft_t413_selected_snapshot_2026-10-27.json`](../backups/product_indexer_active_draft_t413_selected_snapshot_2026-10-27.json)
