# T-492 Product/Service Exact Specification Filter — Root Cause and Candidate Fix — 2026-11-07

## Scope and safety

Read-only source inspection and manual webhook search tests only. No n8n workflow configuration, Qdrant point, Google Sheet row, or customer record was changed. Product Indexer remains active as before; its search webhooks were invoked in manual mode with synthetic queries and exact filters. Main `bale_crm 2` and all three lookup child workflows remain inactive after cleanup.

## Evidence from the full main-path run

Execution 4412 (manual synthetic caller 4411; main workflow completed SUCCESS):
- Product Query Builder output:
  - query: `price and inventory of 5W30 motor oil for Peugeot 206`
  - filters: `category=روغن موتور`, `car=پژو 206`
  - no `specification` or equivalent exact-grade field.
- Service Query Builder output:
  - query contains `5W30`
  - filters: `category=تعویض و سرویس`, `car=پژو 206`, `related_product=روغن موتور`
  - no `specification`.
- Product Lookup returned IDs 1001 (5W30), 1006 (5W30), 1005 (5W40), 1004 (10W40).
- Service Lookup returned IDs 2001 (5W30) and 2002 (10W40).
- Product Evidence retained only 1001 and 1006 but marked incomplete coverage (2/4) and noted conflicts in price/inventory. Service Evidence selected 2001 only.
- Writer and final Guard passed; final answer remained `partial`. Search-level precision nevertheless remains FAIL.

## Source-code root cause

### Service path
The Product Indexer `Default Data Loader1` service-search branch already supports:
- input filter `specification`;
- Qdrant exact filter `metadata.Specification match value`.

The defect in the observed main request is upstream: `Agent 2: Service Query Builder` did not emit `filters.specification` even though the query text included 5W30.

### Product path
The Product Indexer search branch supports Product_ID, brand, car, category, price and inventory filters, but it does not support `specification`.
Product indexing payload metadata currently contains Product_ID, Name, Category, Price, Inventory, Brand, Car and Description; it has no structured product Specification field.
The product parser returns raw Qdrant search results without deterministic post-filtering on specification.
The main Product Query Builder also omitted a specification filter.
Therefore passing `filters.specification` to Product Search currently has no effect.

## Direct positive/negative control

### Execution 4418 — Service Search exact filter (PASS)
Manual invocation of the active `Product Indexer` using trigger `Service Search Webhook` with:
- query: `مدت زمان سرویس تعویض روغن 5W30 برای پژو 206`
- filters: `specification=5W30`, `car=پژو 206`, `related_product=روغن موتور`.

Observed:
- Default Data Loader emitted all three exact Qdrant conditions, including `metadata.Specification = 5W30`.
- Qdrant returned only Service_ID 2001, Specification 5W30.
- Service_ID 2002 / 10W40 was excluded.
- Search and parser nodes succeeded; no write/index operation ran.

### Execution 4419 — Product Search exact filter (FAIL)
Manual invocation of the active `Product Indexer` using trigger `Product Search Webhook` with:
- query: `قیمت و موجودی روغن موتور 5W30 برای پژو 206`
- filters: `specification=5W30`, `category=روغن موتور`, `car=پژو 206`.

Observed:
- Request validator accepted the request.
- Default Data Loader silently dropped `specification=5W30`.
- Generated Qdrant filter contained only `metadata.Car = پژو 206` and `metadata.Category = روغن موتور`.
- Qdrant returned 4 points:
  - 1006 — 5W30
  - 1001 — 5W30
  - 1005 — 5W40
  - 1004 — 10W40
- Parse Product Search Results returned all four rows unchanged.
- All search nodes succeeded; no write/index operation ran.

## Proposed fix architecture (candidate only; not deployed)

