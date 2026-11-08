# T-491/T-492 Product projection candidate results — 2026-11-07

## Summary

- Qdrant live environment audit: Qdrant **1.18.2**, vector size 3072/Cosine.
- Existing production collections: `products` = 20 points; `services` = 50 points. Both are green, but both have empty payload schema and no `Business_ID` index.
- Synthetic Qdrant tenant + exact-attribute candidate: Execution **4437**, 12/12 PASS_CANDIDATE; independent payload-index read-back **4438**, 4/4 PASS; exact temporary collections removed in **4439**.
- Product index projection candidate using 20 real read-only Product source rows plus synthetic edge cases: Execution **4440**, **20/20 PASS_CANDIDATE**.
- Projection collection cleanup: Execution **4441**, SUCCESS; final Qdrant collection read-back contains only `products` and `services`.
- Post-cleanup production collection audit: Execution **4442**, SUCCESS; same Qdrant version, same counts (20 / 50), both original payload schemas still empty.
- No production collection, active Indexer, Main workflow, Sheet row, CRM record, customer state, or provider route was changed.

## Actual source/config evidence

Main execution 4412 confirmed:
- `Identify Business` resolved the trusted business context to `A001`.
- `Build Business Profile` selected the active `Business_Config_Master` row for A001.
- Current `domain_configs.technical_specs` contains `retrieval: ["semantic"]`; no exact technical-attribute extractor definition is configured yet.
- Current `indexer_configs.product` carries `Product_ID` and metadata fields but no tenant key or exact technical attribute.

Read-only Product Sheet audit executions 4433–4434:
- `Bale_CRM_Test` → `product`, 20 actual rows.
- Source columns: `Product_ID, Name, Category, Price, Inventory, Brand, Car, Description`; no Specification/Grade/Viscosity column.
- 9 oil rows have one exact grade in Name/Description: 3 × 5W30, 5 × 10W40, 1 × 5W40. 11 non-oil rows have no oil-viscosity attribute.
- The projection candidate used those 20 row values in a test fixture, excluding Price/Inventory, then added synthetic-only edge cases.

## Execution 4435 / 4442 — Qdrant environment audit

- Qdrant 1.18.2, commit `44ad62f8cd69642be5afa6441612525e24a0d063`.
- `products`: 20 points, vector 3072/Cosine, green, no payload indexes.
- `services`: 50 points, vector 3072/Cosine, green, no payload indexes.
- No Business_ID index in either live collection.
- Audit used GET only. Execution 4442 repeated the same values after temporary test cleanup.

## Execution 4437 — isolated synthetic tenant + exact attribute Qdrant test

- Candidate workflow: `fRahUBqNxik3zh46`, 15 nodes, inactive.
- Created two temporary collections, with 3072/Cosine vectors:
  - `products_t491_t492_synthetic_20261107`
  - `services_t491_t492_synthetic_20261107`
- Created four indexes: Business_ID keyword with `is_tenant=true` and nested `technical_attributes.viscosity_grade` keyword on both collections.
- Inserted only synthetic records with duplicated source IDs across BIZ_A_TEST / BIZ_B_TEST and exact/unknown/ambiguous technical grades.
- Execution 4437 passed 12/12 candidate assertions: stable tenant/domain UUIDv5 identity, distinct point IDs across tenants, four isolated exact Product/Service searches, unknown/ambiguous exclusion, and code-level missing/spoofed tenant controls.
- The tenant/spoof assertions were candidate-code assertions, not a live provider-ingress authentication test.

## Execution 4438 — persisted index read-back

Independent GET read-back passed 4/4:
- Product Business_ID payload index exists and reports `is_tenant=true`.
- Product exact viscosity index exists as keyword.
- Service Business_ID payload index exists and reports `is_tenant=true`.
- Service exact viscosity index exists as keyword.

## Execution 4439 — cleanup

- Both exact temporary collections deleted successfully.
- Qdrant collection list returned only `products` and `services`.

## Execution 4440 — Product Indexer projection candidate on actual source-shaped data

Candidate workflow:
- ID: `8aztzX0f0u0RLUNm`
- Version: `c7b946af-afd7-4602-8d3e-1e3424f39082`
- 14 nodes; manual-only; inactive.
- Temporary Collection: `products_t491_t492_projection_20261107` (deleted after test).
- Input: 20 actual Product rows from read-only execution 4433, without price/inventory, plus five synthetic Product edge cases and one same-ID record for BIZ_B_TEST.
- Candidate configuration shape: `domain_configs.technical_specs.attributes.product[]`, containing attribute key, applicable categories, explicit and derived source fields, extractor ID, normalizer ID and strict-search flag. This is a candidate configuration extension only; the live Sheet was not changed.
- Trusted A001 tenant is kept separate from the request body; request-supplied `Business_ID=BIZ_B_TEST` and request-supplied `viscosity_grade=10W40` were ignored for the A001 source record.

