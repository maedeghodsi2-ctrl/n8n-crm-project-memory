# Qdrant environment read-only audit — T-491/T-492 — 2026-11-07

## Execution evidence

- Diagnostic workflow: `CRM T-491/T-492 Qdrant Environment Audit — Read Only`
- Workflow ID: `mO18aOaWZ8pNAcji`
- Version: `0dabfb32-d857-4745-b143-44738f4d3b7a`
- Node count: 6
- Active state: inactive; `activeVersionId=null`
- Execution: `4435` — SUCCESS, 2026-11-07T22:08:09.452Z to 22:08:11.978Z
- The workflow issued only four GET requests to Qdrant. It contains no POST/PUT/PATCH/DELETE operation and no indexing or write node.

## Live Qdrant results

- Version: `1.18.2`
- Commit: `44ad62f8cd69642be5afa6441612525e24a0d063`
- Collections: `products`, `services`
- Both collections:
  - Status: green; optimizer status: ok
  - Vector size: 3072
  - Distance: Cosine
  - Shard count: 1
  - Replication factor: 1
  - On-disk payload: true
  - Payload schema: empty object
  - No `Business_ID` payload index.
- `products`: 20 points, 4 segments.
- `services`: 50 points, 4 segments.
- Qdrant reported `indexed_vectors_count=0` in the collection-info response. This field is preserved as raw diagnostic metadata; it is not interpreted as proof that vectors are absent because prior embedding/search queries already succeeded.

## T-491 interpretation

- The live collection configuration confirms that tenant-aware payload indexes are not configured.
- The live Product Indexer code also still writes raw Product_ID/Service_ID as point IDs and does not attach top-level Business_ID; search filters likewise do not enforce tenant scope.
- The two existing shared collections were not modified.
- Qdrant 1.18.2 supports tenant-aware keyword payload indexes. Official Qdrant documentation states that `is_tenant` is available since v1.11.0 and that a tenant field should be used as a keyword payload index:
  - https://qdrant.tech/documentation/manage-data/multitenancy/
  - https://qdrant.tech/documentation/manage-data/indexing/

## Next candidate work

1. Create isolated test collections (not `products` or `services`) with 3072-dimension Cosine vectors.
2. Create tenant keyword index (`Business_ID`, `is_tenant=true`) and exact technical-attribute index before inserting synthetic points.
3. Test stable UUID point identity for `Business_ID + Domain + Source_Record_ID`.
4. Test cross-tenant duplicate source IDs, exact technical-attribute filtering, missing/spoofed tenant context, and tenant-scoped mutations.
5. Only after candidate acceptance, plan versioned production collections and controlled reindex. Do not edit the active Product Indexer or current collections during candidate testing.

## Safety / state

- `Product Indexer` remains active as it was before this diagnostic.
- `bale_crm 2`, Phase 4 Main, Recovery Worker and Inspector remain inactive.
- No existing collection, point, source Sheet, CRM record, customer state, or provider route was written.