1. **Exact-attribute extraction:** add a deterministic, normalized `requested_exact_attributes` stage to the domain query projection. It must not rely solely on the model choosing to include a filter. For this automotive example the normalized value is `5W30`; support variants such as `5W-30`, whitespace and Persian/Arabic-Indic digits.
2. **Service Query Builder:** require the existing `filters.specification` output whenever the request contains an explicit service specification. Add a deterministic pre-lookup validator that restores the filter or fails closed if the model omits it.
3. **Product data contract:** add an explicit canonical product attribute for exact technical specification. Prefer a source column/field if present; otherwise use a documented, domain-configured extractor on Name/Description. Do not assume every business domain has oil-grade syntax.
4. **Product Indexer indexing:** store the normalized exact attribute under a structured metadata key (e.g. `metadata.Specification` or a configured exact-attribute path) for new/updated points; keep source values/provenance.
5. **Product Indexer searching:** add an exact Qdrant match for the configured structured field, and a deterministic post-filter guard. When an exact specification is requested, candidates with a different parsed value must be excluded; candidates with missing/ambiguous specification must not be claimed as exact matches.
6. **Reindex:** reindex affected product records after the structured metadata change; schema/query change alone cannot add missing fields to existing Qdrant points.
7. **No-specification requests:** preserve existing semantic behavior when the customer did not request a strict attribute. Alternatives should be returned only when asked for alternatives or clearly labelled as non-exact.
8. **Keep tenant isolation separate:** T-491 still requires Business_ID namespace/payload/filter correction. Do not interpret this T-492 candidate as fixing T-491.

## Candidate T-492 acceptance matrix

- Exact query 5W30 returns only rows whose canonical/extracted spec normalizes exactly to 5W30.
- 5W40 and 10W40 never appear as exact 5W30 matches.
- Hyphenated and whitespace variants normalize consistently (e.g. 5W-30, 5 W 30).
- Persian and Arabic-Indic digits normalize safely.
- Missing/ambiguous source spec is marked unknown and is not asserted as a match.
- If no exact record exists, return explicit no-exact-match rather than silently relaxing the filter.
- A request without strict specification still uses semantic retrieval and does not over-filter.
- Service 5W30 stays exact-positive; Service 10W40 is excluded when 5W30 is specified.
- The final evidence ledger and Guard remain consistent with source rows and do not overclaim.
- Regress full Main synthetic path after candidate acceptance; no live sender or CRM write.

## Status

T-492 remains FAIL pending isolated candidate implementation and regression. Direct service exact filter: PASS (4418). Product exact filter: FAIL (4419). No production code was modified.


---

## Isolated exact-specification contract candidate — Execution 4420 (2026-11-07)

- Candidate workflow: `CRM T-492 Exact Specification Contract — Synthetic No I/O` (`EfGsj16PbKy3dTPX`), 2 nodes, manual-only, inactive/unpublished.
- Execution 4420 completed SUCCESS in 147 ms with **12/12 assertions PASS_CANDIDATE**.
- Covered:
  1. plain 5W30 normalization;
  2. hyphenated 5W-30 normalization;
  3. Persian-digit ۵W۳۰ normalization;
  4. extraction of one requested exact grade;
  5. detection of explicit multi-grade comparison;
  6. exact Product results 1001 and 1006 only;
  7. exclusion of wrong grades 1005 (5W40) and 1004 (10W40);
  8. fail-closed behavior for missing specification (1099) and conflicting specification (1098);
  9. exact Service result 2001 only;
  10. no silent fallback when exact 0W20 has no matching result;
  11. semantic retrieval unchanged when the request has no exact specification;
  12. explicit comparison retains only the two requested grades.
- No Google Sheets, HTTP, Gemini, Qdrant, database, sender or customer data operations occur in this candidate.
- This is a deterministic in-memory contract pass only. It does **not** yet fix or prove the active Product Indexer/main workflow. T-492 remains FAIL until the exact-attribute logic is integrated into isolated Product/Service query and retrieval candidate paths, reindexed where needed, and the direct Qdrant regressions pass.
- Candidate remains inactive; Main and all three shared lookup child workflows remain inactive.


---

## Expanded query-normalization and filter-plan candidate — Execution 4421 (2026-11-07)

