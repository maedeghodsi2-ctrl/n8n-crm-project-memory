# Product Indexer — Target Graph Plan for Structure-Only Release Preparation

**Date:** 2026-10-28  
**Mode:** static design only. No workflow edits, tests, executions, webhooks, HTTP calls, Google Sheets access or Qdrant operations were performed.

## Objective

Organize the Product Indexer draft into a clear graph where every intended trigger path reaches an intentional terminal, but a search request cannot reach the Qdrant upsert route. Preserve current active/draft separation. Do not publish or activate this candidate.

## Current graph facts from saved read-backs

- Active Product Indexer `HWl3w4iMas70Owsq`, version `38f32a65-5c5e-456c-b565-893d197fc7e6`, 13 nodes.
- Current draft version `72c9deb5-fc0b-44de-b9d5-60c51aa0511d`, 15 nodes. This draft is divergent: it adds Product/Service validators but also changes the upsert URL/body. Do not publish it wholesale.
- Both versions have a separate 3-node manual component: `When clicking ‘Execute workflow’ → HTTP Request (PUT creates products collection) → Get row(s) in sheet`. No edge from the sheet reader to processing.
- Search callers: Product Lookup `Sos2bwKzNFh1Bnoq` calls `/webhook/product-search` with `mode=search` but leaves domain/collection to downstream logic; Service Lookup `gONgzHHGqdCHDDge` calls `/webhook/service-search` with fixed `domain=service`.
- Generic UUID `Webhook` (`041989bd-549c-4673-a845-88b9c12f4a87`) is configured on both Product Indexer and inactive Service Indexer `mEad1xwhDxR63Mmg`. The complete caller/source/auth contract for this endpoint remains unverified.

## Proposed graph, by path

### A. Product query (search-only)

`Product Search Webhook`
→ `Validate Product Search Request`
→ `Default Data Loader1`
→ `HTTP Gemini` + `Merge`
→ `Product Operation Switch` output `search`
→ `HTTP Qdrant Product Search`
→ `Parse Product Search Results`
→ webhook responds with the last node result.

The validator must set server-side route intent `mode=search`, `domain=product`, `collection=products`, require a non-empty query, validate filter object shape, and ignore/reject caller attempts to override domain/collection/mode. Do not infer Product route identity from `lookup_type`.

### B. Service query (search-only)

`Service Search Webhook`
→ `Validate Service Search Request`
→ `Default Data Loader1`
→ same embedding/Merge path
→ `Product Operation Switch` output `search`
→ `HTTP Qdrant Product Search` with collection fixed to `services`
→ `Parse Product Search Results` (must produce the established service result envelope)
→ webhook responds with the last node result.

The validator must bind `domain=service`, `collection=services` and `mode=search` from this route, irrespective of caller-provided `lookup_type`. Search route output must never select `operation=index`.

### C. Manual product ingestion (trusted source only)

`When clicking ‘Execute workflow’`
→ `HTTP Request` (existing collection setup step)
→ `Get row(s) in sheet`
→ **new `Prepare Product Ingestion Payload` node**
→ `Default Data Loader1`
→ `HTTP Gemini` + `Merge`
→ `Product Operation Switch` output `index`
→ `HTTP Qdrant1`.

The new preparation node must be the only source for setting `mode=index` for this route; the source ID / provenance and record-ID/text requirements must be bounded and server-side. It must not simply copy a caller-controlled `ingestion_authorized` field. The existing HTTP collection-create step is a side effect and must not be invoked during this structural pass.

This connection is a **proposal**, not a safe one-line wire. Before editing, confirm the current node contracts and upsert body. The active upsert body is hard-coded to the product collection, whereas the divergent draft uses a dynamic collection and service-aware body. For the current product-sheet branch, keep it product-only; do not silently expand it to Service ingestion.

### D. Generic UUID webhook — blocked pending owner/source decision

Do **not** leave `Webhook` directly connected to the shared Loader. Active Loader code defaults missing/unknown mode into the index branch, and the endpoint's caller set/source authentication has not been established. The UUID path also overlaps the inactive Service Indexer.

For a future candidate, choose exactly one of these only after the owner/source is confirmed:
1. remove this generic endpoint from the release candidate and preserve ingestion solely through the explicit manual/trusted route; or
2. route it through an independently authenticated, server-side source allowlist guard, with the unique endpoint path confirmed and explicit authorization of ingestion. Until then, reject it by default and do not publish the path as a usable ingestion endpoint.

Do not guess the caller, mint an authorization field in the request body, or activate Service Indexer to resolve the duplicate path.

## Node connection/layout actions after fresh read-back

1. Verify current saved versions, node names, incoming/outgoing connections and all expressions that reference these node names.
2. Add/repair only the reviewed candidate connections above. Keep the three entry roots independent and labelled; they are different routes, not one combined trigger.
3. Make the Search and Index outputs explicit and keep the Index output reachable only from the authorized ingestion-preparation route. The query validators should not feed an index-capable generic route.
4. Place nodes left-to-right by route → validator/preparer → loader/embedding → switch → Qdrant/parse result. Use groups for Product Search, Service Search, Product Ingestion and Quarantined Generic Webhook. Keep names that are expression-referenced unchanged until all expressions have been inventoried.
5. Re-read and diff the draft graph only. No test, webhook, HTTP, embedding or Qdrant call. Leave active and draft unpublished/unchanged until the user reviews the final issue list.

## Remaining release blockers to report to the user

- Header Auth is configured on the T-420 candidate, but the saved snapshot has no credential bound.
- The active Product Indexer has no configured webhook auth field in its recorded snapshot; actual proxy/network ACLs are unknown.
- Active/draft graphs and upsert behavior diverge; the draft must not be published wholesale.
- Generic UUID path has unverified caller/authorization and collides with inactive Service Indexer.
- The product-sheet manual route stops before ingestion processing.
- Exact Persian/Arabic-Indic product ID filtering and mode fallback differ between active and draft code.
- No live endpoint, retrieval or persistence proof is authorized during structure preparation.

## Related records

- [Static Workflow Graph Audit](WORKFLOW_GRAPH_AUDIT_2026-10-28.md)
- [T-413 Product Indexer audit](phase-specification/65_T413_PRODUCT_INDEXER_ACTIVE_DRAFT_AUDIT_2026-10-27.md)
- [T-415 route topology](phase-specification/67_T415_INDEXER_ROUTE_TOPOLOGY_AUDIT_2026-10-27.md)
- [T-420 route candidate snapshot](backups/t420_authenticated_search_route_nodes_2026-10-28.json)