Execution 4440 passed **20/20**:
1. Business_ID is a keyword index with `is_tenant=true`.
2. Exact viscosity-grade nested keyword index exists.
3. All 20 source rows projected; 26 total points including synthetic controls.
4. All points carry a configured test tenant.
5. Request-supplied tenant spoof does not replace trusted A001.
6. Request-supplied attribute spoof does not replace the source grade.
7. Same Product_ID in A001 and BIZ_B_TEST generates distinct UUIDv5 IDs.
8. A001 + Peugeot 206 + motor_oil + exact 5W30 returns IDs 1001, 1006, 1100, 1101, 1102 only.
9. Explicit Specification=5W30 wins over conflicting text on synthetic ID 1100.
10. Persian digits normalize to 5W30 (1101).
11. Hyphenated 5W-30 normalizes to 5W30 (1102).
12. Exact 5W40 returns 1005 only.
13. Exact 10W40 for A001 returns 1004 only.
14. Same raw Product_ID=1001 in BIZ_B_TEST returns only that tenant's point.
15. Exact 0W20 returns no results; no semantic fallback.
16. Scroll for A001 returns 25/25 A001 points, no BIZ_B_TEST point.
17. Product 1099 is classified unknown and has no exact attribute.
18. Product 1098 is classified ambiguous and has no exact attribute.
19. Missing trusted tenant blocks search-plan construction.
20. Conflicting query specification vs model filter fails closed.

Result counts:
- A001 5W30: 5 records (the three additional IDs are explicit/format-normalization synthetic controls).
- A001 5W40: 1.
- A001 10W40: 1.
- BIZ_B_TEST 10W40: 1.
- A001 0W20: 0.
- A001 full scroll: 25.

Important limitation: Execution 4440 tested a source-shaped projection adapter and direct Qdrant reads/writes in an isolated collection. It did **not** execute the active Product Indexer's real webhook → Default Data Loader → Gemini → Qdrant graph, nor did it prove a trusted tenant credential/routing boundary on that live webhook.

## Execution 4441 — projection cleanup

- Deleted only `products_t491_t492_projection_20261107`.
- Post-delete collection list: `products`, `services` only.
- Cleanup verification: PASS.

## Final live state read-back

- `Product Indexer`: **active**, 13 nodes, version / activeVersionId still `9c2e7a59-cdc4-4436-a174-5b5c33d69055`.
- `bale_crm 2`: **inactive**, 70 nodes, version `1d12204a-7cb0-4a86-8ef3-930f0eda24bc`, activeVersionId null.
- All six new/related diagnostic candidates (`mO18aOaWZ8pNAcji`, `fRahUBqNxik3zh46`, `AiVYApH1f6cWoURE`, `0KDpLfgRJd7WCV4u`, `8aztzX0f0u0RLUNm`, `QzsC4ZO1q5RxX9ag`) are inactive with activeVersionId null.

## Gate status

### T-491 — PARTIAL / RELEASE OPEN
Qdrant 1.18.2 supports the required tenant index and isolated candidate searches prove filter behavior and tenant-scoped IDs. Not yet proven: live trusted-tenant sourcing on the actual Product Indexer webhook, real Indexer integration, tenant-scoped update/delete behavior, repeat upsert idempotence on the same tenant/domain/ID, simultaneous write ordering, and a full live gateway-to-lookup path. Existing production collections still have no Business_ID.

### T-492 — PARTIAL CANDIDATE / RELEASE FAIL
The exact technical-attribute projection and real-Qdrant exact search passed 20/20 candidate assertions on all 20 current Product source rows plus synthetic edge cases. The active Product Indexer still lacks this projection/filter, and Main Query Builder still omits the specification filter in execution 4412. Therefore the original active-path defect is not closed.

## Next work

