# T-416 — Caller-Shaped Route-Binding Candidate

**Date:** 2026-10-27  
**Status:** PASS_SCOPED_LOCAL_SYNTHETIC_CALLER_ROUTE_BINDING  
**Result:** 19/19 cases PASS, 38/38 assertions PASS.

## Why this test exists

Current main workflow child references show that Product Lookup calls `/webhook/product-search` with `mode=search`, query, filters, user ID and an inherited `lookup_type`, but **without a domain field**. Service Lookup explicitly calls `/webhook/service-search` with `mode=search`, `domain=service` and `lookup_type=service_search`. The active Indexer must not allow a caller-supplied `lookup_type` to change which domain a server-defined endpoint searches.

## Result

The pure JavaScript contract candidate was executed with synthetic fixtures through `new Function(source)()`. All **19 cases / 38 assertions passed**:

- Product route stays `domain=product, collection=products` even when the payload's `lookup_type` says `service_search`; caller-provided route keys do not override server route policy.
- Service route stays `domain=service, collection=services` and rejects a product-domain override.
- Both query routes fail closed on missing/incorrect mode, `mode=index`, mode/operation conflict, missing query and caller domain/collection override.
- Persian and Arabic-Indic numeric record-ID filters normalize to the numeric payload ID.
- Generic ingestion requires explicit `mode=index`, separate trusted-server authentication and an allowlisted synthetic source; the caller cannot self-authorize by adding `auth=true` to the body.
- The “authorized ingestion” case produces only an in-memory envelope; every case reports `qdrantWrite=false`.

## Evidence boundary

Source: [`tests/t416_caller_route_binding_candidate.js`](../tests/t416_caller_route_binding_candidate.js). Structured result: [`backups/t416_caller_route_binding_local_2026-10-27.json`](../backups/t416_caller_route_binding_local_2026-10-27.json).

This is **local synthetic contract evidence only**, not n8n runtime evidence or a live Webhook test. Attempting to wrap the source in another n8n Code-only workflow failed SDK parsing before creation; no workflow was created or changed by that attempt. T-414 remains the latest accepted n8n runtime candidate (Execution 3284).

## What remains before any live patch

1. Build a narrowly scoped candidate from the **active** Indexer graph that hard-binds the actual route to product/service and makes search routes unable to select an upsert branch.
2. Identify the full caller and intended authentication/source contract for the generic UUID ingestion Webhook. It currently has no visible auth setting in its saved node parameters; external ACLs were not inspected.
3. Resolve the duplicate generic path also configured in the inactive Service Indexer.
4. Test the route boundaries in a no-I/O n8n harness, then compare the candidate's full graph against the active version. Do not publish the divergent draft.


## Follow-up n8n runtime evidence

The compact subset of these rules was also executed in a separate n8n Code-only harness: [T-416N spec 69](69_T416N_CALLER_ROUTE_BINDING_N8N_HARNESS_2026-10-27.md), Execution 3329, **14/14 cases and 28/28 assertions PASS**. This lifts the selected rules from local-only evidence to scoped n8n runtime contract evidence, but still does not test a live webhook or the active Indexer graph.
