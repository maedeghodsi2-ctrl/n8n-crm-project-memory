# Qdrant Tenant Isolation + Exact Technical Attribute Contract — 2026-11-07

## Purpose

Combine T-491 (multi-business data isolation) and T-492 (exact technical specification retrieval) into one indexing/search contract so the active Product Indexer is not reworked or reindexed twice.

This is a design and candidate contract only. No active workflow, Google Sheet, Qdrant collection, point, or customer data was changed.

## 1. Qdrant multitenancy decision

### Recommended baseline

Use the shared `products` and `services` collections with strict payload-based tenant partitioning for the long tail of small/similar businesses:

- Every point carries a top-level `Business_ID` tenant field.
- Create a Qdrant keyword payload index for `Business_ID` with `is_tenant=true`.
- Every Search, Query, Scroll, recommendation lookup, point update/upsert selection, and delete path must enforce the trusted `Business_ID` scope.
- The trusted Business_ID is injected from the authenticated provider/business routing context after business resolution. It must never be accepted from customer text or trusted to an LLM-generated query object.
- Missing or unresolved Business_ID is a fail-closed routing error; never issue an unscoped shared-collection query.
- The tenant index improves locality/performance, but it is not an authorization boundary. The application must enforce the tenant filter on every operation and keep Qdrant behind the trusted application path.

This is the Qdrant-recommended partition-by-payload approach for many small, similarly sized tenants. Dedicated user-defined shards are a later scale option for a smaller number of large tenants. A collection per tenant is not the default because collections carry operational/resource overhead.

### Point identity

Current Product Indexer uses raw Product_ID or Service_ID as the Qdrant point ID. This is unsafe if different businesses can reuse the same source ID in a shared collection.

New identity contract:
- Preserve source record ID as payload, e.g. `metadata.Product_ID` or `metadata.Service_ID`.
- Qdrant point ID must be a stable UUID scoped to the composite identity:
  `Business_ID + Domain + Source_Record_ID`.
- Do not use the raw numeric Product_ID/Service_ID as a shared-collection point ID.
- Resolve the deterministic UUID strategy in the implementation candidate. Acceptable approaches include a deterministic namespaced UUID generator or a persistent identity-mapping table; it must be stable across reindex/upsert and must be tested for cross-tenant collisions.
- Same Business_ID + Domain + Source_Record_ID must always resolve to the same point ID; the same Source_Record_ID in another Business_ID must resolve to a different point ID.

Qdrant supports unsigned 64-bit integer and UUID point IDs. A plain composite string is not a valid point ID; keep composite identity as the deterministic UUID input or mapping key.

## 2. Generic exact technical-attribute contract

Avoid hard-coding automotive oil viscosity as a universal product field. Add an extensible attribute projection driven by Business_Config_Master:

```json
{
  "technical_attributes": {
    "viscosity_grade": "5W30"
  },
  "technical_attribute_provenance": {
    "viscosity_grade": {
      "status": "derived_exact",
      "source_fields": ["Name", "Description"],
      "normalizer": "oil-viscosity-grade/1"
    }
  }
}
```

Rules:
- Explicit configured source fields take precedence over derived extraction.
- Domain/business configuration defines exact attribute key, applicable categories, source fields, extraction and normalization rule.
- Extract only deterministic values. No model-generated guessing at indexing time.
- If no value is found, mark the attribute as `unknown`; if distinct candidate values conflict, mark it `ambiguous`. Neither counts as an exact match.
- Preserve original Name/Description/source data and provenance.
- For Service, existing `Specification` remains a source-compatible input, normalized into the corresponding technical attribute. Existing payload field may be retained during migration.
- Product Search with an explicit exact attribute must filter on the normalized stored attribute. Do not silently fall back to semantic matches when exact matches are absent.
- Requests without an explicit exact attribute retain the existing semantic search behavior.
- Explicit multi-value comparisons retain all explicitly requested values and do not collapse to one value.

## 3. Proposed Qdrant payload projection

