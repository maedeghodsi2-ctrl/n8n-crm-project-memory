# T-415 — Product Indexer Active/Draft Route Topology Audit

**Date:** 2026-10-27  
**Status:** PASS_SCOPED_READ_ONLY_ROUTE_TOPOLOGY_AUDIT  
**Scope:** Read-only inspection of the saved active and draft graphs. No workflow was run or changed.

## Current versions

- Product Indexer is active at version `38f32a65-5c5e-456c-b565-893d197fc7e6` (13 nodes).
- The current unsaved/pending draft version is `72c9deb5-fc0b-44de-b9d5-60c51aa0511d` (15 nodes).
- Do **not** publish the draft wholesale: it changes the upsert URL/body as well as adding query validators.

## Active webhook routes

| Node | POST path | Immediate downstream | Route validator before shared loader? |
|---|---|---|---|
| `Webhook` | `041989bd-549c-4673-a845-88b9c12f4a87` | `Default Data Loader1` | No |
| `Product Search Webhook` | `product-search` | `Default Data Loader1` | No |
| `Service Search Webhook` | `service-search` | `Default Data Loader1` | No |

The saved node parameters do not show an authentication setting on these webhook nodes. This is not proof of public reachability because external proxy/network restrictions were not inspected; it is a reason to require an explicit trusted-source/auth review before keeping an ingestion endpoint.

## Confirmed active-route risks

1. **Missing/unknown mode can reach the index branch.** The active loader uses `p.mode || p.operation || "index"`. Exact-source T-413 tests reproduced missing mode and an unsupported value selecting `operation=index`. The operation Switch then routes that result to `HTTP Qdrant1` (PUT points to the hard-coded products collection).
2. **Product and Service search lack active route guards.** Both search webhook nodes connect directly to the shared loader. An explicit mode is currently caller-controlled; the active loader itself has no immutable endpoint policy binding the route to product search or service search.
3. **Active/draft upsert behavior diverges.** The draft adds `Validate Product Search Request` and `Validate Service Search Request`, but still leaves the generic Webhook direct to the loader. Its loader also adds stricter mode checks/Unicode-ID normalization, while `HTTP Qdrant1` changes from a hard-coded products URL/body to a dynamic collection and service-aware payload. Publishing the full draft is therefore not a narrow safety patch.
4. **Manual ingestion branch needs reconciliation.** In the inspected active graph, `When clicking ‘Execute workflow’ → HTTP Request → Get row(s) in sheet` ends at the sheet-read node; there is no saved graph edge onward to `Default Data Loader1`. No inference is made about past node-level manual tests from this topology alone.

## Candidate-harness attempt

Two attempts to create a further route-binding harness failed SDK parsing before workflow creation. No workflow was created or modified by those attempts. The already accepted T-414 two-node policy harness remains the current candidate behavior evidence (Execution 3284, 18/18 cases and 36/36 assertions PASS), but it does not prove live Webhook routing.

## Next safe implementation gate

- Preserve the current active/draft separation.
- Resolve who is expected to call the generic `Webhook` and how that source is authenticated; do not silently break an existing ingestion caller or trust a caller-supplied `ingestion_authorized` field.
- Prepare an **active-based** candidate with route policy set by the server-side branch: product-search is search/product only, service-search is search/service only, and any upsert route requires explicit `mode=index`, trusted source authentication/allowlist, a validated record ID and a product/service-aware payload policy.
- Validate route wiring and negative cases in an isolated no-I/O candidate. Only after reviewing caller compatibility and the full active/candidate diff should a separate publication/release decision be considered.

Main `bale_crm 2` remains inactive/unpublished and unchanged. No Google Sheets cell read/write, webhook invocation, Qdrant read/write or Indexer execution occurred for T-415.

## Confirmed search-caller contract — read-only inspection of current main draft

The main `bale_crm 2` draft (version `2876a51e-a8f6-4a2e-ac2a-15fab14e4f51`, inactive/unpublished) contains Execute Workflow nodes referencing both lookup children. These call-node references were inspected read-only; neither child nor parent was executed.

- **Product Lookup** (`Sos2bwKzNFh1Bnoq`, draft version `8103260e-3bd0-4774-a788-7c78f00e6c32`, inactive standalone) posts to `/webhook/product-search` with `mode="search"`, query, filters, user_id and `lookup_type`. It does **not** send `domain` or `collection`. Its Prepare node copies `request.lookup_type`, defaulting to `product_search`.
- **Service Lookup** (`gONgzHHGqdCHDDge`, draft version `df20c840-dc83-423d-b5bf-d117ad75cdaf`, inactive standalone) posts to `/webhook/service-search` with `mode="search"`, `domain="service"`, query, filters, user_id and fixed `lookup_type="service_search"`.
- The active loader uses the requested domain when supplied; otherwise it chooses service if `lookup_type` begins with `service`, and product otherwise. Therefore the Product Search endpoint currently passes through a caller-controlled `lookup_type` that can influence which collection the shared loader selects. **The product endpoint should pin its domain to product based on server-side route identity, not trust `lookup_type`.**
- No credentials/auth parameters were found on these child HTTP Request nodes. This is not a conclusion about network ACLs; endpoint reachability was not tested.
- The same generic path `041989bd-549c-4673-a845-88b9c12f4a87` is configured on both active Product Indexer and inactive standalone Service Indexer (`mEad1xwhDxR63Mmg`). The latter remains inactive; do not activate it until the duplicate path is resolved.
- These are the known Product/Service search callers found from the main workflow reference. The generic ingestion webhook's full caller set and intended authentication contract remain **unverified**; a search-by-workflow-name is not proof that no other caller exists.



## Follow-up candidate — T-416 (local only)

T-416 ran a caller-shaped product/service route-binding contract locally: **19/19 cases, 38/38 assertions PASS**. It proves the candidate should ignore caller `lookup_type` when choosing the domain and should not trust authorization booleans in the request body. This is local synthetic evidence, not an n8n/Webhook runtime test; see [spec 68](68_T416_CALLER_ROUTE_BINDING_CANDIDATE_2026-10-27.md).
