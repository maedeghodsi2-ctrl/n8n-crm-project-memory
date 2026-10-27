# T-417 — Active-Based Product/Service Search Route Candidate

**Date:** 2026-10-27  
**Status:** PASS_SCOPED_N8N_WEBHOOK_ROUTE_POLICY_NO_IO  
**Accepted executions:** 3363 (product, 18/18) and 3364 (service, 15/15)

## Candidate workflow

- Workflow: [CRM T-417 Active-Based Search Route Candidate — No I/O](https://desktop-60tp8ff.tail10f800.ts.net/workflow/7AhfVC7Cow8n818j)
- ID: `7AhfVC7Cow8n818j`; final version: `e573275d-b4bb-4ef0-bb75-df5cdd294fca`.
- Four nodes: two candidate webhook triggers (`crm-candidate-v1-product-search`, `crm-candidate-v1-service-search`) and one policy Code node behind each.
- Post-run read-back: `active=false`, `activeVersionId=null`, four nodes, no credentials, no HTTP/Qdrant/Sheets/child/sender nodes. No live webhook request, Indexer call or Qdrant operation was made.

## Regression results

**33/33 cases PASS** in two manual n8n executions with synthetic pinned inputs. Each output was checked for expected allow/block state and reason, route-fixed domain/collection, expected query/filter transformation where applicable, and explicit `externalIO=false` / `qdrantWrite=false`.

Product route — Execution 3363 (2026-10-27 21:10:13.016Z): 18/18 cases:
- Valid query, Persian/Arabic-Indic numeric IDs, preserved nonnumeric string ID, and numeric/range aliases.
- Fail-closed behavior for missing mode, `mode=index`, conflicting mode/operation, domain/collection override, empty query, array filters, object IDs, conflicting ID aliases, unknown fields, object-valued exact filters, invalid numeric values and unknown range keys.

Service route — Execution 3364 (2026-10-27 21:10:43.696Z): 15/15 cases:
- Valid query, Persian/Arabic-Indic numeric IDs and preserved nonnumeric string ID.
- Fail-closed behavior for the same route/mode overrides, malformed filters, object IDs, conflicting aliases, unknown fields and object-valued exact fields.

The T-417 candidate was updated only after a read-back confirmed it was inactive/unpublished. The patch normalizes numeric ID digits, rejects malformed IDs and conflicting ID aliases, and validates domain-supported filter fields and numeric/range values before returning `route_status=ready`.

## Release boundaries

1. **Do not activate/publish this candidate yet.** Its webhook authentication is currently `none`; the workflow is inactive and did not expose the paths during testing. Choose and configure an approved authentication/source policy before publication.
2. T-417 has no embedding, HTTP or Qdrant nodes. It proves only route-binding and input-contract behavior, not end-to-end retrieval or the returned answer.
3. T-417 uses new candidate route paths and does not alter the existing active Product Indexer or its webhook routes. The existing Indexer remains subject to T-413's release blocker until a reviewed active-based integration change is approved.
4. Keep ingestion separate. Search-only routes must never reach `HTTP Qdrant1` / upsert, and the current divergent Product Indexer draft must not be published wholesale.

## Reproducible evidence

- Exact Code-node source snapshot: [tests/t417_active_based_search_route_nodes.js](../tests/t417_active_based_search_route_nodes.js)
- Structured report: [backups/t417_active_based_search_route_candidate_2026-10-27.json](../backups/t417_active_based_search_route_candidate_2026-10-27.json)
- Related route-contract model T-416N: workflow `msByZYHUYfajv6HI`, Execution 3329, 14/14 cases and 28/28 assertions PASS.
- Related broader policy contract T-414: [spec 66](66_T414_INDEXER_ROUTE_POLICY_CANDIDATE_2026-10-27.md), Execution 3284, 18/18 cases and 36/36 assertions PASS.

## Remaining Indexer gate

Build and inspect a complete active-based processing candidate that consumes this normalized output and the exact current active loader, prove it selects the search branch only, and provide read-after-write-free search-path evidence before any separate authentication/publication decision. No index mode or external I/O is permitted during answer-system testing.