Example (field paths are candidate names; validate against the installed Qdrant version and payload indexes before implementation):

```json
{
  "Business_ID": "A001",
  "Source_Domain": "product",
  "Source_Record_ID": 1001,
  "metadata": {
    "Product_ID": 1001,
    "Name": "روغن سنتتیک مخصوص پژو 5W30 206",
    "Category": "روغن موتور",
    "Car": "پژو 206",
    "Brand": "توتال",
    "Price": 1400000,
    "Inventory": 15,
    "Description": "روغن سنتتیک مناسب پژو 206 با گرید 5W30"
  },
  "technical_attributes": {
    "viscosity_grade": "5W30"
  },
  "technical_attribute_provenance": {
    "viscosity_grade": {
      "status": "derived_exact",
      "source_fields": ["Name", "Description"]
    }
  }
}
```

Example retrieval conditions:
- Every product search: `Business_ID = trusted_business_id` AND applicable structured filters (Car, Category, etc.).
- Exact 5W30 request: additionally `technical_attributes.viscosity_grade = 5W30`.
- Service exact request: same tenant condition plus its normalized technical-attribute condition.
- CRM Lookup remains scoped by both Business_ID and User_ID when the underlying workbook/table is shared.

The exact nested payload path and its keyword payload index are implementation-candidate decisions, not yet deployed.

## 4. Why derive the current product attribute instead of adding a sheet column now

Read-only actual source audit (executions 4433–4434) found:
- Workbook `Bale_CRM_Test`, tab `product`, 20 rows.
- Columns: `Product_ID, Name, Category, Price, Inventory, Brand, Car, Description`.
- No explicit Specification, Grade, Viscosity, or Technical_Specification column.
- Nine oil products have one exact grade derivable from Name/Description: 3 × 5W30, 5 × 10W40, 1 × 5W40.
- The other eleven records are filters, batteries, and brake pads; viscosity grade is not applicable.

For this dataset, a controlled index-time extractor can populate the new attribute without requiring a new source-sheet column. For another business/domain, configuration must define the relevant attribute and extractor or supply an explicit source field.

## 5. Safe migration plan

Do not mutate the current shared collections in place while old points have no tenant key.

Candidate rollout:
1. Confirm actual Qdrant version, collection configuration, vector dimension and payload-index capabilities.
2. Build isolated/versioned shared collections (e.g. `products_v2`, `services_v2`) with Business_ID tenant payload index and required exact-attribute indexes.
3. Reindex all businesses with stable tenant-scoped UUID point IDs and technical attributes; do not write v2 points to the current production collections during candidate testing.
4. Validate per-tenant source counts, point counts, duplicate identities, exact-attribute coverage, and payload field indexes.
5. Run cross-tenant positive and negative tests: same Product_ID in two tenants, query both tenants, missing Business_ID, attempted spoofed Business_ID, cross-tenant update/delete.
6. Run T-492 exact 5W30/5W40/10W40, explicit multi-grade, unknown/ambiguous, and no-exact-match tests within each tenant.
7. Only after full candidate PASS, switch the gateway/search route atomically to v2 while retaining old collections for rollback.
8. Keep the old collections and workflow version unchanged until post-switch count and retrieval verification passes.

## 6. Acceptance matrix for combined T-491 + T-492 candidate

Tenant safety:
- Same source Product_ID in Business A and Business B generates distinct stable point IDs.
- Business A search returns only A payloads; Business B search returns only B payloads.
- Missing/unresolved Business_ID blocks search, scroll, update, and delete.
- Customer/LLM-supplied Business_ID cannot override trusted routing context.
- Upsert for B cannot overwrite A's point even when source IDs are equal.
- Delete/update operations include tenant scope; cross-tenant mutation returns zero affected points.
- Same tenant/domain/source ID is idempotent across repeated indexing.