- Candidate workflow `EfGsj16PbKy3dTPX` was expanded from 12 to 16 assertions, then run manually as Execution 4421.
- Execution 4421: SUCCESS, **16/16 PASS_CANDIDATE**, zero failures; approximately 160 ms.
- Four new checks directly model the observed Query Builder defect:
  1. Product Query Builder text includes 5W30 but filters omit it → deterministic normalizer adds `filters.specification=5W30`; Product backend plan requires exact post-filter.
  2. Service Query Builder text includes 5W30 but filters omit it → normalizer adds `filters.specification=5W30` and builds Qdrant `metadata.Specification=5W30`.
  3. Query says 5W30 while model filter says 5W40 → fail closed with `request_filter_conflict`.
  4. Explicit 5W30 vs 5W40 comparison remains a two-spec comparison and is not collapsed to one grade.
- The preceding 12 assertions continue to pass: grade extraction/normalization, exact Product/Service matches, mismatch/unknown/ambiguous exclusion, no-match no-fallback, no-spec semantic behavior, and explicit comparison filtering.
- Workflow remains inactive/unpublished (2 nodes), manual-only. No HTTP, Sheets, Gemini, Qdrant, database or sender I/O.
- Execution 4421 supersedes the earlier 12-assertion revision 4420; do not add 12+16 as a cumulative total. Latest accepted candidate matrix is 16/16.
- This remains a contract candidate only. T-492 remains FAIL until the exact-attribute normalizer and Product/Service retrieval logic are integrated into an isolated copy of the real paths and direct Qdrant regressions pass.



---

## Actual Qdrant read-only Product candidate — Execution 4423 (2026-11-07)

- Candidate workflow: `CRM T-492 Product Search + Exact Spec Filter — Read Only Candidate` (`IrzZTVpsncdMiv2t`), 5 nodes, manual-only, inactive/unpublished.
- Execution 4422 first attempt failed only at Gemini embedding with a DNS resolution error. No Qdrant request was made in that attempt.
- Execution 4423 retry completed SUCCESS across all five nodes:
  - Prepare Exact Product Query: SUCCESS.
  - Gemini embedding: SUCCESS, 3.629s, 3072-dimensional vector.
  - Qdrant Search against the existing `products` collection: SUCCESS, 398ms; returned four points.
  - Exact-spec post-filter: SUCCESS, 38ms.
- Raw Qdrant rows:
  - 1006 — 5W30, score 0.89480996;
  - 1001 — 5W30, score 0.8931551;
  - 1005 — 5W40, score 0.85168666;
  - 1004 — 10W40, score 0.81815124.
- Candidate output:
  - exact_matches_found;
  - exact IDs retained: 1006 and 1001;
  - excluded 1005 as specification_mismatch (5W40);
  - excluded 1004 as specification_mismatch (10W40).
- The candidate used Gemini embedding + Qdrant `POST /collections/products/points/search` only. No index/upsert, Sheet read/write, CRM lookup/write, customer send, or Main workflow invocation occurred.
- Candidate remains inactive/unpublished. The active Product Indexer and Main workflow were not changed.
- T-492 interpretation:
  - exact Product retrieval with post-filter: PASS_CANDIDATE on actual Qdrant data;
  - Service exact Qdrant filter: PASS on 4418 when `Specification=5W30` is passed;
  - Query Builder omission of Specification still requires deterministic normalization in an isolated Main/Lookup integration candidate;
  - active Product Indexer still drops Product `filters.specification`, so T-492 is **not finally closed**.
- A transient Gemini DNS error in 4422 recovered immediately in 4423; do not mark Groq/Gemini credentials invalid from that single error.
- No test number added; final finish line remains T-499.



---

## Product Query Builder omission repair + actual Qdrant read — Execution 4425 (2026-11-07)

- Updated read-only candidate `IrzZTVpsncdMiv2t` so the preparation node now starts with the exact Product Query Builder output shape captured in actual Main execution 4412:
  - query: `price and inventory of 5W30 motor oil for Peugeot 206`
  - model filters: category + car only; no specification.