1. Inspect and qualify the trusted Business_ID source for the Product ingestion webhook (the webhook currently has no tenant scoping in its active graph); never trust a request-body Business_ID.
2. Build an isolated copy of the actual Product Indexer ingestion/search graph, replace only the collection target with a new candidate collection, and integrate the projection with the real loader/embedding/parse nodes.
3. Add the same tenant/exact-attribute adapter for Service, preserving Service's current explicit Specification source.
4. Test tenant-scoped update/delete, duplicate upserts, write ordering and missing/spoofed tenant at the actual adapter boundary.
5. Integrate the real Main Product/Service Query Builder outputs with deterministic exact-attribute normalization and run complete isolated Main regression.
6. Keep current `products`/`services`, active Product Indexer, and Main untouched until the integrated candidate is accepted.


---

## Actual Product Indexer-compatible Gemini → Qdrant candidate — Execution 4491 (2026-11-08)

Candidate workflow:
- ID: `CuCAeG5EzjEAeI50`
- Version: `39a47bab-8988-4e99-9c15-988f0eda24bc`
- 23 nodes; manual-only; inactive/unpublished.
- Uses the existing `Google Gemini(PaLM) Api account` credential. No credential secret was copied into the workflow backup.
- Temporary Qdrant collection: `products_t491_t492_gemini_785557867`; deleted at the end of the successful execution.
- The create-collection node is explicitly `executeOnce=true`; the product rows are still embedded per item. This avoids one create-collection request per row.

### Real embedding and Qdrant evidence

Execution 4491 completed successfully in 3.159 seconds:
- 20 source rows from the previously read-only `Bale_CRM_Test → product` audit plus one synthetic B-tenant duplicate of Product_ID 1001.
- 21 actual Gemini embedding calls; every vector was 3072-dimensional.
- Created a temporary Qdrant collection with:
  - `Business_ID`: keyword payload index, `is_tenant=true`.
  - `technical_attributes.viscosity_grade`: keyword payload index.
- Upserted 21 tenant-namespaced UUIDv5 points.
- Replayed the exact same 21 points. Qdrant still reported 21 points, proving same-ID upsert replay idempotency for this candidate.

### Exact search matrix — 5/5 PASS

The actual Qdrant search endpoint was called with the stored vector and structured filters:
- A001 / Peugeot 206 / 5W30 → Product_ID 1001 and 1006 only.
- A001 / Peugeot 206 / 5W40 → 1005 only.
- A001 / Peugeot 206 / 10W40 → 1004 only.
- A001 / Peugeot 206 / 0W20 → zero results; no semantic fallback.
- BIZ_B_TEST / Peugeot 206 / 10W40 → tenant B Product_ID 1001 only.

Tenant enumeration and mutation scope:
- Before delete: A001 scroll returned 20/20 A001 points; BIZ_B_TEST returned 1/1 B point.
- A scoped delete with both `Business_ID=A001` and `Source_Record_ID=1001` removed A001's point only.
- After delete: A001 had 19 points; BIZ_B_TEST still had its same Product_ID=1001 point.
- Candidate verifier: **10/10 assertions PASS_CANDIDATE**.

### Cleanup and original collection integrity

- Execution 4491 deleted the exact candidate collection and read back the Qdrant collection list.
- Additional prior failed-run collections were independently audited empty (Execution 4492: zero points, empty schema, no scroll results) and deleted by exact names (Execution 4493).
- Final read-only Qdrant audit (Execution 4502) confirms:
  - Qdrant 1.18.2.
  - Original `products`: 20 points, green, 3072/Cosine, empty payload schema, no Business_ID index.
  - Original `services`: 50 points, green, 3072/Cosine, empty payload schema, no Business_ID index.
  - Current collection list: `phase4_business_knowledge`, `phase4_indexer_test`, `phase4_indexer_test_autocreate`, `phase4_metadata`, `products`, `services`.
- No Phase 4 collection was changed.
- No existing `products`/`services` point, Sheet cell, CRM row, Customer_State record, or customer message was written.

### Boundary — do not mark production integration complete

Execution 4491 proved the real Gemini embedding call, tenant-aware Qdrant projection/upsert, exact payload filters, idempotent replay and tenant-scoped delete in an isolated manual candidate. It did **not** run the active Product Indexer webhook or prove real ingress authentication. The candidate's A001 tenant is a fixed test-only server-side value; no Business_ID or auth token was received from Apps Script. The exact-filter queries reused a stored product vector, so this is a filter/projection regression, not a semantic recall benchmark.

Live state remains:
- `Product Indexer`: active, unchanged version `9c2e7a59-cdc4-4436-a174-5b5c33d69055`.
- `bale_crm 2`: inactive, unchanged version `1d12204a-7cb0-4a86-8ef3-930f0eda24bc`.
- T-491: PARTIAL / RELEASE OPEN.
- T-492: PARTIAL CANDIDATE / RELEASE FAIL until Main Query Builder and the active Product Indexer are integrated in another isolated candidate.

