# T-416 — Exact Active Loader Behind a Server-Side Route Guard

**Date:** 2026-10-28  
**Status:** PASS_SCOPED_ACTIVE_LOADER_ROUTE_GUARD_CANDIDATE  
**Accepted execution:** 3428

## Workflow and result

- Harness: [CRM T-416 Active Loader + Server Route Guard — No I/O](https://desktop-60tp8ff.tail10f800.ts.net/workflow/1G2RUn7hXUiZcq3H)
- Final version `476df76b-c5f3-48fe-a82d-c5e5ec1244b2`; two nodes; inactive/unpublished; no credentials/I/O nodes.
- The harness embeds the **exact JavaScript body from the current active** Product Indexer `Default Data Loader1` (`38f32a65-5c5e-456c-b565-893d197fc7e6`) behind a simulated server route guard.
- **Execution 3428: 18/18 cases PASS, 36/36 assertions PASS.** Execution 3427 is excluded because the assertion accidentally compared scenario IDs to record-ID filters; after a narrow assertion correction, 3428 was rerun and accepted.

## Checks

- Valid generic product, generic service, fixed product and fixed service search fixtures pass through the exact active Loader body with expected operation/domain/collection.
- Search paths reject missing mode, `index`, unsupported mode, `mode=search`/ `operation=index` conflict, wrong fixed-route domain, collection override, empty query, malformed filters, unregistered route and generic route without a supported domain **before** the Loader body executes.
- Persian Product_ID and Arabic-Indic Service_ID normalize to numeric `123` before the active Loader builds `qdrant_filter`; non-numeric text IDs remain strings.
- No HTTP, embedding, Qdrant, Google Sheets, CRM or sender action was run.

## Boundary

This is a tested route-guard candidate, **not a patch to the active workflow**. In a future reviewed active-based candidate, guards need to sit between each of the three Webhook nodes and the shared Loader, and the Loader/operation switch must have no unguarded public entrypoint. The active workflow and divergent draft were not changed.

## Evidence

- Code: [`tests/t416_active_loader_route_guard_candidate.js`](../tests/t416_active_loader_route_guard_candidate.js)
- JSON result: [`backups/t416_active_loader_route_guard_execution3428_2026-10-28.json`](../backups/t416_active_loader_route_guard_execution3428_2026-10-28.json)
- Related policies: [T-413](65_T413_PRODUCT_INDEXER_ACTIVE_DRAFT_AUDIT_2026-10-27.md), [T-414](66_T414_INDEXER_ROUTE_POLICY_CANDIDATE_2026-10-27.md), [T-415](67_T415_WEBHOOK_ROUTE_BOUNDARY_CANDIDATE_2026-10-28.md).