Exact attributes:
- Current 5W30 Product search returns only 1001 and 1006.
- 5W40 returns only 1005; 10W40 returns only 1004 for Peugeot 206 motor oil.
- Explicit 5W30 + 5W40 comparison returns only the requested grades.
- Missing/ambiguous attributes are never marked as exact matches.
- No exact match (e.g. 0W20) returns an explicit no-exact-match outcome, without semantic fallback.
- No-specification requests preserve semantic behavior.
- Service exact filter returns only Service_ID 2001 for 5W30.
- Every evidence record and final Guard cites the correct tenant and source record IDs.

Operational:
- Upsert is idempotent and write ordering/version semantics are proven.
- Reindex is complete, repeatable and rollback-safe.
- No cross-tenant evidence enters the response system.

## 7. Current evidence and remaining gaps

T-492 candidate evidence:
- Synthetic exact-attribute contract: 16/16 PASS_CANDIDATE (Execution 4421).
- Product live Qdrant read + exact post-filter: PASS_CANDIDATE (4426, 4429).
- Service live Qdrant exact filter: PASS_CANDIDATE (4430).
- Product filtered collection census: complete; 4/4 points (4431).
- Product live Qdrant grade matrix: 5/5 PASS_CANDIDATE (4432).
- Product source schema and all-20-row attribute audit: PASS (4433–4434).

T-491 remains FAIL/OPEN:
- No tenant-aware payload/point-ID implementation is deployed.
- Current shared points lack Business_ID; current raw Product_ID/Service_ID IDs can collide across tenants.
- No cross-tenant Qdrant test collection or dual-tenant live read/write test has been run.
- Live Qdrant was confirmed as 1.18.2; both existing collections are 3072/Cosine, green, but have empty payload schemas and no Business_ID index (read-only executions 4435 and 4442).

No active workflow, Qdrant collection/point, Google Sheet cell, CRM record, or customer message was changed during this design work. Main `bale_crm 2` remains inactive. Final release gate remains T-499.

## Official Qdrant references

- Multitenancy: https://qdrant.tech/documentation/manage-data/multitenancy/
- Choose a multitenancy design: https://qdrant.tech/documentation/deploy-and-scale/multitenant-search/
- Points and supported point IDs: https://qdrant.tech/documentation/manage-data/points/
- Payload and payload indexes: https://qdrant.tech/documentation/manage-data/payload/


## 8. Live environment and isolated projection candidate evidence — 2026-11-07

Live Qdrant:
- Version 1.18.2; existing products=20 points, services=50 points.
- Both existing collections are green, 3072-dimensional Cosine, but both payload schemas remain empty.
- No existing production payload indexes or points were changed.

Candidate evidence:
- Execution 4437: 12/12 PASS_CANDIDATE on two isolated synthetic tenant collections.
- Execution 4438: 4/4 independent read-back checks; both Business_ID indexes are keyword with is_tenant=true, and both nested viscosity indexes are keyword.
- Execution 4439: both temporary collections removed.
- Execution 4440: 20/20 PASS_CANDIDATE for a source-shaped Product projection using all 20 read-only Product Sheet row values plus synthetic edge cases; actual Qdrant writes/searches occurred only in the temporary projection collection.
- Execution 4441: temporary Product projection collection removed.
- Execution 4442: post-cleanup GET-only read-back; original products/services point counts remained 20/50 and payload schemas remained empty.

Candidate Product projection contract:
- Trusted Business_ID is resolved separately from source/request data. The candidate used trusted A001 and ignored a request-body BIZ_B_TEST spoof.
- Field rules are configured under the candidate-only `domain_configs.technical_specs.attributes.product[]`: `key`, `applicable_categories`, `explicit_source_fields`, `derived_source_fields`, `extractor_id`, `normalizer_id`, `strict_search`.
- Explicit configured source values take priority over derived values in Name/Description.
- If derived values disagree, classify `ambiguous`; if none exists in an applicable category, classify `unknown`; neither gets a queryable exact attribute.
- Non-applicable categories receive `not_applicable`, not a fabricated grade.
- Every projected point receives tenant-scoped UUIDv5 identity over `Business_ID + Domain + Source_Record_ID`.
- Every exact query plan requires trusted Business_ID plus requested exact attribute and other structured filters; missing tenant and query/filter conflicts fail closed.