- Deterministic normalizer extracted `5W30` from the query and added `filters.specification=5W30`, preserving the original model filters separately and selecting `qdrant_broad_search_then_exact_post_filter`.
- Execution 4424 proved the normalizer successfully produced the correct specification filter, but Gemini embedding hit a transient DNS failure.
- Execution 4425 retry: full 5-node candidate SUCCESS:
  - Normalizer: PASS; `filters.specification=5W30`.
  - Gemini embedding: PASS, 3072 dimensions, 64.713s.
  - Qdrant Product search: PASS, 1.047s, four live Product points returned (1001, 1006, 1005, 1004).
  - Exact post-filter: PASS, 96ms.
- Final exact set: 1001 and 1006 (both 5W30).
- Excluded: 1005 as 5W40 specification_mismatch; 1004 as 10W40 specification_mismatch.
- No external writes, index/upsert, Sheets, CRM, sender or Main invocation. Candidate stays inactive.
- This is strong actual-data candidate proof for Product query normalization + Qdrant search + deterministic post-filter. It does not change active Product Indexer or Main; T-492 remains open pending isolated Service integration and promotion/regression review.


---

## T-492 real Product/Service read-only candidate integration — executions 4426–4430 (2026-11-07)

### Product candidate — workflow `IrzZTVpsncdMiv2t`
- Five-node manual-only candidate; inactive/unpublished; existing Google Gemini API credential attached to the embedding node.
- Its input fixture mirrors the actual Product Query Builder output observed in Main 4412: query text includes 5W30, while model-produced filters contain only Category + Car and omit specification.
- Deterministic normalizer extracted `5W30` from the query and added `filters.specification=5W30`; candidate backend plan is broad semantic Qdrant retrieval followed by exact deterministic post-filter.
- Execution 4426 SUCCESS:
  - Gemini embedding created (3072 dimensions; this particular call was unusually slow at 56.783s).
  - Qdrant Product collection returned 4 raw candidates: 1001/1006 (5W30), 1005 (5W40), 1004 (10W40).
  - Post-filter kept only 1001 and 1006; excluded 1005 as specification_mismatch (5W40) and 1004 as specification_mismatch (10W40).
- Product execution 4429 was a second independent control after a transient Google location error in Service execution 4428: Gemini embedding succeeded in 1.475s, Qdrant returned 4 candidates, post-filter again returned only IDs 1001/1006 and excluded 1005/1004.
- Candidate used live Gemini embedding and read-only Qdrant Product search against the existing collection. It did not write/reindex any point.

### Service candidate — workflow `13jmQ3UgtImmlCK0`
- Five-node manual-only candidate; inactive/unpublished; existing Google Gemini API credential attached to its embedding node.
- Its input fixture mirrors actual Service Query Builder output observed in Main 4412: query text includes 5W30, while model-produced filters contain Category + Car + Related_Product and omit Specification.
- Deterministic normalizer extracted `5W30` and added `filters.specification=5W30`; Qdrant filter uses exact `metadata.Specification = 5W30`.
- Execution 4428 initially failed before Qdrant with HTTP 400 / `FAILED_PRECONDITION` / `User location is not supported for the API use.` from Gemini embedding.
- A nearby Product control (4429) succeeded with the same Gemini credential/endpoint, and Service rerun 4430 also succeeded. Therefore 4428 is logged as a transient/non-deterministic Google API location response, not proof that the new VPN route is persistently unsupported.
- Execution 4430 SUCCESS:
  - Gemini embedding dimension 3072, 1.030s.
  - Qdrant Service collection exact filter returned only Service_ID 2001, Specification 5W30; Service_ID 2002 (10W40) was excluded.
  - Post-verifier confirmed one exact result, 30-minute duration and available status.
- Candidate used live Gemini embedding and read-only Qdrant Service search. It did not write/reindex any point.

