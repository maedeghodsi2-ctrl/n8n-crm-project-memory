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