Candidate proof does not mean production integration:
- Current live `Business_Config_Master` does not yet define the candidate attribute extractor.
- Active Product Indexer still uses raw Product_ID/Service_ID point IDs and does not insert Business_ID or product exact technical attributes.
- Its Product ingestion webhook still lacks the tested trusted-tenant boundary.
- Main execution 4412's Product Query Builder output omitted the requested Specification filter.
- The actual Service exact search was previously candidate-tested (4430) and Service payload already has a Specification field, but tenant-safe production integration is still absent.

## 9. Remaining work before T-491/T-492 can close

1. Identify the trusted authenticated/business-scoped source for Product Indexer ingestion; do not accept Business_ID from a request body or model output.
2. Build an isolated copy of the actual Product Indexer workflow graph and wire this projection into its real ingestion/search nodes, targeting a versioned temporary collection only.
3. Add the same tenant context and normalized exact-attribute contract to Service ingestion/search while preserving explicit Service Specification.
4. Test update/delete scope, duplicate upsert idempotency, simultaneous writes/version order and replay/reindex behavior.
5. Integrate the actual Main Product/Service Query Builder outputs with deterministic exact-attribute normalization and run full isolated Main regression.
6. Do not edit current `products`/`services`, the active Product Indexer or Main before the integrated candidate passes and rollback is planned.


## 10. Actual Gemini → Qdrant projection candidate (Execution 4491, 2026-11-08)

- A 23-node inactive/manual candidate used the existing Google Gemini credential for 21 actual 3072-dimensional embeddings (20 source rows plus one synthetic second-tenant duplicate).
- Qdrant stored 21 UUIDv5 points in a temporary collection with Business_ID keyword/is_tenant=true and exact viscosity-grade keyword indexes.
- Replay upsert kept point count at 21; exact search 5/5; A/B tenant scroll 20/1; scoped delete of A001/1001 preserved BIZ_B_TEST/1001.
- Candidate assertions 10/10 PASS_CANDIDATE; temporary collection removed; post-run GET audit 4502 confirms products=20/services=50 unchanged.
- This does not prove live webhook auth or active Product Indexer/Main integration. Live production collections remain without tenant index.
- Full execution detail: `T491_T492_PRODUCT_INDEX_PROJECTION_CANDIDATE_RESULTS_2026-11-07.md`.



## 11. Actual Service source + Gemini/Qdrant candidate (Execution 4504, 2026-11-08)

- Read-only Service source audit 4503 confirms 50 rows and an explicit `Specification` column. Values include 5W30, 10W40, Ah ratings, brake positions, استاندارد and blanks. The generic service contract preserves this literal exact source field; it must not rename every value to viscosity grade.
- Inactive/manual candidate `UL4lYU1r5HlSncFR` used the real Services Sheet read, existing Gemini credential, 51 Gemini 3072-dimensional embeddings and a temporary Qdrant collection.
- Qdrant payload indexes: Business_ID keyword/is_tenant=true and metadata.Specification keyword.
- Execution 4504 passed 10/10: same Service_ID in A/B gets different UUIDv5; replay upsert remains 51 points; exact matrix 5/5 (A 206 5W30=2001; A 207 5W30=2003; A 206 10W40=2002; 0W20 empty; B duplicate 2001 returns B only); A/B scroll 50/1; A-scoped delete preserves B.
- Temporary collection deleted; post-cleanup GET audit 4505 confirms original products=20/services=50 remain unchanged.
- This remains a manual-only candidate, not a live authenticated webhook or Service Indexer/Main patch. Tenant auth and active integration remain release blockers.
- Full report: `T492_SERVICE_INDEXER_GEMINI_QDRANT_CANDIDATE_2026-11-08.md`.