### Exact workflow state read-back after tests
All seven relevant workflows were read individually; each is `active=false` and `activeVersionId=null`:
- Main `bale_crm 2` (`5JoiNHqrA5YFLnYS`), 70 nodes, version `1d12204a-7cb0-4a86-8ef3-930f0eda24bc`.
- Product Lookup (`Sos2bwKzNFh1Bnoq`), 4 nodes.
- Service Lookup (`gONgzHHGqdCHDDge`), 4 nodes.
- CRM Lookup (`gYngKOS3UiiGj9l2`), 4 nodes.
- Synthetic contract candidate (`EfGsj16PbKy3dTPX`), 2 nodes.
- Product Qdrant read candidate (`IrzZTVpsncdMiv2t`), 5 nodes.
- Service Qdrant read candidate (`13jmQ3UgtImmlCK0`), 5 nodes.

### T-492 status and limitations
- Synthetic exact-spec contract remains 16/16 PASS_CANDIDATE (Execution 4421).
- Product real-Qdrant read + deterministic post-filter: PASS_CANDIDATE (4426 and 4429).
- Service real-Qdrant exact Specification filter and verifier: PASS_CANDIDATE (4430; 4418 prior direct positive test).
- This is not yet an operational code fix. Active Product Indexer and Main were not modified. T-492 remains FAIL pending controlled integration into an isolated copy of the real query and retrieval paths plus regression.
- Product's current collection has no structured Specification metadata; the candidate infers grade from Name/Description after a broad top-50 Qdrant search. This worked on current data but large-collection recall and records ranked below top-50 remain open. Before release, consider a configured structured product attribute + reindex strategy, preserving source provenance and safe no-spec semantic retrieval.
- The candidate query-builder outputs are deterministic fixtures shaped from the real Main 4412 model outputs, not new LLM inference calls. Real Gemini embedding and Qdrant search were executed.
- No Google Sheets write, CRM write, Qdrant upsert, indexing operation, outbound send, or customer event processing occurred.
- Main and all three lookup children remain inactive. Final test remains T-499; no test number was added.



---

## Product collection census and exact-grade live Qdrant matrix — executions 4431–4432 (2026-11-07)

### Execution 4431 — full scroll census for Peugeot 206 motor oil
- Workflow: `CRM T-492 Product Grade Census — Qdrant Read Only` (`BorpF12MRt52iUi6`), 4 nodes, manual-only, inactive.
- Qdrant `points/scroll` with exact payload filter `metadata.Car=پژو 206` + `metadata.Category=روغن موتور`, limit 200, `with_payload=true`, `with_vector=false`.
- Execution SUCCESS; returned all 4 records and `next_page_offset=null`, so the filtered census is complete.
- Records:
  - Product_ID 1001 — 5W30, توتال.
  - Product_ID 1006 — 5W30, الف.
  - Product_ID 1005 — 5W40, کاسترول.
  - Product_ID 1004 — 10W40, کاسترول.
- Grade distribution: 5W30 = 2; 5W40 = 1; 10W40 = 1; no missing/ambiguous grade in this four-record slice.
- This confirms that the Product candidate's limit 50 broad retrieval covered the entire current Peugeot 206 motor-oil subset (4/4). It does not prove the same for every car/business or larger collections.

### Execution 4432 — live Qdrant census grade regression
- Same inactive 4-node census workflow, expanded with five deterministic assertions over the actual scroll result.
- Execution SUCCESS, **5/5 PASS_CANDIDATE**:
  1. exact 5W30 → IDs 1001 and 1006;
  2. exact 5W40 → ID 1005;
  3. exact 10W40 → ID 1004;
  4. explicit 5W30 + 5W40 comparison → IDs 1001, 1005 and 1006;
  5. exact 0W20 → empty result, with no semantic fallback.
- This is a live-Qdrant read-only candidate regression, not a Sheet/Indexer update.

### All relevant workflow states rechecked
At the end of 4432, all eight relevant workflows were read individually; every one was `active=false` and `activeVersionId=null`:
- `bale_crm 2` — 70 nodes, unchanged version `1d12204a-7cb0-4a86-8ef3-930f0eda24bc`.
- Product Lookup, Service Lookup, CRM Lookup — all inactive.
- Contract candidate (`EfGsj16PbKy3dTPX`), Product search candidate (`IrzZTVpsncdMiv2t`), Service search candidate (`13jmQ3UgtImmlCK0`), and Product census candidate (`BorpF12MRt52iUi6`) — all inactive.

