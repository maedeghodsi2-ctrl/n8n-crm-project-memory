# T-491/T-492 Actual Service Indexer-compatible Gemini → Qdrant candidate — 2026-11-08

## Summary

- Read-only Service source audit: Execution **4503**, 50 rows, explicit `Specification` column present.
- Actual Service projection candidate: workflow `UL4lYU1r5HlSncFR`, version `264b19cc-f012-4501-893f-8a282564a740`, 24 nodes, inactive/manual-only.
- Candidate execution **4504: 10/10 PASS_CANDIDATE**.
- Used 50 actual source Service rows plus one synthetic duplicate Service_ID=2001 in BIZ_B_TEST; 51 real Gemini embedding calls, each 3072 dimensions.
- Temporary Service Qdrant collection deleted and read-back verified.
- Post-run read-only Qdrant audit **4505** confirms original collections unchanged: products=20, services=50, both green, vector 3072/Cosine and payload schema empty.

## 1. Actual Services source audit — Execution 4503

Workbook: `Bale_CRM_Test`; tab: `Services`.

Columns:
`Service_ID, Name, Category, Car, Related_Product, Brand, Specification, Price, Duration, Availability, Description`.

The source has 50 rows. Exact `Specification` distribution:
- 5W30: 2.
- 10W40: 3.
- Blank: 6.
- 55Ah: 2.
- 50Ah: 1.
- 66Ah: 1.
- جلو: 3.
- عقب: 2.
- استاندارد: 30.

Actual matching records:
- Service_ID 2001: oil-change service, Peugeot 206, Related_Product=روغن موتور, Specification=5W30, Duration=30 minutes, Availability=موجود.
- Service_ID 2003: oil-change service, Peugeot 207, Related_Product=روغن موتور, Specification=5W30, Duration=30 minutes, Availability=موجود.
- Service_ID 2002: Peugeot 206 oil-change service with 10W40 (confirmed by the exact Qdrant candidate search).

**Schema conclusion:** Service Specification is an explicit, heterogeneous technical field. Do not hard-code it as viscosity for every service/business. Preserve the literal source value and index it as an exact keyword. Product's inferred attribute remains a separate configurable projection (`viscosity_grade`).

## 2. Candidate path and live embeddings

Workflow `UL4lYU1r5HlSncFR`:
- Manual trigger, inactive/unpublished.
- Read-only Google Sheets read of the actual Services tab, using the existing Google Sheets credential.
- Test-only trusted A001 binding; no Business_ID was read from request/body.
- Added one synthetic B-tenant duplicate of Service_ID=2001 to test cross-tenant identity.
- Called the existing Google Gemini `embedContent` API for 51 rows, producing 3072-dimensional vectors.
- Created only `services_t491_t492_gemini_20261108_1100`, with:
  - `Business_ID`: keyword index, `is_tenant=true`.
  - `metadata.Specification`: keyword index.
- Generated tenant-scoped UUIDv5 IDs from `Business_ID + service + Service_ID`.
- Upserted 51 points, then replayed the same points. Qdrant still reported 51 points.

## 3. Exact search matrix — 5/5 PASS

All searches used the exact tenant + Car + Category + Related_Product + Specification filter:
1. A001 / Peugeot 206 / 5W30 → Service_ID 2001 only.
2. A001 / Peugeot 207 / 5W30 → Service_ID 2003 only.
3. A001 / Peugeot 206 / 10W40 → Service_ID 2002 only.
4. A001 / Peugeot 206 / 0W20 → zero results.
5. BIZ_B_TEST / Peugeot 206 / 10W40 → synthetic B tenant Service_ID 2001 only.

Other assertions:
- 51 embeddings, all length 3072.
- Business_ID payload index is keyword/is_tenant=true.
- Explicit Specification index is keyword.
- Upsert replay is idempotent (51 points after replay).
- Same Service_ID in A001 and BIZ_B_TEST has two different UUIDv5 IDs.
- Tenant A scroll: 50 A001 points only; tenant B scroll: one BIZ_B_TEST point only.
- Deleting A001 + Service_ID=2001 removed only A's record; B's same-ID record remained.
- Candidate verifier: **10/10 PASS_CANDIDATE**.

## 4. Cleanup and production safety

- Candidate cleanup deleted only `services_t491_t492_gemini_20261108_1100`.
- Final collection list: `phase4_business_knowledge`, `phase4_indexer_test`, `phase4_indexer_test_autocreate`, `phase4_metadata`, `products`, `services`.
- No Phase 4 collection was changed.
- Post-run GET-only audit 4505: products=20 and services=50 remain unchanged, both original payload schemas empty/no Business_ID index.
- No existing collection point, Google Sheet cell, CRM row, Customer_State row, customer message or live Indexer/Main workflow was changed.

## 5. Boundaries and release gates

This is an actual Google Sheets read + Gemini embedding + isolated Qdrant candidate, not a patch to the inactive Service Indexer or active Product Indexer. It uses a manual trigger and fixed test-only A001 tenant, so it does not prove authenticated Apps Script/Webhook ingress. The exact search path used a stored service vector with explicit structured filters; it is a filter/projection test, not a semantic recall benchmark.

- T-491: PARTIAL / RELEASE OPEN. Product and Service isolated projections, tenant UUIDs, Qdrant filters, upsert replay and scoped delete pass; trusted ingress and active integration remain open.
- T-492: PARTIAL CANDIDATE / RELEASE FAIL. Product and Service actual Gemini→Qdrant candidates pass independently; Main Query Builder and actual Indexer integration remain unchanged.
- Main `bale_crm 2` remains inactive; Product Indexer remains active/unchanged; Service Indexer remains inactive/unchanged.
- Final release remains T-499.

## Workflow backup

`workflow-backups/2026-11-08/t491-t492-service-gemini-qdrant-candidate.json` (2 workflows / 27 nodes).
