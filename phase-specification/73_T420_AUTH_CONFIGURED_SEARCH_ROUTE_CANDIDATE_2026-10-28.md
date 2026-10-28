# T-420 — Auth-Configured Search Route Candidate (No I/O)

**Date:** 2026-10-28  
**Status:** `PASS_SCOPED_N8N_ROUTE_GRAPH_WITH_AUTH_CREDENTIAL_BLOCKER`  
**Workflow:** [CRM T-420 Authenticated Search Route Candidate — No I/O](https://desktop-60tp8ff.tail10f800.ts.net/workflow/43exUcsOdxr8DDYT)  
**Accepted manual-run executions:** 3393–3397

## Read-back configuration

- Candidate ID `43exUcsOdxr8DDYT`; version `a20a398a-56a6-4aa8-b378-544c094a9fed`; 9 nodes; inactive/unpublished after tests; no active version.
- Separate Product and Service POST route paths are `crm-candidate-v3-auth-product-search` and `crm-candidate-v3-auth-service-search`.
- Both Webhook nodes are configured for `authentication=headerAuth`.
- **Credential binding is missing on both nodes.** The Workflow SDK credential placeholders did not appear in n8n read-back. Therefore the header-authentication mechanism is only configured at node level; it is not operationally proven and must not be described as a secured, ready endpoint. No real secret was fabricated or added.
- The existing generic UUID ingestion webhook was deliberately not copied. The active Product Indexer's UUID path and an inactive Service Indexer share a configured path; caller/source authorization and path uniqueness remain unresolved.

## Executions

| Execution | Scope | Result |
|---|---|---|
| 3393 | Explicit synthetic `operation=index` probe | Only Index Block Sentinel ran; `indexWriteExecuted=false`, `qdrantWrite=false` |
| 3394 | Product valid search + index attempt | Valid product request reached Search Sentinel; index attempt blocked before Switch |
| 3395 | Service valid search + index attempt | Valid service request reached Search Sentinel; index attempt blocked before Switch |
| 3396 | Product route with service domain | Blocked with `domain_mismatch` before Switch |
| 3397 | Service route with product domain | Blocked with `domain_mismatch` before Switch |

The candidate graph uses the T-418 hardened product/service validator code and the T-419 real n8n Switch, but sends only to in-memory sentinels. **Five manual executions verified seven scenario checks.** No HTTP request to a webhook was sent. Consequently, these runs do not test header credentials or real network authentication.

## Safety read-back

The graph has no HTTP, embedding, Qdrant, Google Sheets, CRM, Execute Workflow or sender node. The post-run read-back remained `active=false`, `activeVersionId=null`, 9 nodes. No main workflow or active Product Indexer was executed or modified.

## Release decision

**Not publishable.** Before activation, an authorized owner must provision and attach separate approved Header Auth credentials to the candidate routes, and an isolated endpoint-level test must demonstrate unauthenticated requests are rejected while authorized test requests reach only the correct search sentinel. That test must use a non-production route and no Qdrant connection. Do not reuse body-supplied `auth` or `source_id` fields as authentication. Generic ingestion remains excluded until its real caller/source is approved and its route collision is resolved.

The current active Product Indexer and its divergent draft are unchanged; do not publish the existing 15-node draft wholesale. Main `bale_crm 2` remains inactive/unpublished.