## Groq credential health — executions 4495, 4497 and 4498 (2026-11-08)

- Inactive workflow: `TEMP - Groq Credential Smoke Test`, ID `lTrzpy8mTuNLvcxP`, 18 nodes, manual-only.
- Execution 4495 first observed the error on the Customer State credential; remaining branches were then isolated with continue-on-error behavior.
- Execution 4497 tested all six response-role credentials; all six Groq model nodes returned the exact provider message: `Organization has been restricted. Please reach out to support if you believe this was in error.`
- Execution 4498 added two spare credentials, `grok n1` and `grok n2`; both returned the same restriction message.
- Eight credentials tested in total:
  - Customer State — GPT-OSS-20B.
  - Groq - CRM Questions — GPT-OSS-120B.
  - Groq - Product Evidence — GPT-OSS-120B.
  - Groq - Service Evidence — GPT-OSS-20B.
  - Groq - Response Strategy — GPT-OSS-120B.
  - Groq - Response Writer — GPT-OSS-120B.
  - grok n1 — GPT-OSS-120B.
  - grok n2 — GPT-OSS-120B.
- No DNS, timeout or 429 error was observed in these runs. The failure came back from Groq as an organization restriction; switching VPN is therefore not the supported remedy for this specific error.
- The remaining spare credentials `grok n3` through `grok n14` are not yet tested. T-493 remains open/failed for the eight checked credentials; do not mark the whole pool healthy or fully audited.
- Groq's documented model-permission block is a different error family (`model_permission_blocked_org` / `model_permission_blocked_project`) controlled in organization/project Limits. The observed `Organization has been restricted` response should be raised with Groq support; its underlying reason is not established by this test.
- References: https://console.groq.com/docs/model-permissions and https://community.groq.com/t/restricted-access/1393.

## Updated next steps — T-491/T-492/T-493

1. Qualify the actual Apps Script → Product Ingestion Webhook trust boundary. The archived Apps Script version sends row fields and action/sheet/row/timestamp metadata but shows no Business_ID or custom authorization header; this is historical evidence, not a fresh read of the live Apps Script editor.
2. Require server-side authenticated source mapping before any live ingestion. Never trust request-body Business_ID, customer text or LLM output as tenant authority.
3. Build an isolated copy of the actual Product Indexer webhook → loader → Gemini → Qdrant graph with authenticated per-business ingress and the accepted projection; preserve the existing active Product Indexer until candidate acceptance.
4. Extend the same contract to Service ingestion/search and run isolated full Main Query Builder → Product/Service Lookup regressions.
5. Resolve the Groq organization restriction with Groq support/account administration, then rerun the affected role credentials and the remaining spare pool. Do not change VPN for the current explicit organization-restriction response.
6. Keep the T-499 final release gate. No new logical test numbers were added.


## Actual Service Indexer-compatible candidate — Execution 4504 (2026-11-08)

- Read-only Services audit 4503: 50 rows, explicit Specification column; specification values are heterogeneous (5W30, 10W40, battery Ah, brake position, استاندارد, blanks). Keep as a generic exact source attribute.
- Candidate `UL4lYU1r5HlSncFR`, 24 nodes, inactive/manual-only. Read 50 actual Services source rows plus one synthetic second-tenant duplicate of Service_ID=2001; 51 actual Gemini 3072-dim embeddings.
- Execution 4504: **10/10 PASS_CANDIDATE**; Business_ID keyword/is_tenant=true index and metadata.Specification keyword index; 51 UUIDv5 points; same-payload upsert replay left point count at 51.
- Exact Service search matrix 5/5: A001 Peugeot 206 5W30 → 2001; Peugeot 207 5W30 → 2003; Peugeot 206 10W40 → 2002; 0W20 → empty; BIZ_B_TEST duplicate ID=2001 → B only.
- Tenant A scroll 50; tenant B scroll 1. Tenant-A scoped deletion of Service_ID 2001 preserved B's same-ID point. Temporary collection deleted.
- Post-run audit 4505: original products=20/services=50 unchanged; payload schemas still empty/no Business_ID index. Phase 4 collections untouched.
- Full Service report: [T492_SERVICE_INDEXER_GEMINI_QDRANT_CANDIDATE_2026-11-08.md](T492_SERVICE_INDEXER_GEMINI_QDRANT_CANDIDATE_2026-11-08.md).