### Current T-492 assessment
- Deterministic exact-spec contract: 16/16 PASS_CANDIDATE (4421).
- Product real Qdrant search + exact post-filter: 4426 and 4429 PASS_CANDIDATE (two exact results, two wrong-grade exclusions).
- Service real Qdrant exact Specification filter: 4430 PASS_CANDIDATE (only Service_ID 2001).
- Complete Product subset census and actual-data grade matrix: 4431 complete; 4432 5/5 PASS_CANDIDATE.
- The transient Google Gemini 400 location response in 4428 was followed by successful Product embedding in 4429 and Service embedding in 4430; it is not currently classified as a persistent VPN/location outage.
- **T-492 remains FAIL as a release gate** because active Product Indexer/Main were not modified and no integrated candidate with the real Query Builder nodes has been regression-tested end-to-end. Current Product exact filtering infers the grade from Name/Description after top-50 semantic retrieval; the current filtered subset is completely covered, but scale/general-business recall is still open.
- Before reindex/production integration, inspect the actual Product Sheet column contract and choose a stable normalized technical-spec field or a configurable domain-specific extractor. Keep unknown/multiple contradictory specifications fail-closed.
- All work was read-only with respect to business data: no Sheets writes, Qdrant upserts, indexing runs, CRM writes, customer message sends, or real inbound events.
- Finish line remains T-499; no additional test numbers were introduced.



---

## Actual Product source-tab audit — executions 4433–4434 (2026-11-07)

### Execution 4433 — Product schema audit
- Inactive 3-node workflow: `CRM T-492 Product Sheet Schema Audit — Read Only` (`4IuVHs0qIaiL3C0U`).
- Reused the existing `Google Sheets account` OAuth credential, workbook `Bale_CRM_Test`, tab `product`.
- Read succeeded in 2.281s; no write operation.
- Tab has 20 rows (n8n includes `row_number`) and exactly these business-data columns:
  `Product_ID, Name, Category, Price, Inventory, Brand, Car, Description`.
- No explicit `Specification`, `Grade`, `Viscosity`, or technical-spec field exists in the current source sheet.

### Execution 4434 — full 20-row technical-grade classification
- Read succeeded in 1.849s, 20 rows, then deterministic extraction ran over every product Name and Description.
- Grade distribution:
  - 5W30: 3 products.
  - 10W40: 5 products.
  - 5W40: 1 product.
  - No viscosity grade found: 11 products.
- The 9 viscosity-grade records are the oil-motor products; the other 11 records are filters, batteries and brake pads where viscosity grade is not applicable.
- Each of the 9 oil products has exactly one normalized grade found in Name and/or Description; no conflicting-grade oil row was seen in this dataset.
- No price/inventory/customer PII was included in the audit output. Read-only only.

### Data-model conclusion for T-492
- Adding `filters.specification` alone cannot work for Product because the source sheet has no structured Specification column and the active Product Indexer ingestion payload does not currently create a structured exact-spec field.
- For this current dataset, a deterministic index-time derived attribute can be safely populated from Name/Description:
  `technical_attributes.viscosity_grade = 5W30 | 5W40 | 10W40`.
- This should be generic/configurable, not a hard-coded oil-only field for every business: Business_Config_Master should define the attribute key, applicable product categories, source fields, extraction/normalization rule, and fail-closed behavior. For domains with a real source column, explicit source value should take precedence over derived text.
- Recommended Qdrant payload projection for candidate work:
  - preserve source fields and values unchanged;
  - add normalized exact attributes and provenance (which source fields supported extraction);
  - represent `unknown` and `ambiguous` separately; neither qualifies as an exact match;
  - add Business_ID tenant boundary as required by separate T-491 fix.
- Avoid adding a new Product sheet column or performing a reindex until the combined T-491 tenant-safe identity/payload contract is agreed and tested in an isolated candidate.
- Product source schema audit candidate remains inactive; no source cells or Qdrant points changed.

