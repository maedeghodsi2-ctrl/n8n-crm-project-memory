# INDEX-001 — Fail-closed candidate design for Product Indexer

**Status:** DESIGN ONLY. No candidate workflow created; separate authorization is required before creating one.  
**Updated:** 2026-10-21  
**Product Indexer:** ID HWl3w4iMas70Owsq; active=true; active version 38f32a65-5c5e-456c-b565-893d197fc7e6; draft 409272f2-39c5-4dca-a3a8-154cd040533f.  
**T-393 evidence:** Execution 3019 copied the exact Default Data Loader1 code from the active version to an isolated no-I/O harness. Missing mode and mode=lookup produced operation=index payloads; valid product/service searches remained operation=search. Four cases / 24 assertions passed. No live HTTP or Qdrant request occurred. Evidence: backups/product_indexer_loader_t393_execution3019_2026-10-20.json.

## Verified issue
The active loader defaults missing mode/operation to index; only exact search is routed to the search branch. Other values produce index payloads. The active graph connects the generic Webhook, Product Search Webhook and Service Search Webhook to this loader, and the index operation switch connects to HTTP Qdrant1 PUT. The active graph has 13 nodes; the draft has 15 and includes validator nodes absent from the active version.

T-393 establishes payload behavior in memory. It does **not** prove a live Qdrant write occurred and does not fix the active workflow.

## Required invariant
No missing, blank, malformed or unsupported input can default to an index/write-capable path. Search entry points are search-only. Ingestion must be a distinct, explicitly authorized route with validated source and schema.

## Proposed candidate structure (not implemented)
1. Preserve the exact active version snapshot as the candidate base; do not assume current draft is equivalent. Record version IDs, node inventory, relevant edges and export hash.
2. If separately authorized later, create a new workflow ID with distinct non-live webhook paths. Candidate remains inactive and unpublished. Do not edit the currently active or existing draft Product Indexer in this work.
3. Require mode as an explicit non-empty string. Do not default to index and do not silently fall back from mode to operation. Reject missing/null/blank/non-string/unsupported values.
4. Product Search accepts only mode=search and derives domain=product, collection=products server-side. Service Search accepts only mode=search and derives domain=service, collection=services server-side. Client-provided domain/collection overrides are rejected or ignored by an explicitly documented rule.
5. Search routes must never feed an index-capable switch. Prefer separate explicit search wiring over a shared switch with fall-through behavior.
6. Index ingestion, if retained, uses a separate authorized endpoint/workflow. Require explicit mode=index, approved source ID, stable record ID and complete schema before any index payload is constructed. Keep Qdrant PUT reachable only from this validated route.
7. Unknown endpoint, malformed body, wrong domain/collection, empty query and validation failures terminate before any write-capable node. Do not silently manufacture IDs or fill required fields.
8. Whether generic public webhook-based indexing should exist at all remains an open architecture decision. Do not assume service indexing works the same as product indexing.

## Planned candidate acceptance — T-394 (NOT EXECUTED)
Candidate test must cover at least:
- missing/null/blank/non-string mode;
- unsupported mode=lookup;
- mode=index sent to product/service search endpoints;
- valid product search and valid service search;
- blank/missing query;
- client domain/collection override;
- unknown domain and unknown endpoint;
- index mode without approved source;
- approved source with missing/invalid Product_ID or incomplete schema;
- malformed object/array/scalar body;
- all invalid inputs terminate before write-capable node;
- valid ingestion schema uses a mock sink only;
- duplicate ingestion event follows approved idempotency/point-key behavior.

**Acceptance:** all invalid cases stop before any write-capable node; valid search remains search-only; any ingestion test uses mock sink; no live request, workflow activation or publish. T-394 is only a planned label until an isolated candidate and actual execution evidence exist.

## Service Indexer uncertainty
Read-only detail retrieval for Service Indexer ID mEad1xwhDxR63Mmg failed in two prior attempts and again on 2026-10-21 with an internal tool error. Its graph is not verified; do not infer its implementation from Product Indexer.

## Safety boundaries
- Do not call Product Indexer live webhooks with missing/invalid mode or mode=index.
- Do not execute HTTP Qdrant1 PUT/upsert.
- Do not edit, activate/deactivate, or publish the active or current draft Product Indexer.
- Do not create a candidate until separately authorized.
- Continue read-only investigation of approved Product/Service source of truth and retry Service Indexer graph inspection.


## Scope deferral and priority
INDEX-001 remains a documented HIGH safety gap, but no candidate will be created as part of the current response-system/persistence work without a separate authorization. The owner previously asked to defer Product Indexer work while the answer system is completed. Keep the live endpoint and Qdrant PUT uncalled; focus the next implementation steps on the response core, customer-state contract and actual sheet-tab reconciliation. This deferral does not mark the risk resolved.
