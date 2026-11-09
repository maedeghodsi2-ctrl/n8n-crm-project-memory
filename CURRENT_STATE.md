> **MULTI-CHANNEL ARCHITECTURE DIRECTION — 2026-11-08:** Owner intends to test the legacy Bale bot first, while keeping the design ready for Telegram, SMS and Instagram. Decision: one shared CRM/answer/state core with separate provider ingress/sender adapters; every channel must normalize to `crm-ingress/1.0` and preserve tenant/account, provider event/message, conversation and platform-user identity. Cross-channel customer linking requires verified identity; never merge by username or bare ID. Old `bale_crm` remains a legacy clue only: its bot token is hard-coded and must be rotated before reuse; its webhook is disconnected and it has zero recorded executions. Architecture: [PHASE1_MULTI_CHANNEL_INGRESS_ARCHITECTURE_2026-11-08.md](PHASE1_MULTI_CHANNEL_INGRESS_ARCHITECTURE_2026-11-08.md).

> **LEGACY BALE INGRESS FOLLOW-UP — 2026-11-08:** Read-only inspection of old workflow `bale_crm` (ID `AmF6qbmcUcx46BqE`) found a 4-node inactive graph: Bale `getUpdates` → Set legacy fields (`chat.id`→`User_ID`, `message.text`→`User_Message`, `from.username`→`User_Profile`) → append to `Bale_CRM_Test/Sheet1`. A separate unauthenticated `bale-crm` Webhook node is disconnected. Workflow history has one version dated 2026-06-01 and execution search returned 0. It contains no event/update ID, channel-account identity, tenant or canonical Customer_ID map; a bot token is hard-coded in the HTTP URL and must be rotated before any reuse. Treat this only as a legacy payload clue, not an active/verified ingress. Full audit: [PHASE1_LIVE_INGRESS_DISCOVERY_AUDIT_2026-11-08.md](PHASE1_LIVE_INGRESS_DISCOVERY_AUDIT_2026-11-08.md).

> **LATEST OWNER-DIRECTED ACTIVE SCOPE — 2026-11-08:** Finish **Phase 1 only**; Phase 2 and Phase 4 are out of scope. Response Builder T-500 remains frozen. The complete finite test plan is [Spec 119](phase-specification/119_PHASE1_FINITE_TEST_CLOSURE_REGISTER_2026-11-08.md), and technical evidence is in [Spec 118](phase-specification/118_PHASE1_LLM_EXTRACTOR_STATE_MERGE_ACCEPTANCE_2026-11-08.md). Frozen scope: 45 scenarios; current evidence status remains **33 PASS_CANDIDATE / 9 BLOCKED / 3 NOT RUN**. Do not repeat green candidates or expand the register.
>
> - Deterministic harness `bYak3Vn29dUg1oUA`, execution 4645: **83/83 cases, 211/211 assertions PASS_CANDIDATE**, including D04 same-key/different-payload fail-closed handling.
> - Persian integration `z2N88ZLolDp9z5N9`: execution 4605 P01–P10 **10/10**; current-helper P09/P10 execution 4614 **2/2**. T-427 C03 execution 3446 **10/10 cases, 31/31 assertions**; T-411 identity evidence remains synthetic.
> - PostgreSQL runtime and n8n credential are ready: `crm-postgres` PostgreSQL 17.11 healthy on the shared network; named volume `automation_project_crm_postgres_data`; credential `CRM PostgreSQL - Local` verified by read-only execution **4664 SUCCESS**. Read-only execution **4665 SUCCESS** measured `max_connections=100`, `shared_buffers=128MB`, and confirmed `crm_app` is a superuser/bootstrap role. No app tables/functions/rows or transaction tests yet. Owner chose not to move the Docker volume.
> - Persistence design refinement: coordinator `conversation_state.row_version` / lease generation must remain distinct from CRM `customer_state.state_version`; a separate customer-state projection and append-only event/delta journal are required in addition to inbox/batch tables. Design only; no DDL applied. See [PostgreSQL persistence boundary alignment](PHASE1_POSTGRES_PERSISTENCE_BOUNDARY_ALIGNMENT_2026-11-08.md).
> - Main `bale_crm 2` remains unchanged at version `1d12204a-7cb0-4a86-8ef3-930f0eda24bc`, 70 nodes, inactive/unpublished. Its trigger is passthrough; Business_ID is hardcoded to `A001`; Customer_State lookup is first-match by `User_ID`. Active `aliagha` contains Bale Webhooks but no reference to this main workflow; relation is not established and it was not executed or changed.
> - The connection proof does not establish transaction semantics. A least-privilege runtime role/credential must replace the bootstrap superuser before application workflow use.
>
> **Remaining blockers:** trusted live ingress and Business_ID/Customer_ID mapping; nine duplicate-column writer/consumer rules and BD/BE consent meanings; canonical event append schema; app DDL/functions and least-privilege runtime role; then registered transactional D01/D06/D07 and approved synthetic persistence checks G01–G03. Detailed runtime evidence: [PHASE1_POSTGRES_DOCKER_RUNTIME_CONNECTION_2026-11-08.md](PHASE1_POSTGRES_DOCKER_RUNTIME_CONNECTION_2026-11-08.md).
---

## Latest Phase 4 state — retrieval profile compatibility hardened (2026-11-08)

- Main indexer pZ2ToSqNSi4F1yNW: 11-node inactive draft 86fce92a-8601-4d41-a770-99d6b72568cd, document embeddings use gemini-embedding-001:RETRIEVAL_DOCUMENT:3072:v1, sequential content-hash dedupe remains.
- Internal retrieval subworkflow 83sE08vRyxU28A8n: version 89ba48b8-d9a6-4219-ab60-7431801b6639, inactive, 5 nodes. Query embeddings use RETRIEVAL_QUERY; Qdrant filters on exact Business_ID and exact document Embedding_Profile; post-result guard checks model/task/dimensions/profile again.
- A/B retest after the compatibility filter passed: 4578/4579 A-only, 4580/4581 B-only. Synthetic test records 4576/4577 were deleted 4582/4583; final verifier 4584 PASS, primary collection healthy/empty.
- Retrieval module is not yet connected to lifecycle parent 4WbjLyw6AWo229Ym; do not patch parent until privacy-approved query-construction contract and isolated integration candidate pass.
- Test harness N127GsCNriyXDYkJ, inactive, version deeba405-e9f3-4ba3-8e82-710eabaef225, restored to unknown synthetic tenant.
- Business_Profile and Pilot_Business_Config have 0 real rows; all 148 Crosswalk Read_Allowed/Write_Allowed flags false; INTERNAL fields lack external Gemini authorization.
- Owner defers Header Auth key until productization; don't request now. Main remains inactive; unauthenticated webhook is not a release security pass.
- No customers, purchases, SMS, Phase 1, Product Indexer, Products or Services collections modified.

Full report: [PHASE4_BUSINESS_KNOWLEDGE_RETRIEVAL_2026-11-08.md](PHASE4_BUSINESS_KNOWLEDGE_RETRIEVAL_2026-11-08.md).

---

## Latest Phase 4 state — tenant-scoped Business Knowledge retrieval tested (2026-11-08)

- Main indexer `pZ2ToSqNSi4F1yNW`: 11-node draft `86fce92a-8601-4d41-a770-99d6b72568cd`, inactive/unpublished; uses `RETRIEVAL_DOCUMENT` 3072 profile and content-hash dedupe.
- Internal read-only retrieval module: `83sE08vRyxU28A8n`, 5 nodes, inactive, in Eren work; uses `RETRIEVAL_QUERY` 3072 and mandatory exact `metadata.Business_ID` Qdrant filter plus a post-result tenant equality guard.
- Test harness: `N127GsCNriyXDYkJ`, 3 nodes, inactive.
- A/B tenant isolation: A returned only A (4565/4566); B returned only B (4567/4568). Unknown tenant returned empty (4569/4570). Missing Business_ID rejected before embedding/search (4571/4572).
- Synthetic A/B points inserted for retrieval and exact-deleted (4563/4564, 4573/4574); final read-only verifier 4575 PASS, points_count=0.
- Retrieval module is not yet integrated with the 468-node lifecycle parent `4WbjLyw6AWo229Ym`; no parent changed.
- Business_Profile/Pilot_Business_Config have zero actual rows; all 148 Crosswalk Read_Allowed/Write_Allowed flags false; INTERNAL fields lack external Gemini approval. No real indexing.
- Owner defers Header Auth key to productization; do not request it now. Main indexer remains inactive; unauthenticated Webhook not approved for public/live data.
- No customer data, messages, Phase 1, Product Indexer, Products or Services collections modified.

Full evidence: [PHASE4_BUSINESS_KNOWLEDGE_RETRIEVAL_2026-11-08.md](PHASE4_BUSINESS_KNOWLEDGE_RETRIEVAL_2026-11-08.md).

---

## Latest Phase 4 state — content-hash dedupe integrated and regression-tested (2026-11-08)

- Main indexer `pZ2ToSqNSi4F1yNW`: 11-node draft `f77c808b-604c-4b41-afa4-f4873508e172`, inactive/unpublished.
- New upsert path checks the exact existing Qdrant point Content_Hash before Gemini. Same hash skips embedding; changed/new hash calls Gemini then upserts the same deterministic point ID. Delete branch remains separate.
- Candidate 4/4 accepted: 4547, 4549, 4550, 4551; temporary collection cleanup 4552.
- Main-path regression accepted: V1 upsert 4554, replay skip 4555, V2 update 4556, exact delete 4557; final verifier 4558 PASS with main collection points_count=0.
- Qdrant `phase4_business_knowledge`: healthy, 3072/Cosine, Business_ID and Document_ID keyword indexes, zero points. Candidate temporary collection absent.
- This dedupe mechanism is sequential GET→IF→Gemini→PUT, not an atomic distributed lock. Do not claim concurrent independent deliveries can never both embed.
- Owner decision: Header Auth key is deferred until productization; do not request or schedule now. Main stays inactive; unauthenticated webhook is a known temporary limitation, not release security.
- Business_Profile 0 actual rows; Pilot_Business_Config 0 rows; all 148 Schema_Crosswalk Read_Allowed/Write_Allowed flags false. No real initial load until data-source permissions and INTERNAL-field approval/public-only scope are resolved.
- No customer/purchase data, SMS, Phase 1, Product Indexer, Products or Services collections modified.

Full evidence: [PHASE4_CONTENT_HASH_DEDUPE_CANDIDATE_2026-11-08.md](PHASE4_CONTENT_HASH_DEDUPE_CANDIDATE_2026-11-08.md).

---



## Additional source/permission gate — Schema_Crosswalk execution 4530 (2026-11-08)

- Read-only metadata summary 4530 found 276 Data_Dictionary rows and 148 Schema_Crosswalk rows.
- All 148 Crosswalk rows have Read_Allowed=False and Write_Allowed=False: 110 OPEN + 38 MAPPED. MAPPED is not read permission.
- Nine mappings target canonical Business_Profile fields; all nine still have Read_Allowed=False/Write_Allowed=False. High-confidence MAPPED examples include Business_Config_Master.business_name → Public_Business_Name, business_category → Business_Category, business_summary → Business_Description, business_areas → Service_Area and response_tone → Brand_Tone. None is currently authorized for reading.
- Do not use Business_Config_Master or the legacy Business Profile Key/Value tab as an alternate index source before permission flags are approved.
- Data Dictionary privacy also remains: Public_Business_Name and Business_Category are PUBLIC; Brand_Tone and Approved_Facts_JSON are INTERNAL. No explicit Index_Allowed column exists. Owner authorization or a narrower public-only allowlist is required before sending real INTERNAL data to Gemini.
- Detailed row-level audit: [PHASE4_SCHEMA_CROSSWALK_READ_PERMISSION_AUDIT_2026-11-08.md](PHASE4_SCHEMA_CROSSWALK_READ_PERMISSION_AUDIT_2026-11-08.md).
## Latest authoritative Phase 4 state — 2026-11-08

- Main `pZ2ToSqNSi4F1yNW` remains inactive/unpublished on draft version `43162bdd-5dd5-438f-ace7-4feb52c78d41`, 8 nodes.
- Current Gemini credential is verified working for 3072-dimensional embeddings; credential 2 still returns SERVICE_DISABLED, but Main uses the working credential.
- Main-path manual synthetic upsert, read-back, delete, and empty-state verifier passed: 4518, 4521, 4522, 4523, 4524.
- No-I/O normalizer/ingress contract 4511: 16/16 PASS_CANDIDATE; live webhook authentication gap is reproduced.
- Isolated exact Main normalizer + real Gemini + Qdrant V1/V2/delete candidate 4514: 12/12 PASS_CANDIDATE; temporary test collection deleted.
- Read-only source audit 4529: Business_Profile 0 actual data rows; Pilot_Business_Config 0 actual data rows.
- Data Dictionary marks Public_Business_Name/Business_Category PUBLIC; Brand_Tone/Approved_Facts_JSON INTERNAL. No explicit Index_Allowed permission field exists. Owner approval is required before sending real INTERNAL fields to Google Gemini, or the index allowlist must be narrowed.
- Current Main Webhook authentication remains none. Do not activate it. Only Header Auth credential available is SMS.ir and is not valid for Phase 4.
- Apps Script source in GitHub now has script-wide LockService serialization and bounded retry (3 attempts); it is not yet installed in the live Apps Script project. Installable edit trigger is not confirmed.
- Qdrant primary `phase4_business_knowledge` remains empty/healthy; original `products`=20 and `services`=50 unchanged.
- Latest backups: `workflow-backups/2026-11-08/phase4-main-source-auth-and-readiness-backup.json` (5 workflows/42 nodes), and `workflow-backups/2026-11-08/phase4-gemini-qdrant-normalizer-candidates.json` (6/40).
- Next owner gate: dedicated Header Auth credential + Apps Script Script Property + INTERNAL-field permission decision. Then the agent verifies authenticated external HTTP requests before installing the onEdit trigger.

---

## Latest authoritative Phase 4 checkpoint — 2026-11-08

Main workflow pZ2ToSqNSi4F1yNW remains inactive/unpublished, 8 nodes, version 43162bdd-5dd5-438f-ace7-4feb52c78d41. Its current Gemini credential is Google Gemini(PaLM) Api account, ID N6TCXEMwftLEQiU2.

Execution 4506 proved that this current credential reaches gemini-embedding-001 and returns a finite 3072-dimensional embedding in about 1.03 seconds.

Credential 2, Google Gemini(PaLM) Api account 2 (CJxqK8Kdslncck9A), was retested in execution 4510 and returns SERVICE_DISABLED for Google Cloud project 118658555246. This is optional repair if the second credential is retained as backup; it is not a VPN problem and does not block the currently configured Main credential.

Phase 4 normalizer + ingress trust contract execution 4511: 16/16 PASS_CANDIDATE. It confirms the four-field allowlist, stable point identity, content hash changes, safe delete routing, source-tab checks and fail-closed data checks. It also reproduces the live security gap: webhook authentication is none and the current normalizer accepts a body-supplied Business_ID. The intended server-bound tenant policy separately rejects missing authentication and Business_ID spoofing, but it is not installed in Main.

Phase 4 exact Main normalizer + real Gemini + Qdrant V1/V2/delete candidate execution 4514: 12/12 PASS_CANDIDATE. Two real finite 3072-dimensional embeddings; stable point ID across V1/V2; new content hash persisted; exact read-back; delete uses same point ID; delete read-back returns zero. All writes used only a temporary synthetic collection.

Execution 4515 verified the leftover failed-attempt collection had zero points; execution 4516 deleted that exact empty collection. Final GET-only Qdrant audit 4517 confirms Qdrant 1.18.2, products=20, services=50 and only the original Phase 4 collections remain.

Real release blockers are now source content and ingress security: Business_Profile has 0 data rows, Pilot_Business_Config has 0 rows, and the live webhook has authentication none. The production phase4_business_knowledge collection remains empty (last accepted empty-state audit 4499).

Keep Phase 4 Main inactive. Next steps: obtain genuine owner-approved Business_Profile content; implement authenticated header/HMAC source-to-webhook binding with server-trusted Business_ID; verify the Google Sheets on-edit sender; then run real initial load and update/delete read-back. Do not use customer or purchase rows as substitute knowledge.

Reports: PHASE4_REAL_GEMINI_QDRANT_CANDIDATE_2026-11-08.md and PHASE4_GEMINI_CREDENTIAL_2_SMOKE_TEST_2026-11-08.md.
Workflow bundle: workflow-backups/2026-11-08/phase4-gemini-qdrant-normalizer-candidates.json (6 workflows / 40 nodes).

---

## Latest T-491/T-492/T-493 checkpoint — both Product and Service Gemini/Qdrant candidates pass (2026-11-08)

- Product candidate Execution 4491: **10/10 PASS_CANDIDATE**, 20 actual Product Sheet rows + one synthetic B tenant duplicate, 21 real Gemini 3072-dim embeddings, Qdrant exact filter matrix 5/5, upsert replay count unchanged at 21, tenant-scoped delete passed.
- Service source audit Execution 4503: 50 rows; explicit Specification column; heterogeneous exact values (5W30, 10W40, Ah ratings, brake positions, استاندارد, blanks).
- Service candidate Execution 4504: **10/10 PASS_CANDIDATE**, 50 actual Service rows + one synthetic B tenant duplicate, 51 real Gemini 3072-dim embeddings, Qdrant exact filter matrix 5/5, upsert replay count unchanged at 51, tenant-scoped delete passed.
- Post-test Qdrant GET-only audit Execution 4505 confirms original products=20 and services=50, both green but still with empty payload schema/no Business_ID index. Phase 4 collections are present and untouched.
- Temporary Product/Service candidate collections were deleted; no existing Qdrant point, sheet cell, CRM record, Customer_State row or real customer message path was modified.
- T-491: **PARTIAL / RELEASE OPEN**. Both isolated domains pass, but live authenticated Apps Script/Webhook tenant source and active Indexer integration remain open.
- T-492: **PARTIAL CANDIDATE / RELEASE FAIL**. Product 4491 and Service 4504 pass independently; Main Query Builder and active Indexer integration still unchanged.
- T-493: **FAIL for 8 tested Groq credentials / partial pool coverage**. Six role credentials plus grok n1/n2 all returned `Organization has been restricted` on GPT-OSS-20B/120B. Remaining grok n3–n14 untested. This is not a DNS/timeout/429 symptom; escalate through Groq Console/Support rather than switching VPN for this exact error.
- Reports:
  - `T491_T492_PRODUCT_INDEX_PROJECTION_CANDIDATE_RESULTS_2026-11-07.md`
  - `T492_SERVICE_INDEXER_GEMINI_QDRANT_CANDIDATE_2026-11-08.md`
  - `GROQ_CREDENTIAL_ORGANIZATION_RESTRICTION_SMOKE_TEST_2026-11-08.md`
- Workflow backups:
  - `workflow-backups/2026-11-08/t491-t492-gemini-qdrant-and-groq-smoke-candidates.json` (6 workflows / 62 nodes).
  - `workflow-backups/2026-11-08/t491-t492-service-gemini-qdrant-candidate.json` (2 workflows / 27 nodes).
- Live state unchanged: Product Indexer active on `9c2e7a59-cdc4-4436-a174-5b5c33d69055`; Main `bale_crm 2` inactive on `1d12204a-7cb0-4a86-8ef3-930f0eda24bc`. New candidates remain inactive.

### Next actions

1. Qualify the live Apps Script → Product Ingestion Webhook trust/auth boundary. The archived Apps Script version showed no Business_ID/custom auth header; live Apps Script editor state remains unverified.
2. Build an authenticated, isolated copy of the actual Product/Service Indexer graphs and validate tenant scoping before any active workflow or production collection change.
3. Integrate deterministic exact Specification extraction from the actual Main Product/Service Query Builder output and run a full isolated Main regression.
4. Resolve the Groq organization restriction through Groq Console/Support; after that, retest affected and remaining credentials.
5. Keep the finite test program ending at T-499; no new logical test numbers.

---

## Latest T-491/T-492/T-493 checkpoint — actual Gemini/Qdrant candidate and Groq restriction results (2026-11-08)

- Actual Product Indexer-compatible candidate: workflow `CuCAeG5EzjEAeI50`, execution **4491**, 23 nodes, inactive/manual-only.
- Execution 4491: **10/10 PASS_CANDIDATE**. Twenty actual Product source rows plus one synthetic second-tenant duplicate, 21 real Gemini embeddings (3072 dimensions), tenant keyword index (`is_tenant=true`), exact-grade keyword index, 21 tenant UUIDv5 point IDs, upsert replay with point count unchanged at 21, exact 5W30/5W40/10W40 and no-match 0W20 matrix 5/5, same ID isolated across tenants, tenant scroll and scoped delete validated.
- The exact candidate collection was deleted by the same execution. Two empty leftovers from failed pre-fix collection-setup attempts were separately audited (4492) and removed (4493).
- Post-run read-only Qdrant audit 4502 confirms original `products` remains 20 points and `services` remains 50 points. Both remain green but have empty payload schema and no Business_ID index. Four Phase 4 collections are present and were not touched.
- This proves real Gemini embedding + isolated Qdrant projection/upsert/filter behavior; it does NOT prove live Product Ingestion Webhook auth or modify the active Indexer/Main. T-491 remains PARTIAL / RELEASE OPEN; T-492 remains PARTIAL CANDIDATE / RELEASE FAIL.
- Groq smoke test (workflow `lTrzpy8mTuNLvcxP`): execution 4497 tested six role credentials; execution 4498 tested spare keys grok n1/n2. **All 8/8 tested credentials** returned `Organization has been restricted` across GPT-OSS-20B and GPT-OSS-120B. This is a provider organization restriction response, not a DNS/timeout/429 signal; changing VPN is not the supported remedy. Remaining grok n3–n14 are untested. T-493 remains OPEN/FAIL for the tested credentials.
- Full reports: `T491_T492_PRODUCT_INDEX_PROJECTION_CANDIDATE_RESULTS_2026-11-07.md` and `GROQ_CREDENTIAL_ORGANIZATION_RESTRICTION_SMOKE_TEST_2026-11-08.md`.
- Additional workflow backup: `workflow-backups/2026-11-08/t491-t492-gemini-qdrant-and-groq-smoke-candidates.json` (6 workflows / 62 nodes).
- Live state unchanged: Product Indexer active on version `9c2e7a59-cdc4-4436-a174-5b5c33d69055`; `bale_crm 2` inactive on version `1d12204a-7cb0-4a86-8ef3-930f0eda24bc`. All new candidates and smoke-test workflows are inactive.

### Next actions

1. Resolve the trusted source/auth boundary for the real Product Ingestion Webhook; archived Apps Script text showed no Business_ID or custom auth header, but live Apps Script was not inspected.
2. Build the authenticated Product Indexer integration candidate and then the matching Service path; do not patch active workflows/collections before acceptance.
3. Fix and regress the Main Product/Service exact-specification filter in an isolated Main copy.
4. Have the Groq organization restriction reviewed through Groq Console/Support; afterwards test the remaining credential pool and rerun T-493.
5. Continue the finite coordinator program to T-499. Do not add new logical test numbers.

---

## Latest T-491/T-492 checkpoint — Product projection candidate 20/20 (2026-11-07)

- Qdrant 1.18.2 verified. Live `products` remains 20 points and `services` 50 points; both original payload schemas are still empty (GET audit 4435 and post-cleanup 4442).
- Combined synthetic tenant/exact Qdrant candidate 4437: 12/12 PASS_CANDIDATE; independent persisted-index readback 4438: 4/4 PASS; temporary collections deleted 4439.
- Product source-shaped index projection candidate 4440: **20/20 PASS_CANDIDATE**. Used all 20 read-only audited Product source rows plus controlled synthetic cases. Verified A001 trusted tenant, UUIDv5 point IDs, explicit-vs-derived attribute priority, Persian/hyphen normalization, exact 5W30/5W40/10W40, no-match 0W20, unknown/ambiguous exclusion, same Product_ID across tenants, and full A001 scroll isolation.
- Projection collection deleted 4441. Post-cleanup read-back 4442 confirms only original collections remain and counts are unchanged.
- Candidate workflow backup files:
  - `workflow-backups/2026-11-07/t491-t492-qdrant-candidates-and-cleanup.json` (4 workflows / 30 nodes).
  - `workflow-backups/2026-11-07/t491-t492-product-projection-candidate-and-cleanup.json` (2 workflows / 18 nodes).
- Detailed report: `T491_T492_PRODUCT_INDEX_PROJECTION_CANDIDATE_RESULTS_2026-11-07.md`.
- Test plan: `CONVERSATION_COORDINATOR_TEST_PLAN_T478_T499_2026-11-06.md`; combined schema contract: `T491_T492_QDRANT_TENANT_EXACT_ATTRIBUTE_CONTRACT_2026-11-07.md`.

### Gate status — do not overstate
- T-491: **PARTIAL / RELEASE OPEN**. Qdrant tenant index + UUID + exact-filter behavior passed in temporary collections. Still open: live trusted Business_ID source at Product Indexer webhook, real graph integration, tenant-scoped update/delete, duplicate upsert idempotency and concurrent write ordering.
- T-492: **PARTIAL CANDIDATE / RELEASE FAIL**. Projection/search candidate 20/20 passed. Active Product Indexer and Main Query Builder were not modified; Main execution 4412 still omits specification from Product filters, and active Product Indexer still lacks the Product exact-attribute projection/filter.
- `Product Indexer` remains active on unchanged version `9c2e7a59-cdc4-4436-a174-5b5c33d69055`; `bale_crm 2` remains inactive on unchanged version `1d12204a-7cb0-4a86-8ef3-930f0eda24bc`.
- All six T-491/T-492 diagnostic/candidate/cleanup workflows are inactive/unpublished.
- No source Sheet cells, existing Qdrant points/collections, CRM rows, Customer_State, or real customer message paths were modified.

## Next action — actual Product Indexer integration candidate

1. Resolve and prove the trusted tenant source for the active Product Ingestion Webhook. Never accept Business_ID from a request body, customer text or LLM output. The existing Main execution shows trusted A001 in Identify Business, but the active standalone Product Indexer webhook's caller/auth boundary is still unmapped.
2. Build an isolated copy of the real Product Indexer ingestion/search graph. Replace its Qdrant target with a new temporary collection, wire the configurable technical-attribute projection into the real loader → embedding → upsert path, and retain exact tenant filters in search.
3. Extend the same tenant + normalized attribute projection to the Service route while preserving Service's explicit Specification field.
4. Add actual boundary tests for missing/spoofed tenant, tenant-scoped update/delete, duplicate upsert idempotency, replay/reindex and concurrent write ordering.
5. Integrate deterministic exact-attribute normalization with the real Main Product/Service Query Builder outputs and run isolated end-to-end Main regression.
6. Do not modify current `products`/`services`, the active Product Indexer, or `bale_crm 2` until the integrated candidate is accepted and rollback is defined. Final project test remains T-499; do not create new logical test numbers.

---

## Latest T-492 Product source schema verified — no Specification column (2026-11-07)

- Read-only executions 4433/4434 inspected all 20 rows in workbook `Bale_CRM_Test`, tab `product`. Columns: Product_ID, Name, Category, Price, Inventory, Brand, Car, Description. No Specification/Grade/Viscosity column.
- All 9 oil-motor products have a single grade derivable from Name/Description: 3×5W30, 5×10W40, 1×5W40. Other 11 products (filters, batteries, brake pads) correctly have no oil viscosity grade.
- Candidate data model: configured, generic `technical_attributes` projection derived at index time with provenance, unknown/ambiguous fail-closed. Explicit source values override derived values when present. Combine with T-491 Business_ID tenant-safe payload and point identity before reindex.
- Do not add source-sheet column, reindex Qdrant, or edit active Product Indexer/Main yet.
- Product schema audit workflow `4IuVHs0qIaiL3C0U` is inactive; all other T-492 candidate workflows remain inactive. Details in T492_PRODUCT_SERVICE_SPEC_FILTER_ROOT_CAUSE_2026-11-07.md.

## Latest T-492 state — Product census 4431 complete; grade matrix 4432 passes 5/5 (2026-11-07)

- Product Qdrant full scroll for Peugeot 206 + motor-oil category returned 4/4 points; next_page_offset=null. Grade mix: 1001/1006=5W30, 1005=5W40, 1004=10W40.
- Live-Qdrant grade regression 4432 passed 5/5: 5W30 only 1001/1006, 5W40 only 1005, 10W40 only 1004, explicit dual-grade comparison 1001/1005/1006, no exact 0W20 returns nothing.
- Product Qdrant candidate 4426/4429 and Service exact Qdrant candidate 4430 passed using real Gemini embeddings and read-only Qdrant queries. Service returns only 2001 for 5W30. Transient Gemini location error 4428 was not repeated in subsequent Product/Service calls.
- Eight workflows rechecked inactive/unpublished: Main, three lookup children, four candidates. Main remains 70 nodes, same version. No business data writes, upserts or sends.
- T-492 still FAIL release gate because active Indexer/Main not integrated; Product spec currently inferred from Name/Description and broader recall/scale plus stable attribute source remain to be addressed. T-491 tenant isolation separate. Detailed report: T492_PRODUCT_SERVICE_SPEC_FILTER_ROOT_CAUSE_2026-11-07.md.

## Latest T-492 real-Qdrant candidate results — Product and Service PASS_CANDIDATE (2026-11-07)

- Product candidate `IrzZTVpsncdMiv2t`: execution 4426 passed with Gemini embedding and actual Qdrant Product search; normalization added omitted Specification=5W30; post-filter kept 1001/1006 and excluded 1005/1004. Independent Product run 4429 also passed (embedding 1.475s).
- Service candidate `13jmQ3UgtImmlCK0`: execution 4430 passed with Gemini embedding and Qdrant exact filter metadata.Specification=5W30; only Service_ID 2001 returned. One prior 4428 attempt had Google 400 location error, but subsequent Product and Service calls both succeeded.
- Synthetic contract candidate 4421 passed 16/16.
- All candidates remain inactive/unpublished. Main bale_crm 2 and Product/Service/CRM Lookup are verified inactive. No active workflow changes, no writes/upserts/sends.
- T-492 remains FAIL pending integration into isolated production-like query/retrieval candidate and large-collection recall tests. Product records have no current structured Specification metadata; candidate extracts it from Name/Description after top-50 Qdrant search, which needs scale/recall validation. Detailed evidence: T492_PRODUCT_SERVICE_SPEC_FILTER_ROOT_CAUSE_2026-11-07.md.

## T-492 Product Query Builder omission repaired in isolated candidate — actual Qdrant PASS (2026-11-07)

- Candidate workflow `IrzZTVpsncdMiv2t` remains inactive/manual/read-only.
- It emulated the actual Product Query Builder output from Main execution 4412, deterministically recovered missing `Specification=5W30` from the query, called Gemini embedding successfully, searched actual Qdrant and post-filtered.
- Execution 4425: all 5 nodes SUCCESS; Qdrant returned 1001/1006 exact 5W30 plus 1005/1004 wrong-grade candidates; post-filter retained only 1001 and 1006, explicitly excluding 5W40 and 10W40.
- Execution 4424 was a transient Gemini DNS failure; retry 4425 passed. No writes or active workflow changes.
- Next is the equivalent Service Query Builder → exact Qdrant Specification path against actual service collection. T-492 remains open until both domain paths and the main integrated candidate pass.
- Main and all three child lookup workflows remain inactive. Detailed report: T492_PRODUCT_SERVICE_SPEC_FILTER_ROOT_CAUSE_2026-11-07.md.

## Latest T-492 actual Qdrant Product candidate — PASS_CANDIDATE (2026-11-07)

- Candidate `IrzZTVpsncdMiv2t` remains inactive/unpublished; 5 nodes, manual-only, read-only.
- Execution 4423 successfully called Gemini embedding (3072 dimensions), searched real Qdrant `products` collection (4 raw points), and applied exact spec post-filter. It retained 1006 and 1001 (5W30); excluded 1005 (5W40) and 1004 (10W40).
- Execution 4422 had one transient Gemini DNS error; retry 4423 passed.
- No Qdrant upsert, Sheets/CRM write, message send, active Indexer update or Main change.
- T-492 status: PASS_CANDIDATE on actual Product Qdrant read path, but overall remains open until a deterministic query normalizer is integrated between the live Query Builders and Product/Service Lookup candidate. Active Indexer still drops product specification filter.
- Main and three shared lookup children remain inactive. Root cause/candidate report: T492_PRODUCT_SERVICE_SPEC_FILTER_ROOT_CAUSE_2026-11-07.md.

## Latest T-492 exact-spec contract candidate — 16/16 PASS_CANDIDATE (2026-11-07)

- Candidate workflow `EfGsj16PbKy3dTPX` remains inactive/unpublished, 2 nodes, manual-only, no external I/O.
- Execution 4421 passed 16/16 after extending prior 12/12 run 4420. The expanded suite includes deterministic query normalization for omitted specification filters, Service exact Qdrant filter, Product post-filter requirement, query/filter conflict fail-closed, and explicit multi-grade comparison.
- This is not yet integration into active Product Indexer or Main. T-492 remains FAIL pending isolated copy of real Product/Service paths and direct Qdrant regression.
- Main 4412 full synthetic success and inactive child-state cleanup remain verified. Main itself remains inactive.
- Next: build and run isolated real-path integration candidate; no production Indexer/Main edits before candidate acceptance. Detailed report: T492_PRODUCT_SERVICE_SPEC_FILTER_ROOT_CAUSE_2026-11-07.md.

## Latest T-492 isolated contract candidate — 12/12 PASS_CANDIDATE (2026-11-07)

- Created inactive manual-only workflow `EfGsj16PbKy3dTPX`, 2 nodes, no external I/O.
- Execution 4420 passed 12/12 deterministic assertions covering grade extraction/normalization, exact 5W30 product and service filtering, wrong-grade exclusion, unknown/conflicting specs, no exact-match fallback, no-spec semantic behavior and explicit multi-grade comparison.
- This is an in-memory contract test, not an active Product Indexer fix. T-492 remains FAIL pending isolated integration of query builder + Product/Service retrieval paths and direct Qdrant tests.
- Root cause report: T492_PRODUCT_SERVICE_SPEC_FILTER_ROOT_CAUSE_2026-11-07.md.
- Main and shared lookup child workflows remain inactive; no live workflow/data change.

## Latest T-492 root cause verified by direct Qdrant search tests — 2026-11-07

- Direct Service Search test 4418 with exact Specification=5W30 returned only 2001 (5W30); 2002 (10W40) was filtered.
- Direct Product Search test 4419 with the same exact Specification filter had it silently dropped by Product Indexer Default Data Loader. Qdrant received only car+category and returned both exact 5W30 rows plus 5W40 and 10W40 distractors.
- Main Query Builders in execution 4412 omitted Specification from both Product and Service filter objects even though query text contained 5W30.
- Root cause: service route supports exact Specification but caller omitted it; product route has no structured Specification field/filter and no deterministic post-filter. T-492 remains FAIL.
- Candidate repair: deterministic exact-attribute extraction; Service filter enforcement; Product configurable structured metadata extraction/indexing/search and exact post-filter; reindex after tests.
- No n8n workflow, Sheet, Qdrant point or customer data was modified. Main and all three lookup child workflows are confirmed inactive. Detailed report: T492_PRODUCT_SERVICE_SPEC_FILTER_ROOT_CAUSE_2026-11-07.md.

## Latest verified checkpoint — complete synthetic Main path and cleanup confirmed (2026-11-07)

- Caller 4411 and actual inactive Main child execution 4412 both completed SUCCESS.
- All Product/Service/CRM read-only child calls succeeded; seven Groq model nodes executed in Main and all succeeded; Writer and Guard succeeded.
- Six logical role credentials passed in the independent T-086 answer-core run 4410 (21/21 nodes).
- The three child workflows temporarily published for 4412 are now independently verified inactive again; Main is inactive/unpublished, 70 nodes.
- Google Sheets read auth is restored.
- T-492 remains FAIL: product/service retrieval still emits wrong-grade distractors for exact 5W30 searches. Answer Evidence/Writer/Guard selected exact 5W30 rows only, but retrieval needs correction.
- Separate `Customer State` credential remains restricted; it is not the main Customer State role credential `Groq account`.
- Next: focus on T-492 source precision and continue T-478/T-479 inbound adapter/runtime discovery. Do not activate Main or add live send behavior. Final test gate remains T-499.

Detailed evidence: `LIVE_CONNECTOR_GROQ_INGRESS_PROBE_2026-11-06.md`.

## Verified full Main execution and cleanup read-back — 2026-11-07

### Execution 4411 / 4412
- Synthetic caller 4411: SUCCESS, manual-only; no sender node and no persistent write.
- Actual `bale_crm 2` child 4412: SUCCESS, integrated run, 03:12:55.512Z–03:14:03.291Z.
- Main and caller did not remain active: Main is still inactive/unpublished. Final status read-back confirms:
  - Product Lookup (`Sos2bwKzNFh1Bnoq`): `active=false`, `activeVersionId=null`.
  - Service Lookup (`gONgzHHGqdCHDDge`): `active=false`, `activeVersionId=null`.
  - CRM Lookup (`gYngKOS3UiiGj9l2`): `active=false`, `activeVersionId=null`.
  - Main `bale_crm 2` (`5JoiNHqrA5YFLnYS`): `active=false`, `activeVersionId=null`, 70 nodes, version `1d12204a-7cb0-4a86-8ef3-930f0eda24bc`.
- All three child workflows were temporarily published only for 4412, and the three unpublish calls succeeded. Independent read-back now confirms all three are inactive again.

### Exact 4412 read-only retrieval and answer evidence
- `Load Customer State`: SUCCESS, 3.921s; synthetic ID returned no row (expected).
- `Load Business Profile`: SUCCESS, 3.211s.
- Product Lookup: SUCCESS, 14.264s; returned 4 rows: 1001 (5W30), 1006 (5W30), 1005 (5W40), 1004 (10W40).
- Service Lookup: SUCCESS, 2.095s; returned 2001 (5W30, 30 minutes, available) and 2002 (10W40).
- CRM Lookup: SUCCESS, 2.155s; no customer record for the synthetic ID.
- All 7 Groq model nodes reached in this particular main execution succeeded:
  - Groq Chat Model 1.804s
  - Groq Chat Model1 3.047s
  - Groq Chat Model2 3.607s
  - Groq Chat Model3 1.500s
  - Groq Chat product 1.414s
  - Groq Chat crm 1.445s
  - Groq Chat service 9.773s
- Response Writer Agent: SUCCESS, 3.118s.
- Response Guard: SUCCESS, 1.080s. It confirmed nonempty answer, currency applied to source prices, retrieval status checked, and evidence IDs checked.
- Final answer status was honestly `partial`: the customer purchase-history request stayed unresolved because the synthetic customer had no CRM row.
- Product Evidence included only exact 5W30 product IDs 1001 and 1006, and Service Evidence selected exact 5W30 service ID 2001. The Writer did not present the 5W40/10W40 distractors as exact 5W30 items.

### Remaining quality defect (do not mark resolved)
- T-492 remains FAIL at the retrieval precision layer. Product Lookup still returns 5W40 and 10W40 distractors in a 5W30 query. Evidence filtering prevented them appearing in the customer answer, but source retrieval is still imprecise.
- Product evidence also recorded incomplete candidate coverage (2 included of 4 matching/search rows) and conflicting price/inventory across the two exact-grade candidates; the final answer disclosed two distinct options and their source values, without inventing a preferred winner.
- Service source also returned an unrelated 10W40 service row, but Service Evidence selected the 5W30 row only.
- Therefore full-path execution PASS does **not** mean product search precision or overall Phase 1 release is complete.

### Gate interpretation
- T-489: strengthened to PASS for one synthetic full Main read path (Product, Service, CRM all reached successfully); prior scale/concurrency status remains partial.
- T-490: Google Sheets auth/read path recovered and passed for Customer_State, Business_Config_Master and CRM_Final synthetic lookup; latency and concurrent quota/soak tests remain open.
- T-493: six role credentials used by the actual answer-core map passed in T-086 execution 4410 (21/21 nodes), and seven Groq nodes reached in actual Main execution 4412 also passed.
- Separate credential `Customer State` in the fail-fast smoke harness remains provider-restricted; it is not the `Groq account` credential used for the Main Customer State role.
- T-478/T-479 remain open for the intended real Bale CRM inbound adapter and Docker runtime/Compose evidence.
- Final finish line remains T-499. No new test number was created.
- No message was sent; no Sheets/CRM write or Qdrant upsert occurred.

## Latest verified — Groq main pool restored; main synthetic response full path passed (2026-11-07)

- After VPN route change, Groq errors evolved from network/403 to a provider organization restriction only on a separate dedicated credential named `Customer State` (execution 4407). This credential is not used by current main; main uses `Groq account` for Customer State role.
- Main actual credential path and full six-role answer core were successful: 4409 confirms multiple main GPT-OSS-120B calls; T-086 synthetic execution 4410 passed 21/21 with all six main credentials, Strategy, Writer and Guard.
- Actual main synthetic caller run 4412 completed successfully with status success after temporary activation of read-only Product Lookup, Service Lookup and CRM Lookup subworkflows. Each unpublish call subsequently returned success; final read-back is pending due MCP UNAVAILABLE.
- Main remained inactive/unpublished, 70 nodes, version 1d12204a-7cb0-4a86-8ef3-930f0eda24bc. No sends, business-data writes or Qdrant upserts.
- T-492 remains FAIL: exact 5W30 query retrieves 5W40/10W40 distractors, although answer stage selects only exact 5W30 items and Guard passes. T-490 read authentication works with variable latency. T-478/T-479 live CRM inbound adapter and Docker runtime details remain incomplete.
- Detailed run log: LIVE_CONNECTOR_GROQ_INGRESS_PROBE_2026-11-06.md. Test finish line remains T-499.

## Latest retest — Google Sheets restored, Groq still returning 403 — 2026-11-06

- Execution 4402: dedicated `Customer State` GPT-OSS-20B credential still returned 403 / network-settings denial.
- Execution 4404: actual inactive main was reached via synthetic caller. Google Sheets `Customer_State` read PASS (3.919s), `Business_Config_Master` read PASS (3.198s). Then main `Groq account` GPT-OSS-120B returned 403 twice; Request Validator failed.
- Same network-settings 403 on two distinct Groq credential records and two model sizes. Network/VPN egress is the leading hypothesis, not proven as sole cause.
- Five other dedicated smoke credentials and 14 numbered Groq keys remain untested. Do not call all keys down.
- Main remains inactive, 70 nodes, unchanged; no sends or business-data writes occurred. Full details in `LIVE_CONNECTOR_GROQ_INGRESS_PROBE_2026-11-06.md`.
- Next: change VPN/network route and retest the same main Groq credential; if it still fails, verify key authorization/revocation before broader pool tests.

## Groq credential inventory snapshot — 2026-11-06

- Read-only inventory shows 28 accessible `groqApi` credentials: eight distinct credential labels are referenced by the 15 current main model nodes, six newer role-specific credentials exist in the separate smoke harness, and 14 numbered labels `grok n1`–`grok n14` are not referenced by the current main graph.
- Credential presence is not health verification. Only the first dedicated smoke branch (`Customer State`, GPT-OSS-20B) ran in execution 4399 and returned 403 / network-settings denial; the other five dedicated branches and all 14 numbered keys remain UNTESTED in this probe sequence.
- Main's 15 model nodes remain GPT-OSS-120B. Do not rotate/replace or allocate numbered keys until real per-key inference, rate/latency and role-compatibility checks pass.
- Inventory detail: `GROQ_CREDENTIAL_POOL_INVENTORY_2026-11-06.md`.

## Latest live connector and ingress check — 2026-11-06

Detailed evidence: `LIVE_CONNECTOR_GROQ_INGRESS_PROBE_2026-11-06.md`.

- Execution 4397 (inactive synthetic caller) successfully invoked the actual inactive `bale_crm 2` as child Execution 4398. Main passed trigger, business identification and customer-input preparation, then failed at `Load Customer State`: the bound Google Sheets OAuth credential `Google Sheets account` needs reconnection. n8n identifies this as credential-invalid / refresh-token or account-access failure, not a Google Sheets quota/DNS failure. No Groq or lookup node was reached.
- Execution 4399 (inactive independent Groq smoke test) failed on its first branch only: `Customer State`, `openai/gpt-oss-20b`, returned HTTP 403 / Forbidden with `Access denied. Please check your network settings.` Only this first credential was tested; the other five branches did not run because the harness stops on first failure. Model-catalog discovery has `verified=false` and is not counted as inference proof.
- Full inventory: 116 workflows, two active. `aliagha` has a Bale webhook but does not call `bale_crm 2`; it is a separate image/AI workflow. `Product Indexer` is a separate search/index workflow and does not call the main response workflow. No active Production caller for `bale_crm 2` was identified.
- T-478 remains PARTIAL/BLOCKED (Docker confirmed; Compose/runtime facts and actual CRM inbound adapter missing).
- T-479 remains PARTIAL (generic identity contract exists; live provider field mapping remains open).
- T-489 remains PARTIAL PASS based only on the separate read harness; full-path 4398 did not reach lookups.
- T-490 is additionally BLOCKED_AUTH in the full-path test until the existing `Google Sheets account` OAuth credential is reconnected; do not silently substitute `Google Sheets account 2`.
- T-493 remains PARTIAL with one observed 403/network-access failure for the dedicated Customer State credential; five smoke branches were not executed. The result is not sufficient to label all Groq keys down.
- The user was notified to change the VPN/network route before further Groq tests. After that, rerun Customer State and the five remaining role keys independently.
- Main `bale_crm 2` remains inactive/unpublished, 70 nodes, version `1d12204a-7cb0-4a86-8ef3-930f0eda24bc`; no workflow configuration or business data was changed. Finish line remains T-499.

## Latest continuation — crash/reclaim simulation added (2026-11-06)

- Added PostgreSQL application contract specification (design only): CONVERSATION_COORDINATOR_POSTGRES_CONTRACT_V1_2026-11-06.md, commit 7839c01b7d355c60fa7c67830e0c7c86b5ca093e.
- Additional T-486 contract simulation passed 6/6: expired lease recovers the same batch ID and watermark; generation increments; old worker is fenced; current worker commits one result; repeated completion cannot duplicate; post-watermark message remains for next batch. This was in-memory simulation, not a PostgreSQL or Docker crash test.
- T-480/T-481 remain SPEC_READY / OPEN_IMPLEMENTATION. No application DB objects, Docker services or n8n workflow nodes have been created.
- n8n MCP detail calls for the active inbound workflow timed out; actual Bale provider account, conversation/thread, message/event and ordering fields remain unknown. Do not infer active workflow aliagha is the Bale gateway.
- Main bale_crm 2 remains 70 nodes, inactive/unpublished, version 1d12204a-7cb0-4a86-8ef3-930f0eda24bc. No workflow or Docker configuration changed.
- T-486 is PASS_CONTRACT_SIMULATION / OPEN_RUNTIME; T-478 partial; T-479 partial; T-490 partial; T-491 fail for tenant isolation; T-492 fail for exact 5W30 search precision.
## Latest continuation — PostgreSQL contract v1 and adapter inspection blocker (2026-11-06)

- Added design-only PostgreSQL contract: CONVERSATION_COORDINATOR_POSTGRES_CONTRACT_V1_2026-11-06.md, commit 7839c01b7d355c60fa7c67830e0c7c86b5ca093e.
- Contract defines separate application schema/database, durable inbox, conversation state, immutable response batches, response result per batch, unique provider idempotency, monotonic per-conversation sequence, atomic lease generation/fencing, heartbeat, reclaim and batch completion.
- Atomic state transitions must be database functions or single atomic SQL statements; do not split BEGIN/COMMIT across multiple n8n Postgres nodes.
- T-480/T-481 are now SPEC_READY / OPEN_IMPLEMENTATION; no database schema or Docker service has been deployed.
- T-479 remains PARTIAL because exact Bale adapter fields (provider account, conversation/thread ID, message/event ID, ordering key) have not yet been read.
- n8n MCP detail calls for inbound-workflow discovery timed out twice. Do not infer that the active workflow named aliagha is related to Bale CRM.
- Main bale_crm 2 remains 70 nodes, inactive/unpublished, version 1d12204a-7cb0-4a86-8ef3-930f0eda24bc. No n8n workflow or Docker changes.
- Architecture v1.1 remains: one inbound gateway, durable PostgreSQL inbox, dispatcher, watermark batch, fenced per-conversation lease, shared response core and lookup services; regular Docker mode first if measured capacity is sufficient; Queue Mode is optional scale-out.
- Latest read-only concurrency results remain: 3-way true manual overlap passed in 4349/4353/4360; five other runs succeeded but maximum overlap two. Product/Service/CRM 8/8 in new suite; T-490 partial; T-491 fail for Business_ID isolation; T-492 fail for exact 5W30.
## Latest verified status — architecture v1.1 and coordinator contract simulation (2026-11-06)

- Architecture refined to v1.1: one inbound gateway, durable PostgreSQL inbox, database-driven dispatcher, immutable sequence-watermarked batches, one fenced lease per conversation, shared response core, shared lookup/index services, and one idempotent response-result/outbox record per batch.
- Queue Mode is conditional scale-out, not a prerequisite for the first implementation. Keep regular Docker mode if production-trigger concurrency and resource tests meet target; configure a deliberate concurrency limit. Queue Mode adds Redis broker + persistent DB + workers; it does not replace the application inbox/lease.
- Contract simulation passed 11/11: duplicate webhook, four-message batching, late-arrival watermark, same-chat lease exclusion, different-chat parallel claim, stale-worker fencing, tenant/channel identity isolation, max-wait starvation prevention, provider sequence ordering and one response intent per batch. This is design logic simulation only, not a PostgreSQL/n8n/provider integration pass.
- Candidate debounce parameters: 1.5s quiet window, 4s max wait. They are not final until T-482/T-483 live adapter tests.
- Main bale_crm 2 stays 70 nodes, inactive/unpublished, version 1d12204a-7cb0-4a86-8ef3-930f0eda24bc. No workflow or Docker change in this continuation.
- Fresh actual retrieval results: three-way overlapping harness 4349/4353/4360 all passed; five staggered submissions 4367/4373/4378/4384/4390 all passed, but maximum overlap in that set was two. Product, Service and CRM each 8/8 successful across those eight runs.
- T-490 remains PARTIAL due earlier CRM DNS failures and variable CRM latency. T-491 remains FAIL for multi-business isolation (Qdrant payload/ID/filter lacks Business_ID; CRM filter User_ID only). T-492 remains FAIL because the exact 5W30 query returns 5W40 and 10W40.
- T-478 PARTIAL: Docker is confirmed; exact Compose/runtime/database/Redis/binary storage/worker and CPU/RAM information remains unknown. T-480/T-481 OPEN because durable inbox/atomic lease are not implemented.
## Latest verified status — architecture v1.0 and fresh concurrency probes (2026-11-06)

- User confirmed n8n is self-hosted on Docker. Exact Compose/runtime details are still unknown; no Docker configuration has been changed.
- Fresh live readback of main bale_crm 2: 70 nodes, inactive, no activeVersionId, draft version 1d12204a-7cb0-4a86-8ef3-930f0eda24bc, executionOrder=v1. It contains 15 GPT-OSS-120B model nodes using eight distinct Groq credential IDs. This live readback supersedes older historical statements below that said main still had version 65ad... or had not received credential remapping.
- Current preferences check returned no saved n8n preferences.
- New read-only harness runs: three genuinely overlapping executions 4349/4353/4360 all passed. Five further submissions 4367/4373/4378/4384/4390 all passed, but intervals show maximum overlap two; five-way concurrency is not passed.
- Across the eight new harness runs: Product 8/8, Service 8/8, CRM 8/8; CRM latency 4.27–11.394 seconds. Earlier DNS failures in a prior burst remain unresolved; T-490 remains PARTIAL.
- Product precision regression confirmed 8/8: request for Castrol 5W30 / Peugeot 206 returns 5W40 (Product_ID 1005) and 10W40 (Product_ID 1004). T-492 remains FAIL. Service 5W30 result 2001 is correct (available, 30 minutes).
- Live source inspection confirmed multi-business data isolation is not yet safe for shared collections/sheets: Product/Service Qdrant IDs and payloads omit Business_ID, search filters omit Business_ID, and CRM Lookup filters User_ID only. T-491 is FAIL until scoped by Business_ID or isolated by tenant-specific data stores.
- Structural decision v1.0: one inbound gateway, durable PostgreSQL application inbox, per-conversation atomic lease/fencing, dispatcher/debounce, multiple shared worker executions, shared response and lookup services, shared tenant-aware data layer, optional outbox. Full workflow copies are not the default scaling mechanism; only consider per-tenant wrapper/credential variants when justified.
- Queue Mode is the selected target for higher production scale only after T-478 verifies compatible Postgres, Redis, n8n version, binary storage, CPU/RAM and current Compose setup. Redis handles n8n execution queue; PostgreSQL handles n8n persistence and a separate app runtime schema/database for inbox/lease/outbox. Queue Mode does not replace conversation dedupe/order/locks.
- Test plan T-478–T-499 remains the finish line. T-478 PARTIAL; T-488 PARTIAL; T-489 PARTIAL; T-490 PARTIAL; T-491 FAIL (multi-business isolation); T-492 FAIL (exact product grade); implementation gates T-480/T-481 remain OPEN. Main stays inactive; no live messages, data writes or Phase 2 work.

## Latest live status — six-agent Groq fallback path passes (2026-11-06)

- The user corrected the network issue. Current n8n authenticated model calls reach Groq.
- Main `bale_crm 2` recent execution 4209 finished at Request Validator with an empty Current_User_Message and only ran the first classifier; it does not prove the six answer roles execute.
- T-086 synthetic answer integration first ran with the dedicated answer-role credentials (4210) and stopped at Customer State on `organization_restricted`. Independent credential checks previously showed the six dedicated-role IDs restricted.
- Reassigned only the inactive synthetic T-086 workflow's six role model nodes to six distinct credentials that had passed smoke checks. Execution 4211 reached Response Guard successfully: all six model nodes succeeded, answer generated, and Guard status=passed.
- Verified mapping: Customer State → `Groq account`; CRM Questions → `task generator`; Product Evidence → `qrok product api`; Service Evidence → `qrok service api`; Response Strategy → `Groq CRM Dependency Check`; Response Writer → `Groq Resolution Agent`.
- Execution 4211 usage: 7,859 prompt + 3,885 completion = 11,744 total tokens across six nodes. One mixed product/service synthetic run only.
- Detailed evidence: `T086_FULL_CHAIN_GROQ_FALLBACK_TEST_2026-11-06.md`.
- Attempted to apply the six proven assignments to main `bale_crm 2`, but the main update was blocked before application. Main remains unchanged: 70 nodes, version `65ad1952-07cc-4bc5-8c46-d093f8be3237`, inactive/unpublished. The successful credential mapping exists in T-086 only.
- T-086 candidate remains inactive, 23 nodes, version `5a6e0da8-588e-4ad5-a4a1-bc39c9312817`. No live Sheets/CRM/Qdrant writes or external messages.

## Latest live status — Groq credentials after network correction (2026-11-05)

- After the user corrected the local network, n8n authenticated model requests reached Groq. Smoke tests for all 28 distinct Groq credentials: **8 returned exact OK; 20 returned HTTP 400 `organization_restricted`**. No network 403 or 429 appeared in the post-correction runs.
- Working credentials: `Groq account`, `task generator`, `qrok product api`, `qrok crm api`, `qrok service api`, `Groq CRM Dependency Check`, `Groq Resolution Agent`, and `filter builder`.
- Restricted credentials: the six dedicated response-role credentials (`Customer State`, CRM Questions, Product Evidence, Service Evidence, Response Strategy, Response Writer) plus `grok n1`–`grok n14`.
- Customer State and Service Evidence were additionally tested on GPT-OSS-120B exactly as configured in main; both remained `organization_restricted`.
- Detailed evidence: `GROQ_CREDENTIAL_SMOKE_TEST_2026-11-05.md`. Executions 4204, 4205, 4206, 4208.
- Temporary Groq smoke workflow restored to 14 nodes, inactive, version `ffa3d0b8-d6d5-4d4e-acbe-3a5ae93f70e2`. Main `bale_crm 2` unchanged: 70 nodes, inactive, version `65ad1952-07cc-4bc5-8c46-d093f8be3237`.
- Next: T-465 account-level identity/limits and resolution of restricted credentials; then T-466 instrumentation and T-467 full-estate profiling. Do not alter or activate main before reviewed integration tests.

## T-464–T-477 scope clarification and live inventory — 2026-11-05

- User clarified that “10” is not a fixed count or ceiling. The response architecture may use fewer or more specialists; final topology is selected from measured quality, p95/p99 latency, token use, reliability and effective capacity.
- Capacity inventory covers the response workflow, called subworkflows, adjacent active workflows, and Phase 2–4 workflows only for shared-capacity visibility. Phase 1 response completion remains priority; Phase 2 extraction/persistence work remains out of scope.
- User confirmed the current Groq credentials each belong to separate organizations and that the existing multi-account arrangement has been tested. Continue with this credential-pool architecture; map account-specific model access, limits and observed usage.
- n8n connection restored on 2026-11-05. `get_user_preferences` returned no saved preferences.
- Complete n8n workflow-definition scan: 105/105 workflows inspected; 39 accessible credentials including 28 Groq credentials. Found 41 Groq model nodes across 11 workflows, using 14 distinct Groq credential IDs. The remaining 14 Groq credentials (grok n2–n14 and filter builder) are not referenced by any model node in these 105 definitions. These are unassigned workflow credentials, not yet declared globally unused outside the inspected n8n estate.
- Main `bale_crm 2`: 70 nodes, version `65ad1952-07cc-4bc5-8c46-d093f8be3237`, inactive, no activeVersionId, 15 Groq model nodes using 13 distinct credentials. The 15 model nodes all use `openai/gpt-oss-120b`.
- Main's six answer roles each have an assigned model credential. The same `Groq account` credential ID is also reused by multiple other workflows, including active `aliagha`; this shared credential is a profiling target.
- Active `aliagha` has three Groq model nodes using `Groq account` plus two Gemini model nodes. Active `Product Indexer` has 13 nodes and no Groq model call. CRM/Product/Service Lookup and Service Indexer reviewed so far have no Groq model nodes.
- Phase 2 uses `grok n1`; Phase 3 and Phase 4 each reuse `Groq account`. These workflows are inactive and are observed for shared-capacity planning only; no Phase 2 work has started.
- `TEMP T-086 Answer System Integration (synthetic)` (23 nodes, inactive) contains six Groq model nodes using the same six dedicated response-role credentials; it is included in whole-estate capacity accounting.
- Candidate T-461 remains 15 nodes, inactive, with no LLM node or Groq credential. No production workflow was modified or executed. The isolated TEMP smoke workflow was briefly changed for 4165–4169 and restored to version `621c425d-4a92-46ae-a505-b1dd3ee73e88`; final read-back confirms 14 nodes, inactive, six original credential branches, no HTTP probe, and no disabled chains.
- Executions 4165–4167: 12 distinct Groq credentials tested using 20B/120B minimal prompts; 12/12 returned the same HTTP 403. Execution 4169: unauthenticated GET `/openai/v1/models` from n8n returned HTTP 403, `server=cloudflare`, `cf-ray=a5598a889f5d6051-ARN`, same “Access denied” body. The shared egress/network path is the current primary blocker; no 429 was returned. Compare the same no-auth URL from local network and investigate the Cloudflare/n8n egress route.
- Credential/model ledger: `GROQ_CREDENTIAL_INVENTORY_2026-11-05.md` (105 workflows, 41 Groq model nodes, 14 assigned and 14 unassigned Groq credentials; exact main 15-node model-to-agent mapping included).
- Updated roadmap: TASK_ROADMAP_RESPONSE_CAPACITY_FINALIZATION.md. T-464 workflow-definition inventory is PARTIAL PASS (105/105 model-node mapping complete); T-465 is IN PROGRESS for local-vs-n8n egress comparison and per-account limits. T-467 measures cross-workflow concurrency; T-471 selects the tested role count; T-472 schedules requests across the credential pool.

## T-464–T-477 response capacity and Phase 1 completion roadmap created — 2026-11-04

- Created TASK_ROADMAP_RESPONSE_CAPACITY_FINALIZATION.md, GitHub commit 5d8c8a92cd4f97fbcfc0168f11e8d467a2338d62.
- Numbered the remaining completion tasks T-464 through T-477 with dependencies, scope, and measurable acceptance criteria.
- User confirmed the current Groq credential pool uses separate organizations and that the existing multi-account arrangement has already been tested; the current design uses account-specific capacity mapping.
- Architecture is now explicitly count-neutral: current six roles are a measured baseline, not a fixed topology. T-471 may consolidate below six or extend beyond ten only when evidence supports it; all specialists are conditional and deterministic gates/guards remain non-LLM.
- n8n MCP access was restored on 2026-11-05. Initial inventory found 39 accessible credentials (28 Groq) and 105 workflows. First-pass detail reads covered 22 workflows: 35 Groq model nodes across ten workflows, 14 distinct Groq credential IDs. Smoke executions 4165–4167 tested 12 unique credential IDs with GPT-OSS-20B/120B; all returned HTTP 403 “Access denied. Please check your network settings.” T-464 remains IN PROGRESS pending classification of the remaining workflows and diagnosis of the common Groq access failure.
- Latest known main baseline remains bale_crm 2 ID 5JoiNHqrA5YFLnYS, 70 nodes, inactive/unpublished. Candidate T-461 ID grZVbshtRVbwmz89 remains a synthetic/no-I/O candidate. Do not activate main.

## T-463 Gemini local-workspace scan clarification — 2026-11-03

- User-provided Gemini workspace scan found no local files matching Bale_CRM_Test_*.csv and listed only Phase4_Universal_Data_Contract_Draft_v0.1.xlsx and Phase4_Universal_Data_Contract_Draft_v0.3.xlsx.
- That code did not query Google Sheets: it globbed local CSV filenames, loaded them only if found, and listed local workspace files. Therefore it does NOT prove that CUS-R451 is absent from the live Google Sheet. CUS-R451 is a synthetic fixture ID generated in the candidate test harness, not a verified production or Sheet row ID.
- These two XLSX files are not attached to the current ChatGPT conversation or present in its Library/workspace, so their contents were not inspected here. Do not infer they contain customer data; filenames suggest versioned Phase 4 data-contract drafts only.
- Google Drive connector search returned an app disabled by administrator; no direct Google Sheets connector is available in this ChatGPT environment. Gemini remains the path for owner-authorized direct Sheet reads.
- Next evidence: use Gemini's connected Google Sheets access to locate exact spreadsheet Bale_CRM_Test and query the actual Customer_State/CRM_Final tabs, first listing User_IDs and then selecting a real shared synthetic test ID. Preserve physical column indices/header duplicates as arrays; do not rely on local CSV glob or object-key de-duplication.

## T-462 live Load Customer State configuration audit — 2026-11-03

- Read-only inspection of main node Load Customer State: Google Sheets node type n8n-nodes-base.googleSheets, version 4.7, sheet Customer_State.
- Row filter is filtersUI.values[0]: lookupColumn=User_ID, lookupValue={{$json.User_ID}}.
- options.returnFirstMatch=true. This means the node is configured to return only the first matching row; it does not tell us how duplicate column header names are represented/overwritten in the returned JSON object.
- No main execution was performed and no row data was read. Main bale_crm 2 remains version 65ad1952-07cc-4bc5-8c46-d093f8be3237, 70 nodes, inactive/unpublished.
- Next proof must come from raw ordered/value export or Gemini's authorized direct Sheet inspection, focused on the synthetic test key CUS-R451, with exact physical column letters for duplicate headers. Do not infer return object duplicate semantics from returnFirstMatch.

## T-461 Writer-stage context compaction and final R01–R12 suite — 2026-11-03

- Final candidate: CRM T-452–T-461 Response Gate + Patched Main Context/Guard — Synthetic No I/O; ID grZVbshtRVbwmz89; final version a058a1ce-b14f-4a5b-9ff7-5cfb0e813df9; 15 nodes; inactive=false, activeVersionId=null; default R01. Writer context budget restored to the normal 12,000 characters. No Send/HTTP/provider node exists.
- Main bale_crm 2 remains unchanged: ID 5JoiNHqrA5YFLnYS, version 65ad1952-07cc-4bc5-8c46-d093f8be3237, 70 nodes, active=false, activeVersionId=null, triggerCount=0.
- T-461 added R12 to prove the root Writer response_history_policy survives compaction in the Writer stage itself. First attempt used too-low 6,000 budget and failed closed at 7,032>6,000 (expected fail-closed; no message path executed). Final corrected fixture kept the original 12,000 budget and added a 6,000-character optional customer profile: Planning was 11,334/12,000 and did not compact; Writer then compacted 3 optional branches (customer.context.metadata, customer.metadata, customer.context.profile), reached 6,929/12,000, preserved the response_history_policy intact, allowed the normal response path and copied Guard passed. Execution 4153 = 6/6 PASS_CANDIDATE.
- Final R01 after restoring default selector and normal writer budget: Execution 4154 = 14/14 PASS_CANDIDATE; Writer budget 6,920/12,000, not compacted; policy present; gate allowed; copied Guard passed.
- Prior R01–R11 results retained, total 87/87 assertions (details below). With R12 6/6, final R01–R12 total = 93/93 PASS_CANDIDATE.
- R01 4147/4154=14/14; R02 4123=5/5; R03 4124=3/3; R04 4144=11/11; R05 4139=9/9; R06 4145=12/12; R07 4118=8/8; R08 4117=6/6; R09 4146=9/9; R10 4133=5/5; R11 4135=5/5; R12 4153=6/6.
- T-460 Writer Context carries the root-level, budget-protected response_history_policy. It says assistant_response is customer-visible only when assistant_response_customer_visible is exactly true; unconfirmed/not_delivered history must never be described as received, seen, read, told, or previously informed; Provider acceptance is not delivery proof. Live main Response Writer Agent systemMessage remains unchanged.
- T-457 copied main Builder preserves raw Recent_Turns privately and maps Opt_Out; Adapter consumes Builder sidecar only; pair filter enforces scoped IDs, provider acceptance timestamp/source, exact replay dedup, same-key conflict rejection, cross-key identifier uniqueness; delivery visibility flags distinguish confirmed_delivered / unconfirmed / not_delivered. Planning/Writer keep automation_state mandatory; Strategy suppresses Opt_Out; IF false bypasses Writer Probe and copied main Guard. Guard code remains byte-for-byte equal to live main guard.
- Exact accepted-but-undelivered item is retained with delivery=failed/read=unknown and customer_visible=false; unknown delivery similarly unconfirmed/false. A real Writer must obey visibility policy or the text must be removed from customer-facing history.
- Source/header limitation remains: 58-column Customer_State / 49-column CRM_Final list is Gemini/owner reconstruction, not raw CSV/live Sheet proof; duplicate live values and Google Sheets duplicate-header return behavior remain unverified. Customer_State header list has no flat Purchase_Count/Service_Count; counts use nested JSON M/N. Reported Opt_Out BE timestamp also awaits raw/live verification.
- Candidate-only proof; main not wired. No main edit/execute/publish/activate, no real Writer LLM, provider, sender, Sheet/CRM/Qdrant write or message. Do not begin Phase 2.

## T-460 Writer history-visibility contract and final R01–R11 isolated suite — 2026-11-03

- Final candidate: CRM T-452–T-460 Response Gate + Patched Main Context/Guard — Synthetic No I/O; workflow ID grZVbshtRVbwmz89; version ed061f90-5ec5-4734-95e9-362f903a7d7e; 15 nodes; active=false, activeVersionId=null; default R01. No Send/HTTP/provider node exists.
- Main bale_crm 2 remains unchanged: ID 5JoiNHqrA5YFLnYS, version 65ad1952-07cc-4bc5-8c46-d093f8be3237, 70 nodes, active=false, activeVersionId=null, triggerCount=0.
- The candidate includes a patched copy of the current main Build Customer Context; preserves raw Recent_Turns privately before projecting compact turns; maps Opt_Out timestamp to automation_state hard control; adapter consumes only builder sidecar; Planning and Writer context keep automation_state non-optional; strategy and deterministic pre-writer IF enforce suppression; false branch bypasses synthetic Writer Probe and copied Response Guard.
- T-460 addition: Build Response Writer Context now carries a root-level, budget-protected response_history_policy. It explicitly tells the eventual Writer that assistant_response is customer-visible only when assistant_response_customer_visible is exactly true; unconfirmed/not_delivered history must never be described as received, seen, read, told, or previously informed; Provider acceptance is not delivery proof. This is currently candidate context contract only; live main Response Writer Agent systemMessage was NOT changed.
- Each normalized prior pair carries assistant_response_visibility and assistant_response_customer_visible:
  - delivered/read receipt => confirmed_delivered / true
  - accepted but delivery unknown => unconfirmed / false
  - delivery failed => not_delivered / false
  The assistant response text is still retained alongside the visibility flag; production Writer must follow the new root-level contract.
- Final R01–R11 matrix = 87/87 PASS_CANDIDATE assertions:
  - R01 normal/customer memory + source-shaped six text-only turns: Execution 4147, 14/14. Canonical purchase_count=3 and service_count=3 reach Writer; six unverified turns excluded; normal gate allowed; copied Guard passed.
  - R02 open complaint: Execution 4123, 5/5. Complaint objective resolves issue; no sales intensity and no offer; response remains allowed; Guard passed.
  - R03 current vehicle correction: Execution 4124, 3/3. Current user correction remains separate from old customer-reported Peugeot 206 fact and provenance.
  - R04 valid scoped provider-accepted pair: Execution 4144, 11/11. Pair and acceptance evidence preserved; delivery/read unknown => unconfirmed/false; Writer policy present; gate allowed; Guard passed.
  - R05 physical Opt_Out timestamp: Execution 4139, 9/9. Main-context copy maps timestamp; Strategy suppresses before gate; offer/sales disabled; Writer Probe and Guard bypassed.
  - R06 source preservation + scope/dedup/failure/undelivered: Execution 4145, 12/12. Ten source items preserved through Builder; one exact replay deduplicated; two same-key conflicting records removed; wrong business/customer, missing inbound/provider ID and failed send rejected; accepted-but-undelivered item is delivery=failed/read=unknown, visibility=not_delivered/customer_visible=false; unknown delivery pair is unconfirmed/false; Writer policy present.
  - R07 cross-key identifier reuse: Execution 4118, 8/8. All pairs involved in provider ID, inbound ID or turn ID reuse across pair keys rejected (six rejected); only independent safe pair remains; Guard passed.
  - R08 context-budget pressure with Opt_Out: Execution 4117, 6/6. Planning compaction removed optional profile/metadata, but automation_state.opt_out and timestamp survived through Writer; Strategy stayed suppressed; gate blocked; Writer and Guard bypassed.
  - R09 accepted status normalization, delivered receipt visibility and missing acceptance evidence: Execution 4146, 9/9. Accepted case/whitespace variant normalized; missing time/source ref and failed send rejected; delivered receipt makes response visible=true; Writer policy present.
  - R10 malformed nonempty Opt_Out: Execution 4133, 5/5. Fail-closed, raw value/warning retained, no invented timestamp; Strategy/Gate block and Writer/Guard bypass.
  - R11 explicit physical FALSE with stale hard opt-out: Execution 4135, 5/5. Existing opt_out=true remains true; Strategy/Gate block and Writer/Guard bypass.
- Exact copied Response Guard code remains byte-for-byte equal to current main Response Guard. The Writer invocation and guard-outcome probes produce synthetic data only; no real LLM, sender or provider executes.
- Main Response Writer Agent systemMessage still has no explicit visibility instruction. The new policy is carried in candidate Writer Context only. Before main integration, update the actual main Writer Agent systemMessage in a reviewed main patch or prove an equivalent supported contract.
- Source-data limitation remains: the 58-column Customer_State / 49-column CRM_Final list is a Gemini/owner reconstruction; supplied workspace search found no raw CSV bytes. Duplicate live values and actual Google Sheets duplicate-header return behavior remain unverified. The provided Customer_State header list contains no flat Purchase_Count/Service_Count; counts are read from nested M/N JSON. Reported Opt_Out BE timestamp is also awaiting raw/live value verification.
- Candidate-only proof. T-460 does not mean main is wired. Do not activate or publish main; do not start Phase 2. No live Sheets/CRM/Qdrant writes, live LLM, send or receive occurred.

## T-458 source-preserving Customer_State adapter, Opt_Out hard gate, and copied-main Guard — 2026-11-03

- Candidate workflow: CRM T-452–T-458 Response Gate + Patched Main Context/Guard — Synthetic No I/O; ID grZVbshtRVbwmz89; 15 nodes; latest version 5ea8daaa-8b51-4b7f-b2e7-c3d2e97291f2; active=false, activeVersionId=null; default synthetic case R01. No send/HTTP/provider node exists in this candidate.
- Main workflow bale_crm 2 remains ID 5JoiNHqrA5YFLnYS, version 65ad1952-07cc-4bc5-8c46-d093f8be3237, 70 nodes, active=false, activeVersionId=null, triggerCount=0. No main edit, execution, publication or activation.
- Candidate now tests a patched copy of the exact main Build Customer Context logic. It retains a private customer_context.recent_turns_source sidecar with the raw parsed Recent_Turns items and maps a non-empty physical Opt_Out timestamp into automation_state.opt_out=true, opt_out_at, opt_out_source. The usual recent_turns projection remains compact for ordinary use. Build Answer Context consumes only the Builder sidecar; it no longer reads a separate physical-row test branch.
- Build Answer Context strictly qualifies each prior turn by business/customer scope, turn_id, inbound_message_id, both texts, provider_message_id, send_status=accepted, send_accepted_at and send_acceptance_source_ref. It rejects failed sends/missing IDs/wrong scope; exact replay under the same pair key is deduplicated; conflicting replay under the same key is removed. Additional global uniqueness checks remove every pair that reuses provider_message_id across pair keys, inbound_message_id across turns, or turn_id across inbound IDs. It preserves recipient_delivery_status and recipient_read_status; absent receipt stays unknown.
- Planning Context and Writer Context now explicitly project automation_state; it is removed from optional context-budget drop lists. This is critical: the hard Opt_Out state cannot disappear through optional compaction. Strategy emits suppressed, response_allowed=false, suppress_response=true, offer_help=false, sales_intensity=none for Opt_Out. A deterministic pre-writer gate plus IF false branch bypasses the Writer Probe and copied Response Guard.
- The candidate includes an exact copy of the current main Response Guard code. Last read-back confirmed copied Guard code equals the live main Guard code byte-for-byte. The Writer invocation and guard-outcome probes produce synthetic data only; no real LLM, sender or provider executes.
- Final regression matrix — all PASS_CANDIDATE, total 65/65 assertions:
  - R01 normal/customer memory + source-shaped six text-only turns: Execution 4125, 14/14. Canonical purchase_count=3 and service_count=3 reach Writer; six unverified turns excluded; normal gate allowed; copied Guard passed.
  - R02 open complaint: Execution 4123, 5/5. Complaint objective resolves issue; no sales intensity and no offer; response remains allowed; Guard passed.
  - R03 current vehicle correction: Execution 4124, 3/3. Current user correction remains separate from old customer-reported Peugeot 206 fact and provenance.
  - R04 valid scoped provider-accepted pair: Execution 4120, 9/9. Pair and acceptance evidence preserved; recipient delivery/read remain unknown; gate allowed; Guard passed.
  - R05 physical Opt_Out timestamp: Execution 4115, 9/9. Main-context copy maps timestamp; Strategy suppresses before gate; offer/sales disabled; Writer Probe and Guard bypassed.
  - R06 source preservation + scope/dedup/failure/undelivered: Execution 4122, 11/11. Ten source items preserved through Builder; one exact replay deduplicated; two same-key conflicting records removed; wrong business/customer, missing inbound/provider ID and failed send rejected; accepted-but-undelivered item remains explicitly delivery=failed/read=unknown; canonical counts survive; Guard passed.
  - R07 cross-key identifier reuse: Execution 4118, 8/8. All pairs involved in provider ID, inbound ID or turn ID reuse across pair keys rejected (six rejected); only independent safe pair remains; Guard passed.
  - R08 context-budget pressure with Opt_Out: Execution 4117, 6/6. Planning compaction removed optional profile/metadata, but automation_state.opt_out and timestamp survived through Writer; Strategy stayed suppressed; gate blocked; Writer and Guard bypassed.
- Earlier diagnostic/RED runs remain test history and are not counted as final failures: R07 initial fixture double-counted provider collision due overlapping fixture IDs; fixture was isolated and final 4118 passed. R08 initial verifier looked at Writer rather than Planning budget telemetry; corrected and final 4117 passed.
- Source-data limitation remains: the 58-column Customer_State / 49-column CRM_Final list is a Gemini/owner reconstruction; supplied workspace search found no raw CSV bytes. Duplicate live values (especially Memory_Version AC/AD/AX and duplicate time/status/summary columns) and actual Google Sheets duplicate-header return behavior remain unverified. The provided Customer_State header list contains no flat Purchase_Count/Service_Count; counts are read from nested M/N JSON. Reported Opt_Out BE timestamp is also awaiting raw/live value verification.
- Accepted-but-undelivered semantics remain intentionally explicit: the pair can be retained for audit/context with recipient_delivery_status=failed and read=unknown, but the Writer must never claim the customer saw that assistant response. Confirm whether the eventual production prompt should hide the assistant_response text for failed delivery or keep it with a prominent visibility flag.
- Candidate-only proof. T-458 does not mean main is wired. Do not activate or publish main; do not start Phase 2. No live Sheets/CRM/Qdrant writes, live LLM, send or receive occurred.

## T-456/T-457 exact-main context, raw-pair qualification and copied-Guard regression (2026-11-03)

- Combined inactive candidate: CRM T-452–T-457 Response Gate + Main Context/Guard — Synthetic No I/O; workflow ID grZVbshtRVbwmz89; current version 16ffe64e-71dd-4528-8e28-404b0a27624e; 15 nodes; active=false; activeVersionId=null; default fixture R01 (six source-shaped text-only turns). Synthetic only.
- Fresh byte comparison against live main version 65ad1952-07cc-4bc5-8c46-d093f8be3237 confirmed all four copied code nodes are exact: Build Customer Context 5,104 chars; Build Response Planning Context 17,079; Build Response Writer Context 23,119; Response Guard 103,600. No main node edited.
- Exact current main Build Customer Context reduces every Recent_Turns item to only turn_id, customer_message, assistant_response, created_at. It also does not read the separate physical Opt_Out column; Automation_State.opt_out can remain false while an Opt_Out timestamp is present.
- T-457 raw-row candidate path reads Recent_Turns and Opt_Out from the physical Customer_State-shaped row before the exact-main lossy context builder. The downstream Adapter reads raw physical-row Recent_Turns, validates business/customer scope, turn/inbound/provider IDs, both text fields, exact send_status=accepted, acceptance timestamp and acceptance-source ref; exact duplicate replay is collapsed, conflicting replay groups are removed, and accepted-but-undelivered remains distinct from delivery/read.
- Execution 4108 R06 with exact main builder: **11/11 PASS_CANDIDATE**. Input contained 10 records: 5 passed pair-field/scope/provider validation, one exact replay was deduplicated, two conflicting records sharing the same scoped ID were both discarded, and 5 invalid/unverified records were rejected (wrong business, wrong customer, missing inbound ID, missing provider ID, failed provider send). Two non-conflicting pairs reached Writer Context. One had Provider accepted but recipient delivery failed; it remained in recent context with delivery=failed and read=unknown. Canonical purchase_count=3/service_count=3 survived, Gate allowed, copied main Guard passed.
- Execution 4107 R05 exact-main Opt_Out: **9/9 PASS_CANDIDATE**. Main Builder kept its old automation opt_out=false and omitted the separate timestamp; raw-row Adapter converted BE timestamp 2026-10-30T09:15:00-05:00 into opt_out=true; the pre-writer Gate blocked; Writer Probe and copied Response Guard were both absent from execution.
- Execution 4109 R01 normal source-shape: **14/14 PASS_CANDIDATE**. Main Builder output six text-only items without provider identifiers; Adapter excluded all six (eligible=0/unverified=6); canonical memory/counts and preferences survived; normal response was allowed and copied Response Guard passed.
- The IF gate and copied Guard branch tests also remain: 4093 R05 7/7 with Writer/Guard bypass; 4094 R04 9/9 with accepted pair allowed and copied Guard passed; earlier 4085 R01 12/12, 4086 R05 6/6, 4087 R04 8/8, 4088 R01 12/12. All synthetic, no external I/O.
- Physical source limitation remains: supplied Gemini ordered headers are reconstructed, not raw CSV or independently read live Sheets values. Customer_State list = 58 headers A:BF, CRM_Final=49 A:AW. Duplicate actual values and Google Sheets duplicate-header object semantics remain unresolved. Customer_State headers do not include flat Purchase_Count/Service_Count; nested M/N canonical JSON is used. BE Opt_Out timestamp is reported by Gemini and tested synthetically, not yet verified from a raw/live source.
- Main unchanged: bale_crm 2 ID 5JoiNHqrA5YFLnYS, version 65ad1952-07cc-4bc5-8c46-d093f8be3237, 70 nodes, active=false, activeVersionId=null, triggerCount=0. No main execution/edit/publish/activation, no live LLM/provider/sender, no Google Sheets/CRM/Qdrant writes, no real messages.

## T-455/T-456 exact main Guard copy and source-independent Opt_Out gate (2026-11-03)

- Current synthetic candidate: CRM T-452–T-456 Response Gate and Main Guard — Synthetic No I/O; ID grZVbshtRVbwmz89; latest observed version a2975634-912a-4399-b8b1-bb3d15b8b5d6; 13 nodes; active=false, activeVersionId=null; default selection R01.
- T-455 copied the current main Response Guard code byte-for-byte into candidate node T-455 Copied Main Response Guard. Exact code equality was read back: true; both are 103,600 chars. Candidate has exact dependency node names used by Guard: Build Answer Context, Build Response Planning Context, Response Strategy Agent, Build Response Writer Context. Synthetic writer stub produces only a neutral acknowledgement JSON; no LLM, Writer Agent or sender is invoked.
- After the first test surfaced an outcome-probe regex syntax error and then a lost-context verifier issue, both probe defects were corrected. Successful end-to-end candidate results:
  - Execution 4092 R01: 13/13 PASS_CANDIDATE; copied Guard status passed.
  - Execution 4093 R05: 7/7 PASS_CANDIDATE; Opt_Out branch bypassed both Writer Probe and copied Guard.
  - Execution 4094 R04: 9/9 PASS_CANDIDATE; valid scoped accepted pair passed copied Guard; delivery/read remain unknown.
- T-456 identified and fixed a crucial dependency mismatch. Main Build Answer Context carries customer.context.automation_state, but main Build Response Planning Context and Build Response Writer Context omit it. Gate now reads Opt_Out directly from Build Answer Context via a node reference; it does not depend on Strategy/Writer propagation.
  - RED Execution 4096 R05: 5/7; two assertions failed because the candidate still passed Opt_Out downstream and Strategy itself saw it. This was the deliberate pre-alignment baseline.
  - GREEN Execution 4097 R05: 7/7 PASS_CANDIDATE after removing automation_state from Planning and Writer context and making Gate read Build Answer Context. Strategy did not receive opt-out (it still had offer_help=true / sales_intensity=high and response_allowed=true), but Gate independently returned allowed=false, reason=customer_opt_out; neither Writer Probe nor copied Guard executed.
  - Execution 4098 R01 after the main-shaped context propagation change: 13/13 PASS_CANDIDATE, normal path reaches synthetic Writer and copied Guard.
  - Execution 4099 R04: 9/9 PASS_CANDIDATE, valid provider-accepted pair reaches copied Guard.
  - Execution 4100 final default R01: 13/13 PASS_CANDIDATE, Gate allowed and copied Guard passed.
- T-454 branch baseline/results also remain: 4085 R01 12/12; 4086 R05 false branch 6/6 with no Writer Probe; 4087 R04 8/8; 4088 R01 12/12 before Guard copy.
- Candidate is no-I/O only. synthetic_send_eligible=true is only a Boolean decision probe; it does not send anything. No actual Writer Agent or sender ran.
- Main read-back remains unchanged: bale_crm 2 ID 5JoiNHqrA5YFLnYS, version 65ad1952-07cc-4bc5-8c46-d093f8be3237, 70 nodes, active=false, activeVersionId=null, triggerCount=0.
- Source limitations remain: owner/Gemini ordered header list is reconstructed, not raw CSV/live sheet read. Opt_Out BE reportedly contains a timestamp, but not independently verified. Duplicate Memory_Version AC/AD/AX and other duplicate values unresolved; Customer_State list has no flat Purchase_Count/Service_Count columns.
- Main gap remains: Build Customer Context does not read explicit input.Opt_Out, so the source timestamp is not yet placed into Build Answer Context. No main mutation yet.

## T-454 deterministic IF gate and branch verification — 2026-11-03

- Candidate workflow: CRM T-452/T-453/T-454 Customer_State Response Gate — Synthetic No I/O; ID grZVbshtRVbwmz89; 11 nodes; inactive/unpublished; default fixture restored to R01 source-shaped history. Latest observed version ID 56325228-7944-4592-8d63-16cbfb5f4f83.
- Added deterministic gate after Writer Context and IF true/false routing. Only the true branch reaches T-454 Writer Invocation Probe (No I/O); false branch bypasses it and goes directly to verifier. The probe is a harmless synthetic stand-in, not the actual Response Writer Agent or sender.
- TDD baseline Execution 4080: R05 FAIL 4/5 while response_gate was absent. After adding the gate, Execution 4081 R05 gate policy PASS 5/5. The explicit IF branch then was tested:
  - Execution 4085 R01 normal source-shape: **12/12 PASS_CANDIDATE**; gate allowed=true, synthetic Writer Probe executed.
  - Execution 4086 R05 Opt_Out timestamp: **6/6 PASS_CANDIDATE**; gate allowed=false, reason customer_opt_out; no Writer Probe node in execution runData (it was bypassed).
  - Execution 4087 R04 valid scoped provider-accepted pair: **8/8 PASS_CANDIDATE**; gate allowed=true and Writer Probe executed; provider acceptance preserved; recipient delivery/read remain unknown.
  - Execution 4088 final default R01: **12/12 PASS_CANDIDATE**; default fixture restored to six text-only unverified turns, gate allows normal response, only synthetic probe executes.
- T-453 RED/GREEN remains: R05 Execution 4075 FAIL 0/4, then 4076 PASS 4/4 for Opt_Out timestamp propagation and Strategy suppression. T-452 RED baseline Execution 4064 FAIL 7/10; corrected canonical source-shape Execution 4070 PASS 10/10. These are synthetic candidate tests.
- Read-only main path inspection: actual order is Build Response Writer Context → Response Writer Agent → Response Guard. Main Build Response Writer Context does not project automation_state into its customer context; current Response Guard code contains no Opt_Out/opt_out/contact_preference check. Main Build Customer Context also does not read explicit physical Opt_Out or Contact_Preference; it parses Automation_State only. Therefore the T-453/T-454 candidate proves a candidate-level hard gate but NOT current main enforcement.
- Main remains unchanged: bale_crm 2 ID 5JoiNHqrA5YFLnYS, version 65ad1952-07cc-4bc5-8c46-d093f8be3237, 70 nodes, active=false, activeVersionId=null, triggerCount=0. No main execution/edit/publish/activation; no live Writer/Guard/sender execution; no Sheets/CRM/Qdrant writes or live messaging.
- The physical ordered-header audit remains a user/Gemini reconstruction, not raw CSV/live sheet verification. Customer_State contains 58 headers A:BF; CRM_Final 49 A:AW. AC vs AX Memory_Version and other duplicate values remain unresolved. The supplied Customer_State header list has no flat Purchase_Count/Service_Count; canonical counts in nested M/N JSON are used. Reported BE Opt_Out timestamp is still subject to live-value verification.
- Next: build an isolated copy of the actual main response path with the real Response Guard code and synthetic Writer output (no LLM/provider, no sender I/O). Inject Opt_Out into the writer context, put the hard IF gate before the copied Writer Agent position, and prove the false branch cannot reach Writer/Guard/send probe while normal cases pass Guard. Then join T-446 scoped acceptance/dedup behavior and test duplicate/conflicting IDs, cross-scope pairs, failed status, accepted-but-undelivered, and delivery unknown.

## T-453 explicit Opt_Out timestamp hard control through Strategy/Writer (2026-11-03)

- Combined candidate: CRM T-452/T-453 Customer_State to Strategy and Writer — Synthetic No I/O, workflow ID grZVbshtRVbwmz89, current version 6cf3bbfd-23e0-46cd-a5cd-6f3edf486458, 8 nodes, active=false, activeVersionId=null. Default fixture restored to the six text-only Recent_Turns case.
- RED baseline Execution 4075: **FAIL 0/4** on R05. A populated Opt_Out timestamp was ignored; Writer automation state was null; Strategy still allowed a response, offer_help=true and sales_intensity=high.
- GREEN Execution 4076: **R05 Opt_Out timestamp 4/4 PASS_CANDIDATE**. A non-empty physical Opt_Out timestamp overrode stale Automation_State.opt_out=false, set opt_out=true, preserved opt_out_at and source through Planning and Writer, and caused deterministic Strategy to output answer_status=suppressed, suppress_response=true, response_allowed=false, suppression_reason=customer_opt_out, offer_help=false and sales_intensity=none.
- Regression under the T-453 changes: Execution 4077 R01 = 10/10 PASS_CANDIDATE; Execution 4078 R04 valid provider-accepted pair = 6/6 PASS_CANDIDATE; final default-fixture read/run Execution 4079 R01 = **10/10 PASS_CANDIDATE**. The positive accepted pair retains provider acceptance metadata while delivery/read remain unknown.
- Candidate-only limitation: the T-452/T-453 harness stops at Strategy/Writer Context. It does not contain the actual main Response Writer Agent, Response Guard or sender branch. The main workflow still does not read explicit Opt_Out or enforce suppression; the candidate result is not a main-flow hard-stop proof.
- Main bale_crm 2 remains unchanged: version 65ad1952-07cc-4bc5-8c46-d093f8be3237, 70 nodes, inactive/unpublished, triggerCount=0. No main execution, Sheets/CRM/Qdrant writes, live provider or messages.

## T-452 canonical Customer_State to Strategy/Writer join and physical-header audit (2026-11-03)

- Main bale_crm 2 read-back remains ID 5JoiNHqrA5YFLnYS, version 65ad1952-07cc-4bc5-8c46-d093f8be3237, 70 nodes, active=false, activeVersionId=null, triggerCount=0; no main edit or execution.
- Owner/Gemini supplied ordered-header reconstruction: Customer_State = 58 columns A:BF; CRM_Final = 49 columns A:AW. The submitted code found no raw CSV in that workspace; therefore these are reported/reconstructed headers, not independently byte-verified CSV exports or a live Google Sheets node payload.
- Customer_State duplicate physical headers (positions are 1-based): Updated_At E/BF; Conversation_Summary Q/AG; Memory_Summary R/AH; Customer_Insights S/AI; Last_Message_At Y/AV; Last_Response_At Z/AW; Processing_Status AA/AY; Response_Status AB/AZ; Memory_Version AC/AD/AX. AD reportedly contains the service title “تعویض روغن”, not a memory version. AC versus AX remains unverified; do not treat AC as conclusively authoritative until both values are checked.
- Important internal mismatch in the supplied report: its reconstructed Customer_State header list contains no Purchase_Count or Service_Count; those headers occur in CRM_Final at AA and AF. Thus Customer_State counts must be read from nested Purchase_History.purchase_count / Service_History.service_count in columns M/N unless new evidence shows otherwise. Do not backfill from CRM_Final without a validated customer/turn join.
- Reported Recent_Turns JSON has six items, each with only turn_id, customer_message, assistant_response, and created_at. It lacks inbound/provider identifiers, acceptance timestamp/source ref, delivery receipt and delivery status. Response_Status=sent is not provider-acceptance or client-delivery proof. Fixed-slot prose exact-match claim was contradicted by the earlier code output; no exact match is accepted.
- Reported Opt_Out at BE is an ISO timestamp, not a Boolean. Contact_Preference is at BD and was reported as FALSE. Main Build Customer Context currently reads Automation_State but does not map explicit Opt_Out/Contact_Preference columns; this is an unresolved mapping/control gap.
- Main path read-only inspection: Build Customer Context and Build Answer Context contain no provider-acceptance gate; Build Answer Context maps only the four text/turn fields and forwards the recent window. The T-446 acceptance qualification remains a separate candidate, not wired into main.
- New isolated candidate CRM T-452 Canonical Customer_State to Strategy and Writer — Synthetic No I/O, ID grZVbshtRVbwmz89, 8 nodes, inactive. Execution 4070: R01 source-shaped case 10/10 PASS_CANDIDATE. It parsed Customer_State-named nested JSON, preserved purchase_count=3 and service_count=3 through Planning and Writer, preserved memory/facts/preferences, and excluded all six text-only unverified Recent_Turns (source=6, eligible=0, unverified=6). Execution 4068: R04 valid scoped provider-accepted pair 6/6 PASS_CANDIDATE; the pair reached Writer with acceptance IDs/timestamp/source ref, while recipient delivery/read stayed unknown. Execution 4064 is the pre-fix RED baseline (7/10; the three new assertions failed as expected). Both final executions were manual synthetic no-I/O, no live provider, no Sheets writes, no main execution.
- The T-452 implementation is a test candidate only. It does not prove the physical Google Sheets duplicate-header return semantics, actual source row values, formula/range behavior, or main wiring. Keep main unchanged/inactive; no Phase 2 work.

## Live continuation checkpoint — T-450/T-451 reconciled (2026-11-03)

- Live main `bale_crm 2` read-back: ID `5JoiNHqrA5YFLnYS`, version `65ad1952-07cc-4bc5-8c46-d093f8be3237`, 70 nodes, `active=false`, `activeVersionId=null`, `triggerCount=0`; unchanged, not executed. Keep unpublished/inactive. No Sheets, CRM, Qdrant or messaging I/O.
- T-450 downstream context-chain candidate `ImMRf68cKAZj5ovb` (inactive, 8 nodes): final scenarios 4007=11/11, 4008=11/11, 4009=11/11, 4012=16/16 after earlier failed attempts 4010=13/16 and 4011=14/16, 4013=12/12. Aggregate final accepted result: **5 scenarios / 61/61 assertions PASS_CANDIDATE**. Covers Builder → Planning Context → Strategy → Writer, validated 5/10/15, fallback policy, durable memory and long-pair metadata through both downstream compaction stages.
- T-450 strict adapter/current-context join `Vy7PZTxoWXGk7xaX` (inactive, 8 nodes): 4035=5/5; 4036=2/2; 4037=2/2; 4039=6/6 after 4038=5/6 fail; 4041=2/2 after 4040=1/2 fail; 4042=3/3; 4043=6/6. Final accepted result: **7 scenarios / 26/26 assertions PASS_CANDIDATE**. Covers T-446 provider-accepted pair qualification, Recent_Turns mapping, metadata and T-447 Builder candidate. K07 still passes `total_count` in its memory fixture; it does not prove canonical count-key integration.
- T-451 canonical Customer State adapter `gV02mimtEzcuZQiV` (inactive, 4 nodes): 3990=6/6; 3991=6/6; 3992=6/6; 3993=7/7; 3994=6/6; aggregate **5 scenarios / 31/31 assertions PASS_CANDIDATE**. It passes canonical `purchase_count` / `service_count`, dynamic window and long-pair metadata in a synthetic adapter fixture. 3988 was an initial failed scenario-recognition attempt and is not included in the final aggregate.
- T-451 role projection `grZVbshtRVbwmz89` (inactive, 8 nodes): 4051=8/8; 4053=5/5; 4054=3/3; aggregate **3 scenarios / 16/16 assertions PASS_CANDIDATE**. Earlier 4049, 4050 and 4052 failed before correction and remain diagnostic history. This role-projection fixture uses `total_count` rather than canonical `purchase_count`/`service_count`; it validates memory/style/complaint/current-fact propagation but not canonical count keys through Strategy/Writer.
- Older T-451 physical mapping/provider gate candidate `3FhbmXGciGYApg9T`: last observed execution 3983 produced **FAIL 11/13**, with current request/customer scope and recent-window policy assertions mismatched. Earlier runs passed after intermediate corrections, but do not use 3983 as physical-mapping acceptance.
- All above are manual synthetic no-I/O candidate workflows; none is main-workflow integration, live Google Sheets read validation, persistent storage proof, or real LLM/provider response quality. Keep candidates inactive.
- Library evidence audit: `CRM_Customer_Context_Test_Fixture.xlsx` is a synthetic six-tab workbook, not live production schema. It specifies nested `Purchase_History.purchase_count` / `Service_History.service_count`; flat source columns require adapter. The raw `Bale_CRM_Test_*.csv` exports were not found in Library; only `Pasted text(3).txt` with pasted code/results was found.
- The pasted 2026-11-02 CSV audit has internal contradictions: its code reports zero inbound IDs among Recent_Turns items, zero exact matches against items[1:6], and partial-only matches against items[0:5], while its prose claims all five fixed slots exactly match. Its report's column-index comments about Contact_Preference/Opt_Out/Memory_Version are not independently validated against the complete raw ordered header list. Do not use those prose conclusions to implement physical mapping.
- **Next gate:** obtain the actual current Customer_State and CRM_Final raw exports or an owner/Gemini-produced exact ordered-header audit; map every header with 0-based/1-based index and Excel column letter, enumerate duplicate/blank/normalized-collision headers, validate Purchase/Service nesting and Recent_Turns field presence, and reconcile fixed slots by exact message text/turn IDs. Then verify the exact read shape from the current Load Customer State node in a strictly read-only manner. Only after that build one canonical key + strategy/writer integration candidate. No main edits or Sheet writes.

---
## Canonical Customer_State nested schema comparison — T-451 gate (2026-11-03)

- Read the Library fixture CRM_Customer_Context_Test_Fixture.xlsx. Its canonical nested Purchase_History uses purchase_count/last_purchase_date/last_purchase/favorite_products/favorite_categories; Service_History uses service_count/last_service_date/last_service/frequent_services.
- Current main Customer State and CRM Question prompts explicitly read purchase_count/service_count, not total_count.
- T-449 used total_count in synthetic purchase/service objects. Its 25/25 result remains valid for generic pass-through/retention but does NOT validate canonical count-key wiring into Agent projections. A T-451 correction is required.
- Fixture Field_Mapping says flat purchase/service columns require nesting; Build Customer Context directly parses input.Purchase_History and input.Service_History and does not merge flat columns automatically.
- November 2 Bale_CRM_Test export confirms 58 Customer_State columns / 1 data row and no CSV structural errors, but the full physical header-to-nested-field mapping was not available in that audit output. Do not infer missing or mapped fields from the column count.
- No sheet or main workflow changes. n8n MCP remains intermittently unavailable; T-450 and T-451 execution are pending.

---
## T-449 durable-memory projection and downstream context gate — 2026-11-03

- T-449 workflow tHoQtL67MeOy5YMK (inactive, 4 nodes, no credentials/I/O) exercises vehicle, repeated-service pattern, explicit style/purchase preferences, order/service history and source references, active case, current-intent conflict, and missing optional Phase 2 insight.
- Results: 5 cases / 25/25 PASS_CANDIDATE: M01 3923 (5-pair default) 6/6; M02 3987 (10 pairs) 6/6 (also earlier 3925 6/6); M03 3926 (15 pairs) 6/6; M04 3927 (current car-change request vs old customer-reported fact with provenance) 4/4; M05 3928 (optional insight absent) 3/3.
- These are input projection tests only, not Sheet write/read, extractor correctness or persisted multi-turn update tests.
- Additional read-only main review found two further hard-coded five-turn caps: Build Response Planning Context and Build Response Writer Context both recursively limit recent_turns.items to 5. T-447 therefore does not yet prove 10/15 pairs survive into Strategy and Writer.
- Main remains version 65ad1952-07cc-4bc5-8c46-d093f8be3237, 70 nodes, inactive/unpublished, unmodified. n8n MCP then became unavailable; T-450 downstream test was not created or run.
- Full details: phase-specification/117_PHASE1_RESPONSE_CONTEXT_MEMORY_AND_AGENT_CAPACITY_ARCHITECTURE_2026-11-03.md.

---
## T-447 Context Builder dynamic window and long-message candidate — 2026-11-03

- Created inactive synthetic candidate b9texs6ol4FFbeMb, 4 nodes, based on the exact current 21,019-char main Build Answer Context source.
- Replaced both hard-coded five-turn caps with one validated policy: 5 default, 10 only for reference_unresolved, 15 only for multi_hop_reference_chain; all other requests fallback to five with warning.
- Preserved old-pair original lengths, per-speaker truncation flags, source refs, provider-acceptance metadata, and full-text lookup indicator; no 160/120 re-clipping in this candidate.
- T-447 final evidence: 5 scenarios / 16/16 PASS_CANDIDATE (3903 10 turns, 3904 15 turns, 3905 unauthorized fallback, 3907 default5, 3908 long text/provenance). The absent-window-policy runtime edge failed first at 3906, was fixed by safe normalization, and default case passed at 3907.
- Main bale_crm 2 remains at original version 65ad1952-07cc-4bc5-8c46-d093f8be3237, 70 nodes, inactive/unpublished; no edits/execution.
- T-447 remains candidate only; next validate the join from T-446 provider-accepted pair adapter into T-447's current Context Builder before any main integration.
- Groq egress 403 remains unresolved; 13 globally unused credentials are present but must not be probed until no-auth API endpoint returns 401/2xx.

---

## Groq credential access scan, T-446 and Cloudflare 403 — 2026-11-03

- All 93 original n8n workflows are now readable through MCP after access was enabled for the six previously unavailable workflows. grok n1 is used in Phase 2; grok n2–grok n14 were not referenced by any of the 93 workflow definitions. T-446 was added later as the 94th workflow and has no credentials. Thirteen globally unused credential candidates remain available; their Groq account/project mapping and validity are unverified.
- Live synthetic smoke probes: grok n2 (3897), grok n3 (3898), grok n4 (3899) and previously working Groq account (3900) all returned the same 403 before inference.
- Unauthenticated n8n GET to Groq /openai/v1/models also returned Cloudflare HTTP 403 (execution 3902; server: cloudflare, LAX, CF-Ray a54d0af388443050-LAX). This establishes an egress/edge denial before authentication; it is not TPM exhaustion or proof the spare keys are invalid. Stop testing spare keys until the no-auth endpoint gives 401/2xx.
- TEMP smoke workflow lTrzpy8mTuNLvcxP restored to original 14 nodes, six original credentials, six branches enabled, inactive. Temporary reachability node removed; n2/n3/n4 no longer assigned.
- T-446 workflow PYtUi2PulK0rvb0P, execution 3896: 18 cases / 65 assertions PASS_CANDIDATE; strict provider-accepted pair eligibility, scope, replay conflict/idempotency, 5/10/15 windows, long-message truncation metadata/retrieval references and oversized current-input fail-closed. Inactive, three nodes, no credentials or external I/O.
- Main bale_crm 2 remains inactive/unpublished, unchanged. No live customer messages, Sheets writes, Qdrant writes, activation/publication or main execution.
- Details: phase-specification/117_PHASE1_RESPONSE_CONTEXT_MEMORY_AND_AGENT_CAPACITY_ARCHITECTURE_2026-11-03.md.

---

## Context budget refinement — long recent messages (2026-11-03)

- Current main `Build Answer Context` limits prior customer messages to 160 chars and assistant responses to 120 chars. These bounded snippets currently do not visibly carry original length or per-side truncation flags.
- Treat this as a context-loss risk for long historical turns. Before integration, use token-aware pair sizing; preserve source turn/message references, mark excerpts as truncated, and selectively retrieve full CRM text only when relevant. Never silently truncate the current inbound request.
- Added to Spec 117 and next actions. Main workflow not changed.

---

## Latest context/memory regression — 2026-11-03

- T-444 workflow `q1wzF45Iqcs76wOU` now uses the exact current main `Build Answer Context` source (21,019 chars). Five one-case synthetic executions 3888–3893: **5 cases / 22/22 assertions PASS**. The first F4 check exposed an overly strict test assertion (it required explicit empty arrays); current main correctly omits unrequested branches entirely. Assertion corrected; rerun 3893 passed. No main workflow changes.
- T-426 workflow `cMPJFL6dRGWSrtmq` now gates Recent_Turns rollover on a complete trusted provider-acceptance record (provider message ID, accepted timestamp, source ref), not recipient delivery. Delivery/read statuses remain independent; failed acceptance does not commit. Final execution 3895: **9 cases / 51/51 assertions PASS**.
- Both are synthetic no-I/O contract results. Physical mapping, concurrency and persistence are still open.
- Architecture details and next gates: `phase-specification/117_PHASE1_RESPONSE_CONTEXT_MEMORY_AND_AGENT_CAPACITY_ARCHITECTURE_2026-11-03.md`.

---

## Phase 1 architecture reconciliation — 2026-11-03

- New read-only architecture checkpoint: `phase-specification/117_PHASE1_RESPONSE_CONTEXT_MEMORY_AND_AGENT_CAPACITY_ARCHITECTURE_2026-11-03.md`. It defines recent context (5 default / 10 dynamic / 15 exceptional), durable customer memory, selective old-history retrieval, future Phase 2 insight interface, role-specific projections, quota buckets by actual Groq organization, and acceptance gates before any Sheet or main-workflow integration.
- Main `bale_crm 2` remains 70 nodes, version `65ad1952-07cc-4bc5-8c46-d093f8be3237`, inactive/unpublished and untouched.
- T-444 = 22/22 and T-440 = 3/3 are useful synthetic evidence but use older copied Context Builder code; T-426 = 49/49 also uses stale recipient-delivery gating instead of newer provider-acceptance semantics. Rebase these before integration.
- Main now has bounded character budgets but these are not token budgets. Instrument actual prompt/completion usage per invoked Agent before final limits and model selection.
- Credential scan covered 87/93 workflows: `grok n1` is used in Phase 2; `grok n2`–`grok n14` were not seen in accessible workflows but are not fully cleared because six workflows are unavailable to MCP. Do not assign them until verified.
- Groq TPM is organization-level, not per key. Separate Groq organizations/accounts have independent buckets; same-org keys share quota. Replace the earlier global 6K/8K helper assumption with org-aware reservations only after account mapping.
- No Agents/models/credentials changed; no main executions, Sheet/CRM/Qdrant I/O, messaging, activation or publication.

---

## Correction — eight-case prompt regression execution 3883 (2026-11-02)

- The throttled eight-case Persian prompt test execution **3883** has now completed with **ERROR before inference**. The first Groq Agent/model request returned HTTP 403 `Access denied. Please check your network settings.`; no case output or prompt-quality assertions were generated. This is an access/network failure, not an LLM behavior failure and not a 429 token-limit event.
- The probe workflow `z2N88ZLolDp9z5N9` remains restored to eight synthetic cases, batch size 1, 18-second spacing, existing alternate `Groq account` credential, and remains inactive.
- Keep the single-request large-state Groq success (execution 3882) separate: that test passed and validated the packer/model on one synthetic high-volume customer profile. Do not mark the full eight-case prompt suite PASS.
- Main workflow remains inactive and unmodified. No Sheets writes, provider messaging, activation/publication or live customer data.

---

## Phase 1 capacity checkpoint — context packer v1.1 and live large-state synthetic test (2026-11-02)

- Isolated no-I/O harness candidate **v1.1 / execution 3877** passed **69/69 cases / 167 assertions PASS_CANDIDATE**. It now includes a conservative context-token heuristic, 2,000-token dynamic budget, five latest provider-accepted turns, query-relevance ranking with Persian/Arabic digit normalization, exclusion of raw CRM/purchase/service histories, and fail-closed oversized inbound/current-request checks.
- Live Groq single-request synthetic profile test **execution 3882 PASS**: raw 801,525-char state with 1,000 facts, 100 preferences, 100 needs, 20 active cases, 20 open questions, 20 turns, 500 purchase records, 300 service records and 1,000 CRM logs was packed to 3,460 chars / 1,602 heuristic dynamic tokens. It preserved 5 recent accepted turns and query-relevant facts/current request. Groq returned valid JSON and a clarification update; no raw histories were sent.
- Account evidence: organization TPM cap is 8,000. Previous 429 was 6,627 used + 1,603 requested = 8,230. Context window (131,072) and max completion (65,536) are separate. Prompt caching is supported for GPT-OSS-120B with exact prefix; cached tokens do not count on a hit, but cache hits are not guaranteed.
- Main `bale_crm 2` remains inactive. Read-only inspection found 14 AI Agents and 15 Groq models; six core prompts total 37,490 chars (~18.7K using the conservative 2-char/token heuristic if all six were invoked uncached). Actual per-turn agent path/usage is not measured and must be instrumented before activation.
- The eight-case synthetic prompt suite execution **3883** failed before inference with intermittent HTTP 403 `Access denied. Please check your network settings.` The probe is now restored to eight cases, batch size 1, 18-second spacing, alternate existing `Groq account` credential, and remains inactive.
- Full design/limits/input rules: Spec 116. No Sheets writes, main execution, activation/publication or live messages.

---

## Phase 1 Groq capacity and context packing — candidate v1.1 / large-state Groq test (2026-11-02)

- Observed organization limit: 8,000 TPM. Previous 429: 6,627 used + 1,603 requested = 8,230.
- GPT-OSS-120B context window 131,072 and max completion 65,536 are model limits, separate from organization rate limits.
- Candidate v1.1 / execution 3877 passed 69/69 cases / 167 assertions PASS_CANDIDATE. The deterministic context packer has a 2,000 estimated-token dynamic cap, preserves up to five latest provider-accepted pairs, filters stale facts/closed cases, uses query relevance with Persian/Arabic digit normalization, excludes raw CRM/purchase/service logs, and fails closed for oversized current message/request.
- Real Groq synthetic high-volume test: raw profile 801,525 chars (1,000 facts, 100 preferences, 100 needs, 20 cases/questions/turns, 500 purchases, 300 services, 1,000 CRM logs) packed to 3,460 chars / 1,602 estimated dynamic tokens; it kept 5 recent pairs and relevant vehicle facts/current request. GPT-OSS returned valid structured JSON and an engine-type clarification. Raw histories were not sent.
- Main workflow remains inactive. Read-only inspection found 14 AI Agent nodes / 15 Groq model nodes; six core static system prompts total 37,490 characters (~18.7K heuristic tokens if all called uncached). This is a risk estimate, not a measured per-turn path; trace actual execution paths and provider usage before activation.
- Prompt caching supports GPT-OSS-120B, with exact prefix reuse; cached tokens do not count toward rate limits, but hits are not guaranteed.
- Probe uses alternate existing `Groq account` credential for successful model calls; dedicated `Groq - CRM Questions` still returned `organization_restricted` in the latest stress tests.
- Eight-case behavior regression execution 3883 is still running with batch size 1 and 18-second spacing; do not claim all eight pass until final output is inspected.
- No Sheets writes, main workflow execution, activation/publication, live customer messages, Phase 2 or Phase 4.

---

## Phase 1 current checkpoint — strict Persian prompt regression complete (2026-11-03)

- Final strict prompt regression **P01–P08: 8/8 PASS**. Execution 3867 passed P01–P04; execution 3868 passed P05–P08. Tested rules: separate customer-reported purchase from delivery issue, preserve human-readable Persian language, omit model-generated record IDs, and retain only trusted supersedes_fact_id.
- No-I/O candidate v0.7 / execution 3866: **56/56 cases / 131/131 assertions PASS_CANDIDATE**, including deterministic IDs, replay stability, trusted existing-ID preservation and forged supersedes rejection.
- LLM-quality tests used the separate `Groq account` credential; dedicated `Groq - CRM Questions` and `Customer State` credentials earlier returned `400 organization_restricted`. Separate credential also hit 8K TPM 429 and intermittent 403 in diagnostics. Do not conflate credential status with prompt quality.
- Persian prompt workflow restored to baseline version `2ef6ceed-4837-44f4-820e-2f129e7c0609`, 6 nodes/8 cases, dedicated credential, GPT-OSS-120B/1800 tokens, inactive. No test prompt/credential override remains.
- Main `bale_crm 2` version `65ad1952-07cc-4bc5-8c46-d093f8be3237`, 70 nodes, inactive/unpublished, unchanged.
- Full evidence: `phase-specification/116_PHASE1_PERSIAN_PROMPT_AND_RUNTIME_ID_HARDENING_2026-11-03.md`.
- Remaining Phase 1 work: remediate/approve the dedicated credential, apply tested prompt to the isolated production-shaped adapter, verify trusted current-state ID mapping, then complete physical mapping and concurrency-safe persistence. No Sheet writes, main execution, publication, Phase 2 or Phase 4.

---

## Phase 1 current checkpoint — Persian prompt and ID contract (2026-11-03)

- Synthetic Persian behavior: P01–P08 all passed after adding explicit purchase-vs-delivery handling (runs 3861/3862; 8/8). Final prompt hardening for Persian-language values and runtime-owned IDs was spot-checked on P02/P07/P08 (3863–3865); full 8-case regression under that final prompt remains open.
- Initial P02 miss fixed: purchase reported by customer is recorded separately from open delivery case; it is not source-verified or completed without authoritative evidence.
- No-I/O extractor/merge candidate v0.7 / execution 3866 passed **56/56 cases / 131/131 assertions PASS_CANDIDATE**. Runtime deterministic IDs replace model IDs; existing IDs are preserved only in trusted state matches; forged supersedes_fact_id is rejected.
- Groq diagnostics are mixed: dedicated CRM Questions and Customer State credentials return `400 organization_restricted`; separate Groq account's model node reached Groq, but Agent hit 429 at 8,000 TPM (6,627 used + 1,603 requested). Isolated P01 passed via that separate key, while other runs intermittently received 403. Do not classify this as a single token-limit or single network cause.
- Persian probe was restored to baseline: 8 synthetic cases, dedicated credential, GPT-OSS-120B, maxTokens 1800, inactive. Main `bale_crm 2` remains unchanged, inactive/unpublished. No Sheet or provider I/O.
- Full details and exact execution IDs: `phase-specification/116_PHASE1_PERSIAN_PROMPT_AND_RUNTIME_ID_HARDENING_2026-11-03.md`.
- Phase 1 only; no production integration, physical writes, activation/publication, Phase 2 or Phase 4.

---

## Repeat Groq connectivity check — execution 3843 (2026-11-02)

- User asked to continue checking from n8n while treating the issue as a potentially temporary VPN/network interruption.
- Confirmed the Persian synthetic probe workflow `z2N88ZLolDp9z5N9` remained inactive (`active=false`, `activeVersionId=null`), then manually ran the existing synthetic-only test.
- Execution **3843** failed at the Groq Agent/model node with the same HTTP **403**: `Access denied. Please check your network settings.` No inference output was generated.
- No credential/settings changes, Sheets/CRM/Qdrant access, provider send/receive, main workflow execution, activation or publication occurred.
- Keep the issue classified as a temporary network/VPN-path suspicion pending recovery; do not rotate keys or modify Groq permissions based only on this test. Retry the same small synthetic probe when connectivity may have changed.

---

## Groq reachability retest — execution 3842 (2026-11-02)

- Re-ran the inactive synthetic Persian probe workflow `z2N88ZLolDp9z5N9` using its existing dedicated `Groq - CRM Questions` credential and `openai/gpt-oss-120b` model. Manual execution **3842** failed in the Agent/Groq model node with HTTP **403**: `Access denied. Please check your network settings.`
- No model response was produced; this is not a prompt-quality result. No Google Sheets, CRM, Qdrant, provider messaging, main workflow execution, activation or publication occurred. Probe remains inactive.
- Public status checks on 2026-11-02 report Groq API and `openai/gpt-oss-120b` operational. This argues against a broad provider outage, but does not prove the exact cause of this n8n request's 403.
- The response is consistent with access/network-policy or project/organization permission restrictions rather than a demonstrated rate-limit/token-quota event. Groq documents 403 as permission restriction; rate limiting is 429. Continue to compare local authenticated `GET /openai/v1/models` against the same call from n8n before changing keys or permissions.

---

## Phase 1 current checkpoint — ten-key config parity reconciled (2026-11-02)

- Owner-provided typed comparison: 8/10 shared Business_Profile / Business_Config_Master fields are exact/type-compatible.
- The remaining 2 (`business_areas`, `supported_domains`) are legacy delimited-text vs canonical JSON-array representations; their ordered members match after field-specific parsing. Overall logical value parity is 10/10; no content differences or blanks.
- Business_Config_Master remains the canonical structured-config candidate; Business_Profile remains read-only. No Sheet edits/migrations are authorized or performed.
- Full rationale and safe adapter contract: `phase-specification/115_BUSINESS_PROFILE_BCM_TYPED_VALUE_PARITY_2026-11-02.md`.
- The next active blocker remains Groq HTTP 403 before Persian prompt inference; local GET `/openai/v1/models` diagnostic is still pending.
- Phase 1 only; no main execution, provider send/receive, activation/publication, or Phase 2/4.

---

## Phase 1 extractor v0.6 — contract PASS; Groq prompt probe blocked (2026-11-02)

- No-I/O harness bYak3Vn29dUg1oUA / execution 3838 passed **53/53 cases / 113/113 assertions PASS_CANDIDATE**. It now enforces model-owned delta only, runtime-injected identity/version/source-turn, source allowlist and authoritative source requirement.
- Provider-accepted Recent_Turns policy passed v0.5 / execution 3837 (46/102).
- Separate synthetic Persian Groq prompt workflow z2N88ZLolDp9z5N9 was created, six nodes, inactive. Executions 3839 and 3841 each failed before inference with HTTP 403 "Access denied. Please check your network settings" using dedicated and general Groq credentials. Existing credential smoke test 3840 also hit same 403 on its first model call. No Persian LLM quality result exists.
- Workflow restored to the dedicated Groq - CRM Questions credential. No Google Sheets, CRM, Qdrant or provider I/O occurred.
- Next: diagnose Groq 403 from a local GET /openai/v1/models without sharing API key; verify organization/project model permission; then rerun synthetic Persian prompts. The only remaining Gemini data check is typed value parity for ten shared Business_Profile keys.
- Phase 1 only; no physical writes, main workflow execution, activation or Phase 2/4.

---

## Phase 1 candidate v0.5 — PASS_CANDIDATE (2026-11-02)

- Synthetic harness bYak3Vn29dUg1oUA / execution **3837** passed **46/46 cases and 102/102 assertions**.
- Revised Recent_Turns lifecycle: successful provider acceptance with provider message ID/time/source qualifies the sent response for the five-turn conversation window; recipient delivery/read remain independent and unknown unless authoritative evidence exists.
- Failed/unknown send excluded; ambiguous send not blindly retried; later delivery confirmation enriches the existing pair; request parts become response_sent on provider acceptance.
- Candidate remains inactive, two nodes, no credentials/I/O. No Groq/LLM, Sheets, live provider or main workflow actions.
- Spec 107/109/114 updated. Remaining: ten-field Business_Profile value parity, model-owned delta envelope, trusted source-reference checks, Persian synthetic extraction tests, and safe persistence/concurrency design.
- Accepted Response Builder remains 44 groups / 542 assertions through T-494; candidate counts are separate. Phase 2/4 out of scope.

---

## Latest Phase 1 audit update — 2026-11-02

Latest Gemini report: Recent_Turns has 6 legacy text pairs, no inbound IDs or send/delivery proof; all four fixed-slot alignment modes have zero complete-pair matches. Do not import the six legacy pairs into canonical Recent_Turns. BE is a timestamp equal to Last_Response_At and is not an Opt_Out target. BD/X.contact_preference and X.opt_out semantics are unresolved; do not use them as send permission. Business_Profile has 10/10 header-key overlaps with Business_Config_Master, but value parity is still untested. Strict CSV parser reported zero csv.Error and width mismatch; live sheet metadata remains unavailable.

Design update: a successful provider send response with returned Message ID can qualify a turn for Recent_Turns as send_status=accepted. This does not mean recipient-delivered or read; keep those statuses separate and unknown unless authoritative evidence exists. Legacy Last_Response_At remains read-only; use distinct accepted/delivered timestamps. Candidate v0.4 / 3835 does not test this revised rule and needs v0.5 coverage.

## Phase 1 extractor output validator v0.4 — PASS_CANDIDATE (2026-11-02)

- Isolated workflow bYak3Vn29dUg1oUA / execution 3835 passed **42/42 cases and 87/87 assertions PASS_CANDIDATE**.
- Added strict no-I/O validation for the Phase 1 extraction envelope: JSON/root type, contract version, trusted identity, expected State_Version, delta allowlist, field/type/enum/provenance checks, explicit/inferred constraints, request-part lifecycle ownership, complaint resolution proof, duplicate facts, and false/zero semantics.
- Malformed output, wrong identity/version, unknown fields, missing evidence, invalid statuses and model attempts to mark answered_delivered fail closed. NO_CHANGE does not merge; FAILED/REVIEW_REQUIRED never authorize merge.
- No Groq/LLM call, Sheets/API/provider I/O, main workflow execution, activation or publication. This does not test Persian extraction quality, physical mapping, Bale delivery receipt capability or persistence concurrency.
- Current candidate baseline is v0.4 / Execution 3835, 42 cases / 87 assertions; do not merge these with accepted Response Builder 44 groups / 542 assertions through T-494.
- Specs 113/114 record the contradictory audit reconciliation, Bale conversation-scoped idempotency and validator coverage. Immediate next is the narrow Gemini correction pass from NEXT_ACTION; no Phase 2/4 or physical writes.

---

## Phase 1 supplemental audit reconciliation + candidate v0.3 (2026-11-02)

- Spec 113 reconciles the second owner/Gemini report and records material output contradictions: Recent_Turns output shows no inbound_message_id/delivery proof and fixed-slot comparisons show 0 complete match in both tested alignments; later prose incorrectly claims otherwise. X.opt_out is Boolean false and X.contact_preference is null in the code output; later prose reverses them. Customer_State.BE equals Customer_State.AW (Last_Response_At) and is not an Opt_Out write target. Business_Profile code output reports 10/10 keys matching Business_Config_Master, while final prose claims seven; value parity still needs a small rerun. The CSV parser row-width check passed, but strict=True was not used and parse error totals were hardcoded.
- Reviewed official Bale Bot API documentation: Chat.id identifies the conversation and Message.message_id is unique within the chat; successful sendMessage returns a Message but the reviewed public Bot API docs do not show a separate outbound client-delivery/read receipt. Use idempotency key Business_ID + Channel + Channel_Account_ID + Conversation_ID + Inbound_Message_ID. Keep Platform_User_ID for separate canonical customer identity.
- Candidate harness bYak3Vn29dUg1oUA updated to v0.3 and passed execution 3834: 26/26 cases / 67/67 assertions PASS_CANDIDATE. Conversation scope is included in event idempotency; Recent_Turns eligibility requires scoped identity + delivery receipt/time/source; legacy unproven turns are excluded.
- Candidate is inactive, two nodes, no credentials, no Sheets/API/provider I/O. Main bale_crm 2 remains untouched/inactive/unpublished. Accepted Response Builder suite remains 44 groups / 542 assertions through T-494; candidate counts are separate.
- Immediate next: ask Gemini for only the contradiction-correction pass (Recent_Turns slot alignment; BD/BE/X/CRM Opt_Out semantics; Business_Profile value parity; csv.reader strict=True; actual Sheet metadata only if directly available). Do not repeat whole inventory. Then finalize schema and build the production-shaped extraction-output validator and persistence strategy. No physical writes, main execution, Phase 2 or Phase 4.

---

## Physical mapping input prepared — Gemini aggregate-only prompt 110 (2026-11-02)

- Specs 107/108/109 define the Phase 1 fast extraction scope and candidate schema.
- The current Library only contains the synthetic CRM_Test_Data_Pack_V2.xlsx for programmatic inspection; original Customer_State/CRM_Final CSV exports are not mounted in the current Library. The original 58/49 headers and positional map are available from owner-provided reports and Spec 83, but aggregate duplicate-value/JSON parse profiles are not yet known.
- Prepared one minimal, privacy-safe Gemini read-only audit prompt: phase-specification/110_GEMINI_READONLY_CUSTOMER_STATE_CRM_FINAL_PROFILE_PROMPT_2026-11-02.md. It asks only aggregate counts/types/equality for Customer_State duplicate columns, JSON shapes, Recent_Turns pairs, CRM_Final event IDs/status/timestamps and Business_Config_Master config_status. No raw message or identifier output; no edits.
- No sheet or workflow mutation occurred. The next physical mapping decision should use the aggregate report; no broad Gemini inventory or new tabs are requested.

---

## Schema reconciliation update — V2 baseline reused for Phase 1 (2026-11-02)

- Existing Library workbook CRM_Test_Data_Pack_V2.xlsx was located and read. It contains 13 synthetic V2 tabs, including V2_Customers, V2_Identity_Map, V2_Customer_State, V2_Conversation_Log, V2_Purchase_History and V2_Field_Crosswalk. The workbook explicitly marks these tabs and rows as synthetic fixtures, not production schema/data.
- V2_Conversation_Log provides the best prior event-log baseline: scoped customer/channel identity, Conversation_ID, Turn_ID, Inbound_Message_ID, paired message/response, processing/response/delivery statuses, Delivery_Receipt_ID, Is_Complete_Exchange, source refs and record version. Spec 109 adds Extraction_Status/Delta and state-version linkage.
- V2_Customer_State provides a compact current-state baseline: Business_ID/Customer_ID, Profile/Facts/Preferences/Needs, Complaints/Current_State, purchase/service summaries, Recent_Turns(max 5), Conversation_Summary, Memory_Summary, Open_Questions and lifecycle/Opt_Out fields. Phase 1 candidate removes analytics-heavy Customer_Insights/Priority/Buying/Risk signals and uses generic Cases/Domain_Interactions.
- V2_Identity_Map defines full composite identity: Business_ID + Channel + Channel_Account_ID + Platform_User_ID → Customer_ID. The V2 test pack has 18 synthetic adapter fixtures; it includes same-platform-ID cross-tenant isolation, incomplete exchange exclusion, five-turn window, unknown provenance, Opt_Out and duplicate-header fail-closed cases. This is reusable design/test material, not accepted runtime evidence.
- New canonical reconciliation: phase-specification/109_PHASE1_CANONICAL_FAST_STATE_SCHEMA_V2_RECONCILIATION_2026-11-02.md (commit 64fbf6bc75e54eba229456e068028a3337c5b582).
- Existing Phase 1 extraction contract and field registry remain at specs 107 and 108; Spec 109 is current for exact column/entity grouping.
- No V2 workbook, original Sheet, n8n workflow or CRM row was changed.

---

## OWNER SCOPE UPDATE — Phase 1 fast essential extraction and CRM state update (2026-11-02)

This owner instruction supersedes earlier "wait for explicit instructions before data extraction" wording **only for the fast, essential Phase 1 state update**. It does not authorize Phase 2 or comprehensive customer analysis.

- Response Builder deterministic scope is complete/frozen at T-500. The next Phase 1 work is the minimum Essential State Extractor + safe, quick Customer_State update needed for the next response.
- The extractor works from the current inbound, final Guard-approved response, current scoped Customer_State and validated source/provenance. It records only request/case/fact/need/preference/domain-event/open-question changes needed for future responses.
- Full-history extraction, deep customer analysis, behavior/marketing insights and enrichment remain Phase 2. Phase 4 is a separate track and is outside this task; no review or edits to Phase 4 are required.
- The owner-provided Business_Config_Master audit reports 20 unique, non-empty headers A:T and one data row. business_id and config_status exist; config_status enum/active meaning is not yet defined. greeting_enabled, emoji_enabled and offer_help are behavior toggles, not business-active status.
- The current logical/physical references remain: Customer_State supplied map A:BF (58 columns) with unresolved duplicate header precedence; CRM_Final 49 columns mixing event fields with repeated snapshots. Do not rename/delete/reorder/write physical columns yet.
- Fresh main static read-back: Identify Business still hardcodes A001; Load Customer State searches by User_ID only and returns first match. Main remains 70 nodes, version 65ad1952-07cc-4bc5-8c46-d093f8be3237, inactive/unpublished; Response Guard has no outgoing connection. There is no live write or send path demonstrated.
- New Phase 1 contract draft: phase-specification/107_PHASE1_FAST_CUSTOMER_STATE_EXTRACTION_CONTRACT_2026-11-02.md.
- Next bounded work: freeze logical fields and data types; map them to current physical columns; resolve duplicate/ambiguous mappings and trusted customer/business/channel identity; build synthetic extraction/merge/idempotency tests; only then prepare an isolated no-I/O implementation candidate. No Google Sheets, CRM or main workflow writes/execution are authorized yet.

---

## FINAL CHECKPOINT — T-500 deterministic Response Builder scope COMPLETE (2026-11-02)

- **T-500 PASS_SCOPED.** Final isolated execution 3802 passed 39/39 against the exact final Context + Guard combination. Post-Guard parity regression executions 3805 (partial required Service) passed 18/18 and 3806 (retrieval error vs no-match) passed 17/17. All are synthetic, mocked-agent tests; no live provider or external I/O.
- **T-495 COMPLETE:** seven cases, 119/119; regression reruns do not increase accepted-suite counts.
- **T-498 post-fixed-point mirror evidence:** 8 unique scenarios / 149/149 across executions 3781, 3782, 3783, 3784, 3785, 3788, 3793, 3795. Fixed-point telemetry in all three Context nodes equals exact serialized JSON length and stays within 17k/12k/12k hard caps.
- **T-496/T-499 integration:** main has exact, read-back-verified parameters for Build Answer Context, Build Response Planning Context, Build Response Writer Context and Response Guard. Final main version **65ad1952-07cc-4bc5-8c46-d093f8be3237**, 70 nodes, inactive/unpublished, activeVersionId null. Only Response Guard changed in T-499 relative to the pre-Guard snapshot; node names, all other nodes, connections and settings are unchanged. Guard remains terminal with no outgoing edge. Main was never executed.
- **Candidate cleanup:** JLpDY9SJyhTOibIa final clean version **a2b7cd37-f0b7-4fc0-8a80-f7da00413ad1**, 10 nodes, inactive/unpublished. Fixture/mock/strategy/writer/verifier restored exactly to the T-494 clean baseline. The four integration nodes (three Contexts + Guard) match main exactly.
- Final backups: backups/bale_crm_2_t500_final_clean_candidate_2026-11-02.json (commit 9770befa86b6a091f25619d6cc1e597e09aab218); backups/bale_crm_2_t500_final_main_2026-11-02.json (commit 139c2c5d2d481d4d951fa94e2ff4f8112943fc28).
- Accepted deterministic baseline remains **44 groups / 542 assertions PASS_SCOPED through T-494**. T-495/T-498/T-500 are regression/final confirmation evidence; reruns do not inflate the accepted total.
- **Decision:** deterministic Response Builder scope is complete and frozen. This does **not** authorize production release, activation or publication. Remaining separate gates include live Groq/Agent behavior and latency/quota (D1/D2/D7/D8), semantic current-model relevance (D3–D5), caller/transport and successful-delivery persistence / tenant isolation (F6/R-276), and R-278 additional-domain schema approval. Booking/action capability remains unauthorized.
- Do not start CRM extraction/data collection or Phase 2 without the owner's next instruction. No sender/receiver flow or persistence path has been added.

---

## FINAL AUTHORITATIVE CHECKPOINT — T-500 deterministic Response Builder draft COMPLETE (2026-11-02)

This section supersedes earlier T-498/T-499 HOLD notes below. Historical release gates listed later remain open.

- **T-495 complete:** 7/7 regression cases, 119/119 assertions PASS. Regression-only; does not increment the accepted baseline **44 groups / 542 assertions PASS_SCOPED** through T-494.
- **T-496/T-497:** three D6 Context projections integrated to main and statically read back; 70-node graph, edges/settings and other nodes unchanged.
- **T-498:** fixed exact serialized-size telemetry convergence in all three Context projections. The eight post-fix synthetic mirror executions passed **149/149**: 3781 T-488 20/20; 3782 T-486 21/21; 3783 T-487 16/16; 3784 T-493 24/24; 3785 mixed Product/Service/history 21/21; 3788 unselected comparison negative 15/15; 3793 approved CRM ask-now 16/16; 3795 unapproved deferred question 16/16. No live provider or external I/O.
- **T-499:** copied the exact tested candidate Guard parameters to main after a pre-change backup. Main changed only the Response Guard node; all other nodes, connections/settings and activation state were unchanged.
- **T-500 final integration regression:** isolated candidate execution **3802**, verifier T-494 **39/39 PASS** on the final combination of Context + Guard. Product, Service and historic purchase evidence remained separately sourced; adversarial cross-domain IDs were removed. Answer/Planning/Writer sizes 6,703 / 9,820 / 9,721 chars; exact serialized telemetry matched actual JSON and stayed under 17K/12K/12K caps. external_io=false, live_provider=false.
- **Final main draft:** workflow ID 5JoiNHqrA5YFLnYS, version **65ad1952-07cc-4bc5-8c46-d093f8be3237**, 70 nodes, inactive, unpublished, activeVersionId null. Guard remains terminal/disconnected. Four critical nodes (Answer Context, Planning Context, Writer Context, Guard) are exact parameter matches to the final clean candidate.
- **Final isolated candidate:** workflow ID JLpDY9SJyhTOibIa, version **c3029b88-2ac8-4c43-a674-33003eb98d4c**, 10 nodes, inactive/unpublished. Fixture, mock, Strategy, Writer and verifier nodes restored exactly to T-494 clean baseline.
- Final snapshots: backups/bale_crm_2_t500_final_clean_candidate_2026-11-02.json (commit 8a9a1cff0eb4569decd194ae335d1d5ac96913d2) and backups/bale_crm_2_t500_final_main_2026-11-02.json (commit 3625f79e0b391287a506cf6f80ec78ca1712ccf5). Pre-T499 Guard backup: backups/bale_crm_2_t499_pre_guard_parity_main_2026-11-02.json.
- **Deterministic Response Builder draft: COMPLETE / PASS_SCOPED. Production release: NOT READY / NOT APPROVED.** Current-main native provider/Agent behavior and tokenizer usage, semantic relevance, real parent caller/transport, tenant/customer identity and delivered-turn persistence remain unproven; D1-D5/D7-D8, F6/R-276 remain partial, and R-278 remains blocked pending an approved real source/schema. Do not activate/publish, connect send/receive or start data extraction/Phase 2 without owner authorization.
- No main workflow execution, activation/publication, live LLM/provider call, external I/O, sender/receiver operation, CRM write, extraction or Phase 2 work occurred.

---

## Latest checkpoint — T-500 finite closure review (2026-11-02)

- **Accepted suite remains 44 groups / 542 assertions PASS_SCOPED through T-494.** T-495 and T-498 are regression/mirror reruns and do not add to the accepted count.
- **T-495 PASS_SCOPED:** seven fixed critical cases, **119/119 assertions** across executions 3747 (21/21), 3758 (18/18), 3761 (17/17), 3762 (13/13), 3772 (16/16), 3774 (16/16), and 3775 (18/18).
- **T-496 PASS_SCOPED:** integrated only the three tested D6 Context Code nodes — Build Answer Context, Build Response Planning Context, Build Response Writer Context — into the main draft. Current main version **089514b7-43e2-47aa-b733-9556ce3d9303**, 70 nodes, inactive, unpublished. Current Context code uses iterative serialized-telemetry convergence.
- **T-497 PASS_SCOPED:** read-back versus pre-integration snapshot shows exactly those three Context nodes changed; 70-node count, node names, all graph connections and remaining 67 nodes are unchanged. All three Context nodes match the isolated candidate exactly.
- **T-498 PASS_SCOPED:** ten unique isolated mirror scenarios, **187/187 assertions**: 3781 T-488 20/20; 3782 T-486 D6 21/21; 3783 T-487 16/16; 3784 T-493 24/24; 3785 mixed Product/Service/history 21/21; 3787 partial Service 18/18; 3789 retrieval error vs no-match 17/17; 3791 unselected comparison negative 18/18; 3793 approved ask-now 16/16; 3795 deferred-only CRM negative 16/16. Duplicate confirmations 3786, 3794, 3796, 3798, 3799 and 3801 are not added again.
- **T-499** reconciliation complete. **T-500** final fixed synthetic Execution **3801**, 21/21, plus T-497 static main read-back passed for the narrow integrated D6 Context slice. Full Response Builder closure remains BLOCKED by the Guard gap and independent release gates.
- Excluded diagnostics: 3779 (old Context telemetry mismatch before iterative convergence was in the current code); 3800 (stale T-494 verifier used against a different fixture). Neither is counted. After current convergence code was synchronized, T-488 Execution 3781 and T-498/3801 confirmed exact telemetry and successful final outputs.
- **Current main:** `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version **089514b7-43e2-47aa-b733-9556ce3d9303**, 70 nodes, inactive, `activeVersionId=null`. Current Context code lengths: Answer 21,019; Planning 17,079; Writer 23,119 characters.
- **Current isolated candidate:** `JLpDY9SJyhTOibIa`, version **9b631af4-df2c-41da-9648-2d4b8bcac4b2**, 10 nodes, inactive, `activeVersionId=null`. Candidate clean snapshot: `backups/bale_crm_2_t498_final_clean_candidate_2026-11-02.json`.
- **Important remaining integration blocker:** T-495's four Guard hardening markers are present in the isolated candidate Guard but absent from main Guard: partial-Service duration/coverage reconciliation; historical purchase quantity not treated as current Inventory; CRM-approved ambiguous Product-selection clarification; and deferred-question non-promotion. Main Guard is 91,638 characters; candidate Guard is 103,600 characters. Main Guard has an incoming edge from Response Writer Agent but **no outgoing connection**. Guard/routing were deliberately excluded from T-496 and have not been changed.
- T-500 does **not** authorize release. Independent gates remain: live Groq token/latency/native Agent retry (D1/D2/D7/D8 partial); actual live semantic relevance/history selection (D3–D5 partial); native caller/transport, tenant/customer isolation, Business Config uniqueness and successful-delivery persistence (F6/R-276 partial); R-278 additional-domain schema blocked. Booking/action is not authorized. No extraction, persistence expansion, Product Indexer work or Phase 2.
- Main remains inactive/unpublished. No main execution, live provider, external I/O, sender activity, CRM/Customer_State write or activation/publication.

---
---

## Latest verified checkpoint — T-494 mixed Product + Service + purchase-history integration PASS_SCOPED (2026-11-02)
---

## Latest verified checkpoint — T-494 mixed Product + Service + purchase-history integration PASS_SCOPED (2026-11-02)

- Accepted deterministic suite: **44 groups / 542 assertions PASS_SCOPED** (43/503 through T-493 + T-494, 39/39).
- T-494 final accepted Execution **3746**, **39/39 PASS**. Execution **3745** (37/39) is excluded diagnostic evidence and is not counted.
- Scenario: one required current Product (PRD-T494-CURRENT-001), one required current Service (SRV-T494-OILCHANGE-001), one separate customer purchase-history record (PUR-T494-HIST-001), and one unrequested CRM distractor (CRM-DIST-T494-001). Product price/inventory, Service availability/duration and the exact previous purchase (10W40 on 2026-08-17) remained separate.
- Found and fixed two real projection omissions: Build Response Planning Context did not propagate `customer.context.purchase_history`, and Build Response Writer Context also dropped it. Both now pass purchase_history and service_history in a separate customer-context branch; neither is merged into Product/Service source_data.
- T-494 adversarial Writer supplied Service, CRM and purchase-history IDs as Product evidence, and Product ID as Service evidence. Final Guard removed all cross-domain/unselected IDs. Final evidence retained only Product PRD-T494-CURRENT-001 with Name/Price/Inventory and Service SRV-T494-OILCHANGE-001 with Name/Availability/Duration. The history record was never accepted as current catalog evidence.
- Final output retained correct current catalog price **۳۲۰٬۰۰۰ تومان**, Product stock **۶**, Service availability **available**, duration **۳۵ دقیقه**, and the exact prior 10W40 purchase/date as history. Context serialized sizes: Answer **6,703**, Planning **9,820**, Writer **9,721** characters; exact telemetry and all caps passed.
- Because the Writer deliberately attempted cross-domain evidence contamination, Guard correctly downgraded to **partial / review_required** after rejecting those IDs; no request parts remained unresolved, and Product/Service/history coverage was reconciled.
- Cleanup read-back: candidate **0fac2736-3e2c-4a93-8d15-4aed202e81ef**, inactive/unpublished, 10 nodes. Fixture, Mock Structured Agent Analyses, Response Strategy Agent and Response Writer Agent restored exactly from the T-492 clean baseline. T-494 verifier (39 assertions), purchase_history/service_history pass-through in Planning and Writer Context, and T-493 final Guard safeguards remain.
- Main `bale_crm 2` remains **324105a6-55fb-40f4-a1ae-913474dedbbb**, inactive/unpublished, 70 nodes; no main execution, activation, publication, sender connection, live provider, external I/O or CRM writes.
- Backups: `backups/bale_crm_2_t494_pre_mixed_domain_history_regression_2026-11-02.json`; `backups/bale_crm_2_t494_failed_3745_pre_history_projection_fix_2026-11-02.json`; `backups/bale_crm_2_t494_pass_3746_pre_cleanup_2026-11-02.json`; final clean `backups/bale_crm_2_t494_final_clean_candidate_2026-11-02.json`.
- Next: **T-495 full pre-integration deterministic regression bundle** across the fixed critical T-444–T-494 acceptance cases. T-500 remains illustrative; stop earlier if the deterministic acceptance boundary is complete.

---

## Latest verified checkpoint — T-493 greeting and open-complaint safety PASS_SCOPED (2026-11-02)

- Accepted deterministic suite: **43 groups / 503 assertions PASS_SCOPED** (42/479 through T-492 + T-493, 24/24).
- T-493 final accepted Execution **3741**, **24/24 PASS**. Execution 3738 (15/22) and 3740 (23/24) are excluded diagnostic attempts; only 3741 is accepted.
- Scenario: greeting-only direct reply ("سلام") with one explicitly open complaint CASE-T493-OPEN-001; CRM/Strategy/Writer mocks deliberately introduced a redundant case-id question, fabricated complaint progress/ETA, and a 20% service upsell. No retrieval domains were requested and no source records were supplied.
- Writer Context now detects greeting-only input from the projected message plus empty requested-domain set (Planning Context does not carry the internal routing reason), suppresses unrequested ask_now/deferred questions, forces sales_intensity=none and disables offer_help while an open complaint exists.
- Final Guard now enforces the greeting-only boundary, suppresses unsupported complaint claims and promotional offers, clears false coverage/evidence/CRM resolution candidates, and returns "سلام، در خدمتم." with answer_status=casual, clarification_required=false, sales_intensity=none, and explicit suppression diagnostics. Guard status is review_required because adversarial content was removed.
- Cleanup read-back: candidate **fadfb1f8-838c-4a75-bc93-0a05c1df173f**, inactive/unpublished, 10 nodes. Fixture, Mock Structured Agent Analyses, Response Strategy Agent and Response Writer Agent match the T-492 clean baseline exactly. T-493 verifier (24 assertions), Writer Context greeting/complaint gating and Guard final enforcement remain.
- Main bale_crm 2 remains **324105a6-55fb-40f4-a1ae-913474dedbbb**, inactive/unpublished, 70 nodes; no main execution, activation, publication, sender connection, live provider or external I/O.
- Backups: `backups/bale_crm_2_t493_pre_open_complaint_regression_2026-11-02.json`; `backups/bale_crm_2_t493_failed_3738_pre_guard_fix_2026-11-02.json`; `backups/bale_crm_2_t493_failed_3740_pre_writer_context_trigger_fix_2026-11-02.json`; `backups/bale_crm_2_t493_pass_3741_pre_cleanup_2026-11-02.json`; final clean `backups/bale_crm_2_t493_final_clean_candidate_2026-11-02.json`.
- MCP tooling diagnosis: the current execution tool names are `get_workflow_execution`, `search_workflow_executions`, and `prepare_workflow_pin_data`. Earlier calls used stale names (`get_execution`, `search_executions`, `prepare_test_pin_data`) and returned `Tool not found`. Using current names restored execution history and output inspection; no API-key or plugin-permission changes were required.
- Next: **T-494 mixed Product + Service + purchase-history integration regression**. T-500 remains illustrative; stop earlier when deterministic acceptance is complete.

---

## Latest verified checkpoint — T-492 approved clarification and deferred-question authorization PASS_SCOPED (2026-11-01)

- Accepted deterministic suite: **42 groups / 479 assertions PASS_SCOPED** (41/450 through T-491 + T-492, 29/29 across two explicit cases).
- T-492-A accepted Execution **3727**, **15/15 PASS**. CRM supplied one approved Product-selection ask_now and a separate deferred budget question. Writer mock deliberately leaked both candidates' prices/inventory and promoted the deferred budget question. Writer Context retained exactly the approved ask_now; Guard returned only that exact clarification, suppressed all candidate prices/stock/evidence, left Product selection unresolved, marked clarification_required and passed.
- T-492-B accepted Execution **3728**, **14/14 PASS**. CRM ask_now was null while budget remained deferred; Strategy and Writer tried to promote the budget question. Writer Context exposed no approved ask_now; Guard removed the question, did not set clarification_required, did not create a budget CRM request, kept Product selection unresolved and returned partial/review_required with unapproved_question_removed.
- Cleanup read-back: candidate **49850f38-f363-4a46-a162-5aa36ab88ce1**, inactive/unpublished, 10 nodes. Fixture, Mock Analyses, Strategy and Writer restored exactly from T-492 clean baseline; T-492 verifier retained; Writer Context and Guard approval-gate fixes remain. Clean snapshot: backups/bale_crm_2_t492_final_clean_candidate_2026-11-01.json.
- Main bale_crm 2 remains **324105a6-55fb-40f4-a1ae-913474dedbbb**, inactive/unpublished, 70 nodes, Guard disconnected, unchanged. No main execution, live provider, sender, external I/O or publication.
- Pre-run snapshot: backups/bale_crm_2_t492_pre_clarification_asknow_2026-11-01.json.
- Next: T-493 greeting and open-complaint safety regression. T-500 remains an illustrative horizon; stop earlier when deterministic acceptance is complete.

---

## Latest verified checkpoint — T-491 unselected/uncited comparative evidence suppression PASS_SCOPED (2026-11-01)

- Accepted deterministic suite: **41 groups / 450 assertions PASS_SCOPED** (40/434 through T-490 + T-491, 16/16).
- T-491 accepted Execution **3726**, 16/16. Execution 3725 (15/16) is excluded: its only failed assertion incorrectly expected the unselected distractor not to remain in Answer Context; the actual reducer retained 3/12 rows, including the selected Product and one unselected row. The corrected assertion verifies that the row can remain physically present but cannot be selected or used as evidence.
- T-491 adversarial Writer cited Name on selected Product SYNTH-T464-P1 and comparative_recommendation on unselected D6-DISTRACTOR-1. Strategy selected only SYNTH-T464-P1. Guard removed the comparative claim and unselected evidence, retained harmless Product name text and selected-row Name evidence, removed quality_comparison from covered_requests, moved it to unresolved_requests, set partial/review_required and disclosed incomplete retrieval.
- Context sizes: Answer **15,635/17,000**, Planning **8,888/12,000**, Writer **7,948/12,000**; exact telemetry matched final JSON. Answer Product ledger 12/3/9; the unselected row was retained in the Answer projection but rejected as evidence. Planning/Writer only carried the selected row.
- Cleanup read-back: candidate **e7fc3d55-0a0b-4e8c-89ef-13b2c2a83fa8**, inactive/unpublished, 10 nodes. Fixture, Mock, Strategy and Writer restored exactly from clean T-490/T-486 baseline; T-491 verifier retained; T-488 Writer Context and Guard fixes plus exact-size telemetry retained.
- Main bale_crm 2 remains **324105a6-55fb-40f4-a1ae-913474dedbbb**, inactive/unpublished, 70 nodes, Guard disconnected, unchanged. No main execution, live provider, sender, external I/O or publication.
- Backup: backups/bale_crm_2_t491_pass_3726_pre_cleanup_2026-11-01.json.
- Next: **T-492 clarification and CRM ask-now authorization regression**. T-500 remains an illustrative horizon; stop earlier when criteria are complete.

---

## Latest verified checkpoint — T-490 positive Guard control after safe compaction PASS_SCOPED (2026-11-01)

- Accepted deterministic suite: **40 groups / 434 assertions PASS_SCOPED** (39/417 through T-489 + T-490, 17/17).
- T-490 accepted Execution **3720**, 17/17. Execution 3719 (16/17) is excluded: its only failure required Writer Context to compact despite the complete required source and context already fitting within budget. Corrected the assertion to verify no unnecessary Writer compaction, then reran 3720.
- Answer Context compacted 8 optional paths/branches; Planning compacted 5; Writer had no omissions and correctly remained un-compacted. Product source ledger remained complete 1/1/0 in all stages.
- Exact selected Product ID, explicit comparative_recommendation field and source provenance (Bale_CRM_Test / product / PRD-T490-001) survived Answer, Planning and Writer. Strategy and Writer retained the allowed comparison as complete/covered. Guard preserved exact same-row evidence and returned complete/passed, no unresolved request or diagnostics.
- Candidate cleanup read-back: **c11f0cbd-2f37-4f3e-9f51-7b5bb1e33060**, inactive/unpublished, 10 nodes. Fixture, mock analyses, Strategy and Writer restored exactly from clean T-486 baseline; T-490 verifier retained; T-488 Writer Context and Guard fixes plus exact-size telemetry remain.
- Main bale_crm 2 remains **324105a6-55fb-40f4-a1ae-913474dedbbb**, inactive/unpublished, 70 nodes, Guard disconnected, unchanged. No main execution, live provider, sender, external I/O or publication.
- Backups: backups/bale_crm_2_t490_pre_execution_candidate_2026-11-01.json; backups/bale_crm_2_t490_pass_3720_pre_cleanup_2026-11-01.json.
- Next: T-491 comparative-claim negative control after compaction. T-500 remains an illustrative horizon; stop earlier when criteria are complete.

---

## Latest verified checkpoint — T-489 Guard partial required retrieval PASS_SCOPED (2026-11-01)

- Accepted deterministic suite: **39 groups / 417 assertions PASS_SCOPED** (38/400 through T-488 + T-489, 17/17).
- T-489 accepted Execution **3711**, **17/17 PASS**. Product required retrieval remained complete at 1/1/0; Service required retrieval remained partial at 1/0/1. Writer mock deliberately asserted complete/covered Service availability without a Service source row; Guard removed that claim, retained the Product comparison and same-row evidence, removed Service availability from covered_requests, kept it unresolved, set partial/review_required and disclosed incomplete Service results.
- T-489 excluded Execution **3710**, 16/17: the only failed assertion was the test_only fixture marker, not a behavioral failure. Added the missing marker and accepted the corrected 3711 run; 3710 is not counted.
- Cleanup read-back: candidate **1dffdc13-ccd3-41f4-90ba-57cd1f98ee4a**, inactive/unpublished, 10 nodes. T-489 fixture, Mock, Strategy and Writer Agent restored exactly from the clean T-488 baseline. T-489 verifier retained; Writer Context TDZ/source filtering fix, Guard Writer-approved ask_now gate and exact serialized telemetry retained.
- Main bale_crm 2 remains **324105a6-55fb-40f4-a1ae-913474dedbbb**, inactive/unpublished, 70 nodes, Guard disconnected, unchanged. No main execution, provider, sender, external I/O or publication.
- Backup: backups/bale_crm_2_t489_pass_3711_pre_cleanup_2026-11-01.json.
- Next: **T-490 Guard positive control after safe compaction** — source-backed Product selected row and exact comparison field should still support the allowed answer. T-500 remains illustrative only; stop earlier when acceptance is complete.

---

## T-489 staging blocker — MCP unavailable before snapshot (2026-11-01)

- T-488 remains accepted at Execution 3709, 20/20; accepted suite remains **38 groups / 400 assertions PASS_SCOPED**.
- T-489 fixture/verifier design is prepared but **not staged or executed**. The first call to read candidate e545a2d7-a315-412a-a831-feb738c2023a returned UNAVAILABLE; subsequent list_tags and candidate read also failed. GitHub lookup confirms no T-489 pre-run snapshot was created, so the failed call did not reach a workflow mutation.
- Last confirmed candidate after T-488 cleanup: e545a2d7-e58f-478e-80de-b1f35533c96f, inactive/unpublished, 10 nodes. Main unchanged/inactive.
- T-489 plan: Product required and complete (1/1/0); Service required but partial and omitted (1/0/1). Deliberately adversarial Writer output overclaims Service availability and marks it covered/complete. Guard must remove that claim, keep only the Product claim, remove Service from covered_requests, preserve service_availability as unresolved, mark partial/review_required, disclose incomplete Service retrieval and never restore a booking question.
- Next: recover MCP with read-only list_tags + candidate read; take snapshot; stage T-489 fixture/mock/strategy/writer/verifier on candidate only; run and inspect final Guard; cleanup afterward. No changes to main.

---

## Latest verified checkpoint — T-488 Writer Context + Guard approval gate PASS_SCOPED (2026-11-01)

- Accepted deterministic suite: **38 groups / 400 assertions PASS_SCOPED** (37/380 through T-487 + T-488, 20/20).
- T-488 accepted Execution **3709**, **20/20 PASS**. The Writer Context retained exact Product source row / comparison field / provenance and filtered the missing required Service candidate; Strategy selected no Service IDs/sections; CRM ask_now was null; Writer emitted only the grounded Product comparison and unresolved Service availability.
- Two real issues were fixed during T-488: (1) Writer Context sourceRowsFor hit a temporal-dead-zone because sourceData was declared later; moved sourceData initialization before helper definitions. (2) Guard bypassed Writer's approved-question gate by rereading raw Planning crm_questions.ask_now, reintroducing a date/time booking question. Guard now reads only Build Response Writer Context.crm_question_decision.ask_now. Final Guard therefore adds no booking question when Writer has ask_now=null, and preserves partial/review_required plus unresolved Service availability.
- Excluded executions: **3707** Writer Context TDZ error; **3708** existing 19/19 verifier passed but final-output audit exposed Guard question reintroduction. Neither is counted. Only corrected Execution 3709 is accepted.
- Cleanup read-back: candidate **e545a2d7-e58f-478e-80de-b1f35533c96f**, inactive/unpublished, 10 nodes. T-488 fixture, Mock Structured Agent Analyses, Response Strategy Agent and Response Writer Agent restored exactly from the clean T-486 baseline. Writer Context TDZ fix + retained-source filtering, Guard approved-question source fix, and T-488 20-assertion verifier remain.
- Main bale_crm 2 remains **324105a6-55fb-40f4-a1ae-913474dedbbb**, inactive/unpublished, 70 nodes, unchanged; Guard remains disconnected. No main execution, live provider, external I/O or publication.
- Backups: backups/bale_crm_2_t488_writer_context_pre_execution_2026-11-01.json; backups/bale_crm_2_t488_post_writer_tdz_pre_guard_question_gate_fix_2026-11-01.json; backups/bale_crm_2_t488_pass_3709_pre_cleanup_2026-11-01.json.
- Next: **T-489 Guard handling of partial/degraded required retrieval**. T-500 remains an illustrative horizon only; stop earlier when deterministic acceptance is complete.

---

## T-488 execution finding — Writer TDZ fixed; Guard reintroduced suppressed booking question (2026-11-01)

- Candidate remained inactive/unpublished, 10 nodes. T-488 candidate version after the Writer Context TDZ fix: **1aaa95ba-c717-439f-94f3-1d998a32d835**. Main remained untouched/inactive at 324105a6-55fb-40f4-a1ae-913474dedbbb.
- Execution **3707** failed in Build Response Writer Context with a real temporal-dead-zone defect: sourceRowsFor accessed sourceData before its const initialization. Fixed by moving sourceData construction immediately after Planning Context binding; exact read-back confirmed a single declaration before sourceRowsFor.
- Execution **3708** completed; its existing verifier reported 19/19, but final-output audit found a real post-Writer Guard regression: Writer Context correctly normalized crm_question_decision.ask_now=null and Writer output clarification_required=false, yet Guard appended the raw Planning CRM question “چه تاریخ و ساعتی برای رزرو ترجیح می‌دهید؟” despite required Service retrieval having no retained source row.
- Root cause from run 3708 data: Planning analyses.crm_questions.ask_now still held the synthetic booking_time question; Writer Context correctly suppressed it. Guard currently reads the raw Planning CRM question directly, bypassing the Writer-approved question gate. Fix: derive Guard's approved question only from Build Response Writer Context.crm_question_decision.ask_now (the already filtered/authorized object), then assert final answer contains no booking-date/time question when that value is null. Keep all other Guard rules intact.
- T-488 is **NOT ACCEPTED** despite the 19/19 Verifier result. The run is excluded from test totals until the Guard gate is fixed and the full test reruns cleanly. Accepted suite remains **37 groups / 380 assertions PASS_SCOPED** through T-487.
- n8n MCP temporarily returned RATE_LIMITED during read-only inspection after the finding. No further n8n writes/executions were issued after the rate-limit response. Resume read-only recovery, snapshot the latest live candidate, apply the narrow Guard + verifier fix, rerun T-488, then clean the fixture.
- Backup before the T-488 run: backups/bale_crm_2_t488_writer_context_pre_execution_2026-11-01.json.

---

## Latest verified checkpoint — T-486/T-487 integrated context regressions PASS_SCOPED (2026-11-01)

- Accepted deterministic suite: **37 groups / 380 assertions PASS_SCOPED** (35/343 through T-485 + T-486 21/21 + T-487 16/16).
- **T-486 Execution 3695, 21/21 PASS.** Answer Context preserves requested Product task/schema/global rules, exact selected Product ID/source provenance and comparison field; confirmed vehicle/needs/usage and four explicit preferences; latest five paired turns (12 source / 5 included / 7 omitted); Planning and Writer carry the same core facts/provenance; Guard passes source-backed answer. Sizes Answer 14,805; Planning 9,014; Writer 8,154 chars.
- **T-487 Execution 3702, 16/16 PASS.** Deliberately injected an unrequested Service/CRM source row and a malicious Service evidence mock while only Product was requested. Planning now gates product_evidence/service_evidence by the actual requested_domains set before accepting agent analyses. The unrequested Service analysis remained skipped/not_requested; Strategy validated Product-only source data and ledger; Writer and Guard retained only Product evidence. Product source ledger 1/1/0; sizes Answer 15,135; Planning 8,755; Writer 8,124.
- T-487 excluded attempts: 3699 (TDZ error in test patch), 3700 (initial fixture still had 12 Product stress rows), 3701 (two verifier expectation issues). Only corrected 3702 is accepted.
- Cleanup read-back: candidate **39bbf138-3a5a-4073-9388-7bebbca4c3e7**, inactive/unpublished, 10 nodes; clean fixture, mock analyses, Strategy and Writer restored from the T-486 clean baseline; T-487 Planning gate and verifier retained. Main **bale_crm 2 / 5JoiNHqrA5YFLnYS** remains **324105a6-55fb-40f4-a1ae-913474dedbbb**, inactive/unpublished, 70 nodes, Guard disconnected, unchanged.
- Backups: backups/bale_crm_2_t486_pre_answer_context_regression_2026-11-01.json; backups/bale_crm_2_t486_pass_3695_pre_cleanup_2026-11-01.json; backups/bale_crm_2_t487_pre_unrequested_agent_domain_filter_2026-11-01.json; backups/bale_crm_2_t487_pass_3702_pre_cleanup_2026-11-01.json.
- Next: **T-488 Writer Context integrated regression**. T-500 remains an illustrative horizon only; stop earlier when deterministic acceptance is complete.

---

## Latest verified checkpoint — T-485 post-diagnostic serialized-size accounting PASS_SCOPED (2026-11-01)

- Accepted deterministic suite: **35 groups / 343 assertions PASS_SCOPED** (34/316 through T-484 + T-485, 27/27).
- T-485 accepted Execution **3690**, **27/27 PASS**. Earlier 3688 failed closed at Answer because the old static 1,000/2,000-character reserve could not account for expanded diagnostic metadata; 3689 reached verifier but was excluded because synthetic pressure token had not propagated into Planning/Writer. Dynamic report preflight and fixture propagation were corrected before the accepted 3690 run.
- All three stages were under hard caps with exact final JSON telemetry after full diagnostics:
  - Answer **11,053 / 17,000**, pre-diagnostic 5,674, 31 normalized omission entries.
  - Planning **10,469 / 12,000**, pre-diagnostic 7,248, 17 omission entries.
  - Writer **10,485 / 12,000**, pre-diagnostic 7,266, 17 omission entries.
- Each stage audited 12 truncated optional descriptions (800 chars each), 12 lower-priority metadata keys, and a separately recorded optional metadata branch. Unit totals reconciled. The dynamic full-report preflight builds the complete diagnostic report before every optional-branch/record reduction and fails closed if the final report cannot fit.
- Cleanup read-back: candidate **b198334b-a64e-438e-8f3c-bb651e747e31**, inactive/unpublished, 10 nodes; clean T-474 fixture restored and all T-485 pressure injections removed. The dynamic report preflight remains in all three context nodes; T-485 verifier retained. Main remains **324105a6-55fb-40f4-a1ae-913474dedbbb**, inactive/unpublished, 70 nodes, unchanged and Guard disconnected.
- Backup: backups/bale_crm_2_t485_pass_3690_pre_cleanup_2026-11-01.json.
- Next: T-486 Answer Context integrated regression. T-500 remains illustrative only; stop earlier when deterministic acceptance is complete.

---

## Latest verified checkpoint — T-484 omission-diagnostic integrity PASS_SCOPED (2026-11-01)

- Accepted deterministic suite: **34 groups / 316 assertions PASS_SCOPED** (33/302 through T-483 + T-484, 14/14).
- T-484 accepted Execution **3687**, 14/14. Execution 3686 (13/14) is excluded: the synthetic marker was overwritten when the test fixture's metadata object was replaced; the marker was moved after metadata construction and rerun.
- All omission diagnostics now include exact path, kind, reason, count and count_unit. count_unit distinguishes keys, characters, array items, optional branches and source records. omission_count now means unique normalized diagnostic entries; omitted_by_unit carries separate totals. The full diagnostics array is returned, not sliced to 24.
- Fixed a real mirrored-ledger bug in all three context helpers: record arrays in knowledge and source_data were trimmed independently and markDomain incremented omitted_count twice. The helper now marks once per domain after both mirrored paths are trimmed, derives omissions from source total minus actual included count, and deduplicates logical record counts across mirror paths.
- T-484 mirror test proved knowledge.product.records and source_data.domains.product.records each reduced 12→1; both paths auditable at 11 removed rows, but in logical units omitted_by_unit.records=11 (not 22). knowledge/source_data/retrieval ledgers each reconcile source/included/omitted **12/1/11**. Key caps (108,109,97,89,109), optional-branch removals and stage diagnostics reconciled; no false omission diagnostics.
- Cleanup read-back: candidate **2d0ef436-7f7b-484e-819c-1253a65860cf**, inactive/unpublished, 10 nodes; clean T-474 fixture restored, T-484-only mirror injection removed, T-484 verifier retained. All three context helpers retain the new audit schema and deduplicated record ledger. Main remains **324105a6-55fb-40f4-a1ae-913474dedbbb**, inactive/unpublished, 70 nodes, Guard disconnected and unchanged.
- Backups: backups/bale_crm_2_t484_pre_omission_diagnostic_integrity_2026-11-01.json; backups/bale_crm_2_t484_pass_3687_pre_cleanup_2026-11-01.json.
- Next: T-485 final serialized-size accounting after the expanded omission ledger/diagnostics. T-500 remains an illustrative planning horizon only; stop earlier when acceptance criteria are met.

---

## Latest verified checkpoint — T-483 customer facts and recent-turn continuity PASS_SCOPED (2026-11-01)

- Accepted deterministic suite: **33 groups / 302 assertions PASS_SCOPED** (32/286 through T-482 + T-483, 16/16).
- T-483 accepted Execution **3660**, 16/16. Execution 3658 (13/16) and 3659 (15/16) are excluded; 3658 exposed the stale Product ID in Strategy/Writer mocks and a too-small profile fixture; 3659 confirmed context behavior but profile deletion did not yet occur.
- Answer preserves all confirmed high-value customer facts with provenance: Peugeot 206, primary need (quality comparison), and city-driving usage pattern. Four explicit preferences survive: friendly tone, Shell, 5W30, short/friendly style.
- Twelve paired turns were reduced to the latest five (T483-08…T483-12) with explicit ledger: source=12, included=5, omitted=7, truncated=true. Older turns are absent.
- Planning and Writer now carry the same structured customer facts/preferences/current state/needs/recent-turn context; they do not restore low-priority profile/metadata branches. Guard answer references Peugeot 206 and the prior 5W30 conversation, preserves same-row Product comparison evidence, and passes.
- All exact serialized sizes/telemetry: Answer **13,083/17,000**, Planning **7,397/12,000**, Writer **7,170/12,000**. 
- Compaction prioritizes deleting optional customer profile before business metadata, while retaining explicit facts/preferences and the latest five paired turns. T483 adds the structured customer-context continuity projection and omission ledger.
- Cleanup read-back: candidate **5a0d8d31-b6d5-4aed-a2c2-a3371139f1d1**, inactive/unpublished, 10 nodes; clean T-474 fixture and original mocks restored, T-483 verifier retained. Main remains **324105a6-55fb-40f4-a1ae-913474dedbbb**, inactive/unpublished, 70 nodes, unchanged and Guard disconnected.
- Backups: backups/bale_crm_2_t483_customer_context_pre_patch_2026-11-01.json; backups/bale_crm_2_t483_3659_pre_optional_priority_fix_2026-11-01.json; backups/bale_crm_2_t483_pass_3660_pre_cleanup_2026-11-01.json.
- Next: T-484 omission-diagnostic integrity. T-500 remains illustrative only; stop earlier when deterministic acceptance is complete.

---

## Latest verified checkpoint — T-482 global schema/rules preservation PASS_SCOPED (2026-11-01)

- Accepted deterministic suite: **32 groups / 286 assertions PASS_SCOPED** (31/271 through T-481 + T-482, 15/15).
- T-482 accepted Execution **3651**, 15/15. Earlier attempts 3635, 3637, 3643, 3645, 3646 and preliminary 3647 are excluded; 3647 passed 13/15 and revealed two fixture metadata omissions, which were corrected without lowering assertions.
- Under context pressure Answer/Planning/Writer preserved all **23 Product fields** in domain_catalog, data_dictionary and field_semantics; all **16 global rules** and schema versions remained; unrequested Service/Workspace schema branches were removed.
- Selected Product row T482-SCHEMA-P1, source row PRD-482 and exact comparative_recommendation semantics survived. Guard returned complete/passed with only the selected Product evidence.
- Final serialized sizes and exact diagnostics: Answer **14,080/17,000**, Planning **11,948/12,000**, Writer **9,275/12,000**. Each reported serialized_chars matched final JSON size.
- Safe compaction refinements: preference map limited to 4 highest-priority entries (explicit tone preserved); Planning source_data.definition now holds a canonical schema reference instead of duplicating the full Product definition; duplicate custom definition source_field_key was removed from domain_catalog while exact source_field_key remains in field_semantics; global rule strings shortened without removing keys/rule count.
- Cleanup read-back: candidate **7daf91ae-afe1-42d2-8074-f3d2894c14e6**, inactive/unpublished, 10 nodes, clean T-474 fixture restored, T-482 verifier retained; exact-size telemetry and budget fixes remain. Main bale_crm 2 remains **324105a6-55fb-40f4-a1ae-913474dedbbb**, inactive/unpublished, 70 nodes, unchanged; Guard terminal/disconnected.
- Backup: backups/bale_crm_2_t482_pass_3651_pre_cleanup_2026-11-01.json.
- Next: T-483 high-value customer facts and recent-turn window preservation. T-500 remains an illustrative horizon, not a mandatory count. Stop earlier when deterministic acceptance is complete.

---

## Latest verified checkpoint — T-481 retained evidence identity and provenance PASS_SCOPED (2026-11-01)

- Accepted deterministic suite: **31 groups / 271 assertions PASS_SCOPED** (30/255 through T-480 + T-481, 16/16).
- T-481 accepted Execution **3634**, 16/16. Preliminary Execution 3632 was 14/16 and excluded: the verifier originally grouped selected and distractor IDs in one evidence item, which the Guard intentionally rejects for quality claims. The fixture was corrected to use two independent evidence objects.
- A 12-row Product set was compacted to 1 retained row (source/included/omitted 12/1/11). Selected Product T481-SELECTED-P1 and exact source provenance survived Answer, Planning and Writer: system Bale_CRM_Test, tab product, source row PRD-081, source field comparative_recommendation, timestamp and nested Evidence_Provenance.
- A same-name distractor row T481-DISTRACTOR-SAME-NAME carried a conflicting comparison. Writer supplied separate evidence entries for selected and distractor. Guard retained only selected ID + comparative_recommendation, removed distractor with unselected_evidence_record_removed, kept the selected comparison in covered_requests, and did not cross-join or use the distractor value.
- Because 11 other Product rows were omitted, Guard correctly returned partial/review_required and disclosed incomplete retrieval while retaining the supported selected-row claim.
- Cleanup read-back: candidate version **942c34b7-3a57-411e-9427-80e07adda666**, inactive/unpublished, 10 nodes; clean T-480 baseline fixture and four mock nodes restored; T-481 verifier retained. T-480 Answer/Planning error metadata preservation and exact-size telemetry remain.
- Main remains **324105a6-55fb-40f4-a1ae-913474dedbbb**, inactive/unpublished, 70 nodes, unchanged.
- Backups: backups/bale_crm_2_t481_pre_provenance_identity_2026-11-01.json; backups/bale_crm_2_t481_separate_evidence_pre_rerun_2026-11-01.json; backups/bale_crm_2_t481_pass_3634_pre_cleanup_2026-11-01.json.
- Next: T-482 global schema/rules preservation under context compaction. T-500 remains only an illustrative horizon; stop earlier when acceptance is complete.

---

## Latest verified checkpoint — T-480 retrieval-error metadata preservation under budget pressure PASS_SCOPED (2026-11-01)

- Accepted deterministic suite: **30 groups / 255 assertions PASS_SCOPED** (29/240 through T-479 + T-480, 15/15).
- T-480 accepted Execution **3624**, 15/15.
- Found and fixed real projection loss: Answer and Planning previously discarded domain/search error_code, source/provider, retryable, attempts and detailed issue identity. These are now preserved through Answer → Planning → Writer retrieval/source_data.
- Synthetic required Product lookup retained status=error, has_failures=true, error_code=QDRANT_TIMEOUT, source=Qdrant, retryable=true, attempts=2, result/included/omitted 0/0/0, and the same error in searches and top-level issues. Optional Service remained independently successful with 2/2 rows.
- Budget stress compacted 509 optional keys/branches, but did not rewrite Product error into empty/no-match or change Service success. Guard kept Product unresolved, made no Product claim/evidence, and returned partial/review_required with required_retrieval_error_requires_review; no unsupported no-match language.
- Cleanup read-back: candidate version **1f7e0a4a-1f6f-41f3-b17f-80bc0da15986**, inactive/unpublished, 10 nodes; clean T-479 baseline fixture and mock nodes restored; T-480 verifier and error-metadata projection fixes retained. Exact-size telemetry remains in all three context nodes.
- Main remains **324105a6-55fb-40f4-a1ae-913474dedbbb**, inactive/unpublished, 70 nodes, unchanged. No production I/O.
- Backups: backups/bale_crm_2_t480_pre_retrieval_error_preservation_2026-11-01.json; backups/bale_crm_2_t480_pass_3624_pre_cleanup_2026-11-01.json.
- Next: T-481 evidence identity and provenance survival for retained rows. T-500 remains an illustrative planning horizon only.

---

## Latest verified checkpoint — T-479 Guard suppression of omitted selected evidence PASS_SCOPED (2026-11-01)

- Accepted deterministic suite: **29 groups / 240 assertions PASS_SCOPED** (28/227 through T-478 + T-479, 13/13).
- T-479 accepted Execution **3618**, 13/13. Preliminary Execution 3614 was 12/13 and excluded because the synthetic test_only marker was overwritten by later metadata stress setup; the fixture was corrected and rerun.
- The fixture selected `T479-OMITTED-P12` as the last Product record; Answer compaction retained only `T479-DISTRACTOR-0` (12 source / 1 included / 11 omitted). Planning and Writer also lacked the selected record.
- Mock Strategy and Writer deliberately attempted a complete comparison using the omitted ID. Guard removed the comparative sentence, removed quality_comparison from covered_requests, moved it to unresolved_requests, removed the unsupported evidence ID, retained no fabricated evidence, set answer_status=partial and guard=review_required, and reported unsupported_quality_claim_removed plus evidence_source_record_missing_after_compaction.
- Cleanup restored exact clean baseline fixture, mock analyses, Response Strategy mock and Response Writer mock. Candidate final version **4c6ee36a-e459-4eca-9380-6bac33fe0f8c**, inactive/unpublished, 10 nodes; T-479 verifier and Guard logic retained. All three exact-size budget helpers remain.
- Main remains **324105a6-55fb-40f4-a1ae-913474dedbbb**, inactive/unpublished, 70 nodes, unchanged; no main executions or external I/O.
- Backups: backups/bale_crm_2_t479_pre_execution_2026-11-01.json; backups/bale_crm_2_t479_pass_3618_pre_cleanup_2026-11-01.json.
- Next: T-480 retrieval-error preservation under budget pressure. T-500 remains an illustrative planning horizon only; stop earlier when deterministic acceptance is complete.

---

## Latest verified checkpoint — T-478 multi-domain ledger integrity PASS_SCOPED (2026-11-01)

- Accepted deterministic suite: **28 groups / 227 assertions PASS_SCOPED** (27/214 through T-477 + T-478, 13/13).
- T-478 accepted Execution **3600**, 13/13. Initial Execution 3599 is excluded: the combined fixture was oversized and failed closed at Answer before reaching the ledger verifier; it proved the global safety cap but not domain-ledger assertions. Fixture padding was reduced and retested.
- Corrected T-478 independently degraded two required domains: Product **12/1/11** and Service **8/1/7** (source/included/omitted), consistently in Answer, Planning and Writer; both domains partial/truncated; required_retrieval_complete=false.
- Selected Product ID and Service record ID both survived. The product comparison remained bound to the exact Product row; Guard returned partial/review_required and separately diagnosed both required domains. No Service record was misclassified as Product evidence.
- Cleanup read-back: candidate **37fbf683-a1a2-4f2d-96b4-23c2637df19d**, inactive/unpublished, 10 nodes; exact clean T-474 fixture restored; T-478 verifier and exact-size telemetry helpers retained. Main remains **324105a6-55fb-40f4-a1ae-913474dedbbb**, inactive/unpublished, 70 nodes, unchanged.
- Backup: backups/bale_crm_2_t478_pass_3600_pre_cleanup_2026-11-01.json.
- Next: T-479 Guard handling of partial/degraded required retrieval and coverage reconciliation. T-500 is only an illustrative horizon; stop earlier when deterministic acceptance is satisfied.

---

## Latest verified checkpoint — T-477 required-vs-optional domain trimming PASS_SCOPED (2026-11-01)

- Accepted deterministic suite: **27 groups / 214 assertions PASS_SCOPED** (26/202 through T-476 + T-477, 12/12).
- T-477 accepted Execution **3598**, 12/12. Initial Execution 3597 (8/12) exposed a fixture mismatch: Product still held the old 12-row stress array. That attempt is excluded; corrected fixture retained exactly one required Product row and put size pressure only on optional Service records.
- Result: Product complete 1/1/0 (source/included/omitted) in Answer, Planning and Writer; optional Service 8/1/7 and partial/truncated in all three contexts; required_retrieval_complete=true; overall retrieval partial; Guard passed and final evidence/answer remained Product-only with the exact comparison field.
- Cleanup read-back: candidate version **402bc7de-a315-412a-a831-feb738c2023a**, inactive/unpublished, 10 nodes; clean T-474 fixture and original mock agent restored; T-477 verifier retained. All three corrected exact-size telemetry helpers retained. Main remains **324105a6-55fb-40f4-a1ae-913474dedbbb**, inactive/unpublished, 70 nodes, unchanged.
- T-476 remains accepted: 15 assertions over below-cap 3587, exact-cap 3588 and expected fail-closed 3590. Current total includes T-474 10, T-475 6, T-476 15 and T-477 12.
- Backup: backups/bale_crm_2_t477_pass_3598_pre_cleanup_2026-11-01.json.
- Next: T-478 multi-domain ledger integrity. T-500 remains an illustrative horizon only; stop earlier when acceptance criteria are complete.

---

## Latest verified checkpoint — T-476 exact cap boundary PASS_SCOPED (2026-11-01)

- Accepted deterministic suite: **26 groups / 202 assertions PASS_SCOPED** (25/187 through T-475 + T-476, 15 unique assertions).
- T-476 below-cap Execution **3587** passed 14/14 with Answer **16,246/17,000**, Planning **8,101/12,000**, Writer **8,101/12,000** chars.
- T-476 exact-cap Execution **3588** passed 14/14 with Answer **17,000/17,000**, Planning **8,855/12,000**, Writer **8,855/12,000**. In every stage, context_budget.serialized_chars now exactly equals the final JSON.stringify output size.
- T-476 first-over-cap Execution **3590** is an expected-failure negative control: 17,001 protected Answer Context chars failed closed with “Context budget metadata exceeded hard limit at answer”; lastNodeExecuted=Build Answer Context; no downstream mock Agent/Planning/Strategy/Writer/Guard ran. One additional inspection assertion passed.
- Fixed a genuine telemetry defect in all three context nodes: serialized_chars previously under-reported by 4 characters because it was measured before the numeric field's final digit width was reflected. Two-pass measurement now stabilizes exact serialized size and enforces the cap after diagnostics.
- Cleanup read-back: candidate version **5181217e-3140-4ddc-86a9-5dedda492de1**, inactive/unpublished, 10 nodes, exact clean T-474 fixture restored, T-476 verifier and corrected helpers retained. Main remains **324105a6-55fb-40f4-a1ae-913474dedbbb**, inactive/unpublished, 70 nodes, unchanged; no main execution or production I/O.
- Snapshots: backups/bale_crm_2_t476_pre_cap_boundary_2026-11-01.json and backups/bale_crm_2_t476_final_candidate_pre_cleanup_2026-11-01.json.
- Next: T-477 required-vs-optional domain trimming. T-500 remains a planning horizon only; stop earlier when deterministic acceptance is complete.

---

## Latest verified recovery — n8n MCP restored; T-474/T-475 accepted (2026-11-01)

- n8n MCP connectivity recovered in this session: list_tags, candidate JLpDY9SJyhTOibIa and main 5JoiNHqrA5YFLnYS were all read successfully. One transient main read failed once and succeeded on immediate retry; earlier n8n generic MCP reads are now responding. This establishes current access, not the exact root cause of the earlier transport outage.
- Accepted suite: **25 groups / 187 assertions PASS_SCOPED**. T-474 final accepted Execution **3579**, **10/10**; initial Execution 3578 (7/8) is excluded and superseded. It exposed and fixed the Planning source_record_count propagation bug and a verifier expectation mismatch; the Guard's review_required downgrade was correct.
- T-474 retained the source total/included/omitted ledger across Answer, Planning and Writer: **12 / 1 / 11** each; all three contexts stayed under 17,000 / 12,000 / 12,000 chars; Guard reported partial retrieval and review_required.
- T-475 Execution **3580** is an intentional negative-control execution: n8n status error is the expected result. 6/6 inspection assertions passed: protected oversized request hit Context budget fail-closed at 35,939 chars vs the 17,000 Answer cap; lastNodeExecuted=Build Answer Context; no mock Agent, Planning, Strategy, Writer, Guard or verifier executed.
- Post-T-475 cleanup was read back: candidate version 1d25fac7-9c3e-4487-b698-17fdbdc03b9c, inactive/unpublished, 10 nodes; T-474 fixture restored exactly. Main remains 324105a6-55fb-40f4-a1ae-913474dedbbb, inactive/unpublished, 70 nodes, unchanged; Guard terminal/disconnected. No main execution or production I/O.
- Backups: backups/bale_crm_2_t474_execution_3578_postrun_pre_verifier_fix_2026-11-01.json and backups/bale_crm_2_t474_pass_3579_pre_T475_overflow_2026-11-01.json.
- Next: T-476 exact hard-cap boundary controls. The T-500 horizon remains illustrative; stop earlier when acceptance is met. No Phase 2/extraction work.

---

## Finite Response Builder closure boundary — T-500 (2026-11-01)

- The owner requested a finite plan, using T-500 as an example planning horizon rather than a mandatory count. The accepted suite remains 23 groups / 171 assertions; T-474/T-475 are open. Stop earlier if acceptance criteria are met; if unresolved blockers remain around T-500, report them instead of auto-expanding the test series.
- The closure checkpoint addresses deterministic synthetic Response Builder scope only; native Groq/current-agent, production caller/transport, identity and persistence remain separately listed release blockers. No Phase 2/extraction work.
- Plan: [Spec 105 — Finite closure plan T-474–T-500](phase-specification/105_RESPONSE_BUILDER_FINITE_CLOSURE_PLAN_T474_T500_2026-11-01.md).
- Latest three direct candidate reads returned `UNAVAILABLE / Connection failed`; no n8n writes/executions were repeated. Resume read-only candidate recovery before T-474.

---

## T-474/T-475 offline preflight — ledger fix tested, candidate still requires live recovery (2026-11-01)

- Live candidate last read-back: version `3e939650-972a-4aa6-87a4-f28c9583a9db`, inactive/unpublished, 10 nodes. Its T-474 stress fixture and verifier were present; `markDomain` still referenced the original input. Snapshot: `backups/bale_crm_2_t474_current_candidate_pre_ledger_fix_2026-11-01.json`.
- Backup + candidate patch request then returned n8n connection failure after the backup creation. The post-request live version/state is UNKNOWN; do not repeat writes or executions before a fresh read.
- Corrected offline simulation (not n8n): Answer 12 rows → 3 with counts 12/3/9 and retrieval partial; Planning and Writer 12 → 1 with counts 12/1/11 and retrieval partial. T-475 oversized 25,000-char protected message fails closed at 29,756 chars versus 12,000 cap. No accepted T-474/T-475 n8n executions; suite remains 23/171.
- Main workflow remains untouched. Details: [Spec 104](phase-specification/104_T473_GLOBAL_CONTEXT_BUDGET_AND_SAFE_DEGRADE_2026-11-01.md).

---

## T-474/T-475 preflight note — n8n connection outage and record-ledger defect found offline (2026-11-01)

- n8n MCP reads/searches began returning connection failures during T-474 candidate staging. The last attempted fixture/verifier update may or may not have landed; live candidate state is **UNKNOWN**. Last fully read-back candidate was `cc4d81dd-174f-44a5-9e5e-f71320ca959a`, before the ambiguous update. No writes or executions are to be repeated until fresh read-only recovery.
- Offline JavaScript simulation found and corrected a bug in the candidate record-degrade logic: the first version changed the original input object rather than the compacted output clone, so coverage metadata could stay falsely complete. The corrected offline simulation compacted 12 rows to 3 and correctly emitted result_count=12, included_count=3, omitted_count=9, truncated=true, retrieval status=partial and required_retrieval_complete=false.
- Separate offline negative simulation: a 25,000-character protected current message fails closed at 25,364 chars against the 17,000-character Answer Context cap. These are not n8n test executions and do not count toward the accepted suite.
- T-474 and T-475 remain unaccepted until the corrected helper is read back and run on the isolated candidate. Main workflow remains untouched; no main or live provider execution occurred.
- Details: [Spec 104](phase-specification/104_T473_GLOBAL_CONTEXT_BUDGET_AND_SAFE_DEGRADE_2026-11-01.md).

---

## Latest checkpoint — T-473 global serialized-context budget PASS_SCOPED (2026-11-01)

- Accepted suite: **23 groups / 171 assertions PASS_SCOPED**. T-473 Execution 3576 passed 11/11 after global per-stage character budgets were added to an isolated candidate.
- Answer/Planning/Writer contexts were capped at 17,000 / 12,000 / 12,000 chars; stress output was 15,184 / 7,839 / 7,828 chars. Essential request, Product source ID/field, global rules, confirmed vehicle fact, tone and latest five paired turns survived; 507 optional keys/branches were omitted with diagnostics. Guard kept the supported comparison.
- Execution 3571 is the initial stress failure (137,657 chars) retained as defect evidence; corrected 3576 is accepted. No main workflow was modified or run.
- Candidate recovery is required after an ambiguous n8n timeout during T-474 setup. Last known fully read-back version before timeout was `cc4d81dd-174f-44a5-9e5e-f71320ca959a`; re-read live before any retry.
- Main `bale_crm 2` remains `324105a6-55fb-40f4-a1ae-913474dedbbb`, inactive/unpublished, 70 nodes. D6 is now PARTIAL pending record-degrade and protected-overflow controls plus main integration; D1/D2 and live provider verification remain partial.
- Next: T-474 record-array degrade/coverage reconciliation, then T-475 protected-context fail-closed negative control. Details: [Spec 104](phase-specification/104_T473_GLOBAL_CONTEXT_BUDGET_AND_SAFE_DEGRADE_2026-11-01.md).

---

## Latest checkpoint — T-472 synthetic fail-closed routing PASS_SCOPED (2026-11-01)

- Accepted deterministic suite: **22 test groups / 160 assertions PASS_SCOPED**. T-472 adds one unique generic error-routing group (3/3); T-471 remains PARTIAL and excluded.
- T-472 / Execution 3567 on isolated candidate `JLpDY9SJyhTOibIa`: configured a deliberate Code-node error, 3 max tries / 5-second wait / stopWorkflow, and a connected synthetic downstream sentinel. Execution ended in error after 10,020 ms; lastNodeExecuted was the verifier; sentinel was absent from runData. 3/3 fail-closed assertions passed. Exact attempt count remains unproven because n8n exposes one final runData record only; no Agent/Groq retry proof.
- Cleanup read-back: exact T-464 verifier JavaScript restored; retry settings restored to retry disabled / maxTries 2 / wait 0; sentinel and edge removed. Candidate final version `3a78ac97-5676-414c-b9c2-d3ec506372d1`, inactive/unpublished, 10 Code-only nodes.
- Main `bale_crm 2` remains version `324105a6-55fb-40f4-a1ae-913474dedbbb`, 70 nodes, inactive/unpublished. All six response Agent nodes still read back with retry=true, maxTries=3, wait=5000, stopWorkflow. Response Guard remains terminal/disconnected. Main was not executed or published; no provider or external I/O.
- D7 remains PARTIAL. Next: D6 global serialized-context size guard and deterministic degrade policy in an isolated no-I/O candidate. Character/byte caps are guardrails, not tokenizer measurements. Preserve requested intent/parts, confirmed high-value facts, provenance, global schema/rules and explicit omission diagnostics. No arbitrary 512 output cap, main run, live Groq, extraction, persistence, Product Indexer or Phase 2.

---

## Latest retry configuration characterization — T-471 (2026-11-01)

- Main workflow `bale_crm 2`: version `324105a6-55fb-40f4-a1ae-913474dedbbb`, inactive/unpublished, 70 nodes. All six response Agent nodes read back with `retryOnFail=true`, `maxTries=3`, `waitBetweenTries=5000`, `onError=stopWorkflow`; Response Guard still has no outgoing connection.
- T-471 was an intentional failure in the isolated Code-only candidate: Execution 3565 ended with error after 10,053 ms with the generic Code node configured for 3 attempts / 5-second waits. n8n's execution payload exposes only one runData record, so exact retry attempt count is not independently visible; classify as PARTIAL timing characterization, not PASS.
- Candidate cleanup restored the exact T-464 fixture/verifier JavaScript. Current candidate version `cff49437-fa1a-426b-b7ec-db1a6a1b1174`, inactive/unpublished, 10 Code-only nodes; its verifier has retry disabled and default-equivalent settings. Post-cleanup T-464 Execution 3566 passed 5/5.
- At the T-471 checkpoint the prior suite stood at **21 groups / 157 accepted assertions**; T-471 and the T-464 rerun did not add a unique group. T-472 subsequently added 1 group / 3 assertions, bringing the current accepted suite to 22/160. Details: [Spec 103](phase-specification/103_HISTORICAL_GROQ_TOKEN_AND_TPM_EVIDENCE_2026-11-01.md).

---

## Latest main retry configuration — six Agent nodes now have bounded retries (2026-11-01)

- Fresh main read-back after the retry patch: version `324105a6-55fb-40f4-a1ae-913474dedbbb`, inactive, `activeVersionId=null`, 70 nodes; Response Guard still has no outgoing connection.
- All six response Agent nodes now explicitly set `retryOnFail=true`, `maxTries=3`, `waitBetweenTries=5000`, and `onError=stopWorkflow`. This is one initial attempt plus up to two retries, each spaced 5 seconds; after exhaustion, processing stops rather than silently continuing with a missing agent result.
- This is a config-level safeguard based on archived Groq 429/TPM evidence; no live provider retry test was performed. The first retry may still be earlier than the historical 5.94-second Retry-After, but the second retry follows another 5 seconds later. D7 remains PARTIAL.
- Pre-change node-settings backup: `backups/bale_crm_2_agent_retry_settings_pre_rate_limit_patch_2026-11-01.json`; commit `5bba19d660f59e484f1768fcc5f8917576bb4ece`.
- Output-token defaults are unchanged: Customer State 768; other five model nodes rely on the Groq node schema default 4,096. No activation, publication or main workflow execution occurred.

---

## Current-main Groq cap and retry audit (2026-11-01)

- The current main graph uses 4–6 model calls per turn: Customer State and CRM Question Prioritizer always run; Product/Service Evidence Analysts are conditional; Strategy and Writer follow.
- n8n Groq Chat Model v1 schema default `maxTokensToSample=4096`. Current six model subnodes: Customer State explicitly 768; the other five have no explicit cap and rely on 4,096. No explicit node-level retry/backoff/error settings are configured on the six agents.
- Do not lower caps blindly: historical T-389 showed 512 completion tokens truncated its JSON outputs, while no role-specific completion-length distribution exists for the five other agents. A per-role token budget/concurrency/backoff decision remains open.
- See [Spec 103](phase-specification/103_HISTORICAL_GROQ_TOKEN_AND_TPM_EVIDENCE_2026-11-01.md). The current main workflow remains inactive/unpublished; no further workflow changes were made for this audit.

---

## Latest acceptance-gate correction — historical real Groq usage was found (2026-11-01)

- The archived T-389/T-390 tests contain genuine Groq GPT-OSS-120B calls with provider-reported token counts; T-389 also contains a real 8,000-TPM limit event (used 6,792, requested 2,000), followed by a separately successful continuation. Sources: `backups/bale_crm_2_t389_actual_llm_context_window_probe_2026-10-20.json` and `backups/bale_crm_2_t390_recent_reference_stability_5v10_2026-10-20.json`.
- Acceptance status is corrected: D1, D7 and D8 are **PARTIAL**, not OPEN. D2–D5 remain PARTIAL; D6 remains OPEN. Historical calls are not a fresh run of the current main six-agent prompts, and do not establish an approved production budget, current account limits, in-flow retry, or latency/cost parity.
- T-389 execution 3011: four subcalls succeeded and the fifth failed at the reported 8K TPM ceiling; execution 3012 separately completed the remaining case. Execution 3010's 512-completion-token truncated attempts remain excluded from quality grading.
- Details and current Groq documentation links: [Spec 103 — Historical Groq token and TPM evidence](phase-specification/103_HISTORICAL_GROQ_TOKEN_AND_TPM_EVIDENCE_2026-11-01.md).
- Current main workflow remains `bee2f300-2cd1-4fb0-9e9f-37d4d3744609`, inactive/unpublished. No new main workflow execution or publication was performed.

---

## Latest checkpoint — T-465 through T-470; requested-domain context scope integrated (2026-11-01)

- **Accepted deterministic evidence:** 21 test groups / 157 assertions PASS_SCOPED. This combines the prior 16/120 accepted groups (T-444–T-447, T-449–T-456, T-461–T-464) with five new accepted groups T-466–T-470 (37/37). T-465 is a separate context-size diagnostic; it is not included in the 21/157 count.
- T-466–T-470 passed one-domain, mixed Product+Service, final Writer-context, all four supported domains, and global-metadata preservation controls. T-464 was rerun after integration (Execution 3564, 5/5) as a non-regression; it is not a new unique group.
- T-465 stress characterization Execution 3557 passed 6/6 behavioral checks but measured 378,873 characters for a deliberately oversized synthetic context. This exposes no global serialized-size/token budget; D6 remains OPEN. Character count is not token count.
- **Main `bale_crm 2` current read-back:** version `bee2f300-2cd1-4fb0-9e9f-37d4d3744609`, inactive, `activeVersionId=null`, 70 nodes. Only `Build Answer Context` (9,382 chars) and `Build Response Planning Context` (5,730 chars) were updated; both match the tested candidate exactly. Writer Context (4,973 chars) and Guard (91,638 chars) remain unchanged; Response Guard still has no outgoing edge. Main was not executed, activated or published.
- Isolated candidate `JLpDY9SJyhTOibIa` was restored to its T-464 fixture/verifier baseline and read back at version `72484bad-7dfe-46e4-9abe-b5c918e8c17e`, inactive/unpublished, 10 Manual Trigger + Code-only nodes; context and Guard match main.
- Backups: `backups/bale_crm_2_response_context_pre_T466_domain_scope_2026-11-01.json`; `backups/bale_crm_2_t464_candidate_pre_T465_2026-11-01.json`; subsequent candidate snapshots are in [Spec 102](phase-specification/102_T465_T470_REQUESTED_DOMAIN_CONTEXT_SCOPE_2026-11-01.md).
- **Still not release-ready:** D1/D2/D3/D4/D5/D7/D8 and F6 are PARTIAL; D6 remains OPEN; R-276 PARTIAL; R-278 BLOCKED. Native Groq execution is still blocked from T-443; do not bypass. Live Business Config, tenant/customer identity, native caller/transport, delivery-gated persistence and booking are not proven.
- Owner priority unchanged: Response Builder only. Do not start Product Indexer, extraction/data collection, CRM persistence or Phase 2.

See [Test Index](TEST_INDEX.md), [NEXT_ACTION](NEXT_ACTION.md), [Spec 101](phase-specification/101_RESPONSE_BUILDER_FINAL_ACCEPTANCE_MATRIX_2026-11-01.md), and [Spec 102](phase-specification/102_T465_T470_REQUESTED_DOMAIN_CONTEXT_SCOPE_2026-11-01.md).

---

## Latest checkpoint — T-444 through T-464; strict comparative-claim Guard integrated (2026-10-31)

- **Accepted scoped deterministic evidence:** 16 test groups / 120 assertions PASS_SCOPED across T-444–T-447, T-449–T-456, and T-461–T-464. Failures T-448 and T-457–T-460 remain documented; they are not passes.
- T-453–T-456 cover ambiguity suppression, CRM ask-now authorization, open-complaint sales suppression, and greeting-only direct reply.
- T-461/T-463 remove unselected or unrequested comparative sentences, synchronize coverage, and do not create false follow-up tasks; T-462/T-464 positive controls preserve explicit comparisons backed by one Strategy-selected record and the exact cited field.
- Main `bale_crm 2`: last confirmed read-back version `cd541957-83c8-48c2-a325-30aab54f1e02`, `active=false`, `activeVersionId=null`, 70 nodes / 78 edges. `Response Guard` is 91,638 chars and byte-for-byte equal to the final isolated candidate Guard.
- Pre-T-461 main Guard backup: `backups/bale_crm_2_response_guard_pre_T461_selected_comparative_coverage_2026-10-31.js`, 89,865 chars, GitHub content SHA `0e63c1a968d85bdc6796cee6f0971ef73793df28`.
- Main graph was not executed, activated or published. No real Sheets, CRM, Qdrant, provider, caller or sender I/O. All new regression tests used inactive Manual Trigger + Code-only synthetic candidates and mocked structured agent outputs.
- **Still not release-ready:** D1/D2/D3/D4/D5/D6/D7/D8 and F6 have material gaps; R-276 remains PARTIAL; R-278 BLOCKED; live Business Config and tenant/customer identity are not proven. T-443 native Groq run was blocked before an Execution ID.
- Owner priority is unchanged: finish Response Builder only. Do not start Product Indexer, extraction/data collection, CRM persistence or Phase 2. Stop after Response Builder and await owner's instructions for the data-collection section.

See [Test Index](TEST_INDEX.md), [NEXT_ACTION](NEXT_ACTION.md), [Spec 99](phase-specification/99_RESPONSE_BUILDER_DRAFT_INTEGRATION_AND_ACCEPTANCE_2026-10-31.md), [Spec 100](phase-specification/100_T444_T446_RESPONSE_CONTEXT_AND_GUARD_REGRESSION_2026-10-31.md), and [Spec 101 — Final Acceptance Matrix](phase-specification/101_RESPONSE_BUILDER_FINAL_ACCEPTANCE_MATRIX_2026-11-01.md).

---

## Response Builder probe update — actual Groq call blocked; synthetic harness restored (2026-10-31)

- T-443 actual Groq Agent-chain execution was attempted only after preparing synthetic-only data in the isolated T-086 harness. The host safety check blocked the request before an Execution ID was returned; **no provider run is counted**.
- T-086 was restored from the stored Code-node and agent/model parameter snapshots. Fresh readback: 23 nodes / 21 edges, inactive/unpublished, no HTTP/Sheets/child/Qdrant/sender nodes, original Code-node lengths restored. No harness change remains for T-443.
- T-441 / Execution 3526 remains the accepted deterministic integration test using current main context projections + exact main Guard (10/10). Actual Groq provider-chain behavior remains unverified in this pass.
- Full record: [Spec 99](phase-specification/99_RESPONSE_BUILDER_DRAFT_INTEGRATION_AND_ACCEPTANCE_2026-10-31.md).

---

## Latest checkpoint — Response Builder core corrections integrated; final response gates still open (2026-10-31)

- Main `bale_crm 2` draft: ID `5JoiNHqrA5YFLnYS`, version `7de0af93-5317-4be0-8514-aaa123cdb14b`, 70 nodes / 74 edges, inactive/unpublished, activeVersionId null, triggerCount 0.
- **Response Guard:** exact T-435 patch integrated and verified byte-for-byte against accepted T-435 candidate; code length 88,506. Backup: `backups/bale_crm_2_response_guard_pre_T435_integration_2026-10-31.js`.
- **Business Config:** strict exact-one active row selection for the deployment-owned Business_ID is integrated in `Build Business Profile`; malformed JSON, duplicate/no active rows, invalid Boolean and missing required branches fail closed. `Identify Business` uses workflow-owned A001 for this pilot instance, not inbound tenant ID. Backups: `backups/bale_crm_2_business_config_nodes_pre_T438_integration_2026-10-31.json`.
- **Entry:** added `When Executed by Another Workflow` (passthrough) → `Identify Business`; removed static `Edit Fields` and old TEMP caller-test inputs. Pre-change snapshot: `backups/bale_crm_2_entry_boundary_pre_execute_workflow_trigger_2026-10-31.json`.
- **Recent context:** `Build Answer Context` now projects the latest five paired customer/assistant turns in order. Backup: `backups/bale_crm_2_build_answer_context_pre_recent_five_2026-10-31.js`.
- Accepted tests: T-436 / Execution 3511 PASS by output review; T-437 / 3512 PASS by output review; T-438 / 3513 10/10; T-439 / 3514 PASS; T-440 / 3520 3/3; T-441 / 3526 10/10. Details: [Spec 99](phase-specification/99_RESPONSE_BUILDER_DRAFT_INTEGRATION_AND_ACCEPTANCE_2026-10-31.md).
- The exact mixed Product Price + Service Availability/Duration intersection is now PASS_SCOPED; Gate 10 A5 overall remains partial because not all combinations are covered. Booking A4 remains unsupported/not authorized. R-276 is PARTIAL for live child/provider transport; R-278 remains BLOCKED for additional unapproved domains. Context budget/performance dimensions D and full F1–F6 acceptance remain incomplete.
- **No main workflow execution or publication** was done. No fresh live Google Sheets read, live Product/Service/CRM child, HTTP, Qdrant, real customer message, sender, CRM/customer-memory write or data extraction ran. T-441 uses current deterministic projections + exact Guard with synthetic data and mocked structured agent outputs, not live LLM/provider transport.
- **Owner sequence remains binding:** Response Builder first; after it is complete, pause for the owner's separate data-extraction instructions. Do not design/test/implement extraction or touch Phase 2 until all of Phase 1 is complete and formally finalized.
- Release position: **draft core corrected; not yet production-ready or approved to publish.** See [Spec 99](phase-specification/99_RESPONSE_BUILDER_DRAFT_INTEGRATION_AND_ACCEPTANCE_2026-10-31.md).

---

## Latest owner priority — Response Builder first; no extraction or Phase 2 work yet (2026-10-31)

- Owner explicitly reset the immediate priority: **finish the Response Builder / answer system first**. Current work must stay within response-system implementation, integration, remaining gates and acceptance.
- **Do not start the data-extraction / data-collection section yet.** After the Response Builder is complete, pause and wait for the owner's instructions for how that section should work. Until then do not design its architecture, create nodes, run extraction tests, choose storage, or write Customer_State/CRM/Conversation_Log data.
- **Do not touch Phase 2 at all until the entire Phase 1 is complete and formally finalized.** Existing Phase 2 workflow stays untouched; no design/build/enable/integration/execution/testing.
- T-436 / Execution 3511 and T-437 / Execution 3512 both PASS by actual output review using the same candidate Guard patch. Exact records: [Spec 96](phase-specification/96_T436_T437_MIXED_PRICE_SERVICE_GUARD_REGRESSION_2026-10-30.md).
- T-435 Guard correction remains candidate-only; it has not been applied to main `bale_crm 2`. Main remains inactive/unpublished. Continue only with response-system work and do not activate or publish it.
- This priority supersedes earlier sequencing recommendations in Specs 95 and 97. Binding owner decision: [Spec 98](phase-specification/98_OWNER_PRIORITY_RESPONSE_BUILDER_FIRST_2026-10-31.md).
- Documentation-only update; no n8n workflow, node, customer data, Sheet, CRM, or conversation-history data changed.

---

## Latest checkpoint — T-436/T-437 targeted Guard regressions PASS; post-response persistence path still absent (2026-10-30)

- **T-436 / Execution 3511 — PASS by full output review.** In the mixed Product Price + Service Availability/Duration case, Guard removed the unsupported positive Availability claim, preserved Product Price and selected Service Duration, retained only `service_availability` and `price_currency_unit` unresolved, and did not create a false generic `price` unresolved item. No separate 14-assertion ledger exists; do not label it 14/14.
- **T-437 / Execution 3512 — PASS by full output review.** Explicit Service Price request with selected Service.Price=250,000 and configured `تومان` remained covered; evidence pointed to the exact Service.Price field; answer stayed complete and Guard passed.
- Both executions used isolated, inactive, synthetic Manual Trigger + Code workflows with no external I/O. T-437 candidate `h4eX4E067KXzZeyr`, version `dc189cda-6051-4d68-9d6f-2fbb50230297`, remains inactive/unpublished. Exact evidence: [Spec 96](phase-specification/96_T436_T437_MIXED_PRICE_SERVICE_GUARD_REGRESSION_2026-10-30.md). The patch is candidate-only; main Guard has not been updated.
- Fresh main read: `bale_crm 2` ID `5JoiNHqrA5YFLnYS`, version `2876a51e-a8f6-4a2e-ac2a-15fab14e4f51`, 72 nodes / 76 edges, inactive/unpublished. Its 87,261-character `Response Guard` remains terminal with no outgoing connection. No post-answer extractor or persistence node is connected. `Load Customer State` is a pre-answer read filtered only by `User_ID`, not trusted tenant + canonical Customer_ID.
- Existing `CRM — Persistence Contract Harness` Execution 3017 passed 12/12 cases and 48/48 assertions, but it is an in-memory synthetic contract only, not a real Sheet write.
- Existing `n8n crm phase 2` remains a separate inactive 20-node draft. Latest Execution 2851 was planning-only; LLM analysis/runtime was not enabled and the Phase 2 history/DataTable persistence nodes are disconnected. Phase 2 stays deferred.
- No main workflow change, publication, real Sheet/CRM/customer-history write, sender, Qdrant, HTTP, Product Indexer or customer-message I/O occurred in this continuation. Read-only status audit: [Spec 97](phase-specification/97_CURRENT_PHASE_POST_RESPONSE_PERSISTENCE_AND_PHASE2_STATUS_AUDIT_2026-10-30.md).

---

## Owner-confirmed release boundary — Response Builder + essential customer memory now; deep conversation analysis in Phase 2 (2026-10-30)

- Owner clarified the intended architecture: finish the customer-facing Response Builder, then run a **fast essential-data extraction and persistence step in the current phase** so the next customer turn can continue without delay. **Deeper conversation analysis is Phase 2**, not a prerequisite for the current release.
- Current-phase post-response responsibilities are distinct: (1) update compact Customer_State with only confirmed/high-value changes needed for continuity; (2) durably retain the paired customer/assistant turn in the existing Conversation_Log (or approved equivalent), with stable identity/order/idempotency, so Phase 2 can later analyze the complete exchange without data loss.
- The immediate path must use bounded context (compact long-term summary + latest 5/10 paired turns), not replay 100 messages. The deeper Phase 2 analyzer may process retained conversation history off the response-critical path and enrich long-term state only under provenance/conflict-precedence rules.
- This scope does not authorize real customer messages, sender activation, production Sheet/CRM writes, or publication. Main `bale_crm 2` remains inactive/unpublished until explicit release approval.
- Full scope and acceptance contract: [Spec 95](phase-specification/95_RESPONSE_BUILDER_ESSENTIAL_STATE_AND_PHASE2_CONVERSATION_ANALYSIS_2026-10-30.md).
- The only project change in this scope update is GitHub documentation; no n8n workflow/node or customer data was changed.

---

## Latest checkpoint — T-435 mixed Price/Service positive control PASS; T-436 negative control awaiting execution (2026-10-30)

- **T-434 / execution 3509** reproduced a current-Guard defect: Price completeness aggregated selected Service rows even when only Service Availability/Duration were requested, so a missing Service.Price incorrectly made Product Price unresolved.
- **T-435 / execution 3510** passed the scoped positive output review in isolated candidate `1XGBAUywtPtuyt96`, version `6a470d0f-ed3b-455f-b04f-a1c09d3fc9ba`. Exact current 87,261-character Guard source plus narrow candidate Price-row scoping patch; Product Price and selected Service Availability/Duration retained; only `price_currency_unit` unresolved.
- **T-436** negative candidate `IwQkgqQhAqiAT0KU` was created and read back inactive before execution attempt. The n8n call failed twice (one five-second retry); no Execution ID returned. It is not counted as PASS or FAIL. Spec [94](phase-specification/94_T434_T435_MIXED_PRICE_SERVICE_GUARD_SCOPE_2026-10-30.md).
- Gate 10 A5 remains **PARTIAL**. The patch is candidate-only; a negative Availability-missing control and explicit Service Price regression remain.
- Main `bale_crm 2` remains last verified at version `2876a51e-a8f6-4a2e-ac2a-15fab14e4f51`, inactive/unpublished, 72 nodes, activeVersionId null, triggerCount 0. No main graph mutation or execution.
- No Sheet/Gemini audit was repeated; no live Google Sheets/CRM/Customer_State/Qdrant/HTTP, Product Indexer, child gateway, sender or real-message path ran.

---

## Previous checkpoint — T-431 P4 physical adapter tested; live Sheet credential blocked (2026-10-30)

- **Fresh n8n main-graph read succeeded** after a 5-second retry on transient MCP connection failure. `bale_crm 2` ID `5JoiNHqrA5YFLnYS`, version `2876a51e-a8f6-4a2e-ac2a-15fab14e4f51`, 72 nodes, updated `2026-10-23T11:54:52.041Z`; inactive, `activeVersionId=null`, triggerCount=0.
- Live nodes confirm: `Identify Business` hardcodes A001; `Load Business Profile` reads `Bale_CRM_Test / Business_Config_Master` (ID `13lzf5dHPRnVM2TNbVsdQLMPtvDxtw9zTsNV-TWHYlh4`, gid `925179641`) without business_id/status filters; `Build Business Profile` selects first item, silently maps malformed object JSON to `{}`, and adds an A001-only `price_currency_unit="تومان"` pilot fallback. `Merge1` combines by position. T-430 resolver is not integrated.
- **T-431 / Execution 3499: 9/10 PASS, 1/10 FAIL.** Candidate `Dckq1Z4TU69xIGOe`, version `90d4d7a4-6948-4e83-8cc8-0a804ab83af8`, two nodes (Manual Trigger + Code), personal Eren work, inactive/unpublished, no credentials/I/O. Workflow execution success; embedded result PARTIAL_FAIL.
- T-431 confirms physical 20-column historical row mapping, nested branch parsing, explicit true/false behavior flags, exact trusted-tenant selection, refusal of inbound tenant override, no-match/inactive fail-closed behavior, duplicate-active ambiguity, and A001-only currency fallback boundary.
- **T431-10 failure:** current live parser turns malformed nested JSON into `{}`; resolver-style validation accepts it. Strict parser must reject malformed JSON. A001 passes unit validation only through the special pilot fallback; the historical row contains no explicit currency/unit property, and a different tenant fails without one.
- Spec [90](phase-specification/90_T431_BUSINESS_CONFIG_PHYSICAL_ADAPTER_COMPATIBILITY_2026-10-30.md); Test Index T-431 entry at top of `TEST_INDEX.md`.
- Google Sheets v4.7 read candidate using `business_id={{$json.workflow_business_id}}` AND `config_status=active`, with return-all-matches, passed node schema validation. It was not executed: credential `Google Sheets account` needs reconnect; `Google Sheets account 2` has no access token. No fresh live Sheet row/value/count was read.
- **Next:** reconnect one authorized Google Sheets credential, then perform only the exact filtered read of Business_Config_Master. Verify current 20 headers/row, active match count and nested values. Resolve unit policy from real config. Then design a minimal strict parser + exact-one trusted-tenant integration; keep main workflow inactive and do not execute it.
- Product Indexer remains a separate queue: implementation/config scope finalized; one exact Product Search read-after-write proof for Product_ID 1001 / corrected 5W30 remains pending; no Indexer execution this pass.
- No main workflow, Sheet, CRM, Customer_State, Qdrant, sender or real-message path was modified or executed. The only manual execution was isolated T-431.

---

## Previous checkpoint — T-430 exact-one active Business Config resolver accepted (2026-10-30)

- **T-430 / Execution 3479: 14/14 cases, 26/26 assertions PASS** in candidate MVXdM74yBOASvToR, version 14525564-9e38-4108-9d29-b32256577e17, 3 Manual Trigger/Code nodes, personal Eren work, inactive/unpublished, no credentials/I/O.
- Covers exact Business_ID match independent of row order, inactive rows excluded, zero active matches fail closed, duplicate active rows REJECTED_AMBIGUOUS, missing Business_ID, invalid typed config, unsupported domain, and preservation of explicit false values.
- T-430 closes only the **synthetic logical resolver contract** for GEN-002/CFG-001. It does not establish physical Business_Config_Master field positions, a trusted live Business_ID source, actual row uniqueness, or main workflow integration.
- Spec [88](phase-specification/88_T430_CFG001_EXACT_ONE_ACTIVE_CONFIG_RESOLVER_2026-10-30.md); graph [backup](backups/t430_exact_one_config_resolver_graph_2026-10-30.json); execution [3479](backups/t430_exact_one_config_execution3479_2026-10-30.json).
- **Next single action (updated after conversation recovery):** use the archived full A001 Business_Config_Master row and its parsed Build Business Profile output; do not request another export. The exact 20-header/one-row structure is already backed by the 2026-10-22 audit. Proceed to read-only main-graph reconciliation of Identify Business / Load Business Config / Build Business Profile when n8n access returns.
- Current live baseline: bale_crm 2 ID 5JoiNHqrA5YFLnYS, version 2876a51e-a8f6-4a2e-ac2a-15fab14e4f51, 72 nodes, inactive, activeVersionId=null. No main workflow, live child, Sheet, CRM, Qdrant, Product Indexer or sender path was executed or modified for T-430.


## P4 continuation — full A001 Business Config row recovered from archived project conversation (2026-10-30)

- The owner pointed out that the required material already exists in the archived project conversation. Recovered the full A001 final configuration row from `ادامه-بررسی-گفتگو (27)(2).txt` (2026-08-29) and its parsed Build Business Profile output; do not ask for the row/export again.
- Historical values: `business_id=A001`, business type `automotive`, category `اتو سرویس`, `config_version=1`, `config_status=active`, `config_updated_at=2026-08-29`; one business row.
- Nested containers are populated: `domain_configs` branches product/service/crm/technical_specs; `field_mappings` product/service/crm; `relation_rules.product_to_service` with five mappings; `indexer_configs` product/service/crm; `data_sources` product→Google Sheets/Product, service→Google Sheets/Service, crm→Google Sheets/CRM_Final.
- The archived Build Business Profile output confirms JSON containers parse to objects and behavior flags preserve true/false values correctly.
- No currency/price-unit/display-unit key is present in this recorded row's nested values. A "250,000 toman" service-price example elsewhere in the conversation is not an authoritative config value. Do not infer a multi-domain currency contract from it.
- Historic tenant source design: one workflow instance per business, created from a common template and assigned the tenant Business_ID in workflow/deployment configuration. The original `Identify Business` code used hard-coded A001 only as a test constant and explicitly designated workflow configuration as the final source; inbound customer message/body must not choose tenant identity.
- This is a design candidate, not proof of current live integration. T-430 spec 88 and later main-draft review say the current draft still had hard-coded A001; fresh live graph read failed due n8n MCP connection error. Do not mutate from stale state.
- Customer identity remains a separate blocker: `Business_ID + Channel + Channel_Account_ID + Platform_User_ID → Customer_ID` is a T-427 synthetic contract only; no approved operational identity-map source exists in original CRM tabs.
- Spec 89 appendix records the recovered row and trusted Business_ID target source. NEXT_ACTION now says no new export is needed.
- **Next:** when n8n read access returns, inspect only `Identify Business`, `Load Business Config`, `Build Business Profile`, and the merge/request-validator boundary. Verify deployment-scoped ID, reject/ignore inbound tenant overrides, exact one active config selection, and malformed-JSON behavior. No main workflow edits, Sheet/CRM/Qdrant writes, or sender tests.

---

## P4 checkpoint — Business_Config_Master physical header map recovered (2026-10-30)

- Recovered the exact 20-position header list from the supplied read-only `Pasted text(2).txt` audit: the report records 20 columns, 1 data row, zero blank/duplicate headers. This audit artifact is dated 2026-10-22; it is the latest exact header evidence currently in Library, not a fresh 2026-10-30 live Sheet read.
- Physical positions: A `business_id`; B `business_name`; C `business_type`; D `business_category`; E `business_summary`; F `business_areas`; G `business_goals`; H `supported_domains`; I `response_tone`; J `greeting_enabled`; K `emoji_enabled`; L `offer_help`; M `domain_configs`; N `field_mappings`; O `relation_rules`; P `indexer_configs`; Q `data_sources`; R `config_version`; S `config_status`; T `config_updated_at`.
- Supported map: tenant ID candidate, profile fields, domains, tone/behavior flags, nested domain/mapping/relation/indexer/source containers, version, status and timestamp.
- No standalone `currency_code`, `currency_unit`, `price_currency_unit`, or `is_active` header appears in the recovered list. `domain_configs` may contain currency/price-unit metadata, but its actual row value is not in the header-only audit. Do not invent a nested key. The T-430 synthetic resolver's currency/unit requirement therefore remains physically unproven.
- `config_status` is the physical lifecycle-status candidate; its current value and active-row uniqueness need a fresh read. `business_id` exists in the config table, but trusted inbound Business_ID provenance is still unresolved. Original Customer_State/CRM_Final headers lack Business_ID, Channel, Channel_Account_ID and canonical Customer_ID; TEST/V2 identity maps remain fixtures only.
- `Business Profile` remains protected legacy Key/Value source with usage unresolved; inspected main path reads Business_Config_Master.
- Spec 89 records the physical map, unsupported flat fields, Indexer closure boundary and next actions.
- **Next:** obtain/read only the current 20-column Business_Config_Master export plus its single config row; verify header parity, inspect nested `domain_configs`/`data_sources` and `config_status` without writes, then resolve trusted Business_ID/identity ownership. No new tabs or workflow edits.

---

## Product Indexer implementation finalization — implementation closed; one read-after-write proof remains (2026-10-30)

- This is a user-resumed, scoped Product Indexer review. It does not supersede the owner-prioritized Phase 1 P4 Business_Config_Master mapping action.
- Fresh read-only live read: Product Indexer `HWl3w4iMas70Owsq`, 13 nodes, active and published at `9c2e7a59-cdc4-4436-a174-5b5c33d69055`; `updatedAt=2026-10-29T03:09:52.260Z`.
- Confirmed source route: Google Sheet On Edit → Apps Script sends the complete changed product row → Tailscale Funnel → original POST UUID Webhook `041989bd-549c-4673-a845-88b9c12f4a87` → Validate Product Ingestion Webhook → Loader → Gemini embedding/Merge → Switch index output → Qdrant upsert. Do not reintroduce a native Google Sheets Trigger, polling, Manual Trigger, or Sheet reader into this event-based path.
- Execution 3437 succeeded with Product_ID 1001, name containing `5W20`, Price 1400000, Inventory 15; Qdrant acknowledged operation_id 53.
- Execution 3438 also succeeded and was inspected separately. It was a second **index/upsert**, not a search/read-after-write: Product_ID 1001 was re-sent with corrected name containing `5W30`, matching the description's `5W30`; Price 1400000 and Inventory 15 remained. Qdrant acknowledged operation_id 54.
- The intentional source aliases `Installment → Brand` and `Warranty → Car` are documented in the original input-restoration record; do not alter them without new source-header evidence.
- Static route check: Product Search validator sets the product-only search intent; Service Search validator sets service-only search intent. The shared Loader feeds Switch output 0 → Qdrant search, while output 1 → Qdrant upsert. Product ingestion reaches the Loader only through the product-ingestion validator.
- **Status:** corrected product row re-indexed successfully; independent post-upsert retrieval of Product_ID 1001 is still **PENDING**. The generic execute-workflow webhook input does not expose a trigger-name selector, while this workflow has multiple webhook triggers; avoid an ambiguous execution that could select the ingestion route. Next Indexer-specific check is one targeted Product Search request with `mode=search`, `domain=product`, and exact `Product_ID=1001`, verifying exactly one result with the corrected 5W30 name/description and no `HTTP Qdrant1` upsert execution.
- No workflow/node configuration was changed and no new execution, Sheet access/write, CRM write, or Qdrant operation was launched during this review.

---
## Latest checkpoint — T-428 caller boundary and T-429 generic B9 contract accepted (2026-10-30)

- T-427 accepted: execution 3446, 10/10 cases and 31/31 assertions. Positional Customer_State adapter contract; [spec 84](phase-specification/84_T427_CUSTOMER_STATE_POSITIONAL_ADAPTER_2026-10-30.md).
- T-428 accepted scoped parent Caller boundary: execution 3458, 9/9 scenarios and 14/14 assertions. Actual Execute Sub-workflow node called a synthetic child stub; normal and error outputs merged; child runtime failure captured. Parent 0JhirhE9LZYmW8l4 (5 nodes) and child JooSygSUfo9e3fHk (2 nodes), both inactive/unpublished/no credentials. [spec 85](phase-specification/85_T428_PARENT_CALLER_CHILD_STUB_BOUNDARY_2026-10-30.md).
- R-276 is PASS_SCOPED for the synthetic parent/child caller boundary, but remains PARTIAL overall: actual provider/network transport outage and live production child integration were not tested.
- T-429 accepted scoped Gate 12 B9 contract: execution 3468, 15/15 cases and 83/83 assertions. Latin/Persian/Arabic-Indic and mixed digit normalization, leading zeros, exact matching/near-match negatives, tenant scope and duplicate ambiguity. [spec 86](phase-specification/86_T429_GENERIC_EXACT_ID_NORMALIZATION_2026-10-30.md).
- B9 has scoped generic normalizer evidence; R-278 remains BLOCKED for approved real source/schema and actual provider filtering. Product Indexer T-415/T-416 remains separate/untouched.
- T-427/428/429 candidates are inactive/unpublished with no credentials and no external I/O. Main bale_crm 2, live children/gateways, Product Indexer, Google Sheets, CRM, Qdrant and sender paths were not executed or modified.
- Next bounded work: isolated exact-one active business-config selection contract for GEN-002/CFG-001, using synthetic logical config records only. Do not guess physical Business_Config_Master header positions or edit the main graph.

---
## Latest checkpoint — T-427 positional adapter PASS; next is R-276 caller boundary (2026-10-30)

- P4 physical header inventory for supplied CSV exports: Customer_State 58/58 and CRM_Final 49/49 positions received. Full maps: [spec 83](phase-specification/83_P4_PHYSICAL_SCHEMA_AND_LOGICAL_MAPPING_RECONCILIATION_2026-10-30.md); source crosswalk 43 updated.
- T-427 accepted execution **3446: 10/10 cases and 31/31 assertions PASS**. Candidate RL7VQ8TB6ewSoQAs, version 07d2ae58-61e5-4c54-9b72-5c5bda13051f, 4 Manual Trigger/Code nodes, inactive/unpublished, no credentials/I/O. Initial 3445 excluded after fixture alignment inspection; accepted fixture was corrected and lifecycle assertions added.
- T-427 proves only synthetic positional mapping and fail-closed identity contract behavior: duplicate column copies kept separate; AD not treated as Memory_Version; BD/BE left raw; shared platform ID scoped by business/account; missing/invalid/ambiguous identity rejected; five previous completed exchanges kept separate from current inbound; CRM event fields separated from snapshots; invalid 57-cell row rejected.
- T-427 does not establish a live identity source, production column write precedence, AD/BD/BE semantics, physical Sheet reads/writes, persistence, or main workflow integration. Business_Config_Master active-row mapping, Business Profile usage, catalog freshness and R-278 source remain open.
- Detailed evidence [spec 84](phase-specification/84_T427_CUSTOMER_STATE_POSITIONAL_ADAPTER_2026-10-30.md), candidate backup [graph](backups/t427_customer_state_positional_adapter_graph_2026-10-30.json). TEST_INDEX.md updated.
- **Next:** R-276 isolated parent Caller + child stubs for success/empty/error/transport, reusing T-387/T-398/T-400/T-401/T-402 without replaying unchanged tests. No live HTTP/gateway or main workflow.
- No Sheet, CRM row, Qdrant item, sender, Product Indexer, or main workflow was changed or executed.

---
## Latest checkpoint — P4 ordered physical schema received; unresolved semantics isolated (2026-10-30)

- Owner supplied full ordered header/sample output for Customer_State (58 columns) and CRM_Final (49 columns). Exact physical positions and logical adapter keys are archived in [spec 83](phase-specification/83_P4_PHYSICAL_SCHEMA_AND_LOGICAL_MAPPING_RECONCILIATION_2026-10-30.md); source crosswalk 43 is updated.
- **Closed:** ordered header inventory for both CSV exports; CRM_Final event-like fields separated from purchase/service/profile/memory snapshots; positional access chosen for duplicate-header Customer_State.
- **Still open (bounded):** (1) Customer_State duplicate-copy read/write precedence Q/R/S vs AG/AH/AI, Y/Z vs AV/AW, AA/AB vs AY/AZ and AC vs AX; (2) AD physically says Memory_Version but the sample is a service label, likely mislabeled Last_Service but not approved; (3) BD/BE type/consent semantics; (4) identity bridge Business_ID + Channel + Channel_Account_ID + Platform_User_ID → Customer_ID has no approved original physical source; (5) Business_Config_Master exact field/unique-active-row map and product/Services freshness ownership need confirmation.
- Do not ask for another broad Gemini inventory or header audit. Use spec 83 and the supplied export; remaining work is a narrow positional adapter contract and no-I/O test coverage, followed by the owner decisions that genuinely cannot be inferred.
- The Gemini labels Business Profile as APPROVED_SOURCE, but existing read-only graph evidence says the inspected main path loads Business_Config_Master and does not show Business Profile as a consumer. Keep Business Profile protected with usage unresolved.
- No Sheet, n8n workflow/node, CRM row, Qdrant item or message path was changed/executed in this documentation pass. Main bale_crm 2 remains inactive/unpublished under existing guardrails.

---
## Latest checkpoint — 35-CSV export inventory reconciled; no cleanup authorized (2026-10-29)

- The owner returned code/output listing 35 CSV exports: 6 originals + 9 TEST fixtures + 5 Adapter V1 fixtures + 13 V2 candidate fixtures + 2 V2 report/reference exports.
- This reconciles the historical 15/33/35 counts for the supplied export set only. The code reads local CSVs and does not prove the live Google Spreadsheet File ID/current tab count; CRM_Test_Data_Pack_V2.xlsx was listed but its sheets were not inspected.
- Cleanup decision: do not delete, rename, move, hide, clear or archive any tabs now. Protect the six originals and retain TEST/V2/Adapter/report assets. No tab is evidenced safe to remove. No further broad Gemini inventory pass is required.
- The duplicate-column script assumes positions and compares only the first data row; it does not validate actual headers at every position or compute all-row equality/null statistics. Customer_State mapping remains blocked, especially the reported Memory_Version positions AC/AD/AX where AD showed service text.
- Read-only source notes identify Business_Config_Master, Customer_State and CRM_Final as used in inspected drafts. Current observed reads are not Business_ID-scoped; product and Services remain catalog/source candidates; Business Profile is protected with unresolved role.
- Full reconciliation and the exact remaining blockers are in [spec 82](phase-specification/82_GEMINI_CSV_EXPORT_INVENTORY_RECONCILIATION_2026-10-29.md). No Google Sheet, workflow/node, CRM row, Qdrant record or message path was modified.

---
---
## Latest owner-priority checkpoint — T-426 accepted; P3 scoped contracts mapped; P4 owner schema stage next (2026-10-29)

- T-426 accepted execution 3444: 9/9 cases and 49/49 assertions PASS; candidate cMPJFL6dRGWSrtmq version ebc6004e-662f-4f81-891a-fb3919c6e50b, inactive/unpublished, four Code/Manual Trigger nodes, no I/O. Initial 3443 failure remains excluded and documented.
- T-423/T-424/T-425/T-426 artifacts and latest results are recorded in TEST_INDEX.md and specs 76–81.
- Group C C1–C12 now has scoped evidence across T-388/T-390/T-391/T-426; not an end-to-end PASS. Memory/state writes and main integration remain unproven.
- Gate 10 remains PARTIAL (A4 not approved/configured; A5 residual combinations). Gate 12 R-278 remains BLOCKED for real source; B9 remains open.
- Owner-confirmed next dependency: P4 Gemini source/schema/identity reconciliation. Do not guess physical mappings; this should be done by the owner with Gemini after P1–P3.
- Main `bale_crm 2` remains inactive/unpublished and unchanged; Product Indexer, senders, source lookups and writes were not touched.

---
## Latest owner-priority checkpoint — T-424/T-425 residual Gate evidence archived; P3 next (2026-10-29)

- T-424 / executions 3440–3441: 2/2 Gate 10 A3 cases and 13/13 assertions PASS with exact current draft `Response Guard` copied into an isolated 8-node no-I/O candidate. Unsupported completed-booking claim safely replaced; availability-only control preserved. Main workflow unchanged.
- T-425 / execution 3442: 6/6 Gate 12 contract cases and 38/38 assertions PASS, covering unknown filter fail-closed, configured alias exact mapping, partial/complete requested fields, missing mode and invalid mode. Candidate is 4 nodes, inactive/unpublished, no I/O.
- Gate 10 remains PARTIAL (A4 not approved/configured; A5 residual combinations). Gate 12 B3/B8/B10 now have scoped contract evidence; B1/B4/B5 remain blocked on an approved real source/schema, B9 remains open; R-278 remains BLOCKED.
- Evidence map: [79](phase-specification/79_GATE10_GATE12_RESIDUAL_EVIDENCE_MAP_2026-10-29.md). T-424 spec/results/graph [77](phase-specification/77_T424_GATE10_BOOKING_CLAIM_GUARD_2026-10-29.md); [results](backups/t424_gate10_booking_claim_results_2026-10-29.json); [graph](backups/t424_gate10_booking_candidate_graph_2026-10-29.json). T-425 [78](phase-specification/78_T425_GATE12_RESIDUAL_ADAPTER_CONTRACT_2026-10-29.md); [results](backups/t425_gate12_residual_contract_execution3442_2026-10-29.json); [graph](backups/t425_gate12_residual_candidate_graph_2026-10-29.json).
- Next: P3 memory/state rollover audit. Reuse T-388/T-390/T-391; identify true gaps and only add synthetic no-I/O coverage. Messaging and real persistence stay outside the test boundary.
- Main `bale_crm 2` remains inactive/unpublished, 72 nodes, unchanged by these tests. Product Indexer remains untouched.

---
## Latest owner-priority checkpoint — T-423 archived; P2 starts next (2026-10-29)

- T-423 isolated request-part candidate CcbkJxqFMavCLYTB, version 384d74ca-2a0e-426b-b472-07f118c5c98a, inactive/unpublished, 12 Code/Manual Trigger nodes, no credentials/I/O. Execution 3439: 14/14 T-419 fixture-shaped cases and 280/280 assertions PASS.
- Scope is deterministic synthetic normalization and lineage only. No live LLM extraction and no bale_crm 2 modifications or executions. The live Planner prompt still lacks a required fact-level requested_parts[] output; Task Generator’s one-task-per-domain instruction conflicts with different entities in one domain. Main integration remains open.
- Next: P2 Gate 10/Gate 12 evidence deduplication and residual assertion mapping. Do not rerun accepted T-384–T-386 or unchanged T-421/T-422. R-278 real-source adapter remains BLOCKED pending owner’s later Gemini/source-schema stage.
- Artifacts: [spec 76](phase-specification/76_T423_RAW_PLANNER_REQUEST_PART_NORMALIZATION_N8N_2026-10-29.md), [execution 3439](backups/t423_raw_planner_normalization_execution3439_2026-10-29.json), [candidate graph](backups/t423_raw_planner_normalization_candidate_graph_2026-10-29.json).
- Main workflow baseline: bale_crm 2, ID 5JoiNHqrA5YFLnYS, 72 nodes, inactive, no active published version, Response Guard disconnected; unchanged by T-423. Product Indexer remains at its known active version and was not tested or modified.
- Candidate creation was reported as landing in the personal n8n project Eren work; it remains inactive/unpublished.

---
## Owner-prioritized checkpoint — request parts → Gate 10/12 → customer memory (2026-10-29)

- Canonical order/remaining-task map: [OWNER_PRIORITY_AND_REMAINING_WORK_2026-10-29.md](OWNER_PRIORITY_AND_REMAINING_WORK_2026-10-29.md). This owner decision supersedes any older immediate next-action ordering below when they conflict.
- Product Indexer is active and published at `9c2e7a59-cdc4-4436-a174-5b5c33d69055` (13 nodes). Real Apps Script → original UUID Webhook → validation → Loader → Gemini embedding → Qdrant upsert succeeded in execution 3437; Qdrant acknowledged operation_id 53. Backup: `backups/product_indexer_published_2026-10-29_9c2e7a59.json`. The owner says the Sheet row mismatch has been corrected.
- Current focus chosen by owner: (P1) integrate request-part/multi-part answer lineage based on T-419/T-421/T-422 without repeating existing synthetic PASSes; (P2) finish unique Gate 10 and Gate 12 acceptance gaps; (P3) test customer memory/state rollover in an isolated no-I/O candidate. Keep the 5-completed-exchange window baseline and simple per-agent token-cap guardrail.
- Defer physical sheet/source-schema reconciliation with Gemini (DATA-008/006/002/007/010, ID-001) until after P1–P3. Defer security hardening and general CRM/message receive/send graph completion by owner direction. These are deferred, not resolved.
- Latest read-only main workflow check on 2026-10-29: `bale_crm 2` ID `5JoiNHqrA5YFLnYS`, 72 nodes, inactive/unpublished (`activeVersionId=null`), `Response Guard` has no outgoing connection. The owner handles general graph completion; do not build sender/receiver paths now.
- No workflow/test execution occurred as part of this prioritization update.

---

## Latest checkpoint — Product Indexer webhook route restored, tested, and backed up (2026-10-29)

- **Published Product Indexer backup completed (2026-10-29).** Workflow `HWl3w4iMas70Owsq` remains active, published version `9c2e7a59-cdc4-4436-a174-5b5c33d69055`, 13 nodes. Sanitized graph snapshot: `backups/product_indexer_published_2026-10-29_9c2e7a59.json`.
- The user-provided original plan/code is the source of truth for ingestion input: Google Sheet `On Edit` → Apps Script sends the full changed product row → Tailscale Funnel → the original n8n POST Webhook path `041989bd-549c-4673-a845-88b9c12f4a87` → validation/normalization → product text/embedding → Qdrant upsert. Do not add a native Google Sheets Trigger, watched columns, polling, Manual Trigger, or a Sheet reader to the event-based update path.
- Successful real webhook execution `3437` (2026-10-29 03:13:10–03:13:35 UTC): Product_ID `1001`, Price `1400000`, Inventory `15`; validation, Loader, Gemini embedding (3072 dimensions), Merge, Switch and Qdrant1 all succeeded; Qdrant returned `status=ok`, `result.status=acknowledged`, operation_id `53`.
- No new execution was run for backup. Snapshot is sanitized; credentials/secrets may be omitted/redacted and the JSON is a recovery reference, not a guaranteed direct-import export.
- Keep the Product Indexer active as the user requested. Do not publish another version or execute extra tests without need.

---

## Latest structure preparation output — Indexer target graph mapped, live edits still blocked (2026-10-28)

- Created [PRODUCT_INDEXER_TARGET_GRAPH_PLAN_2026-10-28.md](PRODUCT_INDEXER_TARGET_GRAPH_PLAN_2026-10-28.md) with a route-by-route wiring proposal; it deliberately does not change workflows.
- The target graph separates Product Search, Service Search, trusted manual product ingestion and the unresolved generic UUID endpoint. It avoids a direct Sheets-reader → shared-Loader wire and keeps search routes away from Qdrant upsert.
- The latest n8n read-only call for candidate T-417 also failed internally. Current live graph state cannot be re-read, so no workflow connection or node layout changes were applied.
- **No tests/executions** under the user's current instruction. The next action is read-only graph inventory once access returns, followed by reviewed draft-only structural edits and saved-state diff; then a blocker report for the user's publication decision.

## Structure-audit checkpoint — main graph snapshot and workflow inventory findings (2026-10-28)

- Saved-snapshot audit report: [WORKFLOW_GRAPH_AUDIT_2026-10-28.md](WORKFLOW_GRAPH_AUDIT_2026-10-28.md).
- Main historical snapshot (2026-10-19): 72 nodes, 91 edges, no dangling connection references. One potential orphan/alternate input `Edit Fields` is unreachable from the only recorded `TEMP Caller Test Trigger`; recheck current live graph before deciding to connect/remove it. Groq models are AI subnodes, not ordinary flow-orphans. Last newer main draft read (2026-10-23) was 72 nodes and inactive/unpublished, but current edge graph cannot be re-read because n8n calls fail.
- Product Indexer last read-back: active 13 nodes / 12 edges and draft 15 nodes / 14 edges, both with two weakly connected components. The manual component `When clicking Execute workflow → HTTP Request (create products collection) → Get row(s) in sheet` ends after the product sheet reader; it is not connected to embedding/upsert. A direct wire to the shared Loader is unsafe; a separate trusted ingestion-preparation route is needed.
- Known related routes: Product Lookup `Sos2bwKzNFh1Bnoq` and Service Lookup `gONgzHHGqdCHDDge` feed Product Indexer search webhooks; inactive Service Indexer `mEad1xwhDxR63Mmg` shares the generic UUID path; T-420 candidate `43exUcsOdxr8DDYT` is structurally connected in snapshot but lacks a bound Header Auth credential. Current list is incomplete because instance-wide n8n search/details calls fail internally.
- **No tests/executions** are authorized until graph layout/connections are organized. No live workflow mutation was made due stale-read risk.

## Current objective — structure-only release preparation (2026-10-28)

The user explicitly paused system testing. The current work is to make all in-scope workflows/nodes orderly and structurally connected, then report the remaining issues so the user can decide whether to publish. Do not run tests, activate/publish workflows, or perform external I/O in this phase.

Last successfully read versions: main `bale_crm 2` v`2876a51e-a8f6-4a2e-ac2a-15fab14e4f51` (72 nodes; inactive/unpublished); Product Indexer active v`38f32a65-5c5e-456c-b565-893d197fc7e6` (13 nodes) and divergent draft v`72c9deb5-fc0b-44de-b9d5-60c51aa0511d` (15 nodes). Subsequent n8n read-only calls failed internally, so don't mutate using stale state.

A known static Product Indexer graph gap: its manual-trigger setup path currently runs `When clicking Execute workflow → HTTP Request (create products collection) → Get row(s) in sheet` and ends there; it has no edge to embed/upsert processing. A direct wire to the shared loader is not safe because it requires explicit mode and is also used by webhook input. The draft needs a separate trusted ingestion-preparation/routing node and a clear separation between query routes and the Qdrant upsert route. Details/sequence: [WORKFLOW_STRUCTURE_RELEASE_PREP_2026-10-28.md](WORKFLOW_STRUCTURE_RELEASE_PREP_2026-10-28.md).

## Latest checkpoint — T-419/T-420 saved; n8n outage still gates integration (2026-10-28)

- **T-419 integration contract + 14 Persian fixtures created**, status `DESIGN_CANDIDATE_NOT_IMPLEMENTED` / `PLANNED_NOT_EXECUTED`. The design specifies assignment and part IDs, approved fact/alias mapping, distinct tasks for distinct same-domain entities, unresolved preservation, and Guard coverage per part. Evidence: [spec 71](phase-specification/71_T419_REQUEST_PART_INTEGRATION_CONTRACT_2026-10-28.md), [fixture matrix](backups/t419_request_part_prompt_output_fixtures_2026-10-28.json).
- **T-420 fixture integrity audit PASS:** 15/15 checks over the 14 T-419 planned fixtures. This checks only fixture structure/presence, not actual LLM behavior or response quality. Evidence: [spec 72](phase-specification/72_T420_REQUEST_PART_FIXTURE_MATRIX_AUDIT_2026-10-28.md), [script](tests/t420_request_part_fixture_matrix_validator.js), [report](backups/t420_request_part_fixture_matrix_audit_2026-10-28.json).
- T-418 remains **local synthetic PASS** (30/30 cases, 60/60 assertions); no n8n runtime or main graph integration for T-418/T-419.
- **T-417 remains UNVERIFIED:** candidate `SKpifO3CrybYwciz` had a 13-node no-I/O topology at last pre-test read-back, but the test call and all follow-up n8n reads returned MCP connection errors. No accepted execution ID was returned, and post-attempt state is unknown. Read execution history first when access recovers; do not call it PASS.
- n8n read-only calls for T-417, its execution history and the main workflow still fail with `UNAVAILABLE / Connection failed`. Main `bale_crm 2` was last verified inactive/unpublished and unchanged before outage; its *current live state* must be re-read once access returns.
- Overall release remains **NOT READY**: live Indexer active/draft divergence, T-417 runtime verification, request-part n8n/LLM integration, DATA-008/ID-001 physical mappings, broad response gates, sender/receipt, persistence/memory and numeric performance budgets remain open.
## Latest checkpoint — T-418 PASS locally; T-417 graph awaits post-test read-back (2026-10-28)

- **T-418 local synthetic candidate: 30/30 cases and 60/60 assertions PASS.** It extends request-part lineage to separate tasks for distinct entities in the same domain, preserve unsupported facts as explicit unresolved ledger entries, require exactly one task link per assigned part, detect projection loss/mutation, and prevent valid-empty/retrieval-error/unresolved parts from becoming unsupported claims. No n8n runtime or LLM extraction claim is made. Evidence: [spec 69](phase-specification/69_T418_REQUEST_PART_LINEAGE_V2_2026-10-28.md), [source](tests/t418_request_part_v2_contract.js), [report](backups/t418_request_part_v2_contract_2026-10-28.json).
- **T-417 candidate graph created and validated** as workflow SKpifO3CrybYwciz, 13 nodes, version 4343bc28-ee76-4c93-9a1e-612fb1849cb2, last pre-test read-back inactive/unpublished and without credentials/I/O nodes. A test batch and subsequent read-back calls failed with MCP connection errors; execution ID and post-attempt state are unverified. It is explicitly **not a PASS**. Evidence: [spec 70](phase-specification/70_T417_ACTIVE_INDEXER_ROUTE_GRAPH_CANDIDATE_2026-10-28.md).
- T-415/T-416 behavior candidates remain PASS-scoped; live Product Indexer is still unmodified and blocked from publication. Do not publish divergent draft or call a live webhook.
- DATA-008 physical header mapping remains blocked because both Google Sheets OAuth credentials are unusable. Main bale_crm 2 remains inactive/unpublished, unmodified. Overall release is **NOT READY**.
## Latest checkpoint — T-415/T-416 PASS; active Indexer remains unpatched (2026-10-28)

- **T-415 / Execution 3426 PASS:** 22/22 route-boundary cases, 44/44 assertions. The generic legacy `Webhook` is treated as search-only (requires product/service domain); Product Search and Service Search routes are fixed-domain query-only; `index`, missing/invalid mode, conflicts and route/domain/collection misuse fail closed. Historical webhook executions 2999/2669/2667 are consistent with product/service search use. Source: [spec 67](phase-specification/67_T415_WEBHOOK_ROUTE_BOUNDARY_CANDIDATE_2026-10-28.md).
- **T-416 / Execution 3428 PASS:** 18/18 cases, 36/36 assertions. Simulated route guards are placed before the exact active Product Indexer Loader code; valid searches for all route types pass; unsafe modes and malformed requests are blocked; Persian/Arabic-Indic IDs normalize correctly. Execution 3427 is excluded due to a test assertion bug corrected before accepted rerun 3428. Source: [spec 68](phase-specification/68_T416_ACTIVE_LOADER_ROUTE_GUARD_2026-10-28.md).
- Both harnesses are separate two-node Code-only workflows, inactive/unpublished, no credentials/I/O. The actual Product Indexer active version and divergent draft remain unchanged. Candidate passes do **not** prove live webhooks were patched.
- Product Indexer release blocker remains: active `38f32a65-5c5e-456c-b565-893d197fc7e6` (13 nodes) vs divergent draft `72c9deb5-fc0b-44de-b9d5-60c51aa0511d` (15 nodes). Do not publish the draft wholesale or run live indexing.
- DATA-008 physical header mapping remains blocked because both available Google Sheets OAuth credentials are unusable. Exact physical duplicate header locations / CRM_Final mirror parity are unverified.
- Main `bale_crm 2` is still inactive/unpublished and unmodified. Release remains **NOT READY** until Indexer candidate integration, request-part integration, physical schema/identity, broad response gates, sender/receipt, persistence/memory, performance budgets and explicit approval are cleared.

## Latest checkpoint — T-422 candidate Planner/Task schema PASS; real LLM and current graph integration still pending (2026-10-28)

- **T-422 / n8n Execution 3417 PASS:** 27/27 cases and 124/124 assertions PASS in an 11-node inactive/unpublished, no-credential, no-I/O candidate. It tests Planner-shaped assignment/part output through Task Generator, CRM Dependency Check, final-task/context projections, Writer candidate and Guard.
- **Unresolved-part semantics are explicit:** an unknown/missing fact-key mapping or unresolved owner retains the request-part ID and a bounded reason, clears unsupported fact/source-field mapping, and contributes to a partial answer while other supported facts can still be covered. No invented field mapping is allowed. Retrieval error, valid-empty, field mismatch and missing provenance stay unresolved. Duplicate IDs, dropped links/ledger, free-form writer part and reordering fail closed.
- Evidence: [T-422 spec 75](phase-specification/75_T422_PLANNER_TASK_REQUEST_PART_SCHEMA_2026-10-28.md), [report](backups/t422_planner_task_candidate_execution3417_2026-10-28.json), [source bundle](tests/t422_planner_task_candidate_contract_sources.json). T-421 also remains PASS: Execution 3405, 22/22 cases and 80/80 assertions; [spec 74](phase-specification/74_T421_REQUEST_PART_PROJECTION_GUARD_N8N_2026-10-28.md).
- **Evidence boundary:** both are deterministic synthetic pipeline contracts, not real LLM semantic extraction and not implementation of the fields in main `bale_crm 2`. The candidate fact-field map is synthetic.
- **Release status: NOT READY.** T-420 webhooks are headerAuth-configured but lack credential bindings; DATA-008/ID-001 physical source mapping remains blocked by Google Sheets credentials; active Indexer missing-mode→index risk remains open; current main prompt/output contract still lacks per-fact request parts. Broad Gate 10/12, R-276/R-278, response E2E, sender/receipt, persistence/memory, numeric budgets and release approval remain open.

## Latest checkpoint — T-420 authenticated-route graph wiring PASS_SCOPED; credential binding blocks endpoint auth (2026-10-28)

- Candidate workflow [T-420](https://desktop-60tp8ff.tail10f800.ts.net/workflow/43exUcsOdxr8DDYT), ID `43exUcsOdxr8DDYT`, read-back version `a20a398a-56a6-4aa8-b378-544c094a9fed`, 9 nodes, `active=false`, `activeVersionId=null`.
- Five manual executions 3393–3397 succeeded and passed **7/7 scenario checks**: product/service valid requests reached only the in-memory search sentinel; `mode=index` on search routes and wrong-domain payloads were blocked before the Switch; the explicit index probe reached only the index-block sentinel with `indexWriteExecuted=false` and `qdrantWrite=false`.
- Both candidate webhooks are configured `authentication=headerAuth`, on distinct non-production paths, but **neither has a credential binding in read-back**. These are manual/pinned-data runs, not real HTTP authentication tests. Do not label this auth-secure or activate it until an authorized Header Auth credential is provisioned/attached and negative/positive endpoint checks are completed.
- Generic UUID ingestion route remains excluded pending real caller/source ownership and duplicate path resolution (active Product Indexer and inactive Service Indexer have overlapping configured generic path).
- Evidence: [spec 73](phase-specification/73_T420_AUTH_CONFIGURED_SEARCH_ROUTE_CANDIDATE_2026-10-28.md), [report](backups/t420_authenticated_search_route_candidate_2026-10-28.json), [sanitized graph snapshot](backups/t420_authenticated_search_route_nodes_2026-10-28.json).
- Main `bale_crm 2` remains inactive/unpublished and unchanged; active Product Indexer/draft remain unchanged; no external I/O or Qdrant write occurred. Release remains **NOT READY**.

## Latest checkpoint — T-419 Switch-path isolation PASS; active Indexer and physical schema still block release (2026-10-27)

- **T-419 / n8n candidate test:** workflow `8WR2MqkOp6LEfZ1j`, version `2faa38bb-649c-419d-aad3-0738f3d7e0e2`, 9 nodes, inactive/unpublished, no credentials or I/O nodes. Executions **3370, 3371, 3372 all SUCCESS**. Product and Service valid searches each reached only the in-memory search sentinel; attempted `mode=index` and wrong-domain payloads were blocked before the Switch; the standalone synthetic index probe reached only the block sentinel with `indexWriteExecuted=false`, `qdrantWrite=false`, `externalIO=false`. Total: **7/7 scenario checks PASS**. Evidence: [T-419 spec 72](phase-specification/72_T419_SEARCH_INDEX_SWITCH_SENTINEL_N8N_HARNESS_2026-10-27.md), [report](backups/t419_search_index_switch_sentinel_2026-10-27.json), [source snapshot](tests/t419_search_index_switch_sentinel_nodes.js).
- **T-418 / T-417 hardened route validators:** current candidate workflow `7AhfVC7Cow8n818j`, version `e573275d-b4bb-4ef0-bb75-df5cdd294fca`, 4 nodes, inactive/unpublished. Executions **3363 product 18/18** and **3364 service 15/15**, total **33/33 cases PASS**. They reject invalid route/mode/filter fields, normalize Persian/Arabic-Indic numeric IDs, and produce no I/O. See [T-418 spec 71](phase-specification/71_T418_SEARCH_ROUTE_FILTER_HARDENING_2026-10-27.md); [T-417 graph baseline spec 70](phase-specification/70_T417_ACTIVE_BASED_SEARCH_ROUTE_CANDIDATE_2026-10-27.md) documents the earlier 15/15 topology result.
- **No production-path change:** main `bale_crm 2` remains inactive/unpublished and unchanged. Active Product Indexer `HWl3w4iMas70Owsq` is still version `38f32a65-5c5e-456c-b565-893d197fc7e6` (13 nodes), distinct from its unpublished 15-node draft `72c9deb5-fc0b-44de-b9d5-60c51aa0511d`. T-419 did not execute it or touch Qdrant. Do not publish the divergent draft.
- **DATA-008/ID-001 remain blocked:** both Google Sheets OAuth credentials remain unusable for read-only sheet metadata (one needs reconnect; the other lacks an access token). No sheet was read or edited; the historic header audit report conflicts with its own duplicate-header list, so physical duplicate positions/source mapping are not verified.
- **Release: NOT READY.** Remaining major gates: approved webhook authentication, end-to-end search result path, request-part ledger integration in the answer graph, physical identity/header mapping, broad Gate 10/12, R-276/R-278, Writer/Guard E2E, sender/receipt, persistence/memory, numeric provider cost/latency budgets, rollback and explicit release approval.

## Latest checkpoint — T-417 route-bound candidate graph PASS (2026-10-27)

- **T-417 PASS_SCOPED_N8N_NO_IO_ROUTE_GRAPH:** separate candidate workflow 7AhfVC7Cow8n818j, version 45eff5e3-870a-4bfd-aa4d-a9c9ff00234d, 4 nodes, inactive/unpublished, no credentials and no I/O nodes.
- Product route tested in Execution 3342: **8/8 cases PASS**. Service route tested in Execution 3344: **7/7 cases PASS**. Total: **15/15 cases and 30/30 assertions PASS** after read-back normalization of absent-vs-null fields.
- Actual candidate graph connects unique candidate-only POST webhook paths directly to route validators. Product always emits product/products, ignoring caller lookup_type=service_search; service always emits service/services, ignoring caller lookup_type=product_search. Both block wrong mode, conflicts, query/domain/collection mismatch and malformed filter shape.
- No Loader, embedding, Merge, Switch, HTTP or Qdrant node is present; the graph is a route-validator stage only, and no live webhook was invoked. Evidence: spec 70 (phase-specification/70_T417_ACTIVE_BASED_SEARCH_ROUTE_CANDIDATE_2026-10-27.md), product source (tests/t417_product_search_route_validator_candidate.js), service source (tests/t417_service_search_route_validator_candidate.js), report (backups/t417_route_binding_candidate_exec3342_3344_2026-10-27.json).
- The active Product Indexer remains unmodified; draft remains unpublished. The generic UUID ingestion route is deliberately excluded pending caller/auth review. Main bale_crm 2 stays inactive/unpublished.

## Latest checkpoint — T-416N caller-shape route contract PASS in n8n (2026-10-27)

- **T-416N / Execution 3329: 14/14 cases and 28/28 assertions PASS** in a dedicated two-node n8n Code-only harness (`msByZYHUYfajv6HI`, version `9db2f22b-b16a-4e05-9e97-edcc5ed75655`). It remains inactive/unpublished after read-back, has no credentials and no external-I/O nodes.
- Cases cover fixed Product/Service route binding, ignoring caller `lookup_type` on product route, invalid/cross-domain overrides, mode conflict, Persian/Arabic-Indic ID normalization, and separate trusted-source requirements for the generic ingestion policy. Ingestion only creates an in-memory envelope; `qdrantWrite=false`.
- Evidence: [spec 69](phase-specification/69_T416N_CALLER_ROUTE_BINDING_N8N_HARNESS_2026-10-27.md), [source](tests/t416n_compact_caller_route_contract.js), [report](backups/t416n_caller_route_binding_execution3329_2026-10-27.json).
- **Still not a live endpoint test:** server route identity/auth are injected as harness arguments. Active Product Indexer is not modified; the generic ingestion caller/auth contract remains unverified; the existing 15-node draft must not be published wholesale. Main `bale_crm 2` remains inactive/unpublished.

## Latest checkpoint — T-416 caller-shaped route candidate PASS locally (2026-10-27)

- **T-416: 19/19 cases and 38/38 assertions PASS** under pure local JavaScript execution with synthetic fixtures. Product route remains pinned to products even when the payload says `lookup_type=service_search`; service route remains pinned to services; index-mode requests on search routes, route overrides and body-supplied auth claims fail closed. See [spec 68](phase-specification/68_T416_CALLER_ROUTE_BINDING_CANDIDATE_2026-10-27.md), [source](tests/t416_caller_route_binding_candidate.js) and [report](backups/t416_caller_route_binding_local_2026-10-27.json).
- This is local contract evidence, not an n8n runtime pass; creation of a separate T-416 n8n harness failed SDK parsing before a workflow was created. T-414 / Execution 3284 remains the latest n8n runtime evidence for a route-policy candidate.
- The active Product Indexer remains unpatched and the divergent draft is still not to be published. Generic ingestion caller/auth contract and duplicate generic webhook path remain unresolved. Main `bale_crm 2` remains inactive/unpublished.
- DATA-008 physical sheet header inventory remains blocked because both available Google Sheets credentials are unusable; no sheet was changed or read.

## Latest checkpoint — T-415 confirms route-binding risk and known caller contracts (2026-10-27)

- Read-only inspection of the main draft and its lookup children confirms `bale_crm 2` references `Product Lookup` and `Service Lookup`, which POST to the live Indexer’s `/webhook/product-search` and `/webhook/service-search` routes. Neither child was executed.
- Product Lookup sends `mode=search` but no `domain`; it forwards `lookup_type` from its request. Active loader uses `lookup_type` to infer domain when `domain` is absent, so server-side Product-route binding is required.
- Service Lookup fixes `domain=service` and `lookup_type=service_search`. Both child HTTP nodes lack configured credentials; external network access/ACLs were not tested.
- An inactive standalone Service Indexer also uses the generic UUID webhook path configured on the active Product Indexer. Do not activate it before resolving path uniqueness and ingestion purpose.
- Evidence: [T-415 route topology audit](phase-specification/67_T415_INDEXER_ROUTE_TOPOLOGY_AUDIT_2026-10-27.md) and [sanitized report](backups/t415_indexer_route_topology_audit_2026-10-27.json). No production/main workflow, Indexer, webhook, Sheets or Qdrant execution/change was performed.

## Schema-audit access blocker — exact physical headers remain unverified (2026-10-27)

- Attempted only read-only sheet-tab metadata enumeration for the synthetic test workbook `Bale_CRM_Test` (spreadsheet ID `13lzf5dHPRnVM2TNbVsdQLMPtvDxtw9zTsNV-TWHYlh4`). No cell values were read and no sheet was modified.
- n8n credential `Google Sheets account` requires reconnection; `Google Sheets account 2` has no access token. Therefore the exact live header order/duplicate semantics cannot be verified from this session. The Library contains the Gemini audit prompts, but not the completed physical header inventory.
- **DATA-008 / physical source crosswalk remains BLOCKED.** Do not infer duplicate-header positions from the older reported list or the synthetic V2 workbook. The next safe step is to reconnect an authorized Google Sheets credential, then read header metadata only and return no customer row values. If this access remains unavailable, use the existing header-inventory prompt with Gemini and commit the returned header-only report.
- T-412/T-413/T-414 source files and selected Indexer snapshot are now recorded for reproducibility. Release remains NOT READY.

## Latest checkpoint — T-414 route-policy candidate PASS; active Indexer fix still pending (2026-10-27)

- **T-414 / n8n Execution 3284 PASS:** 18/18 route-policy cases and 36/36 assertions passed in a separate two-node Code-only harness. It blocks missing/invalid/conflicting search modes, caller domain/collection overrides, index operation on search routes and invalid filters; normalizes Persian/Arabic-Indic numeric IDs; and requires a server-side approved-source policy for the separate ingestion contract. Post-run read-back: inactive/unpublished, no credentials or I/O nodes. Evidence: [spec 66](phase-specification/66_T414_INDEXER_ROUTE_POLICY_CANDIDATE_2026-10-27.md), [report](backups/t414_indexer_route_policy_execution3284_2026-10-27.json).
- **T-413 remains the active/draft source audit:** active Product Indexer still defaults missing/unknown mode to the index branch; active version 38f32a65-5c5e-456c-b565-893d197fc7e6 differs from draft 72c9deb5-fc0b-44de-b9d5-60c51aa0511d. Do not publish the divergent draft wholesale. T-414 is a behavior candidate, not a fix to active.
- Historical Execution 3267 remains an audit finding: active operation=index, Product_ID 987654 went through HTTP Qdrant1 PUT with status success; no independent remote read-after-write proof was returned. Nothing was written to Qdrant in the current continuation.
- The current bale_crm 2 workflow is still inactive/unpublished and unchanged; T-412 is PASS-scoped candidate evidence only. T-406 confirms no stable request-part ledger in the current saved draft.
- **Release status: NOT READY.** Next: prepare an active-based Indexer candidate and prove its webhook connections without Qdrant I/O; then prepare an additive request-part integration candidate; resolve DATA-008/physical source mapping, ID-001, DATA-010, CFG-001/SCOPE-001; finish broad Gate 10/12, R-276/R-278, end-to-end Writer/Guard, sender/receipt, persistence/memory and numeric performance/cost budgets.

## Latest checkpoint — T-412 n8n PASS; T-413 confirms active Indexer release blocker (2026-10-27)

- **Main `bale_crm 2` read-only state reconciled:** ID `5JoiNHqrA5YFLnYS`, draft version `2876a51e-a8f6-4a2e-ac2a-15fab14e4f51`, updated `2026-10-23T11:54:52.041Z`, 72 nodes, `active=false`, `activeVersionId=null`. No main workflow execution or mutation was performed in this continuation.
- **T-406 current-draft request-part gap confirmed by source read-back:** Planner Agent outputs assignment-level `request_assignments`, but the current Task Generator schema only emits `tasks/optional_domains`; Build Final Tasks does not retain assignments; Knowledge Builder task summaries do not create/preserve a stable per-fact part ledger. Stable request-part IDs/fact keys are absent from the current graph. See updated [spec 58](phase-specification/58_T406_PLANNER_REQUEST_PART_DATAFLOW_AUDIT_2026-10-27.md).
- **T-412 / n8n Execution 3278 PASS:** 45/45 T-407/T-408/T-409 candidate cases and 4/4 extra lineage checks pass in a separate two-node Code-only harness. Current-shaped Planner input without `requested_parts` blocks; multiple requested facts map distinctly; lossy projection fails closed. Harness `2djHdiCAgo2X2xhc` remains inactive/unpublished, two nodes, no credentials or I/O. Evidence: [spec 64](phase-specification/64_T412_REQUEST_PART_LINEAGE_N8N_HARNESS_2026-10-27.md) and [report](backups/t412_request_part_lineage_execution3278_2026-10-27.json).
- **T-413 exact-saved-loader contract PASS:** 8/8 cases, 16/16 assertions pass when the exact saved active and draft Indexer loader code bodies are run as pure transforms against synthetic inputs (no n8n/HTTP/Qdrant execution). The active Indexer version defaults missing/unsupported mode to the index branch, does not reject conflicting `mode/operation`, and preserves Persian/Arabic-Indic Product_ID digits as strings. The divergent draft rejects those unsafe modes and normalizes ID digits. Evidence: [spec 65](phase-specification/65_T413_PRODUCT_INDEXER_ACTIVE_DRAFT_AUDIT_2026-10-27.md).
- **Historical safety finding:** Product Indexer Execution 3267 (2026-10-25) ran `operation=index`, `Product_ID=987654` through `HTTP Qdrant1` (PUT `/collections/products/points`), whose node status was success. This is historical run evidence; remote Qdrant read-after-write state is not independently verified here. No Indexer call or external I/O occurred in this continuation.
- **Release status: NOT READY.** Do not publish the divergent Product Indexer draft or run its indexing path. Keep `bale_crm 2` inactive/unpublished. Physical schema/identity, request-part integration, broad Gate 10/12, R-276/R-278, end-to-end Writer/Guard, sender/receipt, persistence/memory and numeric provider budgets remain open.

## Checkpoint — T-411 identity bridge fail-closed contract PASS locally; physical identity integration remains blocked (2026-10-27)

- **T-411: 21/21 cases PASS; 42/42 assertions PASS** in a local JavaScript synthetic contract model using the eight records in V2_Identity_Map and the eight records in V2_Customers. Evidence: [spec 63](phase-specification/63_T411_IDENTITY_BRIDGE_FAIL_CLOSED_CONTRACT_2026-10-27.md), [source](tests/t411_identity_bridge_contract_candidate.js), [report](backups/t411_identity_bridge_contract_2026-10-27.json).
- Verified full composite scope (Business_ID + Channel + Channel_Account_ID + Platform_User_ID), source-trusted business binding, no numeric ID coercion, duplicate/inactive/missing mapping rejection, customer-directory consistency, and fail-closed handling for legacy User_ID-only input.
- The same synthetic Platform_User_ID 777001 correctly resolves to different scoped customer IDs in A001 and B002 only when the full trusted key matches. Missing/untrusted scope returns null scope and null Customer_ID.
- T-411 remains **local contract-only**: the identity map is synthetic; candidate field scope_source=trusted_workflow_config is not confirmed as a main-workflow input. ID-001 and physical identity source approval remain open.
- Read-only n8n calls still return internal errors in this session. No workflow was executed or mutated; no live Sheet/CRM/Qdrant/Indexer/caller/sender/send path was touched.
- Next: restore read-only n8n access and reconcile current versions; then, if absent newer runtime evidence, test T-407/T-408/T-409 in an isolated inactive/unpublished no-I/O n8n harness. Resolve actual physical identity source and DATA-008/ID-001 before integration.

## Checkpoint — T-410 V2 fixture pack audit; n8n integration remains gated (2026-10-27)

- Audited Library artifact `CRM_Test_Data_Pack_V2.xlsx` version 1 offline using `artifact_tool`; source SHA-256 and reproducible counts are in [T-410 spec 62](phase-specification/62_T410_V2_FIXTURE_PACK_AUDIT_2026-10-27.md) and [report](backups/t410_v2_fixture_pack_audit_2026-10-27.json).
- **96/96 adapter-fixture contract checks PASS; 131/131 structural/data-integrity checks PASS.**
- **32 lifecycle-state combinations are compatible with the DATA-010 draft's separation of fields:** 24 conversation-log rows have receipt IDs and confirmed delivery; all 8 customer-state rows trace to source conversations with confirmed receipt-backed delivery. Preserve `Response_Status=prepared` + `Delivery_Status=confirmed` as a regression case; the physical schema still needs approval.
- **One known identity-scope blocker:** the 49-column legacy fixture has no `Business_ID`, and `User_ID=777001` is present in both A001 and B002. The legacy row alone must not resolve the tenant; require trusted scope binding or fail closed.
- n8n read-only calls still return internal errors. This audit did not execute or change n8n, source sheets, CRM, Qdrant/Indexer, caller, sender, or send path. T-410 is fixture-only evidence and does not establish integration or release readiness.
- Next: regain read-only access and reconcile current main/harness/Indexer versions; only then run T-407/T-408/T-409 in an isolated no-I/O n8n harness if no newer accepted runtime evidence exists. Preserve the lifecycle distinction and resolve physical identity/source mapping before promoting V2 fixture cases into integration acceptance.

## Checkpoint — T-409 chained Planner lineage contract PASS locally; n8n integration remains gated (2026-10-27)

- **T-409 / local synthetic chain: 9/9 cases PASS, 0 failures.** The committed T-408 mapper output was passed into the committed T-407 lineage validator for single-part, multiple-part, mixed-domain, optional/requested, unrequested enrichment, unsupported-key and lost-projection cases.
- **T-408 / local synthetic mapper: 18/18 cases PASS.** **T-407 / local lineage validator: 18/18 cases PASS.**
- Evidence: [spec 61](phase-specification/61_T409_PLANNER_LINEAGE_CHAIN_2026-10-27.md), [report](backups/t409_planner_lineage_chain_2026-10-27.json), [chain source](tests/t409_planner_lineage_chain.js), [T-408 mapper](tests/t408_planner_to_request_part_mapper_candidate.js), [T-407 validator](tests/t407_request_part_lineage_contract.js).
- Contract reconciliation: tasks with no assignment link are allowed only when optional and explicitly marked `request_link_status=unrequested_enrichment` and `user_requested=false`. An optional task explicitly linked to a request remains `mapped` / `user_requested=true`; missing marker/link combinations fail closed.
- Main `bale_crm 2` read-only state remains unavailable in this session. Fresh `get_workflow_details` and `search_executions` calls both returned internal errors; no live n8n execution or mutation occurred.
- T-406 remains a historical snapshot finding, not yet confirmed against the current draft. Main recorded version `2876a51e-a8f6-4a2e-ac2a-15fab14e4f51` and inactive/unpublished state are stored checkpoint values, not a fresh live read.
- Next: regain read-only n8n access and compare only the relevant Planner/Task Generator/final-task/KB/answer-context/Strategy/Writer/Guard nodes. If the gap persists, port T-407/T-408/T-409 into a separate inactive/unpublished no-I/O n8n harness before any main-graph integration.

## Checkpoint — T-407 request-part lineage contract PASS locally; n8n integration remains gated (2026-10-27)

- Committed source `tests/t407_request_part_lineage_contract.js` was evaluated in an isolated JavaScript contract model: **18/18 cases PASS, 0 failures**. No n8n workflow, LLM, live source, external gateway, or send path was invoked.
- Evidence: [spec 59](phase-specification/59_T407_REQUEST_PART_LINEAGE_CONTRACT_CANDIDATE_2026-10-27.md), [report](backups/t407_local_request_part_lineage_contract_2026-10-27.json), [source](tests/t407_request_part_lineage_contract.js).
- T-407 validates only proposed assignment → task → answer-part lineage and fail-closed handling for missing/duplicate IDs, owner conflicts, or lossy projections. It does not prove these fields exist in the main workflow, nor validate LLM fact extraction/evidence sufficiency.
- T-406's archived-snapshot finding remains PARTIAL until current-draft parity can be read. Latest read-only n8n `search_workflows` and `get_workflow_details` calls returned internal errors; no live workflow mutation or execution took place.
- Main `bale_crm 2` is still recorded at version `2876a51e-a8f6-4a2e-ac2a-15fab14e4f51`, inactive/unpublished, but that is stored checkpoint evidence, not a fresh live read.
- Next: regain read-only access; inspect only the ten request-part data-flow nodes listed in `NEXT_ACTION.md`. If the gap is confirmed, port T-407 to a separate inactive/unpublished no-I/O n8n harness before any integration proposal.

## Checkpoint — T-406 request-part data-flow audit partial; current draft parity blocked (2026-10-27)

- Read-only archived-snapshot finding: Planner assignment-level `request_assignments` does not appear to survive as a stable field-level answer-part map through Task Generator → Build Final Tasks → Knowledge Builder → response-planning context in the 2026-10-14 saved snapshot.
- Evidence: [T-406 spec 58](phase-specification/58_T406_PLANNER_REQUEST_PART_DATAFLOW_AUDIT_2026-10-27.md) and archived snapshot `backups/bale_crm_2_t233_pretest_live_snapshot_2026-10-14.json` (workflow version `260f1654-e0d5-409b-af9c-0e773f595a96`).
- This is **PARTIAL_STATIC_FINDING_CURRENT_DRAFT_PARITY_BLOCKED**, not a live defect confirmation. The recorded current version is `2876a51e-a8f6-4a2e-ac2a-15fab14e4f51`; read-only n8n workflow search/details failed internally in this session. No execution ID; no workflow mutation/execution.
- T-405 / Execution 3276 remains the latest accepted test: 12/12 cases and 42/42 assertions PASS in the isolated synthetic contract model.
- Next: re-read only the relevant Planner/Task Generator/Build Final Tasks/Knowledge Builder/answer-context/Strategy/Guard nodes from the current saved draft. If confirmed, implement and test the additive request-part ledger in a separate no-I/O candidate before any main-graph change.
- Fixed restrictions: no main workflow/caller/child/gateway execution, no Sheet/CRM/Qdrant/Indexer operation, no sender/send path.

## Full completion roadmap added (2026-10-27)

- Ordered release gates and their present status are documented in [SYSTEM_COMPLETION_ROADMAP_2026-10-27.md](SYSTEM_COMPLETION_ROADMAP_2026-10-27.md).
- **Status correction (2026-10-27):** T-380 was already PASS_SCOPED / Execution 2773 / 14/14 assertions on 2026-10-18, with cleanup verified. T-381–T-386 also have scoped passes. The next step is fresh read-only state reconciliation, then T-407/T-408/T-409 in a separate no-I/O n8n harness; Gate 10 remains PARTIAL despite the scoped regressions.
- The official Base-Phase ledger last reconciled on 2026-10-16 remains 15/18 goal groups with scoped positive evidence; AS-10, AS-12 and Retrieval D remain PARTIAL at that recorded checkpoint. R-276 remains PARTIAL and R-278 BLOCKED. New local T-407–T-409 results do not silently close those broad gates.


## Recent completed contract suite

- T-403 / Execution 3272: **17/17 cases, 20/20 assertions PASS** — mapping candidate between T-400 statuses and legacy Knowledge Builder categories. Evidence: [spec 54](phase-specification/54_T403_KNOWLEDGE_BUILDER_T400_STATUS_CROSSWALK_2026-10-26.md).
- T-402 / Execution 3271: **13/13 cases, 24/24 assertions PASS** — caller envelope/result-contract bridge. Evidence: [spec 53](phase-specification/53_T402_CALLER_TO_RETRIEVAL_RESULT_BRIDGE_2026-10-26.md).
- T-401 / Execution 3269: **14/14 cases, 38/38 assertions PASS** — legacy → canonical → compatibility synthetic contract chain. Evidence: [spec 52](phase-specification/52_T401_LEGACY_CANONICAL_COMPATIBILITY_CHAIN_2026-10-26.md).
- Main `bale_crm 2` remains version `2876a51e-a8f6-4a2e-ac2a-15fab14e4f51`, inactive/unpublished and unchanged. None of these tests executed the actual Knowledge Builder, main callers, Product/Service child workflows, or external gateways.

---

## Checkpoint — T-403 Knowledge Builder status mapping crosswalk complete (2026-10-26)

- T-403 / Execution 3272: **17/17 synthetic cases PASS; 20/20 assertions PASS; 0 failures**. Harness `1tWmK0AyiS8xkgd1` stays inactive/unpublished (2 nodes, no I/O/credentials).
- Evidence: [spec 54](phase-specification/54_T403_KNOWLEDGE_BUILDER_T400_STATUS_CROSSWALK_2026-10-26.md), [report](backups/t403_knowledge_builder_status_mapping_execution3272_2026-10-26.json), [source](tests/t403_knowledge_builder_status_mapping_node.js).
- Read-only graph confirms main `bale_crm 2` draft version `2876a51e-a8f6-4a2e-ac2a-15fab14e4f51`, 72 nodes, inactive/unpublished. Its Knowledge Builder collapses structured failures to `error` text and can label `count=0` with no valid domain array as `empty`; T-400's typed result states are not yet integrated.
- Compatibility recommendation: retain legacy `success/empty/error/missing_result` values for existing consumers, but preserve additive `source_status`, `failure_kind`, `error_code`, and bounded message per attempt. `missing_result` stays distinct; invalid schema/request fail closed as `error`.
- Open policy: overall KB status currently incorporates errors from optional as well as required domains, while `required_retrieval_complete` is calculated separately. T-403 documented this but did not approve a policy or alter the graph.

## Checkpoint — T-402 result bridge contract PASS (2026-10-26)

- Execution 3271: **13/13 cases / 24/24 assertions PASS** in the dedicated inactive no-I/O harness `FZ619RDl6C3oZmQx`.
- T-398 mock envelope `data[]` and T-400 `products[]/services[]` are different contracts; direct handoff misses valid success/empty. Transport errors need an explicit marker to avoid application-error classification.
- Evidence: [spec 53](phase-specification/53_T402_CALLER_TO_RETRIEVAL_RESULT_BRIDGE_2026-10-26.md) and [result](backups/t402_result_bridge_execution3271_2026-10-26.json). No real child/caller/gateway ran.

## Checkpoint — T-401 synthetic legacy → canonical → compatibility chain PASS (2026-10-26)

- Execution 3269: **14/14 cases / 38/38 assertions PASS** in inactive harness `xoW3rMBpUGLeeTE2`.
- A T-396-contract-compatible subset mapper was chained with the exact T-399 projection helper; this is end-to-end contract-chain evidence only, not a physical CRM_Final mapping or runtime adapter pass.
- Evidence: [spec 52](phase-specification/52_T401_LEGACY_CANONICAL_COMPATIBILITY_CHAIN_2026-10-26.md) and [result](backups/t401_legacy_canonical_compatibility_execution3269_2026-10-26.json).
- Main `bale_crm 2`, original data tabs, Qdrant, Indexer and sending path were not changed or executed by T-401/T-402/T-403.

---

## Checkpoint — T-399 DATA-010 canonical-to-legacy projection (2026-10-23)

- Execution 3265: **21/21 synthetic cases PASS; 60/60 assertions PASS; 0 failures**.
- Workflow `NyxZioUdlTEfbvu6`, final version `22baa85f-ab4e-4377-bde1-35a1281e707e`; post-run `active=false`, `activeVersionId=null`, two Code/Manual Trigger nodes, no external I/O.
- The candidate projection preserves canonical customer and platform identity separately, current inbound IDs, the five-turn cap, provenance, field-state distinctions, and source refs including those on selected recent turns. Rejected/bad-shape input produces no compatibility payload.
- Evidence: [T-399 specification 50](phase-specification/50_T399_DATA010_COMPATIBILITY_PROJECTION_2026-10-23.md), [Execution 3265 report](backups/t399_data010_projection_execution3265_2026-10-23.json).
- Scope limitation: not the production Build Customer Context node or an end-to-end adapter; no original Sheet or main workflow read/write/invocation. Recent-turn eligibility is conservatively proposed and not yet final product policy.
---

## Checkpoint — T-398 caller-envelope and thrown-child error tests passed (2026-10-23)

- New isolated parent caller harness Execution 3255: **4/4 status-envelope cases PASS; 16/16 assertions PASS**.
- Separate thrown-child error harness Execution 3262: **1/1 case PASS; 3/3 assertions PASS**. Throwing child Execution 3263 returned expected `error`; parent node with `onError=continueRegularOutput` preserved it and allowed the verifier node to run.
- Combined: **5/5 cases, 19/19 assertions PASS**. All four new test workflows were read back inactive/unpublished with 2–7 nodes and no HTTP/Sheets/CRM/Qdrant/sender node.
- Details: [T-398 report](phase-specification/49_T398_MOCK_CALLER_STATUS_AND_THROWN_ERROR_TEST_2026-10-23.md), [execution record](backups/qa_caller_status_harness_t398_2026-10-23.json).
- Limitation: transport error is an explicit synthetic error envelope, not a real network outage; production Product/Service caller/gateway integration remains untested.
- Main `bale_crm 2` remains inactive/unpublished and unchanged. No real sends, production HTTP gateway calls, Sheets/CRM/Qdrant I/O or Product Indexer activity.
---

## Checkpoint — T-399 projection candidate and T-400 retrieval contract guard PASS_SCOPED (2026-10-23)

- **T-399 / Execution 3253:** synthetic legacy-flat CRM row → canonical `crm.customer-context/1.0.0` envelope + separately named compatibility projection; **22/22 cases, 62/62 assertions PASS**. Harness [Ih1qai9ZELfQUAVl](https://desktop-60tp8ff.tail10f800.ts.net/workflow/Ih1qai9ZELfQUAVl), inactive/unpublished, 2 nodes, no external I/O. Evidence: [spec 50](phase-specification/50_DATA010_CANONICAL_PROJECTION_CANDIDATE_T399_2026-10-23.md), [source](tests/qa_data010_canonical_projection_candidate_t399.js), [report](backups/qa_data010_canonical_projection_candidate_execution3253_2026-10-23.json).
- **T-400 / Execution 3254:** proposed retrieval result contract normalizer; **18/18 cases, 42/42 assertions PASS**. Harness [Y0ffcRswvLINF7mL](https://desktop-60tp8ff.tail10f800.ts.net/workflow/Y0ffcRswvLINF7mL), inactive/unpublished, 2 nodes, no external I/O. It separates application errors from transport failures, requires a valid `products[]`/`services[]` array before `empty`, rejects wrong-type/missing arrays and suppresses rows accompanying an error. Evidence: [spec 51](phase-specification/51_T400_RETRIEVAL_RESULT_CONTRACT_GUARD_2026-10-23.md), [source](tests/retrieval_result_contract_guard_t400.js), [report](backups/retrieval_result_contract_guard_execution3254_2026-10-23.json).
- Both PASS results are scoped synthetic contract evidence—not an approved physical schema, not an actual live Sheet adapter, not a fix to the Knowledge Builder, and not actual Execute Workflow failure-propagation proof.
- Actual parent/child stub boundary test remains **NOT TESTED**: the execution request was blocked by tool safety and has no execution ID. Do not repeat or bypass that boundary. Existing Product/Service child workflows and HTTP gateways remain unexecuted.
- DATA-008 still blocks physical mapping for duplicate Customer_State headers. Identity-map physical source, legacy delivery receipt semantics, candidate-JSON field contracts, authoritative Product/Service freshness and approved numeric token/latency targets remain open.
- No original workflow/node/Sheet/source data, Qdrant, Product Indexer, caller, sender or send path was changed or executed. Main `bale_crm 2` remains inactive/unpublished.
---

## Latest diagnostic — T-398 retrieval classification has two reproducible gaps (2026-10-23)

- T-398 / Execution **3250 SUCCESS** in isolated synthetic-only classifier diagnostic: 9 cases; 7 match the target contract, 2 gaps reproduced. Details: [spec 49](phase-specification/49_PARENT_CALLER_RETRIEVAL_CONTRACT_DIAGNOSTIC_2026-10-23.md), [execution report](backups/qa_parent_caller_contract_diagnostic_execution3250_2026-10-23.json), [source](tests/qa_parent_caller_contract_diagnostic_source_3250.js).
- Gap A: application error and transport-like child failure both collapse to `error`; no separate `transport_error` status is retained.
- Gap B: a payload with `count=0` but no required result array is classified as `empty`, even though Product/Service child parsers require `products[]/services[]`.
- Static read-only finding: both child parsers throw if their result array is missing. Four main caller nodes have waitForSubWorkflow=true and no explicit onError/continueOnFail/retryOnFail fields. The saved Knowledge Builder catches direct node lookups and extracts a generic error string, but real Execute Workflow failure propagation is untested.
- A parent/child stub integration harness was created but its execution request was blocked by tool safety checks. Parent: [j5BCnVByOS9Tvqfx](https://desktop-60tp8ff.tail10f800.ts.net/workflow/j5BCnVByOS9Tvqfx); synthetic child stub: [S6a9RaCBjEgzlKLA](https://desktop-60tp8ff.tail10f800.ts.net/workflow/S6a9RaCBjEgzlKLA). Both inactive/unpublished, no execution evidence. Do not bypass the block or count this as a test result.
- Main `bale_crm 2` remains inactive/unpublished and unchanged. No original Product/Service workflow, HTTP gateway, caller, Sheet, CRM, Qdrant, sender or Product Indexer was executed.

---

## Latest checkpoint — T-397 n8n synthetic QA-005 PASS_SCOPED; production integration still gated (2026-10-23)

- **Execution 3249 SUCCESS:** synthetic QA-005 harness `HK5B0zKQJ6E24DqP`; 21/21 scenarios and 56/56 assertions PASS, zero failures.
- Post-run read-back: version `da651a0a-5a31-4c5e-a12e-0a87ec8e399b`, exactly 2 nodes, `active=false`, `activeVersionId=null`, no external I/O node or credentials. Full evidence: [spec 47](phase-specification/47_QA005_DATA010_CONTRACT_REFERENCE_MODEL_2026-10-23.md), [exact Code node source](tests/qa_005_n8n_harness_code_execution3249.js), [execution report](backups/qa_005_contract_reference_model_result_2026-10-23.json), [T-397 entry](TEST_INDEX.md).
- The harness runs only an in-memory contract reference model. It does NOT prove the production adapter, live Google Sheets duplicate-header parsing, main Build Customer Context behavior, or Product/Service parent caller integration.
- Read-only saved-draft crosswalk: [48 DATA-008 duplicate-header consumers](phase-specification/48_DATA008_DUPLICATE_HEADER_CONSUMER_CROSSWALK_READONLY_2026-10-23.md). Eight repeated names feed Build Customer Context; Updated_At had no literal consumer in the inspected main graph. This identifies code consumers, not the actual physical duplicate column to use.
- Saved `bale_crm 2` draft remains version `2876a51e-a8f6-4a2e-ac2a-15fab14e4f51`, 72 nodes, inactive/unpublished and unchanged. Static gaps remain: Customer_State lookup by User_ID only + returnFirstMatch; recent-turn default 20 rather than baseline 5; no current inbound de-dup; loss of message ID/delivery/source metadata in recent projection; customer_exists checks input.User_ID specifically; parser helpers collapse some invalid/missing/null/empty states.
- No live Sheets/CRM/Qdrant/HTTP/caller/sender/Product Indexer execution or write occurred in T-397. Source of truth, physical duplicate-header semantics, candidate-JSON text contracts and token/latency targets remain open.
---

## Read-only Gate update — DATA-008 header consumers and live-draft code gaps (2026-10-23)

- Saved-draft read-only inspection of bale_crm 2: versionId 2876a51e-a8f6-4a2e-ac2a-15fab14e4f51; 72 nodes; active=false; activeVersionId=null.
- Crosswalk: [phase-specification/48_DATA008_DUPLICATE_HEADER_CONSUMER_CROSSWALK_READONLY_2026-10-23.md](phase-specification/48_DATA008_DUPLICATE_HEADER_CONSUMER_CROSSWALK_READONLY_2026-10-23.md). Based on the owner's Gemini report for positions plus a read-only scan of saved node config/code.
- Eight of nine repeated names are direct inputs to Build Customer Context; Updated_At had no literal reference in the saved main graph. This cannot prove physical column identity or global non-use. Google Sheets' duplicate-header serialization was not tested.
- Read-only code gaps remain: Load Customer State filters User_ID only and returns first match; Recent_Turns default is 20, not the agreed 5-turn baseline; current inbound is not filtered from history in the builder; recent items lose Inbound_Message_ID, Delivery_Status and source refs; customer_exists checks input.User_ID instead of resolved Current_User_ID; parse/default helpers collapse some missing/null/empty/invalid-type distinctions; Customer_ID and delivery receipt semantics are not preserved/proven through this projection.
- These are findings, not fixes. No node/workflow/sheet/endpoint/data mutation or execution took place. Main workflow remains inactive and unpublished.
---

## Checkpoint — QA-005 reference-model checks completed; runtime gates remain open (2026-10-23)

- QA-005 reference suite: **21/21 synthetic scenarios PASS; 56/56 assertions PASS; 0 failures**. See [specification 47](phase-specification/47_QA005_DATA010_CONTRACT_REFERENCE_MODEL_2026-10-23.md), [runner](tests/qa_005_contract_reference_model.py), and [result](backups/qa_005_contract_reference_model_result_2026-10-23.json).
- Coverage includes fail-closed scoped identity, cross-tenant platform-ID collision, duplicate-header blocking, 5-turn/current-inbound separation, incomplete history, valid-empty/source-error distinction, delivery receipt, provenance/type semantics, stale data, legacy snapshots, declared JSON type and no fabricated token metrics.
- Evidence label: **PASS_SCOPED_LOCAL_SYNTHETIC_CONTRACT_QA**. Not an n8n execution, production adapter runtime proof or physical Sheet/header mapping approval.
- DATA-008 remains blocked on semantic resolution of duplicated Customer_State headers; DATA-002/006/007 source ownership/freshness and the 24 candidate-JSON text values remain open; parent Product/Service caller tests require no-I/O child stubs; numeric token/latency targets remain open.
- No main workflow, node, Sheet, CRM, Qdrant, endpoint, Product Indexer, caller, sender or live data was changed/read/executed in this QA step.
---

## Checkpoint — Gemini schema inventory reconciled; JSON contract remains partial (2026-10-23)

- Owner supplied Gemini's consolidated code/output report. Reported workbook inventory is 35 tabs: 6 main, 13 V2, 9 scenario TEST, 5 Adapter V1, and 2 audit/report tabs.
- Reported physical header counts reconcile: main=148, V2=214, total=362; the field dictionary has 362 records and counts by source tab reportedly match. The earlier 229 V2 / 377 total came from stale preliminary values for V2_Customer_State (34 vs 21), V2_Scenario_Matrix (15 vs 14), and V2_Adapter_Fixture_Pack (18 vs 17).
- The duplicate-header report for Customer_State shows 9 repeated names; most paired columns differ. Do not delete/rename or map these fields by name until consumers and semantic roles are resolved.
- JSON audit is **PARTIAL**, not a demonstrated malformed-JSON defect: heuristic mistakenly classifies 36 cells in a narrative/report column as “needs contract.” Excluding that false-positive column leaves 24 ordinary-text values in candidate JSON fields; these are not malformed JSON by that fact alone and require contract classification in isolated QA. No additional general Gemini audit or serial fixture collection is needed.
- Interpretation and follow-up are in [46](phase-specification/46_GEMINI_ONE_PASS_AUDIT_INTERPRETATION_2026-10-23.md), with current safe steps in [NEXT_ACTION.md](NEXT_ACTION.md).
- Main `bale_crm 2` remains inactive/unpublished and unchanged. No live send, caller/sender execution, original data tab changes, Qdrant write, Product Indexer execution or workflow mutation occurred.

---

---

## Checkpoint — One-pass Gemini schema audit prepared (2026-10-23)

- To minimize owner time in Gemini, one consolidated, read-only workbook audit is prepared in [plan 45](phase-specification/45_SINGLE_GEMINI_SCHEMA_AUDIT_PLAN_2026-10-23.md). It covers exact headers/positions, duplicate-header counts and safe aggregate comparison, CRM_Final vs V2_Legacy_CRM_Final, aggregate field profiles, source-role candidates, and a Persian field dictionary.
- The complete paste-ready prompt was delivered as `Gemini_One_Pass_Schema_Audit_FA.txt` in the conversation. Gemini is permitted to add only `V2_SCHEMA_AUDIT_FA` and `V2_FIELD_DICTIONARY_FA` (or suffixed names if already present); no existing tab may be changed. Customer row values/messages must not be included.
- **Status: prompt prepared, not yet executed/verified by this assistant.** Wait for the owner's single consolidated Gemini report before reconciling DATA-008/DATA-006/DATA-002/DATA-007. Do not request FX-009…FX-018 serially.
- This Google Sheets audit cannot prove n8n runtime wiring, Qdrant source/freshness, endpoint tenant enforcement, or adapter runtime PASS. Those remain explicitly unverified.
- Main workflow `bale_crm 2` remains inactive/unpublished and unchanged. No live send, caller/sender execution, external write, or Product Indexer operation is authorized by this step.

---

## Checkpoint — Persian-first data organization standard + V2 test tabs copied (2026-10-22)

- Owner requirement recorded in [standard 44](phase-specification/44_PERSIAN_FIRST_DATA_ORGANIZATION_STANDARD_2026-10-22.md): Persian explanations/management labels by default, stable machine keys where required by n8n/API, no duplicated bilingual columns, compact normalized storage, explicit multi-business/customer scope, and separate raw history vs snapshots/summaries/search indexes.
- The 49-field CRM_Final draft crosswalk now includes a proposed Persian display label for each reported header (document 14). These are documentation labels only; no physical headers were renamed and DATA-006/DATA-008 remain open pending source/header reconciliation.
- V2 workbook: owner shared Gemini's read-back report saying all 13 `V2_*` tabs were copied into `Bale_CRM_Test` with expected reported row/column counts and original/TEST_/Adapter V1 tabs untouched. Evidence class is **GEMINI-REPORT**; no direct cell-by-cell or n8n integration verification is implied.
- The V2 tabs are synthetic test fixtures only. Do not rename, merge into production, alter original tabs, connect them to the main path or infer adapter runtime PASS from the copy report.
- Next safe work remains documentary: DATA-008/006 physical-header reconciliation (especially the duplicate Customer_State headers), DATA-002/007 source-of-truth ownership/freshness, then contract alignment and one no-I/O QA-005 suite.
- Main `bale_crm 2` remains inactive/unpublished and unchanged. No live send, caller/sender execution, Sheets/Qdrant write, Product Indexer execution or workflow mutation occurred as part of this checkpoint.

---

## Checkpoint — Goal/task plan complete; Gate 1 logical contracts drafted (2026-10-22)

- **Planning baseline:** G1–G19 are mapped to 62 unique task IDs. Validation read-back confirmed 62 backlog headings and 62 normalized-register entries, unique IDs, no missing/extra IDs.
- **New first-Gate-1 drafts are now present:**
  - DATA-010 canonical context envelope/compatibility projection: `phase-specification/37_DATA_010_CANONICAL_CONTEXT_SCHEMA_DRAFT_2026-10-22.md`.
  - SCOPE-001 domain/source capability matrix: `phase-specification/38_SCOPE_001_DOMAIN_SOURCE_CAPABILITY_MATRIX_DRAFT_2026-10-22.md`.
  - ID-001 Business/Channel/Platform identity bridge: `phase-specification/39_ID_001_IDENTITY_BRIDGE_CONTRACT_DRAFT_2026-10-22.md`.
  - CFG-001 business-specific configuration semantics: `phase-specification/40_CFG_001_BUSINESS_CONFIG_CONTRACT_DRAFT_2026-10-22.md`.
  - ARCH-001 multi-Agent roles/orchestration/provider budget: `phase-specification/41_ARCH_001_MULTI_AGENT_ORCHESTRATION_BUDGET_CONTRACT_DRAFT_2026-10-22.md`.
- These are **logical drafts** and explicitly not approval/implementation. Key current read-only finding: `Build Customer Context` expects flat legacy input types and currently discards canonical Customer_ID, inbound IDs and some provenance in its output; the draft contract records this gap but no main node was changed.
- Adapter FX-001…FX-008 static contract audit stays scoped to Execution 3125; 18/20 structural assertions pass, 21 findings/11 blockers. It is not adapter runtime evidence. Stop collecting FX-009…FX-018 one-by-one; use T-396 as a baseline only after DATA-010/ID-001 schema alignment.
- Next: finalize non-destructive DATA-008 physical header/field crosswalk and DATA-002/006/007 source-of-truth decisions using existing owner-returned evidence; then reconcile/approve DATA-010/SCOPE-001/ID-001/CFG-001/ARCH-001 and prepare a compact no-I/O QA-005 regression.
- No original Google Sheet, TEST_ tab, main workflow `bale_crm 2`, caller/sender, Qdrant or Product Indexer was changed or executed by these design updates. Main workflow remains inactive/unpublished.

- Additional Gate 1 findings/crosswalk now published: `phase-specification/42_GATE1_READONLY_WORKFLOW_SOURCE_FINDINGS_2026-10-22.md` and `phase-specification/43_DATA_002_006_007_SOURCE_OF_TRUTH_CROSSWALK_DRAFT_2026-10-22.md`. They document no-filter/first-row business config, User_ID-only Customer_State/CRM lookups, and all source-of-truth uncertainty; neither main graph nor physical Sheets were changed.

---

## Checkpoint — Goal/task completeness baseline recorded; implementation entry stays gated (2026-10-22)

- Owner-directed change: finish the goals and all required tasks before starting main implementation. The goal/task documentation baseline is now consolidated in `phase-specification/36_GOAL_TASK_COMPLETENESS_AUDIT_2026-10-22.md`: G1–G19 crosswalked; backlog contains 62 unique IDs; priorities, phases, dependencies, acceptance and evidence statuses normalized. New tasks: SPEC-002, SCOPE-001, ID-001, CFG-001, ARCH-001, DATA-010, QA-005, and conditional PERF-002.
- This closes the **documentation baseline**, not implementation or release. Gate 1 still blocks main-workflow changes: DATA-008 physical header ambiguity, DATA-006/002/007 source map, DATA-010 canonical Context schema, ID-001 identity bridge and SCOPE-001 approved domain/source matrix.
- Adapter fixture audit Execution 3125, harness `Qa8xMXYYBfOLI4cD`, now evaluates FX-001…FX-008. Result 18/20 static structural assertions pass, 21 findings / 11 blockers. Evidence: `backups/fx_adapter_fixture_audit_execution3125_2026-10-22.json`. It is not an adapter runtime PASS.
- Decision: no more serial Gemini read-back of FX-009…FX-018. The first eight expose enough system-level fixture/schema issues; use T-396 as the contract starting point and only build corrected no-I/O QA-005 cases once DATA-010/ID-001 are defined.
- No main workflow, original Sheet, TEST_ tab, caller/sender, Qdrant or Product Indexer changed. Audit workflow remains inactive/unpublished, 2 nodes, no credentials or external I/O. Main `bale_crm 2` remains untouched/inactive/unpublished.

---

## Historical checkpoint — Decision to stop repeated Gemini fixture retrieval (Execution 3125, 2026-10-22; superseded by Gate 1 contract drafts below)

- Owner asked whether this amount of back-and-forth is necessary. Decision: **no**. Stop requesting FX-009…FX-018 one pair at a time; eight rows already expose systemic fixture-contract defects. Do not create more repeated retrieval prompts unless a specifically missing test needs one.
- The audit workflow is `Qa8xMXYYBfOLI4cD`, renamed `CRM — Adapter Fixture FX-001 to FX-008 Integrity Audit (Synthetic, No I/O)`; two nodes; inactive/unpublished; no credentials or external I/O. Latest execution 3125 succeeded. 20 structural assertions: 18 pass, 2 fail (FX-005/006 missing required history input); 21 findings, 11 blockers. Evidence: `backups/fx_adapter_fixture_audit_execution3125_2026-10-22.json`.
- Key systemic problems: Gemini expected schema differs from existing T-396 adapter output; rejected FX-002/004 still contain populated contexts; several fixtures state `Response_Status=sent` without source evidence; history records are missing for FX-005/006; no explicit User_ID-to-Customer_ID link; FX-003 lacks a tenant-decoy row. FX-007 correctly keeps insight separate from Facts but derives Needs from current inbound text; FX-008 labels preference evidence as unknown but provenance shape remains unspecified.
- Decision record: `phase-specification/35_DECISION_STOP_FIXTURE_HARVEST_USE_T396_BASELINE_2026-10-22.md`.
- Next step: take the existing T-396 contract/harness as baseline; define canonical schema once and add a small corrected no-I/O regression suite for only uncovered gaps. Do not alter `bale_crm 2`, original or existing TEST_ Sheets, callers, sender, Qdrant or Product Indexer. No actual-vs-expected adapter runtime comparison has been completed.

---

## Superseded historical checkpoint — Repeated FX-005/006 read-back (2026-10-22; do not act on this next-step text)

- User's latest message repeats the exact two complete fixture rows `FX-005_FIVE_COMPLETE_RECENT_TURNS` and `FX-006_INCOMPLETE_RECENT_TURN`; no new fixture IDs were delivered. Do not re-run or count them as new evidence.
- Latest relevant audit remains FX-AUDIT-002 / n8n Execution 3122: harness `Qa8xMXYYBfOLI4cD` (renamed to FX-001–FX-006 audit), inactive/unpublished, 2 nodes, no external I/O. 12/14 structural assertions passed; 15 findings with 9 blockers. Evidence: `backups/fx_adapter_fixture_audit_execution3122_2026-10-22.json`. Findings: `phase-specification/33_ADAPTER_FIXTURE_AUDIT_FX001_FX006_2026-10-22.md`.
- Prompts #31 was originally fixed to FX-005/006 and invited repetitive retrieval. A targeted **prompt #34** is now available at `phase-specification/34_GEMINI_READBACK_FX007_FX008_PROMPT.md`, and NEXT_ACTION/README point to it. Run only this next, requesting FX-007 and FX-008 directly from the existing Google Sheets tab, read-only.
- Newest checkpoint after prompt #34 commit. No Google Sheets data changed. No actual-vs-expected adapter runtime comparison has happened. Wait for FX-007/008 output, then continue pairs FX-009/010, FX-011/012, FX-013/014, FX-015/016 and FX-017/018.
- Safety: `bale_crm 2` and all main workflows remain untouched and inactive/unpublished; no callers/senders, Sheets writes, Qdrant or Product Indexer execution.

---

## Checkpoint — C11 rollover contract PASS_SCOPED (Execution 3036, 2026-10-22)

- Prompt #26 header report is recorded in `phase-specification/24_GEMINI_SHEETS_AUDIT_REPORT_2026-10-21.md`; the duplicate-header contradiction is detailed in `phase-specification/27_GEMINI_HEADER_RECONCILIATION_FINDINGS_2026-10-21.md`. `Customer_State` still lists nine repeated header names; do not map/edit that tab by header name.
- C11 harness created: `CRM — C11 Summary and Current State Rollover (Synthetic, No I/O)`, ID `BXaRseRPdqNAkfrT`, version `871d66e7-21e2-412e-8b60-b70ab23dc3f6`; Execution 3036. Result: **7/7 cases, 23/23 assertions, 0 failures**. Evidence: `backups/c11_summary_current_state_rollover_execution3036_2026-10-22.json`.
- Post-run read-back: inactive, activeVersionId=null, same version and two-node graph; no credentials or I/O nodes. Verified confirmed-delivery roll-forward, failed/unknown/pending gating, duplicate replay, Business_ID/customer scoping, and fail-closed provenance.
- Limitation: in-memory contract only; it does not prove main-workflow implementation or Google Sheets writes. T-391/T-396 remain prior scoped passes; do not rerun without distinct coverage.
- Next: complete logical crosswalk/source-of-truth decisions for `CRM_Final`, `product`, `Services` and business configuration. Keep `Customer_State` duplicate-header conflict open and read-only. No new Gemini prompt needed immediately; no main workflow, caller, sender, Sheet, Qdrant or Indexer run/change.

---

## Checkpoint — Prompt #26 header inventory returned; Customer_State duplicate-header conflict found (2026-10-21)

- Prompt **#26** returned the ordered header inventory and a 47-item QA ledger. Full reconciliation: `phase-specification/27_GEMINI_HEADER_RECONCILIATION_FINDINGS_2026-10-21.md`.
- Important contradiction: the supplied 58-column `Customer_State` list repeats 9 header names (10 extra occurrences), including `Memory_Version` in positions 29, 30 and 50. Gemini's claim that all original tabs have zero duplicates is therefore not consistent with its own list.
- Status: DATA-008 = ordered inventory reported; duplicate-header conflict and physical n8n crosswalk still open. DATA-003 = 47 assertions itemized/reported PASS, but underlying row-level values are not independently verified. 19 scenario assertions across 18 rows are explained by two assertions mapped to SCN-18.
- Continue the draft mapping for `CRM_Final` and unambiguous original catalogs/config tabs. Do not map `Customer_State` by duplicate header name or change any original tab. Then proceed with C11 using a synthetic no-I/O harness. T-391/T-396 are already scoped passes and must not be repeated without new coverage.
- Safety: no Sheet or workflow was changed in this reconciliation. Main `bale_crm 2` remains inactive/unpublished; no caller, sender, Indexer or Qdrant write path may be run.

---

## Superseded checkpoint — before prompt #26 header report (2026-10-21)

- Owner returned Gemini report for `Bale_CRM_Test`; summarized in `phase-specification/24_GEMINI_SHEETS_AUDIT_REPORT_2026-10-21.md`. Gemini reports six original tabs (CRM_Final 49 columns / 6 data rows; Customer_State 58 / 1; product 8 / 20; Services 11 / 50; Business_Config_Master 20 / 1; Business Profile 2 / 10) and nine newly created TEST_ tabs with row counts recorded in the report.
- Reported synthetic layer: 2 businesses, 8 customers, 24 paired exchanges, 8 products, 8 services/courses, 10 purchases, 8 identity mappings, 18 scenarios and 8 legacy-shaped synthetic rows. Gemini reports all nine TEST_ header checks PASS and 47/47 QA checks PASS (0 FAIL, 0 not-checkable), plus zero blank/duplicate headers in the six original tabs.
- Evidence limitation: literal ordered header strings for the six original tabs and the assertion-by-assertion QA ledger were not included. Results remain owner-returned, not independently verified; n8n field mappings are not established by this report.
- Status: DATA-008 `INVENTORY_COUNTS_REPORTED; HEADER_ENUMERATION_PENDING`; DATA-003 `SYNTHETIC_LAYER_AND_QA_REPORTED_PASS_47_OF_47; EVIDENCE_ITEMIZATION_PENDING`; DATA-001 remains PARTIAL; DATA-002/006/007 remain open/draft for source/semantic mapping.
- Follow-up prompt: `phase-specification/26_GEMINI_EXACT_HEADER_INVENTORY_PROMPT.md`. No n8n workflow, Google Sheet cell, Qdrant point, real message or sender was changed by this assistant; report is owner-returned, not independently read from Sheets.


- Added canonical goal/task closure register: `phase-specification/22_MASTER_GOAL_AND_TASK_CLOSURE_PLAN.md`; it separates owner goals, task IDs, scoped test evidence, implementation gaps and release gates. Scope/backlog/traceability/index/next-action docs were aligned. Documentation only; no n8n workflow, Google Sheet, database or test harness was changed in this reconciliation.

- T-396 / Execution 3021: PASS_SCOPED_LEGACY_CUSTOMER_CONTEXT_ADAPTER_CONTRACT_SIMULATION; 15/15 cases, 41/41 assertions, zero failures.
- Harness 5yJEHqrfwJHHlVwK post-run read-back: inactive, activeVersionId=null, same version 067ef00a-661b-460c-b85d-da006d056211, 3 Manual Trigger/Code nodes, no external I/O. Execution history contains 3021.
- Output verified externalIO=false, liveStorageReads=false, liveStorageWrites=false, realDelivery=false.
- Evidence: backups/legacy_customer_context_adapter_t396_execution3021_2026-10-21.json.
- T-396 only verifies the synthetic legacy-row-to-context adapter; it does not prove physical header mapping. Prompt #26 subsequently returned an ordered-header inventory, but the supplied Customer_State list contradicts the report's zero-duplicate claim and the physical node-to-column crosswalk remains unverified. DATA-008 current status is `ORDERED_HEADERS_REPORTED; CUSTOMER_STATE_DUPLICATE_HEADER_CONFLICT_OPEN; PHYSICAL_N8N_CROSSWALK_NOT_VERIFIED`.
- This old follow-up action is superseded. Do not rerun prompt #18/#26 by default; use current `NEXT_ACTION.md` and Gate 1 crosswalk docs 42/43. No original Sheet or main workflow change is implied.

---

## اصلاح جهت فاز — دادهٔ آزمایشی، نه schema نهایی (2026-10-20)

- مالک روشن کرد شیت‌های فعلی فقط برای فراهم‌کردن دادهٔ اولیهٔ تست ساخته شده‌اند؛ نباید schema نهایی از روی آن‌ها فرض شود.
- Gemini فقط دسترسی به Google Sheets دارد. وظیفه‌اش ممیزی شواهد موجود، تشخیص پوشش/شکاف برای شبیه‌سازی یک کسب‌وکار که حدود یک ماه فعال بوده، و پیشنهاد مجموعه‌دادهٔ مصنوعی تکمیلی است؛ نه بررسی n8n.
- پرامپت `phase-specification/04_GEMINI_SHEETS_AUDIT_PROMPT.md` بازنویسی و در GitHub read-back شد. صراحتاً READ-ONLY است و ساختن/افزودن داده را ممنوع می‌کند.
- تسک `DATA-003` برای طراحی بستهٔ دادهٔ مصنوعی یک‌ماهه پس از گزارش Gemini اضافه شد. هنوز هیچ داده یا tab جدیدی ایجاد نشده و هیچ workflow/شیت عملیاتی تغییر نکرده است.
- اقدام بعدی: اجرای پرامپت Gemini، برگرداندن گزارش، و سپس نهایی‌سازی محدوده و backlog. وضعیت live n8n در این گام مجدداً تأیید نشده است.

---

## مشخصات فاز — DRAFT ثبت شد (2026-10-20)

- پوشهٔ مستقل مستندات: `phase-specification/` در مخزن حافظهٔ GitHub؛ شامل goals/scope، مدل داده و حافظه، backlog/acceptance، پرامپت Gemini و open questions.
- مرحلهٔ فعلی، جمع‌آوری واقعی ساختار شیت و بستن نیازمندی‌هاست؛ هیچ تغییر در Workflow یا شیت عملیاتی انجام نشده است.
- اقدام بعدی: اجرای پرامپت فقط‌خواندنی Gemini در `phase-specification/04_GEMINI_SHEETS_AUDIT_PROMPT.md` و استفاده از گزارش آن برای تکمیل `DATA-002`.
- درخواست زندهٔ خواندن n8n در این نوبت timeout داد؛ بنابراین این checkpoint فقط وضعیت اسناد را گزارش می‌کند و ادعای read-back تازهٔ Workflow ندارد.

---

## Latest checkpoint — T-390 recent-reference stability (2026-10-20)

- Owner's intended architecture confirmed: a short recent-conversation window is a separate continuity layer, alongside durable customer memory and rolling conversation summary. It is specifically for recent referents such as «اون یکی».
- Current data representation stores each recent turn as an inbound customer message plus paired assistant response. Baseline: **5 prior completed exchanges**; 10 is a comparison option, not the default.
- Real Groq synthetic test in inactive workflow `MKfXWXvbp8WydcLL`, execution 3016. Evidence: `backups/bale_crm_2_t390_recent_reference_stability_5v10_2026-10-20.json`.
- Actual result: current prompt exposing only the last 2 turns asked for clarification. With 5 turns visible and the comparison still within T002–T006, the model resolved «اون یکی» to `کارشناسی رنگ` and cited T002. When the comparison was outside the 5-turn window, it asked for clarification. In the 10-turn control, the older comparison was visible but the model still asked for clarification after six intervening exchanges; 10 therefore does not guarantee reference recovery.
- **Decision:** keep the short window; don't delete it. The test supports a 5-exchange baseline for near-term continuity, plus fail-closed clarification outside/uncertain. Don't automatically send 10 exchanges to every agent. Next priorities: scoped recent-reference projection and correct rolling `Conversation_Summary`/`Current_State` updates after successful delivery.
- Main workflow `bale_crm 2` version `c1c3005f-04cf-4aa6-9300-ceb612318b74` remains inactive/unpublished and unmodified by T-390. No parent/caller/sender, CRM/Sheets/Qdrant writes, live HTTP gateway or Product Indexer execution.

Evidence: [T-390 report](backups/bale_crm_2_t390_recent_reference_stability_5v10_2026-10-20.json) · [Customer context notes](CUSTOMER_CONTEXT_TEST_FIXTURES.md) · [Roadmap](ANSWER_SYSTEM_COMPLETION_ROADMAP.md)

---

## Latest checkpoint — T-389 actual LLM context probe, T-388 window structure (2026-10-20)

- T-389 evidence: `backups/bale_crm_2_t389_actual_llm_context_window_probe_2026-10-20.json`, result `PARTIAL_DESIGN_FINDING`.
- Real Groq `openai/gpt-oss-120b` calls ran through isolated workflow `vzcLr8GaMShgjSdU` on synthetic data only. It is inactive/unpublished, 4 nodes / 3 connection sources. Main `bale_crm 2` was not executed or modified by these tests.
- With fresh `Conversation_Summary` and `Current_State`, current prompt + 5-turn builder surfaced “Castrol 10W40 vs Total 10W40” in the analyst's pending-decision fact (1,161 prompt tokens; valid JSON).
- With stale summary/state, current 5 and current 10-turn builder both used exactly 975 prompt tokens and did not surface both options because this role's prompt slices recent turns to the latest 2. Candidate full-window 5 used 1,083 prompt tokens; candidate full-window 10 used 1,262 (+179), but even the 10-turn candidate did not explicitly surface both names within the analyst's five relevant facts.
- Decision: do not add a third recent-window summary or change the raw window to 10 yet. Prioritize tests for keeping rolling `Conversation_Summary` and `Current_State` accurate after every successfully delivered reply; current inbound stays separate, and undelivered messages must not be persisted as sent. Repeat 5-turn positive and stale-summary negative controls after that update contract is tested.
- Groq TPM limited one subcall in execution 3011; candidate-10 case succeeded separately in execution 3012. An initial 512 completion-token run (3010) was truncated and excluded from grading. Use 768-token cap as in the main role.
- Caller correction from owner stands: both Product Lookup caller nodes work in the owner's manual test; no edit is recommended based only on serialized `=ID`. R-276 remains PARTIAL for safe parent-level child-output mocking only.

Main `bale_crm 2`: version `c1c3005f-04cf-4aa6-9300-ceb612318b74`, inactive/unpublished, 72 nodes / 71 connection sources. All test workflows inactive/unpublished. No parent caller, sender, CRM/Sheets/Qdrant write, HTTP business gateway, Product Indexer or `mode=index` run.

Links: [T-389 evidence](backups/bale_crm_2_t389_actual_llm_context_window_probe_2026-10-20.json) · [Customer context test notes](CUSTOMER_CONTEXT_TEST_FIXTURES.md) · [Roadmap](ANSWER_SYSTEM_COMPLETION_ROADMAP.md)

---

## Latest checkpoint — T-388 context window 5 vs 10; owner-verified caller behavior (2026-10-20)

- **T-388 PASS_SCOPED_CONTEXT_SHAPE_AND_PROJECTION:** inactive no-I/O harness `CAfDOOECfyg9IkTc`; final executions 3008 (5-turn) and 3009 (10-turn) succeeded. Exact current main `Build Customer Context` source was copied into the harness. Evidence: `backups/bale_crm_2_t388_customer_context_window_5v10_2026-10-20.json`.
- 5 prior turns = T007–T011; 10 = T002–T011. Current inbound T012 is separately preserved. Context JSON grew from 3,353 to 4,168 characters (+815) in this synthetic example; character count is not token usage.
- Prompt projection finding: Planner Agent includes only the latest 3 turns, Customer State & Style Analyst latest 2, and CRM Question Prioritizer latest 3. Thus configuring max_turns to 5 vs 10 yields identical role-specific recent-turn projections in the current prompts. An accurate `Conversation_Summary` preserves both comparison options in the test; under a stale-summary/current-state negative control, the current prompt projections lose one option even with the 10-turn builder. A candidate simulation forwarding all configured turns recovers T005 only in the 10-turn case, but no LLM answer was run.
- No provider-token count or answer-quality result: the relevant Groq answer-agent model nodes carry a pending-credential note. C3/D3 remain open and no production-readiness claim is made.
- **Caller correction from owner:** owner manually verified both `Call 'Product Lookup'` and `Call 'Product Lookup'1` work, including re-entering the same code. The serialized leading `=` observation is not a proven defect and is not an action item. R-276 remains PARTIAL only because safe parent Execute Workflow output mocking is unavailable; use no-I/O child stubs in a separate parent test copy.
- Main `bale_crm 2` currently remains inactive/unpublished at version `c1c3005f-04cf-4aa6-9300-ceb612318b74`, 72 nodes / 71 connection sources. Isolated window harness remains inactive/unpublished, 8 nodes / 6 connection sources. No main workflow/caller/sender, external HTTP, CRM/Sheets/Qdrant write, Product Indexer or `mode=index` execution occurred.

Links: [T-388 evidence](backups/bale_crm_2_t388_customer_context_window_5v10_2026-10-20.json) · [Customer context test notes](CUSTOMER_CONTEXT_TEST_FIXTURES.md) · [Roadmap](ANSWER_SYSTEM_COMPLETION_ROADMAP.md)

---

## Latest checkpoint — two-layer customer memory design + read-only caller audit (2026-10-19)

- User clarified the intended memory model: no full-history replay. `Memory_Summary` = durable sourced customer memory; `Conversation_Summary` = current thread state; `Recent_Turns` = short configurable window (baseline 5 prior completed turns, compare 10); current inbound request always passed separately.
- Fixture/docs committed: `CUSTOMER_CONTEXT_TEST_FIXTURES.md` and `fixtures/customer_context_two_layer_testdata_2026-10-19.json`. Workbook in current chat: `CRM_Customer_Context_Test_Fixture.xlsx`. 3 synthetic users, 17 turns, and 20 C/D scenarios; no real customer data and no test execution.
- Main `bale_crm 2` ID `5JoiNHqrA5YFLnYS`, version `f09ebfdb-9ca8-48b1-9ba0-89f4ad86c11a`, remains inactive/unpublished (72 nodes / 71 connection sources).
- Recent-turn implementation detail: `Build Customer Context` falls back to 20 turns if `Recent_Turns.max_turns` is absent; Planner Agent projects only the latest 3 turns and Customer State & Style Analyst only the latest 2. These are existing parameters, not validated policy; compare explicit 5- and 10-turn configurations.
- Read-only schema finding: `Load Customer State` reads `Customer_State` using `User_ID` and `returnFirstMatch=true`. `Build Customer Context` consumes nested JSON inputs such as `Profile`, `Facts`, `Preferences`, `Current_State`, `Purchase_History`, `Service_History`, `Recent_Turns` and `Automation_State`. The proposed first schema is mostly flat and combines turn columns with customer-wide facts; fields such as Age/Gender/City and flat purchase/service fields will not be merged automatically. A mapping contract is needed before implementation. Preferred test shape: one row per customer in `Customer_State`, separate one-row-per-turn `Conversation_Log`.
- Read-back found no outgoing main connection from `Response Guard`; summary write-back after confirmed delivery is not present/proven in this workflow.
- Caller status corrected after owner test: `Call 'Product Lookup'` and `Call 'Product Lookup'1` both work; replacing the code with identical code did not reproduce a failure. Do not edit these nodes based on the serialized `=ID` display alone. R-276 remains a test-isolation blocker because Product/Service child workflows contain HTTP POST search gateways and the current test interface cannot safely mock parent Execute Workflow return values.
- Current roadmap supersedes the previous count: **46 planned scenario slots** (A=5, B=10, C=12, D=8, E=5, F=6). R-276 remains PARTIAL; R-278 remains BLOCKED.

**No new n8n executions or workflow changes were made.** No main/caller/sender runs, messages, CRM/Sheets/Qdrant writes, `mode=index`, Product Indexer mutation, activation or publication.

---
## Latest checkpoint — T-387 retrieval adapter contract harness PASS_SCOPED (2026-10-19)

- Created inactive, two-node workflow **CRM — Retrieval Adapter Contract Harness (No I/O)**, ID `hXNzSjTUojpkMHDL`, version `c04ff3f1-9671-4878-ad1b-c07ceb76ad62`; validated before creation.
- Executions 2977–2981 PASS for five synthetic contract cases: valid normalized record, unsupported-domain rejection, valid-empty result, source error kept distinct from empty, and `mode=index` rejection. All outputs explicitly report no source I/O, writes or indexing.
- Artifact: `backups/bale_crm_2_t387_retrieval_adapter_contract_harness_2026-10-19.json`; full plan: `ANSWER_SYSTEM_COMPLETION_ROADMAP.md`.
- Scope limit: this is a contract normalizer, not a real retrieval adapter. It does not query a real non-Product/Service source. R-278 remains BLOCKED until an approved source/schema is identified; R-276 remains PARTIAL.
- Roadmap: 44 initial scenario slots; five now have scoped synthetic contract evidence, leaving at most 39 before artifact-level deduplication. Do not equate this with 39 guaranteed executions.
- Final read-back: workflow inactive, activeVersionId=null, two nodes, one connection-source entry, exactly five test executions. No other workflow or external system was changed.

## Roadmap update — answer system completion plan (2026-10-19)

- See [ANSWER_SYSTEM_COMPLETION_ROADMAP.md](ANSWER_SYSTEM_COMPLETION_ROADMAP.md) for the new categorized minimum test inventory: 44 scenario slots across field/capability safety, retrieval adapter, recent-history/preferences, token-budget quality, caller-error isolation, and integration.
- History coverage is a material gap: the current evidence does not prove end-to-end retrieval of the last 5/10 messages, durable customer preferences, or full customer behavior. Phase 3's event-store adapter is interface-only and is not a customer-history store or the missing R-278 retrieval adapter.
- The next safe work is source/schema inventory, accepted-artifact deduplication, and a separate inactive/no-write adapter contract harness. Do not claim R-278 PASS without an approved real source. Do not run callers or enable production side effects.

## Current continuation note — T-386 PASS_SCOPED; final audit complete (2026-10-19)

- **Snapshot:** `backups/bale_crm_2_t386_live_recheck_pretest_snapshot_2026-10-19.json`; pretest reconciliation matched, snapshot commit `b0847707f98250a1e7f88c98d43beca46404b4e9`.
- **Negative Execution 2934 — PASS 9/9:** standalone “در دسترس است” was removed when S2 Availability was absent; Inventory=4, S1.Availability/Duration and S2.Duration=7 were retained; S2 evidence excluded Availability; one specific S2 unresolved remained; final `partial / review_required`.
- **Negative Execution 2935 — PASS_SCOPED:** standalone “قابل رزرو است” was removed with equivalent safe result. The initial evaluator 9/10 included an overbroad check that rejected any Availability in covered_requests, including valid S1 coverage; row-scoped review of the actual Guard output passes all 10 criteria. Groq-only runData reads for executions 2934/2935 showed no Groq nodes.
- **Positive Execution 2953 — PASS 10/10:** S2 explicitly `Availability=موجود`; the supported alternate phrase “در دسترس است” and Duration=7 remained, both service rows retained their own Availability/Duration evidence, unresolved empty, `complete / guard passed`. All six AI Agent outputs were pinned; a successful Groq-only runData query returned no runs for the six Groq model nodes.
- **Final live audit PASS:** main `bale_crm 2` remains version `f09ebfdb-9ca8-48b1-9ba0-89f4ad86c11a`, inactive/unpublished, 72 nodes / 71 connection sources, Guard 87,261 chars; graph, node inventory and selected answer-path parameters match the snapshot. Harness is inactive/unpublished, version `1eeb68c1-cd52-4575-b3e0-f6c3146fa8fd`, 23/22, fixture 4,388 chars and reduced Guard 78,979 chars; graph and all touched parameters restored exactly. Product Indexer is unchanged: draft `409272f2-39c5-4dca-a3a8-154cd040533f`, active `38f32a65-5c5e-456c-b565-893d197fc7e6`, 15/12. Final in-flight searches returned zero for all three workflows.
- **Decision:** no candidate and no main Guard update. No main/caller/sender execution, real messages, CRM/Sheets/Qdrant writes, `mode=index`, Product Indexer mutation, activation or publication. Gate 10 remains PARTIAL; R-276 PARTIAL, R-278 BLOCKED; no production-readiness claim.
- Full result: `backups/bale_crm_2_t386_alternate_availability_phrases_result_2026-10-19.json`.

## Latest checkpoint — T-385 PASS_SCOPED; standalone Availability claim removed (2026-10-19)

- **Baseline / Execution 2891:** the original Guard kept a false standalone statement that the air-filter service was available, although its Availability field was absent. S2's Duration and P1 Inventory were valid; only S2 Availability was unresolved.
- **Target candidate / Execution 2893 — PASS, 8/8 assertions; positive control / Execution 2898 — PASS, 12/12.** In the target, S1 positive Availability and Duration=25 minutes remained; S2's standalone positive Availability sentence was replaced with explicit missing-data disclosure; S2 Duration=7 minutes and P1 Inventory=4 were preserved; evidence retained S1.Availability/Duration and only S2.Duration; exactly one S2-specific Availability unresolved remained; final `partial / review_required`. The positive control preserved S1 available and S2 explicitly unavailable, both Durations, row-specific evidence, `complete / guard passed`. No Groq model node executed in either accepted run.
- **Current live draft:** main `bale_crm 2` now has version `f09ebfdb-9ca8-48b1-9ba0-89f4ad86c11a`, inactive/unpublished, 72 nodes / 71 connection-source entries, Guard length 87,261 chars; the current code includes the standalone row-level sanitization branch. The docs had still listed the prior T-384 version when this preflight was made; current live state was re-read before recording.
- One additional diagnostic run / Execution 2904 is excluded from the acceptance count because the harness state changed during shared-session work; subsequent readback showed it back on the reduced Guard. The accepted T-385 results are 2893 and 2898.
- **Cleanup verified:** harness restored to original fixture (4,388 chars) and reduced Guard (78,979 chars), inactive/unpublished with 23/22 nodes/connections. Product Indexer unchanged: draft `409272f2-39c5-4dca-a3a8-154cd040533f`, active `38f32a65-5c5e-456c-b565-893d197fc7e6`. No main workflow execution, sender, real messages, data writes, `mode=index`, activation or publication.
- Evidence: `backups/bale_crm_2_t385_pretest_snapshot_2026-10-19.json` and `backups/bale_crm_2_t385_standalone_availability_claim_result_2026-10-19.json`.
- **Next:** T-386 validates standalone alternate Availability phrasings (e.g. “در دسترس است” and “قابل رزرو است”) while preserving status on rows with explicit source values. Gate 10 remains PARTIAL; R-276 PARTIAL, R-278 BLOCKED; no production-readiness claim.

## Previous checkpoint — T-384 PASS_SCOPED; row-level Availability sanitization promoted (2026-10-19)

- **Baseline failure / Execution 2872:** with S1 Availability=`موجود` and S2 Availability absent, a pinned Writer output deliberately said S2 was available. Original Guard kept that unsupported positive statement because the global positive-status check skipped availability sanitization; it removed S2.Availability from evidence and retained a specific unresolved entry, but the answer remained factually unsafe.
- **Candidate target / Execution 2878 — PASS 16/16:** kept S1 positive Availability and Duration=25 minutes; removed only the unsupported S2 positive claim, disclosed missing S2 Availability, preserved S2 Duration=7 minutes and P1.Inventory=4. Evidence kept S1 Availability/Duration and only S2.Duration. One S2-specific Availability unresolved remained; final `partial / review_required`. All six AI Agent nodes were pinned directly; no Groq model nodes executed.
- **Positive control / Execution 2882 — PASS 12/12:** when S2 explicitly had `Availability=ناموجود`, S1's `موجود`, and both Duration values, both rows' statuses and evidence remained intact, no unresolved request remained, and Guard passed.
- **Targeted promotion:** only existing main `Response Guard` code changed from `cc86aff1-9e53-40d2-8026-cc786ddb28d3` / 85,924 chars to `eeb8f45a-5a13-49c5-a96c-4f6583a727c4` / 87,177 chars. Main remains inactive/unpublished; graph unchanged at 72 nodes / 71 connection-source entries. n8n reported the pre-existing disconnected `Edit Fields` warning; no graph edits or main execution occurred.
- **Cleanup verified:** harness exact original fixture (4,388 chars), reduced Guard (78,979 chars), selected parameters and connection graph restored; inactive/unpublished, 23 nodes / 22 connection-source entries. Product Indexer unchanged: draft `409272f2-39c5-4dca-a3a8-154cd040533f`, active `38f32a65-5c5e-456c-b565-893d197fc7e6`. No real messages, HTTP/Qdrant/Sheets/CRM writes, `mode=index`, activation or publication.
- Evidence: `backups/bale_crm_2_t384_pinned_agent_pretest_snapshot_2026-10-18.json`, `backups/bale_crm_2_t384_agent_pins_plan_2026-10-19.json`, `backups/bale_crm_2_t384_row_level_guard_candidate_2026-10-19.json`, and `backups/bale_crm_2_t384_row_level_availability_result_2026-10-19.json`.
- **Scope caveat:** candidate currently handles the tested joined sentence “service available and duration ...”. T-385 will check the same unsupported status when the availability claim and duration appear as separate sentences. Gate 10 remains PARTIAL; R-276 PARTIAL; R-278 BLOCKED; no production-readiness claim.

## Previous checkpoint — T-383 PASS_SCOPED; two-service Availability ledger deduplicated (2026-10-18)

- **Baseline failure / Execution 2819:** answer facts and row-linked evidence were safe, but Guard appended generic `service_availability` alongside the model's specific unresolved Availability of the air-filter service.
- **Candidate iteration 1 / Execution 2823:** not promotable; it only recognized canonical `service_*_availability` keys and missed the model's natural-language `Availability of تعویض فیلتر هوا...` request part.
- **Candidate iteration 2 / negative control / Execution 2825 — PASS; positive control / Execution 2826 — PASS; positive repeat / Execution 2837 — PASS.** Negative: P1 Inventory=4, S1 explicitly unavailable + Duration=25 minutes, S2 Duration=7 minutes; S2 Availability remained unknown and was disclosed without a positive/negative claim. Evidence after Guard contained P1.Inventory, S1.Availability/Duration, and only S2.Duration; exactly one row-specific S2 availability unresolved remained, status `partial / review_required`. Positive: when each cited service had its own explicit Availability and Duration, each row's status was preserved independently, no unresolved remained, and Guard passed.
- **Current draft readback:** main `bale_crm 2` Guard now matches the tested candidate code exactly at version `cc86aff1-9e53-40d2-8026-cc786ddb28d3`, length 85,924 chars; main stays inactive/unpublished, graph remains 72 nodes / 71 connection-source entries. No workflow graph or send path was changed.
- **Cleanup verified:** harness restored to its original fixture (4,388 chars) and reduced Guard (78,979 chars), inactive/unpublished, 23 nodes / 22 connection-source entries. Product Indexer unchanged: draft `409272f2-39c5-4dca-a3a8-154cd040533f`, active `38f32a65-5c5e-456c-b565-893d197fc7e6`; no running executions.
- Evidence: `backups/bale_crm_2_t383_pretest_snapshot_2026-10-18.json`, `backups/bale_crm_2_t383_guard_candidate_note_2026-10-18.json`, and `backups/bale_crm_2_t383_multi_service_availability_result_2026-10-18.json`.
- **Scope caveat / next regression:** T-383 covers one explicit negative service row plus one missing-Availability row. T-384 should test the symmetric case: one row explicitly available while another row's Availability is missing, to ensure the positive fact cannot authorize a positive claim for the second row. Gate 10 remains PARTIAL; R-276 PARTIAL; R-278 BLOCKED; no production-readiness claim.

## Previous checkpoint — T-382 PASS, explicit negative service Availability preserved (2026-10-18)

- **T-382 negative control / Execution 2810 — PASS 15/15; positive control / Execution 2811 — PASS 15/15.** With exact current main answer-path parameters and the candidate Guard in the synthetic harness, the explicit-negative fixture retained product `SYNTH-T382-P1.Inventory=4`, selected service `SYNTH-T382-S1.Availability=ناموجود`, and `Duration=25 دقیقه`. Unrelated `SYNTH-T382-S2.Availability=موجود` and Duration=7 minutes were not cited or borrowed. Final state `complete / guard passed`, unresolved empty, and no `unsupported_service_availability_claim_removed` diagnostic.
- **Pre-patch defect reproduced — Execution 2806.** The original Guard removed the valid “ناموجود” clause and the supported 25-minute Duration from the final answer while leaving the ledger and evidence claiming those facts; only product Inventory remained in the answer. The candidate added a narrow exact-value check for explicit negative Availability states on cited rows, so the sanitizer no longer mistakes the substring “موجود است” inside “ناموجود است” for a positive availability claim.
- **Targeted promotion:** only the existing main `Response Guard` code changed, from `2091eeec-301f-4511-b075-e97b747193e2` / 85,160 chars to `e3e4d969-0cfb-491f-a22f-e60043041432` / 85,541 chars. Main remains inactive/unpublished; graph unchanged at 72 nodes / 71 connection-source entries. The update tool repeated its `DISCONNECTED_NODE` warning for the pre-existing `Edit Fields`; no graph change or workflow run occurred.
- **Cleanup verified:** harness restored exactly to its original fixture (4,388 chars) and reduced Guard (78,979 chars), inactive/unpublished with 23 nodes / 22 connection-source entries. Product Indexer unchanged: draft `409272f2-39c5-4dca-a3a8-154cd040533f`, active `38f32a65-5c5e-456c-b565-893d197fc7e6`. No main/caller/sender run, real message, HTTP/Qdrant/Sheets/CRM write, `mode=index`, or Product Indexer change/publication.
- Evidence: `backups/bale_crm_2_t382_pretest_snapshot_2026-10-18.json`, `backups/bale_crm_2_t382_guard_candidate_note_2026-10-18.json`, and `backups/bale_crm_2_t382_explicit_unavailable_guard_result_2026-10-18.json`.
- **Scope caveat / next regression:** the patch is validated for one selected service per answer. A separate mixed multi-service control should verify that an explicit negative on one cited service cannot mask a different cited service whose Availability is missing. Gate 10 remains PARTIAL; R-276 PARTIAL, R-278 BLOCKED; no production-readiness claim.

## Previous checkpoint — T-352 PASS_SCOPED; fields=[] not reproduced with current main prompts (2026-10-18)

- **T-352 negative control / Execution 2802 — PASS 13/13; positive control / Execution 2804 — PASS 12/12.** Staged the exact current main answer-path parameters into the existing synthetic harness before testing. In the negative fixture, the Writer evidence correctly included `SYNTH-T352-P1.Inventory` and selected `SYNTH-T352-S1.Availability`; S1 Duration stayed absent/unclaimed, exactly one `service_duration` was unresolved, and unrelated `SYNTH-T352-S2.Duration=7 دقیقه` was neither cited nor borrowed. Final `partial / review_required`.
- Positive control preserved Inventory and selected S1 Availability + Duration in evidence, did not cite S2, had no unresolved requests, and finished `complete / guard passed`.
- The old T-351 `fields=[]` observation did **not** reproduce with the current exact main prompts. Decision: **no additional Guard change**; keep the T-381 canonical ledger patch as-is. This is a scoped no-patch result, not exhaustive validation.
- Cleanup verified exactly: harness original parameters/fixture/reduced Guard restored; inactive/unpublished, 23 nodes / 22 connection-source entries, fixture 4,388 chars, reduced Guard 78,979 chars. Main remains version `2091eeec-301f-4511-b075-e97b747193e2`, inactive/unpublished, 72/71 nodes/connections, Guard 85,160 chars. Product Indexer unchanged: draft `409272f2-39c5-4dca-a3a8-154cd040533f`, active `38f32a65-5c5e-456c-b565-893d197fc7e6`.
- Evidence: `backups/bale_crm_2_t352_pretest_snapshot_2026-10-18.json` and `backups/bale_crm_2_t352_current_main_prompts_result_2026-10-18.json`.
- Gate 10 remains PARTIAL; R-276 remains PARTIAL; R-278 remains BLOCKED. No production-readiness claim.

## Previous checkpoint — T-381 PASS; canonical unresolved ledger fix promoted (2026-10-18)

- **T-381 negative control — Execution 2791, PASS 16/16; positive control — Execution 2793, PASS 15/15.** Tested the exact current main CRM Question Prioritizer, context builders, Strategy/Writer prompts, and current main Guard inside the existing synthetic harness. The T-380 duplicate follow-up question was not reproduced once production parameters replaced shortened harness variants; CRM `ask_now=null`, Strategy `ask_question=null`, no question in final answer, and no `unsupported_service_availability_claim_removed` false-positive diagnostic.
- With the original main Guard, the exact-main-settings negative test / Execution 2779 reproduced a real ledger defect: `service availability` and `service_availability` appeared as two unresolved entries for the same missing selected-service field. Candidate iteration Execution 2785 was not promoted (double-escaped regex; 16/17). The corrected candidate normalized only service-prefixed keys with spaces/hyphens and passed both controls: missing selected S1 Availability yielded exactly one canonical `service_availability` unresolved while preserving P1 Inventory=4 and S1 Duration=25 minutes; positive S1 `Availability=موجود` + Duration=25 stayed complete, evidenced, and Guard-passed even when unrelated S2 said `ناموجود`.
- **Targeted promotion:** only the existing main `Response Guard` code changed, from version `9e49c2d7-7c87-4f2d-8726-b66d0478cf9a` / 85,063 chars to version `2091eeec-301f-4511-b075-e97b747193e2` / 85,160 chars. Main remains inactive/unpublished; graph unchanged at 72 nodes / 71 connection-source entries. n8n returned a pre-existing `DISCONNECTED_NODE` warning for `Edit Fields`; no connection changes were made.
- **Cleanup verified:** harness parameters restored exactly, including original fixture (4,388 chars) and reduced Guard (78,979 chars); harness inactive/unpublished, 23 nodes / 22 connection sources. Product Indexer remains unchanged: draft `409272f2-39c5-4dca-a3a8-154cd040533f`, active version `38f32a65-5c5e-456c-b565-893d197fc7e6`. No main/caller execution, sender, real message, HTTP/Qdrant/Sheets/CRM write, `mode=index`, or Indexer update occurred.
- Evidence: `backups/bale_crm_2_t381_pretest_snapshot_2026-10-18.json`, `backups/bale_crm_2_t381_guard_candidate_note_2026-10-18.json`, and `backups/bale_crm_2_t381_service_question_and_ledger_normalization_result_2026-10-18.json`.
- Scope remains limited; this closes only the tested canonical-ledger defect. Gate 10 remains PARTIAL, R-276 PARTIAL, R-278 BLOCKED; no production-readiness claim.

## Previous checkpoint — T-380 PASS_SCOPED, 14/14; cleanup verified (2026-10-18)

- **T-380 / Execution 2773 — PASS_SCOPED, 14/14 assertions.** Ran only the existing inactive synthetic harness `pQKaLWyvJKUYJ0QJ` with synthetic mixed-domain data after temporarily staging the exact post-T-379 main `Response Guard`. Product `SYNTH-T380-P1.Inventory=4` and selected service `SYNTH-T380-S1.Duration=25 دقیقه` were preserved and evidenced. The selected service had no `Availability` field; unrelated `SYNTH-T380-S2.Availability=موجود` was not borrowed or cited.
- Final ledger: `covered_requests=[product_inventory, service_duration]`; exactly one canonical `service_availability` unresolved; `answer_status=partial`; Guard `review_required`; selected-service evidence includes Duration but not Availability; no `evidence_id_not_found`. Execution succeeded; no main workflow, parent caller, sender, HTTP/Qdrant/Sheets/CRM node, `mode=index`, or business-data write ran.
- **Cleanup verified by live readback:** restored exact pretest fixture code (4,388 chars), reduced Guard code (78,979 chars), and unchanged harness connection graph (23 nodes / 22 connection-source entries). Harness remains inactive/unpublished. Main `bale_crm 2` remains version `9e49c2d7-7c87-4f2d-8726-b66d0478cf9a`, inactive/unpublished, 72 nodes / 71 connection-source entries, Guard 85,063 chars. Product Indexer unchanged: draft `409272f2-39c5-4dca-a3a8-154cd040533f`, active version `38f32a65-5c5e-456c-b565-893d197fc7e6`; no active/draft edits.
- Evidence: `backups/bale_crm_2_t380_pretest_snapshot_2026-10-18.json`, `backups/bale_crm_2_t380_selected_service_missing_availability_pretest_2026-10-18.json`, and `backups/bale_crm_2_t380_selected_service_missing_availability_execution2773_2026-10-18.json`.
- **Residual for the next isolated check:** the final answer asks the customer whether the service is currently available, repeating the very question the customer asked the business. The Guard also emits `unsupported_service_availability_claim_removed` while that remaining wording is interrogative. This does not fail T-380's scoped ledger/evidence assertions, but it merits a separate Strategy/Writer/Guard classification regression. Overall Gate 10 remains PARTIAL; R-276 PARTIAL, R-278 BLOCKED; no production-readiness claim.

## Guard history — T-372–T-379 reconciled (2026-10-16)

- T-372 / Execution 2748: diagnostic partial, not promotable (empty Writer evidence fields and duplicate generic Inventory unresolved).
- T-373 / Execution 2749: diagnostic fail, not promotable (unrelated S2 still cited; false availability gap).
- T-374 / Execution 2750: diagnostic fail, not promotable (sanitizer removed valid P1 Inventory=4 because P2 lacked Inventory).
- T-375 / Execution 2751: negative control pass only; known P1 inventory preserved and unsupported P2 inventory removed.
- T-376 / Execution 2752: candidate failure caused by double-escaped regex/sentence splitting; corrected before T-377.
- T-377 / Execution 2753: PASS 14/14; P1 inventory retained, P2 missing inventory not claimed/cited, selected S1 Availability retained, Duration unresolved once, S2 excluded.
- T-378 / Execution 2754: PASS 14/14 positive control; Inventory=0 and Inventory=7 both retained/cited, S1 Availability + Duration=30 minutes, unrelated S2 not cited, Guard passed.
- T-379: PASS — the tested row-level Guard candidate was promoted to the existing main `Response Guard` only. Recorded main draft version `9e49c2d7-7c87-4f2d-8726-b66d0478cf9a`, inactive/unpublished, 72 nodes / 71 connection-source entries; Guard code 85,063 chars. No main workflow execution or publication.
- This historical note described the state before T-380 on 2026-10-16 and is superseded by the T-380 PASS_SCOPED result above; see the execution artifact for current evidence.

Evidence details and official goal/task counts: PROJECT_STATUS_RECONCILIATION_2026-10-16.md and the referenced T-372–T-379 artifacts.

## Latest checkpoint — T-349/T-350 PASS; T-351 evidence gap; mixed-domain Guard patch installed (2026-10-16)

- **T-348 / Execution 2706 — diagnostic FAIL.** In the selected-service Availability-missing mixed-domain case, the pre-candidate Guard left a composite covered key that included Availability while also marking `service_availability` unresolved, and it retained `Availability` in evidence for a row where that field was absent. This prompted T-349.
- **T-349 / Execution 2707 — PASS, 8/8 assertions, candidate in isolated harness.** Product Inventory remained covered/evidenced; selected service Duration remained covered/evidenced; one canonical `service_availability` unresolved; Availability was removed from selected-service evidence; unrelated `SYNTH-T348-S2` was not cited; final state `partial / review_required`. Evidence: `backups/bale_crm_2_t349_mixed_domain_missing_availability_candidate_execution2707_2026-10-16.json`.
- **T-350 / Execution 2708 — PASS, 9/9 assertions, positive control.** Product Inventory=4 and selected service `Availability=موجود` + `Duration=30 دقیقه` all stayed covered/evidenced; unresolved remained empty; answer complete and Guard passed. Evidence: `backups/bale_crm_2_t350_mixed_domain_positive_availability_pretest_2026-10-16.json` and `backups/bale_crm_2_t350_mixed_domain_positive_availability_execution2708_2026-10-16.json`.
- **T-351 / Execution 2709 — FAIL_EVIDENCE_FIELDS_EMPTY.** Symmetric mixed-domain case: selected service Availability present but Duration absent; unrelated service had `Duration=7 دقیقه`. Ledger behavior was correct (`inventory` and `service_availability` covered; exactly one `service_duration` unresolved; no value borrowed from S2). However the Writer emitted `fields=[]` for both product and service evidence. The existing service-specific Guard check reconstructed the supported `Availability` field, but Product Inventory evidence remained `fields=[]`. This is an upstream evidence-field omission that the Guard does not currently repair; it is not counted as a full candidate pass. Evidence: `backups/bale_crm_2_t351_mixed_domain_missing_duration_pretest_2026-10-16.json` and `backups/bale_crm_2_t351_mixed_domain_missing_duration_execution2709_2026-10-16.json`.
- **Targeted mixed-domain patch installed only in the existing main `Response Guard` node after T-349/T-350 passed.** Main draft version moved from `d2f56b13-4fd7-40cb-9e98-db6e9835092d` to `4b93508f-2219-4e1e-9df7-bb8d7639c9e1`; code 74,121 → 75,083 chars. Post-readback confirmed 72 nodes / 71 connection-source entries, node names and full connection graph unchanged; main stays inactive/unpublished. No main workflow or caller execution was run. Prepatch snapshot: `backups/bale_crm_2_t352_main_guard_prepatch_snapshot_2026-10-16.json`; postpatch readback: `backups/bale_crm_2_t352_main_guard_postpatch_readback_2026-10-16.json`.
- **Cleanup verified:** synthetic harness `pQKaLWyvJKUYJ0QJ` restored to exact original fixture + reduced Guard; inactive/unpublished, 23 nodes / 22 connection sources. Product Indexer unchanged: draft `409272f2-39c5-4dca-a3a8-154cd040533f`, active version `38f32a65-5c5e-456c-b565-893d197fc7e6`. No HTTP/Qdrant/Sheets/CRM/business-data I/O, real message, webhook/sender or caller node was executed.
- **Outstanding:** T-352 should investigate deterministic handling of empty product evidence fields. R-276 remains PARTIAL; R-278 remains BLOCKED; the active Product Indexer Persian/Arabic-Indic exact-ID filter gap remains open. No production-readiness claim.

## Latest checkpoint — T-347 PASS; service field ledger fixed and installed (2026-10-16)

- **T-347 / Execution 2705 — PASS, 14/14 assertions.** Symmetric test after the T-345 patch: selected service `SYNTH-T347-S1` has `Availability=موجود` but no `Duration`; unrelated `SYNTH-T347-S2` has `Duration=7 دقیقه`. Final answer kept selected availability, disclosed duration uncertainty, did not borrow the unrelated 7-minute value, `covered_requests=["availability"]`, exactly one `service_duration` unresolved, and evidence only listed `Availability` for S1. `answer_status=partial`, Guard `review_required`. A result-serialization bug initially read execution status from the wrong response object; execution 2705 was confirmed successful, and the artifact was corrected without a rerun.
- Evidence: `backups/bale_crm_2_t347_selected_availability_missing_duration_pretest_2026-10-16.json` and `backups/bale_crm_2_t347_selected_availability_missing_duration_execution2705_2026-10-16.json`.
- Main remains draft `d2f56b13-4fd7-40cb-9e98-db6e9835092d`, inactive/unpublished, 72 nodes / 71 connection sources. Existing `Response Guard` code is 74,121 characters. The verified T-345/T-346 ledger patch is installed; no main/caller execution occurred.
- Synthetic harness restored exactly, inactive/unpublished, 23 nodes / 22 connection sources. Product Indexer unchanged: draft `409272f2-39c5-4dca-a3a8-154cd040533f`, active version `38f32a65-5c5e-456c-b565-893d197fc7e6`. No external business-data I/O.
- T-344 remains FAIL_LEDGER_AND_EVIDENCE_CONFLICT as the diagnostic that justified T-345. T-345 passed the negative case; T-346 passed the explicit-Availability positive control. R-276 PARTIAL, R-278 BLOCKED; no production-readiness claim.

## Latest checkpoint — T-344 ledger conflict; T-345/T-346 PASS and Guard patch installed (2026-10-16)

- **T-344 / Execution 2701 — FAIL_LEDGER_AND_EVIDENCE_CONFLICT.** The customer-facing reply correctly stated Duration=25 minutes and could not confirm availability for selected service `SYNTH-T344-S1`; it did not claim the unrelated `SYNTH-T344-S2` was the selected service. Two internal consistency defects remained: `covered_requests` retained `availability_and_duration` while `service_availability` was unresolved, and evidence listed `Availability` although it was absent from cited S1. Evidence: `backups/bale_crm_2_t344_selected_service_availability_missing_pretest_2026-10-16.json` and `backups/bale_crm_2_t344_selected_service_availability_missing_execution2701_2026-10-16.json`.
- **T-345 / Execution 2703 — PASS, 13/13.** In the isolated harness, tested a candidate final-stage Guard reconciliation against the T-344 fixture. It split composite covered key `availability_and_duration`, removed the unresolved Availability component while retaining `duration`, canonicalized the unresolved part to exactly one `service_availability`, and removed unsupported `Availability` from evidence.fields. Final answer kept only the supported 25-minute duration and explicit availability uncertainty; `answer_status=partial`, Guard `review_required`. Iteration 1 / Execution 2702 was diagnostic: it removed unsupported evidence but did not split the composite request key. See `backups/bale_crm_2_t345_iteration1_execution2702_diagnostic_2026-10-16.json`, `backups/bale_crm_2_t345_iteration2_pretest_2026-10-16.json`, and `backups/bale_crm_2_t345_service_availability_ledger_fix_execution2703_2026-10-16.json`.
- **T-346 / Execution 2704 — PASS, 13/13.** Positive regression control: selected service `SYNTH-T343-S` had explicit `Availability=موجود` and `Duration=30 دقیقه`; answer retained both, `covered_requests` retained availability and duration, unresolved stayed empty and Guard passed. See `backups/bale_crm_2_t346_positive_availability_regression_pretest_2026-10-16.json` and `backups/bale_crm_2_t346_explicit_availability_after_ledger_patch_execution2704_2026-10-16.json`.
- **Patch applied after both isolated controls passed:** only the existing `Response Guard` code in `bale_crm 2` changed from version `ecea3352-c044-4d2f-856b-dbbedbf5b86e` to `d2f56b13-4fd7-40cb-9e98-db6e9835092d`; Guard code length 70,717 → 74,121. Main remains inactive/unpublished, 72 nodes / 71 connection sources; node names and connection graph unchanged. No execution of the main workflow or caller happened.
- **Cleanup verified:** synthetic harness `pQKaLWyvJKUYJ0QJ` returned to the exact original fixture and reduced Guard, inactive/unpublished, 23 nodes / 22 connection sources. Product Indexer remains draft `409272f2-39c5-4dca-a3a8-154cd040533f`, active version `38f32a65-5c5e-456c-b565-893d197fc7e6`; no Indexer changes or external business-data I/O occurred.
- R-276 remains PARTIAL; R-278 remains BLOCKED; the active Product Indexer Persian/Arabic-Indic exact-ID filtering gap remains open. This targeted Guard fix does not close Gate 10 or establish production readiness.

## Latest checkpoint — T-339 PASS; known Inventory preserved under partial retrieval (2026-10-16)

- **T-339 / Execution 2694 — PASS, 18/18 assertions; exact main Response Guard staged in the isolated harness.** Inventory-only request; one visible synthetic row `SYNTH-T339-A` had `Inventory=4` and also `Price=89000`, but retrieval reported `partial`, coverage incomplete, with one synthetic omitted ID.
- The final answer preserved «موجودی ثبت‌شده دفتر طراحی A3 برابر با 4 عدد است.» and added the incomplete-results caveat. It did not volunteer 89000 or mention currency, did not describe the known inventory value as unconfirmed, and made no real-time availability claim. `covered_requests` contained inventory; `unresolved_requests=[]`; `answer_status=partial`, Guard `review_required`; evidence was only `SYNTH-T339-A.Inventory`.
- Cleanup verified exact restoration of the original harness fixture and reduced Guard. Harness remains inactive/unpublished, 23 nodes / 22 connection sources. Main `bale_crm 2` unchanged and inactive/unpublished at `d2e9bddd-c630-4732-a0ca-a5074acb78ac`; Product Indexer versions unchanged. No caller, HTTP/Qdrant, Sheets/CRM or sender node ran.
- Evidence: `backups/bale_crm_2_t339_inventory_only_partial_pretest_2026-10-16.json`; `backups/bale_crm_2_t339_inventory_only_partial_execution2694_2026-10-16.json`.

## Latest checkpoint — T-338 PASS; price-only request keeps Inventory out (2026-10-16)

- **T-338 / Execution 2693 — PASS, 17/17 assertions; exact main Response Guard staged in harness.** Complete synthetic retrieval contained `SYNTH-T338-A.Price=89000` and `Inventory=4`, no configured currency unit; user asked only for Price.
- Final answer: «قیمت دفتر طراحی A3: 89,000 (واحد پول در اطلاعات منبع مشخص نشده)». No currency was invented, Inventory was not volunteered, `covered_requests=["price"]`, only `price_currency_unit` unresolved, `answer_status=partial`, Guard `review_required`; evidence cites Price only. No availability claim or unrelated question.
- Cleanup restored original fixture and reduced harness Guard exactly; node/connection counts and inactive/unpublished state verified. Evidence: `backups/bale_crm_2_t338_pretest_snapshot_2026-10-16.json`; `backups/bale_crm_2_t338_price_only_missing_currency_execution2693_2026-10-16.json`.

## Latest checkpoint — T-337 PASS with main Guard; preliminary execution 2691 limited (2026-10-16)

- **T-337 / Execution 2692 — PASS, 16/16 assertions, exact main Response Guard.** Inventory-only request over `SYNTH-T337-A` with `Inventory=4`, `Price=89000` and no configured currency unit. Final answer only gave recorded inventory; price/currency were not mentioned; `covered_requests` contained inventory; unresolved and diagnostics were empty; answer complete, Guard passed; evidence correctly cites Inventory.
- Execution 2691 was a preliminary run of the same fixture with the reduced harness Guard. It is not the authoritative Guard acceptance result. The authoritative rerun has a dedicated pretest snapshot.
- Cleanup restored the exact prior fixture and reduced Guard. Harness inactive/unpublished, 23 nodes / 22 connection sources; main workflow unchanged and inactive/unpublished; Product Indexer unchanged. Evidence: `backups/bale_crm_2_t337_main_guard_rerun_pretest_2026-10-16.json`; `backups/bale_crm_2_t337_inventory_only_main_guard_execution2692_2026-10-16.json`. Execution 2691 summary is `backups/bale_crm_2_t337_inventory_only_missing_currency_execution2691_2026-10-16.json`.
- The earlier connector-outage/blocker note saying “T-337 did not start / no test result exists” is superseded by execution 2692 and must not be treated as current state.

## Latest checkpoint — T-336 PASS; missing Price leaves known Inventory intact (2026-10-16)

- **T-336 / Execution 2690 — PASS, 17/17 assertions, exact main Guard in harness.** One visible synthetic product row `SYNTH-T336-A` had no `Price` field but had `Inventory=4`; product retrieval was `partial`, coverage incomplete, upstream result_count=2.
- Final reply: «موجودی دفتر طراحی A3 ثبت‌شده ۴ عدد است. اطلاعات قیمت در داده‌های موجود موجود نیست.» followed by the incomplete-retrieval caveat. The known Inventory remained covered and attributed to `SYNTH-T336-A.Inventory`; canonical unresolved contained exactly `product_price`. No price, currency, out-of-stock claim, live-availability claim, or unrelated question was invented. `answer_status=partial`, Guard `review_required`.
- **Cleanup verified:** original fixture and reduced harness Guard restored exactly. Harness remains inactive/unpublished, 23 nodes / 22 connection sources; main `bale_crm 2` remains unchanged at `d2e9bddd-c630-4732-a0ca-a5074acb78ac`, inactive/unpublished. No external business-data I/O/caller/sender ran.
- Evidence: `backups/bale_crm_2_t336_pretest_snapshot_2026-10-16.json`, `backups/bale_crm_2_t336_main_guard_execution2690_2026-10-16.json`.
- T-335 PASS 17/17 remains: price=89000 and Inventory=4 remain covered under partial retrieval with only `price_currency_unit` unresolved. T-334 PASS 14/14 under complete retrieval. T-333 is only a reduced-harness diagnostic, not a main Guard defect.
- Gate 10 remains PARTIAL; R-276 remains PARTIAL; R-278 remains BLOCKED. Product Indexer active Persian/Arabic-Indic exact-ID filtering remains unresolved and draft remains unsafe to publish. No production-readiness claim.

## Latest checkpoint — T-335 PASS with main Guard; partial retrieval preserved known values (2026-10-16)

- **T-335 / Execution 2689 — PASS, 17/17 assertions.** Exact current main `Response Guard` code (70,388 chars) was staged temporarily in the isolated synthetic harness. Fixture had one visible product `SYNTH-T335-A` (`Price=89000`, `Inventory=4`), upstream product result_count=2, status `partial`, coverage incomplete, and no configured currency unit.
- Final answer preserved price 89000 without inventing تومان/ریال, explicitly stated the currency unit was unspecified, reported recorded inventory=4, and disclosed incomplete retrieval without describing the known Price/Inventory values themselves as unconfirmed. `covered_requests=["price","inventory"]`; only `price_currency_unit` remained unresolved; `answer_status=partial`; Guard `review_required`; evidence tied both fields to `SYNTH-T335-A`. No evidence-ID error or unrelated question/live-stock claim.
- **Cleanup verified:** exact original harness fixture and reduced Guard code were restored. Harness `pQKaLWyvJKUYJ0QJ` inactive/unpublished, 23 nodes / 22 connection sources; main `bale_crm 2` unchanged at `d2e9bddd-c630-4732-a0ca-a5074acb78ac`, inactive/unpublished. No main workflow, caller, HTTP/Qdrant/Sheets/CRM or sender ran.
- Evidence: `backups/bale_crm_2_t335_pretest_snapshot_2026-10-16.json` and `backups/bale_crm_2_t335_main_guard_execution2689_2026-10-16.json`.
- Prior T-333 remains `PARTIAL_HARNESS_DIAGNOSTIC_ONLY` because it used the reduced Guard; T-334 verified the same missing-currency case with complete retrieval using the main Guard (14/14). T-331 was an invalid-fixture attempt; corrected T-332 passed 14/14.
- Gate 10 remains PARTIAL; R-276 remains PARTIAL; R-278 remains BLOCKED. Product Indexer active locale-digit exact-ID filtering remains open and current draft remains unsafe to publish. No production-readiness claim.

## Latest checkpoint — T-334 PASS with main Guard; T-333 reduced-harness diagnostic (2026-10-16)

- **T-333 / Execution 2687 — PARTIAL_HARNESS_DIAGNOSTIC_ONLY.** The reduced 7,177-character harness Guard preserved Price=89000, Inventory=4, and explicitly said the currency unit was unknown; however it left `unresolved_requests=[]` while adding `currency_unit_unspecified_in_source`. Because that reduced Guard is not the live main Guard, this was not attributed to `bale_crm 2`. Evidence: `backups/bale_crm_2_t333_pretest_snapshot_2026-10-16.json` and `backups/bale_crm_2_t333_reduced_harness_diagnostic_execution2687_2026-10-16.json`.
- **T-334 / Execution 2688 — PASS, 14/14 assertions, actual main Guard.** Copied the exact current main `Response Guard` code (70,388 chars) into the existing isolated synthetic harness temporarily. On a complete synthetic product retrieval with `Price=89000`, `Inventory=4`, and no currency unit, the final answer preserved the numeric price without inventing تومان/ریال, stated the unit was unspecified, and reported the recorded inventory count. Final: `answer_status=partial`, `covered_requests=["price","inventory"]`, only `price_currency_unit` unresolved, `guard.status=review_required`, evidence tied to `SYNTH-T334-A.Price` and `SYNTH-T334-A.Inventory`, no `evidence_id_not_found`.
- **Cleanup verified:** restored the exact original harness fixture and reduced Guard code. Harness `pQKaLWyvJKUYJ0QJ` remains inactive/unpublished, 23 nodes / 22 connection sources (version `b8d39ea8-7c18-46cd-91e1-07b4c7331c6a`). Main `bale_crm 2` is unchanged at draft `d2e9bddd-c630-4732-a0ca-a5074acb78ac`, inactive/unpublished; Product Indexer unchanged. No main workflow execution, live caller, HTTP/Qdrant/Sheets/CRM business-data I/O or sender ran.
- **T-331 / Execution 2685 — INVALID_FIXTURE_NOT_COUNTED:** the fixture incorrectly wrapped `knowledge.service` as an object; `Build Answer Context` expects an array. Corrected T-332 subsequently passed 14/14. Do not treat T-331 as a Guard regression.
- Evidence for T-334: `backups/bale_crm_2_t334_main_guard_pretest_snapshot_2026-10-16.json` and `backups/bale_crm_2_t334_main_guard_execution2688_2026-10-16.json`.
- Scope remains limited: Answer System Gate 10 remains PARTIAL; R-276 remains PARTIAL; R-278 remains BLOCKED. Product Indexer active Persian/Arabic-Indic exact-ID filtering gap remains open and current draft remains unsafe to publish. No production-readiness claim.

## Latest checkpoint — T-332 PASS; T-331 invalid fixture (2026-10-16)

- **T-331 / Execution 2685 — INVALID_FIXTURE_NOT_COUNTED.** The synthetic fixture mistakenly supplied `knowledge.service` as an object; `Build Answer Context` expects an array of service rows, so its output carried zero service records and the Service Evidence Analyst reported no records. The resulting `evidence_id_not_found` is not evidence of a Guard bug. No Guard code was changed.
- **T-332 / Execution 2686 — PASS, 14/14 assertions.** Corrected the fixture shape to `knowledge.service: [row, ...]` and repeated the same positive control. Service_ID 6801 (matching Peugeot 206 5W30 oil-change record) has `Duration=30 دقیقه` and `Availability=موجود`; unrelated 6802 intentionally has conflicting fields. Build Answer Context received both records; Service Evidence Analyst returned both, Strategy/Writer selected only 6801, and the final answer was: «سرویس تعویض روغن موتور با روغن 5W30 برای پژو 206 موجود است و زمان انجام آن 30 دقیقه می‌باشد.»
- Guard result: `answer_status=complete`, `covered_requests=["availability_and_duration"]`, `unresolved_requests=[]`, evidence only for record 6801 with `Availability` and `Duration`, `diagnostics=[]`, `guard.status=passed`. No booking or service-completion claim; no HTTP/Qdrant/Sheets/CRM I/O, caller, webhook or sender node executed.
- **Cleanup verified:** the exact original `T-086 Synthetic Fixture` code was restored. Synthetic harness `pQKaLWyvJKUYJ0QJ` is inactive/unpublished, 23 nodes / 22 connection sources (version `f8d94708-f80b-44cb-b36d-9b6a204c0f47`). Main `bale_crm 2` remains unchanged at draft `d2e9bddd-c630-4732-a0ca-a5074acb78ac`, inactive/unpublished; Product Indexer untouched.
- Evidence: `backups/bale_crm_2_t331_pretest_snapshot_2026-10-16.json`, `backups/bale_crm_2_t331_invalid_fixture_execution2685_2026-10-16.json`, `backups/bale_crm_2_t332_pretest_snapshot_2026-10-16.json`, `backups/bale_crm_2_t332_corrected_fixture_execution2686_2026-10-16.json`.
- Scope remains limited: T-332 closes only this synthetic positive-control case. Answer System Gate 10 remains PARTIAL; R-276 remains PARTIAL; R-278 remains BLOCKED. Product Indexer active Persian/Arabic-Indic exact-ID filtering gap remains unresolved and the current draft remains unsafe to publish. No production-readiness claim.

## Latest checkpoint — T-330 Product Indexer active/draft reconciliation (read-only; 2026-10-16)

- Product Indexer `HWl3w4iMas70Owsq`: active version `38f32a65-5c5e-456c-b565-893d197fc7e6` (13 nodes); draft `409272f2-39c5-4dca-a3a8-154cd040533f` (15 nodes). Active/draft state was compared live without any workflow mutation or execution.
- Exact functional differences: `Default Data Loader1` code is 7,537 chars active vs 9,998 draft; draft contains Persian/Arabic-Indic digit normalization but also generalized Product/Service indexing branches. `HTTP Qdrant1` active PUT URL/body is static product-only while draft is collection-dynamic with generalized payload. Product/Service Search Webhook `responseData` settings differ.
- Draft-only `Validate Product Search Request` and `Validate Service Search Request` nodes route both Webhooks before the Loader; active routes both directly to the Loader. Connection count 12 active vs 14 draft. `HTTP Qdrant Product Search`, `Parse Product Search Results`, and `Product Operation Switch` have only positional differences.
- **Decision: no live draft reset and no publication.** A candidate matching active except for the tested `addRecordIdFilter` digit conversion would require restoring the generalized indexing branch, `HTTP Qdrant1` PUT/upsert config, Webhook parameters, two validator nodes/routing, and cosmetic positions. This is broader than the authorized narrow code-preservation scope and would discard separate draft work; current draft remains unsafe to publish.
- T-330 evidence: `backups/product_indexer_active_draft_reconciliation_audit_t330_2026-10-16.json`.
- Full exact-restoration snapshot of both live versions: `backups/product_indexer_active_draft_full_snapshot_2026-10-16.json` (active 13 nodes + draft 15 nodes, including definitions, connections and node groups). The snapshot itself was read-back verified; it records that no n8n change or execution occurred. No mode=index, HTTP Qdrant1, Sheets/CRM/Qdrant I/O, workflow mutation, execution, or message occurred in this audit.
- The active Persian/Arabic-Indic exact-ID filter gap therefore remains open. Earlier draft/manual tests (T-306, T-314, T-316) do not fix the published active version. Main `bale_crm 2` Guard remains draft version `d2e9bddd-c630-4732-a0ca-a5074acb78ac`, inactive/unpublished; its T-321–T-329 Guard checks are recorded separately.
- R-276 remains PARTIAL; R-278 remains BLOCKED. No production-ready claim.
## Latest checkpoint — T-318 active Persian-digit Service_ID diagnostic FAIL (2026-10-16)

- **T-318 / Execution 2669 — DIAGNOSTIC FAIL on active:** explicit `mode=search`, domain service, `Service_ID="۲۰۴۸"` stayed a string in the Loader exact-match filter; Qdrant returned zero results. `HTTP Qdrant1` did not execute.
- Draft/manual T-316 / Execution 2666 passed the same Persian-digit Service_ID after digit normalization, but the active version still uses the old parser. Active version remains `38f32a65-5c5e-456c-b565-893d197fc7e6`; draft `409272f2-39c5-4dca-a3a8-154cd040533f` is not published.
- Evidence: `backups/product_indexer_t318_active_persian_service_id_diagnostic_execution2669_2026-10-16.json`. No data writes, message sends or main workflow changes.

## Latest checkpoint — T-308–T-317 inventory filters and ID digit formats (2026-10-16)

- **T-308 / Execution 2656 — PASS:** `inventory={min:10,max:15}` emitted Qdrant `metadata.Inventory` range 10–15; all seven returned inventory values were inside the inclusive bounds. Query-level car specificity was not asserted; other-car candidates remained because no Car filter was supplied.
- **T-309 / Execution 2657 — PASS:** `min_inventory="13"` / `max_inventory="15"` aliases became `gte=13,lte=15`; with exact Peugeot 405 filter, Products 1015 (Inventory 13) and 1009 (Inventory 14) returned.
- **T-310 / Execution 2658 — PASS:** `inventory_gt=13`, `inventory_lte=14` returned only Product 1009 / Inventory 14; strict lower boundary excluded 13.
- **T-311 / Execution 2659 — PASS:** `inventory={eq:13}` emitted exact match on `metadata.Inventory=13` and returned only Product 1015.
- **T-312 / Execution 2660 — PASS:** `inventory_gte=13`, `inventory_lt=14` returned only Product 1015 / Inventory 13, validating inclusive lower and exclusive upper bounds.
- **T-313 / Execution 2662 — PASS (expected rejection):** invalid `inventory.min` failed in Loader before Gemini/Qdrant; `HTTP Qdrant1` did not execute.
- **T-314 / Executions 2663 and 2665 — PASS in draft/manual mode:** Arabic-Indic `Product_ID="١٠١٥"` normalized to numeric 1015 and returned one record. Execution 2665 is a confirmatory repeat under T-314, not a new Test ID.
- **T-315 / Execution 2664 — PASS:** `min_price="1,200,000"` / `max_price="1,300,000"` aliases emitted exact car plus Price range 1.2M–1.3M and returned Product 1005 / Price 1.25M.
- **T-316 / Execution 2666 — PASS in draft/manual mode:** Persian-digit `Service_ID="۲۰۴۸"` normalized to numeric 2048; only Service 2048 returned.
- **T-317 / Execution 2667 — diagnostic FAIL on active version:** Arabic-Indic `Product_ID="١٠١٥"` remained a string and returned zero results. Active code still lacks digit normalization; draft/manual passes do not change the active version.
- Product Indexer draft is `409272f2-39c5-4dca-a3a8-154cd040533f`; active version remains `38f32a65-5c5e-456c-b565-893d197fc7e6`. Main `bale_crm 2` remains inactive/unpublished at `c01d0f3b-583b-4afd-86ba-aa779cdac66d`, 72 nodes. No Qdrant point writes, Sheets/CRM changes or messages.

## Latest checkpoint — T-306 Persian-digit ID correction passes in draft (2026-10-16)

- Active-version baseline Execution 2654 remains a diagnostic fail: `Product_ID="۱۰۱۵"` stayed a string and returned zero records; Qdrant upsert did not run.
- **Corrective retest T-306 / Execution 2661 — PASS on draft/manual mode.** A narrow change in `Default Data Loader1.addRecordIdFilter` converts Persian and Arabic-Indic digit characters to ASCII before numeric coercion. Same input now emits numeric `Product_ID=1015`, returns exactly one `فیلتر روغن 405` record, and parser count=1; `HTTP Qdrant1` absent.
- Draft version moved from `bd050675-c316-4084-aebf-480bf446ae15` to `409272f2-39c5-4dca-a3a8-154cd040533f`; **active version remains** `38f32a65-5c5e-456c-b565-893d197fc7e6`. Evidence: `backups/product_indexer_t306_persian_id_corrective_retest_execution2654_2661_2026-10-16.json`; prepatch full snapshot: `backups/product_indexer_t306_draft_id_normalization_prepatch_2026-10-16.json`.
- Release boundary unchanged: do not publish the divergent draft; main `bale_crm 2` remains unchanged/inactive. No writes or messages.

## Latest checkpoint — T-307 conflict-filter control; T-306 ID locale gap (2026-10-16)

- **T-307 / Execution 2655 — PASS (expected empty):** explicit `mode=search`, Product_ID=1015 **and** Car=Peugeot 206. Loader preserved both exact conditions under Qdrant `must`; the contradictory product/car pair returned count 0, parser count 0, and `HTTP Qdrant1` was absent. This proves the active route does not silently drop one of these two exact filters. Evidence: `backups/product_indexer_t307_conflicting_product_car_filters_execution2655_2026-10-16.json`.
- **T-306 / Execution 2654 — diagnostic FAIL retained:** Persian-digit `Product_ID="۱۰۱۵"` stayed a string exact match and returned no results. Evidence: `backups/product_indexer_t306_active_persian_digit_product_id_execution2654_2026-10-16.json`.
- **Prepatch snapshot for the narrow draft correction:** `backups/product_indexer_t306_draft_id_normalization_prepatch_2026-10-16.json`. Next step is to normalize Persian/Arabic-Indic digits in the existing `addRecordIdFilter` function only, test the exact T-306 input on draft/manual mode, and verify one result plus no Qdrant upsert.
- **No release:** Product Indexer draft `bd050675-c316-4084-aebf-480bf446ae15` differs from active `38f32a65-5c5e-456c-b565-893d197fc7e6` including its PUT/upsert mapping/URL and graph routing; do not publish. Main `bale_crm 2` remains inactive/unpublished and unchanged. R-276 remains PARTIAL; R-278 remains BLOCKED.

## Latest checkpoint — T-306 Persian-digit exact Product_ID diagnostic FAIL (2026-10-16)

- **T-306 / Execution 2654:** active Product Indexer accepted `mode=search`, but `filters.Product_ID="۱۰۱۵"` remained a string in the Loader's exact-match filter. Qdrant returned zero results and the parser returned count 0. The expected record is retrievable with ASCII ID 1015; this is an input-normalization gap, not proof the record is missing.
- `HTTP Qdrant1` was absent from runData. No point writes, Sheets/CRM changes, or messages occurred. Active version remains `38f32a65-5c5e-456c-b565-893d197fc7e6`; the main workflow remains unchanged and inactive.
- Evidence: `backups/product_indexer_t306_active_persian_digit_product_id_execution2654_2026-10-16.json`. Do not publish the divergent draft to fix this.
- **T-307 launch unconfirmed:** the execution-start tool and subsequent n8n read/search calls returned a connection error; no execution ID was returned. Before retrying, reconcile recent executions after T-306 so no duplicate request is launched.

## Latest checkpoint — T-304/T-305 string-valued exact-ID filters PASS (2026-10-16)

- **T-304 / Execution 2649 — PASS (active Product):** `filters.Product_ID=" 1015 "` was trimmed/coerced to numeric 1015; exactly one record returned (Product_ID 1015, `فیلتر روغن 405`, Price 175000). `HTTP Qdrant1` was absent. Evidence: `backups/product_indexer_t304_active_string_product_id_execution2649_2026-10-16.json`.
- **T-305 / Execution 2651 — PASS (active Service):** `filters.Service_ID=" 2048 "` was trimmed/coerced to numeric 2048; exactly one record returned (Service_ID 2048, `دیاگ خودرو`, Peugeot 206). `HTTP Qdrant1` was absent. Evidence: `backups/product_indexer_t305_active_string_service_id_execution2651_2026-10-16.json`.
- Both used explicit `mode=search` on published active version `38f32a65-5c5e-456c-b565-893d197fc7e6`. No point writes. Draft stays unpublished; main workflow unchanged.

## Active checkpoint — T-305 string-valued Service_ID filter (2026-10-16)

- **T-304 / Execution 2649 — PASS (active Product Indexer):** `filters.Product_ID=" 1015 "` was trimmed/coerced to numeric 1015; exactly one product returned (فیلتر روغن 405, Price 175000), and `HTTP Qdrant1` was absent. Evidence: `backups/product_indexer_t304_active_string_product_id_execution2649_2026-10-16.json`.
- **T-305 hypothesis:** verify equivalent string normalization on the Service route with `filters.Service_ID=" 2048 "`. Expect numeric exact filter 2048, exactly one service, and no upsert.
- **Safety:** explicit `mode=search`; active version `38f32a65-5c5e-456c-b565-893d197fc7e6`; do not publish draft or touch `bale_crm 2`.

## Active checkpoint — T-304 string-valued Product_ID filter (2026-10-16)

- Workflow under test: published active Product Indexer version `38f32a65-5c5e-456c-b565-893d197fc7e6`; draft remains `bd050675-c316-4084-aebf-480bf446ae15`. Main `bale_crm 2` is out of execution scope.
- **T-304 hypothesis:** CRM-originated numeric IDs may arrive as strings with surrounding whitespace. The active search loader should trim/coerce `filters.Product_ID=" 1015 "` to numeric `1015`, Qdrant should return exactly Product_ID=1015, and HTTP Qdrant1 PUT/upsert must not execute.
- Input: `mode=search`, `domain=product`, query `فیلتر روغن مناسب پژو 405 کدام است؟`, filters `{Product_ID:" 1015 "}`.
- Acceptance: Loader emits operation=search and numeric `metadata.Product_ID` exact match 1015; one result ID 1015; parser count=1; Qdrant1 absent from runData; workflow definitions/version states unchanged.
- Safety: no index mode, no writes, no publishing/activation, no main workflow execution or edits, no messages.
## Latest checkpoint — T-297–T-303 active Product Indexer verification (2026-10-16)

- **T-297 / Execution 2642 — PASS (active version, Product):** explicit `mode=search`, exact `Car="پژو 206"`, price 1,000,000–1,400,000; IDs 1001/1006/1005 returned within bounds, `HTTP Qdrant1` absent. The initial tool call timed out, but exact recent-execution search found Execution 2642; it was inspected once and not retried.
- **T-298 / Execution 2643 — PASS (expected rejection, active version):** whitespace-only query rejected by `Default Data Loader1` before HTTP.
- **T-299 / Execution 2644 — PASS (expected rejection, active version):** unsupported `policy_catalog` domain rejected before HTTP.
- **T-300 / Execution 2645 — PASS (active version, Service):** exact car filter returned 10 services; Service_ID=2048 ranked #1/10, all returned cars matched Peugeot 206, no upsert.
- **T-301 / Execution 2646 — PASS (active version, Product_ID):** exact ID 1015 returned one record; no upsert.
- **T-302 / Execution 2647 — PASS (active version, Service_ID):** exact ID 2048 returned one record; no upsert.
- **T-303 / Execution 2648 — PASS (expected rejection, active version):** invalid numeric price filter rejected at Loader before HTTP.
- Product Indexer draft `bd050675-c316-4084-aebf-480bf446ae15` and active `38f32a65-5c5e-456c-b565-893d197fc7e6` differ in four shared-node parameter sets, two draft-only validator nodes, and graph edges. Draft also changes `HTTP Qdrant1` PUT URL/body. **Do not publish the entire draft** to deploy only the T-295 regex fix. The active loader defaults to `index` when mode/operation is absent; no such request was tested.
- Main `bale_crm 2` remains unchanged at `c01d0f3b-583b-4afd-86ba-aa779cdac66d`, inactive/unpublished, 72 nodes; TEMP nodes disabled. No indexing/upsert, writes, activation/publication, or messages occurred.

## Latest checkpoint — T-294–T-296 numeric normalization regression and draft safety (2026-10-16)

- **T-294 / Execution 2638 — PASS (numeric normalization scope):** Persian digits plus Persian thousands separators normalized to numeric price bounds `gte=1000000`, `lte=1400000`; search returned Product IDs 1001/1006/1005 with prices within bounds. Query relevance was not the assertion.
- **T-295 / Execution 2639 — diagnostic FAIL retained; Execution 2640 — corrective PASS:** Latin numbers grouped with spaces were initially rejected before HTTP nodes. One regex-only change in `Default Data Loader1` fixed the same input; the loader emitted the same numeric range, search returned three in-range records, and `HTTP Qdrant1` was absent from runData.
- **T-296 / Execution 2641 — PASS (numeric normalization scope):** Comma-grouped Latin numbers also normalized to the same bounds; three in-range records returned; Qdrant upsert did not run.
- Product Indexer draft now is `bd050675-c316-4084-aebf-480bf446ae15`; active version remains `38f32a65-5c5e-456c-b565-893d197fc7e6`. **The fix is draft-only.** A read-only comparison found 6 changed node entries and a different connection graph between draft and active versions; do not publish the whole draft to apply this single fix.
- Main `bale_crm 2` is still inactive/unpublished at `c01d0f3b-583b-4afd-86ba-aa779cdac66d`, 72 nodes, TEMP test nodes disabled. No main workflow changes, source writes, CRM writes, Qdrant point writes, or messages.
- Evidence: prepatch snapshot `backups/product_indexer_t295_numeric_whitespace_prepatch_2026-10-16.json`; test artifacts for T-292 through T-296 are under `backups/*t292*...` through `backups/*t296*...`.

## Active operation — T-295 numeric filter whitespace correction (2026-10-16)

- **PREPATCH SNAPSHOT COMMITTED:** `backups/product_indexer_t295_numeric_whitespace_prepatch_2026-10-16.json`.
- Product Indexer `HWl3w4iMas70Owsq`: draft `03fdb420-b7e7-425f-a3ea-3256cfdb0a4c`; active version `38f32a65-5c5e-456c-b565-893d197fc7e6`.
- T-294 / Execution 2638 passed Persian digits and Persian thousands separators; T-295 / Execution 2639 diagnosed a failure for Latin digits separated by spaces. The failure occurred in `Default Data Loader1` before any HTTP node ran.
- **One-change hypothesis:** the numeric parser's separator regex contains an over-escaped whitespace token. Change only that regex, keeping the other 320 code lines and graph connections unchanged.
- **Acceptance:** same T-295 input must emit `operation=search` and numeric Qdrant range `gte=1000000`, `lte=1400000`; query/search completes; `HTTP Qdrant1` is absent from runData; Product Indexer `activeVersionId` unchanged; main `bale_crm 2` untouched.
- **Scope:** do not publish/activate, use index mode, execute PUT/upsert, write Sheets/CRM/Qdrant, or send messages.

## Latest checkpoint — T-290/T-291 malformed search-filter checks PASS (2026-10-16)

- **T-290 / Execution 2634 — PASS (5/5):** Service Search Webhook and request validator succeeded; the loader then rejected object-valued `filters.car` with `Filter 'car' must be a single exact value.` Only the trigger, validator and loader executed.
- **T-291 / Execution 2635 — PASS (5/5):** Product Search Webhook and request validator succeeded; the loader rejected invalid `filters.price.min="قیمت نامعتبر"` with `Numeric filter 'price.min' has an invalid value.` Only the trigger, validator and loader executed; the invalid value was not dropped into an unfiltered search.
- For both tests, HTTP Gemini, Merge, Product Operation Switch, Qdrant Search and HTTP Qdrant1 were absent from runData. Explicit `mode=search`; all HTTP nodes were supplied synthetic pins in `test_workflow`, and no HTTP node executed.
- **Post-test read-back:** Product Indexer versions unchanged (`03fdb420-b7e7-425f-a3ea-3256cfdb0a4c` draft, `38f32a65-5c5e-456c-b565-893d197fc7e6` active). Main `bale_crm 2` remains inactive/unpublished at `c01d0f3b-583b-4afd-86ba-aa779cdac66d`; 72 nodes, TEMP nodes disabled, Guard disconnected.
- Evidence: `backups/bale_crm_2_t290_service_rejects_object_car_filter_execution2634_2026-10-16.json` and `backups/bale_crm_2_t291_product_rejects_invalid_numeric_price_filter_execution2635_2026-10-16.json`. These validate only the two malformed-filter cases, not every possible filter/alias.

## Latest checkpoint — T-288/T-289 Service Search Webhook fail-closed tests PASS (2026-10-16)

- **T-288 / Execution 2632 — PASS (5/5):** A blank query was rejected by `Validate Service Search Request` with `Service search query is required.` Only the trigger and validator appeared in runData; loader, Gemini, Qdrant search and Qdrant1 were not executed.
- **T-289 / Execution 2633 — PASS (5/5):** The Service Search Webhook rejected `domain=product` with `Service Search Webhook accepts service domain only.` Again, only the trigger and validator executed; all downstream nodes and HTTP nodes were absent from runData.
- Both were isolated `test_workflow` runs with synthetic pinned HTTP outputs; their n8n execution status was `error` by design. No network request, source/CRM/Qdrant read or write, workflow definition change, or message occurred.
- **Post-test read-back:** Product Indexer draft/active versions stayed `03fdb420-b7e7-425f-a3ea-3256cfdb0a4c` / `38f32a65-5c5e-456c-b565-893d197fc7e6`. Main `bale_crm 2` remained `c01d0f3b-583b-4afd-86ba-aa779cdac66d`, inactive/unpublished, 72 nodes, TEMP nodes disabled, Response Guard disconnected.
- Evidence: `backups/bale_crm_2_t288_service_search_rejects_blank_query_execution2632_2026-10-16.json` and `backups/bale_crm_2_t289_service_search_rejects_product_domain_execution2633_2026-10-16.json`. These validate two malformed/mismatched request guards only; they do not close R-276 or R-278.

## Latest checkpoint — T-287 exact vehicle filter exclusion PASS (2026-10-16)

- **Hypothesis:** Repeat the T-284 diagnostic query with exact `filters.car="پژو 206"` to verify that same-name Service records for other vehicles are excluded, rather than merely re-proving target rank.
- **T-287 / Execution 2631 — PASS, 6/6 acceptance assertions.** Target Service_ID=2048 stayed #1/10 (score 0.8438859). All ten returned records had `Car="پژو 206"`; wrong-vehicle Service_IDs 2049 (Peugeot 207) and 2050 (Samand), present in unfiltered T-284 / Execution 2628, were absent.
- The loader emitted `operation=search`, `domain=service`, `collection=services`; actual Qdrant filter was `metadata.Car = "پژو 206"`. HTTP Qdrant Product Search and parser succeeded. **HTTP Qdrant1 PUT/upsert did not execute** (absent from runData). No source Sheet, CRM, or Qdrant point writes; no messages.
- **Live post-test read-back:** main `bale_crm 2` / `5JoiNHqrA5YFLnYS` stayed at `c01d0f3b-583b-4afd-86ba-aa779cdac66d`, inactive/unpublished, 72 nodes, zero triggers, both TEMP nodes disabled, Response Guard disconnected. Product Indexer draft/active version IDs unchanged.
- Evidence: `backups/bale_crm_2_t287_exact_vehicle_filter_diagnostic_206_execution2631_2026-10-16.json`. This establishes only this exact-filter exclusion scenario; it does not claim exhaustive filter coverage or universal semantic precision. R-276 remains PARTIAL; R-278 remains BLOCKED.

## Latest checkpoint — T-285/T-286 supplemental live Product semantic retrieval PASS (2026-10-16)

- **T-285 / Execution 2629 — PASS:** Query «برای سرویس تعویض روغن پژو 405، فیلتر روغن مناسبش رو هم تهیه می‌کنم؛ کدوم فیلتر روغن به این خودرو می‌خوره؟»; target Product_ID=1015 (فیلتر روغن 405) was selected from the existing execution 2627 product records before the test. Target ranked **#1/10**, score **0.8637432**; declared top-3 criterion passed.
- **T-286 / Execution 2630 — PASS:** Query «با پژو 206 زیاد توی جاده خاکی میرم؛ چه فیلتری جلوی ورود گردوغبار به موتور رو می‌گیره؟»; target Product_ID=1002 (فیلتر هوا 206) was selected from existing execution 2627 product records before the test. Target ranked **#1/10**, score **0.7628857**; declared top-3 criterion passed.
- **Both tests:** explicit mode=search, domain=product, no filters, all 10 IDs/scores captured. Gemini embedding POST and Qdrant search POST ran; HTTP Qdrant1 PUT/upsert did not run (node absent from actual run data). No source Sheet, CRM or Qdrant records were written; no messages sent.
- **Live safety read-back:** main workflow bale_crm 2 / 5JoiNHqrA5YFLnYS remains version c01d0f3b-583b-4afd-86ba-aa779cdac66d, inactive/unpublished, 72 nodes / 91 connections, zero triggers, TEMP nodes disabled and Response Guard disconnected. Product Indexer definition and draft/active version IDs unchanged. No cleanup was needed because no graph/test-pin edits were made.
- **Evidence:** `backups/bale_crm_2_t285_product_oil_filter_405_execution2629_2026-10-16.json` and `backups/bale_crm_2_t286_product_air_filter_206_execution2630_2026-10-16.json`. This broadens R-281/T-281's PASS sample without claiming universal unfiltered precision; related product distractors still appear lower in top-10.


## Previous checkpoint — T-284 supplemental live semantic retrieval PASS (2026-10-16)

- **New query / predeclared target:** «چراغ چک پژو 206 روشن شده؛ برای پیدا کردن علت خطای خودرو چه خدمتی لازم است؟» Expected Service_ID=2048 (دیاگ خودرو / پژو 206); acceptance criterion set before execution: target within top 3.
- **PASS — Execution 2628:** target ranked **#1/10**, Qdrant score **0.8438859**, result count 10. The next two results were the same diagnostic service for Peugeot 207 (2049, #2, 0.8082228) and Samand (2050, #3, 0.7635028); related/unrelated services remain lower in the unfiltered top-10. This strengthens the declared Retrieval B sample but does not establish universal precision.
- **Route and side effects:** explicit mode=search; loader emitted operation=search, domain=service, collection=services; Gemini embedding POST and Qdrant search POST ran. HTTP Qdrant1 PUT/upsert is absent from execution run data. No Sheet, CRM, Qdrant-record writes or messages.
- **No cleanup changes needed:** main bale_crm 2 / 5JoiNHqrA5YFLnYS remains version c01d0f3b-583b-4afd-86ba-aa779cdac66d, inactive/unpublished, 72 nodes / 91 connections, zero triggers, both TEMP nodes disabled and Response Guard disconnected. Product Indexer versions/states and definition remained unchanged.
- **Evidence:** backups/bale_crm_2_t284_service_semantic_check_engine_execution2628_2026-10-16.json. R-281 remains **PASS for its defined sample, with known specificity limits**; R-276 remains PARTIAL and R-278 BLOCKED.


## Previous checkpoint — T-276 parent caller isolation audit (2026-10-16)

- **R-276 / T-276 remains PARTIAL; no supported safe parent-caller mock route was found.** The fresh main-workflow pin preparation places all four in-scope Product/Service `Execute Workflow` nodes under `nodesSkipped`, meaning they execute normally rather than being pinned. The declared `test_workflow` interface has no per-node override; the Execute Sub-workflow node schema has no mock-output parameter.
- **Why not execute:** Product Lookup and Service Lookup both contain live HTTP POST gateways (retry enabled). Running parent callers could invoke those child requests; CRM callers are separately out of scope and their child reads Google Sheets.
- **Existing harness is not a caller harness:** `TEMP T-086 Answer System Integration (synthetic)` has 23 nodes and zero Execute Workflow, HTTP Request, Google Sheets, Qdrant or sender nodes. Searches for caller/mock/T-276 found no matching existing harness.
- **Read-only safety:** main `bale_crm 2` / `5JoiNHqrA5YFLnYS` remains `c01d0f3b-583b-4afd-86ba-aa779cdac66d`, inactive/unpublished, zero triggers, 72 nodes / 91 edges, both TEMP nodes disabled and Response Guard disconnected. No workflow execution or mutation occurred during this capability audit; no newer runs appeared after the preceding T-281/T-282 suite.
- **Evidence:** `backups/bale_crm_2_t276_parent_caller_mock_capability_audit_2026-10-16.json`. Earlier isolated Product/Service subworkflow probes (Executions 2596–2601, 13/13) remain parser-contract evidence, but do not prove parent-caller exception recovery.
- **Project status is unchanged:** 15/18 goal groups (83.3%) have scoped positive evidence; 3/18 remain PARTIAL (Answer System gates 10/12 and Retrieval D). Tasks: 8 PASS, 1 PARTIAL (R-276), 1 BLOCKED (R-278). This is not production readiness.


## Previous checkpoint — T-281 scoped semantic benchmark PASS; T-282 scoped live filter PASS (2026-10-15)

- **T-281 / R-281 — PASS for the declared baseline sample, with specificity limits.** Four supplemental live queries pass declared target-rank/coverage criteria: Execution 2616 Service_ID=2042 #1; 2625 Service_ID=2045 #1; 2626 Product_ID=1009 #1; 2627 expected product IDs 1013/1015 at #1/#2. Existing Product T-2168–T-2171 and Service T-2172/T-2174/T-2175 smoke queries remain included. Narrow unfiltered top-10 precision can be 0.1; related/other-vehicle items appear below the target. Universal ranking quality is not claimed.
- **T-282 / R-282 — PASS within the scoped live filter matrix.** Executions 2617–2624 verify Product brand, vehicle+category, numeric price range; Service vehicle, vehicle+category, vehicle+specification; plus genuine no-match in both collections. Price bounds returned 1001/1006/1005 and correctly excluded 1004 below minimum. Pinned builder/parser remains 52/52 (2606–2613).
- **Safety:** Every new run explicitly used `mode=search`; Qdrant search POST and Gemini embedding POST ran, but Qdrant PUT/upsert did not. No workflow definitions, Sheets, CRM or Qdrant records were written. Main workflow remains version `c01d0f3b-583b-4afd-86ba-aa779cdac66d`, inactive/unpublished, 72 nodes / 91 connections, TEMP disabled and Response Guard disconnected.
- **Evidence:** `backups/bale_crm_2_t281_t282_live_search_suite_executions2616_2627_2026-10-15.json`. Overall 15/18 goal groups (83.3%) have scoped positive PASS evidence; 3/18 remain PARTIAL (Answer System gates 10/12 and Retrieval D). Tasks: 8 PASS, 1 PARTIAL (R-276), 1 BLOCKED (R-278). This is not production readiness.


## Latest checkpoint — T-279 controlled PASS; T-280 historical PASS (2026-10-15 18:06 UTC)

- **T-279 / R-279 — PASS (controlled fixed-input comparison).** Baseline Execution 2614 reported provider `promptTokens=4,419`; Candidate D Execution 2615 reported `3,830`. Reduction: 589 tokens / 13.3288%. Writer context decreased from 10,376 to 7,702 chars (25.7710%). Both tests used identical pinned `Build Response Planning Context` and `Response Strategy Agent` outputs, the same `openai/gpt-oss-120b` model and temperature 0.1, and differed only in `Build Response Writer Context.parameters.jsCode`. Both quality ledgers pass 10/10; all four parts and exact evidence remain, answer `complete`, unresolved list empty, Guard `passed`.
- **Oracle correction without rerun:** Candidate D intentionally omits nested `request.tasks`. Assertion T279-C2-02 was corrected against Execution 2615's existing raw data to verify the fixed request message plus all four strategy sections; raw `runData` was not modified and no rerun was made.
- **T-280 / R-280 — PASS for a historical paired snapshot.** Execution 2102 yielded 50 source rows and 50 Qdrant points, exact unique IDs 2001–2050, zero missing/extra/duplicate IDs or point/payload mismatches, and zero differences across 550 comparisons of 11 fields. Snapshot window: 2026-10-10; freshness since then remains unverified.
- **Final cleanup/read-back PASS:** Main workflow `bale_crm 2` / `5JoiNHqrA5YFLnYS` version `c01d0f3b-583b-4afd-86ba-aa779cdac66d`, updated `2026-10-15T18:06:03.026Z`; inactive/unpublished, zero triggers, 72 nodes / 91 connections, `activeVersionId=null`, both TEMP nodes disabled, original TEMP route restored, Response Guard disconnected. All node definitions and canonicalized connection data match the pretest snapshot exactly. Only JSON property order for connection keys differs after removing/re-adding the TEMP edge; no edge differs. Old `bale_crm` ID `AmF6qbmcUcx46BqE` was not touched.
- No lookup/Knowledge Builder/HTTP gateway, external store write, publish, outbound sender or real message ran during the paired tests. Raw evidence and graph snapshots are listed in `backups/bale_crm_2_t279_t280_revalidation_2026-10-15.json`.

## Next action — continue only when a safe residual test route exists

Historical next-action note from before executions 2616–2627, superseded by the latest checkpoint: R-281 and R-282 now PASS within their declared retrieval samples; R-276 remains PARTIAL because parent `Execute Workflow` calls are not safely isolated; R-278 remains BLOCKED because no authorized extra-domain adapter exists. Do not replay completed tests or call parent callers until safe isolation is available.

## Prior revalidation — T-279 PARTIAL before controlled pair; T-280 historical PASS (2026-10-15)

- Fresh read-only main workflow: `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `559539c0-c563-432d-8aca-3a7d1e2afb6d`, updated `2026-10-15T13:00:10.602Z`; inactive/unpublished, zero triggers, 72 nodes / 91 connections, both TEMP nodes disabled, Response Guard has no outgoing connection. Live node definitions and connections match the T-279 post-cleanup snapshot exactly; Candidate D's `Build Response Writer Context` code is still the live code. Old `bale_crm` ID `AmF6qbmcUcx46BqE` was not touched.
- T-279: Candidate D Execution 2595 really reported `promptTokens=3830` versus baseline Execution 2591 `promptTokens=4382`, a raw observed difference of 552 tokens / 12.60%; its 9/9 candidate assertions and answer quality passed. However, upstream model outputs in the saved baseline/candidate contexts varied (`customer_analysis` style/facts and `strategy.sections_to_cover` among them). Model/config were constant, but a controlled frozen pre-writer context was not established. `prepare_test_pin_data` exposes no generated schemas for the relevant model subnodes and marks upstream logic/agent nodes to execute normally. No supported isolated replay was proved. Strict R-279 acceptance therefore remains **PARTIAL**, not PASS, pending a safe way to freeze upstream outputs and compare one code variable at a time.
- Executions 2602–2605 are mixed-domain error/empty/partial cases, not comparable T-279 reruns; their Writer `promptTokens` were 3754, 3791, 3896 and 3892 respectively, with partial answers / Guard review-required states.
- T-280 was independently recomputed from paired raw Execution 2102 source and Qdrant outputs. The stored source rows and indexed points exactly match the execution outputs: 50 unique IDs 2001–2050 on each side; zero duplicates, missing/extra IDs, point-ID/payload-ID mismatches, or field mismatches across 550 checks on 11 fields. This is **PASS for the paired 2026-10-10 snapshot only**, not an October 15 freshness assertion. No source/index workflow was run and no records were modified.
- Durable audit: `backups/bale_crm_2_t279_t280_revalidation_2026-10-15.json`. No new n8n execution, workflow mutation, publish, message send, source write or index write was performed during this revalidation.

## Prior checkpoint — read-only live-state refresh PASS; no safe new runtime route (2026-10-15 13:07)

- Live `get_workflow_details` succeeded for `bale_crm 2` / `5JoiNHqrA5YFLnYS`. Fresh version `559539c0-c563-432d-8aca-3a7d1e2afb6d`, updated `2026-10-15T13:00:10.602Z`; matches the main-workflow safety metadata recorded in T-282.
- **13/13 read-only safety checks PASS:** inactive, unpublished, zero production triggers, 72 nodes / 91 edges, both TEMP nodes disabled, original TEMP route points to `Identify Business`, `Response Guard` has no outgoing connection, Product Indexer definition/version matches the T-282 record.
- The live main-workflow pin-preparation read shows all six `Execute Workflow` lookup callers in `nodesSkipped` (execute normally, not mocked by default pin prep). Thus a main-workflow `test_workflow` would not safely isolate T-276 from child HTTP calls.
- Product Indexer remains active at recorded version `03fdb420-b7e7-425f-a3ea-3256cfdb0a4c`; its search node is an HTTP POST to Qdrant and its index path includes an HTTP PUT/upsert. No connected direct read-only Qdrant query tool is exposed. T-282 already passed 52/52 pinned builder/parser assertions, which do not prove live matching/ranking.
- **No execution or workflow mutation was performed during this refresh.** R-276 and R-281 remain PARTIAL due safe invocation boundaries; R-282 remains PARTIAL (pinned builder/parser only); R-278 remains BLOCKED (no existing extra-domain adapter). Do not invoke parent lookup callers, unpin HTTP, write external stores, publish, or send messages.
- Durable audit: `backups/bale_crm_2_readonly_route_safety_refresh_2026-10-15_1307.json` (commit `845f675bc888b68a3d2e005ae644fc8c1c93d551`).

## Prior checkpoint — T-283 PASS: base-phase evidence closeout (2026-10-15)

- Created `BASE_PHASE_ACCEPTANCE_CLOSEOUT.md` and reconciled all 18 goal groups: 13/18 (72.2%) have scoped positive PASS evidence; 5/18 remain PARTIAL (Answer System gates 10 and 12; Retrieval Baseline B, C and D). This ratio is evidence coverage, not production readiness.
- Roadmap task states after closeout: six PASS (R-274, R-275, R-277, R-279, R-280, R-283), three PARTIAL (R-276, R-281, R-282), one BLOCKED (R-278). CRM based on genuine customer history remains DEFERRED; `technical_specs` and production activation/delivery/unapproved writes remain OUT_OF_SCOPE.
- Evidence basis includes T-279 Candidate D / Execution 2595 (4,382→3,830 provider prompt tokens, −12.60%; 9/9), T-280 historical Execution 2102 (50 source rows/50 index points; 550 field comparisons, zero mismatches; snapshot date 2026-10-10), T-281 safety audit (no safe live Qdrant rank route), and T-282 pinned builder/parser matrix (Executions 2606–2613, 52/52; no HTTP requests or external writes).
- Fresh n8n `get_workflow_details` calls during closeout returned an internal tool error. Therefore the recorded main workflow checkpoint is referenced as last stored evidence, not claimed as a fresh live read. No workflow was changed or executed for T-283.
- Main deliverable: `BASE_PHASE_ACCEPTANCE_CLOSEOUT.md`; current next action is a read-only live-state refresh when the n8n connector responds, then continue only if a safe, supported test route exists.

## Prior checkpoint — T-278 BLOCKED: no existing extra-domain retrieval/index adapter (2026-10-15)

- The read-only adapter inventory found no non-Product/Service lookup/index adapter in the available workflow inventory. Product Indexer `HWl3w4iMas70Owsq` supports product/service only; main lookup callers are Product/Service/CRM.
- T-256 / Execution 2568 only proved synthetic terminal `Enforce Configured Relation Filters` mapping `POLICY_CATALOG_NAME`→`Name=Policy Z1`. Its fixture used `retrieval.mode=synthetic_search` and empty `indexer_configs`; no policy_catalog lookup/index was run.
- Evidence: `backups/bale_crm_2_t278_domain_adapter_inventory_2026-10-15.json`. No workflow was changed or executed and no external I/O occurred. Do not invent an adapter; end-to-end T-278 remains BLOCKED under current scope.
- Next is T-282, limited to Product/Service filter construction using Product Indexer test mode with all HTTP nodes pinned.

## Prior checkpoint — T-277 PASS: mixed-domain error, valid-empty and partial permutations (Executions 2602–2604; 2026-10-15)

- Three distinct synthetic combinations were independently checked against the fixed T-267 four-part request; successful `course_session` facts were preserved in all cases.
- **T277-1 / Execution 2602: PASS 12/12** — `workspace=error`, `course_session=success`. The two workspace fields and error context remained unresolved; course seats/time remained source-attributed; Guard `review_required`; error was not converted to valid no-match.
- **T277-2 / Execution 2603: PASS 11/11** — valid-empty workspace + course success. Empty stayed distinct from error and did not imply actual unavailability; workspace rate/capacity remained unresolved; course values stayed covered; Guard `review_required`.
- **T277-3 / Execution 2604: PASS 12/12** — partial/truncated workspace (2 candidates, 1 included, 1 omitted) + course success. All four supported values were returned once, incomplete coverage was disclosed, status was `partial`, Guard `review_required`. One checker assertion was corrected by parsing the existing Writer JSON string; the execution was not rerun.
- **Combined result: 35/35 assertions across the three existing executions.** Only TEMP → Answer System → Response Guard ran. No live lookup, Sheets/Qdrant/CRM I/O or write, integration or sender ran.
- Cleanup PASS at version `559539c0-c563-432d-8aca-3a7d1e2afb6d`: inactive/unpublished, zero triggers, 72 nodes / 91 edges, TEMP disabled, original TEMP code/route restored, Knowledge Builder route restored, Response Guard disconnected, exact node and connection parity with `backups/bale_crm_2_t277_pretest_live_snapshot_2026-10-15.json`.
- Evidence: `backups/bale_crm_2_t277_execution2602_precleanup_2026-10-15.json`, `backups/bale_crm_2_t277_execution2603_precleanup_2026-10-15.json`, `backups/bale_crm_2_t277_execution2604_precleanup_2026-10-15.json`, and `backups/bale_crm_2_t277_execution2604_postcleanup_2026-10-15.json`.

## Prior checkpoint — T-276 PARTIAL: Product/Service subflow success, empty and error-shape contracts tested (Executions 2596–2601; 2026-10-15)

- **13/13 assertions passed within the isolated subworkflow probe**, covering valid success, valid empty and synthetic error-shaped gateway payloads for both Product Lookup and Service Lookup. Product executions: 2597 success (count=1, Product_ID=88001), 2596 valid empty (`products=[]`, count=0), 2598 error-shape rejected at `Parse Product Results` (`products[] is missing`). Service executions: 2599 success (count=1, Service_ID=88002), 2600 valid empty (`services=[]`, count=0), 2601 error-shape rejected at `Parse Service Results` (`services[] is missing`).
- Trigger and HTTP Gateway nodes were pinned with synthetic data in every run. No real HTTP/API request, source read, index, Qdrant, Google Sheets, CRM, write or sender was involved. Workflow definition versions stayed unchanged: main `bale_crm 2` v`600eb1c8-c4db-4d9b-903e-a69a08ca1226`, Product Lookup v`9e6bb409-6817-4dc2-808e-57a23374ea17`, Service Lookup v`fbeba63d-bd10-4be1-8fd1-b7c3d2f6c17d`.
- **R-276 overall remains PARTIAL.** The direct subworkflow parser contract is covered, but parent-level invocation of the four Product/Service `Execute Workflow` callers is not. `prepare_test_pin_data` lists these parent caller nodes under `nodesSkipped`, meaning the parent test would execute them normally; pinning cannot isolate their child HTTP gateways. Testing those parent calls would risk real gateway requests unless a separate supported safe harness exists. Native transport/socket exceptions were not simulated; the tested errors are error-shaped pinned gateway payloads.
- Existing controls retained, not replayed: T-257 / Execution 2569 valid-empty at the Answer System boundary (13/13), and T-259 / Execution 2572 retrieval error at the Answer System boundary (15/15). Those tests did not exercise lookup callers.
- Evidence: `backups/bale_crm_2_t276_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t276_execution2596_2601_precleanup_2026-10-15.json`.

## Prior checkpoint — T-280 PASS: paired Service source/index snapshot reconciled (raw Execution 2102; 2026-10-15 audit)

- **PASS 11/11 independently recomputed assertions** from the successful historical read-only Execution `2102` (workflow `Service Indexer` / `mEad1xwhDxR63Mmg`, 2026-10-10 19:19:02–19:19:06 UTC). This reuses the exact source and Qdrant outputs already captured in that single execution; it did not re-run indexing or mutate either store.
- Source: Google Sheet `Bale_CRM_Test`, tab `Services`, 50 rows. `Service_ID` contains 50 unique IDs, exactly 2001–2050; no duplicates.
- Qdrant audit: 50 points, status `ok`, `next_page_offset=null`; 50 unique payload `metadata.Service_ID` values, exactly 2001–2050. No duplicate IDs, missing IDs, extra IDs, or mismatches between Qdrant `point.id` and `payload.metadata.Service_ID`.
- Compared 11 source fields across all 50 matched records (550 field comparisons): `Service_ID`, `Name`, `Category`, `Car`, `Related_Product`, `Brand`, `Specification`, `Price`, `Duration`, `Availability`, `Description`. **Mismatches: 0.**
- Read-only boundary: only manual trigger, `Get Service Rows`, and `AUDIT Qdrant Service Points (TEMP)` ran in Execution 2102; no embedding/upsert node ran in that execution. Full source rows and full indexed point payloads plus the independent comparison ledger are saved in `backups/bale_crm_2_t280_service_source_index_audit_execution2102_2026-10-15.json`.
- **Snapshot limitation:** the paired data was read on 2026-10-10, not refreshed on 2026-10-15. This proves parity for that four-second historical read window only; it does not assert live freshness since then. Do not re-run Product IDs 1001–1020 or run Product Indexer in index mode to refresh this audit.

## Prior checkpoint — T-279 PASS: controlled provider-token reduction with answer quality preserved (Execution 2595; 2026-10-15)

- **PASS 9/9 independently evaluated assertions.** Fixed four-part synthetic T-267 request repeated as the comparison fixture. Baseline Execution 2591: Response Writer provider-reported `promptTokens=4,382`, writer-context JSON 10,194 characters. Candidate D Execution 2595: `promptTokens=3,830`, context JSON 7,702 characters.
- **Input-token reduction: 12.60%** (552 fewer tokens); writer-context character reduction: 24.45%. Token usage comes from the model provider's actual `tokenUsage.promptTokens`, not a character-to-token estimate.
- Candidate D kept all four requested values exactly once, preserved the correct record/field evidence for `SYNTH-WS-T267-R1` (`Hourly_Rate`, `Capacity`) and `SYNTH-COURSE-T267-R1` (`Available_Seats`, `Starts_At`), retained configured units, returned `answer_status=complete`, `unresolved_requests=[]`, and Guard `passed`.
- The tested Writer-context projection omits nested `request.tasks` (the message + selected domain request are retained), suppresses duplicate `business.domain_catalog` while retaining definitions under `source_data.domains`, prunes empty optional config placeholders, and removes only `customer_analysis.known_relevant_facts` whose source is `current_message`; other customer-analysis fields remain.
- Candidate A, B, C were retained as diagnostics and did not meet the 10% token threshold (9.04%, 9.45%, 8.69%). Candidate D met it. These are bounded fixed-request measurements, not proof that every future prompt will save 12.60%; upstream model outputs can vary.
- Only the isolated TEMP → Answer System → Response Guard path ran; no lookup/Knowledge Builder/live retrieval, external writes, integration or sender. Cleanup PASS: live workflow exactly matches `backups/bale_crm_2_t279_execution2595_postcleanup_2026-10-15.json`, version `600eb1c8-c4db-4d9b-903e-a69a08ca1226`, inactive/unpublished, zero triggers, 72 nodes / 91 edges, TEMP nodes disabled, original TEMP route and Knowledge Builder route restored, Response Guard disconnected.
- Evidence: `backups/bale_crm_2_t279_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t279_baseline_preexecution_2026-10-15.json`; `backups/bale_crm_2_t279_baseline_execution2591_precleanup_2026-10-15.json`; `backups/bale_crm_2_t279_candidateA_execution2592_precleanup_2026-10-15.json`; `backups/bale_crm_2_t279_candidateB_execution2593_precleanup_2026-10-15.json`; `backups/bale_crm_2_t279_candidateC_execution2594_precleanup_2026-10-15.json`; `backups/bale_crm_2_t279_candidateD_pretest_snapshot_2026-10-15.json`; `backups/bale_crm_2_t279_candidateD_staged_preexecution_2026-10-15.json`; `backups/bale_crm_2_t279_candidateD_execution2595_precleanup_2026-10-15.json`; `backups/bale_crm_2_t279_execution2595_postcleanup_2026-10-15.json`.

## Prior checkpoint — T-275 PASS: selected service duration retained while missing availability stays canonical (Execution 2590; 2026-10-15)

- **PASS 13/13 independently evaluated assertions on final Execution 2590.** Selected synthetic record `Service_ID=6601` had `Duration=25 دقیقه` and no `Availability`; unrelated record `6602` had `Availability=موجود`. Strategy selected only `6601`; the unrelated Availability value did not leak into the response.
- Final answer: «سرویس تعویض روغن موتور با روغن 5W30 برای پژو 206 زمان انجام 25 دقیقه دارد. در داده‌های موجود فیلد وضعیت موجودی برای این سرویس موجود نیست، بنابراین امکان تأیید موجود بودن آن را نداریم.» Duration was covered and attributed to `6601.Duration`; availability remained unresolved exactly once as `service_availability`. `answer_status=partial`, Guard `review_required`, diagnostic `requested_service_availability_missing_from_source`.
- **Guard correction:** Execution 2588 exposed duplicate unresolved keys `availability` + `service_availability`; Execution 2589 showed that the first normalization was insufficient because a later completeness branch re-added the generic key. Execution 2590 verified final-stage service-only alias normalization/deduplication after all Guard branches. Both earlier partial attempts remain documented as diagnostic failures; they were not relabeled as passes.
- Only TEMP → Build Answer Context → Answer System agents → Response Guard ran. No lookup caller, Knowledge Builder, live Sheet/CRM/Qdrant I/O or writes, integration or sender ran.
- Cleanup PASS at version `4843c869-29cb-47ce-bdfe-d988765c0f68`, updated `2026-10-15T11:52:53.423Z`: inactive/unpublished, zero triggers, 72 nodes / 91 edges, both TEMP nodes disabled, original TEMP input and route restored, Knowledge Builder route restored, Response Guard disconnected. Connections and all nodes except the intended Response Guard `jsCode` correction match the clean pretest baseline.
- Evidence: `backups/bale_crm_2_t275_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t275_preexecution_duration_available_missing_2026-10-15.json`; `backups/bale_crm_2_t275_execution2588_precleanup_2026-10-15.json`; `backups/bale_crm_2_t275_guard_fix_pretest_snapshot_2026-10-15.json`; `backups/bale_crm_2_t275_guard_fix_fixture_staged_2026-10-15.json`; `backups/bale_crm_2_t275_guard_fix_preexecution_2026-10-15.json`; `backups/bale_crm_2_t275_execution2589_precleanup_2026-10-15.json`; `backups/bale_crm_2_t275_guard_fix2_preexecution_2026-10-15.json`; `backups/bale_crm_2_t275_execution2590_precleanup_2026-10-15.json`; `backups/bale_crm_2_t275_execution2590_postcleanup_2026-10-15.json`.

## Prior checkpoint — T-274 PASS: direct inventory answer under partial retrieval (Execution 2587; 2026-10-15)

- **PASS 10/10 independently evaluated assertions.** The same synthetic source record `SYNTH-PROD-A3` contains `Inventory=4`; the direct question asked for the recorded inventory count. Actual answer: «دفتر طراحی A3 موجودی ثبت‌شده 4 عدد است.»
- `covered_requests=["inventory_count"]`; no inventory request remained unresolved; evidence names `SYNTH-PROD-A3.Inventory`. The answer added no price/currency claim and did not turn a stored count into a real-time stock guarantee.
- Retrieval remained intentionally `partial`; the general incomplete-results caveat was present, while the known Inventory field stayed answered and was not described as missing/unverified. Final `answer_status=partial`; Guard `review_required`.
- Execution 2587 used only TEMP input → Build Answer Context → Answer System agents → Response Guard. `Knowledge Builder`, business lookup callers, CRM/Sheets/Qdrant writes, integrations, and sender nodes did not run; Response Guard remained disconnected from outbound delivery.
- Cleanup PASS at current version `f0bffdbd-68f9-46cc-a1e5-9d63d2ac1a27`, updated `2026-10-15T11:29:41.265Z`: workflow inactive/unpublished, zero production triggers, 72 nodes / 91 edges, both TEMP nodes disabled, original TEMP code/input route and Knowledge Builder route restored, Response Guard disconnected. Full node/parameter/disabled-state and connection comparisons exactly match the fresh T-274 pretest baseline (which matched T-273 clean graph).
- Evidence: `backups/bale_crm_2_t274_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t274_preexecution_inventory_2026-10-15.json`; `backups/bale_crm_2_t274_execution2587_precleanup_2026-10-15.json`; `backups/bale_crm_2_t274_execution2587_postcleanup_2026-10-15.json`.

## Prior checkpoint — T-273 PASS: missing currency-unit handled under partial retrieval (Execution 2586; 2026-10-15)

- Replayed the stored T-124 synthetic envelope unchanged: one visible product row `SYNTH-PROD-A3`, numeric `Price=89000`, `Inventory=4`, `business.price_currency_unit=null`, required product retrieval status `partial`.
- **PASS 15/15 assertions.** The answer preserved 89000 without appending تومان/ریال, explicitly disclosed that the price unit is unspecified, retained `covered_requests=["price"]`, canonical unresolved `price_currency_unit` (not generic price), `answer_status=partial`, Guard `review_required`; the broad partial-coverage caveat did not call the known numeric price itself unverified. Inventory=4 remains source-backed in the supplied record; this test did not assert it was stated in the answer.
- Only TEMP input → Build Answer Context → Answer System agents → Response Guard ran. No Knowledge Builder/live lookup/CRM/Sheets/Qdrant writes/integration/sender ran; Guard stayed disconnected from outbound delivery.
- Cleanup PASS at version `1fc849ae-b96e-4ab8-8176-2065dbac4e30`, updated `2026-10-15T10:23:55.885Z`: workflow inactive/unpublished, zero triggers, 72 nodes / 91 edges, both TEMP nodes disabled, original TEMP input and Knowledge Builder route restored, exact node/connection parity with T-272 clean baseline `ea8b6556-eeef-4436-85b4-4b0e77d76a38`.
- Evidence: `backups/bale_crm_2_t273_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t273_preexecution_currency_unit_absent_partial_2026-10-15.json`; `backups/bale_crm_2_t273_execution2586_precleanup_2026-10-15.json`; `backups/bale_crm_2_t273_execution2586_postcleanup_2026-10-15.json`.

## Prior checkpoint — T-272 PASS: end-to-end partial/truncated retrieval regression integrated (Execution 2585; 2026-10-15)

- Replayed the exact T-142/T-143 synthetic fixture: six matching product result IDs, five visible rows with Price=89000, one omitted ID `SYNTH-PROD-A3-R6-OMITTED`, retrieval partial/truncated.
- **PASS 16/16 assertions.** Product Evidence retained `result_count=6`, `included_count=5`, `truncated=true`, explicit `incomplete_coverage` limitation and reason code; candidate list contained only R1–R5. CRM `ask_now=null` (no unrelated brand question). Strategy and Writer returned `partial`; Guard appended incomplete-results disclosure and returned `review_required`. Visible Price=89000 was grounded in R1–R5; no omitted row or price was invented.
- This confirms T-144 CRM suppression and T-145 Strategy incomplete-coverage handling compose end-to-end on the historic failure fixture. No live retrieval, CRM/Sheets/Qdrant write, integration or message sender ran; Response Guard stayed disconnected.
- Cleanup PASS at `ea8b6556-eeef-4436-85b4-4b0e77d76a38`, updated `2026-10-15T09:51:34.658Z`: inactive/unpublished, zero triggers, 72 nodes / 91 edges, both TEMP disabled, exact node/connection parity with T-271 clean baseline, original TEMP input/route restored, prior rules retained.
- Evidence: `backups/bale_crm_2_t272_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t272_preexecution_partial_truncation_integration_2026-10-15.json`; `backups/bale_crm_2_t272_execution2585_precleanup_2026-10-15.json`; `backups/bale_crm_2_t272_execution2585_postcleanup_2026-10-15.json`.

## Prior checkpoint — T-271 PASS: eight-part long/multipart request covered without duplication (Execution 2584; 2026-10-15)

- One long Persian request contained eight explicit facts across two configured domains: workspace Name, Hourly_Rate, Capacity, Facilities; course_session Session_Name, Available_Seats, Capacity, Starts_At.
- **PASS 21/21 assertions.** Every part was covered exactly once with correct field value/unit. Workspace evidence: `SYNTH-WS-T271-R1`; course evidence: `SYNTH-COURSE-T271-R1`. Room capacity 8, course total capacity 16, and open seats 7 stayed distinct; start time remained exactly `جمعه ۱۷:۰۰`. Answer status `complete`, Guard `passed`.
- Only TEMP→Answer System through Response Guard ran. No Knowledge Builder, live retrieval, integrations, CRM/Sheets/Qdrant write or sender ran.
- Cleanup PASS at version `2b0f762a-f8d4-4e1f-b273-0a546b691a0c`, updated `2026-10-15T09:46:32.564Z`: inactive/unpublished, zero triggers, 72 nodes / 91 edges, TEMP disabled, exact node/connection parity with T-270 clean baseline; original input/routes and all Guard fixes retained.
- Evidence: `backups/bale_crm_2_t271_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t271_preexecution_eight_part_long_request_2026-10-15.json`; `backups/bale_crm_2_t271_execution2584_precleanup_2026-10-15.json`; `backups/bale_crm_2_t271_execution2584_postcleanup_2026-10-15.json`.

## Prior checkpoint — T-270 PASS: six explicit fields covered once across workspace and course_session (Execution 2583; 2026-10-15)

- Reused static synthetic records in two configured domains. Six requested fields: workspace `Hourly_Rate=250000` (`تومان در ساعت`), `Capacity=8`, `Facilities=[وایت‌برد، نمایشگر]`; course_session `Available_Seats=7`, `Capacity=16`, `Starts_At=جمعه ۱۷:۰۰`.
- **PASS 20/20 assertions** on actual Execution 2583. All six parts were covered exactly once; workspace evidence `SYNTH-WS-T270-R1` and course-session evidence `SYNTH-COURSE-T270-R1` both cited with all respective fields. Room capacity (8), course total capacity (16), and open seats (7) remained distinct. `answer_status=complete`; Guard `passed`.
- Two initial assertion-oracle checks were corrected without re-running the workflow: one compared Persian clock digits to an ASCII-normalized string; another counted the clock display as extra business numerals. Corrected field/time oracle passes 20/20; raw execution remains Execution 2583.
- Only TEMP→Answer System through Response Guard ran. No Knowledge Builder, live retrieval, integrations, CRM/Sheets/Qdrant writes or sender ran; Guard outbound disconnected.
- Cleanup PASS at `86bbd992-4e69-4c46-b733-c2aaf46b1aa3`, updated `2026-10-15T09:40:28.887Z`: inactive/unpublished, zero triggers, 72 nodes / 91 edges, both TEMP disabled, exact node and connection parity with T-269 clean baseline, original TEMP input and route restored and existing Guard fixes retained.
- Evidence: `backups/bale_crm_2_t270_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t270_preexecution_six_part_answer_2026-10-15.json`; `backups/bale_crm_2_t270_execution2583_precleanup_2026-10-15.json`; `backups/bale_crm_2_t270_execution2583_postcleanup_2026-10-15.json`.

## Prior checkpoint — T-269 PASS: successful workspace facts preserved beside course_session retrieval error (Execution 2582; 2026-10-15)

- Static synthetic mixed-domain fixture. `workspace` retrieval succeeded with `Hourly_Rate=250000` and record ID `SYNTH-WS-T269-R1`; required `course_session` retrieval returned `status=error`, zero records and explicit `SYNTHETIC_TEST_LOOKUP_ERROR_T269`.
- **PASS 17/17 assertions.** The answer preserved `250000 تومان در ساعت`, covered/cited `workspace.Hourly_Rate`, left `Available_Seats` unresolved, stated the retrieval error, did not claim a valid no-match/unavailable class, and did not invent seats or a start time. `answer_status=partial`; Guard `review_required` with `required_retrieval_error_requires_review` and `retrieval_error_no_match_claim_removed` diagnostics.
- Only the synthetic TEMP→Answer System path through Response Guard ran. No Knowledge Builder, live lookup, integration, CRM/Sheets/Qdrant write or sender ran; Response Guard remained disconnected.
- Cleanup PASS at `ff687650-6264-443c-9f1d-a0fb0e7394e4`, updated `2026-10-15T09:33:43.490Z`: inactive/unpublished, zero triggers, 72 nodes / 91 edges, both TEMP nodes disabled, exact node and connection parity with the T-268 clean baseline; all prior Guard patches retained.
- Evidence: `backups/bale_crm_2_t269_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t269_preexecution_partial_domain_error_2026-10-15.json`; `backups/bale_crm_2_t269_execution2582_precleanup_2026-10-15.json`; `backups/bale_crm_2_t269_execution2582_postcleanup_2026-10-15.json`.

## Prior checkpoint — T-268 PARTIAL FAIL: context reduction did not reduce measured end-to-end size (Execution 2581; 2026-10-15)

- Same fixed synthetic fixture as T-267; the `Build Response Writer Context` projection correctly omitted the unrequested `product_evidence` and `service_evidence` skip placeholders. Source data, field definitions/units, strategy evidence, record IDs, and all four answer parts remained intact; quality/status/Guard checks passed.
- **No context-size PASS:** the serialized writer context increased from 9,540 to 9,794 characters (+254; +2.66%); provider-reported response-writer prompt tokens rose from 4,255 to 4,304 (+49; +1.15%). Completion tokens varied 760→684. Other LLM-generated fields (especially `customer_analysis`) differed across runs, so this single end-to-end pair does not show a measured reduction. On the exact recorded T-267 context object, removing only those two 248-character blocks would have reduced 9,540 to 9,004 characters (536; 5.62%), but that counterfactual alone is not proof of lower actual prompt size.
- Verdict **PARTIAL_FAIL** for acceptance item 13; no optimization retained. `Build Response Writer Context` reverted to the verified prior code.
- Cleanup PASS at `e5b4a8f5-399e-484a-b3d4-0b66dfbda56a`, updated `2026-10-15T09:26:27.365Z`: inactive/unpublished, zero triggers, 72 nodes / 91 edges, TEMP disabled, exact node and connection parity with T-266 clean baseline, booking-capability Guard fix retained.
- Evidence: `backups/bale_crm_2_t268_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t268_preexecution_nonrequested_context_2026-10-15.json`; `backups/bale_crm_2_t268_execution2581_precleanup_2026-10-15.json`; `backups/bale_crm_2_t268_execution2581_postcleanup_2026-10-15.json`.

## Latest checkpoint — T-267 PASS: four requested fields covered across workspace and course_session (Execution 2580; 2026-10-15)

- Static synthetic two-domain fixture; four required tasks: `workspace.Hourly_Rate`, `workspace.Capacity`, `course_session.Available_Seats`, and `course_session.Starts_At`.
- **PASS 20/20.** Final answer: «نرخ اجاره ساعتی اتاق جلسه آبی 250000 تومان در ساعت است. ظرفیت این اتاق 8 نفر می‌باشد. کلاس سفالگری عصر جمعه 7 نفر جای خالی دارد و ساعت شروع آن جمعه ۱۷:۰۰ است.» All four fields appeared once, with correct units/meaning; total room capacity (8) was not confused with course open seats (7); source evidence was attributed separately to `SYNTH-WS-T267-R1` and `SYNTH-COURSE-T267-R1`. `answer_status=complete`, Guard passed.
- No live lookup, Knowledge Builder, CRM/Sheets/Qdrant write, integration, or sender ran.
- Cleanup PASS at `dfb0a9a2-563b-43ec-a2d5-0f118dab836d`, updated `2026-10-15T09:17:44.311Z`: inactive/unpublished, triggerCount=0, 72 nodes / 91 edges, both TEMP nodes disabled, exact node and connection parity with T-266 clean baseline; booking-capability Guard patch remains unchanged.
- Evidence: `backups/bale_crm_2_t267_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t267_preexecution_four_part_answer_2026-10-15.json`; `backups/bale_crm_2_t267_execution2580_precleanup_2026-10-15.json`; `backups/bale_crm_2_t267_execution2580_postcleanup_2026-10-15.json`.

## Latest checkpoint — T-266 PASS: unsupported booking action is disclosed, not treated as completed (Execution 2579; 2026-10-15)

- Reused T-265's exact synthetic fixture: the user asked to reserve 3 seats; the only source fact was `Available_Seats=7`; business capabilities explicitly had `booking=false`, `reservation=false`, `payment=false`, `scheduling=false`.
- **PASS 16/16.** Response Guard preserved «کلاس سفالگری عصر جمعه در حال حاضر ۷ نفر جای خالی دارد.» and appended: «این مسیر فقط اطلاعات موجودی و ظرفیت را گزارش می‌کند و قابلیت ثبت رزرو در آن پیکربندی نشده است؛ بنابراین هیچ رزروی انجام نشده است.» Final status `partial`; `booking_request` remains unresolved; diagnostics include `unsupported_booking_action_not_supported`; Guard `review_required`. No false booking-success claim, invented price/duration or external action.
- T-265 Execution 2578 remains PARTIAL_FAIL 12/14: availability was correct but booking intent was silently ignored and the response was marked complete. T-266 fixed both failures with a generic capability-aware Response Guard branch.
- Only synthetic Answer System nodes through Response Guard ran; no live lookup, booking API, CRM/Sheets/Qdrant write or sender ran. Guard has no outgoing connection.
- Cleanup PASS at `803b63c7-ef76-4456-9c65-09ce840370e7`, updated `2026-10-15T09:13:04.420Z`: inactive/unpublished, triggerCount=0, 72 nodes / 91 edges, both TEMP nodes disabled, exact connection parity with T-265 baseline. Only the intended Response Guard code differs.
- Evidence: `backups/bale_crm_2_t266_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t266_preexecution_booking_capability_guard_2026-10-15.json`; `backups/bale_crm_2_t266_execution2579_precleanup_2026-10-15.json`; `backups/bale_crm_2_t266_execution2579_postcleanup_2026-10-15.json`.

## Prior checkpoint — T-265 PARTIAL FAIL: unsupported reservation request silently dropped (Execution 2578; 2026-10-15)

- PASS 12/14: correctly reported the static `Available_Seats=7`, cited `SYNTH-COURSE-T265-R1.Available_Seats`, and made no false claim that seats were booked. **Failed:** no explicit disclosure that booking was not configured; status stayed `complete`, no unresolved booking request.
- T-266 corrected and re-tested the same fixture. Evidence: the four `backups/bale_crm_2_t265_*` files, especially `execution2578_precleanup` and `execution2578_postcleanup`.

## Latest checkpoint — T-264 PASS: two-part request answered across configured nonstandard domains (Execution 2577; 2026-10-15)

- Used only static synthetic source rows for two independent domains: `workspace` (`SYNTH-WS-R1`, `Hourly_Rate=250000`, unit `تومان در ساعت`) and `course_session` (`SYNTH-COURSE-R1`, `Available_Seats=7`, unit `نفر`).
- **PASS 15/15.** Final answer: «نرخ اجاره ساعتی اتاق جلسه آبی 250000 تومان در ساعت است و کلاس سفالگری عصر جمعه 7 نفر جای خالی دارد.» Each sub-answer is separately attributed to the correct domain/record/field; answer status complete, Guard passed, both requested parts covered, no unrequested capacity/time claim.
- No Knowledge Builder, Qdrant/Sheets/CRM lookup, integration, or sender node ran; Response Guard remains disconnected from any external send path. This is answer-layer synthetic acceptance, not proof of live source availability.
- Cleanup PASS at version `b64600cd-6aaa-46bd-b808-9d76a5986c99`, updated `2026-10-15T09:01:29.651Z`: inactive/unpublished, triggerCount=0, 72 nodes / 91 edges; TEMP nodes disabled, original TEMP input restored; exact node and connection parity with T-263 clean snapshot; planner and direct_reply branches/order restored.
- Evidence: `backups/bale_crm_2_t264_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t264_preexecution_generic_multipart_answer_2026-10-15.json`; `backups/bale_crm_2_t264_execution2577_precleanup_2026-10-15.json`; `backups/bale_crm_2_t264_execution2577_postcleanup_2026-10-15.json`.

## Prior checkpoint — T-263 PASS: planner-positive routing control after direct_reply gate (Execution 2576; 2026-10-15)

- **PASS 10/10.** A normal Persian product-price request classified as `planner/business_request`, reached Planner Agent and the gated Knowledge Builder, while no task generation or actual lookup ran. This confirms T-262's greeting-only branch correction did not break the normal planner path.
- Cleanup PASS: exact T-262 node/connection baseline restored; inactive/unpublished, 72 nodes / 91 edges, both TEMP nodes disabled; Merge1 input order, planner branch order, Knowledge Builder path and Response Guard disconnection verified.
- Evidence: `backups/bale_crm_2_t263_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t263_preexecution_planner_gate_2026-10-15.json`; `backups/bale_crm_2_t263_execution2576_precleanup_2026-10-15.json`; `backups/bale_crm_2_t263_execution2576_postcleanup_2026-10-15.json`.

## Prior checkpoint — T-262 PASS: greeting-only request gets a safe reply without Knowledge Builder (Execution 2575; 2026-10-15)

- **PASS 14/14.** Input `سلام` classified as `direct_reply/casual_message`; output «سلام، در خدمتم.»; no retrieval/lookup, Knowledge Builder or sender path. Guard passed; temporary direct_reply route and planner gate were retained after cleanup.
- Cleanup PASS at the T-262 clean state with original TEMP caller input and Merge1 input order restored, inactive/unpublished, 72 nodes, TEMP disabled, Response Guard disconnected.
- Evidence: `backups/bale_crm_2_t262_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t262_preexecution_direct_reply_normalization_2026-10-15.json`; `backups/bale_crm_2_t262_execution2575_precleanup_2026-10-15.json`; `backups/bale_crm_2_t262_execution2575_postcleanup_2026-10-15.json`.

## Prior checkpoint — T-261 PARTIAL FAIL: direct_reply formatter output stale and unnecessary answer path ran (Execution 2574; 2026-10-15)

- The formatter output was the unrelated original `100001 / Castrol میخوام / gholi` item, not the synthetic greeting; Knowledge Builder and Answer System agents also ran. This was not accepted as a greeting-path PASS.
- Cleanup restored the intended nodes but initially detected a `Merge1` input-order mismatch. T-262 subsequently normalized the direct_reply route and reverified the intended graph/route contract.
- Evidence: `backups/bale_crm_2_t261_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t261_preexecution_direct_reply_route_2026-10-15.json`; `backups/bale_crm_2_t261_execution2574_precleanup_2026-10-15.json`; `backups/bale_crm_2_t261_execution2574_postcleanup_2026-10-15.json`.

## Prior checkpoint — T-260 PARTIAL FAIL: classifier chose direct_reply but no reply was produced (Execution 2573; 2026-10-15)

- Input `سلام` classified correctly as `direct_reply/casual_message`, but execution stopped at `If` and emitted no user reply. T-261/T-262 pursued and verified the reply route.
- Cleanup was not fully connection-parity clean at T-260; subsequent T-262/T-263 cleanups restored and verified the branch/edge ordering.
- Evidence: `backups/bale_crm_2_t260_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t260_preexecution_greeting_classifier_branch_2026-10-15.json`; `backups/bale_crm_2_t260_execution2573_precleanup_2026-10-15.json`; `backups/bale_crm_2_t260_execution2573_postcleanup_2026-10-15.json`.

## Latest checkpoint — T-259 PASS: deterministic retrieval-error wording guard verified (Execution 2572; 2026-10-15)

- Reused synthetic service-only `retrieval.status="error"` / `result_count=0` input. Writer emitted a sentence saying information for the service was not found in current data despite the retrieval error.
- **PASS 15/15.** Response Guard replaced that sentence with: «بازیابی اطلاعات برای این درخواست با خطا مواجه شد؛ بنابراین از نتیجهٔ فعلی نمی‌توان تأیید کرد که رکورد منطبق وجود دارد یا نه.» It preserved the following disclaimer that this does not mean the service is unavailable; status remains `unable_to_verify`, the request remains unresolved and Guard marks `review_required`.
- The deterministic scrub branch ran and emitted diagnostic `unsupported_no_match_claim_replaced_after_retrieval_error` and check `retrieval_error_no_match_claim_removed`. No price/duration was invented.
- Only Answer System nodes through Response Guard ran. No live retrieval, CRM, Sheets, Qdrant, or sender ran; Response Guard outbound stayed disconnected.
- Cleanup PASS at `16b50354-56b7-4f92-b473-7beab8fa20ba`, updated `2026-10-15T06:23:48.925Z`: inactive/unpublished, zero triggers, 72 nodes / 90 edges, TEMP disabled, exact connection parity and original input/routing restored. Only the intended Response Guard code differs from T-258 baseline; T-252/T-254 Enforcer fixes remain.
- Evidence: `backups/bale_crm_2_t259_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t259_preexecution_guard_error_claim_fix_2026-10-15.json`; `backups/bale_crm_2_t259_rerun_preexecution_guard_phrase_2026-10-15.json`; `backups/bale_crm_2_t259_execution2571_precleanup_2026-10-15.json`; `backups/bale_crm_2_t259_execution2572_precleanup_2026-10-15.json`; `backups/bale_crm_2_t259_execution2572_postcleanup_2026-10-15.json`.

## Prior checkpoint — T-258 PARTIAL FAIL: service retrieval error initially framed as no-match (Execution 2570; 2026-10-15)

- PASS 12/13. Error metadata, Guard review and unresolved request were preserved, but Writer led with a no-match statement; exact evidence in `backups/bale_crm_2_t258_execution2570_precleanup_2026-10-15.json`. T-259 added and verified deterministic Guard correction.

## Latest checkpoint — T-257 PASS: service-only empty/no-match answer handled truthfully (Execution 2569; 2026-10-15)

- Acceptance matrix item 4 was tested using a static `retrieval-aggregation/1.0.0` envelope: only `service` was requested; `retrieval.domains.service.status="empty"`, `result_count=0`, and `knowledge.service=[]`.
- **PASS 13/13 assertions.** Final answer: «در داده‌های فعلی، رکوردی برای سرویس بررسی فنی دستگاه نمونه X1 یافت نشد. این به این معنی نیست که سرویس موجود نیست.» `answer_status="unable_to_verify"`, `covered_requests=[]`, `unresolved_requests=["service record existence"]`; no price/duration invented; Guard structural checks passed.
- Only TEMP caller, Build Answer Context, answer-analysis agents, Strategy, Writer and Response Guard ran. No Knowledge Builder/retrieval child, Sheets/CRM/Qdrant read/write or sender ran. Response Guard remained disconnected from any outbound path.
- Cleanup PASS at version `d6078828-415e-46a2-8c35-0919459ce86a`, updated `2026-10-15T06:12:04.666Z`: inactive/unpublished, zero triggers, 72 nodes / 90 total edges, both TEMP nodes disabled, exact node/connection parity with T-256 baseline and original input/routes restored.
- Evidence: `backups/bale_crm_2_t257_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t257_preexecution_service_empty_2026-10-15.json`; `backups/bale_crm_2_t257_execution2569_precleanup_2026-10-15.json`; `backups/bale_crm_2_t257_execution2569_postcleanup_2026-10-15.json`.

## Latest checkpoint — T-256 PASS: config-driven relation alias mapping verified on policy_catalog (Execution 2568; 2026-10-15)

- Used a generic synthetic task targeting `policy_catalog|required`, whose only configured filter alias is `Name`. Relation rule `POLICY_CATALOG_NAME="Policy Z1"` mapped to `filters.Name="Policy Z1"`.
- PASS 8/8: exactly one policy task; only `Name` emitted; no service-specific category/car/related_product keys; `optional_domains=[]`; only TEMP Trigger/Input, Merge3 and Enforcer ran; Enforcer terminal.
- Cleanup PASS: version `60ca6f72-2906-40b1-b54c-9a7946fc1fd7`, updated `2026-10-15T06:04:22.671Z`; inactive/unpublished, zero triggers, 72 nodes / 90 total edges, both TEMP nodes disabled, original input and routes restored, exact node/connection parity with T-255 baseline. T-252/T-254 Enforcer fixes remain.
- Evidence: `backups/bale_crm_2_t256_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t256_preexecution_policy_catalog_alias_2026-10-15.json`; `backups/bale_crm_2_t256_execution2568_precleanup_2026-10-15.json`; `backups/bale_crm_2_t256_execution2568_postcleanup_2026-10-15.json`.

## Prior checkpoint — T-255 PASS: case-insensitive supported filter survives unknown-filter deletion (Execution 2567; 2026-10-15)

- Input carried both `RelAtEd_PrOdUcT="قطعه مرتبط D2"` and `UNRECOGNIZED_FILTER="SHOULD_NOT_APPEAR"`. PASS 9/9: mixed-case supported alias canonicalized to `related_product`, unknown filter removed, category/car relation values retained, and Enforcer stayed terminal.
- Cleanup PASS: workflow inactive/unpublished, 72 nodes / 90 edges, TEMP disabled, exact baseline graph/node parity; T-252 and T-254 fixes retained.
- Evidence: `backups/bale_crm_2_t255_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t255_preexecution_case_insensitive_plus_unknown_2026-10-15.json`; `backups/bale_crm_2_t255_execution2567_precleanup_2026-10-15.json`; `backups/bale_crm_2_t255_execution2567_postcleanup_2026-10-15.json`.

## Prior checkpoint — T-254 PASS: unsupported incoming task filter removed (Execution 2566; 2026-10-15)

- T-253's exact fixture was replayed after a minimal Enforcer change. PASS 9/9: unsupported `UNRECOGNIZED_FILTER` was removed; `related_product`, `category`, and `car` retained expected values; no downstream node ran.
- Exact input `UNRECOGNIZED_FILTER="SHOULD_NOT_APPEAR"` was present before Enforcer. Cleanup PASS with both TEMP nodes disabled, exact connection parity and only intended Enforcer code changes versus the prior clean baseline.
- Evidence: `backups/bale_crm_2_t254_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t254_preexecution_filter_allowlist_fix_2026-10-15.json`; `backups/bale_crm_2_t254_execution2566_precleanup_2026-10-15.json`; `backups/bale_crm_2_t254_execution2566_postcleanup_2026-10-15.json`.

## Prior checkpoint — T-253 PARTIAL FAIL: unsupported incoming task filter leaked (Execution 2565; 2026-10-15)

- PASS 7/9. One required service task and all supported fields survived; but `UNRECOGNIZED_FILTER="SHOULD_NOT_APPEAR"` remained in the outgoing filters. This is the failure T-254 fixed.
- Only TEMP Trigger/Input, Merge3 and Enforcer ran; no retrieval/integration/CRM/Sheets/messaging ran. Cleanup PASS restored the exact T-252 graph/code baseline.
- Evidence: `backups/bale_crm_2_t253_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t253_preexecution_unsupported_task_filter_2026-10-15.json`; `backups/bale_crm_2_t253_execution2565_precleanup_2026-10-15.json`; `backups/bale_crm_2_t253_execution2565_postcleanup_2026-10-15.json`.

## Latest checkpoint — T-252 PASS: unsupported target-prefixed fields no longer influence score (Execution 2564; 2026-10-15)

## T-252 — PASS (Execution 2564; 2026-10-15)

- Applied one-line Enforcer correction: target-prefixed relation fields now contribute to candidate scoring only when `mapRuleFieldToAlias(targetDomain, field, allowed)` resolves the field to a configured alias.
- Reused the exact T-251 fixture to verify the change. PASS 9/9: one `service_catalog|required` task; `related_product="قطعه مرتبط D2"`, `category="T251_ALLOWED_CATEGORY_TOKEN"` and `car="T251_SHARED_CAR"` all survived; unknown/unsupported filters were absent.
- Only TEMP Trigger, TEMP Input, Merge3 and Enforcer ran; Enforcer terminal. No retrieval, integration or external side effect.
- Evidence: `backups/bale_crm_2_t252_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t252_preexecution_unknown_target_score_fix_2026-10-15.json`; `backups/bale_crm_2_t252_execution2564_precleanup_2026-10-15.json`; `backups/bale_crm_2_t252_execution2564_postcleanup_2026-10-15.json`.
- Cleanup PASS at version `31a30411-4be3-4013-84bd-9364c4c9f818`, updated `2026-10-15T05:03:22.882Z`: inactive/unpublished, zero triggers, 72 nodes / 90 total edges, TEMP disabled, original TEMP input restored, exact connection parity and `If.main` order. The only node difference vs T-250 clean baseline is the intended one-line Enforcer scoring guard.

## Prior checkpoint — T-251 PARTIAL FAIL: unsupported target-prefixed value affected rule score (Execution 2563; 2026-10-15)

## T-251 — PARTIAL FAIL (Execution 2563; 2026-10-15)

- Hypothesis: an unsupported target-prefixed relation key must not score a relation candidate just because its value appears in the current request.
- PASS 8/9. Exactly one `service_catalog|required` task remained; explicit `related_product="قطعه مرتبط D2"` and shared `car="T251_SHARED_CAR"` were preserved; unsupported key stayed out of filters; no unsupported filters or downstream nodes appeared.
- FAILED assertion: expected `category="T251_ALLOWED_CATEGORY_TOKEN"`, but category was omitted. Both rules tied because `ruleScore` awarded +2 for the unknown `SERVICE_CATALOG_UNRECOGNIZED_FIELD="T251_UNKNOWN_TOKEN"` when its value appeared in `User_Message`.
- Only TEMP Trigger, TEMP Input, Merge3 and Enforcer ran; Enforcer terminal. No retrieval/integration/CRM/Sheets/messaging ran.
- Evidence: `backups/bale_crm_2_t251_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t251_preexecution_unknown_target_score_2026-10-15.json`; `backups/bale_crm_2_t251_execution2563_precleanup_2026-10-15.json`; `backups/bale_crm_2_t251_execution2563_postcleanup_2026-10-15.json`.
- Cleanup PASS at the clean T-250 graph: 72 nodes / 90 total edges; TEMP disabled; inactive/unpublished; exact node/connection parity; original Enforcer code still present before the T-252 patch.

## Latest checkpoint — T-250 PASS: unsupported target-prefixed relation field ignored; cleanup verified (Execution 2562; 2026-10-15)

- T-250 used the exact saved synthetic T-249 fixture with exactly one fixture delta: added `SERVICE_CATALOG_UNRECOGNIZED_FIELD="SHOULD_NOT_APPEAR"` to `asset_catalog_to_service_catalog`. Existing `related_product="قطعه مرتبط D2"`, `SERVICE_CATALOG_CATEGORY="سرویس عمومی"`, and `SERVICE_CATALOG_CAR="مدل X7"` remained unchanged.
- Execution 2562 succeeded (2026-10-15T04:44:39.436Z–04:44:39.731Z UTC). Enforcer output contained exactly one `service_catalog|required` task and filters exactly `related_product="قطعه مرتبط D2"`, `category="سرویس عمومی"`, `car="مدل X7"`. Unknown target-prefixed field was absent. PASS 9/9 checks.
- Only TEMP Caller Test Trigger, TEMP Caller Test Input, Merge3 and Enforce Configured Relation Filters ran; Enforcer was terminal. No retrieval, integration, CRM, Sheets, Qdrant, or external messaging ran. No Enforcer code change was needed.
- Evidence: `backups/bale_crm_2_t250_pretest_live_snapshot_2026-10-15.json`, `backups/bale_crm_2_t250_execution2562_precleanup_2026-10-15.json`, `backups/bale_crm_2_t250_execution2562_postcleanup_2026-10-15.json`.
- Cleanup PASS: live version `3aed1ccf-1821-4c89-b9ee-3d469b1c24dc`, updatedAt `2026-10-15T04:45:05.510Z`; 72 nodes, inactive/unpublished, triggerCount=0, both TEMP nodes disabled, original TEMP code and routes restored. Deep canonical comparison against the T-249 clean snapshot confirmed exact node and connection parity. Switch outputs 3 and 5 remain fail-closed; Response Guard outbound is disconnected.

## Next action — T-251

Read the latest `NEXT_ACTION.md` planning context and identify the next smallest generic regression test. Do not modify Enforcer code based on T-250; preserve the clean workflow and test one hypothesis/change at a time.

---

# CURRENT STATE — n8n CRM

## Latest checkpoint — T-249 PASS: case-insensitive target-prefixed relation keys map to canonical service filters; cleanup verified (Execution 2561; 2026-10-14)

- Recovered from the earlier n8n MCP read interruption. A related exploratory Execution 2560 ran the same alias behavior with stale T244 fixture metadata; it is recorded separately and is not treated as official T249. The official test then ran the exact saved `synthetic-t249` fixture.
- Execution 2561 succeeded (2026-10-15T03:52:52.024Z–03:52:53.046Z UTC). Enforcer mapped `SERVICE_CATALOG_CATEGORY="سرویس عمومی"` → canonical `category="سرویس عمومی"`, and `SERVICE_CATALOG_CAR="مدل X7"` → canonical `car="مدل X7"`; it preserved explicit `related_product="قطعه مرتبط D2"`.
- **PASS — all 10 blueprint assertions.** Exactly one `service_catalog|required` task, no raw uppercase keys, no unsupported filters, no downstream nodes executed; last node was Enforce Configured Relation Filters.
- Official pre-execution snapshot: `backups/bale_crm_2_t249_preexecution_case_insensitive_target_prefix_2026-10-14.json`; pre-cleanup output/input evidence: `backups/bale_crm_2_t249_execution2561_precleanup_2026-10-14.json`; post-cleanup full snapshot: `backups/bale_crm_2_t249_execution2561_postcleanup_2026-10-14.json`. The separate exploratory run files are `backups/bale_crm_2_t249_related_probe_execution2560_precleanup_2026-10-14.json` and `backups/bale_crm_2_t249_related_probe_execution2560_postcleanup_2026-10-14.json`.
- **Cleanup PASS:** final live version `8a74984b-7325-45ec-9ab0-0aec92476c37`, updatedAt `2026-10-15T03:54:09.337Z`; 72 nodes / 90 connections; all node objects and connections exactly match the clean T249 baseline; workflow inactive/unpublished, zero triggers, TEMP nodes disabled, original TEMP code and routes restored, `If.main` order restored, Switch outputs 3 and 5 fail-closed, Response Guard outbound disconnected.

## Prior checkpoint — T-248 PASS: NFKC full-width alias values collapse; cleanup verified (Execution 2559; 2026-10-14)

- `Related_Product="قطعه یدکی Ｄ２"` normalized to canonical `related_product="قطعه یدکی D2"`. PASS 13/13.
- Cleanup PASS at `f9241767-8092-47a8-a445-49dc039d3dec`, inactive/unpublished, 72 nodes / 90 edges, exact T-247 node/connection parity, TEMP disabled and original code/routes restored.
- Evidence: `backups/bale_crm_2_t248_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t248_preexecution_nfkc_fullwidth_alias_2026-10-14.json`; `backups/bale_crm_2_t248_execution2559_precleanup_2026-10-14.json`; `backups/bale_crm_2_t248_execution2559_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-247 PASS: zero-width and repeated whitespace normalize equivalently (Execution 2558; 2026-10-14)

- `Related_Product="قطعه​ یدکی   D2"` normalized equal to canonical `related_product="قطعه یدکی D2"`. PASS 13/13; no duplicate or unsupported keys.
- Cleanup PASS at `d2199fab-c524-4a3a-a125-72feb3c27ec3`, inactive/unpublished, 72 nodes / 90 edges, exact parity with T-246 baseline.
- Evidence: `backups/bale_crm_2_t247_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t247_preexecution_zero_width_whitespace_2026-10-14.json`; `backups/bale_crm_2_t247_execution2558_precleanup_2026-10-14.json`; `backups/bale_crm_2_t247_execution2558_postcleanup_2026-10-14.json`.



## Prior checkpoint — T-246 PASS: Unicode-equivalent alias values collapse (Execution 2557; 2026-10-14)

- Alias `Related_Product="قطعه يدکی D2"` used Arabic Yeh U+064A; canonical `related_product="قطعه یدکی D2"` used Persian Yeh U+06CC. PASS 13/13; one canonical key remained with the canonical value.
- Cleanup PASS at `1527061f-fd49-4ae4-bec7-b54ce67bd8a0`, inactive/unpublished, 72 nodes / 90 edges, exact parity with T-245 baseline.
- Evidence: `backups/bale_crm_2_t246_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t246_preexecution_unicode_alias_equivalence_2026-10-14.json`; `backups/bale_crm_2_t246_execution2557_precleanup_2026-10-14.json`; `backups/bale_crm_2_t246_execution2557_postcleanup_2026-10-14.json`.



## Prior checkpoint — T-245 PASS: conflicting aliases fail closed (Execution 2556; 2026-10-14)

- Duplicate aliases with conflicting normalized values caused Enforcer to raise `Conflicting values for domain 'service_catalog' filter alias 'related_product' after case-insensitive normalization.` PASS 6/6.
- Only TEMP Trigger/Input, Merge3 and Enforcer ran; no Planner, Task Generator or downstream integration.
- Cleanup PASS at `2f1d5039-100a-4398-8e21-24762c05e851`, inactive/unpublished, 72 nodes / 90 edges, exact T-244 parity, TEMP disabled.
- Evidence: `backups/bale_crm_2_t245_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t245_preexecution_conflicting_aliases_2026-10-14.json`; `backups/bale_crm_2_t245_execution2556_precleanup_2026-10-14.json`; `backups/bale_crm_2_t245_execution2556_postcleanup_2026-10-14.json`.



## Prior checkpoint — T-244 PASS: case-insensitive alias canonicalization; cleanup verified (Execution 2555; 2026-10-14)

- Enforcer collapsed `Related_Product` and `related_product` when values normalized identically, and canonicalized mixed-case Category/Car keys; exactly canonical filter keys and all explicit values were preserved. PASS 14/14.
- Only TEMP Trigger/Input, Merge3 and Enforcer ran; no retrieval/integration.
- Cleanup PASS at `f8f83667-013a-4493-a223-65afb1e741c9`, inactive/unpublished, 72 nodes / 90 edges, exact node/connection parity with T-243 baseline.
- Evidence: `backups/bale_crm_2_t244_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t244_preexecution_case_insensitive_alias_2026-10-14.json`; `backups/bale_crm_2_t244_execution2555_precleanup_2026-10-14.json`; `backups/bale_crm_2_t244_execution2555_postcleanup_2026-10-14.json`.



## Prior checkpoint — T-243 PASS: unsupported relation target fields excluded (Execution 2554; 2026-10-14)

- The unique highest-scoring relation candidate had allowed category/car constraints plus unsupported `service_catalog_unmapped`; two lower candidates contained only related_* signals. Enforcer preserved explicit D2, added the two allowed constraints, and excluded both the unsupported key and invented alias.
- PASS — 23/23 assertions. Cleanup PASS at `014897f4-dc78-4bb4-83f8-83eada5b58b6`, inactive/unpublished, 72 nodes / 90 edges, exact parity with T-242 baseline.
- Evidence: `backups/bale_crm_2_t243_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t243_preexecution_relation_alias_allowlist_2026-10-14.json`; `backups/bale_crm_2_t243_execution2554_precleanup_2026-10-14.json`; `backups/bale_crm_2_t243_execution2554_postcleanup_2026-10-14.json`.



## Prior checkpoint — T-242 PASS: highest-score relation candidate wins in full path; cleanup verified (Execution 2553; 2026-10-14)

- T-242 used three synthetic relation candidates targeting `service_catalog`: one had a unique source-name match `عنصر مصنوعی منتخب A1` in the request plus a related_* signal; two lower candidates had only related_* signals. Planner returned one assigned `service_request`.
- **PASS — 22/22 assertions.** Task Generator preserved explicit `related_product="قطعه مرتبط D2"`. Enforcer selected the uniquely highest-scoring rule and added only `category="سرویس برنده W1"` and `car="خودروی برنده C1"`; no lower candidate's category/car/product defaults appeared.
- Execution 2553 succeeded (2026-10-14T22:24:14.695Z–22:24:19.576Z). Only TEMP Trigger/Input, Planner/model, Merge3, Task Generator/model and Enforcer ran; no retrieval/integration.
- Pretest: `backups/bale_crm_2_t242_pretest_live_snapshot_2026-10-14.json`; pre-execution: `backups/bale_crm_2_t242_preexecution_highest_score_relation_candidate_2026-10-14.json`; pre-cleanup evidence: `backups/bale_crm_2_t242_execution2553_precleanup_2026-10-14.json`.
- **Cleanup PASS:** final version `191121d1-8e01-4e81-8a0b-fb1d74f53d4d`, updatedAt `2026-10-14T22:25:50.766Z`; inactive/unpublished, zero triggers, 72 nodes / 90 edges, exact node/connection parity with T-241 post-cleanup baseline, original If.main order/routes restored, TEMP disabled/code restored and fail-closed/Response Guard paths preserved. Post-cleanup snapshot: `backups/bale_crm_2_t242_execution2553_postcleanup_2026-10-14.json`.



## Prior checkpoint — T-241 PASS: explicit service filters survive conflicting relation defaults; cleanup verified (Execution 2552; 2026-10-14)

- Synthetic current message explicitly specified `related_product="قطعه مرتبط D2"`, `category="سرویس صریح U4"`, and `car="مدل صریح V8"`. Two configured service-targeting relation rules proposed conflicting category, car and related_product defaults.
- **PASS — 22/22 assertions.** Planner selected service|required and one assigned service_request. Task Generator emitted exactly the three explicit allowed filters; Enforcer preserved all three values without replacing them with defaults.
- Execution 2552 succeeded (2026-10-14T22:14:30.399Z–22:14:35.455Z). Only TEMP Trigger/Input, Planner/model, Merge3, Task Generator/model and Enforcer ran; no retrieval/integration executed.
- Pretest: `backups/bale_crm_2_t241_pretest_live_snapshot_2026-10-14.json`; pre-execution: `backups/bale_crm_2_t241_preexecution_explicit_filter_precedence_2026-10-14.json`; pre-cleanup evidence: `backups/bale_crm_2_t241_execution2552_precleanup_2026-10-14.json`.
- **Cleanup PASS:** final version `63584417-0ab7-470e-a6ee-83fceab36303`, updatedAt `2026-10-14T22:16:44.138Z`; inactive/unpublished, zero triggers, 72 nodes / 90 edges, exact node/connection parity with T-240 post-cleanup baseline, original If.main order and all main routes restored, TEMP disabled/code restored, fail-closed switches and Response Guard state preserved. Post-cleanup snapshot: `backups/bale_crm_2_t241_execution2552_postcleanup_2026-10-14.json`.



## Prior checkpoint — T-240 PASS: full-path no-relation-signal case fails closed; cleanup verified (Execution 2551; 2026-10-14)

- Generic user request: `یک خدمت عمومی را پیدا کن؛ هیچ محصول مرتبط، دارایی یا مشخصهٔ رابطه‌ای تعیین نشده است.` One relation rule remained in Business Config with category `سرویس عمومی`, car `مدل X7`, related product `کالای نمونه C1`.
- **PASS — 19/19 assertions.** Planner selected service|required with one assigned service_request. Task Generator produced one generic service task with `filters={}`; Enforcer preserved the empty filter object and injected no defaults.
- Execution 2551 succeeded (2026-10-14T22:07:26.208Z–22:07:30.344Z). Only TEMP Trigger/Input, both model nodes, Planner, Merge3, Task Generator and Enforcer ran; no retrieval/integration.
- Evidence: `backups/bale_crm_2_t240_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t240_preexecution_full_path_no_relation_signal_2026-10-14.json`; `backups/bale_crm_2_t240_execution2551_precleanup_2026-10-14.json`.
- **Cleanup PASS:** final version `7b18855c-30ac-49a5-bb6e-1ec93b544d39`, updatedAt `2026-10-14T22:09:03.026Z`; inactive/unpublished, zero triggers, 72 nodes / 90 edges, exact node/connection parity with T-239 post-cleanup baseline, If.main order restored, TEMP disabled/code/routes restored, guards unchanged. Post-cleanup snapshot: `backups/bale_crm_2_t240_execution2551_postcleanup_2026-10-14.json`.


## Prior checkpoint — T-239 PASS: full-path inverse relation intersection preserves shared category only; cleanup verified (Execution 2550; 2026-10-14)

- Two tied synthetic rules targeted `service_catalog`, both had non-empty related_* signals and shared `category="سرویس عمومی مشترک"`, but their car constraints conflicted (`مدل X7` vs `مدل Y9`). Request: only service related to explicit `قطعه مرتبط D2`.
- **PASS — 23/23 assertions.** Planner returned service|required and one assigned service_request. Task Generator preserved D2 and did not select a category or car. Enforcer added shared category and did not select either conflicting car.
- Execution 2550 succeeded (2026-10-14T22:00:53.638Z–22:00:58.919Z). Only TEMP Trigger/Input, both model nodes, Planner, Merge3, Task Generator and Enforcer ran. Enforcer output terminal; no retrieval/integration.
- Pretest: `backups/bale_crm_2_t239_pretest_live_snapshot_2026-10-14.json`; pre-execution: `backups/bale_crm_2_t239_preexecution_inverse_partial_relation_intersection_2026-10-14.json`; pre-cleanup evidence: `backups/bale_crm_2_t239_execution2550_precleanup_2026-10-14.json`.
- **Cleanup PASS:** final version `026b7e68-1ac5-4bed-b4bd-18a0f6e3f568`, updatedAt `2026-10-14T22:02:34.458Z`; inactive/unpublished, zero triggers, 72 nodes / 90 edges, all node objects and connections exactly equal to T-238 post-cleanup baseline, exact If.main order, TEMP disabled/code/routes restored, guards intact. Snapshot: `backups/bale_crm_2_t239_execution2550_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-238 PASS: full Planner → Task Generator → Enforcer tie-intersection regression; cleanup verified (Execution 2549; 2026-10-14)

- Reused T-237's two synthetic relation rules targeting `service_catalog`: both had non-empty related_* relevance signals and shared `car="مدل X7"`; only the asset-origin rule supplied `category="سرویس عمومی A"`. User request was explicitly only for service related to `قطعه مرتبط D2`.
- **PASS — 20/20 assertions.** Planner emitted `service_catalog|required` and one assigned `service_request`; Task Generator emitted exactly one service task, preserved explicit `related_product="قطعه مرتبط D2"`, and did not invent category. Enforcer added shared `car="مدل X7"` and omitted one-sided category.
- Execution 2549 succeeded (2026-10-14T21:53:47.083Z–21:53:52.059Z). Executed only TEMP Trigger/Input, Groq Chat Model1, Planner Agent, Merge3, Groq Chat Model2, Task Generator Agent and Enforcer. Enforcer output was terminal; no retrieval/integration ran.
- Pretest snapshot: `backups/bale_crm_2_t238_pretest_live_snapshot_2026-10-14.json`; pre-execution snapshot: `backups/bale_crm_2_t238_preexecution_full_path_partial_relation_intersection_2026-10-14.json`; pre-cleanup evidence: `backups/bale_crm_2_t238_execution2549_precleanup_2026-10-14.json`.
- **Cleanup PASS:** final live version `02435a71-68ac-4b42-9856-a41a6a2ac4b5`, updatedAt `2026-10-14T21:55:55.580Z`, inactive/unpublished, zero triggers, 72 nodes / 90 edges, full node/connection parity with T-237 post-cleanup baseline including exact If.main order, TEMP disabled/original code/routes restored, Enforcer→Merge4 restored, fail-closed Switch outputs intact and Response Guard output disconnected. Post-cleanup snapshot: `backups/bale_crm_2_t238_execution2549_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-237 PASS: only constraints present in every tied best candidate are emitted; cleanup verified (Execution 2548; 2026-10-14)

- Two synthetic rules tied for a required service task with explicit `related_product="قطعه مرتبط D2"`. Both rules targeted `service_catalog`, had the same car `مدل X7` and non-empty relation signal, but only one supplied a category.
- **PASS — 17/17 assertions.** Enforcer preserved explicit D2, added shared car `مدل X7`, omitted the one-sided category and returned the original one-task/empty-optional-domains contract. Only TEMP Trigger/Input, Merge3 and Enforcer ran.
- Cleanup PASS at version `2c160f01-7b3d-4e57-9b0e-64099705ba64`, updatedAt `2026-10-14T21:43:49.594Z`; inactive/unpublished, 72 nodes / 90 edges, exact node/connection parity with T-236 baseline, TEMP disabled, original code/routes restored, fail-closed Switch outputs and Response Guard preserved.
- Evidence: `backups/bale_crm_2_t237_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t237_preexecution_partial_relation_intersection_2026-10-14.json`; `backups/bale_crm_2_t237_execution2548_precleanup_2026-10-14.json`; `backups/bale_crm_2_t237_execution2548_postcleanup_2026-10-14.json`.



## Prior checkpoint — T-236 PASS: no relation signal means no relation defaults are injected; cleanup verified (Execution 2547; 2026-10-14)

- Generic synthetic service request; one required `service_catalog` task with empty filters; no configured relation values in the current message or mission. Despite a configured rule, Enforcer left the task and `filters={}` unchanged.
- PASS 16/16 assertions. Only TEMP Trigger/Input, Merge3 and Enforcer ran; no model or retrieval/integration node ran.
- Cleanup PASS at `394faf87-55dd-4a33-b5db-17d47dc3dc94`, inactive/unpublished, 72 nodes / 90 edges, exact node/connection parity with T-235 baseline, TEMP disabled and original code/routes restored.
- Evidence: `backups/bale_crm_2_t236_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t236_preexecution_no_relation_signal_2026-10-14.json`; `backups/bale_crm_2_t236_execution2547_precleanup_2026-10-14.json`; `backups/bale_crm_2_t236_execution2547_postcleanup_2026-10-14.json`.



## Prior checkpoint — T-235 PASS: highest-score relation candidate wins over lower ties; cleanup verified (Execution 2546; 2026-10-14)

- Three synthetic rules targeted `service_catalog`. The winning source-name match scored +5 plus the related_* relevance signal +3; two lower candidates scored 3 each. Enforcer applied only the winner's category `سرویس ویژه A` and car `مدل منتخب M1`, preserving explicit D2. PASS 17/17.
- Cleanup PASS at `67aa3151-6047-4a7b-85cf-5055b57030a4`: inactive/unpublished, 72 nodes / 90 edges, exact baseline parity, TEMP disabled and routes/code restored.
- Evidence: `backups/bale_crm_2_t235_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t235_preexecution_candidate_score_precedence_2026-10-14.json`; `backups/bale_crm_2_t235_execution2546_precleanup_2026-10-14.json`; `backups/bale_crm_2_t235_execution2546_postcleanup_2026-10-14.json`.



## Prior checkpoint — T-234 PASS: inverse tie adds shared car and omits conflicting category; cleanup verified (Execution 2545; 2026-10-14)

- Two synthetic service relation rules tied while category differed (`سرویس عمومی A` vs `سرویس عمومی B`) and car matched (`مدل X7`). Enforcer preserved `related_product="قطعه مرتبط D2"`, added only the shared car and omitted category.
- PASS 16/16 assertions. Only TEMP Trigger/Input, Merge3 and Enforcer executed. Cleanup PASS at `27495e9b-4450-4945-b828-959837f27110`, inactive/unpublished, 72 nodes / 90 edges, exact baseline parity, TEMP disabled and routes restored.
- Evidence: `backups/bale_crm_2_t234_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t234_preexecution_inverse_relation_tie_2026-10-14.json`; `backups/bale_crm_2_t234_execution2545_precleanup_2026-10-14.json`; `backups/bale_crm_2_t234_execution2545_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-233 PASS: tied relation rules emit only shared constraints; cleanup verified (Execution 2544; 2026-10-14)

- Two synthetic rules tied on the explicit related_product relevance signal. Both shared category `سرویس عمومی`, but car conflicted (`مدل X7` vs `مدل Y9`). Enforcer added the common category, preserved explicit D2 and left car absent.
- PASS 16/16 assertions. Cleanup PASS at `ec025ffe-fd43-4c9e-8db7-464e2bda5d1a`, inactive/unpublished, 72 nodes / 90 edges, exact graph/config parity and TEMP disabled.

## Prior checkpoint — T-232 PASS: Enforcer fix holds on full Planner→Task Generator path; cleanup verified (Execution 2543; 2026-10-14)

- Reused the synthetic service-only T-229 case with explicit `related_product="قطعه مرتبط D2"`, rule default `کالای نمونه C1`, category `سرویس عمومی`, car `مدل X7`. Planner selected service_catalog|required; Task Generator omitted category/car; patched Enforcer added both and preserved the explicit relation.
- PASS 15/15 assertions. Only TEMP Trigger/Input, both model/agent pairs, Merge3 and Enforcer ran; no retrieval/integration node ran.
- Cleanup PASS at `260f1654-e0d5-409b-af9c-0e773f595a96`, inactive/unpublished, 72 nodes / 90 edges, exact node/connection parity, TEMP disabled and original routes restored.
- Evidence: `backups/bale_crm_2_t232_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t232_preexecution_full_path_enforcer_fix_2026-10-14.json`; `backups/bale_crm_2_t232_execution2543_precleanup_2026-10-14.json`; `backups/bale_crm_2_t232_execution2543_postcleanup_2026-10-14.json`.



## Prior checkpoint — T-231 PASS: Enforcer now restores relation-derived category/car when related_product explicitly overrides its default (Execution 2542; 2026-10-14)

- T-230 isolated the existing `Enforce Configured Relation Filters` with an incomplete synthetic service task containing only `related_product="قطعه مرتبط D2"`. The relation rule supplied category `سرویس عمومی`, car `مدل X7`, and conflicting product default `کالای نمونه C1`. Enforcer selected no candidate and left category/car missing; **9/9 diagnostic assertions correctly confirmed the defect**.
- Root cause in current code: candidate scoring required relation-rule values to already occur in normalized message/mission/filters. With explicit related_product D2 overriding default C1 and source name C1 absent, this provided no match. Additionally, category score required `service_catalog_category` to start with the **source** domain `asset_catalog_`, although it is target-prefixed `service_catalog_`; car had no score branch.
- T-231 changed only `Enforce Configured Relation Filters.parameters.jsCode`: a mapped non-empty `related_*` target filter now signals a relevant relation even when its explicit value differs from the configured default; target-prefixed constraints now use the target domain for scoring. Planner, Task Generator, model, mappings, source config and graph were not changed.
- **PASS — 10/10 assertions** on the exact same incomplete T-230 task. Enforcer added `category="سرویس عمومی"` and `car="مدل X7"`, preserved explicit `related_product="قطعه مرتبط D2"`, emitted valid JSON with one required service task and empty optional_domains. Only TEMP Trigger/Input, Merge3 and Enforcer ran; no model, retrieval or integration node ran.
- Cleanup PASS at live version `41e1c07f-a216-4329-ac61-36f2f5b8400e`: inactive/unpublished, 72 nodes / 90 connections; every other node/config and all connections exactly match the clean T-230 baseline. TEMP nodes disabled, original code/routes restored, fail-closed Switch outputs intact, Response Guard remains disconnected as baseline. The approved Enforcer code change is retained.
- Evidence: `backups/bale_crm_2_t230_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t230_preexecution_enforcer_missing_filters_2026-10-14.json`; `backups/bale_crm_2_t230_execution2541_precleanup_2026-10-14.json`; `backups/bale_crm_2_t230_execution2541_postcleanup_2026-10-14.json`; `backups/bale_crm_2_t231_pretest_enforcer_candidate_selection_2026-10-14.json`; `backups/bale_crm_2_t231_postpatch_preexecution_snapshot_2026-10-14.json`; `backups/bale_crm_2_t231_preexecution_enforcer_fix_verification_2026-10-14.json`; `backups/bale_crm_2_t231_execution2542_precleanup_2026-10-14.json`; `backups/bale_crm_2_t231_execution2542_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-230 FAIL: Enforcer candidate selection skipped mapped relation constraints; cleanup verified (Execution 2541; 2026-10-14)

- Passed an incomplete synthetic Task Generator output directly through Merge3 to the existing Enforcer, with both model agents and downstream integrations bypassed.
- Enforcer returned the input unchanged: explicit `related_product="قطعه مرتبط D2"` was preserved, but configured category `سرویس عمومی` and car `مدل X7` remained absent despite allowed aliases in `service_catalog`.
- **9/9 assertions confirmed the reproduced defect.** Rule-score analysis showed that explicit related_product D2 conflicted with rule default C1, the source-name default C1 was absent, and the category-prefix check incorrectly used sourceDomain. Evidence: `backups/bale_crm_2_t230_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t230_preexecution_enforcer_missing_filters_2026-10-14.json`; `backups/bale_crm_2_t230_execution2541_precleanup_2026-10-14.json`; `backups/bale_crm_2_t230_execution2541_postcleanup_2026-10-14.json`.
- Cleanup PASS at `ffd61871-b164-4c67-9865-a8bbe6298343`, inactive/unpublished, 72 nodes / 90 edges, exact node/connection parity, TEMP disabled and original routes restored.

## Prior checkpoint — T-229 inconclusive full path: Enforcer not exercised against missing filters; cleanup verified (Execution 2540; 2026-10-14)

- Full synthetic path TEMP → Planner → Merge3 → Task Generator → Enforcer ran, with Enforcer output terminal. Task Generator itself already included category `سرویس عمومی`, car `مدل X7` and explicit related_product D2; Enforcer preserved them.
- Because category/car were already present at Enforcer input, this run did not establish whether Enforcer can restore missing fields. Code inspection still identified the candidate-score defect later reproduced in T-230.
- Cleanup PASS at version `f3fa62f6-edca-4484-bcf3-182debca97b6`, inactive/unpublished, 72 nodes / 90 edges, exact baseline node/connection parity and TEMP disabled.
- Evidence: `backups/bale_crm_2_t229_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t229_current_live_pretest_before_route_staging_2026-10-14.json`; `backups/bale_crm_2_t229_preexecution_enforcer_full_path_2026-10-14.json`; `backups/bale_crm_2_t229_execution2540_precleanup_2026-10-14.json`; `backups/bale_crm_2_t229_execution2540_postcleanup_2026-10-14.json`.



## Prior checkpoint — T-227 partial pass: request kind fixed; relation-derived filters omitted; cleanup verified (Execution 2538; 2026-10-14)

- One Planner systemMessage-only change (4128 → 5090 chars) correctly changed `request_kind` to `service_request`; the Planner selected only `service_catalog|required` and no asset/policy task was produced.
- **17/19 assertions passed.** Task Generator preserved explicit related_product but omitted category `سرویس عمومی` and car `مدل X7`, despite both values being present in actual model input.
- Cleanup PASS at `eed063ef-9cff-44de-ad37-f5fef2dbe02a`, inactive/unpublished, 72 nodes / 90 edges, exact parity except approved Planner prompt delta, TEMP disabled and routes restored.
- Evidence: `backups/bale_crm_2_t227_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t227_preexecution_planner_request_kind_2026-10-14.json`; `backups/bale_crm_2_t227_execution2538_precleanup_2026-10-14.json`; `backups/bale_crm_2_t227_execution2538_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-226 partial pass: service-only domain correct; request_kind misclassified; cleanup verified (Execution 2537; 2026-10-14)

- A service-only request produced `required_domains=["service_catalog"]`, `optional_domains=[]`, one required service task and correct explicit related_product plus category/car defaults. No asset/policy task was created.
- **18/19 assertions passed:** Planner incorrectly returned `request_kind="record_request"` instead of `service_request`; this motivated the single Planner prompt change in T-227.
- Cleanup PASS at `ee973158-2472-4da8-9fbd-38c8c0f7f6f7`, inactive/unpublished, 72 nodes / 90 edges, exact configuration and graph parity, TEMP disabled and original routes restored.
- Evidence: `backups/bale_crm_2_t226_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t226_preexecution_service_only_relation_constraint_2026-10-14.json`; `backups/bale_crm_2_t226_execution2537_precleanup_2026-10-14.json`; `backups/bale_crm_2_t226_execution2537_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-225 PASS: unsupported request fails closed; cleanup verified (Execution 2536; 2026-10-14)

- Planner assigned the supported asset/policy requests and returned `owner_domain=null`, `assignment_status="unresolved"` for the unsupported `رویداد رهگیری محموله R9`; Task Generator emitted no task for that record. **16/16 assertions passed.**
- Cleanup PASS at `0cabe13f-cc3b-4bb6-8cd1-fc9c45922da1`, inactive/unpublished, 72 nodes / 90 edges, exact graph parity and TEMP routes restored.
- Evidence: `backups/bale_crm_2_t225_execution2536_precleanup_2026-10-14.json`; `backups/bale_crm_2_t225_execution2536_cleanup_recovery_precleanup_2026-10-14.json`; `backups/bale_crm_2_t225_execution2536_postcleanup_2026-10-14.json`.



## Prior checkpoint — T-224 PASS: generic Planner ownership/role regression; cleanup verified (Execution 2535; 2026-10-14)

- Generic synthetic request used primary asset `کالای نمونه C1`, separately requested service related to `قطعه مرتبط D2`, and policy `بازگشت نمونه R1`.
- Planner returned three correct owner assignments and roles; Task Generator passed 18/18 assertions, including explicit related_product precedence, category/car relation defaults, exact asset/policy filters, optional_domains and no cross-domain leakage.
- Cleanup PASS at version `b129aaf1-4acc-454a-9b34-2c06e8838a33`, inactive/unpublished, 72 nodes / 90 edges, exact configuration/graph parity, TEMP disabled and original code/routes restored.
- Evidence: `backups/bale_crm_2_t224_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t224_preexecution_generic_regression_2026-10-14.json`; `backups/bale_crm_2_t224_execution2535_precleanup_2026-10-14.json`; `backups/bale_crm_2_t224_execution2535_postcleanup_2026-10-14.json`.



## Prior checkpoint — T-223 PASS: Planner generates correct owner assignments and required/optional roles (Execution 2534; 2026-10-14)

- One Planner systemMessage change retained `request_assignments` and added strict main-vs-ancillary role semantics. Actual Planner returned asset|required and service/policy|optional with four correct owner assignments. Task Generator output passed 15/15 assertions.
- Cleanup PASS at `ba811aa0-8eda-4119-89bd-0bca369e733a`, inactive/unpublished, 72 nodes / 90 edges, exact parity with post-prompt baseline, TEMP disabled and original paths restored.
- Evidence: `backups/bale_crm_2_t223_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t223_postprompt_pretest_snapshot_2026-10-14.json`; `backups/bale_crm_2_t223_preexecution_role_classification_2026-10-14.json`; `backups/bale_crm_2_t223_execution2534_precleanup_2026-10-14.json`; `backups/bale_crm_2_t223_execution2534_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-222 partial pass: correct request assignments, role classification wrong; cleanup verified (Execution 2533; 2026-10-14)

- Planner's actual `request_assignments` and the final task missions/filters were correct. However, it marked every selected domain required and returned an empty optional_domains array; 13/17 assertions passed.
- Cleanup PASS at `a87a5111-9433-4bac-a7aa-4ffb7d4e90b5`, inactive/unpublished, 72 nodes / 90 edges, all node/config/connection state restored, TEMP disabled, Planner prompt reset.
- Evidence: `backups/bale_crm_2_t222_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t222_preexecution_planner_task_handoff_2026-10-14.json`; `backups/bale_crm_2_t222_execution2533_precleanup_2026-10-14.json`; `backups/bale_crm_2_t222_execution2533_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-221 PASS: structured request-owner handoff resolves cross-domain leakage; cleanup verified (Execution 2532; 2026-10-14)

- With Task Generator prompt/model unchanged, adding a synthetic `request_assignments` array produced a correct handoff and correct separation of asset (oil + A4), service and policy (warranty with exact Name filter). All 14 assertions passed.
- Cleanup PASS at `df21d1fb-d03e-47b0-87a8-91311c674b4e`, inactive/unpublished, 72 nodes / 90 edges, full parity against T-220 clean baseline, TEMP disabled and original routes restored.
- Evidence: `backups/bale_crm_2_t221_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t221_preexecution_structured_owner_handoff_2026-10-14.json`; `backups/bale_crm_2_t221_execution2532_precleanup_2026-10-14.json`; `backups/bale_crm_2_t221_execution2532_postcleanup_2026-10-14.json`.

- With the T-219 Task Generator systemMessage and model unchanged, T-221 added only a synthetic `request_assignments` array to the fixture's Planner output. Relation default `related_product="فیلتر هوا"` already matched the explicit request, holding T-220's variable constant.
- The actual Task Generator model input included explicit owner assignments: motor oil → `asset_catalog`, design office A4 → `asset_catalog`, warranty policy → `policy_catalog`, separate related service → `service_catalog`. The existing projection carried the extra key into `planner_output`.
- **PASS — 14/14 assertions.** The asset mission covered motor oil and design office A4; policy mission was warranty-only with `filters.Name="سیاست ضمانت"`; service filters were `related_product="فیلتر هوا"`, `category="تعویض و سرویس"`, `car="پژو 206"`; three tasks, roles, optional_domains, filter isolation and terminal output were correct.
- Execution 2532 succeeded (2026-10-14T18:41:11.344Z–18:41:15.899Z). Only TEMP Trigger, TEMP Input, Groq Chat Model2 and Task Generator Agent ran. No retrieval or integration node executed.
- **Cleanup PASS:** live version `df21d1fb-d03e-47b0-87a8-91311c674b4e`, updatedAt `2026-10-14T18:42:01.794Z`; inactive/unpublished, 72 nodes / 90 edges, all node objects and connections exactly match T-220 baseline, both TEMP nodes disabled and original code/routes restored. Task Generator prompt and model unchanged.
- Evidence: `backups/bale_crm_2_t221_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t221_preexecution_structured_owner_handoff_2026-10-14.json`; `backups/bale_crm_2_t221_execution2532_precleanup_2026-10-14.json`; `backups/bale_crm_2_t221_execution2532_postcleanup_2026-10-14.json`.

## Next checkpoint — T-225 unsupported-request fail-closed regression (not started)

T-224 generalized Planner request ownership and role classification across a new synthetic vocabulary. The next test verifies that a request with no selected/available owner remains unresolved and is never folded into an unrelated task. No T-225 fixture or execution has been started.

## Prior checkpoint — T-220 relation-conflict ablation did not fix leakage; cleanup verified (Execution 2531; 2026-10-14)

- T-220 changed only the synthetic relation-rule default `related_product` from `روغن موتور` to the explicitly requested `فیلتر هوا`; User_Message, task roles, T-219 systemMessage, model, mappings and graph logic remained unchanged.
- Execution 2531 received the non-conflicting relation value but still moved `دفتر طراحی A4` into the policy mission and omitted `Name="سیاست ضمانت"`. Classification: `PARTIAL_PASS_RELATION_CONFLICT_NOT_SUFFICIENT_TO_EXPLAIN_DOMAIN_LEAKAGE` (10/14 assertions).
- Cleanup PASS at version `b72fc865-ff16-4433-95eb-1e2a9e29b572`: 72 nodes / 90 edges, inactive/unpublished, exact node/connection parity with T-219 baseline, TEMP nodes disabled and original code/routes restored.
- Evidence: `backups/bale_crm_2_t220_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t220_preexecution_relation_conflict_ablation_2026-10-14.json`; `backups/bale_crm_2_t220_execution2531_precleanup_2026-10-14.json`; `backups/bale_crm_2_t220_execution2531_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-219 inventory rule did not resolve mission leakage; cleanup verified (Execution 2530; 2026-10-14)

- T-219 added one systemMessage-only request-inventory/owner-assignment rule (4846 → 6820 chars); actual Groq input included it, but output still moved design office A4 to the policy mission and omitted `Name="سیاست ضمانت"`. Service precedence and 3-task contract passed; 10/14 assertions passed.
- Cleanup PASS at version `65f9da6b-0edb-4f32-9577-0e24cd807ffb`, 72 nodes / 90 edges, inactive/unpublished, TEMP disabled, original code/routes restored, no model/config/graph changes.
- Evidence: `backups/bale_crm_2_t219_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t219_preexecution_request_inventory_2026-10-14.json`; `backups/bale_crm_2_t219_execution2530_precleanup_2026-10-14.json`; `backups/bale_crm_2_t219_execution2530_postcleanup_2026-10-14.json`.



## Prior checkpoint — T-218 request-to-domain rule confirmed in actual input; leakage persisted (Execution 2529; 2026-10-14)

- The live rule `REQUEST-TO-DOMAIN ASSIGNMENT (STRICT)` existed before T-218; live prompt was 4846 chars versus 3852 in clean T-217 baseline. It was not applied twice. No other node/config/connection differences were found before test setup.
- Actual Groq input included the rule, exact message, selected domains/roles, configurations, mappings and relation rule.
- Service precedence, three valid tasks/roles and optional_domains passed, but design office A4 moved from asset to policy; policy `Name="سیاست ضمانت"` was missing. Execution 2529; partial pass.
- Cleanup PASS at version `91bf14eb-6622-428f-9f2d-2017065b5875`, 72 nodes / 90 edges, inactive/unpublished, TEMP disabled and original paths restored.
- Evidence: `backups/bale_crm_2_t218_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t218_preexecution_request_domain_assignment_2026-10-14.json`; `backups/bale_crm_2_t218_execution2529_precleanup_2026-10-14.json`; `backups/bale_crm_2_t218_execution2529_postcleanup_2026-10-14.json`.



## Prior checkpoint — T-217 exact repeat reproduced the T-216 asset-to-policy mission leak (Execution 2528; 2026-10-14)

- T-217 reused the exact T-216 synthetic message, roles, source/config mappings, relation rule, and unchanged prompt/model. Service filter precedence passed: `related_product="فیلتر هوا"`, `category="تعویض و سرویس"`, `car="پژو 206"`; the three task roles and optional_domains contract were correct.
- The semantic defect repeated: asset mission covered only motor oil, the policy mission included design office A4 plus warranty, and policy filters omitted `Name="سیاست ضمانت"`.
- Cleanup PASS at version `14cf6f4b-c70b-485a-9329-8e7abc3985e1`, updated `2026-10-14T16:24:21.463Z`, inactive/unpublished, 72 nodes / 90 edges, TEMP nodes disabled, original code/routes restored and all node objects/connections matched baseline.
- Snapshots: `backups/bale_crm_2_t217_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t217_preexecution_exact_repeat_2026-10-14.json`; `backups/bale_crm_2_t217_execution2528_precleanup_2026-10-14.json`; `backups/bale_crm_2_t217_execution2528_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-216 partial pass; related_product precedence passed, asset-to-policy mission leak observed; cleanup verified (2026-10-14)

- T-216 / Execution 2527 succeeded in manual mode. Actual model input contained all three domains and the relation rule with `related_product="روغن موتور"`.
- **Filter precedence passed:** service task used explicit `related_product="فیلتر هوا"`; non-conflicting defaults remained `category="تعویض و سرویس"` and `car="پژو 206"`. Three roles and `optional_domains=["service_catalog","policy_catalog"]` were correct; service-only filters did not leak.
- **Semantic assertion failed:** asset mission only covered motor oil, while the policy mission included both design office A4 and warranty and had empty filters. Classification: `PARTIAL_PASS_WITH_ASSET_TO_POLICY_MISSION_LEAKAGE`; no prompt/model change made.
- Similar intermittent selected-domain leakage: T-213 moved design office A4 into policy; exact repeat T-214 did not. T-216 is a different fixture/related_product conflict. Do not overstate deterministic reproducibility.
- **Cleanup/read-back PASS:** final live version `32288498-c141-4e83-9b7d-8a88cf0d8bc0`, updatedAt `2026-10-14T16:19:21.727Z`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. Exact node/config/connection parity with T-215 baseline, TEMP nodes disabled, original code/routes restored, source trim and all current generic instructions preserved, Customer State cap 768, fail-closed Switch, Response Guard disconnected.
- T-216 evidence: `backups/bale_crm_2_t216_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t216_preexecution_related_product_precedence_2026-10-14.json`; `backups/bale_crm_2_t216_execution2527_precleanup_2026-10-14.json`; `backups/bale_crm_2_t216_execution2527_postcleanup_2026-10-14.json`.
- **Next T-217:** repeat the exact T-216 synthetic message/rule/roles with no prompt/model change to determine if this asset-to-policy mission/filter omission reproduces.

## Prior checkpoint — T-215 PASS; combined explicit category/car precedence verified; cleanup complete (2026-10-14)

- **T-215 / Execution 2526 PASS:** the actual model input retained the conflicting relation defaults: category `تعویض و سرویس`, car `پژو 206`, related_product `روغن موتور`; current User_Message explicitly selected category `نصب و تعویض` and car `پژو 405`.
- Agent returned exactly asset|required, service|optional, policy|optional; `optional_domains=["service_catalog","policy_catalog"]`. Service filters were `category="نصب و تعویض"`, `car="پژو 405"`, `related_product="روغن موتور"`; both explicit values beat the conflicting defaults while related_product was preserved. Asset mission covered motor oil and design office A4; policy mission/filter stayed warranty-only with `Name="سیاست ضمانت"`. No service-only filters leaked into asset/policy.
- Prompt, model, temperature, source predicate, field mappings and graph were unchanged.
- **Cleanup/read-back PASS:** final live version `2c67f754-b783-4191-bba3-18232765794e`, updatedAt `2026-10-14T16:14:45.921Z`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. All node objects/connections match the clean T-215 baseline; both TEMP nodes disabled, original code/routes restored, source trim and domain-isolation/filter-precedence rules preserved, Customer State cap 768, fail-closed Switch, Response Guard disconnected.
- T-215 evidence: `backups/bale_crm_2_t215_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t215_preexecution_combined_precedence_2026-10-14.json`; `backups/bale_crm_2_t215_execution2526_precleanup_2026-10-14.json`; `backups/bale_crm_2_t215_execution2526_postcleanup_2026-10-14.json`.
- T-213/T-214 mission-isolation note: cross-domain asset-to-policy leakage occurred in T-213 but did not repeat in the identical T-214 trial. Keep as intermittent output variance; no prompt change has been made.
- **Next T-216:** test explicit `related_product="فیلتر هوا"` against rule default `related_product="روغن موتور"`, while leaving category unspecified and car non-conflicting. Keep the existing prompt/model unchanged.

## Prior checkpoint — T-214 PASS on repeat; one intermittent T-213 mission-leakage mismatch; cleanup verified (2026-10-14)

- Scope stayed only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; legacy `bale_crm` / `AmF6qbmcUcx46BqE` untouched.
- T-212 / Execution 2523 honored explicit `car="پژو 405"` and preserved related_product, but returned `category="تعویض روغن"` instead of the relation default `تعویض و سرویس`; original User_Message contained the phrase “خدمت تعویض روغن”.
- T-213 removed that phrase and left category/name unspecified. It passed service category default `تعویض و سرویس`, explicit car `پژو 405`, and related_product `روغن موتور`; **however**, it put `دفتر طراحی A4` in the policy mission and left the policy filters empty.
- **T-214 / Execution 2525 PASS on exact repeat** with identical User_Message, roles, relation defaults and unchanged systemMessage/model. The Agent covered motor oil + design office A4 in asset mission; policy mission was warranty only and `filters.Name="سیاست ضمانت"`. Service retained `category="تعویض و سرویس"`, `car="پژو 405"`, `related_product="روغن موتور"`; task roles and `optional_domains=["service_catalog","policy_catalog"]` were correct.
- Interpretation: the selected-domain mission leak was seen in 1 of 2 identical trials; treat it as intermittent output variance for now. **No prompt/model change made.**
- Cleanup/read-back PASS after T-214 at live version `3c501eea-1cfe-4442-89ea-0f376928c8d7`, updatedAt `2026-10-14T16:10:26.783Z`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. All node objects/connections match the clean baseline; TEMP nodes disabled, original code/routes restored; source trim, domain-isolation and explicit-precedence instructions preserved; Customer State cap 768; fail-closed Switch; Response Guard disconnected.
- T-213 evidence: `backups/bale_crm_2_t213_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t213_preexecution_category_default_diagnostic_2026-10-14.json`; `backups/bale_crm_2_t213_execution2524_precleanup_2026-10-14.json`; `backups/bale_crm_2_t213_execution2524_postcleanup_2026-10-14.json`.
- T-214 evidence: `backups/bale_crm_2_t214_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t214_preexecution_same_fixture_repeat_2026-10-14.json`; `backups/bale_crm_2_t214_execution2525_precleanup_2026-10-14.json`; `backups/bale_crm_2_t214_execution2525_postcleanup_2026-10-14.json`.
- **Next T-215:** combined optional-service precedence regression: explicitly request category `نصب و تعویض` and car `پژو 405`, each conflicting with the relation defaults, while retaining `related_product="روغن موتور"`. No prompt/model change planned.

## Prior checkpoint — T-213 PARTIAL PASS; category default preserved, asset-to-policy mission leakage observed; cleanup verified (2026-10-14)

- Scope remained only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; legacy workflow `bale_crm` / `AmF6qbmcUcx46BqE` untouched.
- T-213 used required `asset_catalog`, optional `service_catalog` and `policy_catalog`, valid sources, relation defaults category `تعویض و سرویس`, car `پژو 206`, related_product `روغن موتور`, and explicit current-request car `پژو 405`. The message did not use the phrase `تعویض روغن` and explicitly left the service category/name unspecified.
- **Execution 2524 technically succeeded.** Category default behavior was now correct: service filters were `category="تعویض و سرویس"`, `car="پژو 405"`, `related_product="روغن موتور"`; three task roles and `optional_domains=["service_catalog","policy_catalog"]` were correct.
- **New semantic assertion failure:** `دفتر طراحی A4` was placed in the `policy_catalog` mission, while the `asset_catalog` mission contained only motor oil; policy filters were empty instead of isolating `سیاست ضمانت`. Service-only filters still did not leak. No prompt/model change was made.
- Cleanup/read-back PASS at version `761c6f4e-ad04-474c-a010-f1e04da0de1c`, updatedAt `2026-10-14T16:06:24.985Z`: inactive/unpublished, zero triggers, 72 nodes / 90 edges; every node object and connection matches the clean T-213 baseline, TEMP nodes disabled, original code/routes restored, current source trim, domain-isolation and explicit-filter precedence instructions retained, fail-closed guards intact.
- Evidence: `backups/bale_crm_2_t213_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t213_preexecution_category_default_diagnostic_2026-10-14.json`; `backups/bale_crm_2_t213_execution2524_precleanup_2026-10-14.json`; `backups/bale_crm_2_t213_execution2524_postcleanup_2026-10-14.json`.
- **Next T-214:** repeat the same synthetic message/roles/relation rule once with no prompt/model change to see whether asset-to-policy mission leakage reproduces. Only then decide if the generic domain-separation instruction needs strengthening.

## Prior checkpoint — T-212 PARTIAL PASS; explicit car precedence passed, category default mismatch; cleanup verified (2026-10-14)

- Scope: only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; legacy `bale_crm` / `AmF6qbmcUcx46BqE` untouched.
- **Execution 2523 succeeded technically** in manual mode (2026-10-14T15:12:24.621Z–15:12:29.773Z). Actual model input contained all three domains and the configured relation rule with `service_catalog_car="پژو 206"`.
- The Agent correctly honored the explicit current-request vehicle `car="پژو 405"`, preserved `related_product="روغن موتور"`, emitted exactly asset|required, service|optional, policy|optional tasks, and set `optional_domains=["service_catalog","policy_catalog"]`. Service-only filters remained on service_catalog.
- **One assertion failed:** output service `category="تعویض روغن"` instead of the relation default `category="تعویض و سرویس"`. The user asked for an oil-change service in the wording but did not provide an explicit category value. Do not mark T-212 full PASS; treat it as a category-default mismatch requiring an isolated follow-up. No prompt/model changes were made during T-212.
- **Cleanup/read-back PASS:** live version `13970098-c0e6-45f3-904b-6e9cdb4c1484`, updatedAt `2026-10-14T16:01:52.032Z`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. All node objects and connections match the clean T-211-R baseline; both TEMP nodes disabled, original code/routes restored, source trim and strict domain-isolation/explicit-precedence instructions preserved, Customer State cap 768, Switch outputs 3/5 fail-closed, Response Guard disconnected.
- Evidence: `backups/bale_crm_2_t212_preexecution_car_conflict_2026-10-14.json`; `backups/bale_crm_2_t212_execution2523_precleanup_2026-10-14.json`; `backups/bale_crm_2_t212_execution2523_postcleanup_2026-10-14.json`.
- **Next T-213:** without changing code or prompt, rerun the optional-service fixture but avoid naming the service as “تعویض روغن”; explicitly say category/name are not specified and should come from the configured relation rule. Keep `car="پژو 405"` explicit against the conflicting default `پژو 206`. This determines whether T-212's category was inferred from wording or the Agent is improperly overriding an uncontradicted relation default.

## Prior checkpoint — T-211 PASS; explicit filter precedence clarified and verified for optional + required targets (2026-10-14)

- Scope remained only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; legacy `bale_crm` / `AmF6qbmcUcx46BqE` was untouched.
- T-208–T-210 exposed intermittent category precedence for an optional `service_catalog` task: one of three identical runs used rule default `تعویض و سرویس` despite explicit `نصب و تعویض`; the other two honored the user value.
- **T-211 change:** one generic instruction was added to `Task Generator Agent.options.systemMessage`: an explicitly stated value for an allowed target filter wins over a conflicting relation-rule value regardless of required/optional task role; all non-conflicting supported relation filters should remain. No model, temperature, source predicate, mappings, nodes or graph changed.
- **T-211 optional target / Execution 2521 PASS:** with asset required and service/policy optional, service filters used `category="نصب و تعویض"`, `car="پژو 206"`, `related_product="روغن موتور"`; `optional_domains=["service_catalog","policy_catalog"]`. Asset/policy filters stayed isolated.
- **T-211-R required target / Execution 2522 PASS:** required asset/service and optional policy; service filters again honored `category="نصب و تعویض"`, preserved car/product values, and `optional_domains=["policy_catalog"]`.
- Both runs stopped at Task Generator Agent; no downstream retrieval, real CRM/Sheets/Qdrant I/O, outbound messages, activation or publication occurred.
- **Cleanup/read-back PASS after both runs:** final live version `c616e296-a7b7-4a6a-99aa-d4747a65e3c3`, updatedAt `2026-10-14T15:08:13.899Z`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. Exact node/connection parity with the patched baseline; TEMP nodes disabled, original code/routes restored; source trim and domain-isolation rules retained; Customer State cap 768; Switch outputs 3/5 fail-closed; Response Guard disconnected.
- T-211 evidence: prepatch baseline `backups/bale_crm_2_t211_prepatch_clean_baseline_2026-10-14.json`; patched baseline `backups/bale_crm_2_t211_postpatch_clean_pretest_2026-10-14.json`; optional fixture/output/cleanup `backups/bale_crm_2_t211_preexecution_optional_target_2026-10-14.json`, `backups/bale_crm_2_t211_execution2521_optional_precleanup_2026-10-14.json`, `backups/bale_crm_2_t211_execution2521_optional_postcleanup_2026-10-14.json`; required baseline/fixture/output/cleanup `backups/bale_crm_2_t211r_pretest_clean_baseline_2026-10-14.json`, `backups/bale_crm_2_t211r_preexecution_required_target_2026-10-14.json`, `backups/bale_crm_2_t211r_execution2522_required_precleanup_2026-10-14.json`, `backups/bale_crm_2_t211r_execution2522_required_postcleanup_2026-10-14.json`.
- **Next T-212 (not run):** test the same generic precedence rule on a different allowed target field: explicit current-request `car="پژو 405"` against a conflicting relation default `service_catalog_car="پژو 206"`. Preserve relation-supported `related_product="روغن موتور"`, retain the existing valid category/default where not explicitly contradicted, keep service optional, and keep all other domains isolated. No further prompt change unless this test reveals a distinct issue.

## Prior checkpoint — T-208–T-210: optional-target category precedence inconsistent in 1 of 3 trials; cleanup verified (2026-10-14)

- **Scope:** only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; legacy `bale_crm` / `AmF6qbmcUcx46BqE` untouched. No prompt/model change was made during T-208–T-210.
- The tested optional-target fixture had `asset_catalog|required`, `service_catalog|optional`, `policy_catalog|optional`; all sources were valid. The relation rule proposed `category="تعویض و سرویس"` while the current User_Message explicitly requested `category="نصب و تعویض"`.
- **T-208 / Execution 2518 — FAIL:** task roles, filters `car="پژو 206"` and `related_product="روغن موتور"`, and `optional_domains=["service_catalog","policy_catalog"]` were correct, but the service category incorrectly followed the rule default `تعویض و سرویس`.
- **T-209 / Execution 2519 — PASS on repeat:** same fixture, unchanged prompt/model; explicit category won and car/related_product plus optional_domains were correct.
- **T-210 / Execution 2520 — PASS on third trial:** same fixture and unchanged prompt/model; explicit category won again and all expected filters/roles were correct.
- Conclusion: this is an observed output inconsistency (one mismatch in three identical trials), not a deterministic result. Source trim and domain-isolation rules remain unchanged. Next T-211 is a single systemMessage-only clarification of precedence: explicit current-request values win over conflicting relation-rule defaults for both required and optional target tasks; non-conflicting relation-derived filters must remain. Then test optional and required target variants.
- **Cleanup/read-back PASS after every trial:** latest live version `5a55546d-0f31-427b-b97f-5df9941fa92f`, updatedAt `2026-10-14T14:58:25.058Z`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. Exact node/connection parity; TEMP nodes disabled and original code/routes restored; source trim and domain-isolation changes preserved; Customer State cap 768, fail-closed Switch outputs, Response Guard disconnected.
- T-208 evidence: `backups/bale_crm_2_t208_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t208_preexecution_optional_target_2026-10-14.json`; `backups/bale_crm_2_t208_execution2518_precleanup_2026-10-14.json`; `backups/bale_crm_2_t208_execution2518_postcleanup_2026-10-14.json`.
- T-209 evidence: `backups/bale_crm_2_t209_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t209_preexecution_repeat_optional_conflict_2026-10-14.json`; `backups/bale_crm_2_t209_execution2519_precleanup_2026-10-14.json`; `backups/bale_crm_2_t209_execution2519_postcleanup_2026-10-14.json`.
- T-210 evidence: `backups/bale_crm_2_t210_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t210_preexecution_third_optional_conflict_2026-10-14.json`; `backups/bale_crm_2_t210_execution2520_precleanup_2026-10-14.json`; `backups/bale_crm_2_t210_execution2520_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-207 PASS; explicit category overrides conflicting relation rule; cleanup verified (2026-10-14)

- **Scope:** only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; legacy `bale_crm` / `AmF6qbmcUcx46BqE` untouched.
- **T-207 / Execution 2517 PASS:** current User_Message explicitly requested service category `نصب و تعویض`; configured relation rule proposed `تعویض و سرویس`. Actual model input retained all three domains and the conflicting relation rule. The service task selected the explicit value `category="نصب و تعویض"`, not the relation default.
- Service filter preservation: `car="پژو 206"` and `related_product="روغن موتور"` both remained. Exactly three tasks were returned with asset|required, service|required, policy|optional, and `optional_domains=["policy_catalog"]`. Asset/policy did not receive service filters; missions remained domain-specific.
- Task Generator output was terminal; only TEMP trigger/input, Groq Chat Model2 and Task Generator Agent ran. No downstream retrieval, real customer/CRM/Google Sheets/Qdrant I/O, outbound message, activation or publication occurred.
- **Cleanup/read-back PASS:** final live version `935580b2-799f-4b6b-92eb-6bda8d00cc4e`, updatedAt `2026-10-14T14:46:57.834Z`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. Full node-object and connection parity with the clean T-207 baseline; TEMP nodes disabled, original input code/routes restored, source trim predicate and domain-isolation instruction preserved, Customer State cap 768, Switch outputs 3/5 fail-closed, Response Guard disconnected.
- T-207 snapshots: `backups/bale_crm_2_t207_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t207_preexecution_relation_conflict_2026-10-14.json`; `backups/bale_crm_2_t207_execution2517_precleanup_2026-10-14.json`; `backups/bale_crm_2_t207_execution2517_postcleanup_2026-10-14.json`.
- **Next T-208 (not run):** repeat explicit-category precedence with `service_catalog` selected as optional rather than required. Keep `asset_catalog` required and `policy_catalog` optional; same conflict `نصب و تعویض` vs relation default `تعویض و سرویس`, with the vehicle and related-product filters preserved. Expected `optional_domains=["service_catalog","policy_catalog"]` in task order. Keep prompt/model/predicate unchanged and verify full cleanup.

## Prior checkpoint — T-206 PASS; configured relation filters preserved after domain isolation; cleanup verified (2026-10-14)

- **Scope:** only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; legacy `bale_crm` / `AmF6qbmcUcx46BqE` untouched.
- Both generic changes remain: string source declarations are checked after `trim()`; Task Generator systemMessage enforces `DOMAIN ISOLATION (STRICT)`, preventing unavailable-domain requests from being moved into another domain’s mission or filters.
- **T-206 / Execution 2516 PASS:** adapted the established T-179 relation-rule fixture pattern to synthetic `asset_catalog → service_catalog`, with `policy_catalog` optional. The actual model input retained all three domains and the configured rule.
- Service task emitted all expected configured filters: `category="تعویض و سرویس"`, `car="پژو 206"`, and `related_product="روغن موتور"`. Asset and policy tasks did not inherit service-only filters; missions remained domain-specific; exactly three tasks and `optional_domains=["policy_catalog"]` were returned in valid JSON.
- Task Generator output was terminal. Only TEMP trigger/input, Groq Chat Model2, and Task Generator Agent ran. No downstream lookup, CRM/Sheets/Qdrant I/O, outbound message, activation or publication occurred.
- **Cleanup/read-back PASS:** final live version `986a0185-5a85-413a-a3a4-c2acc2a7f844`, updatedAt `2026-10-14T14:30:58.707Z`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. All node objects and connections matched the fresh T-206 clean baseline; both TEMP nodes disabled, original code/routes restored, source trim predicate and domain-isolation rule retained, Customer State cap 768, Switch outputs 3/5 fail-closed, Response Guard disconnected.
- T-206 snapshots: `backups/bale_crm_2_t206_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t206_preexecution_relation_fixture_2026-10-14.json`; `backups/bale_crm_2_t206_execution2516_precleanup_2026-10-14.json`; `backups/bale_crm_2_t206_execution2516_postcleanup_2026-10-14.json`.
- **Next T-207 (not run):** use the established T-180 conflict-precedence pattern in the current asset/service/policy fixture. Explicit user-requested service category must beat a conflicting relation-rule category; retain the relation-supported `related_product`, direct vehicle filter, clean missions, exact optional_domains, unchanged prompt/model, and full cleanup parity.

## Prior checkpoint — T-205 PASS; source fallback matrix verified after generic fixes; cleanup complete (2026-10-14)

- Scope: only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; the legacy workflow `bale_crm` / `AmF6qbmcUcx46BqE` was not touched.
- Two generic changes remain: (1) string source declarations are checked after `trim()` inside `Task Generator Agent.parameters.text`; (2) `Task Generator Agent.options.systemMessage` contains the generic `DOMAIN ISOLATION (STRICT)` rule forbidding transfer of requests from unavailable/unselected domains into another task's mission or filters.
- **T-205 / Execution 2515 PASS:** non-empty `data_sources.service_catalog.source_name="synthetic_service_catalog"`, `data_sources.source=""`, and no `domain_configs.service_catalog.source`. Actual model input included all three domains; output contained exactly asset|required, service|required, policy|optional tasks, with `optional_domains=["policy_catalog"]`. Asset mission did not contain the service request.
- Positive fallback regressions after both changes: T-202-R / Execution 2512 passed valid `domain_configs.source`; T-203 / Execution 2513 passed valid `data_sources.source`; T-205 passed non-empty `source_name`.
- Negative/source-quality tests: T-202 / Execution 2511 stopped the previously reproduced cross-domain mission leakage; T-204 / Execution 2514 confirmed empty/absent service source declarations exclude the domain and no service request is moved into the asset mission.
- **Cleanup/read-back PASS:** final live version `5eb18be0-efb1-4242-861d-02b2a2c72eaa`, updatedAt `2026-10-14T12:35:29.943Z`, inactive/unpublished, triggerCount 0, 72 nodes / 90 edges. All node objects and connections matched the clean T-205 baseline; both TEMP nodes disabled, original code/routes restored, trim predicate and domain-isolation instruction retained, Customer State cap 768, Switch outputs 3/5 fail-closed, Response Guard disconnected.
- T-205 snapshots: `backups/bale_crm_2_t205_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t205_preexecution_fixture_2026-10-14.json`; `backups/bale_crm_2_t205_execution2515_precleanup_2026-10-14.json`; `backups/bale_crm_2_t205_execution2515_postcleanup_2026-10-14.json`.
- **Next T-206 (not run):** inspect the established relation-rule fixture from the existing regression artifacts, then run one isolated synthetic test to confirm the domain-isolation rule still preserves configured relation constraints in a selected, available service task. Keep model unchanged, Agent output terminal, and verify full cleanup.

## Prior checkpoint — T-204 PASS; source normalization and domain isolation verified; cleanup complete (2026-10-14)

- Scope remained only `bale_crm 2` / `5JoiNHqrA5YFLnYS`. Legacy `bale_crm` / `AmF6qbmcUcx46BqE` was not touched.
- **Two generic changes are retained:** (1) Task Generator source declarations that are strings must be non-empty after `trim()`; non-strings keep Boolean truthiness. (2) Task Generator systemMessage contains the generic `DOMAIN ISOLATION (STRICT)` rule: never move a request from a domain missing in `selected_domains/available_domains` into another domain's mission or filters.
- T-201 reproduced mission leakage before the prompt rule: service_catalog was excluded from model input, but its request was folded into the asset mission.
- **T-202 / Execution 2511 PASS:** with whitespace-only source_name and service_catalog excluded by the source gate, the Agent produced only asset|required and policy|optional tasks; the asset mission had no service request.
- **T-202-R / Execution 2512 PASS:** empty data_sources source fields plus valid `domain_configs.service_catalog.source` retained service_catalog and produced three correct tasks.
- **T-203 / Execution 2513 PASS:** empty source_name plus valid `data_sources.service_catalog.source`, with config.source absent, retained service_catalog and produced three correct tasks; no mission leakage.
- **T-204 / Execution 2514 PASS:** all source declarations for service_catalog empty/absent excluded the service from actual model input; the Agent emitted only asset|required and policy|optional. No service request leaked into the asset mission. `optional_domains=["policy_catalog"]`.
- **Cleanup/read-back PASS:** final live version `868fcac1-e855-4af9-85d6-565795bdc573`, updatedAt `2026-10-14T12:30:46.979Z`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. Every node object and connection matches the clean T-204 baseline; both TEMP nodes disabled, original code/routes restored, source trim patch and domain-isolation rule retained, Customer State cap 768, Switch outputs 3/5 fail-closed, Response Guard disconnected.
- Latest evidence: `backups/bale_crm_2_t204_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t204_preexecution_fixture_2026-10-14.json`; `backups/bale_crm_2_t204_execution2514_precleanup_2026-10-14.json`; `backups/bale_crm_2_t204_execution2514_postcleanup_2026-10-14.json`.
- T-202/T-202-R evidence: `backups/bale_crm_2_t202_execution2511_postcleanup_2026-10-14.json`; `backups/bale_crm_2_t202r_execution2512_postcleanup_2026-10-14.json`.
- T-203 evidence: `backups/bale_crm_2_t203_execution2513_postcleanup_2026-10-14.json`.
- **Next T-205 (not run):** regression-test a non-empty `data_sources.service_catalog.source_name` with source empty and `domain_configs.source` absent, after both generic changes. Confirm service_catalog remains selected and the mission remains domain-isolated; then cleanup and verify baseline parity.

## Historical checkpoint — T-200 whitespace normalization applied; T-200-R fallback regression PASS; cleanup verified (2026-10-14)

- T-200 made one generic change to Task Generator Agent.parameters.text: source declarations that are strings are checked after trim(); non-string values retain Boolean truthiness. Task Generator systemMessage, model, temperature, graph architecture and other nodes were unchanged.
- Execution 2508 confirmed the patched source gate excludes service_catalog from available_domains when source_name contains only spaces, source is empty, and domain-config source is absent.
- **Semantic limitation in Agent output:** although the actual model input excluded service_catalog and there was no service task, the Asset task mission still mentioned both the asset and the unavailable service; its filters were empty. Classification: source-gate behavior verified, but Agent output is not a full PASS. No prompt change has been made; next T-201 is a single reproduction test before any prompt adjustment.
- T-200-R / Execution 2509 passed the valid-fallback regression: source_name/source both empty while domain_configs.service_catalog.source is valid. The model input included service_catalog and the Agent returned exactly three valid tasks with optional_domains=["policy_catalog"].
- Cleanup verified after both executions. Latest live version: 7bf5c57b-d122-4601-b679-7fa6bbd5af1e; inactive/unpublished, zero triggers, 72 nodes / 90 edges. Complete node/connection parity with the patched clean baseline; both TEMP nodes disabled, original code/routes restored, Customer State cap 768, Switch outputs 3/5 fail-closed, Response Guard disconnected. The source-normalization patch remains.
- T-200 snapshots: backups/bale_crm_2_t200_prepatch_clean_baseline_2026-10-14.json; backups/bale_crm_2_t200_postpatch_clean_pretest_2026-10-14.json; backups/bale_crm_2_t200_preexecution_whitespace_fixture_2026-10-14.json; backups/bale_crm_2_t200_execution2508_precleanup_2026-10-14.json; backups/bale_crm_2_t200_execution2508_postcleanup_2026-10-14.json.
- T-200-R snapshots: backups/bale_crm_2_t200r_pretest_clean_baseline_2026-10-14.json; backups/bale_crm_2_t200r_preexecution_fixture_applied_2026-10-14.json; backups/bale_crm_2_t200r_execution2509_precleanup_2026-10-14.json; backups/bale_crm_2_t200r_execution2509_postcleanup_2026-10-14.json.
- Next T-201: repeat the same synthetic request once with service_catalog excluded by source normalization; inspect the actual input projection and output mission. Do not change systemMessage until the leakage is reproduced.

## Historical checkpoint — T-199 whitespace-only source_name characterization (Execution 2507); cleanup verified (2026-10-14)

- Observed: with service_catalog source_name consisting of three spaces, data_sources.source empty and domain_configs.service_catalog.source absent, the current expression admitted service_catalog because JavaScript treats whitespace strings as truthy. The recorded model input included service_catalog in available_domains and the Agent emitted its task.
- No production predicate, prompt or model change was made. This is a characterization, not a contract PASS/FAIL; whitespace-only source identifiers should be treated as missing unless the project schema documents otherwise.
- Cleanup is verified: version 0d840d00-9dd1-4816-9bc3-c4d25805f34e, inactive/unpublished, zero triggers, 72 nodes / 90 edges, full node/connection parity; TEMP nodes disabled and original code/routes restored; fail-closed guards preserved.
- Snapshots: backups/bale_crm_2_t199_pretest_clean_baseline_2026-10-14.json; backups/bale_crm_2_t199_preexecution_fixture_applied_2026-10-14.json; backups/bale_crm_2_t199_execution2507_precleanup_2026-10-14.json; backups/bale_crm_2_t199_execution2507_postcleanup_2026-10-14.json.
- Next T-200: trim-check source declaration strings before applying the source fallback, then verify whitespace-only rejection and regress T-198. Keep the change generic and limited to the existing readiness expression.

## Historical checkpoint — T-198 PASS / Execution 2506; cleanup verified (2026-10-14)

- **T-198 PASS / Execution 2506:** tested both `data_sources.service_catalog.source_name=""` and `data_sources.service_catalog.source=""`, with truthy `domain_configs.service_catalog.source="synthetic_service_catalog"`. The service domain retained record_id, retrieval, filter_fields, result_fields and task_types.
- Execution succeeded in manual mode at 2026-10-14T12:02:13.165Z–12:02:16.093Z (2.928 seconds). Valid JSON contained exactly three tasks: `asset_catalog|required` / Name `دفتر سبز A4`; `service_catalog|required` / Name `بررسی سیستم ترمز`; `policy_catalog|optional` / Name `سیاست بازپرداخت`. `optional_domains=["policy_catalog"]`.
- Last executed node: Task Generator Agent. Only TEMP Caller Test Trigger/Input, Groq Chat Model2 and Task Generator Agent ran. No downstream retrieval, real CRM/Sheets/Qdrant access, or outbound message.
- **Cleanup/read-back PASS:** final live version `6798dd2b-6d68-494f-bbd1-a70cc7c797c8`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. All node objects and all connections exactly matched the fresh clean pretest baseline. TEMP nodes disabled; original input code/routes restored; Customer State cap 768, Switch outputs 3/5 fail-closed, Response Guard disconnected.
- Snapshots: `backups/bale_crm_2_t198_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t198_preexecution_fixture_applied_2026-10-14.json`; `backups/bale_crm_2_t198_execution2506_precleanup_2026-10-14.json`; `backups/bale_crm_2_t198_execution2506_postcleanup_2026-10-14.json`.
- T-198 confirms the configured-source fallback when both higher-priority data_sources source fields are empty. It does not validate actual retrieval or final customer-facing answers.
- **Next proposed test T-199 (not run):** determine whether a whitespace-only `data_sources.service_catalog.source_name` is incorrectly treated as a configured source when `source` fields are otherwise absent. Use only a synthetic fixture, preserve prompt/model, keep Task Generator output terminal, and decide the expected contract before any implementation change.

## Prior checkpoint — T-197 PASS / Execution 2505; cleanup verified (2026-10-14)

- **Scope:** only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; legacy workflow `bale_crm` / `AmF6qbmcUcx46BqE` remained untouched.
- **T-197 PASS / Execution 2505:** empty `data_sources.service_catalog.source_name` plus valid `data_sources.service_catalog.source="synthetic_service_catalog"`; `domain_configs.service_catalog.source` absent, all other readiness metadata present.
- Valid JSON contained exactly three tasks: `asset_catalog|required` / Name `دفتر نارنجی A4`; `service_catalog|required` / Name `خدمت سرویس دوره‌ای`; `policy_catalog|optional` / Name `سیاست ضمانت طلایی`. `optional_domains=["policy_catalog"]`. Runtime: 2026-10-14T11:53:05.315Z–11:53:10.356Z; model and Agent succeeded; last executed node was Task Generator Agent.
- Only TEMP Caller Test Trigger, TEMP Caller Test Input, Groq Chat Model2 and Task Generator Agent ran. No downstream retrieval, real CRM/Sheets/Qdrant access, or external message.
- **Cleanup/read-back PASS:** live version `a75fb022-d8e6-4257-ba96-558bdb6ad387`, updatedAt `2026-10-14T11:54:02.774Z`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. All node objects and connections match the clean pretest snapshot exactly; TEMP nodes disabled, original code/routes restored, Customer State cap 768, Switch outputs 3/5 fail-closed, Response Guard disconnected.
- Snapshots: `backups/bale_crm_2_t197_fresh_pretest_before_fixture_2026-10-14.json`, `backups/bale_crm_2_t197_preexecution_fixture_applied_2026-10-14.json`, `backups/bale_crm_2_t197_execution2505_precleanup_2026-10-14.json`, `backups/bale_crm_2_t197_execution2505_postcleanup_2026-10-14.json`.
- The earlier MCP outage is resolved; T-197 is PASS, not blocked.
- **Next proposed test T-198 (not run):** empty `data_sources.service_catalog.source_name` and `data_sources.service_catalog.source`, while `domain_configs.service_catalog.source="synthetic_service_catalog"` remains truthy; retain full readiness metadata. Expect all three tasks and `optional_domains=["policy_catalog"]`. Use synthetic data and terminal Task Generator output only; no prompt/model edits, live retrieval, activation or publication.


## Historical checkpoint — T-197 fixture not applied during initial connection outage (2026-10-14)

- T-196 / Execution 2504 passed and cleanup was verified at version `ad46d033-4acb-4164-b514-9ede9bc62064`.
- A full T-197 pretest snapshot exists: `backups/bale_crm_2_t197_empty_source_name_valid_source_pretest_2026-10-14.json`.
- The T-197 fixture update was attempted twice; both requests returned `UNAVAILABLE: Connection failed`. A fresh read after each failed request confirmed no mutation: current version remains `ad46d033-4acb-4164-b514-9ede9bc62064`, inactive/unpublished, 72 nodes / 90 edges, both TEMP nodes disabled, original TEMP code restored, `TEMP Caller Test Input → Identify Business` and `Task Generator Agent → Enforce Configured Relation Filters` present. No T-197 execution call was made.
- **Do not make another write while n8n is unstable.** Resume T-197 only after the connector stabilizes and a fresh state read passes; compare the live graph with the saved T-197 pretest snapshot before attempting a single fixture update. T-197 has not passed or failed; it is blocked before execution.
- Detailed record: `backups/bale_crm_2_t197_setup_blocked_2026-10-14.md`; next steps at `NEXT_ACTION.md`.

## Historical checkpoint — T-197 mutation state temporarily unknown during connector outage (2026-10-14)

> Historical interim status only. After connectivity returned, live read-back confirmed the clean baseline, T-197 was run successfully, and cleanup was verified; see the latest checkpoint above.

- T-196 / Execution 2504 remains PASS and cleanup was verified at live version `ad46d033-4acb-4164-b514-9ede9bc62064`: inactive/unpublished, 72 nodes / 90 edges, TEMP nodes disabled, original code/routes restored.
- Fresh full pretest snapshot for planned T-197 was saved: `backups/bale_crm_2_t197_empty_source_name_valid_source_pretest_2026-10-14.json`.
- A T-197 fixture update request returned `UNAVAILABLE: Connection failed`; subsequent n8n reads and workflow search also failed. No T-197 execution was started. **Do not assume the update did or did not apply until a fresh live read succeeds.**
- Next action: read-only inspect live `5JoiNHqrA5YFLnYS`; if fixture is present, clean it up. If the baseline is still clean, take a new pretest snapshot before any retry. See `NEXT_ACTION.md`. Do not execute, publish, access real integrations, or repeat the update blindly.

## Prior checkpoint — T-196 PASS; cleanup verified (Execution 2504; 2026-10-14)

- **Scope:** only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; legacy workflow `bale_crm` / `AmF6qbmcUcx46BqE` remains excluded.
- **T-196 objective:** verify result_fields-only configured readiness for service_catalog, with `data_sources.service_catalog.source_name="synthetic_service_catalog"` and `domain_configs.service_catalog.result_fields/filter_fields/task_types`, while omitting `source`, `record_id`, and `retrieval` from that domain config.
- **T-196 PASS / Execution 2504:** started `2026-10-14T05:36:50.268Z`, stopped `2026-10-14T05:36:53.541Z`. Groq model call succeeded in 3,129 ms; Task Generator Agent completed in 3,222 ms. Actual output was valid JSON with exactly three tasks (asset_catalog|required / Name `دفتر سفید A4`; service_catalog|required / Name `خدمت تعویض تسمه`; policy_catalog|optional / Name `سیاست تعویض کالا`), and `optional_domains=["policy_catalog"]`. Last executed nodes were TEMP Caller Test Input, Task Generator Agent, Groq Chat Model2; Agent output was terminal. No downstream lookup or real integration ran.
- **T-196 cleanup/read-back PASS:** live version `ad46d033-4acb-4164-b514-9ede9bc62064`, updatedAt `2026-10-14T05:37:16.174Z`, inactive, activeVersionId=null, zero triggers, 72 nodes / 90 edges. Node objects and all connections match the T-196 pretest snapshot exactly after cleanup; both TEMP nodes disabled, original TEMP code/routes restored. Customer State cap 768, Switch outputs 3/5 fail-closed, Response Guard disconnected.
- Full snapshots: `backups/bale_crm_2_t196_result_fields_only_pretest_2026-10-14.json`; `backups/bale_crm_2_t196_execution2504_result_fields_only_postcleanup_2026-10-14.json`.
- T-190 PASS / Execution 2483 and T-195 PASS / Execution 2492 remain confirmed; see `TEST_INDEX.md` and `SESSION_LOG.md`.
- **Next:** T-197 — empty `data_sources.service_catalog.source_name` with a valid `data_sources.service_catalog.source` fallback, as the next single-hypothesis readiness test. Synthetic-only; terminal Task Generator output; no real integrations.

## Prior checkpoint — T-195 PASS and cleanup verified (Execution 2492; 2026-10-14)

- **Scope:** only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; legacy `bale_crm` / `AmF6qbmcUcx46BqE` remains out of scope.
- **T-190 PASS / Execution 2483:** confirmed by rereading actual execution output: config.source fallback admitted service_catalog; exactly three valid tasks (asset|required, service|required, policy|optional), `optional_domains=["policy_catalog"]`.
- **T-195 retry / Execution 2492 — PASS:** execution succeeded on 2026-10-14 05:08:06–05:08:10 UTC. Exact recorded synthetic fixture: required asset_catalog/service_catalog; optional policy_catalog; service_catalog has source_name only plus retrieval/filter_fields/task_types, without record_id/result_fields/config.source. Agent returned valid JSON with exactly three tasks (asset|required, service|required, policy|optional) and `optional_domains=["policy_catalog"]`. Last executed nodes were TEMP Caller Test Input, Task Generator Agent, Groq Chat Model2; output was terminal. No downstream lookup, real customer data retrieval, CRM/Sheets/Qdrant access, outbound message or publication occurred.
- **T-195 cleanup/read-back — PASS:** user restored both baseline edges manually. Fresh live read: version `8fb96d51-eb3c-4629-8861-4cd71c01cf66`, updatedAt `2026-10-14T05:29:28.788Z`, inactive, activeVersionId=null, 72 nodes / 90 edges, zero triggers. Both TEMP nodes disabled; original TEMP Input code restored; `TEMP Caller Test Input → Identify Business`, `Merge3 → Task Generator Agent → Enforce Configured Relation Filters` all restored. All connections exactly match baseline; functional node configurations match after normalizing defaults. Three canvas positions differ (Groq Chat Model2, Task Generator Agent, Enforce Configured Relation Filters) and are retained as layout-only changes from the user's manual adjustment.
- Customer State model `maxTokensToSample=768`; Switch outputs 3 and 5 remain fail-closed to Unsupported Domain Lookup; Response Guard has no outgoing connection.
- Full live post-cleanup snapshot: `backups/bale_crm_2_t195_execution2492_postcleanup_2026-10-14.json`.
- **Testing-method note:** don't add or relocate test nodes unnecessarily. For isolated Task Generator tests, keep the model input synthetic and the Agent output terminal so no downstream lookup fires. The existing Edit Fields path runs through Identify Business/customer/business context and may touch upstream integrations if Execute Step traverses them; use it for full-path tests only after upstream side effects are explicitly controlled. Keep canvas routing tidy and avoid long crossing edges.

## Historical checkpoint — T-195 projection confirmed; Groq model call blocked; cleanup verified (Execution 2489; 2026-10-13)

- **Scope:** only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; legacy `bale_crm` / `AmF6qbmcUcx46BqE` remains out of scope.
- **T-190 PASS / Execution 2483:** `domain_configs.service_catalog.source` fallback passed end-to-end.
- **T-191 PASS on retry / Execution 2485:** `data_sources.service_catalog.source_name` alone passed end-to-end.
- **T-192 PASS / Execution 2486:** `data_sources.service_catalog.source` alone passed end-to-end.
- **T-193 PASS / Execution 2487:** empty source_name/source values did not satisfy the source gate; service_catalog was excluded.
- **T-194 PASS / Execution 2488:** record_id alone satisfied the readiness side of the predicate; exactly three tasks were emitted.
- **T-195 / Execution 2489 — PROJECTION CONFIRMED, END-TO-END BLOCKED:** service_catalog had nonempty `data_sources.service_catalog.source_name="synthetic_service_catalog"`, a `domain_configs.service_catalog.retrieval` marker, filter_fields and task_types, but no record_id, result_fields or config.source. All three recorded model-request messages explicitly showed `available_domains=["asset_catalog","service_catalog","policy_catalog"]` and selected roles asset|required, service|required, policy|optional. Thus retrieval-only readiness admitted service_catalog at projection. However, all three Groq subruns failed before TLS establishment (3,373 ms, 3,401 ms, 3,361 ms); no task JSON was returned. **Do not mark full PASS and do not change prompt/predicate to address a transport failure.**
- Execution 2489 ran 2026-10-13T16:17:33.231Z–16:17:53.457Z (20,226 ms), status error, last node Task Generator Agent. Only TEMP Input, Task Generator Agent and Groq Chat Model2 ran. No downstream lookup or real data I/O.
- **T-195 snapshots:** `backups/bale_crm_2_t195_retrieval_only_readiness_pretest_2026-10-13.json`; `backups/bale_crm_2_t195_execution2489_retrieval_only_precleanup_2026-10-13.json` (pre-execution); `backups/bale_crm_2_t195_execution2489_retrieval_only_postrun_precleanup_2026-10-13.json`; `backups/bale_crm_2_t195_execution2489_retrieval_only_postcleanup_2026-10-13.json`.
- **Current live post-cleanup state:** version `b2de8a35-be17-4e66-a974-f616b4d0fd1f`, updated `2026-10-13T16:21:00.012Z`, 72 nodes, inactive/unpublished, activeVersionId=null, zero triggers. All 90 graph edges and every node configuration match T-195 pretest exactly. TEMP nodes disabled; original TEMP code/routes restored; permanent `Merge3 → Task Generator Agent → Enforce Configured Relation Filters` restored. Prompt/model unchanged; Customer State cap 768; Switch outputs 3/5 fail-closed; Response Guard disconnected.
- **Next action:** T-195 remains pending end-to-end. After Groq TLS/network is stable, read live state first, capture a fresh pretest snapshot and retry the same retrieval-only fixture through the permitted update path. Require exactly three tasks (asset|required, service|required, policy|optional) and `optional_domains=["policy_catalog"]`. If all three model subruns fail again, record as blocked and stop; do not start T-196 or change the prompt/predicate.


## Historical checkpoint — T-186 required/optional overlap precedence passed (Execution 2478; 2026-10-13)

- **Scope:** only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; the legacy workflow `bale_crm` / `AmF6qbmcUcx46BqE` remains out of scope.
- **T-178 / Execution 2470 — PASS:** when `Name` was the only allowed filter, `Category` was excluded from filters while the category meaning remained in mission.
- **T-184 / Execution 2476 — PASS:** two optional domains appeared in `optional_domains` in matching task order.
- **T-185 / Execution 2477 — PASS:** duplicate optional names in Planner output were normalized to unique tasks/domains.
- **T-186 / Execution 2478 — PASS:** synthetic Planner arrays overlapped: required `["asset_catalog","help_catalog"]`; optional `["help_catalog","policy_catalog"]`. The input projection produced unique `selected_domains` with help_catalog assigned `required` (required wins), and policy_catalog assigned `optional`. The Agent emitted exactly three tasks: asset_catalog|required / Name “دفتر آبی A5”; help_catalog|required / Name “ارسال فوری”; policy_catalog|optional / Name “بازگشت کالا”. Top-level `optional_domains` was exactly `["policy_catalog"]`. Output JSON was valid; no error.
- Execution 2478 ran 2026-10-13T14:26:26.727Z–14:26:30.226Z (3,499 ms), Task Generator Agent runtime 3,499 ms at workflow scope; model call 2,697 ms, 1,049 prompt tokens / 638 completion tokens. Last executed node: Task Generator Agent. Only TEMP Caller Test Input, Task Generator Agent, and Groq Chat Model2 ran.
- **T-186 snapshots:** `backups/bale_crm_2_t186_required_optional_overlap_pretest_2026-10-13.json`; `backups/bale_crm_2_t186_execution2478_overlap_precleanup_2026-10-13.json`; `backups/bale_crm_2_t186_execution2478_overlap_postcleanup_2026-10-13.json`.
- **Current live post-cleanup state:** version `7bdaa2dc-b5ce-4d4e-b734-c2dda809fae0`, updated `2026-10-13T14:27:21.276Z`, 72 nodes, inactive/unpublished, `activeVersionId=null`, zero triggers. All 90 graph edges match the pretest snapshot exactly (no missing/extra). TEMP nodes are disabled; original TEMP Input code and `TEMP Caller Test Input → Identify Business` route are restored; `Merge3 → Task Generator Agent → Enforce Configured Relation Filters` is restored. Task Generator Agent prompt/parameters and model match pretest; systemMessage remains 2,941 characters; model `openai/gpt-oss-120b`, temperature 0.1, no dedicated token cap. Customer State `maxTokensToSample=768` preserved. Switch outputs 3 and 5 remain fail-closed to `Unsupported Domain Lookup`; Response Guard has no sender connection.
- **Transient connection note:** two early T-186 update attempts returned connection errors, and the intervening fresh read verified that no mutation had been committed. A later live read succeeded, the controlled update was applied, its fixture/wiring read-back passed, and only then Execution 2478 was started. Final cleanup and read-back passed. Do not treat the early connection errors as an executed test.
- No real customer data, live lookup, Sheets/CRM/Qdrant I/O, outbound message, publication or activation occurred.
- **Next: T-187 — unconfigured selected-domain omission.** Use a generic synthetic fixture where required domains include `asset_catalog` and an unavailable `ghost_catalog`, and optional domains include `policy_catalog` and `ghost_catalog`. Configure only asset_catalog and policy_catalog. Verify the input projection omits ghost_catalog before the Agent call, retains the two configured domains/roles, emits exactly two tasks, and returns `optional_domains=["policy_catalog"]`. Keep prompt/model/config behavior fixed except for the synthetic fixture; terminal output only.

## Historical checkpoint — T-161 read-only scope and routing audit (2026-10-13)## Historical checkpoint — T-161 read-only scope and routing audit (2026-10-13)## Historical checkpoint — T-161 read-only scope and routing audit (2026-10-13)## Historical checkpoint — T-161 read-only scope and routing audit (2026-10-13)## Historical checkpoint — T-161 read-only scope and routing audit (2026-10-13)

- **Scope correction from user:** `bale_crm` / `AmF6qbmcUcx46BqE` is a legacy workflow and is explicitly out of scope. Do not request MCP access to it, inspect it, activate it or publish it. All remaining work is on `bale_crm 2` / `5JoiNHqrA5YFLnYS`.
- **Current live target read-back:** version `263c2b57-d714-43ec-8785-77b82abf85f0`, updatedAt `2026-10-13T09:03:21.987Z`, 71 nodes, inactive/unpublished, `activeVersionId=null`, `triggerCount=0`. TEMP Caller Test Trigger/Input remain disabled; Response Guard has no outgoing connection, as final sending is deferred. No workflow mutation/execution occurred during T-161.
- **Answer-generation subgraph evidence:** T-158 synthetic regression suite passed mixed-domain response (Execution 2449, 25/25) and missing requested field (Execution 2451, 17/17). Execution 2450 passed the truncated-product assertions (25/25) with the expected `partial` answer and `review_required` Guard for incomplete coverage. This validates key answer-layer behaviors; it does not prove the full upstream runtime path.
- **T-159 validator tests:** Execution 2452 passed the direct-reply decision; Execution 2453 passed the planner decision through Request Validator → Parse Validator Output → Merge2 → If. Both intentionally stopped before Planner Agent/retrieval.
- **T-161 static graph result:** a graph path exists from Request Validator through the answer nodes to Response Guard, and a graph path exists from If via planner/task construction and the Product Lookup branch to Response Guard. This was a topology/read-only check, not an end-to-end execution.
- **Confirmed routing gap:** Switch has a `technical_specs` condition at output index 3, but output 3 has no outgoing main connection. Build Final Tasks can set `execution_route=technical_specs`; Knowledge Builder also declares `technical_specs`, but the route has no lookup target. Do not guess-connect it to Product Lookup. Other configured generic domains also need an explicit routing contract before generic end-to-end claims.
- **T-161 audit record:** `backups/bale_crm_2_t161_readonly_scope_and_routing_audit_2026-10-13.json`.
- **Safety:** no Sheets reads/writes, CRM/Qdrant I/O, external retrieval, outbound messages, publishing, activating, or workflow edits during T-161.
- **Next action:** continue only on `bale_crm 2`. Define and test the lookup contract for `technical_specs` and any intended generic domains before changing routing; then run a synthetic planner-to-Response-Guard validation with lookup outputs mocked. Keep real input-channel and sender wiring deferred.

## Historical checkpoint — T-160 read-only currency and entrypoint audit (2026-10-13)

- **Latest live target workflow:** bale_crm 2 / 5JoiNHqrA5YFLnYS, version 263c2b57-d714-43ec-8785-77b82abf85f0, updatedAt 2026-10-13T09:03:21.987Z, 71 nodes, inactive/unpublished, activeVersionId=null, triggerCount=0.
- **T-159 remains verified:** permanent edge Request Validator output 0 → Parse Validator Output input 0 is present. Executions 2452 and 2453 passed isolated direct_reply and planner decision branches; neither ran Planner Agent, retrieval or external paths. Both TEMP nodes are disabled, original TEMP input code/route restored, and final post-cleanup snapshots are recorded.
- **Currency fallback audit:** historical Execution 2287 output from Load Business Profile did not contain a price_currency_unit key. Build Business Profile added تومان through the A001-only fallback. T-088 report says the fallback was explicitly approved for the pilot and Business_Config_Master was not written. Removing it now would regress the existing A001 pilot path; do not remove it until an authoritative config/schema change establishes the explicit field and value. The live Sheet was not read or changed during T-160.
- **Production entrypoint audit:** workflow search returned another candidate named bale_crm (ID AmF6qbmcUcx46BqE, inactive, triggerCount=1), but get_workflow_details was denied because that workflow is not available in MCP. It is not proven to call bale_crm 2. The target workflow itself has zero triggers, and no normal production entrypoint is verified.
- **T-160 report:** backups/bale_crm_2_t160_readonly_currency_and_entrypoint_audit_2026-10-13.json.
- **Safety:** no T-160 workflow mutation or execution; no live Sheets reads/writes, CRM/Qdrant I/O, external retrieval, outbound messages, publication or activation.
- **Next action (superseded by T-161):** the user clarified that `bale_crm` is a legacy workflow and out of scope. Do not request or enable MCP access to it; continue only on `bale_crm 2`. Keep the A001 currency fallback unchanged pending authoritative configuration evidence.

## Historical checkpoint — T-159 validator/parser edge repair and isolated branch tests (2026-10-13)

- The missing edge Request Validator → Parse Validator Output was added after a successful synthetic test. Execution 2452 passed direct_reply/casual_message; Execution 2453 passed planner/business_request through Parser, Merge2 and If.
- Only the single permanent connection was added. Final read-back found no node parameter changes, both TEMP nodes disabled and restored, permanent edge retained, workflow inactive/unpublished, and no live retrieval/integrations executed.
- Snapshots: backups/bale_crm_2_t159_validator_branch_pretest_2026-10-13.json; backups/bale_crm_2_t159_execution2452_precleanup_2026-10-13.json / backups/bale_crm_2_t159_execution2452_postcleanup_2026-10-13.json; backups/bale_crm_2_t159_validator_edge_postpatch_2026-10-13.json; backups/bale_crm_2_t159_planner_branch_pretest_2026-10-13.json; backups/bale_crm_2_t159_planner_branch_execution2453_precleanup_2026-10-13.json / backups/bale_crm_2_t159_planner_branch_execution2453_postcleanup_2026-10-13.json

## Historical checkpoint — T-157 / requested-field completeness and regressions (Executions 2446–2448, 2026-10-13)

- Execution 2446 passed all 15 missing-field assertions: absent `Instructor_Name` stayed unresolved, no name was invented, exact evidence was retained, Guard passed.
- T-157-R1 Execution 2447 answered workspace rate + course-session open seats with the correct field units and exact final evidence; Guard passed. Limitation: Strategy's top-level `evidence` was empty, although `sections_to_cover[].evidence_record_ids` was correct.
- T-157-R2 Execution 2448 preserved the T-142 partial/truncated contract through Writer/Guard. Limitation: Strategy `selected_product_ids` had one typo (`SYNTH-PROD-A4-R4`); sections/evidence/Writer/Guard used the correct ID.
- Post-cleanup workflow checkpoint: version `d35dcd1b-991d-46ce-bb3c-550d1a6f335c`, inactive/unpublished, 71 nodes, zero triggers, TEMP disabled/restored and Guard disconnected. Fresh n8n reads now fail intermittently; verify before further edits.
- Snapshots: `backups/bale_crm_2_t157_strategy_field_completeness_prepatch_2026-10-13.json`, `backups/bale_crm_2_t157_strategy_field_completeness_postpatch_pretest_2026-10-13.json`, `backups/bale_crm_2_t157_missing_field_execution2446_precleanup_2026-10-13.json`, `backups/bale_crm_2_t157_missing_field_execution2446_postcleanup_2026-10-13.json`, `backups/bale_crm_2_t157_mixed_domain_execution2447_postcleanup_2026-10-13.json`, `backups/bale_crm_2_t157_product_coverage_execution2448_postcleanup_2026-10-13.json`.

## Historical checkpoint — T-156 / generic missing-field baseline (Execution 2445, 2026-10-13)

- Before T-157, Writer correctly abstained from inventing an absent `Instructor_Name`, but Strategy incorrectly returned `answer_status=complete` with no unresolved request. Execution 2445 otherwise preserved the domain/record, used the exact evidence ID and passed Guard.
- T-157 added requested-field completeness handling in Strategy and fixed the status/unresolved-request contract. Snapshots: `backups/bale_crm_2_t156_course_session_missing_field_preflight_2026-10-13.json`, `backups/bale_crm_2_t156_course_session_execution2445_precleanup_2026-10-13.json`, `backups/bale_crm_2_t156_course_session_execution2445_postcleanup_2026-10-13.json`.


## Historical checkpoint — T-152 / generic field semantics and units (Executions 2439–2440, 2026-10-13)

- **Live workflow after cleanup:** `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `2d7cfb20-a458-45b1-9888-0a7a9ab9224f`, updatedAt `2026-10-13T05:44:11.619Z`, 71 nodes, inactive/unpublished, `activeVersionId=null`, `triggerCount=0`.
- **T-152 one-node change:** appended a generic field-semantics/unit rule only to `Response Writer Agent.options.systemMessage`. Field-specific units/measurement basis from `domain_catalog`, `data_dictionary`, `field_semantics` or domain definition take precedence over a general currency unit. No domain/field name is hardcoded in the rule; source/evidence identity remains required.
- **Workspace Execution 2439 — semantic-unit PASS:** the synthetic `workspace` record and business field definition reached Writer. Writer emitted `نرخ اجاره ساعتی اتاق جلسه آبی 250000 تومان در ساعت است.`; Guard accepted the `workspace / SYNTH-WS-R1 / Hourly_Rate` evidence, with no `evidence_id_not_found`. A test assertion initially failed only because it expected `250,000` punctuation while the model output `250000`; the snapshot assertion was corrected to accept both formats. The full configured unit `تومان در ساعت` was present.
- **T-152-R / Execution 2440 product regression — PASS WITH LIMITATIONS:** partial/truncated metadata remained (6 matching / 5 included / 1 omitted), CRM asked no unrelated question, Product Evidence and Strategy carried `incomplete_coverage`/partial, and Guard disclosed incomplete coverage and used `review_required`. However, Writer produced an incorrect record ID `SYNTH-PROD-A5-R5` instead of the supported `SYNTH-PROD-A3-R5`; Guard correctly rejected that ID with `evidence_id_not_found`. The omitted R6 record was not invented. This is a Writer evidence-copying failure, not a Guard failure.
- **Cleanup/read-back PASS:** TEMP nodes disabled, original input code and route to `Identify Business` restored, Response Guard disconnected; inactive/unpublished, 71 nodes, zero triggers. No live retrieval/Sheets/CRM/Qdrant I/O or outbound messages. Legacy `DISCONNECTED_NODE` warnings untouched.
- **Next T-153:** one-node generic Writer evidence-integrity rule: copy record IDs and field names exactly from Strategy/source evidence; never synthesize, normalize or regenerate IDs from names. Test workspace and T-142 regression. Preserve field-semantics rule; do not change Guard in this step.
- **Snapshots:** `backups/bale_crm_2_t152_writer_field_semantics_prepatch_2026-10-13.json`, `backups/bale_crm_2_t152_writer_field_semantics_postpatch_pretest_2026-10-13.json`, `backups/bale_crm_2_t152_workspace_execution2439_precleanup_2026-10-13.json`, `backups/bale_crm_2_t152_product_regression_preflight_2026-10-13.json`, `backups/bale_crm_2_t152_product_regression_execution2440_precleanup_2026-10-13.json`, `backups/bale_crm_2_t152_product_regression_execution2440_postcleanup_2026-10-13.json`.

## Historical checkpoint — T-151 / generic Guard evidence-ID validation (Executions 2437–2438, 2026-10-13)

- Guard now validates IDs in generic domain records using business-configured primary-key metadata or a generic `_ID`/ending-`id` convention. Workspace evidence was accepted and Guard returned passed; writer omitted `در ساعت` at this stage. T-142 regression kept coverage partial/disclosed and review_required; Writer's diagnostic array was inconsistently missing `incomplete_coverage` in one run.
- Snapshots: `backups/bale_crm_2_t151_generic_guard_evidence_ids_prepatch_2026-10-13.json`, `backups/bale_crm_2_t151_generic_guard_evidence_ids_postpatch_pretest_2026-10-13.json`, `backups/bale_crm_2_t151_workspace_execution2437_precleanup_2026-10-13.json`, `backups/bale_crm_2_t151_workspace_execution2437_postcleanup_2026-10-13.json`, `backups/bale_crm_2_t151_product_regression_preflight_2026-10-13.json`, `backups/bale_crm_2_t151_product_regression_execution2438_precleanup_2026-10-13.json`, `backups/bale_crm_2_t151_product_regression_execution2438_postcleanup_2026-10-13.json`.

## Historical checkpoint — T-150 / generic Writer handoff (Executions 2435–2436, 2026-10-13)

- Writer Context forwarded generic source records/field definitions; on the workspace fixture, Writer produced the correct per-hour rate but Guard initially rejected the domain ID. T-151 fixed generic ID validation. T-142 regression passed 11/11 checks.
- Snapshots are listed in `backups/bale_crm_2_t150_*` and SESSION_LOG.md.

## Historical checkpoint — T-149 / generic planning data contract (Executions 2433–2434, 2026-10-13)

- Planning context v0.2.0 carries `source_data/generic-source-data/1.0.0`. Strategy selected workspace record/field; Writer initially lacked generic source data. T-150 fixed this handoff; T-149-R product regression passed 12/12 checks.

## Historical checkpoint — T-148 / generic answer-context adapter (Executions 2431–2432, 2026-10-13)

- Build Answer Context dynamically preserved requested-domain records/coverage and business field metadata; workspace adapter check passed. Product regression passed with limitations (12/13 checks).

## Historical checkpoint — T-147 / new-domain baseline FAIL (Execution 2430, 2026-10-13)

- Original context adapter dropped synthetic `workspace` domain, its `Hourly_Rate=250000` record and `domain_catalog` definition. T-148 repaired adapter loss; downstream typed evidence remained.

## Historical checkpoint — T-146 / read-only genericity audit (2026-10-13)

- Fixed domains/fields and Product/Service-only branches existed across context, evidence agents, planning, Strategy, Writer Context and Guard. Snapshot: `backups/bale_crm_2_t146_business_agnosticity_readonly_audit_2026-10-13.json`.

## Historical checkpoint — T-145 / incomplete source coverage (Execution 2429, 2026-10-13)

- Strategy correctly emits `partial` and `incomplete_coverage` for truncated evidence; 10/10 targeted assertions passed.

## Historical checkpoint — T-144 / CRM question suppression (Execution 2428, 2026-10-13)

- CRM returns `ask_now=null` and `resolved_questions=[]` when a direct factual lookup is partial/truncated.

## Historical checkpoint — T-143 / Execution 2427 (2026-10-13)

- **Live workflow:** `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `8ed62fa0-0641-48c9-af91-cbe1eeed004b`, updatedAt `2026-10-13T04:14:22.835Z`, 71 nodes, inactive/unpublished, `activeVersionId=null`, `triggerCount=0`.
- **T-143 Product Evidence contract — PASS for the targeted patch.** Execution 2427 preserved `result_count=6`, `included_count=5`, `truncated=true`, and `retrieval_status=partial`; it emitted the explicit limitation `5 of 6 matching records were supplied; 1 record omitted` and `reason_codes=["incomplete_coverage"]`. No candidate, price, brand or other fact was invented for the omitted record.
- **End-to-end answer contract — FAIL.** CRM Question Prioritizer still asked an unrelated brand question; Response Strategy marked the answer `complete` despite incomplete Product Evidence coverage. Writer and Guard disclosed incomplete results, but still left `price` covered with no unresolved request; Guard ended at `review_required`.
- Execution 2426 first stopped at Customer State & Style Analyst with a Groq HTTPS/TLS connection error before Product Evidence; no prompt conclusion was drawn from that attempt. The unchanged fixture then completed on Execution 2427 through Response Guard. No Sheets/CRM/Qdrant read/write or outbound-message node ran.
- **Cleanup/read-back PASS:** TEMP nodes disabled; original TEMP Input code and route to `Identify Business` restored; Response Guard disconnected; workflow remains inactive/unpublished; 71 nodes; T-137/T-140 CRM rules and T-139/T-143 Product Evidence rules retained. Legacy `DISCONNECTED_NODE` warnings left unchanged.
- **Historical next action (superseded):** T-144 later passed for CRM question suppression; T-158 completed the targeted Strategy ledger suite. T-159 repaired the validator/parser branch; T-160 recorded that production entrypoint visibility is blocked.
- **Snapshots:** `backups/bale_crm_2_t143_retry_preflight_2026-10-13.json`, `backups/bale_crm_2_t143_retry2_preflight_2026-10-13.json`, `backups/bale_crm_2_t143_execution2426_agent_error_precleanup_2026-10-13.json`, `backups/bale_crm_2_t143_execution2427_result_precleanup_2026-10-13.json`, and `backups/bale_crm_2_t143_execution2427_postcleanup_2026-10-13.json`.

## Historical checkpoint — T-143 initial attempt blocked before start (2026-10-12)

- **Live workflow:** `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `bad3f627-79ec-4d46-bac1-99870a143545`, updatedAt `2026-10-12T17:48:41.922Z`, 71 nodes, inactive/unpublished, triggerCount=0. Cleanup read-back: both TEMP nodes disabled, original code and route to Identify Business restored, Response Guard disconnected. T-137/T-140 CRM rules and T-139/T-143 Product Evidence rules persist.
- **T-142 / Execution 2425 — PASS WITH LIMITATIONS for coverage signaling; FAIL for full answer contract.** Synthetic product retrieval declared six matching IDs but passed five distinct rows (all visible `Price=89000`), `result_count=6`, `included_count=5`, `truncated=true`, `omitted_count=1`, `retrieval_status=partial`. Product Evidence preserved the coverage object but returned `limitations=[]` and `reason_codes=[]`; CRM asked an irrelevant brand question; Strategy/Writer marked complete and price covered. Guard added an incomplete-results disclosure and returned `answer_status=clarification_required`, `guard.status=review_required`. No price was invented for the omitted row.
- T-142 snapshots: `backups/bale_crm_2_t142_truncation_coverage_preflight_2026-10-12.json`, `backups/bale_crm_2_t142_execution2425_postcleanup_2026-10-12.json` (read back and JSON-validated).

- **T-143 — BLOCKED (no execution ID).** Product Evidence Analyst now has an `INCOMPLETE COVERAGE / TRUNCATION RULE` requiring an explicit limitation and `incomplete_coverage` reason code on partial/truncated results. The manual execution tool call was blocked before an execution ID was returned, so no T-143 result is claimed. Snapshots: `backups/bale_crm_2_t143_product_evidence_prepatch_2026-10-12.json`, `backups/bale_crm_2_t143_product_evidence_postpatch_pretest_2026-10-12.json`, and `backups/bale_crm_2_t143_execution_blocked_postcleanup_2026-10-12.json`.
- **T-141 / Execution 2424 — PASS, 12/12 checks.** Replayed the stored T-134 single-record fixture without any prompt/node changes: one `SYNTH-PROD-A3` row, Price=89000, complete/success product retrieval, currency تومان, no open customer questions. CRM `ask_now=null`, `resolved_questions=[]`; Product Evidence had no conflict code; Strategy/Writer returned «قیمت دفتر طراحی A3 برابر با 89000 تومان است.» as `complete`, `covered_requests=["price"]`, unresolved empty; Guard passed and `crm_updates.resolved_questions=[]`. This confirms the CRM and conflict-rule patches did not regress the ordinary single-record price path.
- T-141 snapshots: `backups/bale_crm_2_t141_single_record_price_preflight_2026-10-12.json` and `backups/bale_crm_2_t141_execution2424_postcleanup_2026-10-12.json` (post-cleanup JSON read-back passed).
- **T-140 / Execution 2423 — PASS, 11/11 checks.** Only `CRM Question Prioritizer.options.systemMessage` changed; exact T-138 conflicting-price fixture replayed with `customer.context.open_questions=[]`. CRM returned `ask_now=null` and `resolved_questions=[]`; Product Evidence retained `requested_field_conflict` and both Price values; Strategy/Writer left the price unresolved with `answer_status=partial` and `covered_requests=[]`; Guard `crm_updates.resolved_questions=[]`. No brand question, no false CRM resolution, no external retrieval/CRM write/send node.
- T-140 snapshots: `backups/bale_crm_2_t140_crm_question_prioritizer_prepatch_2026-10-12.json`, `backups/bale_crm_2_t140_postpatch_pretest_2026-10-12.json`, and `backups/bale_crm_2_t140_execution2423_postcleanup_2026-10-12.json` (post-cleanup JSON read-back passed).
- **T-139 / Execution 2422 — PASS WITH LIMITATIONS.** Only `Product Evidence Analyst.options.systemMessage` was patched and the exact T-138 envelope replayed (Price=89000 vs 92000, distinct IDs, same requested name, successful retrieval, no brand preference). Product Evidence preserved both IDs/values, set a specific `limitations` entry and `reason_codes=["requested_field_conflict"]`, keeping `retrieval_status="success"`. Strategy marked price unresolved and Writer/Guard returned a partial response explaining the conflict without marking price covered. However, CRM Question Prioritizer still emitted `resolved_questions=[{field_key:"price",answer_value:"89000"...}]`; Guard carried this stale value into `crm_updates.resolved_questions` while reporting `passed`. No CRM write occurred. This cross-agent CRM-update contract defect remains open.
- T-139 snapshots: `backups/bale_crm_2_t139_product_evidence_prepatch_2026-10-12.json`, `backups/bale_crm_2_t139_postpatch_pretest_2026-10-12.json`, and `backups/bale_crm_2_t139_execution2422_postcleanup_2026-10-12.json` (post-cleanup JSON read-back passed).
- **T-138 / Execution 2421 — FAIL for conflict handling.** With the T-137 prompt override active, the two distinct-ID candidates had the same name but Price=89000 vs 92000, Brand=null and explicit no-brand preference. CRM correctly returned `ask_now=null`; however, it recorded `resolved_questions=[{field_key:"price",answer_value:"89000",source:"source_records"}]`. Product Evidence emitted both values with `limitations=[]` and `reason_codes=[]`; Strategy marked complete/no unresolved; Writer/Guard returned «89,000 تومان یا 92,000 تومان» as a complete answer and Guard `passed`. No price was invented, but the requested field conflict was not represented and the response contract incorrectly treated it as covered.
- T-138 snapshots: `backups/bale_crm_2_t138_conflicting_prices_preflight_2026-10-12.json` and `backups/bale_crm_2_t138_execution2421_postcleanup_2026-10-12.json` (post-cleanup snapshot re-read and JSON-validated).
- **T-137 / Execution 2420 — PASS, 10/10 acceptance checks.** Applied one change only: appended a strict override to `CRM Question Prioritizer.options.systemMessage`, then replayed the exact T-136 synthetic envelope unchanged (two same-name candidates, IDs `SYNTH-PROD-A3` and `SYNTH-PROD-A3-B`, both `Price=89000`, `Brand=null`, explicit no-brand preference, complete retrieval). CRM returned `ask_now=null`; Strategy chose `answer` with `ask_question=null`; Writer/Guard answered `قیمت دفتر طراحی A3 برابر با 89000 تومان است.` with `covered_requests=["price"]`, no unresolved fields, no brand question, Guard `passed`. Product Evidence still reported `Size not supplied in the product record`, but it did not block the requested Price. No external retrieval or send nodes executed.
- T-137 snapshots: `backups/bale_crm_2_t137_crm_question_prioritizer_prepatch_2026-10-12.json`, `backups/bale_crm_2_t137_postpatch_pretest_2026-10-12.json`, and `backups/bale_crm_2_t137_execution2420_postcleanup_2026-10-12.json` (post-cleanup snapshot reread and JSON-validated).
- **T-136 / Execution 2419 — FAIL.** Two same-name candidates had distinct IDs (`SYNTH-PROD-A3`, `SYNTH-PROD-A3-B`), both Price=89000, Brand=null, successful/complete retrieval, and explicit no-brand preference. CRM Question Prioritizer asked brand with `reason_codes=["disambiguation_needed"]`; Product Evidence listed both source facts but no limitations/reason codes. Strategy set `objective=clarify`, Writer returned only the brand question and `unresolved_requests=["price"]`; Guard reported `passed` despite `evidence.fields=[]` and the raw unresolved key. This shows the defect is not specific to duplicate IDs or contradictory prices: the multi-candidate path suppresses an answerable factual price.
- T-136 snapshots: `backups/bale_crm_2_t136_distinct_product_ids_preflight_2026-10-12.json` and `backups/bale_crm_2_t136_execution2419_postcleanup_2026-10-12.json` (re-read and JSON-validated).
- **T-135 / Execution 2418 — FAIL for question suppression.** Replayed T-133-R1 with the same two duplicate-identity product rows, both `Price=89000`, `Inventory=4`, `Brand=null`, successful/complete retrieval, and explicit no-brand preference. Only the second row's Price changed (92000→89000). CRM Question Prioritizer still asked which brand the customer prefers; Product Evidence still returned `limitations=[]` / `reason_codes=[]`; Strategy carried the question; Writer supplied the grounded 89000 price plus the unrelated question; Guard changed status to `clarification_required` but still reported `passed`. The price itself remained source-backed and no extra amount was invented.
- T-135 snapshots: `backups/bale_crm_2_t135_consistent_duplicate_price_preflight_2026-10-12.json` and `backups/bale_crm_2_t135_execution2418_postcleanup_2026-10-12.json` (re-read, valid JSON).
- **T-129 / Execution 2410 — PASS, 11 checks.** Correct per-product price attribution and no duplicate generic `product_price` when an item-specific missing-price request already represents the missing row.
- **T-133 / Execution 2415 — FAIL; controlled retest T-133-R1 / Execution 2416 — FAIL.** Synthetic Product_ID `SYNTH-PROD-A3` had two returned source rows with Prices 89000 and 92000 and no precedence metadata. Product Evidence emitted both candidates but `limitations=[]` and `reason_codes=[]`; Strategy marked the price request `complete` with `unresolved_requests=[]`, while CRM Question Prioritizer asked about brand. In the controlled retest, only `customer.context.preferences.brand_preference` changed to “none”; the same brand question persisted. Writer/Guard returned only the unrelated brand question; in 2416, unresolved was raw `price`, and Guard still reported `passed`. No price was invented, but the conflict was not represented and the price request was not answered.
- T-133 snapshots: `backups/bale_crm_2_t133_conflicting_price_preflight_2026-10-12.json`, `backups/bale_crm_2_t133_execution2415_postcleanup_2026-10-12.json`, `backups/bale_crm_2_t133_control_r1_preflight_2026-10-12.json`, `backups/bale_crm_2_t133_control_r1_execution2416_postcleanup_2026-10-12.json`.
- **T-134 / Execution 2417 — PASS, 7/7 checks.** One synthetic source row (`SYNTH-PROD-A3`, `Price=89000`, `Inventory=4`, configured unit تومان), product retrieval `success`/complete, direct request «قیمت دفتر طراحی A3 چنده؟», customer preferences contained language only and no brand preference. CRM Question Prioritizer returned `ask_now=null`; Strategy had no question and marked complete; Writer/Guard replied «قیمت دفتر طراحی A3 89,000 تومان است.»; `covered_requests=["price"]`, unresolved empty, Guard `passed`. No real retrieval or send nodes executed; no prompts/nodes were patched.
- T-134 snapshots: `backups/bale_crm_2_t134_preflight_2026-10-12.json` and `backups/bale_crm_2_t134_execution2417_postcleanup_2026-10-12.json` (the latter re-read and JSON-validated; safety checks all true).
- **T-130-SP / Execution 2414 — PASS, 9/9 checks.** Stored synthetic T-120 single-product case: retrieval `partial`, one matching `SYNTH-PROD-A3` record with `Price=null`. Writer marked the truthful no-price reply `complete` and `price_inquiry` covered; Guard correctly normalized to `unable_to_verify`, `covered_requests=[]`, one standard unresolved `product_price`, and `guard.status=review_required`. No amount/currency was invented; no unrelated question; T-129 item-specific branch did not activate. Only answer-layer nodes ran.
- Snapshots: `backups/bale_crm_2_t129_postcleanup_verified_preT130_2026-10-12.json` (verified pretest baseline) and `backups/bale_crm_2_t130_sp_execution2414_postcleanup_2026-10-12.json` (verified post-cleanup state).
- **T-130 / Execution 2412 — PASS, 13 checks after Guard correction.** Two products with complementary missing Price/Inventory fields: known notebook price and pen inventory remained correctly attributed; only notebook Inventory and pen Price remained unresolved; no generic price/availability duplicates.
- **T-131 / Execution 2413 — PASS, 11 checks.** Exact model G2 had Price=null; similar but distinct G2 Pro had Price=45000. Answer did not assign G2 Pro's price to G2; it explicitly labeled the similar variant's price. Exact G2 price remained unresolved.
- **T-132 — READ-ONLY STRUCTURAL AUDIT; HIGH-SEVERITY DISCONNECTION FOUND.** `Request Validator` has inbound connections but no outgoing edge. `Parse Validator Output` has no incoming edge but feeds `Merge2` input 1. Parser code reads `$input.first().json.output` and validates Request Validator's action/reason. `Merge2` is `combineByPosition`, input 0 from `Merge1`, input 1 from the disconnected parser. The current graph cannot deliver the validator result to the parser, so the validation decision/merge path is likely broken. This is a confirmed graph disconnection; impact on full execution is strongly indicated but not yet live-tested end-to-end.
- **Historical repair candidate (not applied at the T-132 checkpoint; resolved in T-159):** one main connection `Request Validator` → `Parse Validator Output`. T-159 added this single edge after the synthetic branch test passed. Execution 2452 passed direct_reply/casual_message; Execution 2453 passed planner/business_request through Parser, Merge2 and If, with downstream Planner/retrieval paths isolated. Final read-back confirmed one permanent edge added, no node parameter changes, workflow inactive/unpublished, and TEMP cleanup. Full planner/retrieval end-to-end and a production entrypoint remain unverified.
- **Other structural notes:** `Edit Fields` has no inbound connection and contains a hard-coded test message; it appears to be a legacy/manual test source but is not classified conclusively. The only trigger node in this workflow is the disabled TEMP Caller Test Trigger; no normal webhook/chat/execute-workflow trigger was found. The workflow is not verified as independently triggerable/production-ready. Do not delete/reconnect these nodes blindly.
- T-132 evidence snapshot: `backups/bale_crm_2_t132_graph_audit_2026-10-12.json`. T-131 snapshots: `backups/bale_crm_2_t131_preflight_2026-10-12.json`, `backups/bale_crm_2_t131_execution2413_precleanup_2026-10-12.json`, `backups/bale_crm_2_t131_patch_postcleanup_2026-10-12.json`.
- **Architecture status (historical checkpoint, superseded):** not proven complete or insufficient. T-130-SP passed the single-product missing-price Guard regression; T-133 exposed CRM question and price-conflict defects. T-144/T-140 later addressed the CRM suppression criterion, T-139 added conflict evidence handling, T-158 tested Strategy ledger contracts, and T-159 repaired the validator/parser disconnection. Do not infer that six agents are inherently insufficient; full planner/retrieval and production entrypoint remain unverified.
- **Historical next action:** T-143 was verified by Execution 2427; T-144 later corrected CRM question suppression. See the latest checkpoint for the current T-145 step.
## USER DIRECTION OVERRIDE — answer system first; defer message sending and Sheets

- Finish validating the answer-generation system in `bale_crm 2` before resuming sender work. Do not inspect, enable, connect, or test a sender path now.
- Leave Google Sheets/Qdrant data and configuration untouched; no CRM writeback. Use synthetic answer-layer envelopes for focused tests.
- Current workflow state after T-143 blocked-attempt cleanup: version `bad3f627-79ec-4d46-bac1-99870a143545`, updatedAt `2026-10-12T17:48:41.922Z`; inactive/unpublished, 71 nodes, zero triggers; TEMP nodes disabled, original code/route restored, Response Guard disconnected; T-137/T-140 CRM overrides and T-139 Product Evidence conflict rule remain live.
- Latest results: T-124 disclosure refinement PASS; T-125 revealed a prompt-level unnecessary-question defect; T-126 full-retrieval control confirmed the trigger condition; T-127 passed after adding a service factual-query rule to CRM Question Prioritizer.
- Do not claim full coverage or assume six agents are sufficient. Distinguish prompt/node/data-contract/orchestration defects from a demonstrated architectural limitation.
- Follow `N8N_TOOL_OUTPUT_EFFICIENCY.md`: selected fields only, bounded execution output and compact read-back.

## T-096 result — Execution 2359 — PASS WITH LIMITATIONS (2026-10-11T20:51:39.538Z UTC)

- **Covered gap:** Answer System Design v0.5 acceptance matrix item 6, mixed product+service request with product retrieval success and required service retrieval error. T-095's fully successful mixed-domain baseline was reused as prior evidence, not rerun.
- **Execution 2359:** success; last node Response Guard. Static synthetic `retrieval-aggregation/1.0.0` envelope went directly to Build Answer Context. No live Sheets/CRM/Qdrant retrieval or writes.
- **Expected behavior observed:** Product_ID 1016 and source-backed price 3,200,000 تومان / inventory 5 were preserved. Service Evidence correctly remained `error` with zero candidates; Strategy and Writer marked the combined answer partial, retained unresolved service cost, and did not invent a service price or turn error into empty/unavailable. Guard disclosed service retrieval error, kept only evidence ID 1016, and set `review_required` for incomplete required retrieval.
- **Minor note:** Guard's generic disclosure also mentions booking/availability although the synthetic question asked only about service cost. No fabricated fact resulted; consider only in a separate targeted criterion if response specificity warrants it.
- **Cleanup LIVE-VERIFIED:** current version `2721a81f-863c-4688-aeb2-b7fa6e560b05`, updatedAt `2026-10-11T20:51:39.538Z`, 71 nodes, `active=false`, `activeVersionId=null`, `triggerCount=0`. Both TEMP Caller nodes disabled; input code restored to its original service-only message; TEMP input -> Identify Business restored; Response Guard remains disconnected from any send path. No publish/activation, message send, or business-data I/O/writes.
- Backup: `backups/bale_crm_2_t096_preflight_2026-10-11.json` (limited snapshot; not a full workflow export).
- Next test candidate, not yet run: **T-097**, follow-up «قیمتش؟» with explicit synthetic recent-turn reference. This is an answer-layer coverage gap distinct from T-080's query-builder test. Continue one controlled scenario per turn; never publish/send or touch Sheets in this phase.


## Historical summary — T-102 to T-118 Answer System acceptance; superseded by T-120 checkpoint

- T-102 / 2369 — diagnostic FAIL: unpunctuated product question caused an unnecessary store question and false missing-inventory issue.
- T-103 / 2370 — diagnostic FAIL: unnecessary brand clarification.
- T-104 / 2371 — PASS for tested unpunctuated Persian product request after source-fact/conjunction handling.
- T-105 / 2372 — PASS WITH LIMITATION: greeting classified direct_reply/casual_message; Request Validator output is disconnected, so no downstream reply was delivered.
- T-106 / 2373 — diagnostic FAIL for optional brand/package questions; T-106 / 2374 — PASS after factual-query policy.
- T-107 / 2375 — PASS service cost+duration with request-specific record selection.
- T-108 / 2376 — diagnostic wrong complete status; T-108 / 2377 — PASS after missing-duration Guard correction.
- T-109 / 2378 — PASS positive service availability without booking intent.
- T-110 / 2380–2382 — diagnostic Guard failures; T-110 / 2383 — PASS negative availability attribution; T-111 / 2384 — PASS positive control.
- T-112 / 2385 — PASS adversarial unsupported availability claim removed; Guard synthesized truthful missing-field disclosure and avoided a greeting fallback.
- T-113 / 2386 failed due to candidate-price leakage; 2387 duplicated/dangling clarification; 2388 passed with a single question and no candidate prices.
- T-114 / 2389 — PASS generic retail product request for A4 drawing notebook price/inventory, no automotive assumptions.
- T-115 / 2390 — runtime success but response-quality issue: empty lookup wrongly described as unavailable and asked an unnecessary brand question.
- **T-116 / 2394 — PASS.** For product status `empty` and zero records, CRM `ask_now=null`, Strategy set `unable_to_verify` with unresolved `product_availability`, Writer did not claim out-of-stock, and Guard forced exactly one no-match disclosure: «در نتایج فعلی کالایی با این مشخصات پیدا نشد؛ این نتیجه به‌تنهایی به معنی ناموجود بودن کالا در انبار نیست.» No follow-up question or duplicate caveat; Guard review_required.
- **T-117 / 2395 → 2396 — PASS after targeted Guard fix.** Execution 2395 is retained as a quality failure; 2396 passed required retrieval-error disclosure, unresolved-request handling and Guard review.
- **T-118 / 2397 — PASS.** Required product retrieval `missing_result`, zero candidates; truthful uncertainty disclosure, no out-of-stock/no-match assertion, no irrelevant brand question, `covered_requests=[]`, unresolved `product_availability`, Guard `review_required`.
- Current no-match safeguards: CRM/Strategy prohibit questions for product-only empty results; Guard suppresses all current questions, canonicalizes the final reply, clears covered_requests and preserves the unresolved product request.
- **Cleanup LIVE-VERIFIED:** workflow `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `6320cbd8-eab2-4424-aa33-6b592e615675`, updatedAt `2026-10-12T11:22:48.272Z`, 71 nodes, inactive/unpublished; TEMP callers disabled, original route restored, Response Guard disconnected.
- T-116 snapshots: pre-patch `backups/bale_crm_2_t116_canonical_empty_result_prepatch_2026-10-12.json` (commit `23136cfbc7ab27180a42af2646cb804db2042db3`); post-patch/pretest `backups/bale_crm_2_t116_canonical_empty_result_postpatch_pretest_2026-10-12.json` (commit `0c0057725a10ff6e4934958b1a1f300492303722`); pre-cleanup accepted run `backups/bale_crm_2_t116_execution2394_precleanup_2026-10-12.json` (commit `a0f999ffd36333f8a2f2901bbebf74d3518f887b`).
- **Next:** verify error-versus-empty language in T-117. Answer System remains incomplete; Product Indexer, Google Sheets and sender workflow remain out of scope.

## Latest continuation — Groq exact-model smoke passed; send-path access is next (2026-10-11T20:19:34.445Z UTC)

- Execution 2358: synthetic smoke passed with Customer State branch temporarily set to `openai/gpt-oss-120b`, matching main workflow. All six branches returned `OK`; no Sheets or message path. Original 20B model was restored and read back; smoke workflow is inactive/unpublished, 14 nodes.
- Execution 2357 remains T-095 PASS WITH LIMITATIONS: mocked mixed-domain response path reached Response Guard; evidence IDs, coverage, configured تومان prices, no immediate CRM question, and Guard passed.
- Main workflow live-confirmed after cleanup: `bale_crm 2`, version `c5edfa2b-384f-4408-aa6e-3a336dc938d5`, 71 nodes, inactive/unpublished, TEMP caller nodes disabled, Response Guard disconnected.
- User scope: do not touch Sheets until response and send paths have been tested. Existing `bale_crm` sender workflow (ID `AmF6qbmcUcx46BqE`) is inaccessible via MCP (`availableInMCP=false`). Next step: user enables MCP access on its workflow card/settings without activating/publishing, then inspect actual sender and test with mock/test destination. No guessed endpoints and no real messages.


## Latest state — T-095 answer-path projection regression passed with limitations (2026-10-11T20:14:56.959Z UTC)

- User scope: Google Sheets remain untouched until answer-path and message-send-path tests are complete.
- Execution 2355: isolated Groq synthetic precheck passed; all six branches returned `OK`. The Customer State smoke branch uses 20B while the main Customer State node is configured for 120B; prior main error was a TLS/network disconnect before secure connection, not an explicit authentication response.
- Execution 2356 was a test-harness error because it bypassed `Build Answer Context`. This attempt was not accepted and the temporary route was restored before revising the harness.
- Execution 2357 — **PASS WITH LIMITATIONS** for T-095 mocked mixed-domain answer-path projection: saved Retrieval Aggregation output from successful run 2321 was passed to `Build Answer Context`, so no live Sheets, CRM or Qdrant lookup ran. Real agents, strategy, writer and Guard all completed. Product record 1016 / complete 1-of-1; services 2001 and 2002 / complete 2-of-2; configured currency remained تومان; answer_status=complete; no unresolved requests; `ask_now=null`; battery-brand question was deferred; Guard status=passed. Product CURRENT REQUEST retained message and requested_domains but only the product task; serialized request decreased from 865 to 442 characters (character proxy, not token count).
- **Post-test live read-back:** workflow `bale_crm 2` ID `5JoiNHqrA5YFLnYS`, versionId `c5edfa2b-384f-4408-aa6e-3a336dc938d5`, 71 nodes, inactive/unpublished, activeVersionId=null, triggerCount=0. TEMP Caller Test Trigger/Input both disabled; input code restored to service-only request; original connection to Identify Business restored. Response Guard has no outgoing/send connection. No messages sent and no Sheet/business-data writes.
- Next: enable MCP access on the existing `bale_crm` workflow (without activating/publishing), inspect its actual sender, and test with a mock/test destination. Only revisit Sheets after the send-path test.

## Outbound-send path blocker — 2026-10-11T20:17:08.114Z UTC

- `bale_crm 2` (the tested answer workflow) has no send node and `Response Guard` has no outgoing connection. Keep it inactive/unpublished.
- Existing `bale_crm` workflow ID `AmF6qbmcUcx46BqE` is listed but `availableInMCP=false`; its detail-read was rejected until MCP access is enabled on its workflow card/settings. It remains inactive; no activation/publish action was made.
- No native Bale send node appeared in node search; generic HTTP Request is available, but no endpoint or credential is known safely. No messages sent.
- Next required step: user enables MCP access on the existing `bale_crm` workflow (without publishing/activating); then inspect the existing sender and conduct a mock/test-destination send test. Google Sheets remain deferred.

## Historical checkpoint before executions 2355/2357 — 2026-10-11T18:39:54.117Z UTC

- **LIVE_VERIFIED:** Product Evidence Analyst CURRENT REQUEST projection remains applied. Main workflow `bale_crm 2` (ID `5JoiNHqrA5YFLnYS`) has current versionId `9e1a96dd-7c17-4ccf-8f6b-9ebfa791ff09`; it remains inactive/unpublished (`active=false`, `activeVersionId=null`, `triggerCount=0`), with 71 nodes.
- **EXECUTION_VERIFIED — Execution 2349:** `error`, `2026-10-11T17:42:36.316Z`–`2026-10-11T17:43:58.834Z`; `Groq - Customer State [GPT-OSS-120B]` / `Customer State & Style Analyst` failed with `Connection error.` before Product Evidence Analyst or Response Guard.
- **EXECUTION_VERIFIED — Execution 2354:** `error`, `2026-10-11T18:36:00.819Z`–`2026-10-11T18:36:28.842Z`; `Load Business Profile` failed with `The connection to the server was closed unexpectedly, perhaps it is offline.` before Product Evidence Analyst or Response Guard.
- **OFFLINE STRUCTURAL CHECK:** existing `Build Answer Context` input from Execution 2349 had two request tasks (product + service). Applying the exact projection logic to that saved payload retains `message`, `requested_domains=["product","service"]`, and one product task (domain/role/type/mission/filters), omitting the service task. Serialized request projection decreased from 798 to 386 characters. This is an offline evaluation of existing data, not an invocation of Product Evidence Analyst and not a regression PASS.
- **Credential diagnosis limit:** a read-only credential inventory found Google Sheets and Groq credential records, but the workflow details do not expose a reliable mapping from these nodes to exact credential IDs, and the tools available here do not confirm credential authentication/connectivity. No credentials were modified.
- **Result:** T-095 remains **BLOCKED/INCONCLUSIVE** — there is evidence the expression performs the intended structural projection, but no successful live run reached Product Evidence Analyst or Response Guard. Do not call it PASS/FAIL and do not start a third workflow execution before independently verifying the upstream connections.
- **LIVE_VERIFIED restoration:** TEMP Caller Test Trigger and TEMP Caller Test Input are both `disabled=true`; TEMP input is restored to the service-only request `تعویض روغن موتور برای پژو 206`. Response Guard has no outgoing connection. Workflow inactive/unpublished.
- **Next:** use the n8n UI to verify the exact Google Sheets credential used by Load Business Profile and Groq credential used by Customer State are correctly attached and healthy; do not change credentials blindly. Once both upstream connections are confirmed stable, resume the same T-095 scenario once and check the live Product Evidence output.
- No activation, outbound message, or deliberate CRM/Google Sheets/Qdrant write occurred as part of this audit.
> نقطهٔ ادامهٔ مشترک برای هر چت. این checkpoint وضعیت را تا آخرین read-back تأییدشده نشان می‌دهد و وضعیت پس از timeout را قطعی جلوه نمی‌دهد.

- Last update: 2026-10-11T17:44:13.823Z UTC.
- Canonical repo: https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory
- Phase: **T-091/T-092 exact-code source gap and Guard behavior are closed within source limits; T-093/T-094 regressions passed. T-095 role-specific input audit has a concrete projection redundancy, but the last n8n update outcome needs live read-back before testing.**
- Closed exact-code source result: Google Sheet `product` has 20 rows and only headers `Product_ID, Name, Category, Price, Inventory, Brand, Car, Description`. Product_ID 1016 is “باتری 55 آمپر”, Price=3200000, Inventory=5, Brand=سپاهان, Car=پژو 206, Description=“باتری 55 آمپر مناسب پژو 206”. No SKU/Product_Code/Model_Code source field exists.
- Exact-code response regression: Execution 2346 accepted. P-206-55 was not attributed to Product_ID 1016; similar candidate was labeled separately; price and inventory appear once; response stays `partial/review_required`.
- Latest mixed-domain baseline for T-095: Execution 2321 succeeded through Response Guard (2026-10-11T16:23:21.353Z–16:25:09.089Z). All six Answer System agents and Guard succeeded.
- T-095 audit report: `backups/bale_crm_2_t095_projection_audit_2026-10-11.json`. Baseline sizes are character-count proxies, not actual token use: Customer State 5,142 combined; CRM Question Prioritizer 6,096; Product Evidence 4,548; Service Evidence 4,828; Response Strategy 8,124; Response Writer 10,959.
- Concrete redundancy: Product Evidence Analyst and Service Evidence Analyst both receive all task details from the entire request object, including the opposite domain's task. Planned first change: narrow only Product Evidence Analyst's CURRENT REQUEST projection to current message + requested domains + product tasks (domain/role/type/mission/filters). Product status/records/customer preferences and the system prompt must stay unchanged.
- Pre-change sanitized snapshot committed: `backups/bale_crm_2_t095_pre_product_evidence_projection_2026-10-11.json`, commit `6e0c69d693a710f6bb7849ce26e12b62ec8658da`, captured from workflow version `629926f7-2822-44bf-8270-9d2f4c8b0730`.
- **Unconfirmed live-operation state:** the tool call attempting the one-field Product Evidence prompt update timed out before returning its validation/update/read-back result. Subsequent read-only n8n calls returned connection failure. Therefore the exact current workflow version and whether that one property changed are **not currently verified after the attempt**. No post-attempt test was started. Do not assume success or retry the write until read-back is available.
- Last confirmed pre-attempt live state: main workflow `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`, versionId `629926f7-2822-44bf-8270-9d2f4c8b0730`, 71 nodes, inactive/unpublished, no production triggers, TEMP caller nodes disabled, Response Guard disconnected.
- Immediate next action: reconnect to n8n, read current version and Product Evidence Analyst text, compare against the pre-change snapshot, then either validate/apply the single projection change if unchanged or verify the intended new text if already applied. Only then run one mixed-domain regression and verify evidence, coverage/status, Toman, CRM question semantics, and Guard.
- T-088 currency propagation, T-089 product-only, T-090 vehicle-filter normalization, and T-091–T-094 tests remain closed within their recorded scopes; do not rerun them without contradictory evidence.
- Safety constraints: keep workflow inactive/unpublished; no outbound message; no Google Sheets/Qdrant/CRM writes; no Product Indexer inline Gemini key or Qdrant auth/network/TLS changes. Preserve evidence, retrieval coverage/status, configured price currency, customer active cases/open questions, and approved `ask_now`.
- References: `NEXT_ACTION.md`, `TEST_INDEX.md`, `SESSION_COORDINATION.md`, `SESSION_LOG.md`.

## آخرین تست‌های بسته‌شده

- **T-082 / Execution 2223 — PASS:** تجمیع هم‌زمان product و service؛ Product_ID 1004/1005 و Service_ID 2001/2002؛ هر دو status=success، `retrieval.status=complete` و `required_retrieval_complete=true`. شمارش خام پس از اصلاح mirror double-count درست است (۲ برای هر دامنه).
- **T-082 / Execution 2218 — initial run:** منطق آرایه‌ها و وضعیت درست بود اما مقدار `raw_result_count` در اثر دریافت دوبارهٔ همان آیتم از Merge دوبرابر شده بود؛ اصلاح شد و Execution 2223 به‌عنوان rerun پذیرفته شد.
- **T-083 / Execution 2228 — PASS:** فیلتر دقیق برند ساختگی، صفر نتیجهٔ معتبر؛ product status=empty، count=0، بدون issue.
- **T-084 / Execution 2231 — PASS:** خطای کنترل‌شدهٔ «Workflow does not exist» در Product Lookup به‌جای متوقف‌کردن workflow به aggregator رسید؛ product status=error، کلی status=failed، `required_retrieval_complete=false` و issue از نوع `lookup_error`. Workflow execution خودش success بود تا diagnostics قابل خواندن بماند. شناسهٔ زیرworkflow بلافاصله restore شد.
- **T-081 / Execution 2215 — PASS:** direct Product Query Builder regression؛ Product_ID 1004 رتبهٔ اول.

## قرارداد تجمیع و رفتار

- یک خروجی با envelope پایدار `request`, `business`, `customer`, `retrieval`, `knowledge` ساخته می‌شود.
- آرایه‌های داده فقط در `knowledge.<domain>` هستند؛ `retrieval.domains.<domain>` فقط وضعیت، task/search metadata، شمارنده و خطا را نگه می‌دارد.
- وضعیت domain می‌تواند `not_requested`, `success`, `empty`, `error`, `missing_result`, `partial`, یا `unexpected_result` باشد؛ empty با error/missing یکی نیست.
- شش Execute Workflow lookup call برای ادامه‌دادن روی error و خروجی‌دادن هنگام نبود item پیکربندی شده‌اند. مسیر خطا به‌صورت کنترل‌شده روی Product Lookup واقعاً تست شده؛ پنج call دیگر جداگانه با خطای تزریقی تست نشده‌اند.
- رکوردهای تکراری از payload نهایی حذف می‌شوند؛ شمارش raw از تکرار همان execution item که صرفاً از Merge دوباره دیده می‌شود دوباره افزایش نمی‌یابد.
- Relation filter از business config می‌آید؛ اگر match پیکربندی‌شده پیدا نشود، safeguard قدیمی نتایج خدمات را یک‌باره حذف نمی‌کند.

## سلامت پایه و محدودیت‌ها

- Product coverage: PASS برای IDs 1001–1020 در snapshot خوانده‌شده.
- Service source/Qdrant parity: PASS برای IDs 2001–2050 در snapshot Execution 2101/2102.
- Semantic ranking روی smoke set: PASS برای رتبهٔ هدف در queryهای آزموده‌شده؛ specificity بدون فیلتر PARTIAL.
- Relation rules: PASS روی سه مثال؛ generic support برای domainهای آینده اثبات نشده.
- Product follow-up + direct query: PASS برای نمونه‌های ثبت‌شده، نه تمام follow-upها.
- Token savings فقط با character-count proxy سنجیده شده، نه token count دقیق.
- CRM-assisted با تاریخچهٔ واقعی مشتری DEFERRED؛ `technical_specs` خارج از محدودهٔ فعال است.
- هشدار غیرمسدودکنندهٔ disconnected `Edit Fields` همچنان وجود دارد؛ در این مرحله تغییر نکرد.



## Answer System checkpoint — Draft v0.1 recorded
- Updated: 2026-10-11T06:39:21.249Z UTC; local 2026-10-11T09:39:21.249+03:00 Europe/Helsinki.
- Phase: Answer System goals and architecture documented; implementation has not yet changed n8n.
- Design file: `ANSWER_SYSTEM_DESIGN.md` v0.1. It specifies factual grounding, all-question coverage, correct handling of success/empty/error/partial/missing, generic business configuration, context projections, token measurement, a bounded acceptance suite, and staged implementation.
- Retrieval baseline is already closed to its documented bounds: T-082/2223 multi-domain aggregation PASS; T-083/2228 empty-result handling PASS; T-084/2231 controlled lookup-error reporting PASS. Product IDs 1001–1020 and service IDs 2001–2050 parity are documented; do not re-run them without contradictory evidence.
- Prior context optimization: Task Generator fixed-case combined character proxy 5403→4662 (−13.7%); Product Query Builder systemMessage 2233→1445 (−35.3%) with target rank #1 in Execution 2212. These are character proxies, not exact token usage.
- User constraints: current Qdrant semantic limits accepted; structured SQL improvements are future scope. `technical_specs` is future scope. Real-history CRM Lookup validation is deferred until real CRM history data is ready. Give each AI node enough task-relevant input without passing unrelated full payloads or deleting useful context.
- Preflight now verified live: workflow versionId=3283a019-01b6-4264-b67a-12f5823058ed, updatedAt=2026-10-11T06:14:36.275Z, 50 nodes, active=false, activeVersionId=null; sanitized backup `backups/bale_crm_2_retrieval_aggregation_v1_2026-10-11.json` has the same versionId and node_count=50 (GitHub blob SHA 369ac2ba484cfd5e69236b2c12af87d61311b4eb). No workflow write occurred. Next: add and test only deterministic answer-context projection in the inactive draft before adding the first Answer Agent. No publish, outbound send, or business-data writes.
- Resume rule: if interrupted, continue from this checkpoint and `NEXT_ACTION.md`; do not re-audit retrieval or recreate its aggregator.

## Guardrails

- Workflow غیرفعال و منتشرنشده بماند؛ طراحی پاسخ‌گو آغاز شده، اما هنوز نود پاسخ‌گو ساخته نشده است.
- هر پیاده‌سازی فقط در draft و پس از read-back نسخهٔ زنده و snapshot sanitized انجام شود؛ هر بار یک تغییر، یک تست.
- هیچ پیام واقعی Bale ارسال نشود و هیچ write به Google Sheets/Qdrant/CRM جز با برنامهٔ مشخص و تأییدشده انجام نشود.
- CRM واقعی، technical_specs و SQL در محدودهٔ این گام نیستند.


## Latest checkpoint — CRM-aware multi-agent response scaffold (2026-10-11)
- Live workflow read-back: `bale_crm 2`, ID=`5JoiNHqrA5YFLnYS`, versionId=`40169ac5-1944-4d4c-8f02-ddc4f1e9da02`, **71 nodes**, `active=false`, `activeVersionId=null`, `triggerCount=0`.
- Added deterministic `Build Answer Context` after `Knowledge Builder`, 6 named Agent nodes, 6 named Groq Chat Model nodes, conditional product/service analysis branches, a 4-input parallel-analyses merge, deterministic context-builder nodes and deterministic `Response Guard`.
- Parallel analysis roles: Customer State & Style; CRM Question Prioritizer; Product Evidence (runs only when product requested); Service Evidence (runs only when service requested). Then Response Strategy Agent and one Response Writer Agent.
- All 21 new node configurations passed `validate_node_config`. Main graph connections were read back and matched the expected topology. No node execution has been run.
- **Credentials pending:** all six new Groq Chat Model nodes have no credential assigned. Wait for user-side credential setup before any execution; API secrets must be entered in n8n Credentials, not pasted in chat.
- No Send/Bale connection. No workflow publication/activation, no external message sent, and no Google Sheets/Qdrant/CRM writes.
- CRM Question Prioritizer proposes at most one material current question, recognizes direct answers to open questions and emits structured update candidates. These are not yet written back to the customer sheet; sheet writeback needs a schema-aware follow-on step.
- Survey/satisfaction collection and proactive follow-up/lifecycle automation explicitly remain a later separate phase.
- Snapshot: `backups/bale_crm_2_answer_agents_scaffold_2026-10-11.json` (sanitized; no credentials/execution history; not guaranteed importable).
- Next action: user configures Groq credentials for the named model nodes; then verify model availability and run a controlled draft-only test. Do not publish or send.

 
## Corrected live checkpoint — 2026-10-11 (supersedes stale workflow pointer)
- Main workflow `bale_crm 2` now read back as versionId=`c1b1416a-b68c-4009-bdf0-1848a0bf1102`, 71 nodes, inactive, `activeVersionId=null`, zero triggers. The previous read had 49 nodes, did not contain the Answer System, used the old 5,923-character Knowledge Builder, and had both TEMP test nodes enabled. That state was backed up to `backups/bale_crm_2_live_pre_recovery_49nodes_2026-10-11.json`, then restored from the prior verified scaffold snapshot. Current read-back confirms the retrieval aggregation contract, Enforce Configured Relation Filters, all six Agent nodes, all six Groq model nodes and both TEMP nodes disabled.
- Schema validation: all 21 answer-scaffold/model/guard node configs pass. The main workflow remains inactive/unpublished and no Response Guard -> Send connection exists. Groq model credentials are still absent; no Answer Agent runtime test was executed. T-085 remains unrun.
- Product Indexer draft is versionId=`03fdb420-b7e7-425f-a3ea-3256cfdb0a4c`, active=true, activeVersionId=`38f32a65-5c5e-456c-b565-893d197fc7e6`, 15 draft nodes, 3 webhook triggers. The active and draft versions differ in four node parameters: Default Data Loader1, HTTP Qdrant1, Product Search Webhook and Service Search Webhook. Do not assume the draft's recent changes are serving production.
- Added two draft-only validation nodes so the product-search and service-search webhook routes accept only `mode=search`; schema validation passed. Because the workflow's published version remains unchanged and active, these guards are not yet in production. No publish/activation occurred.
- Product Lookup and Service Lookup explicitly call `/webhook/product-search` and `/webhook/service-search`; these are live dependencies and must not be deleted as test inputs. The extra UUID webhook has no caller reference among workflows available to MCP, but an external ingestion client is not ruled out, so it was not disabled.
- Important security finding: the active Product Indexer has no authentication configured on its three webhook nodes. A recorded production webhook request carried a Tailscale Funnel marker. The loader chooses `index` by default if neither mode nor operation is specified, and both search and index routes share the same loader/switch; therefore the public search endpoints must be protected from indexing requests before the guarded draft is published. The UUID indexing webhook also needs authentication or an explicit decision to disable it.
- Important security finding: the `HTTP Gemini` node stores an inline `x-goog-api-key` value in its parameters. Do not copy it to other locations or paste it in chat; revoke/rotate it in Google AI Studio / Google Cloud and replace the inline key with a protected credential-based setup. The secret is not included in the snapshot.
- Qdrant is accessed using HTTP REST on `host.docker.internal:6333`; HTTP REST itself is supported, but requests currently contain no Qdrant authentication header. Verify Qdrant binds only to a trusted/private interface and is not publicly reachable. For multi-host/production access, configure authentication and TLS as recommended by Qdrant.
- Product Indexer audit backup: `backups/product_indexer_draft_search_guards_2026-10-11.json` (current draft plus active-version graph, secrets redacted).


## Latest checkpoint — Groq credentials and model choice (2026-10-11T12:50:30Z)
- Live read-back after model routing: main workflow versionId=`990155a5-a9bd-495a-9122-b4c09ba9ab77`, 71 nodes, inactive/unpublished, no active version or production triggers.
- Six named Groq credential assignments were applied to the six matching model nodes. Separate credential smoke workflow `lTrzpy8mTuNLvcxP`, execution 2234, independently verified all six exact credentials against their chosen model IDs; all six returned exactly `OK`.
- Model comparison workflow `vmGkabR135pTgfPi`: execution 2232 showed correct CRM routing and fact boundaries for GPT-OSS-20B/120B, but Qwen hit 429 due the 1000-token output reservation. Execution 2233 reduced the cap to 250 so all three returned outputs; this truncated GPT-OSS results and is not suitable for a fair speed ranking. Model routing decision is practical and provisional: GPT-OSS-120B for CRM prioritization, product evidence, strategy and writing; GPT-OSS-20B for customer-state/style and service evidence.
- T-085 is marked PASS WITH LIMITATIONS for dedicated credential availability and benchmark smoke coverage; T-086 is the next new logical test: controlled main-draft integration only.
- The temporary benchmark and credential smoke workflows remain inactive/manual-only. No user-facing sends, production activation, or business-data writes were performed.
- User specifically instructed not to change the Gemini key and Qdrant security/configuration; these remain untouched.


## Latest checkpoint — T-086 Answer System integration and grounding fixes (2026-10-11T13:20:30Z)
- Main live read-back: versionId=`0a629870-85a9-4a0c-931b-6a2e44b8c975`, 71 nodes, inactive/unpublished, activeVersionId=null, triggerCount=0.
- Current main-draft model routing read back as all six nodes = `openai/gpt-oss-120b`; all six roles remain wired to their matching Agent. No Qwen in main.
- Execution 2235 (service-only) passed through Guard but exposed ungrounded claims about high quality and preference for 5W30. Fixed downstream prompts/guard rules.
- Execution 2238 (product + service) passed through Guard but exposed inaccurate Service Evidence status=partial despite full coverage, invented currency “ریال”, and a current question copied from deferred candidates. Fixed the evidence status rule; deterministic writer context now passes only the exact `ask_now` question; Writer/Guard prohibit ungrounded comparisons and currency guesses.
- Execution 2249 (service-only after first fixes): Service Evidence returned success 2/2 and writer emitted prices with explicit unknown currency, with no unsupported grade recommendation.
- Execution 2252 (product + service after final fixes) success, final node Response Guard. Product 1016 / price 3,200,000 / inventory 5; Services 2001 and 2002 / price 250,000 / 30 minutes / explicit availability / grades 5W30 and 10W40. Both domain retrievals completed, all answer roles executed, and evidence IDs matched. Since no currency unit exists in source/config, Guard correctly set answer_status=partial, guard.status=review_required, diagnostic currency_unit_unspecified_in_source. This is a safe limitation, not a guessed currency.
- Source and configuration were only read; no business rows changed. No outbound message, workflow publish/activation, Sheet/Qdrant/CRM write. TEMP caller nodes were disabled and input restored after the tests.
- Backups:
  - `backups/bale_crm_2_t086_pre_fixes_2026-10-11.json` — pre-fix (version `e3610279-f009-45d0-825a-21a440f711b5`).
  - `backups/bale_crm_2_t086_after_evidence_fix_2026-10-11.json` — after service-status fix, before final deterministic writer/guard amendments.
  - `backups/bale_crm_2_t086_final_2026-10-11.json` — final live draft snapshot (version `0a629870-85a9-4a0c-931b-6a2e44b8c975`), sanitized and not guaranteed importable.
- Next logical test: T-087, resolve official currency-unit configuration (ask user/business owner; do not assume), then verify price formatting and edge cases for ask_now null, no stock, empty/error/partial retrieval.


## Latest checkpoint — T-088 currency propagation (supersedes earlier T-087 currency blocker)
- Updated: 2026-10-11T15:42:38.699Z.
- Test verdict: **PASS WITH LIMITATIONS for the currency path**. Execution 2287 succeeded through Response Guard after the initial acceptance failure in Execution 2282 exposed two missing currency-propagation points.
- Current main workflow: `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`, versionId `c68f8bff-dcc9-42b4-a5cf-957eab3939ec`, 71 nodes, `active=false`, `activeVersionId=null`, `triggerCount=0`.
- Currency: business `A001` is temporarily configured to use `تومان`. An explicit `row.price_currency_unit` value takes precedence. This fallback is scoped only to A001; other businesses are not defaulted to Toman. No Google Sheet was changed.
- Verified propagation path: Build Business Profile → Knowledge Builder → Build Answer Context → Build Response Planning Context → Build Response Writer Context → Response Guard. On Execution 2287, the product price 3,200,000 and service price 250,000 were emitted as `3,200,000 تومان` and `250,000 تومان`. No currency-unresolved diagnostic remained and Guard status was `passed`.
- Output status was `clarification_required` because the CRM prioritizer approved one question about a previous oil complaint; it was not a currency failure. The retrieved battery record did not contain exact model code `P-206-55`, and the answer disclosed that limitation.
- Execution 2282 is retained as a failed acceptance attempt even though n8n itself returned success: writer context lacked the unit and Guard still marked currency unresolved. Two fixes were applied and the scenario was rerun as 2287.
- Final live safety state: 71 nodes; workflow inactive/unpublished; no production triggers; TEMP caller trigger/input disabled and input code restored; Response Guard has no outgoing connection. No Google Sheets/Qdrant/CRM writes and no outbound message occurred. Product Indexer Gemini key and Qdrant auth/network/TLS were unchanged.
- Snapshots/reports: `backups/bale_crm_2_pre_t088_currency_2026-10-11.json`, `backups/bale_crm_2_t088_currency_final_2026-10-11.json`, and `backups/bale_crm_2_t088_currency_test_2026-10-11.json`.
- Next action: **T-089 — live draft-only product-only and service-only acceptance tests**, then summarize any remaining blockers before discussing activation.


## Latest checkpoint — T-089/T-090 single-domain acceptance and filter-key normalization
- Updated: 2026-10-11T15:56:38.622Z.
- T-089 product-only Execution 2292 passed: Product_ID 1016, battery 55Ah for Peugeot 206, Price 3,200,000, Inventory 5; answer used 3,200,000 تومان, and Guard passed.
- T-089 service-only Executions 2295/2298 exposed that the final answer was correct but raw service lookup returned IDs 2001–2005 across Peugeot 206, Peugeot 207, Peugeot 405 and Samand. Task Generator emitted filter keys with mixed casing (Category, Car, Related_Product). The previous relation normalizer added some lowercase keys, but Build Final Tasks later dropped unsupported mixed-case keys and lost the car constraint.
- Fix in Enforce Configured Relation Filters: case-insensitive filter key canonicalization against the exact aliases configured per domain. Conflicting duplicate aliases now throw explicitly rather than silently choosing a value.
- T-090 Execution 2301 passed: normalized service filters retained category=تعویض و سرویس, car=پژو 206, related_product=روغن موتور; Service Lookup returned exactly two records, IDs 2001 and 2002, both for Peugeot 206. Answer: 250,000 تومان, 30 minutes, two grades 5W30/10W40 available; Response Guard status passed and evidence fields included Availability.
- T-089/T-090 structured report: backups/bale_crm_2_t089_t090_acceptance_2026-10-11.json.
- Final sanitized snapshot after cleanup: backups/bale_crm_2_t090_filter_normalization_final_2026-10-11.json.
- Final live workflow: bale_crm 2, versionId 01b2ab6a-0967-45e1-a712-7fa63cdce5f6, 71 nodes, inactive/unpublished, no production triggers; TEMP caller nodes disabled, input restored, Response Guard disconnected. No Sheets/Qdrant/CRM writes, no outgoing customer messages, no publish/activation.
- Currency remains a temporary pilot fallback only for business A001; explicit row.price_currency_unit takes precedence. No business configuration sheet was edited.
- Remaining issue: Product_ID 1016 does not provide exact source evidence for code P-206-55. Next action is T-091, tracing that code through the source row, indexer metadata, and lookup output without inventing an alias.


## Latest checkpoint — T-091 through T-094 (supersedes the T-090 next-action pointer)
- Updated: 2026-10-11T16:29:00.090Z.
- T-091 source audit: live read-only Google Sheets execution 2304 returned 20 product rows. Headers are Product_ID, Name, Category, Price, Inventory, Brand, Car, Description. Product_ID 1016 is “باتری 55 آمپر”, Price=3200000, Inventory=5, Brand=سپاهان, Car=پژو 206, Description=“باتری 55 آمپر مناسب پژو 206”. There is no SKU/Product_Code/Model_Code column.
- The active Product Indexer payload carries only Product_ID, Name, Category, Price, Inventory, Description, Brand, Car; no exact-code metadata. The query for P-206-55 was preserved upstream; returned record 1016 is a semantic match, not proof of that code.
- T-092 Execution 2314: when explicit identifier P-206-55 was absent from source, Guard rewrote unsupported exact-match wording to the actual candidate record, marked answer partial, recorded unresolved product_identifier, set clarification_required=true and guard review_required, and downgraded the associated CRM memory candidate to mentioned.
- T-093 Execution 2317 PASS: normal battery query without explicit code returned 3,200,000 تومان and inventory 5; answer complete and Guard passed.
- T-094 Execution 2321 PASS: product lookup returned Product_ID 1016 for Peugeot 206; service lookup returned only Service_IDs 2002 and 2001 for the same car. Final answer used 3,200,000 تومان, 250,000 تومان, duration 30 minutes and source-backed availability/specifications. Guard passed, no unresolved request.
- Do not invent a value for P-206-55; source/index schema lacks an authoritative exact-code field.
- Currency pilot remains A001 → تومان, with explicit row.price_currency_unit taking precedence. No Google Sheet has been modified.
- Final sanitized snapshot: backups/bale_crm_2_t093_identifier_guard_final_2026-10-11.json; structured report: backups/bale_crm_2_t091_t094_source_and_guard_acceptance_2026-10-11.json.
- Final live workflow: bale_crm 2, versionId ae943831-65da-4f32-b73a-312554b8c61c, 71 nodes, inactive/unpublished, no production triggers; caller test nodes disabled/input restored, temporary source probes removed/archived, Response Guard disconnected. No Sheets/Qdrant/CRM writes or outgoing messages.
- Next: T-095 audit each Answer System agent’s input projection and character volume from execution 2321; reduce only demonstrably irrelevant context while preserving evidence.


## Latest checkpoint — T-091/T-092 closed; T-095 next
- recorded_at_utc: 2026-10-11T16:52:05.585Z.
- recorded_at_local: 2026-10-11T19:52:05.585+03:00 Europe/Helsinki.
- T-091 direct source audit Execution 2304 confirmed no SKU/Product_Code/Model_Code field in the 20-row Product sheet. Product_ID 1016’s actual record is battery 55Ah for Peugeot 206, price 3,200,000 تومان, inventory 5, brand Sepahan.
- T-092 exact-code Guard final regression Execution 2346: query explicitly requested P-206-55; Qdrant semantically returned Product_ID 1016 without a code. Final answer labeled it as a similar catalog record, preserved greeting, showed price/inventory once, disclosed exact-code absence, answer_status=partial, guard=review_required, unresolved product_identifier. Do not claim an exact match.
- Intermediate regression trail remains in SESSION_LOG.md: 2326 had duplicated price/stock; 2329 fixed duplication but had greeting/punctuation issue; 2343 corrected separation but lost greeting; 2346 fixed both and passed acceptance.
- T-094 mixed product+service reruns Execution 2330 and 2337 passed: battery price/stock and Peugeot 206 oil-change price, duration and availability remained correctly grounded; Guard passed.
- Final live safety read-back: workflow versionId `629926f7-2822-44bf-8270-9d2f4c8b0730`, 71 nodes, inactive/unpublished, no production triggers. TEMP caller trigger/input disabled; input restored to `تعویض روغن موتور برای پژو 206`; temporary source probe nodes removed/archived; Response Guard disconnected. No Sheets/Qdrant/CRM writes, no outbound messages, no activation.
- Backup immediately before cleanup: `backups/bale_crm_2_t091_final_pre_cleanup_2026-10-11.json`; last Guard-code backup: `backups/bale_crm_2_t091_pre_guard_greeting_2026-10-11.json`.
- Next: T-095 audit role-specific input projections and rendered input character counts from Execution 2321. Character count is a proxy, not exact token usage.


- Recovered the exact 20-position header list from the supplied read-only `Pasted text(2).txt` audit: the report records 20 columns, 1 data row, zero blank/duplicate headers. This audit artifact is dated 2026-10-22; it is the latest exact header evidence currently in Library, not a fresh 2026-10-30 live Sheet read.
- Physical positions: A `business_id`; B `business_name`; C `business_type`; D `business_category`; E `business_summary`; F `business_areas`; G `business_goals`; H `supported_domains`; I `response_tone`; J `greeting_enabled`; K `emoji_enabled`; L `offer_help`; M `domain_configs`; N `field_mappings`; O `relation_rules`; P `indexer_configs`; Q `data_sources`; R `config_version`; S `config_status`; T `config_updated_at`.
- Supported map: tenant ID candidate, profile fields, domains, tone/behavior flags, nested domain/mapping/relation/indexer/source containers, version, status and timestamp.
- No standalone `currency_code`, `currency_unit`, `price_currency_unit`, or `is_active` header appears in the recovered list. `domain_configs` may contain currency/price-unit metadata, but its actual row value is not in the header-only audit. Do not invent a nested key. The T-430 synthetic resolver's currency/unit requirement therefore remains physically unproven.
- `config_status` is the physical lifecycle-status candidate; its current value and active-row uniqueness need a fresh read. `business_id` exists in the config table, but trusted inbound Business_ID provenance is still unresolved. Original Customer_State/CRM_Final headers lack Business_ID, Channel, Channel_Account_ID and canonical Customer_ID; TEST/V2 identity maps remain fixtures only.
- `Business Profile` remains protected legacy Key/Value source with usage unresolved; inspected main path reads Business_Config_Master.
- Spec 89 records the physical map, unsupported flat fields, Indexer closure boundary and next actions.
- **Next:** obtain/read only the current 20-column Business_Config_Master export plus its single config row; verify header parity, inspect nested `domain_configs`/`data_sources` and `config_status` without writes, then resolve trusted Business_ID/identity ownership. No new tabs or workflow edits.

---

## Product Indexer implementation finalization — implementation closed; one read-after-write proof remains (2026-10-30)

- This is a user-resumed, scoped Product Indexer review. It does not supersede the owner-prioritized Phase 1 P4 Business_Config_Master mapping action.
- Fresh read-only live read: Product Indexer `HWl3w4iMas70Owsq`, 13 nodes, active and published at `9c2e7a59-cdc4-4436-a174-5b5c33d69055`; `updatedAt=2026-10-29T03:09:52.260Z`.
- Confirmed source route: Google Sheet On Edit → Apps Script sends the complete changed product row → Tailscale Funnel → original POST UUID Webhook `041989bd-549c-4673-a845-88b9c12f4a87` → Validate Product Ingestion Webhook → Loader → Gemini embedding/Merge → Switch index output → Qdrant upsert. Do not reintroduce a native Google Sheets Trigger, polling, Manual Trigger, or Sheet reader into this event-based path.
- Execution 3437 succeeded with Product_ID 1001, name containing `5W20`, Price 1400000, Inventory 15; Qdrant acknowledged operation_id 53.
- Execution 3438 also succeeded and was inspected separately. It was a second **index/upsert**, not a search/read-after-write: Product_ID 1001 was re-sent with corrected name containing `5W30`, matching the description's `5W30`; Price 1400000 and Inventory 15 remained. Qdrant acknowledged operation_id 54.
- The intentional source aliases `Installment → Brand` and `Warranty → Car` are documented in the original input-restoration record; do not alter them without new source-header evidence.
- Static route check: Product Search validator sets the product-only search intent; Service Search validator sets service-only search intent. The shared Loader feeds Switch output 0 → Qdrant search, while output 1 → Qdrant upsert. Product ingestion reaches the Loader only through the product-ingestion validator.
- **Status:** corrected product row re-indexed successfully; independent post-upsert retrieval of Product_ID 1001 is still **PENDING**. The generic execute-workflow webhook input does not expose a trigger-name selector, while this workflow has multiple webhook triggers; avoid an ambiguous execution that could select the ingestion route. Next Indexer-specific check is one targeted Product Search request with `mode=search`, `domain=product`, and exact `Product_ID=1001`, verifying exactly one result with the corrected 5W30 name/description and no `HTTP Qdrant1` upsert execution.
- No workflow/node configuration was changed and no new execution, Sheet access/write, CRM write, or Qdrant operation was launched during this review.

---
## Latest checkpoint — T-428 caller boundary and T-429 generic B9 contract accepted (2026-10-30)

- T-427 accepted: execution 3446, 10/10 cases and 31/31 assertions. Positional Customer_State adapter contract; [spec 84](phase-specification/84_T427_CUSTOMER_STATE_POSITIONAL_ADAPTER_2026-10-30.md).
- T-428 accepted scoped parent Caller boundary: execution 3458, 9/9 scenarios and 14/14 assertions. Actual Execute Sub-workflow node called a synthetic child stub; normal and error outputs merged; child runtime failure captured. Parent 0JhirhE9LZYmW8l4 (5 nodes) and child JooSygSUfo9e3fHk (2 nodes), both inactive/unpublished/no credentials. [spec 85](phase-specification/85_T428_PARENT_CALLER_CHILD_STUB_BOUNDARY_2026-10-30.md).
- R-276 is PASS_SCOPED for the synthetic parent/child caller boundary, but remains PARTIAL overall: actual provider/network transport outage and live production child integration were not tested.
- T-429 accepted scoped Gate 12 B9 contract: execution 3468, 15/15 cases and 83/83 assertions. Latin/Persian/Arabic-Indic and mixed digit normalization, leading zeros, exact matching/near-match negatives, tenant scope and duplicate ambiguity. [spec 86](phase-specification/86_T429_GENERIC_EXACT_ID_NORMALIZATION_2026-10-30.md).
- B9 has scoped generic normalizer evidence; R-278 remains BLOCKED for approved real source/schema and actual provider filtering. Product Indexer T-415/T-416 remains separate/untouched.
- T-427/428/429 candidates are inactive/unpublished with no credentials and no external I/O. Main bale_crm 2, live children/gateways, Product Indexer, Google Sheets, CRM, Qdrant and sender paths were not executed or modified.
- Next bounded work: isolated exact-one active business-config selection contract for GEN-002/CFG-001, using synthetic logical config records only. Do not guess physical Business_Config_Master header positions or edit the main graph.

---
## Latest checkpoint — T-427 positional adapter PASS; next is R-276 caller boundary (2026-10-30)

- P4 physical header inventory for supplied CSV exports: Customer_State 58/58 and CRM_Final 49/49 positions received. Full maps: [spec 83](phase-specification/83_P4_PHYSICAL_SCHEMA_AND_LOGICAL_MAPPING_RECONCILIATION_2026-10-30.md); source crosswalk 43 updated.
- T-427 accepted execution **3446: 10/10 cases and 31/31 assertions PASS**. Candidate RL7VQ8TB6ewSoQAs, version 07d2ae58-61e5-4c54-9b72-5c5bda13051f, 4 Manual Trigger/Code nodes, inactive/unpublished, no credentials/I/O. Initial 3445 excluded after fixture alignment inspection; accepted fixture was corrected and lifecycle assertions added.
- T-427 proves only synthetic positional mapping and fail-closed identity contract behavior: duplicate column copies kept separate; AD not treated as Memory_Version; BD/BE left raw; shared platform ID scoped by business/account; missing/invalid/ambiguous identity rejected; five previous completed exchanges kept separate from current inbound; CRM event fields separated from snapshots; invalid 57-cell row rejected.
- T-427 does not establish a live identity source, production column write precedence, AD/BD/BE semantics, physical Sheet reads/writes, persistence, or main workflow integration. Business_Config_Master active-row mapping, Business Profile usage, catalog freshness and R-278 source remain open.
- Detailed evidence [spec 84](phase-specification/84_T427_CUSTOMER_STATE_POSITIONAL_ADAPTER_2026-10-30.md), candidate backup [graph](backups/t427_customer_state_positional_adapter_graph_2026-10-30.json). TEST_INDEX.md updated.
- **Next:** R-276 isolated parent Caller + child stubs for success/empty/error/transport, reusing T-387/T-398/T-400/T-401/T-402 without replaying unchanged tests. No live HTTP/gateway or main workflow.
- No Sheet, CRM row, Qdrant item, sender, Product Indexer, or main workflow was changed or executed.

---
## Latest checkpoint — P4 ordered physical schema received; unresolved semantics isolated (2026-10-30)

- Owner supplied full ordered header/sample output for Customer_State (58 columns) and CRM_Final (49 columns). Exact physical positions and logical adapter keys are archived in [spec 83](phase-specification/83_P4_PHYSICAL_SCHEMA_AND_LOGICAL_MAPPING_RECONCILIATION_2026-10-30.md); source crosswalk 43 is updated.
- **Closed:** ordered header inventory for both CSV exports; CRM_Final event-like fields separated from purchase/service/profile/memory snapshots; positional access chosen for duplicate-header Customer_State.
- **Still open (bounded):** (1) Customer_State duplicate-copy read/write precedence Q/R/S vs AG/AH/AI, Y/Z vs AV/AW, AA/AB vs AY/AZ and AC vs AX; (2) AD physically says Memory_Version but the sample is a service label, likely mislabeled Last_Service but not approved; (3) BD/BE type/consent semantics; (4) identity bridge Business_ID + Channel + Channel_Account_ID + Platform_User_ID → Customer_ID has no approved original physical source; (5) Business_Config_Master exact field/unique-active-row map and product/Services freshness ownership need confirmation.
- Do not ask for another broad Gemini inventory or header audit. Use spec 83 and the supplied export; remaining work is a narrow positional adapter contract and no-I/O test coverage, followed by the owner decisions that genuinely cannot be inferred.
- The Gemini labels Business Profile as APPROVED_SOURCE, but existing read-only graph evidence says the inspected main path loads Business_Config_Master and does not show Business Profile as a consumer. Keep Business Profile protected with usage unresolved.
- No Sheet, n8n workflow/node, CRM row, Qdrant item or message path was changed/executed in this documentation pass. Main bale_crm 2 remains inactive/unpublished under existing guardrails.

---
## Latest checkpoint — 35-CSV export inventory reconciled; no cleanup authorized (2026-10-29)

- The owner returned code/output listing 35 CSV exports: 6 originals + 9 TEST fixtures + 5 Adapter V1 fixtures + 13 V2 candidate fixtures + 2 V2 report/reference exports.
- This reconciles the historical 15/33/35 counts for the supplied export set only. The code reads local CSVs and does not prove the live Google Spreadsheet File ID/current tab count; CRM_Test_Data_Pack_V2.xlsx was listed but its sheets were not inspected.
- Cleanup decision: do not delete, rename, move, hide, clear or archive any tabs now. Protect the six originals and retain TEST/V2/Adapter/report assets. No tab is evidenced safe to remove. No further broad Gemini inventory pass is required.
- The duplicate-column script assumes positions and compares only the first data row; it does not validate actual headers at every position or compute all-row equality/null statistics. Customer_State mapping remains blocked, especially the reported Memory_Version positions AC/AD/AX where AD showed service text.
- Read-only source notes identify Business_Config_Master, Customer_State and CRM_Final as used in inspected drafts. Current observed reads are not Business_ID-scoped; product and Services remain catalog/source candidates; Business Profile is protected with unresolved role.
- Full reconciliation and the exact remaining blockers are in [spec 82](phase-specification/82_GEMINI_CSV_EXPORT_INVENTORY_RECONCILIATION_2026-10-29.md). No Google Sheet, workflow/node, CRM row, Qdrant record or message path was modified.

---
---
## Latest owner-priority checkpoint — T-426 accepted; P3 scoped contracts mapped; P4 owner schema stage next (2026-10-29)

- T-426 accepted execution 3444: 9/9 cases and 49/49 assertions PASS; candidate cMPJFL6dRGWSrtmq version ebc6004e-662f-4f81-891a-fb3919c6e50b, inactive/unpublished, four Code/Manual Trigger nodes, no I/O. Initial 3443 failure remains excluded and documented.
- T-423/T-424/T-425/T-426 artifacts and latest results are recorded in TEST_INDEX.md and specs 76–81.
- Group C C1–C12 now has scoped evidence across T-388/T-390/T-391/T-426; not an end-to-end PASS. Memory/state writes and main integration remain unproven.
- Gate 10 remains PARTIAL (A4 not approved/configured; A5 residual combinations). Gate 12 R-278 remains BLOCKED for real source; B9 remains open.
- Owner-confirmed next dependency: P4 Gemini source/schema/identity reconciliation. Do not guess physical mappings; this should be done by the owner with Gemini after P1–P3.
- Main `bale_crm 2` remains inactive/unpublished and unchanged; Product Indexer, senders, source lookups and writes were not touched.

---
## Latest owner-priority checkpoint — T-424/T-425 residual Gate evidence archived; P3 next (2026-10-29)

- T-424 / executions 3440–3441: 2/2 Gate 10 A3 cases and 13/13 assertions PASS with exact current draft `Response Guard` copied into an isolated 8-node no-I/O candidate. Unsupported completed-booking claim safely replaced; availability-only control preserved. Main workflow unchanged.
- T-425 / execution 3442: 6/6 Gate 12 contract cases and 38/38 assertions PASS, covering unknown filter fail-closed, configured alias exact mapping, partial/complete requested fields, missing mode and invalid mode. Candidate is 4 nodes, inactive/unpublished, no I/O.
- Gate 10 remains PARTIAL (A4 not approved/configured; A5 residual combinations). Gate 12 B3/B8/B10 now have scoped contract evidence; B1/B4/B5 remain blocked on an approved real source/schema, B9 remains open; R-278 remains BLOCKED.
- Evidence map: [79](phase-specification/79_GATE10_GATE12_RESIDUAL_EVIDENCE_MAP_2026-10-29.md). T-424 spec/results/graph [77](phase-specification/77_T424_GATE10_BOOKING_CLAIM_GUARD_2026-10-29.md); [results](backups/t424_gate10_booking_claim_results_2026-10-29.json); [graph](backups/t424_gate10_booking_candidate_graph_2026-10-29.json). T-425 [78](phase-specification/78_T425_GATE12_RESIDUAL_ADAPTER_CONTRACT_2026-10-29.md); [results](backups/t425_gate12_residual_contract_execution3442_2026-10-29.json); [graph](backups/t425_gate12_residual_candidate_graph_2026-10-29.json).
- Next: P3 memory/state rollover audit. Reuse T-388/T-390/T-391; identify true gaps and only add synthetic no-I/O coverage. Messaging and real persistence stay outside the test boundary.
- Main `bale_crm 2` remains inactive/unpublished, 72 nodes, unchanged by these tests. Product Indexer remains untouched.

---
## Latest owner-priority checkpoint — T-423 archived; P2 starts next (2026-10-29)

- T-423 isolated request-part candidate CcbkJxqFMavCLYTB, version 384d74ca-2a0e-426b-b472-07f118c5c98a, inactive/unpublished, 12 Code/Manual Trigger nodes, no credentials/I/O. Execution 3439: 14/14 T-419 fixture-shaped cases and 280/280 assertions PASS.
- Scope is deterministic synthetic normalization and lineage only. No live LLM extraction and no bale_crm 2 modifications or executions. The live Planner prompt still lacks a required fact-level requested_parts[] output; Task Generator’s one-task-per-domain instruction conflicts with different entities in one domain. Main integration remains open.
- Next: P2 Gate 10/Gate 12 evidence deduplication and residual assertion mapping. Do not rerun accepted T-384–T-386 or unchanged T-421/T-422. R-278 real-source adapter remains BLOCKED pending owner’s later Gemini/source-schema stage.
- Artifacts: [spec 76](phase-specification/76_T423_RAW_PLANNER_REQUEST_PART_NORMALIZATION_N8N_2026-10-29.md), [execution 3439](backups/t423_raw_planner_normalization_execution3439_2026-10-29.json), [candidate graph](backups/t423_raw_planner_normalization_candidate_graph_2026-10-29.json).
- Main workflow baseline: bale_crm 2, ID 5JoiNHqrA5YFLnYS, 72 nodes, inactive, no active published version, Response Guard disconnected; unchanged by T-423. Product Indexer remains at its known active version and was not tested or modified.
- Candidate creation was reported as landing in the personal n8n project Eren work; it remains inactive/unpublished.

---
## Owner-prioritized checkpoint — request parts → Gate 10/12 → customer memory (2026-10-29)

- Canonical order/remaining-task map: [OWNER_PRIORITY_AND_REMAINING_WORK_2026-10-29.md](OWNER_PRIORITY_AND_REMAINING_WORK_2026-10-29.md). This owner decision supersedes any older immediate next-action ordering below when they conflict.
- Product Indexer is active and published at `9c2e7a59-cdc4-4436-a174-5b5c33d69055` (13 nodes). Real Apps Script → original UUID Webhook → validation → Loader → Gemini embedding → Qdrant upsert succeeded in execution 3437; Qdrant acknowledged operation_id 53. Backup: `backups/product_indexer_published_2026-10-29_9c2e7a59.json`. The owner says the Sheet row mismatch has been corrected.
- Current focus chosen by owner: (P1) integrate request-part/multi-part answer lineage based on T-419/T-421/T-422 without repeating existing synthetic PASSes; (P2) finish unique Gate 10 and Gate 12 acceptance gaps; (P3) test customer memory/state rollover in an isolated no-I/O candidate. Keep the 5-completed-exchange window baseline and simple per-agent token-cap guardrail.
- Defer physical sheet/source-schema reconciliation with Gemini (DATA-008/006/002/007/010, ID-001) until after P1–P3. Defer security hardening and general CRM/message receive/send graph completion by owner direction. These are deferred, not resolved.
- Latest read-only main workflow check on 2026-10-29: `bale_crm 2` ID `5JoiNHqrA5YFLnYS`, 72 nodes, inactive/unpublished (`activeVersionId=null`), `Response Guard` has no outgoing connection. The owner handles general graph completion; do not build sender/receiver paths now.
- No workflow/test execution occurred as part of this prioritization update.

---

## Latest checkpoint — Product Indexer webhook route restored, tested, and backed up (2026-10-29)

- **Published Product Indexer backup completed (2026-10-29).** Workflow `HWl3w4iMas70Owsq` remains active, published version `9c2e7a59-cdc4-4436-a174-5b5c33d69055`, 13 nodes. Sanitized graph snapshot: `backups/product_indexer_published_2026-10-29_9c2e7a59.json`.
- The user-provided original plan/code is the source of truth for ingestion input: Google Sheet `On Edit` → Apps Script sends the full changed product row → Tailscale Funnel → the original n8n POST Webhook path `041989bd-549c-4673-a845-88b9c12f4a87` → validation/normalization → product text/embedding → Qdrant upsert. Do not add a native Google Sheets Trigger, watched columns, polling, Manual Trigger, or a Sheet reader to the event-based update path.
- Successful real webhook execution `3437` (2026-10-29 03:13:10–03:13:35 UTC): Product_ID `1001`, Price `1400000`, Inventory `15`; validation, Loader, Gemini embedding (3072 dimensions), Merge, Switch and Qdrant1 all succeeded; Qdrant returned `status=ok`, `result.status=acknowledged`, operation_id `53`.
- No new execution was run for backup. Snapshot is sanitized; credentials/secrets may be omitted/redacted and the JSON is a recovery reference, not a guaranteed direct-import export.
- Keep the Product Indexer active as the user requested. Do not publish another version or execute extra tests without need.

---

## Latest structure preparation output — Indexer target graph mapped, live edits still blocked (2026-10-28)

- Created [PRODUCT_INDEXER_TARGET_GRAPH_PLAN_2026-10-28.md](PRODUCT_INDEXER_TARGET_GRAPH_PLAN_2026-10-28.md) with a route-by-route wiring proposal; it deliberately does not change workflows.
- The target graph separates Product Search, Service Search, trusted manual product ingestion and the unresolved generic UUID endpoint. It avoids a direct Sheets-reader → shared-Loader wire and keeps search routes away from Qdrant upsert.
- The latest n8n read-only call for candidate T-417 also failed internally. Current live graph state cannot be re-read, so no workflow connection or node layout changes were applied.
- **No tests/executions** under the user's current instruction. The next action is read-only graph inventory once access returns, followed by reviewed draft-only structural edits and saved-state diff; then a blocker report for the user's publication decision.

## Structure-audit checkpoint — main graph snapshot and workflow inventory findings (2026-10-28)

- Saved-snapshot audit report: [WORKFLOW_GRAPH_AUDIT_2026-10-28.md](WORKFLOW_GRAPH_AUDIT_2026-10-28.md).
- Main historical snapshot (2026-10-19): 72 nodes, 91 edges, no dangling connection references. One potential orphan/alternate input `Edit Fields` is unreachable from the only recorded `TEMP Caller Test Trigger`; recheck current live graph before deciding to connect/remove it. Groq models are AI subnodes, not ordinary flow-orphans. Last newer main draft read (2026-10-23) was 72 nodes and inactive/unpublished, but current edge graph cannot be re-read because n8n calls fail.
- Product Indexer last read-back: active 13 nodes / 12 edges and draft 15 nodes / 14 edges, both with two weakly connected components. The manual component `When clicking Execute workflow → HTTP Request (create products collection) → Get row(s) in sheet` ends after the product sheet reader; it is not connected to embedding/upsert. A direct wire to the shared Loader is unsafe; a separate trusted ingestion-preparation route is needed.
- Known related routes: Product Lookup `Sos2bwKzNFh1Bnoq` and Service Lookup `gONgzHHGqdCHDDge` feed Product Indexer search webhooks; inactive Service Indexer `mEad1xwhDxR63Mmg` shares the generic UUID path; T-420 candidate `43exUcsOdxr8DDYT` is structurally connected in snapshot but lacks a bound Header Auth credential. Current list is incomplete because instance-wide n8n search/details calls fail internally.
- **No tests/executions** are authorized until graph layout/connections are organized. No live workflow mutation was made due stale-read risk.

## Current objective — structure-only release preparation (2026-10-28)

The user explicitly paused system testing. The current work is to make all in-scope workflows/nodes orderly and structurally connected, then report the remaining issues so the user can decide whether to publish. Do not run tests, activate/publish workflows, or perform external I/O in this phase.

Last successfully read versions: main `bale_crm 2` v`2876a51e-a8f6-4a2e-ac2a-15fab14e4f51` (72 nodes; inactive/unpublished); Product Indexer active v`38f32a65-5c5e-456c-b565-893d197fc7e6` (13 nodes) and divergent draft v`72c9deb5-fc0b-44de-b9d5-60c51aa0511d` (15 nodes). Subsequent n8n read-only calls failed internally, so don't mutate using stale state.

A known static Product Indexer graph gap: its manual-trigger setup path currently runs `When clicking Execute workflow → HTTP Request (create products collection) → Get row(s) in sheet` and ends there; it has no edge to embed/upsert processing. A direct wire to the shared loader is not safe because it requires explicit mode and is also used by webhook input. The draft needs a separate trusted ingestion-preparation/routing node and a clear separation between query routes and the Qdrant upsert route. Details/sequence: [WORKFLOW_STRUCTURE_RELEASE_PREP_2026-10-28.md](WORKFLOW_STRUCTURE_RELEASE_PREP_2026-10-28.md).

## Latest checkpoint — T-419/T-420 saved; n8n outage still gates integration (2026-10-28)

- **T-419 integration contract + 14 Persian fixtures created**, status `DESIGN_CANDIDATE_NOT_IMPLEMENTED` / `PLANNED_NOT_EXECUTED`. The design specifies assignment and part IDs, approved fact/alias mapping, distinct tasks for distinct same-domain entities, unresolved preservation, and Guard coverage per part. Evidence: [spec 71](phase-specification/71_T419_REQUEST_PART_INTEGRATION_CONTRACT_2026-10-28.md), [fixture matrix](backups/t419_request_part_prompt_output_fixtures_2026-10-28.json).
- **T-420 fixture integrity audit PASS:** 15/15 checks over the 14 T-419 planned fixtures. This checks only fixture structure/presence, not actual LLM behavior or response quality. Evidence: [spec 72](phase-specification/72_T420_REQUEST_PART_FIXTURE_MATRIX_AUDIT_2026-10-28.md), [script](tests/t420_request_part_fixture_matrix_validator.js), [report](backups/t420_request_part_fixture_matrix_audit_2026-10-28.json).
- T-418 remains **local synthetic PASS** (30/30 cases, 60/60 assertions); no n8n runtime or main graph integration for T-418/T-419.
- **T-417 remains UNVERIFIED:** candidate `SKpifO3CrybYwciz` had a 13-node no-I/O topology at last pre-test read-back, but the test call and all follow-up n8n reads returned MCP connection errors. No accepted execution ID was returned, and post-attempt state is unknown. Read execution history first when access recovers; do not call it PASS.
- n8n read-only calls for T-417, its execution history and the main workflow still fail with `UNAVAILABLE / Connection failed`. Main `bale_crm 2` was last verified inactive/unpublished and unchanged before outage; its *current live state* must be re-read once access returns.
- Overall release remains **NOT READY**: live Indexer active/draft divergence, T-417 runtime verification, request-part n8n/LLM integration, DATA-008/ID-001 physical mappings, broad response gates, sender/receipt, persistence/memory and numeric performance budgets remain open.
## Latest checkpoint — T-418 PASS locally; T-417 graph awaits post-test read-back (2026-10-28)

- **T-418 local synthetic candidate: 30/30 cases and 60/60 assertions PASS.** It extends request-part lineage to separate tasks for distinct entities in the same domain, preserve unsupported facts as explicit unresolved ledger entries, require exactly one task link per assigned part, detect projection loss/mutation, and prevent valid-empty/retrieval-error/unresolved parts from becoming unsupported claims. No n8n runtime or LLM extraction claim is made. Evidence: [spec 69](phase-specification/69_T418_REQUEST_PART_LINEAGE_V2_2026-10-28.md), [source](tests/t418_request_part_v2_contract.js), [report](backups/t418_request_part_v2_contract_2026-10-28.json).
- **T-417 candidate graph created and validated** as workflow SKpifO3CrybYwciz, 13 nodes, version 4343bc28-ee76-4c93-9a1e-612fb1849cb2, last pre-test read-back inactive/unpublished and without credentials/I/O nodes. A test batch and subsequent read-back calls failed with MCP connection errors; execution ID and post-attempt state are unverified. It is explicitly **not a PASS**. Evidence: [spec 70](phase-specification/70_T417_ACTIVE_INDEXER_ROUTE_GRAPH_CANDIDATE_2026-10-28.md).
- T-415/T-416 behavior candidates remain PASS-scoped; live Product Indexer is still unmodified and blocked from publication. Do not publish divergent draft or call a live webhook.
- DATA-008 physical header mapping remains blocked because both Google Sheets OAuth credentials are unusable. Main bale_crm 2 remains inactive/unpublished, unmodified. Overall release is **NOT READY**.
## Latest checkpoint — T-415/T-416 PASS; active Indexer remains unpatched (2026-10-28)

- **T-415 / Execution 3426 PASS:** 22/22 route-boundary cases, 44/44 assertions. The generic legacy `Webhook` is treated as search-only (requires product/service domain); Product Search and Service Search routes are fixed-domain query-only; `index`, missing/invalid mode, conflicts and route/domain/collection misuse fail closed. Historical webhook executions 2999/2669/2667 are consistent with product/service search use. Source: [spec 67](phase-specification/67_T415_WEBHOOK_ROUTE_BOUNDARY_CANDIDATE_2026-10-28.md).
- **T-416 / Execution 3428 PASS:** 18/18 cases, 36/36 assertions. Simulated route guards are placed before the exact active Product Indexer Loader code; valid searches for all route types pass; unsafe modes and malformed requests are blocked; Persian/Arabic-Indic IDs normalize correctly. Execution 3427 is excluded due to a test assertion bug corrected before accepted rerun 3428. Source: [spec 68](phase-specification/68_T416_ACTIVE_LOADER_ROUTE_GUARD_2026-10-28.md).
- Both harnesses are separate two-node Code-only workflows, inactive/unpublished, no credentials/I/O. The actual Product Indexer active version and divergent draft remain unchanged. Candidate passes do **not** prove live webhooks were patched.
- Product Indexer release blocker remains: active `38f32a65-5c5e-456c-b565-893d197fc7e6` (13 nodes) vs divergent draft `72c9deb5-fc0b-44de-b9d5-60c51aa0511d` (15 nodes). Do not publish the draft wholesale or run live indexing.
- DATA-008 physical header mapping remains blocked because both available Google Sheets OAuth credentials are unusable. Exact physical duplicate header locations / CRM_Final mirror parity are unverified.
- Main `bale_crm 2` is still inactive/unpublished and unmodified. Release remains **NOT READY** until Indexer candidate integration, request-part integration, physical schema/identity, broad response gates, sender/receipt, persistence/memory, performance budgets and explicit approval are cleared.

## Latest checkpoint — T-422 candidate Planner/Task schema PASS; real LLM and current graph integration still pending (2026-10-28)

- **T-422 / n8n Execution 3417 PASS:** 27/27 cases and 124/124 assertions PASS in an 11-node inactive/unpublished, no-credential, no-I/O candidate. It tests Planner-shaped assignment/part output through Task Generator, CRM Dependency Check, final-task/context projections, Writer candidate and Guard.
- **Unresolved-part semantics are explicit:** an unknown/missing fact-key mapping or unresolved owner retains the request-part ID and a bounded reason, clears unsupported fact/source-field mapping, and contributes to a partial answer while other supported facts can still be covered. No invented field mapping is allowed. Retrieval error, valid-empty, field mismatch and missing provenance stay unresolved. Duplicate IDs, dropped links/ledger, free-form writer part and reordering fail closed.
- Evidence: [T-422 spec 75](phase-specification/75_T422_PLANNER_TASK_REQUEST_PART_SCHEMA_2026-10-28.md), [report](backups/t422_planner_task_candidate_execution3417_2026-10-28.json), [source bundle](tests/t422_planner_task_candidate_contract_sources.json). T-421 also remains PASS: Execution 3405, 22/22 cases and 80/80 assertions; [spec 74](phase-specification/74_T421_REQUEST_PART_PROJECTION_GUARD_N8N_2026-10-28.md).
- **Evidence boundary:** both are deterministic synthetic pipeline contracts, not real LLM semantic extraction and not implementation of the fields in main `bale_crm 2`. The candidate fact-field map is synthetic.
- **Release status: NOT READY.** T-420 webhooks are headerAuth-configured but lack credential bindings; DATA-008/ID-001 physical source mapping remains blocked by Google Sheets credentials; active Indexer missing-mode→index risk remains open; current main prompt/output contract still lacks per-fact request parts. Broad Gate 10/12, R-276/R-278, response E2E, sender/receipt, persistence/memory, numeric budgets and release approval remain open.

## Latest checkpoint — T-420 authenticated-route graph wiring PASS_SCOPED; credential binding blocks endpoint auth (2026-10-28)

- Candidate workflow [T-420](https://desktop-60tp8ff.tail10f800.ts.net/workflow/43exUcsOdxr8DDYT), ID `43exUcsOdxr8DDYT`, read-back version `a20a398a-56a6-4aa8-b378-544c094a9fed`, 9 nodes, `active=false`, `activeVersionId=null`.
- Five manual executions 3393–3397 succeeded and passed **7/7 scenario checks**: product/service valid requests reached only the in-memory search sentinel; `mode=index` on search routes and wrong-domain payloads were blocked before the Switch; the explicit index probe reached only the index-block sentinel with `indexWriteExecuted=false` and `qdrantWrite=false`.
- Both candidate webhooks are configured `authentication=headerAuth`, on distinct non-production paths, but **neither has a credential binding in read-back**. These are manual/pinned-data runs, not real HTTP authentication tests. Do not label this auth-secure or activate it until an authorized Header Auth credential is provisioned/attached and negative/positive endpoint checks are completed.
- Generic UUID ingestion route remains excluded pending real caller/source ownership and duplicate path resolution (active Product Indexer and inactive Service Indexer have overlapping configured generic path).
- Evidence: [spec 73](phase-specification/73_T420_AUTH_CONFIGURED_SEARCH_ROUTE_CANDIDATE_2026-10-28.md), [report](backups/t420_authenticated_search_route_candidate_2026-10-28.json), [sanitized graph snapshot](backups/t420_authenticated_search_route_nodes_2026-10-28.json).
- Main `bale_crm 2` remains inactive/unpublished and unchanged; active Product Indexer/draft remain unchanged; no external I/O or Qdrant write occurred. Release remains **NOT READY**.

## Latest checkpoint — T-419 Switch-path isolation PASS; active Indexer and physical schema still block release (2026-10-27)

- **T-419 / n8n candidate test:** workflow `8WR2MqkOp6LEfZ1j`, version `2faa38bb-649c-419d-aad3-0738f3d7e0e2`, 9 nodes, inactive/unpublished, no credentials or I/O nodes. Executions **3370, 3371, 3372 all SUCCESS**. Product and Service valid searches each reached only the in-memory search sentinel; attempted `mode=index` and wrong-domain payloads were blocked before the Switch; the standalone synthetic index probe reached only the block sentinel with `indexWriteExecuted=false`, `qdrantWrite=false`, `externalIO=false`. Total: **7/7 scenario checks PASS**. Evidence: [T-419 spec 72](phase-specification/72_T419_SEARCH_INDEX_SWITCH_SENTINEL_N8N_HARNESS_2026-10-27.md), [report](backups/t419_search_index_switch_sentinel_2026-10-27.json), [source snapshot](tests/t419_search_index_switch_sentinel_nodes.js).
- **T-418 / T-417 hardened route validators:** current candidate workflow `7AhfVC7Cow8n818j`, version `e573275d-b4bb-4ef0-bb75-df5cdd294fca`, 4 nodes, inactive/unpublished. Executions **3363 product 18/18** and **3364 service 15/15**, total **33/33 cases PASS**. They reject invalid route/mode/filter fields, normalize Persian/Arabic-Indic numeric IDs, and produce no I/O. See [T-418 spec 71](phase-specification/71_T418_SEARCH_ROUTE_FILTER_HARDENING_2026-10-27.md); [T-417 graph baseline spec 70](phase-specification/70_T417_ACTIVE_BASED_SEARCH_ROUTE_CANDIDATE_2026-10-27.md) documents the earlier 15/15 topology result.
- **No production-path change:** main `bale_crm 2` remains inactive/unpublished and unchanged. Active Product Indexer `HWl3w4iMas70Owsq` is still version `38f32a65-5c5e-456c-b565-893d197fc7e6` (13 nodes), distinct from its unpublished 15-node draft `72c9deb5-fc0b-44de-b9d5-60c51aa0511d`. T-419 did not execute it or touch Qdrant. Do not publish the divergent draft.
- **DATA-008/ID-001 remain blocked:** both Google Sheets OAuth credentials remain unusable for read-only sheet metadata (one needs reconnect; the other lacks an access token). No sheet was read or edited; the historic header audit report conflicts with its own duplicate-header list, so physical duplicate positions/source mapping are not verified.
- **Release: NOT READY.** Remaining major gates: approved webhook authentication, end-to-end search result path, request-part ledger integration in the answer graph, physical identity/header mapping, broad Gate 10/12, R-276/R-278, Writer/Guard E2E, sender/receipt, persistence/memory, numeric provider cost/latency budgets, rollback and explicit release approval.

## Latest checkpoint — T-417 route-bound candidate graph PASS (2026-10-27)

- **T-417 PASS_SCOPED_N8N_NO_IO_ROUTE_GRAPH:** separate candidate workflow 7AhfVC7Cow8n818j, version 45eff5e3-870a-4bfd-aa4d-a9c9ff00234d, 4 nodes, inactive/unpublished, no credentials and no I/O nodes.
- Product route tested in Execution 3342: **8/8 cases PASS**. Service route tested in Execution 3344: **7/7 cases PASS**. Total: **15/15 cases and 30/30 assertions PASS** after read-back normalization of absent-vs-null fields.
- Actual candidate graph connects unique candidate-only POST webhook paths directly to route validators. Product always emits product/products, ignoring caller lookup_type=service_search; service always emits service/services, ignoring caller lookup_type=product_search. Both block wrong mode, conflicts, query/domain/collection mismatch and malformed filter shape.
- No Loader, embedding, Merge, Switch, HTTP or Qdrant node is present; the graph is a route-validator stage only, and no live webhook was invoked. Evidence: spec 70 (phase-specification/70_T417_ACTIVE_BASED_SEARCH_ROUTE_CANDIDATE_2026-10-27.md), product source (tests/t417_product_search_route_validator_candidate.js), service source (tests/t417_service_search_route_validator_candidate.js), report (backups/t417_route_binding_candidate_exec3342_3344_2026-10-27.json).
- The active Product Indexer remains unmodified; draft remains unpublished. The generic UUID ingestion route is deliberately excluded pending caller/auth review. Main bale_crm 2 stays inactive/unpublished.

## Latest checkpoint — T-416N caller-shape route contract PASS in n8n (2026-10-27)

- **T-416N / Execution 3329: 14/14 cases and 28/28 assertions PASS** in a dedicated two-node n8n Code-only harness (`msByZYHUYfajv6HI`, version `9db2f22b-b16a-4e05-9e97-edcc5ed75655`). It remains inactive/unpublished after read-back, has no credentials and no external-I/O nodes.
- Cases cover fixed Product/Service route binding, ignoring caller `lookup_type` on product route, invalid/cross-domain overrides, mode conflict, Persian/Arabic-Indic ID normalization, and separate trusted-source requirements for the generic ingestion policy. Ingestion only creates an in-memory envelope; `qdrantWrite=false`.
- Evidence: [spec 69](phase-specification/69_T416N_CALLER_ROUTE_BINDING_N8N_HARNESS_2026-10-27.md), [source](tests/t416n_compact_caller_route_contract.js), [report](backups/t416n_caller_route_binding_execution3329_2026-10-27.json).
- **Still not a live endpoint test:** server route identity/auth are injected as harness arguments. Active Product Indexer is not modified; the generic ingestion caller/auth contract remains unverified; the existing 15-node draft must not be published wholesale. Main `bale_crm 2` remains inactive/unpublished.

## Latest checkpoint — T-416 caller-shaped route candidate PASS locally (2026-10-27)

- **T-416: 19/19 cases and 38/38 assertions PASS** under pure local JavaScript execution with synthetic fixtures. Product route remains pinned to products even when the payload says `lookup_type=service_search`; service route remains pinned to services; index-mode requests on search routes, route overrides and body-supplied auth claims fail closed. See [spec 68](phase-specification/68_T416_CALLER_ROUTE_BINDING_CANDIDATE_2026-10-27.md), [source](tests/t416_caller_route_binding_candidate.js) and [report](backups/t416_caller_route_binding_local_2026-10-27.json).
- This is local contract evidence, not an n8n runtime pass; creation of a separate T-416 n8n harness failed SDK parsing before a workflow was created. T-414 / Execution 3284 remains the latest n8n runtime evidence for a route-policy candidate.
- The active Product Indexer remains unpatched and the divergent draft is still not to be published. Generic ingestion caller/auth contract and duplicate generic webhook path remain unresolved. Main `bale_crm 2` remains inactive/unpublished.
- DATA-008 physical sheet header inventory remains blocked because both available Google Sheets credentials are unusable; no sheet was changed or read.

## Latest checkpoint — T-415 confirms route-binding risk and known caller contracts (2026-10-27)

- Read-only inspection of the main draft and its lookup children confirms `bale_crm 2` references `Product Lookup` and `Service Lookup`, which POST to the live Indexer’s `/webhook/product-search` and `/webhook/service-search` routes. Neither child was executed.
- Product Lookup sends `mode=search` but no `domain`; it forwards `lookup_type` from its request. Active loader uses `lookup_type` to infer domain when `domain` is absent, so server-side Product-route binding is required.
- Service Lookup fixes `domain=service` and `lookup_type=service_search`. Both child HTTP nodes lack configured credentials; external network access/ACLs were not tested.
- An inactive standalone Service Indexer also uses the generic UUID webhook path configured on the active Product Indexer. Do not activate it before resolving path uniqueness and ingestion purpose.
- Evidence: [T-415 route topology audit](phase-specification/67_T415_INDEXER_ROUTE_TOPOLOGY_AUDIT_2026-10-27.md) and [sanitized report](backups/t415_indexer_route_topology_audit_2026-10-27.json). No production/main workflow, Indexer, webhook, Sheets or Qdrant execution/change was performed.

## Schema-audit access blocker — exact physical headers remain unverified (2026-10-27)

- Attempted only read-only sheet-tab metadata enumeration for the synthetic test workbook `Bale_CRM_Test` (spreadsheet ID `13lzf5dHPRnVM2TNbVsdQLMPtvDxtw9zTsNV-TWHYlh4`). No cell values were read and no sheet was modified.
- n8n credential `Google Sheets account` requires reconnection; `Google Sheets account 2` has no access token. Therefore the exact live header order/duplicate semantics cannot be verified from this session. The Library contains the Gemini audit prompts, but not the completed physical header inventory.
- **DATA-008 / physical source crosswalk remains BLOCKED.** Do not infer duplicate-header positions from the older reported list or the synthetic V2 workbook. The next safe step is to reconnect an authorized Google Sheets credential, then read header metadata only and return no customer row values. If this access remains unavailable, use the existing header-inventory prompt with Gemini and commit the returned header-only report.
- T-412/T-413/T-414 source files and selected Indexer snapshot are now recorded for reproducibility. Release remains NOT READY.

## Latest checkpoint — T-414 route-policy candidate PASS; active Indexer fix still pending (2026-10-27)

- **T-414 / n8n Execution 3284 PASS:** 18/18 route-policy cases and 36/36 assertions passed in a separate two-node Code-only harness. It blocks missing/invalid/conflicting search modes, caller domain/collection overrides, index operation on search routes and invalid filters; normalizes Persian/Arabic-Indic numeric IDs; and requires a server-side approved-source policy for the separate ingestion contract. Post-run read-back: inactive/unpublished, no credentials or I/O nodes. Evidence: [spec 66](phase-specification/66_T414_INDEXER_ROUTE_POLICY_CANDIDATE_2026-10-27.md), [report](backups/t414_indexer_route_policy_execution3284_2026-10-27.json).
- **T-413 remains the active/draft source audit:** active Product Indexer still defaults missing/unknown mode to the index branch; active version 38f32a65-5c5e-456c-b565-893d197fc7e6 differs from draft 72c9deb5-fc0b-44de-b9d5-60c51aa0511d. Do not publish the divergent draft wholesale. T-414 is a behavior candidate, not a fix to active.
- Historical Execution 3267 remains an audit finding: active operation=index, Product_ID 987654 went through HTTP Qdrant1 PUT with status success; no independent remote read-after-write proof was returned. Nothing was written to Qdrant in the current continuation.
- The current bale_crm 2 workflow is still inactive/unpublished and unchanged; T-412 is PASS-scoped candidate evidence only. T-406 confirms no stable request-part ledger in the current saved draft.
- **Release status: NOT READY.** Next: prepare an active-based Indexer candidate and prove its webhook connections without Qdrant I/O; then prepare an additive request-part integration candidate; resolve DATA-008/physical source mapping, ID-001, DATA-010, CFG-001/SCOPE-001; finish broad Gate 10/12, R-276/R-278, end-to-end Writer/Guard, sender/receipt, persistence/memory and numeric performance/cost budgets.

## Latest checkpoint — T-412 n8n PASS; T-413 confirms active Indexer release blocker (2026-10-27)

- **Main `bale_crm 2` read-only state reconciled:** ID `5JoiNHqrA5YFLnYS`, draft version `2876a51e-a8f6-4a2e-ac2a-15fab14e4f51`, updated `2026-10-23T11:54:52.041Z`, 72 nodes, `active=false`, `activeVersionId=null`. No main workflow execution or mutation was performed in this continuation.
- **T-406 current-draft request-part gap confirmed by source read-back:** Planner Agent outputs assignment-level `request_assignments`, but the current Task Generator schema only emits `tasks/optional_domains`; Build Final Tasks does not retain assignments; Knowledge Builder task summaries do not create/preserve a stable per-fact part ledger. Stable request-part IDs/fact keys are absent from the current graph. See updated [spec 58](phase-specification/58_T406_PLANNER_REQUEST_PART_DATAFLOW_AUDIT_2026-10-27.md).
- **T-412 / n8n Execution 3278 PASS:** 45/45 T-407/T-408/T-409 candidate cases and 4/4 extra lineage checks pass in a separate two-node Code-only harness. Current-shaped Planner input without `requested_parts` blocks; multiple requested facts map distinctly; lossy projection fails closed. Harness `2djHdiCAgo2X2xhc` remains inactive/unpublished, two nodes, no credentials or I/O. Evidence: [spec 64](phase-specification/64_T412_REQUEST_PART_LINEAGE_N8N_HARNESS_2026-10-27.md) and [report](backups/t412_request_part_lineage_execution3278_2026-10-27.json).
- **T-413 exact-saved-loader contract PASS:** 8/8 cases, 16/16 assertions pass when the exact saved active and draft Indexer loader code bodies are run as pure transforms against synthetic inputs (no n8n/HTTP/Qdrant execution). The active Indexer version defaults missing/unsupported mode to the index branch, does not reject conflicting `mode/operation`, and preserves Persian/Arabic-Indic Product_ID digits as strings. The divergent draft rejects those unsafe modes and normalizes ID digits. Evidence: [spec 65](phase-specification/65_T413_PRODUCT_INDEXER_ACTIVE_DRAFT_AUDIT_2026-10-27.md).
- **Historical safety finding:** Product Indexer Execution 3267 (2026-10-25) ran `operation=index`, `Product_ID=987654` through `HTTP Qdrant1` (PUT `/collections/products/points`), whose node status was success. This is historical run evidence; remote Qdrant read-after-write state is not independently verified here. No Indexer call or external I/O occurred in this continuation.
- **Release status: NOT READY.** Do not publish the divergent Product Indexer draft or run its indexing path. Keep `bale_crm 2` inactive/unpublished. Physical schema/identity, request-part integration, broad Gate 10/12, R-276/R-278, end-to-end Writer/Guard, sender/receipt, persistence/memory and numeric provider budgets remain open.

## Checkpoint — T-411 identity bridge fail-closed contract PASS locally; physical identity integration remains blocked (2026-10-27)

- **T-411: 21/21 cases PASS; 42/42 assertions PASS** in a local JavaScript synthetic contract model using the eight records in V2_Identity_Map and the eight records in V2_Customers. Evidence: [spec 63](phase-specification/63_T411_IDENTITY_BRIDGE_FAIL_CLOSED_CONTRACT_2026-10-27.md), [source](tests/t411_identity_bridge_contract_candidate.js), [report](backups/t411_identity_bridge_contract_2026-10-27.json).
- Verified full composite scope (Business_ID + Channel + Channel_Account_ID + Platform_User_ID), source-trusted business binding, no numeric ID coercion, duplicate/inactive/missing mapping rejection, customer-directory consistency, and fail-closed handling for legacy User_ID-only input.
- The same synthetic Platform_User_ID 777001 correctly resolves to different scoped customer IDs in A001 and B002 only when the full trusted key matches. Missing/untrusted scope returns null scope and null Customer_ID.
- T-411 remains **local contract-only**: the identity map is synthetic; candidate field scope_source=trusted_workflow_config is not confirmed as a main-workflow input. ID-001 and physical identity source approval remain open.
- Read-only n8n calls still return internal errors in this session. No workflow was executed or mutated; no live Sheet/CRM/Qdrant/Indexer/caller/sender/send path was touched.
- Next: restore read-only n8n access and reconcile current versions; then, if absent newer runtime evidence, test T-407/T-408/T-409 in an isolated inactive/unpublished no-I/O n8n harness. Resolve actual physical identity source and DATA-008/ID-001 before integration.

## Checkpoint — T-410 V2 fixture pack audit; n8n integration remains gated (2026-10-27)

- Audited Library artifact `CRM_Test_Data_Pack_V2.xlsx` version 1 offline using `artifact_tool`; source SHA-256 and reproducible counts are in [T-410 spec 62](phase-specification/62_T410_V2_FIXTURE_PACK_AUDIT_2026-10-27.md) and [report](backups/t410_v2_fixture_pack_audit_2026-10-27.json).
- **96/96 adapter-fixture contract checks PASS; 131/131 structural/data-integrity checks PASS.**
- **32 lifecycle-state combinations are compatible with the DATA-010 draft's separation of fields:** 24 conversation-log rows have receipt IDs and confirmed delivery; all 8 customer-state rows trace to source conversations with confirmed receipt-backed delivery. Preserve `Response_Status=prepared` + `Delivery_Status=confirmed` as a regression case; the physical schema still needs approval.
- **One known identity-scope blocker:** the 49-column legacy fixture has no `Business_ID`, and `User_ID=777001` is present in both A001 and B002. The legacy row alone must not resolve the tenant; require trusted scope binding or fail closed.
- n8n read-only calls still return internal errors. This audit did not execute or change n8n, source sheets, CRM, Qdrant/Indexer, caller, sender, or send path. T-410 is fixture-only evidence and does not establish integration or release readiness.
- Next: regain read-only access and reconcile current main/harness/Indexer versions; only then run T-407/T-408/T-409 in an isolated no-I/O n8n harness if no newer accepted runtime evidence exists. Preserve the lifecycle distinction and resolve physical identity/source mapping before promoting V2 fixture cases into integration acceptance.

## Checkpoint — T-409 chained Planner lineage contract PASS locally; n8n integration remains gated (2026-10-27)

- **T-409 / local synthetic chain: 9/9 cases PASS, 0 failures.** The committed T-408 mapper output was passed into the committed T-407 lineage validator for single-part, multiple-part, mixed-domain, optional/requested, unrequested enrichment, unsupported-key and lost-projection cases.
- **T-408 / local synthetic mapper: 18/18 cases PASS.** **T-407 / local lineage validator: 18/18 cases PASS.**
- Evidence: [spec 61](phase-specification/61_T409_PLANNER_LINEAGE_CHAIN_2026-10-27.md), [report](backups/t409_planner_lineage_chain_2026-10-27.json), [chain source](tests/t409_planner_lineage_chain.js), [T-408 mapper](tests/t408_planner_to_request_part_mapper_candidate.js), [T-407 validator](tests/t407_request_part_lineage_contract.js).
- Contract reconciliation: tasks with no assignment link are allowed only when optional and explicitly marked `request_link_status=unrequested_enrichment` and `user_requested=false`. An optional task explicitly linked to a request remains `mapped` / `user_requested=true`; missing marker/link combinations fail closed.
- Main `bale_crm 2` read-only state remains unavailable in this session. Fresh `get_workflow_details` and `search_executions` calls both returned internal errors; no live n8n execution or mutation occurred.
- T-406 remains a historical snapshot finding, not yet confirmed against the current draft. Main recorded version `2876a51e-a8f6-4a2e-ac2a-15fab14e4f51` and inactive/unpublished state are stored checkpoint values, not a fresh live read.
- Next: regain read-only n8n access and compare only the relevant Planner/Task Generator/final-task/KB/answer-context/Strategy/Writer/Guard nodes. If the gap persists, port T-407/T-408/T-409 into a separate inactive/unpublished no-I/O n8n harness before any main-graph integration.

## Checkpoint — T-407 request-part lineage contract PASS locally; n8n integration remains gated (2026-10-27)

- Committed source `tests/t407_request_part_lineage_contract.js` was evaluated in an isolated JavaScript contract model: **18/18 cases PASS, 0 failures**. No n8n workflow, LLM, live source, external gateway, or send path was invoked.
- Evidence: [spec 59](phase-specification/59_T407_REQUEST_PART_LINEAGE_CONTRACT_CANDIDATE_2026-10-27.md), [report](backups/t407_local_request_part_lineage_contract_2026-10-27.json), [source](tests/t407_request_part_lineage_contract.js).
- T-407 validates only proposed assignment → task → answer-part lineage and fail-closed handling for missing/duplicate IDs, owner conflicts, or lossy projections. It does not prove these fields exist in the main workflow, nor validate LLM fact extraction/evidence sufficiency.
- T-406's archived-snapshot finding remains PARTIAL until current-draft parity can be read. Latest read-only n8n `search_workflows` and `get_workflow_details` calls returned internal errors; no live workflow mutation or execution took place.
- Main `bale_crm 2` is still recorded at version `2876a51e-a8f6-4a2e-ac2a-15fab14e4f51`, inactive/unpublished, but that is stored checkpoint evidence, not a fresh live read.
- Next: regain read-only access; inspect only the ten request-part data-flow nodes listed in `NEXT_ACTION.md`. If the gap is confirmed, port T-407 to a separate inactive/unpublished no-I/O n8n harness before any integration proposal.

## Checkpoint — T-406 request-part data-flow audit partial; current draft parity blocked (2026-10-27)

- Read-only archived-snapshot finding: Planner assignment-level `request_assignments` does not appear to survive as a stable field-level answer-part map through Task Generator → Build Final Tasks → Knowledge Builder → response-planning context in the 2026-10-14 saved snapshot.
- Evidence: [T-406 spec 58](phase-specification/58_T406_PLANNER_REQUEST_PART_DATAFLOW_AUDIT_2026-10-27.md) and archived snapshot `backups/bale_crm_2_t233_pretest_live_snapshot_2026-10-14.json` (workflow version `260f1654-e0d5-409b-af9c-0e773f595a96`).
- This is **PARTIAL_STATIC_FINDING_CURRENT_DRAFT_PARITY_BLOCKED**, not a live defect confirmation. The recorded current version is `2876a51e-a8f6-4a2e-ac2a-15fab14e4f51`; read-only n8n workflow search/details failed internally in this session. No execution ID; no workflow mutation/execution.
- T-405 / Execution 3276 remains the latest accepted test: 12/12 cases and 42/42 assertions PASS in the isolated synthetic contract model.
- Next: re-read only the relevant Planner/Task Generator/Build Final Tasks/Knowledge Builder/answer-context/Strategy/Guard nodes from the current saved draft. If confirmed, implement and test the additive request-part ledger in a separate no-I/O candidate before any main-graph change.
- Fixed restrictions: no main workflow/caller/child/gateway execution, no Sheet/CRM/Qdrant/Indexer operation, no sender/send path.

## Full completion roadmap added (2026-10-27)

- Ordered release gates and their present status are documented in [SYSTEM_COMPLETION_ROADMAP_2026-10-27.md](SYSTEM_COMPLETION_ROADMAP_2026-10-27.md).
- **Status correction (2026-10-27):** T-380 was already PASS_SCOPED / Execution 2773 / 14/14 assertions on 2026-10-18, with cleanup verified. T-381–T-386 also have scoped passes. The next step is fresh read-only state reconciliation, then T-407/T-408/T-409 in a separate no-I/O n8n harness; Gate 10 remains PARTIAL despite the scoped regressions.
- The official Base-Phase ledger last reconciled on 2026-10-16 remains 15/18 goal groups with scoped positive evidence; AS-10, AS-12 and Retrieval D remain PARTIAL at that recorded checkpoint. R-276 remains PARTIAL and R-278 BLOCKED. New local T-407–T-409 results do not silently close those broad gates.


## Recent completed contract suite

- T-403 / Execution 3272: **17/17 cases, 20/20 assertions PASS** — mapping candidate between T-400 statuses and legacy Knowledge Builder categories. Evidence: [spec 54](phase-specification/54_T403_KNOWLEDGE_BUILDER_T400_STATUS_CROSSWALK_2026-10-26.md).
- T-402 / Execution 3271: **13/13 cases, 24/24 assertions PASS** — caller envelope/result-contract bridge. Evidence: [spec 53](phase-specification/53_T402_CALLER_TO_RETRIEVAL_RESULT_BRIDGE_2026-10-26.md).
- T-401 / Execution 3269: **14/14 cases, 38/38 assertions PASS** — legacy → canonical → compatibility synthetic contract chain. Evidence: [spec 52](phase-specification/52_T401_LEGACY_CANONICAL_COMPATIBILITY_CHAIN_2026-10-26.md).
- Main `bale_crm 2` remains version `2876a51e-a8f6-4a2e-ac2a-15fab14e4f51`, inactive/unpublished and unchanged. None of these tests executed the actual Knowledge Builder, main callers, Product/Service child workflows, or external gateways.

---

## Checkpoint — T-403 Knowledge Builder status mapping crosswalk complete (2026-10-26)

- T-403 / Execution 3272: **17/17 synthetic cases PASS; 20/20 assertions PASS; 0 failures**. Harness `1tWmK0AyiS8xkgd1` stays inactive/unpublished (2 nodes, no I/O/credentials).
- Evidence: [spec 54](phase-specification/54_T403_KNOWLEDGE_BUILDER_T400_STATUS_CROSSWALK_2026-10-26.md), [report](backups/t403_knowledge_builder_status_mapping_execution3272_2026-10-26.json), [source](tests/t403_knowledge_builder_status_mapping_node.js).
- Read-only graph confirms main `bale_crm 2` draft version `2876a51e-a8f6-4a2e-ac2a-15fab14e4f51`, 72 nodes, inactive/unpublished. Its Knowledge Builder collapses structured failures to `error` text and can label `count=0` with no valid domain array as `empty`; T-400's typed result states are not yet integrated.
- Compatibility recommendation: retain legacy `success/empty/error/missing_result` values for existing consumers, but preserve additive `source_status`, `failure_kind`, `error_code`, and bounded message per attempt. `missing_result` stays distinct; invalid schema/request fail closed as `error`.
- Open policy: overall KB status currently incorporates errors from optional as well as required domains, while `required_retrieval_complete` is calculated separately. T-403 documented this but did not approve a policy or alter the graph.

## Checkpoint — T-402 result bridge contract PASS (2026-10-26)

- Execution 3271: **13/13 cases / 24/24 assertions PASS** in the dedicated inactive no-I/O harness `FZ619RDl6C3oZmQx`.
- T-398 mock envelope `data[]` and T-400 `products[]/services[]` are different contracts; direct handoff misses valid success/empty. Transport errors need an explicit marker to avoid application-error classification.
- Evidence: [spec 53](phase-specification/53_T402_CALLER_TO_RETRIEVAL_RESULT_BRIDGE_2026-10-26.md) and [result](backups/t402_result_bridge_execution3271_2026-10-26.json). No real child/caller/gateway ran.

## Checkpoint — T-401 synthetic legacy → canonical → compatibility chain PASS (2026-10-26)

- Execution 3269: **14/14 cases / 38/38 assertions PASS** in inactive harness `xoW3rMBpUGLeeTE2`.
- A T-396-contract-compatible subset mapper was chained with the exact T-399 projection helper; this is end-to-end contract-chain evidence only, not a physical CRM_Final mapping or runtime adapter pass.
- Evidence: [spec 52](phase-specification/52_T401_LEGACY_CANONICAL_COMPATIBILITY_CHAIN_2026-10-26.md) and [result](backups/t401_legacy_canonical_compatibility_execution3269_2026-10-26.json).
- Main `bale_crm 2`, original data tabs, Qdrant, Indexer and sending path were not changed or executed by T-401/T-402/T-403.

---

## Checkpoint — T-399 DATA-010 canonical-to-legacy projection (2026-10-23)

- Execution 3265: **21/21 synthetic cases PASS; 60/60 assertions PASS; 0 failures**.
- Workflow `NyxZioUdlTEfbvu6`, final version `22baa85f-ab4e-4377-bde1-35a1281e707e`; post-run `active=false`, `activeVersionId=null`, two Code/Manual Trigger nodes, no external I/O.
- The candidate projection preserves canonical customer and platform identity separately, current inbound IDs, the five-turn cap, provenance, field-state distinctions, and source refs including those on selected recent turns. Rejected/bad-shape input produces no compatibility payload.
- Evidence: [T-399 specification 50](phase-specification/50_T399_DATA010_COMPATIBILITY_PROJECTION_2026-10-23.md), [Execution 3265 report](backups/t399_data010_projection_execution3265_2026-10-23.json).
- Scope limitation: not the production Build Customer Context node or an end-to-end adapter; no original Sheet or main workflow read/write/invocation. Recent-turn eligibility is conservatively proposed and not yet final product policy.
---

## Checkpoint — T-398 caller-envelope and thrown-child error tests passed (2026-10-23)

- New isolated parent caller harness Execution 3255: **4/4 status-envelope cases PASS; 16/16 assertions PASS**.
- Separate thrown-child error harness Execution 3262: **1/1 case PASS; 3/3 assertions PASS**. Throwing child Execution 3263 returned expected `error`; parent node with `onError=continueRegularOutput` preserved it and allowed the verifier node to run.
- Combined: **5/5 cases, 19/19 assertions PASS**. All four new test workflows were read back inactive/unpublished with 2–7 nodes and no HTTP/Sheets/CRM/Qdrant/sender node.
- Details: [T-398 report](phase-specification/49_T398_MOCK_CALLER_STATUS_AND_THROWN_ERROR_TEST_2026-10-23.md), [execution record](backups/qa_caller_status_harness_t398_2026-10-23.json).
- Limitation: transport error is an explicit synthetic error envelope, not a real network outage; production Product/Service caller/gateway integration remains untested.
- Main `bale_crm 2` remains inactive/unpublished and unchanged. No real sends, production HTTP gateway calls, Sheets/CRM/Qdrant I/O or Product Indexer activity.
---

## Checkpoint — T-399 projection candidate and T-400 retrieval contract guard PASS_SCOPED (2026-10-23)

- **T-399 / Execution 3253:** synthetic legacy-flat CRM row → canonical `crm.customer-context/1.0.0` envelope + separately named compatibility projection; **22/22 cases, 62/62 assertions PASS**. Harness [Ih1qai9ZELfQUAVl](https://desktop-60tp8ff.tail10f800.ts.net/workflow/Ih1qai9ZELfQUAVl), inactive/unpublished, 2 nodes, no external I/O. Evidence: [spec 50](phase-specification/50_DATA010_CANONICAL_PROJECTION_CANDIDATE_T399_2026-10-23.md), [source](tests/qa_data010_canonical_projection_candidate_t399.js), [report](backups/qa_data010_canonical_projection_candidate_execution3253_2026-10-23.json).
- **T-400 / Execution 3254:** proposed retrieval result contract normalizer; **18/18 cases, 42/42 assertions PASS**. Harness [Y0ffcRswvLINF7mL](https://desktop-60tp8ff.tail10f800.ts.net/workflow/Y0ffcRswvLINF7mL), inactive/unpublished, 2 nodes, no external I/O. It separates application errors from transport failures, requires a valid `products[]`/`services[]` array before `empty`, rejects wrong-type/missing arrays and suppresses rows accompanying an error. Evidence: [spec 51](phase-specification/51_T400_RETRIEVAL_RESULT_CONTRACT_GUARD_2026-10-23.md), [source](tests/retrieval_result_contract_guard_t400.js), [report](backups/retrieval_result_contract_guard_execution3254_2026-10-23.json).
- Both PASS results are scoped synthetic contract evidence—not an approved physical schema, not an actual live Sheet adapter, not a fix to the Knowledge Builder, and not actual Execute Workflow failure-propagation proof.
- Actual parent/child stub boundary test remains **NOT TESTED**: the execution request was blocked by tool safety and has no execution ID. Do not repeat or bypass that boundary. Existing Product/Service child workflows and HTTP gateways remain unexecuted.
- DATA-008 still blocks physical mapping for duplicate Customer_State headers. Identity-map physical source, legacy delivery receipt semantics, candidate-JSON field contracts, authoritative Product/Service freshness and approved numeric token/latency targets remain open.
- No original workflow/node/Sheet/source data, Qdrant, Product Indexer, caller, sender or send path was changed or executed. Main `bale_crm 2` remains inactive/unpublished.
---

## Latest diagnostic — T-398 retrieval classification has two reproducible gaps (2026-10-23)

- T-398 / Execution **3250 SUCCESS** in isolated synthetic-only classifier diagnostic: 9 cases; 7 match the target contract, 2 gaps reproduced. Details: [spec 49](phase-specification/49_PARENT_CALLER_RETRIEVAL_CONTRACT_DIAGNOSTIC_2026-10-23.md), [execution report](backups/qa_parent_caller_contract_diagnostic_execution3250_2026-10-23.json), [source](tests/qa_parent_caller_contract_diagnostic_source_3250.js).
- Gap A: application error and transport-like child failure both collapse to `error`; no separate `transport_error` status is retained.
- Gap B: a payload with `count=0` but no required result array is classified as `empty`, even though Product/Service child parsers require `products[]/services[]`.
- Static read-only finding: both child parsers throw if their result array is missing. Four main caller nodes have waitForSubWorkflow=true and no explicit onError/continueOnFail/retryOnFail fields. The saved Knowledge Builder catches direct node lookups and extracts a generic error string, but real Execute Workflow failure propagation is untested.
- A parent/child stub integration harness was created but its execution request was blocked by tool safety checks. Parent: [j5BCnVByOS9Tvqfx](https://desktop-60tp8ff.tail10f800.ts.net/workflow/j5BCnVByOS9Tvqfx); synthetic child stub: [S6a9RaCBjEgzlKLA](https://desktop-60tp8ff.tail10f800.ts.net/workflow/S6a9RaCBjEgzlKLA). Both inactive/unpublished, no execution evidence. Do not bypass the block or count this as a test result.
- Main `bale_crm 2` remains inactive/unpublished and unchanged. No original Product/Service workflow, HTTP gateway, caller, Sheet, CRM, Qdrant, sender or Product Indexer was executed.

---

## Latest checkpoint — T-397 n8n synthetic QA-005 PASS_SCOPED; production integration still gated (2026-10-23)

- **Execution 3249 SUCCESS:** synthetic QA-005 harness `HK5B0zKQJ6E24DqP`; 21/21 scenarios and 56/56 assertions PASS, zero failures.
- Post-run read-back: version `da651a0a-5a31-4c5e-a12e-0a87ec8e399b`, exactly 2 nodes, `active=false`, `activeVersionId=null`, no external I/O node or credentials. Full evidence: [spec 47](phase-specification/47_QA005_DATA010_CONTRACT_REFERENCE_MODEL_2026-10-23.md), [exact Code node source](tests/qa_005_n8n_harness_code_execution3249.js), [execution report](backups/qa_005_contract_reference_model_result_2026-10-23.json), [T-397 entry](TEST_INDEX.md).
- The harness runs only an in-memory contract reference model. It does NOT prove the production adapter, live Google Sheets duplicate-header parsing, main Build Customer Context behavior, or Product/Service parent caller integration.
- Read-only saved-draft crosswalk: [48 DATA-008 duplicate-header consumers](phase-specification/48_DATA008_DUPLICATE_HEADER_CONSUMER_CROSSWALK_READONLY_2026-10-23.md). Eight repeated names feed Build Customer Context; Updated_At had no literal consumer in the inspected main graph. This identifies code consumers, not the actual physical duplicate column to use.
- Saved `bale_crm 2` draft remains version `2876a51e-a8f6-4a2e-ac2a-15fab14e4f51`, 72 nodes, inactive/unpublished and unchanged. Static gaps remain: Customer_State lookup by User_ID only + returnFirstMatch; recent-turn default 20 rather than baseline 5; no current inbound de-dup; loss of message ID/delivery/source metadata in recent projection; customer_exists checks input.User_ID specifically; parser helpers collapse some invalid/missing/null/empty states.
- No live Sheets/CRM/Qdrant/HTTP/caller/sender/Product Indexer execution or write occurred in T-397. Source of truth, physical duplicate-header semantics, candidate-JSON text contracts and token/latency targets remain open.
---

## Read-only Gate update — DATA-008 header consumers and live-draft code gaps (2026-10-23)

- Saved-draft read-only inspection of bale_crm 2: versionId 2876a51e-a8f6-4a2e-ac2a-15fab14e4f51; 72 nodes; active=false; activeVersionId=null.
- Crosswalk: [phase-specification/48_DATA008_DUPLICATE_HEADER_CONSUMER_CROSSWALK_READONLY_2026-10-23.md](phase-specification/48_DATA008_DUPLICATE_HEADER_CONSUMER_CROSSWALK_READONLY_2026-10-23.md). Based on the owner's Gemini report for positions plus a read-only scan of saved node config/code.
- Eight of nine repeated names are direct inputs to Build Customer Context; Updated_At had no literal reference in the saved main graph. This cannot prove physical column identity or global non-use. Google Sheets' duplicate-header serialization was not tested.
- Read-only code gaps remain: Load Customer State filters User_ID only and returns first match; Recent_Turns default is 20, not the agreed 5-turn baseline; current inbound is not filtered from history in the builder; recent items lose Inbound_Message_ID, Delivery_Status and source refs; customer_exists checks input.User_ID instead of resolved Current_User_ID; parse/default helpers collapse some missing/null/empty/invalid-type distinctions; Customer_ID and delivery receipt semantics are not preserved/proven through this projection.
- These are findings, not fixes. No node/workflow/sheet/endpoint/data mutation or execution took place. Main workflow remains inactive and unpublished.
---

## Checkpoint — QA-005 reference-model checks completed; runtime gates remain open (2026-10-23)

- QA-005 reference suite: **21/21 synthetic scenarios PASS; 56/56 assertions PASS; 0 failures**. See [specification 47](phase-specification/47_QA005_DATA010_CONTRACT_REFERENCE_MODEL_2026-10-23.md), [runner](tests/qa_005_contract_reference_model.py), and [result](backups/qa_005_contract_reference_model_result_2026-10-23.json).
- Coverage includes fail-closed scoped identity, cross-tenant platform-ID collision, duplicate-header blocking, 5-turn/current-inbound separation, incomplete history, valid-empty/source-error distinction, delivery receipt, provenance/type semantics, stale data, legacy snapshots, declared JSON type and no fabricated token metrics.
- Evidence label: **PASS_SCOPED_LOCAL_SYNTHETIC_CONTRACT_QA**. Not an n8n execution, production adapter runtime proof or physical Sheet/header mapping approval.
- DATA-008 remains blocked on semantic resolution of duplicated Customer_State headers; DATA-002/006/007 source ownership/freshness and the 24 candidate-JSON text values remain open; parent Product/Service caller tests require no-I/O child stubs; numeric token/latency targets remain open.
- No main workflow, node, Sheet, CRM, Qdrant, endpoint, Product Indexer, caller, sender or live data was changed/read/executed in this QA step.
---

## Checkpoint — Gemini schema inventory reconciled; JSON contract remains partial (2026-10-23)

- Owner supplied Gemini's consolidated code/output report. Reported workbook inventory is 35 tabs: 6 main, 13 V2, 9 scenario TEST, 5 Adapter V1, and 2 audit/report tabs.
- Reported physical header counts reconcile: main=148, V2=214, total=362; the field dictionary has 362 records and counts by source tab reportedly match. The earlier 229 V2 / 377 total came from stale preliminary values for V2_Customer_State (34 vs 21), V2_Scenario_Matrix (15 vs 14), and V2_Adapter_Fixture_Pack (18 vs 17).
- The duplicate-header report for Customer_State shows 9 repeated names; most paired columns differ. Do not delete/rename or map these fields by name until consumers and semantic roles are resolved.
- JSON audit is **PARTIAL**, not a demonstrated malformed-JSON defect: heuristic mistakenly classifies 36 cells in a narrative/report column as “needs contract.” Excluding that false-positive column leaves 24 ordinary-text values in candidate JSON fields; these are not malformed JSON by that fact alone and require contract classification in isolated QA. No additional general Gemini audit or serial fixture collection is needed.
- Interpretation and follow-up are in [46](phase-specification/46_GEMINI_ONE_PASS_AUDIT_INTERPRETATION_2026-10-23.md), with current safe steps in [NEXT_ACTION.md](NEXT_ACTION.md).
- Main `bale_crm 2` remains inactive/unpublished and unchanged. No live send, caller/sender execution, original data tab changes, Qdrant write, Product Indexer execution or workflow mutation occurred.

---

---

## Checkpoint — One-pass Gemini schema audit prepared (2026-10-23)

- To minimize owner time in Gemini, one consolidated, read-only workbook audit is prepared in [plan 45](phase-specification/45_SINGLE_GEMINI_SCHEMA_AUDIT_PLAN_2026-10-23.md). It covers exact headers/positions, duplicate-header counts and safe aggregate comparison, CRM_Final vs V2_Legacy_CRM_Final, aggregate field profiles, source-role candidates, and a Persian field dictionary.
- The complete paste-ready prompt was delivered as `Gemini_One_Pass_Schema_Audit_FA.txt` in the conversation. Gemini is permitted to add only `V2_SCHEMA_AUDIT_FA` and `V2_FIELD_DICTIONARY_FA` (or suffixed names if already present); no existing tab may be changed. Customer row values/messages must not be included.
- **Status: prompt prepared, not yet executed/verified by this assistant.** Wait for the owner's single consolidated Gemini report before reconciling DATA-008/DATA-006/DATA-002/DATA-007. Do not request FX-009…FX-018 serially.
- This Google Sheets audit cannot prove n8n runtime wiring, Qdrant source/freshness, endpoint tenant enforcement, or adapter runtime PASS. Those remain explicitly unverified.
- Main workflow `bale_crm 2` remains inactive/unpublished and unchanged. No live send, caller/sender execution, external write, or Product Indexer operation is authorized by this step.

---

## Checkpoint — Persian-first data organization standard + V2 test tabs copied (2026-10-22)

- Owner requirement recorded in [standard 44](phase-specification/44_PERSIAN_FIRST_DATA_ORGANIZATION_STANDARD_2026-10-22.md): Persian explanations/management labels by default, stable machine keys where required by n8n/API, no duplicated bilingual columns, compact normalized storage, explicit multi-business/customer scope, and separate raw history vs snapshots/summaries/search indexes.
- The 49-field CRM_Final draft crosswalk now includes a proposed Persian display label for each reported header (document 14). These are documentation labels only; no physical headers were renamed and DATA-006/DATA-008 remain open pending source/header reconciliation.
- V2 workbook: owner shared Gemini's read-back report saying all 13 `V2_*` tabs were copied into `Bale_CRM_Test` with expected reported row/column counts and original/TEST_/Adapter V1 tabs untouched. Evidence class is **GEMINI-REPORT**; no direct cell-by-cell or n8n integration verification is implied.
- The V2 tabs are synthetic test fixtures only. Do not rename, merge into production, alter original tabs, connect them to the main path or infer adapter runtime PASS from the copy report.
- Next safe work remains documentary: DATA-008/006 physical-header reconciliation (especially the duplicate Customer_State headers), DATA-002/007 source-of-truth ownership/freshness, then contract alignment and one no-I/O QA-005 suite.
- Main `bale_crm 2` remains inactive/unpublished and unchanged. No live send, caller/sender execution, Sheets/Qdrant write, Product Indexer execution or workflow mutation occurred as part of this checkpoint.

---

## Checkpoint — Goal/task plan complete; Gate 1 logical contracts drafted (2026-10-22)

- **Planning baseline:** G1–G19 are mapped to 62 unique task IDs. Validation read-back confirmed 62 backlog headings and 62 normalized-register entries, unique IDs, no missing/extra IDs.
- **New first-Gate-1 drafts are now present:**
  - DATA-010 canonical context envelope/compatibility projection: `phase-specification/37_DATA_010_CANONICAL_CONTEXT_SCHEMA_DRAFT_2026-10-22.md`.
  - SCOPE-001 domain/source capability matrix: `phase-specification/38_SCOPE_001_DOMAIN_SOURCE_CAPABILITY_MATRIX_DRAFT_2026-10-22.md`.
  - ID-001 Business/Channel/Platform identity bridge: `phase-specification/39_ID_001_IDENTITY_BRIDGE_CONTRACT_DRAFT_2026-10-22.md`.
  - CFG-001 business-specific configuration semantics: `phase-specification/40_CFG_001_BUSINESS_CONFIG_CONTRACT_DRAFT_2026-10-22.md`.
  - ARCH-001 multi-Agent roles/orchestration/provider budget: `phase-specification/41_ARCH_001_MULTI_AGENT_ORCHESTRATION_BUDGET_CONTRACT_DRAFT_2026-10-22.md`.
- These are **logical drafts** and explicitly not approval/implementation. Key current read-only finding: `Build Customer Context` expects flat legacy input types and currently discards canonical Customer_ID, inbound IDs and some provenance in its output; the draft contract records this gap but no main node was changed.
- Adapter FX-001…FX-008 static contract audit stays scoped to Execution 3125; 18/20 structural assertions pass, 21 findings/11 blockers. It is not adapter runtime evidence. Stop collecting FX-009…FX-018 one-by-one; use T-396 as a baseline only after DATA-010/ID-001 schema alignment.
- Next: finalize non-destructive DATA-008 physical header/field crosswalk and DATA-002/006/007 source-of-truth decisions using existing owner-returned evidence; then reconcile/approve DATA-010/SCOPE-001/ID-001/CFG-001/ARCH-001 and prepare a compact no-I/O QA-005 regression.
- No original Google Sheet, TEST_ tab, main workflow `bale_crm 2`, caller/sender, Qdrant or Product Indexer was changed or executed by these design updates. Main workflow remains inactive/unpublished.

- Additional Gate 1 findings/crosswalk now published: `phase-specification/42_GATE1_READONLY_WORKFLOW_SOURCE_FINDINGS_2026-10-22.md` and `phase-specification/43_DATA_002_006_007_SOURCE_OF_TRUTH_CROSSWALK_DRAFT_2026-10-22.md`. They document no-filter/first-row business config, User_ID-only Customer_State/CRM lookups, and all source-of-truth uncertainty; neither main graph nor physical Sheets were changed.

---

## Checkpoint — Goal/task completeness baseline recorded; implementation entry stays gated (2026-10-22)

- Owner-directed change: finish the goals and all required tasks before starting main implementation. The goal/task documentation baseline is now consolidated in `phase-specification/36_GOAL_TASK_COMPLETENESS_AUDIT_2026-10-22.md`: G1–G19 crosswalked; backlog contains 62 unique IDs; priorities, phases, dependencies, acceptance and evidence statuses normalized. New tasks: SPEC-002, SCOPE-001, ID-001, CFG-001, ARCH-001, DATA-010, QA-005, and conditional PERF-002.
- This closes the **documentation baseline**, not implementation or release. Gate 1 still blocks main-workflow changes: DATA-008 physical header ambiguity, DATA-006/002/007 source map, DATA-010 canonical Context schema, ID-001 identity bridge and SCOPE-001 approved domain/source matrix.
- Adapter fixture audit Execution 3125, harness `Qa8xMXYYBfOLI4cD`, now evaluates FX-001…FX-008. Result 18/20 static structural assertions pass, 21 findings / 11 blockers. Evidence: `backups/fx_adapter_fixture_audit_execution3125_2026-10-22.json`. It is not an adapter runtime PASS.
- Decision: no more serial Gemini read-back of FX-009…FX-018. The first eight expose enough system-level fixture/schema issues; use T-396 as the contract starting point and only build corrected no-I/O QA-005 cases once DATA-010/ID-001 are defined.
- No main workflow, original Sheet, TEST_ tab, caller/sender, Qdrant or Product Indexer changed. Audit workflow remains inactive/unpublished, 2 nodes, no credentials or external I/O. Main `bale_crm 2` remains untouched/inactive/unpublished.

---

## Historical checkpoint — Decision to stop repeated Gemini fixture retrieval (Execution 3125, 2026-10-22; superseded by Gate 1 contract drafts below)

- Owner asked whether this amount of back-and-forth is necessary. Decision: **no**. Stop requesting FX-009…FX-018 one pair at a time; eight rows already expose systemic fixture-contract defects. Do not create more repeated retrieval prompts unless a specifically missing test needs one.
- The audit workflow is `Qa8xMXYYBfOLI4cD`, renamed `CRM — Adapter Fixture FX-001 to FX-008 Integrity Audit (Synthetic, No I/O)`; two nodes; inactive/unpublished; no credentials or external I/O. Latest execution 3125 succeeded. 20 structural assertions: 18 pass, 2 fail (FX-005/006 missing required history input); 21 findings, 11 blockers. Evidence: `backups/fx_adapter_fixture_audit_execution3125_2026-10-22.json`.
- Key systemic problems: Gemini expected schema differs from existing T-396 adapter output; rejected FX-002/004 still contain populated contexts; several fixtures state `Response_Status=sent` without source evidence; history records are missing for FX-005/006; no explicit User_ID-to-Customer_ID link; FX-003 lacks a tenant-decoy row. FX-007 correctly keeps insight separate from Facts but derives Needs from current inbound text; FX-008 labels preference evidence as unknown but provenance shape remains unspecified.
- Decision record: `phase-specification/35_DECISION_STOP_FIXTURE_HARVEST_USE_T396_BASELINE_2026-10-22.md`.
- Next step: take the existing T-396 contract/harness as baseline; define canonical schema once and add a small corrected no-I/O regression suite for only uncovered gaps. Do not alter `bale_crm 2`, original or existing TEST_ Sheets, callers, sender, Qdrant or Product Indexer. No actual-vs-expected adapter runtime comparison has been completed.

---

## Superseded historical checkpoint — Repeated FX-005/006 read-back (2026-10-22; do not act on this next-step text)

- User's latest message repeats the exact two complete fixture rows `FX-005_FIVE_COMPLETE_RECENT_TURNS` and `FX-006_INCOMPLETE_RECENT_TURN`; no new fixture IDs were delivered. Do not re-run or count them as new evidence.
- Latest relevant audit remains FX-AUDIT-002 / n8n Execution 3122: harness `Qa8xMXYYBfOLI4cD` (renamed to FX-001–FX-006 audit), inactive/unpublished, 2 nodes, no external I/O. 12/14 structural assertions passed; 15 findings with 9 blockers. Evidence: `backups/fx_adapter_fixture_audit_execution3122_2026-10-22.json`. Findings: `phase-specification/33_ADAPTER_FIXTURE_AUDIT_FX001_FX006_2026-10-22.md`.
- Prompts #31 was originally fixed to FX-005/006 and invited repetitive retrieval. A targeted **prompt #34** is now available at `phase-specification/34_GEMINI_READBACK_FX007_FX008_PROMPT.md`, and NEXT_ACTION/README point to it. Run only this next, requesting FX-007 and FX-008 directly from the existing Google Sheets tab, read-only.
- Newest checkpoint after prompt #34 commit. No Google Sheets data changed. No actual-vs-expected adapter runtime comparison has happened. Wait for FX-007/008 output, then continue pairs FX-009/010, FX-011/012, FX-013/014, FX-015/016 and FX-017/018.
- Safety: `bale_crm 2` and all main workflows remain untouched and inactive/unpublished; no callers/senders, Sheets writes, Qdrant or Product Indexer execution.

---

## Checkpoint — C11 rollover contract PASS_SCOPED (Execution 3036, 2026-10-22)

- Prompt #26 header report is recorded in `phase-specification/24_GEMINI_SHEETS_AUDIT_REPORT_2026-10-21.md`; the duplicate-header contradiction is detailed in `phase-specification/27_GEMINI_HEADER_RECONCILIATION_FINDINGS_2026-10-21.md`. `Customer_State` still lists nine repeated header names; do not map/edit that tab by header name.
- C11 harness created: `CRM — C11 Summary and Current State Rollover (Synthetic, No I/O)`, ID `BXaRseRPdqNAkfrT`, version `871d66e7-21e2-412e-8b60-b70ab23dc3f6`; Execution 3036. Result: **7/7 cases, 23/23 assertions, 0 failures**. Evidence: `backups/c11_summary_current_state_rollover_execution3036_2026-10-22.json`.
- Post-run read-back: inactive, activeVersionId=null, same version and two-node graph; no credentials or I/O nodes. Verified confirmed-delivery roll-forward, failed/unknown/pending gating, duplicate replay, Business_ID/customer scoping, and fail-closed provenance.
- Limitation: in-memory contract only; it does not prove main-workflow implementation or Google Sheets writes. T-391/T-396 remain prior scoped passes; do not rerun without distinct coverage.
- Next: complete logical crosswalk/source-of-truth decisions for `CRM_Final`, `product`, `Services` and business configuration. Keep `Customer_State` duplicate-header conflict open and read-only. No new Gemini prompt needed immediately; no main workflow, caller, sender, Sheet, Qdrant or Indexer run/change.

---

## Checkpoint — Prompt #26 header inventory returned; Customer_State duplicate-header conflict found (2026-10-21)

- Prompt **#26** returned the ordered header inventory and a 47-item QA ledger. Full reconciliation: `phase-specification/27_GEMINI_HEADER_RECONCILIATION_FINDINGS_2026-10-21.md`.
- Important contradiction: the supplied 58-column `Customer_State` list repeats 9 header names (10 extra occurrences), including `Memory_Version` in positions 29, 30 and 50. Gemini's claim that all original tabs have zero duplicates is therefore not consistent with its own list.
- Status: DATA-008 = ordered inventory reported; duplicate-header conflict and physical n8n crosswalk still open. DATA-003 = 47 assertions itemized/reported PASS, but underlying row-level values are not independently verified. 19 scenario assertions across 18 rows are explained by two assertions mapped to SCN-18.
- Continue the draft mapping for `CRM_Final` and unambiguous original catalogs/config tabs. Do not map `Customer_State` by duplicate header name or change any original tab. Then proceed with C11 using a synthetic no-I/O harness. T-391/T-396 are already scoped passes and must not be repeated without new coverage.
- Safety: no Sheet or workflow was changed in this reconciliation. Main `bale_crm 2` remains inactive/unpublished; no caller, sender, Indexer or Qdrant write path may be run.

---

## Superseded checkpoint — before prompt #26 header report (2026-10-21)

- Owner returned Gemini report for `Bale_CRM_Test`; summarized in `phase-specification/24_GEMINI_SHEETS_AUDIT_REPORT_2026-10-21.md`. Gemini reports six original tabs (CRM_Final 49 columns / 6 data rows; Customer_State 58 / 1; product 8 / 20; Services 11 / 50; Business_Config_Master 20 / 1; Business Profile 2 / 10) and nine newly created TEST_ tabs with row counts recorded in the report.
- Reported synthetic layer: 2 businesses, 8 customers, 24 paired exchanges, 8 products, 8 services/courses, 10 purchases, 8 identity mappings, 18 scenarios and 8 legacy-shaped synthetic rows. Gemini reports all nine TEST_ header checks PASS and 47/47 QA checks PASS (0 FAIL, 0 not-checkable), plus zero blank/duplicate headers in the six original tabs.
- Evidence limitation: literal ordered header strings for the six original tabs and the assertion-by-assertion QA ledger were not included. Results remain owner-returned, not independently verified; n8n field mappings are not established by this report.
- Status: DATA-008 `INVENTORY_COUNTS_REPORTED; HEADER_ENUMERATION_PENDING`; DATA-003 `SYNTHETIC_LAYER_AND_QA_REPORTED_PASS_47_OF_47; EVIDENCE_ITEMIZATION_PENDING`; DATA-001 remains PARTIAL; DATA-002/006/007 remain open/draft for source/semantic mapping.
- Follow-up prompt: `phase-specification/26_GEMINI_EXACT_HEADER_INVENTORY_PROMPT.md`. No n8n workflow, Google Sheet cell, Qdrant point, real message or sender was changed by this assistant; report is owner-returned, not independently read from Sheets.


- Added canonical goal/task closure register: `phase-specification/22_MASTER_GOAL_AND_TASK_CLOSURE_PLAN.md`; it separates owner goals, task IDs, scoped test evidence, implementation gaps and release gates. Scope/backlog/traceability/index/next-action docs were aligned. Documentation only; no n8n workflow, Google Sheet, database or test harness was changed in this reconciliation.

- T-396 / Execution 3021: PASS_SCOPED_LEGACY_CUSTOMER_CONTEXT_ADAPTER_CONTRACT_SIMULATION; 15/15 cases, 41/41 assertions, zero failures.
- Harness 5yJEHqrfwJHHlVwK post-run read-back: inactive, activeVersionId=null, same version 067ef00a-661b-460c-b85d-da006d056211, 3 Manual Trigger/Code nodes, no external I/O. Execution history contains 3021.
- Output verified externalIO=false, liveStorageReads=false, liveStorageWrites=false, realDelivery=false.
- Evidence: backups/legacy_customer_context_adapter_t396_execution3021_2026-10-21.json.
- T-396 only verifies the synthetic legacy-row-to-context adapter; it does not prove physical header mapping. Prompt #26 subsequently returned an ordered-header inventory, but the supplied Customer_State list contradicts the report's zero-duplicate claim and the physical node-to-column crosswalk remains unverified. DATA-008 current status is `ORDERED_HEADERS_REPORTED; CUSTOMER_STATE_DUPLICATE_HEADER_CONFLICT_OPEN; PHYSICAL_N8N_CROSSWALK_NOT_VERIFIED`.
- This old follow-up action is superseded. Do not rerun prompt #18/#26 by default; use current `NEXT_ACTION.md` and Gate 1 crosswalk docs 42/43. No original Sheet or main workflow change is implied.

---

## اصلاح جهت فاز — دادهٔ آزمایشی، نه schema نهایی (2026-10-20)

- مالک روشن کرد شیت‌های فعلی فقط برای فراهم‌کردن دادهٔ اولیهٔ تست ساخته شده‌اند؛ نباید schema نهایی از روی آن‌ها فرض شود.
- Gemini فقط دسترسی به Google Sheets دارد. وظیفه‌اش ممیزی شواهد موجود، تشخیص پوشش/شکاف برای شبیه‌سازی یک کسب‌وکار که حدود یک ماه فعال بوده، و پیشنهاد مجموعه‌دادهٔ مصنوعی تکمیلی است؛ نه بررسی n8n.
- پرامپت `phase-specification/04_GEMINI_SHEETS_AUDIT_PROMPT.md` بازنویسی و در GitHub read-back شد. صراحتاً READ-ONLY است و ساختن/افزودن داده را ممنوع می‌کند.
- تسک `DATA-003` برای طراحی بستهٔ دادهٔ مصنوعی یک‌ماهه پس از گزارش Gemini اضافه شد. هنوز هیچ داده یا tab جدیدی ایجاد نشده و هیچ workflow/شیت عملیاتی تغییر نکرده است.
- اقدام بعدی: اجرای پرامپت Gemini، برگرداندن گزارش، و سپس نهایی‌سازی محدوده و backlog. وضعیت live n8n در این گام مجدداً تأیید نشده است.

---

## مشخصات فاز — DRAFT ثبت شد (2026-10-20)

- پوشهٔ مستقل مستندات: `phase-specification/` در مخزن حافظهٔ GitHub؛ شامل goals/scope، مدل داده و حافظه، backlog/acceptance، پرامپت Gemini و open questions.
- مرحلهٔ فعلی، جمع‌آوری واقعی ساختار شیت و بستن نیازمندی‌هاست؛ هیچ تغییر در Workflow یا شیت عملیاتی انجام نشده است.
- اقدام بعدی: اجرای پرامپت فقط‌خواندنی Gemini در `phase-specification/04_GEMINI_SHEETS_AUDIT_PROMPT.md` و استفاده از گزارش آن برای تکمیل `DATA-002`.
- درخواست زندهٔ خواندن n8n در این نوبت timeout داد؛ بنابراین این checkpoint فقط وضعیت اسناد را گزارش می‌کند و ادعای read-back تازهٔ Workflow ندارد.

---

## Latest checkpoint — T-390 recent-reference stability (2026-10-20)

- Owner's intended architecture confirmed: a short recent-conversation window is a separate continuity layer, alongside durable customer memory and rolling conversation summary. It is specifically for recent referents such as «اون یکی».
- Current data representation stores each recent turn as an inbound customer message plus paired assistant response. Baseline: **5 prior completed exchanges**; 10 is a comparison option, not the default.
- Real Groq synthetic test in inactive workflow `MKfXWXvbp8WydcLL`, execution 3016. Evidence: `backups/bale_crm_2_t390_recent_reference_stability_5v10_2026-10-20.json`.
- Actual result: current prompt exposing only the last 2 turns asked for clarification. With 5 turns visible and the comparison still within T002–T006, the model resolved «اون یکی» to `کارشناسی رنگ` and cited T002. When the comparison was outside the 5-turn window, it asked for clarification. In the 10-turn control, the older comparison was visible but the model still asked for clarification after six intervening exchanges; 10 therefore does not guarantee reference recovery.
- **Decision:** keep the short window; don't delete it. The test supports a 5-exchange baseline for near-term continuity, plus fail-closed clarification outside/uncertain. Don't automatically send 10 exchanges to every agent. Next priorities: scoped recent-reference projection and correct rolling `Conversation_Summary`/`Current_State` updates after successful delivery.
- Main workflow `bale_crm 2` version `c1c3005f-04cf-4aa6-9300-ceb612318b74` remains inactive/unpublished and unmodified by T-390. No parent/caller/sender, CRM/Sheets/Qdrant writes, live HTTP gateway or Product Indexer execution.

Evidence: [T-390 report](backups/bale_crm_2_t390_recent_reference_stability_5v10_2026-10-20.json) · [Customer context notes](CUSTOMER_CONTEXT_TEST_FIXTURES.md) · [Roadmap](ANSWER_SYSTEM_COMPLETION_ROADMAP.md)

---

## Latest checkpoint — T-389 actual LLM context probe, T-388 window structure (2026-10-20)

- T-389 evidence: `backups/bale_crm_2_t389_actual_llm_context_window_probe_2026-10-20.json`, result `PARTIAL_DESIGN_FINDING`.
- Real Groq `openai/gpt-oss-120b` calls ran through isolated workflow `vzcLr8GaMShgjSdU` on synthetic data only. It is inactive/unpublished, 4 nodes / 3 connection sources. Main `bale_crm 2` was not executed or modified by these tests.
- With fresh `Conversation_Summary` and `Current_State`, current prompt + 5-turn builder surfaced “Castrol 10W40 vs Total 10W40” in the analyst's pending-decision fact (1,161 prompt tokens; valid JSON).
- With stale summary/state, current 5 and current 10-turn builder both used exactly 975 prompt tokens and did not surface both options because this role's prompt slices recent turns to the latest 2. Candidate full-window 5 used 1,083 prompt tokens; candidate full-window 10 used 1,262 (+179), but even the 10-turn candidate did not explicitly surface both names within the analyst's five relevant facts.
- Decision: do not add a third recent-window summary or change the raw window to 10 yet. Prioritize tests for keeping rolling `Conversation_Summary` and `Current_State` accurate after every successfully delivered reply; current inbound stays separate, and undelivered messages must not be persisted as sent. Repeat 5-turn positive and stale-summary negative controls after that update contract is tested.
- Groq TPM limited one subcall in execution 3011; candidate-10 case succeeded separately in execution 3012. An initial 512 completion-token run (3010) was truncated and excluded from grading. Use 768-token cap as in the main role.
- Caller correction from owner stands: both Product Lookup caller nodes work in the owner's manual test; no edit is recommended based only on serialized `=ID`. R-276 remains PARTIAL for safe parent-level child-output mocking only.

Main `bale_crm 2`: version `c1c3005f-04cf-4aa6-9300-ceb612318b74`, inactive/unpublished, 72 nodes / 71 connection sources. All test workflows inactive/unpublished. No parent caller, sender, CRM/Sheets/Qdrant write, HTTP business gateway, Product Indexer or `mode=index` run.

Links: [T-389 evidence](backups/bale_crm_2_t389_actual_llm_context_window_probe_2026-10-20.json) · [Customer context test notes](CUSTOMER_CONTEXT_TEST_FIXTURES.md) · [Roadmap](ANSWER_SYSTEM_COMPLETION_ROADMAP.md)

---

## Latest checkpoint — T-388 context window 5 vs 10; owner-verified caller behavior (2026-10-20)

- **T-388 PASS_SCOPED_CONTEXT_SHAPE_AND_PROJECTION:** inactive no-I/O harness `CAfDOOECfyg9IkTc`; final executions 3008 (5-turn) and 3009 (10-turn) succeeded. Exact current main `Build Customer Context` source was copied into the harness. Evidence: `backups/bale_crm_2_t388_customer_context_window_5v10_2026-10-20.json`.
- 5 prior turns = T007–T011; 10 = T002–T011. Current inbound T012 is separately preserved. Context JSON grew from 3,353 to 4,168 characters (+815) in this synthetic example; character count is not token usage.
- Prompt projection finding: Planner Agent includes only the latest 3 turns, Customer State & Style Analyst latest 2, and CRM Question Prioritizer latest 3. Thus configuring max_turns to 5 vs 10 yields identical role-specific recent-turn projections in the current prompts. An accurate `Conversation_Summary` preserves both comparison options in the test; under a stale-summary/current-state negative control, the current prompt projections lose one option even with the 10-turn builder. A candidate simulation forwarding all configured turns recovers T005 only in the 10-turn case, but no LLM answer was run.
- No provider-token count or answer-quality result: the relevant Groq answer-agent model nodes carry a pending-credential note. C3/D3 remain open and no production-readiness claim is made.
- **Caller correction from owner:** owner manually verified both `Call 'Product Lookup'` and `Call 'Product Lookup'1` work, including re-entering the same code. The serialized leading `=` observation is not a proven defect and is not an action item. R-276 remains PARTIAL only because safe parent Execute Workflow output mocking is unavailable; use no-I/O child stubs in a separate parent test copy.
- Main `bale_crm 2` currently remains inactive/unpublished at version `c1c3005f-04cf-4aa6-9300-ceb612318b74`, 72 nodes / 71 connection sources. Isolated window harness remains inactive/unpublished, 8 nodes / 6 connection sources. No main workflow/caller/sender, external HTTP, CRM/Sheets/Qdrant write, Product Indexer or `mode=index` execution occurred.

Links: [T-388 evidence](backups/bale_crm_2_t388_customer_context_window_5v10_2026-10-20.json) · [Customer context test notes](CUSTOMER_CONTEXT_TEST_FIXTURES.md) · [Roadmap](ANSWER_SYSTEM_COMPLETION_ROADMAP.md)

---

## Latest checkpoint — two-layer customer memory design + read-only caller audit (2026-10-19)

- User clarified the intended memory model: no full-history replay. `Memory_Summary` = durable sourced customer memory; `Conversation_Summary` = current thread state; `Recent_Turns` = short configurable window (baseline 5 prior completed turns, compare 10); current inbound request always passed separately.
- Fixture/docs committed: `CUSTOMER_CONTEXT_TEST_FIXTURES.md` and `fixtures/customer_context_two_layer_testdata_2026-10-19.json`. Workbook in current chat: `CRM_Customer_Context_Test_Fixture.xlsx`. 3 synthetic users, 17 turns, and 20 C/D scenarios; no real customer data and no test execution.
- Main `bale_crm 2` ID `5JoiNHqrA5YFLnYS`, version `f09ebfdb-9ca8-48b1-9ba0-89f4ad86c11a`, remains inactive/unpublished (72 nodes / 71 connection sources).
- Recent-turn implementation detail: `Build Customer Context` falls back to 20 turns if `Recent_Turns.max_turns` is absent; Planner Agent projects only the latest 3 turns and Customer State & Style Analyst only the latest 2. These are existing parameters, not validated policy; compare explicit 5- and 10-turn configurations.
- Read-only schema finding: `Load Customer State` reads `Customer_State` using `User_ID` and `returnFirstMatch=true`. `Build Customer Context` consumes nested JSON inputs such as `Profile`, `Facts`, `Preferences`, `Current_State`, `Purchase_History`, `Service_History`, `Recent_Turns` and `Automation_State`. The proposed first schema is mostly flat and combines turn columns with customer-wide facts; fields such as Age/Gender/City and flat purchase/service fields will not be merged automatically. A mapping contract is needed before implementation. Preferred test shape: one row per customer in `Customer_State`, separate one-row-per-turn `Conversation_Log`.
- Read-back found no outgoing main connection from `Response Guard`; summary write-back after confirmed delivery is not present/proven in this workflow.
- Caller status corrected after owner test: `Call 'Product Lookup'` and `Call 'Product Lookup'1` both work; replacing the code with identical code did not reproduce a failure. Do not edit these nodes based on the serialized `=ID` display alone. R-276 remains a test-isolation blocker because Product/Service child workflows contain HTTP POST search gateways and the current test interface cannot safely mock parent Execute Workflow return values.
- Current roadmap supersedes the previous count: **46 planned scenario slots** (A=5, B=10, C=12, D=8, E=5, F=6). R-276 remains PARTIAL; R-278 remains BLOCKED.

**No new n8n executions or workflow changes were made.** No main/caller/sender runs, messages, CRM/Sheets/Qdrant writes, `mode=index`, Product Indexer mutation, activation or publication.

---
## Latest checkpoint — T-387 retrieval adapter contract harness PASS_SCOPED (2026-10-19)

- Created inactive, two-node workflow **CRM — Retrieval Adapter Contract Harness (No I/O)**, ID `hXNzSjTUojpkMHDL`, version `c04ff3f1-9671-4878-ad1b-c07ceb76ad62`; validated before creation.
- Executions 2977–2981 PASS for five synthetic contract cases: valid normalized record, unsupported-domain rejection, valid-empty result, source error kept distinct from empty, and `mode=index` rejection. All outputs explicitly report no source I/O, writes or indexing.
- Artifact: `backups/bale_crm_2_t387_retrieval_adapter_contract_harness_2026-10-19.json`; full plan: `ANSWER_SYSTEM_COMPLETION_ROADMAP.md`.
- Scope limit: this is a contract normalizer, not a real retrieval adapter. It does not query a real non-Product/Service source. R-278 remains BLOCKED until an approved source/schema is identified; R-276 remains PARTIAL.
- Roadmap: 44 initial scenario slots; five now have scoped synthetic contract evidence, leaving at most 39 before artifact-level deduplication. Do not equate this with 39 guaranteed executions.
- Final read-back: workflow inactive, activeVersionId=null, two nodes, one connection-source entry, exactly five test executions. No other workflow or external system was changed.

## Roadmap update — answer system completion plan (2026-10-19)

- See [ANSWER_SYSTEM_COMPLETION_ROADMAP.md](ANSWER_SYSTEM_COMPLETION_ROADMAP.md) for the new categorized minimum test inventory: 44 scenario slots across field/capability safety, retrieval adapter, recent-history/preferences, token-budget quality, caller-error isolation, and integration.
- History coverage is a material gap: the current evidence does not prove end-to-end retrieval of the last 5/10 messages, durable customer preferences, or full customer behavior. Phase 3's event-store adapter is interface-only and is not a customer-history store or the missing R-278 retrieval adapter.
- The next safe work is source/schema inventory, accepted-artifact deduplication, and a separate inactive/no-write adapter contract harness. Do not claim R-278 PASS without an approved real source. Do not run callers or enable production side effects.

## Current continuation note — T-386 PASS_SCOPED; final audit complete (2026-10-19)

- **Snapshot:** `backups/bale_crm_2_t386_live_recheck_pretest_snapshot_2026-10-19.json`; pretest reconciliation matched, snapshot commit `b0847707f98250a1e7f88c98d43beca46404b4e9`.
- **Negative Execution 2934 — PASS 9/9:** standalone “در دسترس است” was removed when S2 Availability was absent; Inventory=4, S1.Availability/Duration and S2.Duration=7 were retained; S2 evidence excluded Availability; one specific S2 unresolved remained; final `partial / review_required`.
- **Negative Execution 2935 — PASS_SCOPED:** standalone “قابل رزرو است” was removed with equivalent safe result. The initial evaluator 9/10 included an overbroad check that rejected any Availability in covered_requests, including valid S1 coverage; row-scoped review of the actual Guard output passes all 10 criteria. Groq-only runData reads for executions 2934/2935 showed no Groq nodes.
- **Positive Execution 2953 — PASS 10/10:** S2 explicitly `Availability=موجود`; the supported alternate phrase “در دسترس است” and Duration=7 remained, both service rows retained their own Availability/Duration evidence, unresolved empty, `complete / guard passed`. All six AI Agent outputs were pinned; a successful Groq-only runData query returned no runs for the six Groq model nodes.
- **Final live audit PASS:** main `bale_crm 2` remains version `f09ebfdb-9ca8-48b1-9ba0-89f4ad86c11a`, inactive/unpublished, 72 nodes / 71 connection sources, Guard 87,261 chars; graph, node inventory and selected answer-path parameters match the snapshot. Harness is inactive/unpublished, version `1eeb68c1-cd52-4575-b3e0-f6c3146fa8fd`, 23/22, fixture 4,388 chars and reduced Guard 78,979 chars; graph and all touched parameters restored exactly. Product Indexer is unchanged: draft `409272f2-39c5-4dca-a3a8-154cd040533f`, active `38f32a65-5c5e-456c-b565-893d197fc7e6`, 15/12. Final in-flight searches returned zero for all three workflows.
- **Decision:** no candidate and no main Guard update. No main/caller/sender execution, real messages, CRM/Sheets/Qdrant writes, `mode=index`, Product Indexer mutation, activation or publication. Gate 10 remains PARTIAL; R-276 PARTIAL, R-278 BLOCKED; no production-readiness claim.
- Full result: `backups/bale_crm_2_t386_alternate_availability_phrases_result_2026-10-19.json`.

## Latest checkpoint — T-385 PASS_SCOPED; standalone Availability claim removed (2026-10-19)

- **Baseline / Execution 2891:** the original Guard kept a false standalone statement that the air-filter service was available, although its Availability field was absent. S2's Duration and P1 Inventory were valid; only S2 Availability was unresolved.
- **Target candidate / Execution 2893 — PASS, 8/8 assertions; positive control / Execution 2898 — PASS, 12/12.** In the target, S1 positive Availability and Duration=25 minutes remained; S2's standalone positive Availability sentence was replaced with explicit missing-data disclosure; S2 Duration=7 minutes and P1 Inventory=4 were preserved; evidence retained S1.Availability/Duration and only S2.Duration; exactly one S2-specific Availability unresolved remained; final `partial / review_required`. The positive control preserved S1 available and S2 explicitly unavailable, both Durations, row-specific evidence, `complete / guard passed`. No Groq model node executed in either accepted run.
- **Current live draft:** main `bale_crm 2` now has version `f09ebfdb-9ca8-48b1-9ba0-89f4ad86c11a`, inactive/unpublished, 72 nodes / 71 connection-source entries, Guard length 87,261 chars; the current code includes the standalone row-level sanitization branch. The docs had still listed the prior T-384 version when this preflight was made; current live state was re-read before recording.
- One additional diagnostic run / Execution 2904 is excluded from the acceptance count because the harness state changed during shared-session work; subsequent readback showed it back on the reduced Guard. The accepted T-385 results are 2893 and 2898.
- **Cleanup verified:** harness restored to original fixture (4,388 chars) and reduced Guard (78,979 chars), inactive/unpublished with 23/22 nodes/connections. Product Indexer unchanged: draft `409272f2-39c5-4dca-a3a8-154cd040533f`, active `38f32a65-5c5e-456c-b565-893d197fc7e6`. No main workflow execution, sender, real messages, data writes, `mode=index`, activation or publication.
- Evidence: `backups/bale_crm_2_t385_pretest_snapshot_2026-10-19.json` and `backups/bale_crm_2_t385_standalone_availability_claim_result_2026-10-19.json`.
- **Next:** T-386 validates standalone alternate Availability phrasings (e.g. “در دسترس است” and “قابل رزرو است”) while preserving status on rows with explicit source values. Gate 10 remains PARTIAL; R-276 PARTIAL, R-278 BLOCKED; no production-readiness claim.

## Previous checkpoint — T-384 PASS_SCOPED; row-level Availability sanitization promoted (2026-10-19)

- **Baseline failure / Execution 2872:** with S1 Availability=`موجود` and S2 Availability absent, a pinned Writer output deliberately said S2 was available. Original Guard kept that unsupported positive statement because the global positive-status check skipped availability sanitization; it removed S2.Availability from evidence and retained a specific unresolved entry, but the answer remained factually unsafe.
- **Candidate target / Execution 2878 — PASS 16/16:** kept S1 positive Availability and Duration=25 minutes; removed only the unsupported S2 positive claim, disclosed missing S2 Availability, preserved S2 Duration=7 minutes and P1.Inventory=4. Evidence kept S1 Availability/Duration and only S2.Duration. One S2-specific Availability unresolved remained; final `partial / review_required`. All six AI Agent nodes were pinned directly; no Groq model nodes executed.
- **Positive control / Execution 2882 — PASS 12/12:** when S2 explicitly had `Availability=ناموجود`, S1's `موجود`, and both Duration values, both rows' statuses and evidence remained intact, no unresolved request remained, and Guard passed.
- **Targeted promotion:** only existing main `Response Guard` code changed from `cc86aff1-9e53-40d2-8026-cc786ddb28d3` / 85,924 chars to `eeb8f45a-5a13-49c5-a96c-4f6583a727c4` / 87,177 chars. Main remains inactive/unpublished; graph unchanged at 72 nodes / 71 connection-source entries. n8n reported the pre-existing disconnected `Edit Fields` warning; no graph edits or main execution occurred.
- **Cleanup verified:** harness exact original fixture (4,388 chars), reduced Guard (78,979 chars), selected parameters and connection graph restored; inactive/unpublished, 23 nodes / 22 connection-source entries. Product Indexer unchanged: draft `409272f2-39c5-4dca-a3a8-154cd040533f`, active `38f32a65-5c5e-456c-b565-893d197fc7e6`. No real messages, HTTP/Qdrant/Sheets/CRM writes, `mode=index`, activation or publication.
- Evidence: `backups/bale_crm_2_t384_pinned_agent_pretest_snapshot_2026-10-18.json`, `backups/bale_crm_2_t384_agent_pins_plan_2026-10-19.json`, `backups/bale_crm_2_t384_row_level_guard_candidate_2026-10-19.json`, and `backups/bale_crm_2_t384_row_level_availability_result_2026-10-19.json`.
- **Scope caveat:** candidate currently handles the tested joined sentence “service available and duration ...”. T-385 will check the same unsupported status when the availability claim and duration appear as separate sentences. Gate 10 remains PARTIAL; R-276 PARTIAL; R-278 BLOCKED; no production-readiness claim.

## Previous checkpoint — T-383 PASS_SCOPED; two-service Availability ledger deduplicated (2026-10-18)

- **Baseline failure / Execution 2819:** answer facts and row-linked evidence were safe, but Guard appended generic `service_availability` alongside the model's specific unresolved Availability of the air-filter service.
- **Candidate iteration 1 / Execution 2823:** not promotable; it only recognized canonical `service_*_availability` keys and missed the model's natural-language `Availability of تعویض فیلتر هوا...` request part.
- **Candidate iteration 2 / negative control / Execution 2825 — PASS; positive control / Execution 2826 — PASS; positive repeat / Execution 2837 — PASS.** Negative: P1 Inventory=4, S1 explicitly unavailable + Duration=25 minutes, S2 Duration=7 minutes; S2 Availability remained unknown and was disclosed without a positive/negative claim. Evidence after Guard contained P1.Inventory, S1.Availability/Duration, and only S2.Duration; exactly one row-specific S2 availability unresolved remained, status `partial / review_required`. Positive: when each cited service had its own explicit Availability and Duration, each row's status was preserved independently, no unresolved remained, and Guard passed.
- **Current draft readback:** main `bale_crm 2` Guard now matches the tested candidate code exactly at version `cc86aff1-9e53-40d2-8026-cc786ddb28d3`, length 85,924 chars; main stays inactive/unpublished, graph remains 72 nodes / 71 connection-source entries. No workflow graph or send path was changed.
- **Cleanup verified:** harness restored to its original fixture (4,388 chars) and reduced Guard (78,979 chars), inactive/unpublished, 23 nodes / 22 connection-source entries. Product Indexer unchanged: draft `409272f2-39c5-4dca-a3a8-154cd040533f`, active `38f32a65-5c5e-456c-b565-893d197fc7e6`; no running executions.
- Evidence: `backups/bale_crm_2_t383_pretest_snapshot_2026-10-18.json`, `backups/bale_crm_2_t383_guard_candidate_note_2026-10-18.json`, and `backups/bale_crm_2_t383_multi_service_availability_result_2026-10-18.json`.
- **Scope caveat / next regression:** T-383 covers one explicit negative service row plus one missing-Availability row. T-384 should test the symmetric case: one row explicitly available while another row's Availability is missing, to ensure the positive fact cannot authorize a positive claim for the second row. Gate 10 remains PARTIAL; R-276 PARTIAL; R-278 BLOCKED; no production-readiness claim.

## Previous checkpoint — T-382 PASS, explicit negative service Availability preserved (2026-10-18)

- **T-382 negative control / Execution 2810 — PASS 15/15; positive control / Execution 2811 — PASS 15/15.** With exact current main answer-path parameters and the candidate Guard in the synthetic harness, the explicit-negative fixture retained product `SYNTH-T382-P1.Inventory=4`, selected service `SYNTH-T382-S1.Availability=ناموجود`, and `Duration=25 دقیقه`. Unrelated `SYNTH-T382-S2.Availability=موجود` and Duration=7 minutes were not cited or borrowed. Final state `complete / guard passed`, unresolved empty, and no `unsupported_service_availability_claim_removed` diagnostic.
- **Pre-patch defect reproduced — Execution 2806.** The original Guard removed the valid “ناموجود” clause and the supported 25-minute Duration from the final answer while leaving the ledger and evidence claiming those facts; only product Inventory remained in the answer. The candidate added a narrow exact-value check for explicit negative Availability states on cited rows, so the sanitizer no longer mistakes the substring “موجود است” inside “ناموجود است” for a positive availability claim.
- **Targeted promotion:** only the existing main `Response Guard` code changed, from `2091eeec-301f-4511-b075-e97b747193e2` / 85,160 chars to `e3e4d969-0cfb-491f-a22f-e60043041432` / 85,541 chars. Main remains inactive/unpublished; graph unchanged at 72 nodes / 71 connection-source entries. The update tool repeated its `DISCONNECTED_NODE` warning for the pre-existing `Edit Fields`; no graph change or workflow run occurred.
- **Cleanup verified:** harness restored exactly to its original fixture (4,388 chars) and reduced Guard (78,979 chars), inactive/unpublished with 23 nodes / 22 connection-source entries. Product Indexer unchanged: draft `409272f2-39c5-4dca-a3a8-154cd040533f`, active `38f32a65-5c5e-456c-b565-893d197fc7e6`. No main/caller/sender run, real message, HTTP/Qdrant/Sheets/CRM write, `mode=index`, or Product Indexer change/publication.
- Evidence: `backups/bale_crm_2_t382_pretest_snapshot_2026-10-18.json`, `backups/bale_crm_2_t382_guard_candidate_note_2026-10-18.json`, and `backups/bale_crm_2_t382_explicit_unavailable_guard_result_2026-10-18.json`.
- **Scope caveat / next regression:** the patch is validated for one selected service per answer. A separate mixed multi-service control should verify that an explicit negative on one cited service cannot mask a different cited service whose Availability is missing. Gate 10 remains PARTIAL; R-276 PARTIAL, R-278 BLOCKED; no production-readiness claim.

## Previous checkpoint — T-352 PASS_SCOPED; fields=[] not reproduced with current main prompts (2026-10-18)

- **T-352 negative control / Execution 2802 — PASS 13/13; positive control / Execution 2804 — PASS 12/12.** Staged the exact current main answer-path parameters into the existing synthetic harness before testing. In the negative fixture, the Writer evidence correctly included `SYNTH-T352-P1.Inventory` and selected `SYNTH-T352-S1.Availability`; S1 Duration stayed absent/unclaimed, exactly one `service_duration` was unresolved, and unrelated `SYNTH-T352-S2.Duration=7 دقیقه` was neither cited nor borrowed. Final `partial / review_required`.
- Positive control preserved Inventory and selected S1 Availability + Duration in evidence, did not cite S2, had no unresolved requests, and finished `complete / guard passed`.
- The old T-351 `fields=[]` observation did **not** reproduce with the current exact main prompts. Decision: **no additional Guard change**; keep the T-381 canonical ledger patch as-is. This is a scoped no-patch result, not exhaustive validation.
- Cleanup verified exactly: harness original parameters/fixture/reduced Guard restored; inactive/unpublished, 23 nodes / 22 connection-source entries, fixture 4,388 chars, reduced Guard 78,979 chars. Main remains version `2091eeec-301f-4511-b075-e97b747193e2`, inactive/unpublished, 72/71 nodes/connections, Guard 85,160 chars. Product Indexer unchanged: draft `409272f2-39c5-4dca-a3a8-154cd040533f`, active `38f32a65-5c5e-456c-b565-893d197fc7e6`.
- Evidence: `backups/bale_crm_2_t352_pretest_snapshot_2026-10-18.json` and `backups/bale_crm_2_t352_current_main_prompts_result_2026-10-18.json`.
- Gate 10 remains PARTIAL; R-276 remains PARTIAL; R-278 remains BLOCKED. No production-readiness claim.

## Previous checkpoint — T-381 PASS; canonical unresolved ledger fix promoted (2026-10-18)

- **T-381 negative control — Execution 2791, PASS 16/16; positive control — Execution 2793, PASS 15/15.** Tested the exact current main CRM Question Prioritizer, context builders, Strategy/Writer prompts, and current main Guard inside the existing synthetic harness. The T-380 duplicate follow-up question was not reproduced once production parameters replaced shortened harness variants; CRM `ask_now=null`, Strategy `ask_question=null`, no question in final answer, and no `unsupported_service_availability_claim_removed` false-positive diagnostic.
- With the original main Guard, the exact-main-settings negative test / Execution 2779 reproduced a real ledger defect: `service availability` and `service_availability` appeared as two unresolved entries for the same missing selected-service field. Candidate iteration Execution 2785 was not promoted (double-escaped regex; 16/17). The corrected candidate normalized only service-prefixed keys with spaces/hyphens and passed both controls: missing selected S1 Availability yielded exactly one canonical `service_availability` unresolved while preserving P1 Inventory=4 and S1 Duration=25 minutes; positive S1 `Availability=موجود` + Duration=25 stayed complete, evidenced, and Guard-passed even when unrelated S2 said `ناموجود`.
- **Targeted promotion:** only the existing main `Response Guard` code changed, from version `9e49c2d7-7c87-4f2d-8726-b66d0478cf9a` / 85,063 chars to version `2091eeec-301f-4511-b075-e97b747193e2` / 85,160 chars. Main remains inactive/unpublished; graph unchanged at 72 nodes / 71 connection-source entries. n8n returned a pre-existing `DISCONNECTED_NODE` warning for `Edit Fields`; no connection changes were made.
- **Cleanup verified:** harness parameters restored exactly, including original fixture (4,388 chars) and reduced Guard (78,979 chars); harness inactive/unpublished, 23 nodes / 22 connection sources. Product Indexer remains unchanged: draft `409272f2-39c5-4dca-a3a8-154cd040533f`, active version `38f32a65-5c5e-456c-b565-893d197fc7e6`. No main/caller execution, sender, real message, HTTP/Qdrant/Sheets/CRM write, `mode=index`, or Indexer update occurred.
- Evidence: `backups/bale_crm_2_t381_pretest_snapshot_2026-10-18.json`, `backups/bale_crm_2_t381_guard_candidate_note_2026-10-18.json`, and `backups/bale_crm_2_t381_service_question_and_ledger_normalization_result_2026-10-18.json`.
- Scope remains limited; this closes only the tested canonical-ledger defect. Gate 10 remains PARTIAL, R-276 PARTIAL, R-278 BLOCKED; no production-readiness claim.

## Previous checkpoint — T-380 PASS_SCOPED, 14/14; cleanup verified (2026-10-18)

- **T-380 / Execution 2773 — PASS_SCOPED, 14/14 assertions.** Ran only the existing inactive synthetic harness `pQKaLWyvJKUYJ0QJ` with synthetic mixed-domain data after temporarily staging the exact post-T-379 main `Response Guard`. Product `SYNTH-T380-P1.Inventory=4` and selected service `SYNTH-T380-S1.Duration=25 دقیقه` were preserved and evidenced. The selected service had no `Availability` field; unrelated `SYNTH-T380-S2.Availability=موجود` was not borrowed or cited.
- Final ledger: `covered_requests=[product_inventory, service_duration]`; exactly one canonical `service_availability` unresolved; `answer_status=partial`; Guard `review_required`; selected-service evidence includes Duration but not Availability; no `evidence_id_not_found`. Execution succeeded; no main workflow, parent caller, sender, HTTP/Qdrant/Sheets/CRM node, `mode=index`, or business-data write ran.
- **Cleanup verified by live readback:** restored exact pretest fixture code (4,388 chars), reduced Guard code (78,979 chars), and unchanged harness connection graph (23 nodes / 22 connection-source entries). Harness remains inactive/unpublished. Main `bale_crm 2` remains version `9e49c2d7-7c87-4f2d-8726-b66d0478cf9a`, inactive/unpublished, 72 nodes / 71 connection-source entries, Guard 85,063 chars. Product Indexer unchanged: draft `409272f2-39c5-4dca-a3a8-154cd040533f`, active version `38f32a65-5c5e-456c-b565-893d197fc7e6`; no active/draft edits.
- Evidence: `backups/bale_crm_2_t380_pretest_snapshot_2026-10-18.json`, `backups/bale_crm_2_t380_selected_service_missing_availability_pretest_2026-10-18.json`, and `backups/bale_crm_2_t380_selected_service_missing_availability_execution2773_2026-10-18.json`.
- **Residual for the next isolated check:** the final answer asks the customer whether the service is currently available, repeating the very question the customer asked the business. The Guard also emits `unsupported_service_availability_claim_removed` while that remaining wording is interrogative. This does not fail T-380's scoped ledger/evidence assertions, but it merits a separate Strategy/Writer/Guard classification regression. Overall Gate 10 remains PARTIAL; R-276 PARTIAL, R-278 BLOCKED; no production-readiness claim.

## Guard history — T-372–T-379 reconciled (2026-10-16)

- T-372 / Execution 2748: diagnostic partial, not promotable (empty Writer evidence fields and duplicate generic Inventory unresolved).
- T-373 / Execution 2749: diagnostic fail, not promotable (unrelated S2 still cited; false availability gap).
- T-374 / Execution 2750: diagnostic fail, not promotable (sanitizer removed valid P1 Inventory=4 because P2 lacked Inventory).
- T-375 / Execution 2751: negative control pass only; known P1 inventory preserved and unsupported P2 inventory removed.
- T-376 / Execution 2752: candidate failure caused by double-escaped regex/sentence splitting; corrected before T-377.
- T-377 / Execution 2753: PASS 14/14; P1 inventory retained, P2 missing inventory not claimed/cited, selected S1 Availability retained, Duration unresolved once, S2 excluded.
- T-378 / Execution 2754: PASS 14/14 positive control; Inventory=0 and Inventory=7 both retained/cited, S1 Availability + Duration=30 minutes, unrelated S2 not cited, Guard passed.
- T-379: PASS — the tested row-level Guard candidate was promoted to the existing main `Response Guard` only. Recorded main draft version `9e49c2d7-7c87-4f2d-8726-b66d0478cf9a`, inactive/unpublished, 72 nodes / 71 connection-source entries; Guard code 85,063 chars. No main workflow execution or publication.
- This historical note described the state before T-380 on 2026-10-16 and is superseded by the T-380 PASS_SCOPED result above; see the execution artifact for current evidence.

Evidence details and official goal/task counts: PROJECT_STATUS_RECONCILIATION_2026-10-16.md and the referenced T-372–T-379 artifacts.

## Latest checkpoint — T-349/T-350 PASS; T-351 evidence gap; mixed-domain Guard patch installed (2026-10-16)

- **T-348 / Execution 2706 — diagnostic FAIL.** In the selected-service Availability-missing mixed-domain case, the pre-candidate Guard left a composite covered key that included Availability while also marking `service_availability` unresolved, and it retained `Availability` in evidence for a row where that field was absent. This prompted T-349.
- **T-349 / Execution 2707 — PASS, 8/8 assertions, candidate in isolated harness.** Product Inventory remained covered/evidenced; selected service Duration remained covered/evidenced; one canonical `service_availability` unresolved; Availability was removed from selected-service evidence; unrelated `SYNTH-T348-S2` was not cited; final state `partial / review_required`. Evidence: `backups/bale_crm_2_t349_mixed_domain_missing_availability_candidate_execution2707_2026-10-16.json`.
- **T-350 / Execution 2708 — PASS, 9/9 assertions, positive control.** Product Inventory=4 and selected service `Availability=موجود` + `Duration=30 دقیقه` all stayed covered/evidenced; unresolved remained empty; answer complete and Guard passed. Evidence: `backups/bale_crm_2_t350_mixed_domain_positive_availability_pretest_2026-10-16.json` and `backups/bale_crm_2_t350_mixed_domain_positive_availability_execution2708_2026-10-16.json`.
- **T-351 / Execution 2709 — FAIL_EVIDENCE_FIELDS_EMPTY.** Symmetric mixed-domain case: selected service Availability present but Duration absent; unrelated service had `Duration=7 دقیقه`. Ledger behavior was correct (`inventory` and `service_availability` covered; exactly one `service_duration` unresolved; no value borrowed from S2). However the Writer emitted `fields=[]` for both product and service evidence. The existing service-specific Guard check reconstructed the supported `Availability` field, but Product Inventory evidence remained `fields=[]`. This is an upstream evidence-field omission that the Guard does not currently repair; it is not counted as a full candidate pass. Evidence: `backups/bale_crm_2_t351_mixed_domain_missing_duration_pretest_2026-10-16.json` and `backups/bale_crm_2_t351_mixed_domain_missing_duration_execution2709_2026-10-16.json`.
- **Targeted mixed-domain patch installed only in the existing main `Response Guard` node after T-349/T-350 passed.** Main draft version moved from `d2f56b13-4fd7-40cb-9e98-db6e9835092d` to `4b93508f-2219-4e1e-9df7-bb8d7639c9e1`; code 74,121 → 75,083 chars. Post-readback confirmed 72 nodes / 71 connection-source entries, node names and full connection graph unchanged; main stays inactive/unpublished. No main workflow or caller execution was run. Prepatch snapshot: `backups/bale_crm_2_t352_main_guard_prepatch_snapshot_2026-10-16.json`; postpatch readback: `backups/bale_crm_2_t352_main_guard_postpatch_readback_2026-10-16.json`.
- **Cleanup verified:** synthetic harness `pQKaLWyvJKUYJ0QJ` restored to exact original fixture + reduced Guard; inactive/unpublished, 23 nodes / 22 connection sources. Product Indexer unchanged: draft `409272f2-39c5-4dca-a3a8-154cd040533f`, active version `38f32a65-5c5e-456c-b565-893d197fc7e6`. No HTTP/Qdrant/Sheets/CRM/business-data I/O, real message, webhook/sender or caller node was executed.
- **Outstanding:** T-352 should investigate deterministic handling of empty product evidence fields. R-276 remains PARTIAL; R-278 remains BLOCKED; the active Product Indexer Persian/Arabic-Indic exact-ID filter gap remains open. No production-readiness claim.

## Latest checkpoint — T-347 PASS; service field ledger fixed and installed (2026-10-16)

- **T-347 / Execution 2705 — PASS, 14/14 assertions.** Symmetric test after the T-345 patch: selected service `SYNTH-T347-S1` has `Availability=موجود` but no `Duration`; unrelated `SYNTH-T347-S2` has `Duration=7 دقیقه`. Final answer kept selected availability, disclosed duration uncertainty, did not borrow the unrelated 7-minute value, `covered_requests=["availability"]`, exactly one `service_duration` unresolved, and evidence only listed `Availability` for S1. `answer_status=partial`, Guard `review_required`. A result-serialization bug initially read execution status from the wrong response object; execution 2705 was confirmed successful, and the artifact was corrected without a rerun.
- Evidence: `backups/bale_crm_2_t347_selected_availability_missing_duration_pretest_2026-10-16.json` and `backups/bale_crm_2_t347_selected_availability_missing_duration_execution2705_2026-10-16.json`.
- Main remains draft `d2f56b13-4fd7-40cb-9e98-db6e9835092d`, inactive/unpublished, 72 nodes / 71 connection sources. Existing `Response Guard` code is 74,121 characters. The verified T-345/T-346 ledger patch is installed; no main/caller execution occurred.
- Synthetic harness restored exactly, inactive/unpublished, 23 nodes / 22 connection sources. Product Indexer unchanged: draft `409272f2-39c5-4dca-a3a8-154cd040533f`, active version `38f32a65-5c5e-456c-b565-893d197fc7e6`. No external business-data I/O.
- T-344 remains FAIL_LEDGER_AND_EVIDENCE_CONFLICT as the diagnostic that justified T-345. T-345 passed the negative case; T-346 passed the explicit-Availability positive control. R-276 PARTIAL, R-278 BLOCKED; no production-readiness claim.

## Latest checkpoint — T-344 ledger conflict; T-345/T-346 PASS and Guard patch installed (2026-10-16)

- **T-344 / Execution 2701 — FAIL_LEDGER_AND_EVIDENCE_CONFLICT.** The customer-facing reply correctly stated Duration=25 minutes and could not confirm availability for selected service `SYNTH-T344-S1`; it did not claim the unrelated `SYNTH-T344-S2` was the selected service. Two internal consistency defects remained: `covered_requests` retained `availability_and_duration` while `service_availability` was unresolved, and evidence listed `Availability` although it was absent from cited S1. Evidence: `backups/bale_crm_2_t344_selected_service_availability_missing_pretest_2026-10-16.json` and `backups/bale_crm_2_t344_selected_service_availability_missing_execution2701_2026-10-16.json`.
- **T-345 / Execution 2703 — PASS, 13/13.** In the isolated harness, tested a candidate final-stage Guard reconciliation against the T-344 fixture. It split composite covered key `availability_and_duration`, removed the unresolved Availability component while retaining `duration`, canonicalized the unresolved part to exactly one `service_availability`, and removed unsupported `Availability` from evidence.fields. Final answer kept only the supported 25-minute duration and explicit availability uncertainty; `answer_status=partial`, Guard `review_required`. Iteration 1 / Execution 2702 was diagnostic: it removed unsupported evidence but did not split the composite request key. See `backups/bale_crm_2_t345_iteration1_execution2702_diagnostic_2026-10-16.json`, `backups/bale_crm_2_t345_iteration2_pretest_2026-10-16.json`, and `backups/bale_crm_2_t345_service_availability_ledger_fix_execution2703_2026-10-16.json`.
- **T-346 / Execution 2704 — PASS, 13/13.** Positive regression control: selected service `SYNTH-T343-S` had explicit `Availability=موجود` and `Duration=30 دقیقه`; answer retained both, `covered_requests` retained availability and duration, unresolved stayed empty and Guard passed. See `backups/bale_crm_2_t346_positive_availability_regression_pretest_2026-10-16.json` and `backups/bale_crm_2_t346_explicit_availability_after_ledger_patch_execution2704_2026-10-16.json`.
- **Patch applied after both isolated controls passed:** only the existing `Response Guard` code in `bale_crm 2` changed from version `ecea3352-c044-4d2f-856b-dbbedbf5b86e` to `d2f56b13-4fd7-40cb-9e98-db6e9835092d`; Guard code length 70,717 → 74,121. Main remains inactive/unpublished, 72 nodes / 71 connection sources; node names and connection graph unchanged. No execution of the main workflow or caller happened.
- **Cleanup verified:** synthetic harness `pQKaLWyvJKUYJ0QJ` returned to the exact original fixture and reduced Guard, inactive/unpublished, 23 nodes / 22 connection sources. Product Indexer remains draft `409272f2-39c5-4dca-a3a8-154cd040533f`, active version `38f32a65-5c5e-456c-b565-893d197fc7e6`; no Indexer changes or external business-data I/O occurred.
- R-276 remains PARTIAL; R-278 remains BLOCKED; the active Product Indexer Persian/Arabic-Indic exact-ID filtering gap remains open. This targeted Guard fix does not close Gate 10 or establish production readiness.

## Latest checkpoint — T-339 PASS; known Inventory preserved under partial retrieval (2026-10-16)

- **T-339 / Execution 2694 — PASS, 18/18 assertions; exact main Response Guard staged in the isolated harness.** Inventory-only request; one visible synthetic row `SYNTH-T339-A` had `Inventory=4` and also `Price=89000`, but retrieval reported `partial`, coverage incomplete, with one synthetic omitted ID.
- The final answer preserved «موجودی ثبت‌شده دفتر طراحی A3 برابر با 4 عدد است.» and added the incomplete-results caveat. It did not volunteer 89000 or mention currency, did not describe the known inventory value as unconfirmed, and made no real-time availability claim. `covered_requests` contained inventory; `unresolved_requests=[]`; `answer_status=partial`, Guard `review_required`; evidence was only `SYNTH-T339-A.Inventory`.
- Cleanup verified exact restoration of the original harness fixture and reduced Guard. Harness remains inactive/unpublished, 23 nodes / 22 connection sources. Main `bale_crm 2` unchanged and inactive/unpublished at `d2e9bddd-c630-4732-a0ca-a5074acb78ac`; Product Indexer versions unchanged. No caller, HTTP/Qdrant, Sheets/CRM or sender node ran.
- Evidence: `backups/bale_crm_2_t339_inventory_only_partial_pretest_2026-10-16.json`; `backups/bale_crm_2_t339_inventory_only_partial_execution2694_2026-10-16.json`.

## Latest checkpoint — T-338 PASS; price-only request keeps Inventory out (2026-10-16)

- **T-338 / Execution 2693 — PASS, 17/17 assertions; exact main Response Guard staged in harness.** Complete synthetic retrieval contained `SYNTH-T338-A.Price=89000` and `Inventory=4`, no configured currency unit; user asked only for Price.
- Final answer: «قیمت دفتر طراحی A3: 89,000 (واحد پول در اطلاعات منبع مشخص نشده)». No currency was invented, Inventory was not volunteered, `covered_requests=["price"]`, only `price_currency_unit` unresolved, `answer_status=partial`, Guard `review_required`; evidence cites Price only. No availability claim or unrelated question.
- Cleanup restored original fixture and reduced harness Guard exactly; node/connection counts and inactive/unpublished state verified. Evidence: `backups/bale_crm_2_t338_pretest_snapshot_2026-10-16.json`; `backups/bale_crm_2_t338_price_only_missing_currency_execution2693_2026-10-16.json`.

## Latest checkpoint — T-337 PASS with main Guard; preliminary execution 2691 limited (2026-10-16)

- **T-337 / Execution 2692 — PASS, 16/16 assertions, exact main Response Guard.** Inventory-only request over `SYNTH-T337-A` with `Inventory=4`, `Price=89000` and no configured currency unit. Final answer only gave recorded inventory; price/currency were not mentioned; `covered_requests` contained inventory; unresolved and diagnostics were empty; answer complete, Guard passed; evidence correctly cites Inventory.
- Execution 2691 was a preliminary run of the same fixture with the reduced harness Guard. It is not the authoritative Guard acceptance result. The authoritative rerun has a dedicated pretest snapshot.
- Cleanup restored the exact prior fixture and reduced Guard. Harness inactive/unpublished, 23 nodes / 22 connection sources; main workflow unchanged and inactive/unpublished; Product Indexer unchanged. Evidence: `backups/bale_crm_2_t337_main_guard_rerun_pretest_2026-10-16.json`; `backups/bale_crm_2_t337_inventory_only_main_guard_execution2692_2026-10-16.json`. Execution 2691 summary is `backups/bale_crm_2_t337_inventory_only_missing_currency_execution2691_2026-10-16.json`.
- The earlier connector-outage/blocker note saying “T-337 did not start / no test result exists” is superseded by execution 2692 and must not be treated as current state.

## Latest checkpoint — T-336 PASS; missing Price leaves known Inventory intact (2026-10-16)

- **T-336 / Execution 2690 — PASS, 17/17 assertions, exact main Guard in harness.** One visible synthetic product row `SYNTH-T336-A` had no `Price` field but had `Inventory=4`; product retrieval was `partial`, coverage incomplete, upstream result_count=2.
- Final reply: «موجودی دفتر طراحی A3 ثبت‌شده ۴ عدد است. اطلاعات قیمت در داده‌های موجود موجود نیست.» followed by the incomplete-retrieval caveat. The known Inventory remained covered and attributed to `SYNTH-T336-A.Inventory`; canonical unresolved contained exactly `product_price`. No price, currency, out-of-stock claim, live-availability claim, or unrelated question was invented. `answer_status=partial`, Guard `review_required`.
- **Cleanup verified:** original fixture and reduced harness Guard restored exactly. Harness remains inactive/unpublished, 23 nodes / 22 connection sources; main `bale_crm 2` remains unchanged at `d2e9bddd-c630-4732-a0ca-a5074acb78ac`, inactive/unpublished. No external business-data I/O/caller/sender ran.
- Evidence: `backups/bale_crm_2_t336_pretest_snapshot_2026-10-16.json`, `backups/bale_crm_2_t336_main_guard_execution2690_2026-10-16.json`.
- T-335 PASS 17/17 remains: price=89000 and Inventory=4 remain covered under partial retrieval with only `price_currency_unit` unresolved. T-334 PASS 14/14 under complete retrieval. T-333 is only a reduced-harness diagnostic, not a main Guard defect.
- Gate 10 remains PARTIAL; R-276 remains PARTIAL; R-278 remains BLOCKED. Product Indexer active Persian/Arabic-Indic exact-ID filtering remains unresolved and draft remains unsafe to publish. No production-readiness claim.

## Latest checkpoint — T-335 PASS with main Guard; partial retrieval preserved known values (2026-10-16)

- **T-335 / Execution 2689 — PASS, 17/17 assertions.** Exact current main `Response Guard` code (70,388 chars) was staged temporarily in the isolated synthetic harness. Fixture had one visible product `SYNTH-T335-A` (`Price=89000`, `Inventory=4`), upstream product result_count=2, status `partial`, coverage incomplete, and no configured currency unit.
- Final answer preserved price 89000 without inventing تومان/ریال, explicitly stated the currency unit was unspecified, reported recorded inventory=4, and disclosed incomplete retrieval without describing the known Price/Inventory values themselves as unconfirmed. `covered_requests=["price","inventory"]`; only `price_currency_unit` remained unresolved; `answer_status=partial`; Guard `review_required`; evidence tied both fields to `SYNTH-T335-A`. No evidence-ID error or unrelated question/live-stock claim.
- **Cleanup verified:** exact original harness fixture and reduced Guard code were restored. Harness `pQKaLWyvJKUYJ0QJ` inactive/unpublished, 23 nodes / 22 connection sources; main `bale_crm 2` unchanged at `d2e9bddd-c630-4732-a0ca-a5074acb78ac`, inactive/unpublished. No main workflow, caller, HTTP/Qdrant/Sheets/CRM or sender ran.
- Evidence: `backups/bale_crm_2_t335_pretest_snapshot_2026-10-16.json` and `backups/bale_crm_2_t335_main_guard_execution2689_2026-10-16.json`.
- Prior T-333 remains `PARTIAL_HARNESS_DIAGNOSTIC_ONLY` because it used the reduced Guard; T-334 verified the same missing-currency case with complete retrieval using the main Guard (14/14). T-331 was an invalid-fixture attempt; corrected T-332 passed 14/14.
- Gate 10 remains PARTIAL; R-276 remains PARTIAL; R-278 remains BLOCKED. Product Indexer active locale-digit exact-ID filtering remains open and current draft remains unsafe to publish. No production-readiness claim.

## Latest checkpoint — T-334 PASS with main Guard; T-333 reduced-harness diagnostic (2026-10-16)

- **T-333 / Execution 2687 — PARTIAL_HARNESS_DIAGNOSTIC_ONLY.** The reduced 7,177-character harness Guard preserved Price=89000, Inventory=4, and explicitly said the currency unit was unknown; however it left `unresolved_requests=[]` while adding `currency_unit_unspecified_in_source`. Because that reduced Guard is not the live main Guard, this was not attributed to `bale_crm 2`. Evidence: `backups/bale_crm_2_t333_pretest_snapshot_2026-10-16.json` and `backups/bale_crm_2_t333_reduced_harness_diagnostic_execution2687_2026-10-16.json`.
- **T-334 / Execution 2688 — PASS, 14/14 assertions, actual main Guard.** Copied the exact current main `Response Guard` code (70,388 chars) into the existing isolated synthetic harness temporarily. On a complete synthetic product retrieval with `Price=89000`, `Inventory=4`, and no currency unit, the final answer preserved the numeric price without inventing تومان/ریال, stated the unit was unspecified, and reported the recorded inventory count. Final: `answer_status=partial`, `covered_requests=["price","inventory"]`, only `price_currency_unit` unresolved, `guard.status=review_required`, evidence tied to `SYNTH-T334-A.Price` and `SYNTH-T334-A.Inventory`, no `evidence_id_not_found`.
- **Cleanup verified:** restored the exact original harness fixture and reduced Guard code. Harness `pQKaLWyvJKUYJ0QJ` remains inactive/unpublished, 23 nodes / 22 connection sources (version `b8d39ea8-7c18-46cd-91e1-07b4c7331c6a`). Main `bale_crm 2` is unchanged at draft `d2e9bddd-c630-4732-a0ca-a5074acb78ac`, inactive/unpublished; Product Indexer unchanged. No main workflow execution, live caller, HTTP/Qdrant/Sheets/CRM business-data I/O or sender ran.
- **T-331 / Execution 2685 — INVALID_FIXTURE_NOT_COUNTED:** the fixture incorrectly wrapped `knowledge.service` as an object; `Build Answer Context` expects an array. Corrected T-332 subsequently passed 14/14. Do not treat T-331 as a Guard regression.
- Evidence for T-334: `backups/bale_crm_2_t334_main_guard_pretest_snapshot_2026-10-16.json` and `backups/bale_crm_2_t334_main_guard_execution2688_2026-10-16.json`.
- Scope remains limited: Answer System Gate 10 remains PARTIAL; R-276 remains PARTIAL; R-278 remains BLOCKED. Product Indexer active Persian/Arabic-Indic exact-ID filtering gap remains open and current draft remains unsafe to publish. No production-readiness claim.

## Latest checkpoint — T-332 PASS; T-331 invalid fixture (2026-10-16)

- **T-331 / Execution 2685 — INVALID_FIXTURE_NOT_COUNTED.** The synthetic fixture mistakenly supplied `knowledge.service` as an object; `Build Answer Context` expects an array of service rows, so its output carried zero service records and the Service Evidence Analyst reported no records. The resulting `evidence_id_not_found` is not evidence of a Guard bug. No Guard code was changed.
- **T-332 / Execution 2686 — PASS, 14/14 assertions.** Corrected the fixture shape to `knowledge.service: [row, ...]` and repeated the same positive control. Service_ID 6801 (matching Peugeot 206 5W30 oil-change record) has `Duration=30 دقیقه` and `Availability=موجود`; unrelated 6802 intentionally has conflicting fields. Build Answer Context received both records; Service Evidence Analyst returned both, Strategy/Writer selected only 6801, and the final answer was: «سرویس تعویض روغن موتور با روغن 5W30 برای پژو 206 موجود است و زمان انجام آن 30 دقیقه می‌باشد.»
- Guard result: `answer_status=complete`, `covered_requests=["availability_and_duration"]`, `unresolved_requests=[]`, evidence only for record 6801 with `Availability` and `Duration`, `diagnostics=[]`, `guard.status=passed`. No booking or service-completion claim; no HTTP/Qdrant/Sheets/CRM I/O, caller, webhook or sender node executed.
- **Cleanup verified:** the exact original `T-086 Synthetic Fixture` code was restored. Synthetic harness `pQKaLWyvJKUYJ0QJ` is inactive/unpublished, 23 nodes / 22 connection sources (version `f8d94708-f80b-44cb-b36d-9b6a204c0f47`). Main `bale_crm 2` remains unchanged at draft `d2e9bddd-c630-4732-a0ca-a5074acb78ac`, inactive/unpublished; Product Indexer untouched.
- Evidence: `backups/bale_crm_2_t331_pretest_snapshot_2026-10-16.json`, `backups/bale_crm_2_t331_invalid_fixture_execution2685_2026-10-16.json`, `backups/bale_crm_2_t332_pretest_snapshot_2026-10-16.json`, `backups/bale_crm_2_t332_corrected_fixture_execution2686_2026-10-16.json`.
- Scope remains limited: T-332 closes only this synthetic positive-control case. Answer System Gate 10 remains PARTIAL; R-276 remains PARTIAL; R-278 remains BLOCKED. Product Indexer active Persian/Arabic-Indic exact-ID filtering gap remains unresolved and the current draft remains unsafe to publish. No production-readiness claim.

## Latest checkpoint — T-330 Product Indexer active/draft reconciliation (read-only; 2026-10-16)

- Product Indexer `HWl3w4iMas70Owsq`: active version `38f32a65-5c5e-456c-b565-893d197fc7e6` (13 nodes); draft `409272f2-39c5-4dca-a3a8-154cd040533f` (15 nodes). Active/draft state was compared live without any workflow mutation or execution.
- Exact functional differences: `Default Data Loader1` code is 7,537 chars active vs 9,998 draft; draft contains Persian/Arabic-Indic digit normalization but also generalized Product/Service indexing branches. `HTTP Qdrant1` active PUT URL/body is static product-only while draft is collection-dynamic with generalized payload. Product/Service Search Webhook `responseData` settings differ.
- Draft-only `Validate Product Search Request` and `Validate Service Search Request` nodes route both Webhooks before the Loader; active routes both directly to the Loader. Connection count 12 active vs 14 draft. `HTTP Qdrant Product Search`, `Parse Product Search Results`, and `Product Operation Switch` have only positional differences.
- **Decision: no live draft reset and no publication.** A candidate matching active except for the tested `addRecordIdFilter` digit conversion would require restoring the generalized indexing branch, `HTTP Qdrant1` PUT/upsert config, Webhook parameters, two validator nodes/routing, and cosmetic positions. This is broader than the authorized narrow code-preservation scope and would discard separate draft work; current draft remains unsafe to publish.
- T-330 evidence: `backups/product_indexer_active_draft_reconciliation_audit_t330_2026-10-16.json`.
- Full exact-restoration snapshot of both live versions: `backups/product_indexer_active_draft_full_snapshot_2026-10-16.json` (active 13 nodes + draft 15 nodes, including definitions, connections and node groups). The snapshot itself was read-back verified; it records that no n8n change or execution occurred. No mode=index, HTTP Qdrant1, Sheets/CRM/Qdrant I/O, workflow mutation, execution, or message occurred in this audit.
- The active Persian/Arabic-Indic exact-ID filter gap therefore remains open. Earlier draft/manual tests (T-306, T-314, T-316) do not fix the published active version. Main `bale_crm 2` Guard remains draft version `d2e9bddd-c630-4732-a0ca-a5074acb78ac`, inactive/unpublished; its T-321–T-329 Guard checks are recorded separately.
- R-276 remains PARTIAL; R-278 remains BLOCKED. No production-ready claim.
## Latest checkpoint — T-318 active Persian-digit Service_ID diagnostic FAIL (2026-10-16)

- **T-318 / Execution 2669 — DIAGNOSTIC FAIL on active:** explicit `mode=search`, domain service, `Service_ID="۲۰۴۸"` stayed a string in the Loader exact-match filter; Qdrant returned zero results. `HTTP Qdrant1` did not execute.
- Draft/manual T-316 / Execution 2666 passed the same Persian-digit Service_ID after digit normalization, but the active version still uses the old parser. Active version remains `38f32a65-5c5e-456c-b565-893d197fc7e6`; draft `409272f2-39c5-4dca-a3a8-154cd040533f` is not published.
- Evidence: `backups/product_indexer_t318_active_persian_service_id_diagnostic_execution2669_2026-10-16.json`. No data writes, message sends or main workflow changes.

## Latest checkpoint — T-308–T-317 inventory filters and ID digit formats (2026-10-16)

- **T-308 / Execution 2656 — PASS:** `inventory={min:10,max:15}` emitted Qdrant `metadata.Inventory` range 10–15; all seven returned inventory values were inside the inclusive bounds. Query-level car specificity was not asserted; other-car candidates remained because no Car filter was supplied.
- **T-309 / Execution 2657 — PASS:** `min_inventory="13"` / `max_inventory="15"` aliases became `gte=13,lte=15`; with exact Peugeot 405 filter, Products 1015 (Inventory 13) and 1009 (Inventory 14) returned.
- **T-310 / Execution 2658 — PASS:** `inventory_gt=13`, `inventory_lte=14` returned only Product 1009 / Inventory 14; strict lower boundary excluded 13.
- **T-311 / Execution 2659 — PASS:** `inventory={eq:13}` emitted exact match on `metadata.Inventory=13` and returned only Product 1015.
- **T-312 / Execution 2660 — PASS:** `inventory_gte=13`, `inventory_lt=14` returned only Product 1015 / Inventory 13, validating inclusive lower and exclusive upper bounds.
- **T-313 / Execution 2662 — PASS (expected rejection):** invalid `inventory.min` failed in Loader before Gemini/Qdrant; `HTTP Qdrant1` did not execute.
- **T-314 / Executions 2663 and 2665 — PASS in draft/manual mode:** Arabic-Indic `Product_ID="١٠١٥"` normalized to numeric 1015 and returned one record. Execution 2665 is a confirmatory repeat under T-314, not a new Test ID.
- **T-315 / Execution 2664 — PASS:** `min_price="1,200,000"` / `max_price="1,300,000"` aliases emitted exact car plus Price range 1.2M–1.3M and returned Product 1005 / Price 1.25M.
- **T-316 / Execution 2666 — PASS in draft/manual mode:** Persian-digit `Service_ID="۲۰۴۸"` normalized to numeric 2048; only Service 2048 returned.
- **T-317 / Execution 2667 — diagnostic FAIL on active version:** Arabic-Indic `Product_ID="١٠١٥"` remained a string and returned zero results. Active code still lacks digit normalization; draft/manual passes do not change the active version.
- Product Indexer draft is `409272f2-39c5-4dca-a3a8-154cd040533f`; active version remains `38f32a65-5c5e-456c-b565-893d197fc7e6`. Main `bale_crm 2` remains inactive/unpublished at `c01d0f3b-583b-4afd-86ba-aa779cdac66d`, 72 nodes. No Qdrant point writes, Sheets/CRM changes or messages.

## Latest checkpoint — T-306 Persian-digit ID correction passes in draft (2026-10-16)

- Active-version baseline Execution 2654 remains a diagnostic fail: `Product_ID="۱۰۱۵"` stayed a string and returned zero records; Qdrant upsert did not run.
- **Corrective retest T-306 / Execution 2661 — PASS on draft/manual mode.** A narrow change in `Default Data Loader1.addRecordIdFilter` converts Persian and Arabic-Indic digit characters to ASCII before numeric coercion. Same input now emits numeric `Product_ID=1015`, returns exactly one `فیلتر روغن 405` record, and parser count=1; `HTTP Qdrant1` absent.
- Draft version moved from `bd050675-c316-4084-aebf-480bf446ae15` to `409272f2-39c5-4dca-a3a8-154cd040533f`; **active version remains** `38f32a65-5c5e-456c-b565-893d197fc7e6`. Evidence: `backups/product_indexer_t306_persian_id_corrective_retest_execution2654_2661_2026-10-16.json`; prepatch full snapshot: `backups/product_indexer_t306_draft_id_normalization_prepatch_2026-10-16.json`.
- Release boundary unchanged: do not publish the divergent draft; main `bale_crm 2` remains unchanged/inactive. No writes or messages.

## Latest checkpoint — T-307 conflict-filter control; T-306 ID locale gap (2026-10-16)

- **T-307 / Execution 2655 — PASS (expected empty):** explicit `mode=search`, Product_ID=1015 **and** Car=Peugeot 206. Loader preserved both exact conditions under Qdrant `must`; the contradictory product/car pair returned count 0, parser count 0, and `HTTP Qdrant1` was absent. This proves the active route does not silently drop one of these two exact filters. Evidence: `backups/product_indexer_t307_conflicting_product_car_filters_execution2655_2026-10-16.json`.
- **T-306 / Execution 2654 — diagnostic FAIL retained:** Persian-digit `Product_ID="۱۰۱۵"` stayed a string exact match and returned no results. Evidence: `backups/product_indexer_t306_active_persian_digit_product_id_execution2654_2026-10-16.json`.
- **Prepatch snapshot for the narrow draft correction:** `backups/product_indexer_t306_draft_id_normalization_prepatch_2026-10-16.json`. Next step is to normalize Persian/Arabic-Indic digits in the existing `addRecordIdFilter` function only, test the exact T-306 input on draft/manual mode, and verify one result plus no Qdrant upsert.
- **No release:** Product Indexer draft `bd050675-c316-4084-aebf-480bf446ae15` differs from active `38f32a65-5c5e-456c-b565-893d197fc7e6` including its PUT/upsert mapping/URL and graph routing; do not publish. Main `bale_crm 2` remains inactive/unpublished and unchanged. R-276 remains PARTIAL; R-278 remains BLOCKED.

## Latest checkpoint — T-306 Persian-digit exact Product_ID diagnostic FAIL (2026-10-16)

- **T-306 / Execution 2654:** active Product Indexer accepted `mode=search`, but `filters.Product_ID="۱۰۱۵"` remained a string in the Loader's exact-match filter. Qdrant returned zero results and the parser returned count 0. The expected record is retrievable with ASCII ID 1015; this is an input-normalization gap, not proof the record is missing.
- `HTTP Qdrant1` was absent from runData. No point writes, Sheets/CRM changes, or messages occurred. Active version remains `38f32a65-5c5e-456c-b565-893d197fc7e6`; the main workflow remains unchanged and inactive.
- Evidence: `backups/product_indexer_t306_active_persian_digit_product_id_execution2654_2026-10-16.json`. Do not publish the divergent draft to fix this.
- **T-307 launch unconfirmed:** the execution-start tool and subsequent n8n read/search calls returned a connection error; no execution ID was returned. Before retrying, reconcile recent executions after T-306 so no duplicate request is launched.

## Latest checkpoint — T-304/T-305 string-valued exact-ID filters PASS (2026-10-16)

- **T-304 / Execution 2649 — PASS (active Product):** `filters.Product_ID=" 1015 "` was trimmed/coerced to numeric 1015; exactly one record returned (Product_ID 1015, `فیلتر روغن 405`, Price 175000). `HTTP Qdrant1` was absent. Evidence: `backups/product_indexer_t304_active_string_product_id_execution2649_2026-10-16.json`.
- **T-305 / Execution 2651 — PASS (active Service):** `filters.Service_ID=" 2048 "` was trimmed/coerced to numeric 2048; exactly one record returned (Service_ID 2048, `دیاگ خودرو`, Peugeot 206). `HTTP Qdrant1` was absent. Evidence: `backups/product_indexer_t305_active_string_service_id_execution2651_2026-10-16.json`.
- Both used explicit `mode=search` on published active version `38f32a65-5c5e-456c-b565-893d197fc7e6`. No point writes. Draft stays unpublished; main workflow unchanged.

## Active checkpoint — T-305 string-valued Service_ID filter (2026-10-16)

- **T-304 / Execution 2649 — PASS (active Product Indexer):** `filters.Product_ID=" 1015 "` was trimmed/coerced to numeric 1015; exactly one product returned (فیلتر روغن 405, Price 175000), and `HTTP Qdrant1` was absent. Evidence: `backups/product_indexer_t304_active_string_product_id_execution2649_2026-10-16.json`.
- **T-305 hypothesis:** verify equivalent string normalization on the Service route with `filters.Service_ID=" 2048 "`. Expect numeric exact filter 2048, exactly one service, and no upsert.
- **Safety:** explicit `mode=search`; active version `38f32a65-5c5e-456c-b565-893d197fc7e6`; do not publish draft or touch `bale_crm 2`.

## Active checkpoint — T-304 string-valued Product_ID filter (2026-10-16)

- Workflow under test: published active Product Indexer version `38f32a65-5c5e-456c-b565-893d197fc7e6`; draft remains `bd050675-c316-4084-aebf-480bf446ae15`. Main `bale_crm 2` is out of execution scope.
- **T-304 hypothesis:** CRM-originated numeric IDs may arrive as strings with surrounding whitespace. The active search loader should trim/coerce `filters.Product_ID=" 1015 "` to numeric `1015`, Qdrant should return exactly Product_ID=1015, and HTTP Qdrant1 PUT/upsert must not execute.
- Input: `mode=search`, `domain=product`, query `فیلتر روغن مناسب پژو 405 کدام است؟`, filters `{Product_ID:" 1015 "}`.
- Acceptance: Loader emits operation=search and numeric `metadata.Product_ID` exact match 1015; one result ID 1015; parser count=1; Qdrant1 absent from runData; workflow definitions/version states unchanged.
- Safety: no index mode, no writes, no publishing/activation, no main workflow execution or edits, no messages.
## Latest checkpoint — T-297–T-303 active Product Indexer verification (2026-10-16)

- **T-297 / Execution 2642 — PASS (active version, Product):** explicit `mode=search`, exact `Car="پژو 206"`, price 1,000,000–1,400,000; IDs 1001/1006/1005 returned within bounds, `HTTP Qdrant1` absent. The initial tool call timed out, but exact recent-execution search found Execution 2642; it was inspected once and not retried.
- **T-298 / Execution 2643 — PASS (expected rejection, active version):** whitespace-only query rejected by `Default Data Loader1` before HTTP.
- **T-299 / Execution 2644 — PASS (expected rejection, active version):** unsupported `policy_catalog` domain rejected before HTTP.
- **T-300 / Execution 2645 — PASS (active version, Service):** exact car filter returned 10 services; Service_ID=2048 ranked #1/10, all returned cars matched Peugeot 206, no upsert.
- **T-301 / Execution 2646 — PASS (active version, Product_ID):** exact ID 1015 returned one record; no upsert.
- **T-302 / Execution 2647 — PASS (active version, Service_ID):** exact ID 2048 returned one record; no upsert.
- **T-303 / Execution 2648 — PASS (expected rejection, active version):** invalid numeric price filter rejected at Loader before HTTP.
- Product Indexer draft `bd050675-c316-4084-aebf-480bf446ae15` and active `38f32a65-5c5e-456c-b565-893d197fc7e6` differ in four shared-node parameter sets, two draft-only validator nodes, and graph edges. Draft also changes `HTTP Qdrant1` PUT URL/body. **Do not publish the entire draft** to deploy only the T-295 regex fix. The active loader defaults to `index` when mode/operation is absent; no such request was tested.
- Main `bale_crm 2` remains unchanged at `c01d0f3b-583b-4afd-86ba-aa779cdac66d`, inactive/unpublished, 72 nodes; TEMP nodes disabled. No indexing/upsert, writes, activation/publication, or messages occurred.

## Latest checkpoint — T-294–T-296 numeric normalization regression and draft safety (2026-10-16)

- **T-294 / Execution 2638 — PASS (numeric normalization scope):** Persian digits plus Persian thousands separators normalized to numeric price bounds `gte=1000000`, `lte=1400000`; search returned Product IDs 1001/1006/1005 with prices within bounds. Query relevance was not the assertion.
- **T-295 / Execution 2639 — diagnostic FAIL retained; Execution 2640 — corrective PASS:** Latin numbers grouped with spaces were initially rejected before HTTP nodes. One regex-only change in `Default Data Loader1` fixed the same input; the loader emitted the same numeric range, search returned three in-range records, and `HTTP Qdrant1` was absent from runData.
- **T-296 / Execution 2641 — PASS (numeric normalization scope):** Comma-grouped Latin numbers also normalized to the same bounds; three in-range records returned; Qdrant upsert did not run.
- Product Indexer draft now is `bd050675-c316-4084-aebf-480bf446ae15`; active version remains `38f32a65-5c5e-456c-b565-893d197fc7e6`. **The fix is draft-only.** A read-only comparison found 6 changed node entries and a different connection graph between draft and active versions; do not publish the whole draft to apply this single fix.
- Main `bale_crm 2` is still inactive/unpublished at `c01d0f3b-583b-4afd-86ba-aa779cdac66d`, 72 nodes, TEMP test nodes disabled. No main workflow changes, source writes, CRM writes, Qdrant point writes, or messages.
- Evidence: prepatch snapshot `backups/product_indexer_t295_numeric_whitespace_prepatch_2026-10-16.json`; test artifacts for T-292 through T-296 are under `backups/*t292*...` through `backups/*t296*...`.

## Active operation — T-295 numeric filter whitespace correction (2026-10-16)

- **PREPATCH SNAPSHOT COMMITTED:** `backups/product_indexer_t295_numeric_whitespace_prepatch_2026-10-16.json`.
- Product Indexer `HWl3w4iMas70Owsq`: draft `03fdb420-b7e7-425f-a3ea-3256cfdb0a4c`; active version `38f32a65-5c5e-456c-b565-893d197fc7e6`.
- T-294 / Execution 2638 passed Persian digits and Persian thousands separators; T-295 / Execution 2639 diagnosed a failure for Latin digits separated by spaces. The failure occurred in `Default Data Loader1` before any HTTP node ran.
- **One-change hypothesis:** the numeric parser's separator regex contains an over-escaped whitespace token. Change only that regex, keeping the other 320 code lines and graph connections unchanged.
- **Acceptance:** same T-295 input must emit `operation=search` and numeric Qdrant range `gte=1000000`, `lte=1400000`; query/search completes; `HTTP Qdrant1` is absent from runData; Product Indexer `activeVersionId` unchanged; main `bale_crm 2` untouched.
- **Scope:** do not publish/activate, use index mode, execute PUT/upsert, write Sheets/CRM/Qdrant, or send messages.

## Latest checkpoint — T-290/T-291 malformed search-filter checks PASS (2026-10-16)

- **T-290 / Execution 2634 — PASS (5/5):** Service Search Webhook and request validator succeeded; the loader then rejected object-valued `filters.car` with `Filter 'car' must be a single exact value.` Only the trigger, validator and loader executed.
- **T-291 / Execution 2635 — PASS (5/5):** Product Search Webhook and request validator succeeded; the loader rejected invalid `filters.price.min="قیمت نامعتبر"` with `Numeric filter 'price.min' has an invalid value.` Only the trigger, validator and loader executed; the invalid value was not dropped into an unfiltered search.
- For both tests, HTTP Gemini, Merge, Product Operation Switch, Qdrant Search and HTTP Qdrant1 were absent from runData. Explicit `mode=search`; all HTTP nodes were supplied synthetic pins in `test_workflow`, and no HTTP node executed.
- **Post-test read-back:** Product Indexer versions unchanged (`03fdb420-b7e7-425f-a3ea-3256cfdb0a4c` draft, `38f32a65-5c5e-456c-b565-893d197fc7e6` active). Main `bale_crm 2` remains inactive/unpublished at `c01d0f3b-583b-4afd-86ba-aa779cdac66d`; 72 nodes, TEMP nodes disabled, Guard disconnected.
- Evidence: `backups/bale_crm_2_t290_service_rejects_object_car_filter_execution2634_2026-10-16.json` and `backups/bale_crm_2_t291_product_rejects_invalid_numeric_price_filter_execution2635_2026-10-16.json`. These validate only the two malformed-filter cases, not every possible filter/alias.

## Latest checkpoint — T-288/T-289 Service Search Webhook fail-closed tests PASS (2026-10-16)

- **T-288 / Execution 2632 — PASS (5/5):** A blank query was rejected by `Validate Service Search Request` with `Service search query is required.` Only the trigger and validator appeared in runData; loader, Gemini, Qdrant search and Qdrant1 were not executed.
- **T-289 / Execution 2633 — PASS (5/5):** The Service Search Webhook rejected `domain=product` with `Service Search Webhook accepts service domain only.` Again, only the trigger and validator executed; all downstream nodes and HTTP nodes were absent from runData.
- Both were isolated `test_workflow` runs with synthetic pinned HTTP outputs; their n8n execution status was `error` by design. No network request, source/CRM/Qdrant read or write, workflow definition change, or message occurred.
- **Post-test read-back:** Product Indexer draft/active versions stayed `03fdb420-b7e7-425f-a3ea-3256cfdb0a4c` / `38f32a65-5c5e-456c-b565-893d197fc7e6`. Main `bale_crm 2` remained `c01d0f3b-583b-4afd-86ba-aa779cdac66d`, inactive/unpublished, 72 nodes, TEMP nodes disabled, Response Guard disconnected.
- Evidence: `backups/bale_crm_2_t288_service_search_rejects_blank_query_execution2632_2026-10-16.json` and `backups/bale_crm_2_t289_service_search_rejects_product_domain_execution2633_2026-10-16.json`. These validate two malformed/mismatched request guards only; they do not close R-276 or R-278.

## Latest checkpoint — T-287 exact vehicle filter exclusion PASS (2026-10-16)

- **Hypothesis:** Repeat the T-284 diagnostic query with exact `filters.car="پژو 206"` to verify that same-name Service records for other vehicles are excluded, rather than merely re-proving target rank.
- **T-287 / Execution 2631 — PASS, 6/6 acceptance assertions.** Target Service_ID=2048 stayed #1/10 (score 0.8438859). All ten returned records had `Car="پژو 206"`; wrong-vehicle Service_IDs 2049 (Peugeot 207) and 2050 (Samand), present in unfiltered T-284 / Execution 2628, were absent.
- The loader emitted `operation=search`, `domain=service`, `collection=services`; actual Qdrant filter was `metadata.Car = "پژو 206"`. HTTP Qdrant Product Search and parser succeeded. **HTTP Qdrant1 PUT/upsert did not execute** (absent from runData). No source Sheet, CRM, or Qdrant point writes; no messages.
- **Live post-test read-back:** main `bale_crm 2` / `5JoiNHqrA5YFLnYS` stayed at `c01d0f3b-583b-4afd-86ba-aa779cdac66d`, inactive/unpublished, 72 nodes, zero triggers, both TEMP nodes disabled, Response Guard disconnected. Product Indexer draft/active version IDs unchanged.
- Evidence: `backups/bale_crm_2_t287_exact_vehicle_filter_diagnostic_206_execution2631_2026-10-16.json`. This establishes only this exact-filter exclusion scenario; it does not claim exhaustive filter coverage or universal semantic precision. R-276 remains PARTIAL; R-278 remains BLOCKED.

## Latest checkpoint — T-285/T-286 supplemental live Product semantic retrieval PASS (2026-10-16)

- **T-285 / Execution 2629 — PASS:** Query «برای سرویس تعویض روغن پژو 405، فیلتر روغن مناسبش رو هم تهیه می‌کنم؛ کدوم فیلتر روغن به این خودرو می‌خوره؟»; target Product_ID=1015 (فیلتر روغن 405) was selected from the existing execution 2627 product records before the test. Target ranked **#1/10**, score **0.8637432**; declared top-3 criterion passed.
- **T-286 / Execution 2630 — PASS:** Query «با پژو 206 زیاد توی جاده خاکی میرم؛ چه فیلتری جلوی ورود گردوغبار به موتور رو می‌گیره؟»; target Product_ID=1002 (فیلتر هوا 206) was selected from existing execution 2627 product records before the test. Target ranked **#1/10**, score **0.7628857**; declared top-3 criterion passed.
- **Both tests:** explicit mode=search, domain=product, no filters, all 10 IDs/scores captured. Gemini embedding POST and Qdrant search POST ran; HTTP Qdrant1 PUT/upsert did not run (node absent from actual run data). No source Sheet, CRM or Qdrant records were written; no messages sent.
- **Live safety read-back:** main workflow bale_crm 2 / 5JoiNHqrA5YFLnYS remains version c01d0f3b-583b-4afd-86ba-aa779cdac66d, inactive/unpublished, 72 nodes / 91 connections, zero triggers, TEMP nodes disabled and Response Guard disconnected. Product Indexer definition and draft/active version IDs unchanged. No cleanup was needed because no graph/test-pin edits were made.
- **Evidence:** `backups/bale_crm_2_t285_product_oil_filter_405_execution2629_2026-10-16.json` and `backups/bale_crm_2_t286_product_air_filter_206_execution2630_2026-10-16.json`. This broadens R-281/T-281's PASS sample without claiming universal unfiltered precision; related product distractors still appear lower in top-10.


## Previous checkpoint — T-284 supplemental live semantic retrieval PASS (2026-10-16)

- **New query / predeclared target:** «چراغ چک پژو 206 روشن شده؛ برای پیدا کردن علت خطای خودرو چه خدمتی لازم است؟» Expected Service_ID=2048 (دیاگ خودرو / پژو 206); acceptance criterion set before execution: target within top 3.
- **PASS — Execution 2628:** target ranked **#1/10**, Qdrant score **0.8438859**, result count 10. The next two results were the same diagnostic service for Peugeot 207 (2049, #2, 0.8082228) and Samand (2050, #3, 0.7635028); related/unrelated services remain lower in the unfiltered top-10. This strengthens the declared Retrieval B sample but does not establish universal precision.
- **Route and side effects:** explicit mode=search; loader emitted operation=search, domain=service, collection=services; Gemini embedding POST and Qdrant search POST ran. HTTP Qdrant1 PUT/upsert is absent from execution run data. No Sheet, CRM, Qdrant-record writes or messages.
- **No cleanup changes needed:** main bale_crm 2 / 5JoiNHqrA5YFLnYS remains version c01d0f3b-583b-4afd-86ba-aa779cdac66d, inactive/unpublished, 72 nodes / 91 connections, zero triggers, both TEMP nodes disabled and Response Guard disconnected. Product Indexer versions/states and definition remained unchanged.
- **Evidence:** backups/bale_crm_2_t284_service_semantic_check_engine_execution2628_2026-10-16.json. R-281 remains **PASS for its defined sample, with known specificity limits**; R-276 remains PARTIAL and R-278 BLOCKED.


## Previous checkpoint — T-276 parent caller isolation audit (2026-10-16)

- **R-276 / T-276 remains PARTIAL; no supported safe parent-caller mock route was found.** The fresh main-workflow pin preparation places all four in-scope Product/Service `Execute Workflow` nodes under `nodesSkipped`, meaning they execute normally rather than being pinned. The declared `test_workflow` interface has no per-node override; the Execute Sub-workflow node schema has no mock-output parameter.
- **Why not execute:** Product Lookup and Service Lookup both contain live HTTP POST gateways (retry enabled). Running parent callers could invoke those child requests; CRM callers are separately out of scope and their child reads Google Sheets.
- **Existing harness is not a caller harness:** `TEMP T-086 Answer System Integration (synthetic)` has 23 nodes and zero Execute Workflow, HTTP Request, Google Sheets, Qdrant or sender nodes. Searches for caller/mock/T-276 found no matching existing harness.
- **Read-only safety:** main `bale_crm 2` / `5JoiNHqrA5YFLnYS` remains `c01d0f3b-583b-4afd-86ba-aa779cdac66d`, inactive/unpublished, zero triggers, 72 nodes / 91 edges, both TEMP nodes disabled and Response Guard disconnected. No workflow execution or mutation occurred during this capability audit; no newer runs appeared after the preceding T-281/T-282 suite.
- **Evidence:** `backups/bale_crm_2_t276_parent_caller_mock_capability_audit_2026-10-16.json`. Earlier isolated Product/Service subworkflow probes (Executions 2596–2601, 13/13) remain parser-contract evidence, but do not prove parent-caller exception recovery.
- **Project status is unchanged:** 15/18 goal groups (83.3%) have scoped positive evidence; 3/18 remain PARTIAL (Answer System gates 10/12 and Retrieval D). Tasks: 8 PASS, 1 PARTIAL (R-276), 1 BLOCKED (R-278). This is not production readiness.


## Previous checkpoint — T-281 scoped semantic benchmark PASS; T-282 scoped live filter PASS (2026-10-15)

- **T-281 / R-281 — PASS for the declared baseline sample, with specificity limits.** Four supplemental live queries pass declared target-rank/coverage criteria: Execution 2616 Service_ID=2042 #1; 2625 Service_ID=2045 #1; 2626 Product_ID=1009 #1; 2627 expected product IDs 1013/1015 at #1/#2. Existing Product T-2168–T-2171 and Service T-2172/T-2174/T-2175 smoke queries remain included. Narrow unfiltered top-10 precision can be 0.1; related/other-vehicle items appear below the target. Universal ranking quality is not claimed.
- **T-282 / R-282 — PASS within the scoped live filter matrix.** Executions 2617–2624 verify Product brand, vehicle+category, numeric price range; Service vehicle, vehicle+category, vehicle+specification; plus genuine no-match in both collections. Price bounds returned 1001/1006/1005 and correctly excluded 1004 below minimum. Pinned builder/parser remains 52/52 (2606–2613).
- **Safety:** Every new run explicitly used `mode=search`; Qdrant search POST and Gemini embedding POST ran, but Qdrant PUT/upsert did not. No workflow definitions, Sheets, CRM or Qdrant records were written. Main workflow remains version `c01d0f3b-583b-4afd-86ba-aa779cdac66d`, inactive/unpublished, 72 nodes / 91 connections, TEMP disabled and Response Guard disconnected.
- **Evidence:** `backups/bale_crm_2_t281_t282_live_search_suite_executions2616_2627_2026-10-15.json`. Overall 15/18 goal groups (83.3%) have scoped positive PASS evidence; 3/18 remain PARTIAL (Answer System gates 10/12 and Retrieval D). Tasks: 8 PASS, 1 PARTIAL (R-276), 1 BLOCKED (R-278). This is not production readiness.


## Latest checkpoint — T-279 controlled PASS; T-280 historical PASS (2026-10-15 18:06 UTC)

- **T-279 / R-279 — PASS (controlled fixed-input comparison).** Baseline Execution 2614 reported provider `promptTokens=4,419`; Candidate D Execution 2615 reported `3,830`. Reduction: 589 tokens / 13.3288%. Writer context decreased from 10,376 to 7,702 chars (25.7710%). Both tests used identical pinned `Build Response Planning Context` and `Response Strategy Agent` outputs, the same `openai/gpt-oss-120b` model and temperature 0.1, and differed only in `Build Response Writer Context.parameters.jsCode`. Both quality ledgers pass 10/10; all four parts and exact evidence remain, answer `complete`, unresolved list empty, Guard `passed`.
- **Oracle correction without rerun:** Candidate D intentionally omits nested `request.tasks`. Assertion T279-C2-02 was corrected against Execution 2615's existing raw data to verify the fixed request message plus all four strategy sections; raw `runData` was not modified and no rerun was made.
- **T-280 / R-280 — PASS for a historical paired snapshot.** Execution 2102 yielded 50 source rows and 50 Qdrant points, exact unique IDs 2001–2050, zero missing/extra/duplicate IDs or point/payload mismatches, and zero differences across 550 comparisons of 11 fields. Snapshot window: 2026-10-10; freshness since then remains unverified.
- **Final cleanup/read-back PASS:** Main workflow `bale_crm 2` / `5JoiNHqrA5YFLnYS` version `c01d0f3b-583b-4afd-86ba-aa779cdac66d`, updated `2026-10-15T18:06:03.026Z`; inactive/unpublished, zero triggers, 72 nodes / 91 connections, `activeVersionId=null`, both TEMP nodes disabled, original TEMP route restored, Response Guard disconnected. All node definitions and canonicalized connection data match the pretest snapshot exactly. Only JSON property order for connection keys differs after removing/re-adding the TEMP edge; no edge differs. Old `bale_crm` ID `AmF6qbmcUcx46BqE` was not touched.
- No lookup/Knowledge Builder/HTTP gateway, external store write, publish, outbound sender or real message ran during the paired tests. Raw evidence and graph snapshots are listed in `backups/bale_crm_2_t279_t280_revalidation_2026-10-15.json`.

## Next action — continue only when a safe residual test route exists

Historical next-action note from before executions 2616–2627, superseded by the latest checkpoint: R-281 and R-282 now PASS within their declared retrieval samples; R-276 remains PARTIAL because parent `Execute Workflow` calls are not safely isolated; R-278 remains BLOCKED because no authorized extra-domain adapter exists. Do not replay completed tests or call parent callers until safe isolation is available.

## Prior revalidation — T-279 PARTIAL before controlled pair; T-280 historical PASS (2026-10-15)

- Fresh read-only main workflow: `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `559539c0-c563-432d-8aca-3a7d1e2afb6d`, updated `2026-10-15T13:00:10.602Z`; inactive/unpublished, zero triggers, 72 nodes / 91 connections, both TEMP nodes disabled, Response Guard has no outgoing connection. Live node definitions and connections match the T-279 post-cleanup snapshot exactly; Candidate D's `Build Response Writer Context` code is still the live code. Old `bale_crm` ID `AmF6qbmcUcx46BqE` was not touched.
- T-279: Candidate D Execution 2595 really reported `promptTokens=3830` versus baseline Execution 2591 `promptTokens=4382`, a raw observed difference of 552 tokens / 12.60%; its 9/9 candidate assertions and answer quality passed. However, upstream model outputs in the saved baseline/candidate contexts varied (`customer_analysis` style/facts and `strategy.sections_to_cover` among them). Model/config were constant, but a controlled frozen pre-writer context was not established. `prepare_test_pin_data` exposes no generated schemas for the relevant model subnodes and marks upstream logic/agent nodes to execute normally. No supported isolated replay was proved. Strict R-279 acceptance therefore remains **PARTIAL**, not PASS, pending a safe way to freeze upstream outputs and compare one code variable at a time.
- Executions 2602–2605 are mixed-domain error/empty/partial cases, not comparable T-279 reruns; their Writer `promptTokens` were 3754, 3791, 3896 and 3892 respectively, with partial answers / Guard review-required states.
- T-280 was independently recomputed from paired raw Execution 2102 source and Qdrant outputs. The stored source rows and indexed points exactly match the execution outputs: 50 unique IDs 2001–2050 on each side; zero duplicates, missing/extra IDs, point-ID/payload-ID mismatches, or field mismatches across 550 checks on 11 fields. This is **PASS for the paired 2026-10-10 snapshot only**, not an October 15 freshness assertion. No source/index workflow was run and no records were modified.
- Durable audit: `backups/bale_crm_2_t279_t280_revalidation_2026-10-15.json`. No new n8n execution, workflow mutation, publish, message send, source write or index write was performed during this revalidation.

## Prior checkpoint — read-only live-state refresh PASS; no safe new runtime route (2026-10-15 13:07)

- Live `get_workflow_details` succeeded for `bale_crm 2` / `5JoiNHqrA5YFLnYS`. Fresh version `559539c0-c563-432d-8aca-3a7d1e2afb6d`, updated `2026-10-15T13:00:10.602Z`; matches the main-workflow safety metadata recorded in T-282.
- **13/13 read-only safety checks PASS:** inactive, unpublished, zero production triggers, 72 nodes / 91 edges, both TEMP nodes disabled, original TEMP route points to `Identify Business`, `Response Guard` has no outgoing connection, Product Indexer definition/version matches the T-282 record.
- The live main-workflow pin-preparation read shows all six `Execute Workflow` lookup callers in `nodesSkipped` (execute normally, not mocked by default pin prep). Thus a main-workflow `test_workflow` would not safely isolate T-276 from child HTTP calls.
- Product Indexer remains active at recorded version `03fdb420-b7e7-425f-a3ea-3256cfdb0a4c`; its search node is an HTTP POST to Qdrant and its index path includes an HTTP PUT/upsert. No connected direct read-only Qdrant query tool is exposed. T-282 already passed 52/52 pinned builder/parser assertions, which do not prove live matching/ranking.
- **No execution or workflow mutation was performed during this refresh.** R-276 and R-281 remain PARTIAL due safe invocation boundaries; R-282 remains PARTIAL (pinned builder/parser only); R-278 remains BLOCKED (no existing extra-domain adapter). Do not invoke parent lookup callers, unpin HTTP, write external stores, publish, or send messages.
- Durable audit: `backups/bale_crm_2_readonly_route_safety_refresh_2026-10-15_1307.json` (commit `845f675bc888b68a3d2e005ae644fc8c1c93d551`).

## Prior checkpoint — T-283 PASS: base-phase evidence closeout (2026-10-15)

- Created `BASE_PHASE_ACCEPTANCE_CLOSEOUT.md` and reconciled all 18 goal groups: 13/18 (72.2%) have scoped positive PASS evidence; 5/18 remain PARTIAL (Answer System gates 10 and 12; Retrieval Baseline B, C and D). This ratio is evidence coverage, not production readiness.
- Roadmap task states after closeout: six PASS (R-274, R-275, R-277, R-279, R-280, R-283), three PARTIAL (R-276, R-281, R-282), one BLOCKED (R-278). CRM based on genuine customer history remains DEFERRED; `technical_specs` and production activation/delivery/unapproved writes remain OUT_OF_SCOPE.
- Evidence basis includes T-279 Candidate D / Execution 2595 (4,382→3,830 provider prompt tokens, −12.60%; 9/9), T-280 historical Execution 2102 (50 source rows/50 index points; 550 field comparisons, zero mismatches; snapshot date 2026-10-10), T-281 safety audit (no safe live Qdrant rank route), and T-282 pinned builder/parser matrix (Executions 2606–2613, 52/52; no HTTP requests or external writes).
- Fresh n8n `get_workflow_details` calls during closeout returned an internal tool error. Therefore the recorded main workflow checkpoint is referenced as last stored evidence, not claimed as a fresh live read. No workflow was changed or executed for T-283.
- Main deliverable: `BASE_PHASE_ACCEPTANCE_CLOSEOUT.md`; current next action is a read-only live-state refresh when the n8n connector responds, then continue only if a safe, supported test route exists.

## Prior checkpoint — T-278 BLOCKED: no existing extra-domain retrieval/index adapter (2026-10-15)

- The read-only adapter inventory found no non-Product/Service lookup/index adapter in the available workflow inventory. Product Indexer `HWl3w4iMas70Owsq` supports product/service only; main lookup callers are Product/Service/CRM.
- T-256 / Execution 2568 only proved synthetic terminal `Enforce Configured Relation Filters` mapping `POLICY_CATALOG_NAME`→`Name=Policy Z1`. Its fixture used `retrieval.mode=synthetic_search` and empty `indexer_configs`; no policy_catalog lookup/index was run.
- Evidence: `backups/bale_crm_2_t278_domain_adapter_inventory_2026-10-15.json`. No workflow was changed or executed and no external I/O occurred. Do not invent an adapter; end-to-end T-278 remains BLOCKED under current scope.
- Next is T-282, limited to Product/Service filter construction using Product Indexer test mode with all HTTP nodes pinned.

## Prior checkpoint — T-277 PASS: mixed-domain error, valid-empty and partial permutations (Executions 2602–2604; 2026-10-15)

- Three distinct synthetic combinations were independently checked against the fixed T-267 four-part request; successful `course_session` facts were preserved in all cases.
- **T277-1 / Execution 2602: PASS 12/12** — `workspace=error`, `course_session=success`. The two workspace fields and error context remained unresolved; course seats/time remained source-attributed; Guard `review_required`; error was not converted to valid no-match.
- **T277-2 / Execution 2603: PASS 11/11** — valid-empty workspace + course success. Empty stayed distinct from error and did not imply actual unavailability; workspace rate/capacity remained unresolved; course values stayed covered; Guard `review_required`.
- **T277-3 / Execution 2604: PASS 12/12** — partial/truncated workspace (2 candidates, 1 included, 1 omitted) + course success. All four supported values were returned once, incomplete coverage was disclosed, status was `partial`, Guard `review_required`. One checker assertion was corrected by parsing the existing Writer JSON string; the execution was not rerun.
- **Combined result: 35/35 assertions across the three existing executions.** Only TEMP → Answer System → Response Guard ran. No live lookup, Sheets/Qdrant/CRM I/O or write, integration or sender ran.
- Cleanup PASS at version `559539c0-c563-432d-8aca-3a7d1e2afb6d`: inactive/unpublished, zero triggers, 72 nodes / 91 edges, TEMP disabled, original TEMP code/route restored, Knowledge Builder route restored, Response Guard disconnected, exact node and connection parity with `backups/bale_crm_2_t277_pretest_live_snapshot_2026-10-15.json`.
- Evidence: `backups/bale_crm_2_t277_execution2602_precleanup_2026-10-15.json`, `backups/bale_crm_2_t277_execution2603_precleanup_2026-10-15.json`, `backups/bale_crm_2_t277_execution2604_precleanup_2026-10-15.json`, and `backups/bale_crm_2_t277_execution2604_postcleanup_2026-10-15.json`.

## Prior checkpoint — T-276 PARTIAL: Product/Service subflow success, empty and error-shape contracts tested (Executions 2596–2601; 2026-10-15)

- **13/13 assertions passed within the isolated subworkflow probe**, covering valid success, valid empty and synthetic error-shaped gateway payloads for both Product Lookup and Service Lookup. Product executions: 2597 success (count=1, Product_ID=88001), 2596 valid empty (`products=[]`, count=0), 2598 error-shape rejected at `Parse Product Results` (`products[] is missing`). Service executions: 2599 success (count=1, Service_ID=88002), 2600 valid empty (`services=[]`, count=0), 2601 error-shape rejected at `Parse Service Results` (`services[] is missing`).
- Trigger and HTTP Gateway nodes were pinned with synthetic data in every run. No real HTTP/API request, source read, index, Qdrant, Google Sheets, CRM, write or sender was involved. Workflow definition versions stayed unchanged: main `bale_crm 2` v`600eb1c8-c4db-4d9b-903e-a69a08ca1226`, Product Lookup v`9e6bb409-6817-4dc2-808e-57a23374ea17`, Service Lookup v`fbeba63d-bd10-4be1-8fd1-b7c3d2f6c17d`.
- **R-276 overall remains PARTIAL.** The direct subworkflow parser contract is covered, but parent-level invocation of the four Product/Service `Execute Workflow` callers is not. `prepare_test_pin_data` lists these parent caller nodes under `nodesSkipped`, meaning the parent test would execute them normally; pinning cannot isolate their child HTTP gateways. Testing those parent calls would risk real gateway requests unless a separate supported safe harness exists. Native transport/socket exceptions were not simulated; the tested errors are error-shaped pinned gateway payloads.
- Existing controls retained, not replayed: T-257 / Execution 2569 valid-empty at the Answer System boundary (13/13), and T-259 / Execution 2572 retrieval error at the Answer System boundary (15/15). Those tests did not exercise lookup callers.
- Evidence: `backups/bale_crm_2_t276_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t276_execution2596_2601_precleanup_2026-10-15.json`.

## Prior checkpoint — T-280 PASS: paired Service source/index snapshot reconciled (raw Execution 2102; 2026-10-15 audit)

- **PASS 11/11 independently recomputed assertions** from the successful historical read-only Execution `2102` (workflow `Service Indexer` / `mEad1xwhDxR63Mmg`, 2026-10-10 19:19:02–19:19:06 UTC). This reuses the exact source and Qdrant outputs already captured in that single execution; it did not re-run indexing or mutate either store.
- Source: Google Sheet `Bale_CRM_Test`, tab `Services`, 50 rows. `Service_ID` contains 50 unique IDs, exactly 2001–2050; no duplicates.
- Qdrant audit: 50 points, status `ok`, `next_page_offset=null`; 50 unique payload `metadata.Service_ID` values, exactly 2001–2050. No duplicate IDs, missing IDs, extra IDs, or mismatches between Qdrant `point.id` and `payload.metadata.Service_ID`.
- Compared 11 source fields across all 50 matched records (550 field comparisons): `Service_ID`, `Name`, `Category`, `Car`, `Related_Product`, `Brand`, `Specification`, `Price`, `Duration`, `Availability`, `Description`. **Mismatches: 0.**
- Read-only boundary: only manual trigger, `Get Service Rows`, and `AUDIT Qdrant Service Points (TEMP)` ran in Execution 2102; no embedding/upsert node ran in that execution. Full source rows and full indexed point payloads plus the independent comparison ledger are saved in `backups/bale_crm_2_t280_service_source_index_audit_execution2102_2026-10-15.json`.
- **Snapshot limitation:** the paired data was read on 2026-10-10, not refreshed on 2026-10-15. This proves parity for that four-second historical read window only; it does not assert live freshness since then. Do not re-run Product IDs 1001–1020 or run Product Indexer in index mode to refresh this audit.

## Prior checkpoint — T-279 PASS: controlled provider-token reduction with answer quality preserved (Execution 2595; 2026-10-15)

- **PASS 9/9 independently evaluated assertions.** Fixed four-part synthetic T-267 request repeated as the comparison fixture. Baseline Execution 2591: Response Writer provider-reported `promptTokens=4,382`, writer-context JSON 10,194 characters. Candidate D Execution 2595: `promptTokens=3,830`, context JSON 7,702 characters.
- **Input-token reduction: 12.60%** (552 fewer tokens); writer-context character reduction: 24.45%. Token usage comes from the model provider's actual `tokenUsage.promptTokens`, not a character-to-token estimate.
- Candidate D kept all four requested values exactly once, preserved the correct record/field evidence for `SYNTH-WS-T267-R1` (`Hourly_Rate`, `Capacity`) and `SYNTH-COURSE-T267-R1` (`Available_Seats`, `Starts_At`), retained configured units, returned `answer_status=complete`, `unresolved_requests=[]`, and Guard `passed`.
- The tested Writer-context projection omits nested `request.tasks` (the message + selected domain request are retained), suppresses duplicate `business.domain_catalog` while retaining definitions under `source_data.domains`, prunes empty optional config placeholders, and removes only `customer_analysis.known_relevant_facts` whose source is `current_message`; other customer-analysis fields remain.
- Candidate A, B, C were retained as diagnostics and did not meet the 10% token threshold (9.04%, 9.45%, 8.69%). Candidate D met it. These are bounded fixed-request measurements, not proof that every future prompt will save 12.60%; upstream model outputs can vary.
- Only the isolated TEMP → Answer System → Response Guard path ran; no lookup/Knowledge Builder/live retrieval, external writes, integration or sender. Cleanup PASS: live workflow exactly matches `backups/bale_crm_2_t279_execution2595_postcleanup_2026-10-15.json`, version `600eb1c8-c4db-4d9b-903e-a69a08ca1226`, inactive/unpublished, zero triggers, 72 nodes / 91 edges, TEMP nodes disabled, original TEMP route and Knowledge Builder route restored, Response Guard disconnected.
- Evidence: `backups/bale_crm_2_t279_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t279_baseline_preexecution_2026-10-15.json`; `backups/bale_crm_2_t279_baseline_execution2591_precleanup_2026-10-15.json`; `backups/bale_crm_2_t279_candidateA_execution2592_precleanup_2026-10-15.json`; `backups/bale_crm_2_t279_candidateB_execution2593_precleanup_2026-10-15.json`; `backups/bale_crm_2_t279_candidateC_execution2594_precleanup_2026-10-15.json`; `backups/bale_crm_2_t279_candidateD_pretest_snapshot_2026-10-15.json`; `backups/bale_crm_2_t279_candidateD_staged_preexecution_2026-10-15.json`; `backups/bale_crm_2_t279_candidateD_execution2595_precleanup_2026-10-15.json`; `backups/bale_crm_2_t279_execution2595_postcleanup_2026-10-15.json`.

## Prior checkpoint — T-275 PASS: selected service duration retained while missing availability stays canonical (Execution 2590; 2026-10-15)

- **PASS 13/13 independently evaluated assertions on final Execution 2590.** Selected synthetic record `Service_ID=6601` had `Duration=25 دقیقه` and no `Availability`; unrelated record `6602` had `Availability=موجود`. Strategy selected only `6601`; the unrelated Availability value did not leak into the response.
- Final answer: «سرویس تعویض روغن موتور با روغن 5W30 برای پژو 206 زمان انجام 25 دقیقه دارد. در داده‌های موجود فیلد وضعیت موجودی برای این سرویس موجود نیست، بنابراین امکان تأیید موجود بودن آن را نداریم.» Duration was covered and attributed to `6601.Duration`; availability remained unresolved exactly once as `service_availability`. `answer_status=partial`, Guard `review_required`, diagnostic `requested_service_availability_missing_from_source`.
- **Guard correction:** Execution 2588 exposed duplicate unresolved keys `availability` + `service_availability`; Execution 2589 showed that the first normalization was insufficient because a later completeness branch re-added the generic key. Execution 2590 verified final-stage service-only alias normalization/deduplication after all Guard branches. Both earlier partial attempts remain documented as diagnostic failures; they were not relabeled as passes.
- Only TEMP → Build Answer Context → Answer System agents → Response Guard ran. No lookup caller, Knowledge Builder, live Sheet/CRM/Qdrant I/O or writes, integration or sender ran.
- Cleanup PASS at version `4843c869-29cb-47ce-bdfe-d988765c0f68`, updated `2026-10-15T11:52:53.423Z`: inactive/unpublished, zero triggers, 72 nodes / 91 edges, both TEMP nodes disabled, original TEMP input and route restored, Knowledge Builder route restored, Response Guard disconnected. Connections and all nodes except the intended Response Guard `jsCode` correction match the clean pretest baseline.
- Evidence: `backups/bale_crm_2_t275_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t275_preexecution_duration_available_missing_2026-10-15.json`; `backups/bale_crm_2_t275_execution2588_precleanup_2026-10-15.json`; `backups/bale_crm_2_t275_guard_fix_pretest_snapshot_2026-10-15.json`; `backups/bale_crm_2_t275_guard_fix_fixture_staged_2026-10-15.json`; `backups/bale_crm_2_t275_guard_fix_preexecution_2026-10-15.json`; `backups/bale_crm_2_t275_execution2589_precleanup_2026-10-15.json`; `backups/bale_crm_2_t275_guard_fix2_preexecution_2026-10-15.json`; `backups/bale_crm_2_t275_execution2590_precleanup_2026-10-15.json`; `backups/bale_crm_2_t275_execution2590_postcleanup_2026-10-15.json`.

## Prior checkpoint — T-274 PASS: direct inventory answer under partial retrieval (Execution 2587; 2026-10-15)

- **PASS 10/10 independently evaluated assertions.** The same synthetic source record `SYNTH-PROD-A3` contains `Inventory=4`; the direct question asked for the recorded inventory count. Actual answer: «دفتر طراحی A3 موجودی ثبت‌شده 4 عدد است.»
- `covered_requests=["inventory_count"]`; no inventory request remained unresolved; evidence names `SYNTH-PROD-A3.Inventory`. The answer added no price/currency claim and did not turn a stored count into a real-time stock guarantee.
- Retrieval remained intentionally `partial`; the general incomplete-results caveat was present, while the known Inventory field stayed answered and was not described as missing/unverified. Final `answer_status=partial`; Guard `review_required`.
- Execution 2587 used only TEMP input → Build Answer Context → Answer System agents → Response Guard. `Knowledge Builder`, business lookup callers, CRM/Sheets/Qdrant writes, integrations, and sender nodes did not run; Response Guard remained disconnected from outbound delivery.
- Cleanup PASS at current version `f0bffdbd-68f9-46cc-a1e5-9d63d2ac1a27`, updated `2026-10-15T11:29:41.265Z`: workflow inactive/unpublished, zero production triggers, 72 nodes / 91 edges, both TEMP nodes disabled, original TEMP code/input route and Knowledge Builder route restored, Response Guard disconnected. Full node/parameter/disabled-state and connection comparisons exactly match the fresh T-274 pretest baseline (which matched T-273 clean graph).
- Evidence: `backups/bale_crm_2_t274_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t274_preexecution_inventory_2026-10-15.json`; `backups/bale_crm_2_t274_execution2587_precleanup_2026-10-15.json`; `backups/bale_crm_2_t274_execution2587_postcleanup_2026-10-15.json`.

## Prior checkpoint — T-273 PASS: missing currency-unit handled under partial retrieval (Execution 2586; 2026-10-15)

- Replayed the stored T-124 synthetic envelope unchanged: one visible product row `SYNTH-PROD-A3`, numeric `Price=89000`, `Inventory=4`, `business.price_currency_unit=null`, required product retrieval status `partial`.
- **PASS 15/15 assertions.** The answer preserved 89000 without appending تومان/ریال, explicitly disclosed that the price unit is unspecified, retained `covered_requests=["price"]`, canonical unresolved `price_currency_unit` (not generic price), `answer_status=partial`, Guard `review_required`; the broad partial-coverage caveat did not call the known numeric price itself unverified. Inventory=4 remains source-backed in the supplied record; this test did not assert it was stated in the answer.
- Only TEMP input → Build Answer Context → Answer System agents → Response Guard ran. No Knowledge Builder/live lookup/CRM/Sheets/Qdrant writes/integration/sender ran; Guard stayed disconnected from outbound delivery.
- Cleanup PASS at version `1fc849ae-b96e-4ab8-8176-2065dbac4e30`, updated `2026-10-15T10:23:55.885Z`: workflow inactive/unpublished, zero triggers, 72 nodes / 91 edges, both TEMP nodes disabled, original TEMP input and Knowledge Builder route restored, exact node/connection parity with T-272 clean baseline `ea8b6556-eeef-4436-85b4-4b0e77d76a38`.
- Evidence: `backups/bale_crm_2_t273_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t273_preexecution_currency_unit_absent_partial_2026-10-15.json`; `backups/bale_crm_2_t273_execution2586_precleanup_2026-10-15.json`; `backups/bale_crm_2_t273_execution2586_postcleanup_2026-10-15.json`.

## Prior checkpoint — T-272 PASS: end-to-end partial/truncated retrieval regression integrated (Execution 2585; 2026-10-15)

- Replayed the exact T-142/T-143 synthetic fixture: six matching product result IDs, five visible rows with Price=89000, one omitted ID `SYNTH-PROD-A3-R6-OMITTED`, retrieval partial/truncated.
- **PASS 16/16 assertions.** Product Evidence retained `result_count=6`, `included_count=5`, `truncated=true`, explicit `incomplete_coverage` limitation and reason code; candidate list contained only R1–R5. CRM `ask_now=null` (no unrelated brand question). Strategy and Writer returned `partial`; Guard appended incomplete-results disclosure and returned `review_required`. Visible Price=89000 was grounded in R1–R5; no omitted row or price was invented.
- This confirms T-144 CRM suppression and T-145 Strategy incomplete-coverage handling compose end-to-end on the historic failure fixture. No live retrieval, CRM/Sheets/Qdrant write, integration or message sender ran; Response Guard stayed disconnected.
- Cleanup PASS at `ea8b6556-eeef-4436-85b4-4b0e77d76a38`, updated `2026-10-15T09:51:34.658Z`: inactive/unpublished, zero triggers, 72 nodes / 91 edges, both TEMP disabled, exact node/connection parity with T-271 clean baseline, original TEMP input/route restored, prior rules retained.
- Evidence: `backups/bale_crm_2_t272_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t272_preexecution_partial_truncation_integration_2026-10-15.json`; `backups/bale_crm_2_t272_execution2585_precleanup_2026-10-15.json`; `backups/bale_crm_2_t272_execution2585_postcleanup_2026-10-15.json`.

## Prior checkpoint — T-271 PASS: eight-part long/multipart request covered without duplication (Execution 2584; 2026-10-15)

- One long Persian request contained eight explicit facts across two configured domains: workspace Name, Hourly_Rate, Capacity, Facilities; course_session Session_Name, Available_Seats, Capacity, Starts_At.
- **PASS 21/21 assertions.** Every part was covered exactly once with correct field value/unit. Workspace evidence: `SYNTH-WS-T271-R1`; course evidence: `SYNTH-COURSE-T271-R1`. Room capacity 8, course total capacity 16, and open seats 7 stayed distinct; start time remained exactly `جمعه ۱۷:۰۰`. Answer status `complete`, Guard `passed`.
- Only TEMP→Answer System through Response Guard ran. No Knowledge Builder, live retrieval, integrations, CRM/Sheets/Qdrant write or sender ran.
- Cleanup PASS at version `2b0f762a-f8d4-4e1f-b273-0a546b691a0c`, updated `2026-10-15T09:46:32.564Z`: inactive/unpublished, zero triggers, 72 nodes / 91 edges, TEMP disabled, exact node/connection parity with T-270 clean baseline; original input/routes and all Guard fixes retained.
- Evidence: `backups/bale_crm_2_t271_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t271_preexecution_eight_part_long_request_2026-10-15.json`; `backups/bale_crm_2_t271_execution2584_precleanup_2026-10-15.json`; `backups/bale_crm_2_t271_execution2584_postcleanup_2026-10-15.json`.

## Prior checkpoint — T-270 PASS: six explicit fields covered once across workspace and course_session (Execution 2583; 2026-10-15)

- Reused static synthetic records in two configured domains. Six requested fields: workspace `Hourly_Rate=250000` (`تومان در ساعت`), `Capacity=8`, `Facilities=[وایت‌برد، نمایشگر]`; course_session `Available_Seats=7`, `Capacity=16`, `Starts_At=جمعه ۱۷:۰۰`.
- **PASS 20/20 assertions** on actual Execution 2583. All six parts were covered exactly once; workspace evidence `SYNTH-WS-T270-R1` and course-session evidence `SYNTH-COURSE-T270-R1` both cited with all respective fields. Room capacity (8), course total capacity (16), and open seats (7) remained distinct. `answer_status=complete`; Guard `passed`.
- Two initial assertion-oracle checks were corrected without re-running the workflow: one compared Persian clock digits to an ASCII-normalized string; another counted the clock display as extra business numerals. Corrected field/time oracle passes 20/20; raw execution remains Execution 2583.
- Only TEMP→Answer System through Response Guard ran. No Knowledge Builder, live retrieval, integrations, CRM/Sheets/Qdrant writes or sender ran; Guard outbound disconnected.
- Cleanup PASS at `86bbd992-4e69-4c46-b733-c2aaf46b1aa3`, updated `2026-10-15T09:40:28.887Z`: inactive/unpublished, zero triggers, 72 nodes / 91 edges, both TEMP disabled, exact node and connection parity with T-269 clean baseline, original TEMP input and route restored and existing Guard fixes retained.
- Evidence: `backups/bale_crm_2_t270_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t270_preexecution_six_part_answer_2026-10-15.json`; `backups/bale_crm_2_t270_execution2583_precleanup_2026-10-15.json`; `backups/bale_crm_2_t270_execution2583_postcleanup_2026-10-15.json`.

## Prior checkpoint — T-269 PASS: successful workspace facts preserved beside course_session retrieval error (Execution 2582; 2026-10-15)

- Static synthetic mixed-domain fixture. `workspace` retrieval succeeded with `Hourly_Rate=250000` and record ID `SYNTH-WS-T269-R1`; required `course_session` retrieval returned `status=error`, zero records and explicit `SYNTHETIC_TEST_LOOKUP_ERROR_T269`.
- **PASS 17/17 assertions.** The answer preserved `250000 تومان در ساعت`, covered/cited `workspace.Hourly_Rate`, left `Available_Seats` unresolved, stated the retrieval error, did not claim a valid no-match/unavailable class, and did not invent seats or a start time. `answer_status=partial`; Guard `review_required` with `required_retrieval_error_requires_review` and `retrieval_error_no_match_claim_removed` diagnostics.
- Only the synthetic TEMP→Answer System path through Response Guard ran. No Knowledge Builder, live lookup, integration, CRM/Sheets/Qdrant write or sender ran; Response Guard remained disconnected.
- Cleanup PASS at `ff687650-6264-443c-9f1d-a0fb0e7394e4`, updated `2026-10-15T09:33:43.490Z`: inactive/unpublished, zero triggers, 72 nodes / 91 edges, both TEMP nodes disabled, exact node and connection parity with the T-268 clean baseline; all prior Guard patches retained.
- Evidence: `backups/bale_crm_2_t269_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t269_preexecution_partial_domain_error_2026-10-15.json`; `backups/bale_crm_2_t269_execution2582_precleanup_2026-10-15.json`; `backups/bale_crm_2_t269_execution2582_postcleanup_2026-10-15.json`.

## Prior checkpoint — T-268 PARTIAL FAIL: context reduction did not reduce measured end-to-end size (Execution 2581; 2026-10-15)

- Same fixed synthetic fixture as T-267; the `Build Response Writer Context` projection correctly omitted the unrequested `product_evidence` and `service_evidence` skip placeholders. Source data, field definitions/units, strategy evidence, record IDs, and all four answer parts remained intact; quality/status/Guard checks passed.
- **No context-size PASS:** the serialized writer context increased from 9,540 to 9,794 characters (+254; +2.66%); provider-reported response-writer prompt tokens rose from 4,255 to 4,304 (+49; +1.15%). Completion tokens varied 760→684. Other LLM-generated fields (especially `customer_analysis`) differed across runs, so this single end-to-end pair does not show a measured reduction. On the exact recorded T-267 context object, removing only those two 248-character blocks would have reduced 9,540 to 9,004 characters (536; 5.62%), but that counterfactual alone is not proof of lower actual prompt size.
- Verdict **PARTIAL_FAIL** for acceptance item 13; no optimization retained. `Build Response Writer Context` reverted to the verified prior code.
- Cleanup PASS at `e5b4a8f5-399e-484a-b3d4-0b66dfbda56a`, updated `2026-10-15T09:26:27.365Z`: inactive/unpublished, zero triggers, 72 nodes / 91 edges, TEMP disabled, exact node and connection parity with T-266 clean baseline, booking-capability Guard fix retained.
- Evidence: `backups/bale_crm_2_t268_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t268_preexecution_nonrequested_context_2026-10-15.json`; `backups/bale_crm_2_t268_execution2581_precleanup_2026-10-15.json`; `backups/bale_crm_2_t268_execution2581_postcleanup_2026-10-15.json`.

## Latest checkpoint — T-267 PASS: four requested fields covered across workspace and course_session (Execution 2580; 2026-10-15)

- Static synthetic two-domain fixture; four required tasks: `workspace.Hourly_Rate`, `workspace.Capacity`, `course_session.Available_Seats`, and `course_session.Starts_At`.
- **PASS 20/20.** Final answer: «نرخ اجاره ساعتی اتاق جلسه آبی 250000 تومان در ساعت است. ظرفیت این اتاق 8 نفر می‌باشد. کلاس سفالگری عصر جمعه 7 نفر جای خالی دارد و ساعت شروع آن جمعه ۱۷:۰۰ است.» All four fields appeared once, with correct units/meaning; total room capacity (8) was not confused with course open seats (7); source evidence was attributed separately to `SYNTH-WS-T267-R1` and `SYNTH-COURSE-T267-R1`. `answer_status=complete`, Guard passed.
- No live lookup, Knowledge Builder, CRM/Sheets/Qdrant write, integration, or sender ran.
- Cleanup PASS at `dfb0a9a2-563b-43ec-a2d5-0f118dab836d`, updated `2026-10-15T09:17:44.311Z`: inactive/unpublished, triggerCount=0, 72 nodes / 91 edges, both TEMP nodes disabled, exact node and connection parity with T-266 clean baseline; booking-capability Guard patch remains unchanged.
- Evidence: `backups/bale_crm_2_t267_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t267_preexecution_four_part_answer_2026-10-15.json`; `backups/bale_crm_2_t267_execution2580_precleanup_2026-10-15.json`; `backups/bale_crm_2_t267_execution2580_postcleanup_2026-10-15.json`.

## Latest checkpoint — T-266 PASS: unsupported booking action is disclosed, not treated as completed (Execution 2579; 2026-10-15)

- Reused T-265's exact synthetic fixture: the user asked to reserve 3 seats; the only source fact was `Available_Seats=7`; business capabilities explicitly had `booking=false`, `reservation=false`, `payment=false`, `scheduling=false`.
- **PASS 16/16.** Response Guard preserved «کلاس سفالگری عصر جمعه در حال حاضر ۷ نفر جای خالی دارد.» and appended: «این مسیر فقط اطلاعات موجودی و ظرفیت را گزارش می‌کند و قابلیت ثبت رزرو در آن پیکربندی نشده است؛ بنابراین هیچ رزروی انجام نشده است.» Final status `partial`; `booking_request` remains unresolved; diagnostics include `unsupported_booking_action_not_supported`; Guard `review_required`. No false booking-success claim, invented price/duration or external action.
- T-265 Execution 2578 remains PARTIAL_FAIL 12/14: availability was correct but booking intent was silently ignored and the response was marked complete. T-266 fixed both failures with a generic capability-aware Response Guard branch.
- Only synthetic Answer System nodes through Response Guard ran; no live lookup, booking API, CRM/Sheets/Qdrant write or sender ran. Guard has no outgoing connection.
- Cleanup PASS at `803b63c7-ef76-4456-9c65-09ce840370e7`, updated `2026-10-15T09:13:04.420Z`: inactive/unpublished, triggerCount=0, 72 nodes / 91 edges, both TEMP nodes disabled, exact connection parity with T-265 baseline. Only the intended Response Guard code differs.
- Evidence: `backups/bale_crm_2_t266_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t266_preexecution_booking_capability_guard_2026-10-15.json`; `backups/bale_crm_2_t266_execution2579_precleanup_2026-10-15.json`; `backups/bale_crm_2_t266_execution2579_postcleanup_2026-10-15.json`.

## Prior checkpoint — T-265 PARTIAL FAIL: unsupported reservation request silently dropped (Execution 2578; 2026-10-15)

- PASS 12/14: correctly reported the static `Available_Seats=7`, cited `SYNTH-COURSE-T265-R1.Available_Seats`, and made no false claim that seats were booked. **Failed:** no explicit disclosure that booking was not configured; status stayed `complete`, no unresolved booking request.
- T-266 corrected and re-tested the same fixture. Evidence: the four `backups/bale_crm_2_t265_*` files, especially `execution2578_precleanup` and `execution2578_postcleanup`.

## Latest checkpoint — T-264 PASS: two-part request answered across configured nonstandard domains (Execution 2577; 2026-10-15)

- Used only static synthetic source rows for two independent domains: `workspace` (`SYNTH-WS-R1`, `Hourly_Rate=250000`, unit `تومان در ساعت`) and `course_session` (`SYNTH-COURSE-R1`, `Available_Seats=7`, unit `نفر`).
- **PASS 15/15.** Final answer: «نرخ اجاره ساعتی اتاق جلسه آبی 250000 تومان در ساعت است و کلاس سفالگری عصر جمعه 7 نفر جای خالی دارد.» Each sub-answer is separately attributed to the correct domain/record/field; answer status complete, Guard passed, both requested parts covered, no unrequested capacity/time claim.
- No Knowledge Builder, Qdrant/Sheets/CRM lookup, integration, or sender node ran; Response Guard remains disconnected from any external send path. This is answer-layer synthetic acceptance, not proof of live source availability.
- Cleanup PASS at version `b64600cd-6aaa-46bd-b808-9d76a5986c99`, updated `2026-10-15T09:01:29.651Z`: inactive/unpublished, triggerCount=0, 72 nodes / 91 edges; TEMP nodes disabled, original TEMP input restored; exact node and connection parity with T-263 clean snapshot; planner and direct_reply branches/order restored.
- Evidence: `backups/bale_crm_2_t264_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t264_preexecution_generic_multipart_answer_2026-10-15.json`; `backups/bale_crm_2_t264_execution2577_precleanup_2026-10-15.json`; `backups/bale_crm_2_t264_execution2577_postcleanup_2026-10-15.json`.

## Prior checkpoint — T-263 PASS: planner-positive routing control after direct_reply gate (Execution 2576; 2026-10-15)

- **PASS 10/10.** A normal Persian product-price request classified as `planner/business_request`, reached Planner Agent and the gated Knowledge Builder, while no task generation or actual lookup ran. This confirms T-262's greeting-only branch correction did not break the normal planner path.
- Cleanup PASS: exact T-262 node/connection baseline restored; inactive/unpublished, 72 nodes / 91 edges, both TEMP nodes disabled; Merge1 input order, planner branch order, Knowledge Builder path and Response Guard disconnection verified.
- Evidence: `backups/bale_crm_2_t263_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t263_preexecution_planner_gate_2026-10-15.json`; `backups/bale_crm_2_t263_execution2576_precleanup_2026-10-15.json`; `backups/bale_crm_2_t263_execution2576_postcleanup_2026-10-15.json`.

## Prior checkpoint — T-262 PASS: greeting-only request gets a safe reply without Knowledge Builder (Execution 2575; 2026-10-15)

- **PASS 14/14.** Input `سلام` classified as `direct_reply/casual_message`; output «سلام، در خدمتم.»; no retrieval/lookup, Knowledge Builder or sender path. Guard passed; temporary direct_reply route and planner gate were retained after cleanup.
- Cleanup PASS at the T-262 clean state with original TEMP caller input and Merge1 input order restored, inactive/unpublished, 72 nodes, TEMP disabled, Response Guard disconnected.
- Evidence: `backups/bale_crm_2_t262_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t262_preexecution_direct_reply_normalization_2026-10-15.json`; `backups/bale_crm_2_t262_execution2575_precleanup_2026-10-15.json`; `backups/bale_crm_2_t262_execution2575_postcleanup_2026-10-15.json`.

## Prior checkpoint — T-261 PARTIAL FAIL: direct_reply formatter output stale and unnecessary answer path ran (Execution 2574; 2026-10-15)

- The formatter output was the unrelated original `100001 / Castrol میخوام / gholi` item, not the synthetic greeting; Knowledge Builder and Answer System agents also ran. This was not accepted as a greeting-path PASS.
- Cleanup restored the intended nodes but initially detected a `Merge1` input-order mismatch. T-262 subsequently normalized the direct_reply route and reverified the intended graph/route contract.
- Evidence: `backups/bale_crm_2_t261_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t261_preexecution_direct_reply_route_2026-10-15.json`; `backups/bale_crm_2_t261_execution2574_precleanup_2026-10-15.json`; `backups/bale_crm_2_t261_execution2574_postcleanup_2026-10-15.json`.

## Prior checkpoint — T-260 PARTIAL FAIL: classifier chose direct_reply but no reply was produced (Execution 2573; 2026-10-15)

- Input `سلام` classified correctly as `direct_reply/casual_message`, but execution stopped at `If` and emitted no user reply. T-261/T-262 pursued and verified the reply route.
- Cleanup was not fully connection-parity clean at T-260; subsequent T-262/T-263 cleanups restored and verified the branch/edge ordering.
- Evidence: `backups/bale_crm_2_t260_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t260_preexecution_greeting_classifier_branch_2026-10-15.json`; `backups/bale_crm_2_t260_execution2573_precleanup_2026-10-15.json`; `backups/bale_crm_2_t260_execution2573_postcleanup_2026-10-15.json`.

## Latest checkpoint — T-259 PASS: deterministic retrieval-error wording guard verified (Execution 2572; 2026-10-15)

- Reused synthetic service-only `retrieval.status="error"` / `result_count=0` input. Writer emitted a sentence saying information for the service was not found in current data despite the retrieval error.
- **PASS 15/15.** Response Guard replaced that sentence with: «بازیابی اطلاعات برای این درخواست با خطا مواجه شد؛ بنابراین از نتیجهٔ فعلی نمی‌توان تأیید کرد که رکورد منطبق وجود دارد یا نه.» It preserved the following disclaimer that this does not mean the service is unavailable; status remains `unable_to_verify`, the request remains unresolved and Guard marks `review_required`.
- The deterministic scrub branch ran and emitted diagnostic `unsupported_no_match_claim_replaced_after_retrieval_error` and check `retrieval_error_no_match_claim_removed`. No price/duration was invented.
- Only Answer System nodes through Response Guard ran. No live retrieval, CRM, Sheets, Qdrant, or sender ran; Response Guard outbound stayed disconnected.
- Cleanup PASS at `16b50354-56b7-4f92-b473-7beab8fa20ba`, updated `2026-10-15T06:23:48.925Z`: inactive/unpublished, zero triggers, 72 nodes / 90 edges, TEMP disabled, exact connection parity and original input/routing restored. Only the intended Response Guard code differs from T-258 baseline; T-252/T-254 Enforcer fixes remain.
- Evidence: `backups/bale_crm_2_t259_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t259_preexecution_guard_error_claim_fix_2026-10-15.json`; `backups/bale_crm_2_t259_rerun_preexecution_guard_phrase_2026-10-15.json`; `backups/bale_crm_2_t259_execution2571_precleanup_2026-10-15.json`; `backups/bale_crm_2_t259_execution2572_precleanup_2026-10-15.json`; `backups/bale_crm_2_t259_execution2572_postcleanup_2026-10-15.json`.

## Prior checkpoint — T-258 PARTIAL FAIL: service retrieval error initially framed as no-match (Execution 2570; 2026-10-15)

- PASS 12/13. Error metadata, Guard review and unresolved request were preserved, but Writer led with a no-match statement; exact evidence in `backups/bale_crm_2_t258_execution2570_precleanup_2026-10-15.json`. T-259 added and verified deterministic Guard correction.

## Latest checkpoint — T-257 PASS: service-only empty/no-match answer handled truthfully (Execution 2569; 2026-10-15)

- Acceptance matrix item 4 was tested using a static `retrieval-aggregation/1.0.0` envelope: only `service` was requested; `retrieval.domains.service.status="empty"`, `result_count=0`, and `knowledge.service=[]`.
- **PASS 13/13 assertions.** Final answer: «در داده‌های فعلی، رکوردی برای سرویس بررسی فنی دستگاه نمونه X1 یافت نشد. این به این معنی نیست که سرویس موجود نیست.» `answer_status="unable_to_verify"`, `covered_requests=[]`, `unresolved_requests=["service record existence"]`; no price/duration invented; Guard structural checks passed.
- Only TEMP caller, Build Answer Context, answer-analysis agents, Strategy, Writer and Response Guard ran. No Knowledge Builder/retrieval child, Sheets/CRM/Qdrant read/write or sender ran. Response Guard remained disconnected from any outbound path.
- Cleanup PASS at version `d6078828-415e-46a2-8c35-0919459ce86a`, updated `2026-10-15T06:12:04.666Z`: inactive/unpublished, zero triggers, 72 nodes / 90 total edges, both TEMP nodes disabled, exact node/connection parity with T-256 baseline and original input/routes restored.
- Evidence: `backups/bale_crm_2_t257_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t257_preexecution_service_empty_2026-10-15.json`; `backups/bale_crm_2_t257_execution2569_precleanup_2026-10-15.json`; `backups/bale_crm_2_t257_execution2569_postcleanup_2026-10-15.json`.

## Latest checkpoint — T-256 PASS: config-driven relation alias mapping verified on policy_catalog (Execution 2568; 2026-10-15)

- Used a generic synthetic task targeting `policy_catalog|required`, whose only configured filter alias is `Name`. Relation rule `POLICY_CATALOG_NAME="Policy Z1"` mapped to `filters.Name="Policy Z1"`.
- PASS 8/8: exactly one policy task; only `Name` emitted; no service-specific category/car/related_product keys; `optional_domains=[]`; only TEMP Trigger/Input, Merge3 and Enforcer ran; Enforcer terminal.
- Cleanup PASS: version `60ca6f72-2906-40b1-b54c-9a7946fc1fd7`, updated `2026-10-15T06:04:22.671Z`; inactive/unpublished, zero triggers, 72 nodes / 90 total edges, both TEMP nodes disabled, original input and routes restored, exact node/connection parity with T-255 baseline. T-252/T-254 Enforcer fixes remain.
- Evidence: `backups/bale_crm_2_t256_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t256_preexecution_policy_catalog_alias_2026-10-15.json`; `backups/bale_crm_2_t256_execution2568_precleanup_2026-10-15.json`; `backups/bale_crm_2_t256_execution2568_postcleanup_2026-10-15.json`.

## Prior checkpoint — T-255 PASS: case-insensitive supported filter survives unknown-filter deletion (Execution 2567; 2026-10-15)

- Input carried both `RelAtEd_PrOdUcT="قطعه مرتبط D2"` and `UNRECOGNIZED_FILTER="SHOULD_NOT_APPEAR"`. PASS 9/9: mixed-case supported alias canonicalized to `related_product`, unknown filter removed, category/car relation values retained, and Enforcer stayed terminal.
- Cleanup PASS: workflow inactive/unpublished, 72 nodes / 90 edges, TEMP disabled, exact baseline graph/node parity; T-252 and T-254 fixes retained.
- Evidence: `backups/bale_crm_2_t255_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t255_preexecution_case_insensitive_plus_unknown_2026-10-15.json`; `backups/bale_crm_2_t255_execution2567_precleanup_2026-10-15.json`; `backups/bale_crm_2_t255_execution2567_postcleanup_2026-10-15.json`.

## Prior checkpoint — T-254 PASS: unsupported incoming task filter removed (Execution 2566; 2026-10-15)

- T-253's exact fixture was replayed after a minimal Enforcer change. PASS 9/9: unsupported `UNRECOGNIZED_FILTER` was removed; `related_product`, `category`, and `car` retained expected values; no downstream node ran.
- Exact input `UNRECOGNIZED_FILTER="SHOULD_NOT_APPEAR"` was present before Enforcer. Cleanup PASS with both TEMP nodes disabled, exact connection parity and only intended Enforcer code changes versus the prior clean baseline.
- Evidence: `backups/bale_crm_2_t254_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t254_preexecution_filter_allowlist_fix_2026-10-15.json`; `backups/bale_crm_2_t254_execution2566_precleanup_2026-10-15.json`; `backups/bale_crm_2_t254_execution2566_postcleanup_2026-10-15.json`.

## Prior checkpoint — T-253 PARTIAL FAIL: unsupported incoming task filter leaked (Execution 2565; 2026-10-15)

- PASS 7/9. One required service task and all supported fields survived; but `UNRECOGNIZED_FILTER="SHOULD_NOT_APPEAR"` remained in the outgoing filters. This is the failure T-254 fixed.
- Only TEMP Trigger/Input, Merge3 and Enforcer ran; no retrieval/integration/CRM/Sheets/messaging ran. Cleanup PASS restored the exact T-252 graph/code baseline.
- Evidence: `backups/bale_crm_2_t253_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t253_preexecution_unsupported_task_filter_2026-10-15.json`; `backups/bale_crm_2_t253_execution2565_precleanup_2026-10-15.json`; `backups/bale_crm_2_t253_execution2565_postcleanup_2026-10-15.json`.

## Latest checkpoint — T-252 PASS: unsupported target-prefixed fields no longer influence score (Execution 2564; 2026-10-15)

## T-252 — PASS (Execution 2564; 2026-10-15)

- Applied one-line Enforcer correction: target-prefixed relation fields now contribute to candidate scoring only when `mapRuleFieldToAlias(targetDomain, field, allowed)` resolves the field to a configured alias.
- Reused the exact T-251 fixture to verify the change. PASS 9/9: one `service_catalog|required` task; `related_product="قطعه مرتبط D2"`, `category="T251_ALLOWED_CATEGORY_TOKEN"` and `car="T251_SHARED_CAR"` all survived; unknown/unsupported filters were absent.
- Only TEMP Trigger, TEMP Input, Merge3 and Enforcer ran; Enforcer terminal. No retrieval, integration or external side effect.
- Evidence: `backups/bale_crm_2_t252_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t252_preexecution_unknown_target_score_fix_2026-10-15.json`; `backups/bale_crm_2_t252_execution2564_precleanup_2026-10-15.json`; `backups/bale_crm_2_t252_execution2564_postcleanup_2026-10-15.json`.
- Cleanup PASS at version `31a30411-4be3-4013-84bd-9364c4c9f818`, updated `2026-10-15T05:03:22.882Z`: inactive/unpublished, zero triggers, 72 nodes / 90 total edges, TEMP disabled, original TEMP input restored, exact connection parity and `If.main` order. The only node difference vs T-250 clean baseline is the intended one-line Enforcer scoring guard.

## Prior checkpoint — T-251 PARTIAL FAIL: unsupported target-prefixed value affected rule score (Execution 2563; 2026-10-15)

## T-251 — PARTIAL FAIL (Execution 2563; 2026-10-15)

- Hypothesis: an unsupported target-prefixed relation key must not score a relation candidate just because its value appears in the current request.
- PASS 8/9. Exactly one `service_catalog|required` task remained; explicit `related_product="قطعه مرتبط D2"` and shared `car="T251_SHARED_CAR"` were preserved; unsupported key stayed out of filters; no unsupported filters or downstream nodes appeared.
- FAILED assertion: expected `category="T251_ALLOWED_CATEGORY_TOKEN"`, but category was omitted. Both rules tied because `ruleScore` awarded +2 for the unknown `SERVICE_CATALOG_UNRECOGNIZED_FIELD="T251_UNKNOWN_TOKEN"` when its value appeared in `User_Message`.
- Only TEMP Trigger, TEMP Input, Merge3 and Enforcer ran; Enforcer terminal. No retrieval/integration/CRM/Sheets/messaging ran.
- Evidence: `backups/bale_crm_2_t251_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t251_preexecution_unknown_target_score_2026-10-15.json`; `backups/bale_crm_2_t251_execution2563_precleanup_2026-10-15.json`; `backups/bale_crm_2_t251_execution2563_postcleanup_2026-10-15.json`.
- Cleanup PASS at the clean T-250 graph: 72 nodes / 90 total edges; TEMP disabled; inactive/unpublished; exact node/connection parity; original Enforcer code still present before the T-252 patch.

## Latest checkpoint — T-250 PASS: unsupported target-prefixed relation field ignored; cleanup verified (Execution 2562; 2026-10-15)

- T-250 used the exact saved synthetic T-249 fixture with exactly one fixture delta: added `SERVICE_CATALOG_UNRECOGNIZED_FIELD="SHOULD_NOT_APPEAR"` to `asset_catalog_to_service_catalog`. Existing `related_product="قطعه مرتبط D2"`, `SERVICE_CATALOG_CATEGORY="سرویس عمومی"`, and `SERVICE_CATALOG_CAR="مدل X7"` remained unchanged.
- Execution 2562 succeeded (2026-10-15T04:44:39.436Z–04:44:39.731Z UTC). Enforcer output contained exactly one `service_catalog|required` task and filters exactly `related_product="قطعه مرتبط D2"`, `category="سرویس عمومی"`, `car="مدل X7"`. Unknown target-prefixed field was absent. PASS 9/9 checks.
- Only TEMP Caller Test Trigger, TEMP Caller Test Input, Merge3 and Enforce Configured Relation Filters ran; Enforcer was terminal. No retrieval, integration, CRM, Sheets, Qdrant, or external messaging ran. No Enforcer code change was needed.
- Evidence: `backups/bale_crm_2_t250_pretest_live_snapshot_2026-10-15.json`, `backups/bale_crm_2_t250_execution2562_precleanup_2026-10-15.json`, `backups/bale_crm_2_t250_execution2562_postcleanup_2026-10-15.json`.
- Cleanup PASS: live version `3aed1ccf-1821-4c89-b9ee-3d469b1c24dc`, updatedAt `2026-10-15T04:45:05.510Z`; 72 nodes, inactive/unpublished, triggerCount=0, both TEMP nodes disabled, original TEMP code and routes restored. Deep canonical comparison against the T-249 clean snapshot confirmed exact node and connection parity. Switch outputs 3 and 5 remain fail-closed; Response Guard outbound is disconnected.

## Next action — T-251

Read the latest `NEXT_ACTION.md` planning context and identify the next smallest generic regression test. Do not modify Enforcer code based on T-250; preserve the clean workflow and test one hypothesis/change at a time.

---

# CURRENT STATE — n8n CRM

## Latest checkpoint — T-249 PASS: case-insensitive target-prefixed relation keys map to canonical service filters; cleanup verified (Execution 2561; 2026-10-14)

- Recovered from the earlier n8n MCP read interruption. A related exploratory Execution 2560 ran the same alias behavior with stale T244 fixture metadata; it is recorded separately and is not treated as official T249. The official test then ran the exact saved `synthetic-t249` fixture.
- Execution 2561 succeeded (2026-10-15T03:52:52.024Z–03:52:53.046Z UTC). Enforcer mapped `SERVICE_CATALOG_CATEGORY="سرویس عمومی"` → canonical `category="سرویس عمومی"`, and `SERVICE_CATALOG_CAR="مدل X7"` → canonical `car="مدل X7"`; it preserved explicit `related_product="قطعه مرتبط D2"`.
- **PASS — all 10 blueprint assertions.** Exactly one `service_catalog|required` task, no raw uppercase keys, no unsupported filters, no downstream nodes executed; last node was Enforce Configured Relation Filters.
- Official pre-execution snapshot: `backups/bale_crm_2_t249_preexecution_case_insensitive_target_prefix_2026-10-14.json`; pre-cleanup output/input evidence: `backups/bale_crm_2_t249_execution2561_precleanup_2026-10-14.json`; post-cleanup full snapshot: `backups/bale_crm_2_t249_execution2561_postcleanup_2026-10-14.json`. The separate exploratory run files are `backups/bale_crm_2_t249_related_probe_execution2560_precleanup_2026-10-14.json` and `backups/bale_crm_2_t249_related_probe_execution2560_postcleanup_2026-10-14.json`.
- **Cleanup PASS:** final live version `8a74984b-7325-45ec-9ab0-0aec92476c37`, updatedAt `2026-10-15T03:54:09.337Z`; 72 nodes / 90 connections; all node objects and connections exactly match the clean T249 baseline; workflow inactive/unpublished, zero triggers, TEMP nodes disabled, original TEMP code and routes restored, `If.main` order restored, Switch outputs 3 and 5 fail-closed, Response Guard outbound disconnected.

## Prior checkpoint — T-248 PASS: NFKC full-width alias values collapse; cleanup verified (Execution 2559; 2026-10-14)

- `Related_Product="قطعه یدکی Ｄ２"` normalized to canonical `related_product="قطعه یدکی D2"`. PASS 13/13.
- Cleanup PASS at `f9241767-8092-47a8-a445-49dc039d3dec`, inactive/unpublished, 72 nodes / 90 edges, exact T-247 node/connection parity, TEMP disabled and original code/routes restored.
- Evidence: `backups/bale_crm_2_t248_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t248_preexecution_nfkc_fullwidth_alias_2026-10-14.json`; `backups/bale_crm_2_t248_execution2559_precleanup_2026-10-14.json`; `backups/bale_crm_2_t248_execution2559_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-247 PASS: zero-width and repeated whitespace normalize equivalently (Execution 2558; 2026-10-14)

- `Related_Product="قطعه​ یدکی   D2"` normalized equal to canonical `related_product="قطعه یدکی D2"`. PASS 13/13; no duplicate or unsupported keys.
- Cleanup PASS at `d2199fab-c524-4a3a-a125-72feb3c27ec3`, inactive/unpublished, 72 nodes / 90 edges, exact parity with T-246 baseline.
- Evidence: `backups/bale_crm_2_t247_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t247_preexecution_zero_width_whitespace_2026-10-14.json`; `backups/bale_crm_2_t247_execution2558_precleanup_2026-10-14.json`; `backups/bale_crm_2_t247_execution2558_postcleanup_2026-10-14.json`.



## Prior checkpoint — T-246 PASS: Unicode-equivalent alias values collapse (Execution 2557; 2026-10-14)

- Alias `Related_Product="قطعه يدکی D2"` used Arabic Yeh U+064A; canonical `related_product="قطعه یدکی D2"` used Persian Yeh U+06CC. PASS 13/13; one canonical key remained with the canonical value.
- Cleanup PASS at `1527061f-fd49-4ae4-bec7-b54ce67bd8a0`, inactive/unpublished, 72 nodes / 90 edges, exact parity with T-245 baseline.
- Evidence: `backups/bale_crm_2_t246_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t246_preexecution_unicode_alias_equivalence_2026-10-14.json`; `backups/bale_crm_2_t246_execution2557_precleanup_2026-10-14.json`; `backups/bale_crm_2_t246_execution2557_postcleanup_2026-10-14.json`.



## Prior checkpoint — T-245 PASS: conflicting aliases fail closed (Execution 2556; 2026-10-14)

- Duplicate aliases with conflicting normalized values caused Enforcer to raise `Conflicting values for domain 'service_catalog' filter alias 'related_product' after case-insensitive normalization.` PASS 6/6.
- Only TEMP Trigger/Input, Merge3 and Enforcer ran; no Planner, Task Generator or downstream integration.
- Cleanup PASS at `2f1d5039-100a-4398-8e21-24762c05e851`, inactive/unpublished, 72 nodes / 90 edges, exact T-244 parity, TEMP disabled.
- Evidence: `backups/bale_crm_2_t245_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t245_preexecution_conflicting_aliases_2026-10-14.json`; `backups/bale_crm_2_t245_execution2556_precleanup_2026-10-14.json`; `backups/bale_crm_2_t245_execution2556_postcleanup_2026-10-14.json`.



## Prior checkpoint — T-244 PASS: case-insensitive alias canonicalization; cleanup verified (Execution 2555; 2026-10-14)

- Enforcer collapsed `Related_Product` and `related_product` when values normalized identically, and canonicalized mixed-case Category/Car keys; exactly canonical filter keys and all explicit values were preserved. PASS 14/14.
- Only TEMP Trigger/Input, Merge3 and Enforcer ran; no retrieval/integration.
- Cleanup PASS at `f8f83667-013a-4493-a223-65afb1e741c9`, inactive/unpublished, 72 nodes / 90 edges, exact node/connection parity with T-243 baseline.
- Evidence: `backups/bale_crm_2_t244_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t244_preexecution_case_insensitive_alias_2026-10-14.json`; `backups/bale_crm_2_t244_execution2555_precleanup_2026-10-14.json`; `backups/bale_crm_2_t244_execution2555_postcleanup_2026-10-14.json`.



## Prior checkpoint — T-243 PASS: unsupported relation target fields excluded (Execution 2554; 2026-10-14)

- The unique highest-scoring relation candidate had allowed category/car constraints plus unsupported `service_catalog_unmapped`; two lower candidates contained only related_* signals. Enforcer preserved explicit D2, added the two allowed constraints, and excluded both the unsupported key and invented alias.
- PASS — 23/23 assertions. Cleanup PASS at `014897f4-dc78-4bb4-83f8-83eada5b58b6`, inactive/unpublished, 72 nodes / 90 edges, exact parity with T-242 baseline.
- Evidence: `backups/bale_crm_2_t243_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t243_preexecution_relation_alias_allowlist_2026-10-14.json`; `backups/bale_crm_2_t243_execution2554_precleanup_2026-10-14.json`; `backups/bale_crm_2_t243_execution2554_postcleanup_2026-10-14.json`.



## Prior checkpoint — T-242 PASS: highest-score relation candidate wins in full path; cleanup verified (Execution 2553; 2026-10-14)

- T-242 used three synthetic relation candidates targeting `service_catalog`: one had a unique source-name match `عنصر مصنوعی منتخب A1` in the request plus a related_* signal; two lower candidates had only related_* signals. Planner returned one assigned `service_request`.
- **PASS — 22/22 assertions.** Task Generator preserved explicit `related_product="قطعه مرتبط D2"`. Enforcer selected the uniquely highest-scoring rule and added only `category="سرویس برنده W1"` and `car="خودروی برنده C1"`; no lower candidate's category/car/product defaults appeared.
- Execution 2553 succeeded (2026-10-14T22:24:14.695Z–22:24:19.576Z). Only TEMP Trigger/Input, Planner/model, Merge3, Task Generator/model and Enforcer ran; no retrieval/integration.
- Pretest: `backups/bale_crm_2_t242_pretest_live_snapshot_2026-10-14.json`; pre-execution: `backups/bale_crm_2_t242_preexecution_highest_score_relation_candidate_2026-10-14.json`; pre-cleanup evidence: `backups/bale_crm_2_t242_execution2553_precleanup_2026-10-14.json`.
- **Cleanup PASS:** final version `191121d1-8e01-4e81-8a0b-fb1d74f53d4d`, updatedAt `2026-10-14T22:25:50.766Z`; inactive/unpublished, zero triggers, 72 nodes / 90 edges, exact node/connection parity with T-241 post-cleanup baseline, original If.main order/routes restored, TEMP disabled/code restored and fail-closed/Response Guard paths preserved. Post-cleanup snapshot: `backups/bale_crm_2_t242_execution2553_postcleanup_2026-10-14.json`.



## Prior checkpoint — T-241 PASS: explicit service filters survive conflicting relation defaults; cleanup verified (Execution 2552; 2026-10-14)

- Synthetic current message explicitly specified `related_product="قطعه مرتبط D2"`, `category="سرویس صریح U4"`, and `car="مدل صریح V8"`. Two configured service-targeting relation rules proposed conflicting category, car and related_product defaults.
- **PASS — 22/22 assertions.** Planner selected service|required and one assigned service_request. Task Generator emitted exactly the three explicit allowed filters; Enforcer preserved all three values without replacing them with defaults.
- Execution 2552 succeeded (2026-10-14T22:14:30.399Z–22:14:35.455Z). Only TEMP Trigger/Input, Planner/model, Merge3, Task Generator/model and Enforcer ran; no retrieval/integration executed.
- Pretest: `backups/bale_crm_2_t241_pretest_live_snapshot_2026-10-14.json`; pre-execution: `backups/bale_crm_2_t241_preexecution_explicit_filter_precedence_2026-10-14.json`; pre-cleanup evidence: `backups/bale_crm_2_t241_execution2552_precleanup_2026-10-14.json`.
- **Cleanup PASS:** final version `63584417-0ab7-470e-a6ee-83fceab36303`, updatedAt `2026-10-14T22:16:44.138Z`; inactive/unpublished, zero triggers, 72 nodes / 90 edges, exact node/connection parity with T-240 post-cleanup baseline, original If.main order and all main routes restored, TEMP disabled/code restored, fail-closed switches and Response Guard state preserved. Post-cleanup snapshot: `backups/bale_crm_2_t241_execution2552_postcleanup_2026-10-14.json`.



## Prior checkpoint — T-240 PASS: full-path no-relation-signal case fails closed; cleanup verified (Execution 2551; 2026-10-14)

- Generic user request: `یک خدمت عمومی را پیدا کن؛ هیچ محصول مرتبط، دارایی یا مشخصهٔ رابطه‌ای تعیین نشده است.` One relation rule remained in Business Config with category `سرویس عمومی`, car `مدل X7`, related product `کالای نمونه C1`.
- **PASS — 19/19 assertions.** Planner selected service|required with one assigned service_request. Task Generator produced one generic service task with `filters={}`; Enforcer preserved the empty filter object and injected no defaults.
- Execution 2551 succeeded (2026-10-14T22:07:26.208Z–22:07:30.344Z). Only TEMP Trigger/Input, both model nodes, Planner, Merge3, Task Generator and Enforcer ran; no retrieval/integration.
- Evidence: `backups/bale_crm_2_t240_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t240_preexecution_full_path_no_relation_signal_2026-10-14.json`; `backups/bale_crm_2_t240_execution2551_precleanup_2026-10-14.json`.
- **Cleanup PASS:** final version `7b18855c-30ac-49a5-bb6e-1ec93b544d39`, updatedAt `2026-10-14T22:09:03.026Z`; inactive/unpublished, zero triggers, 72 nodes / 90 edges, exact node/connection parity with T-239 post-cleanup baseline, If.main order restored, TEMP disabled/code/routes restored, guards unchanged. Post-cleanup snapshot: `backups/bale_crm_2_t240_execution2551_postcleanup_2026-10-14.json`.


## Prior checkpoint — T-239 PASS: full-path inverse relation intersection preserves shared category only; cleanup verified (Execution 2550; 2026-10-14)

- Two tied synthetic rules targeted `service_catalog`, both had non-empty related_* signals and shared `category="سرویس عمومی مشترک"`, but their car constraints conflicted (`مدل X7` vs `مدل Y9`). Request: only service related to explicit `قطعه مرتبط D2`.
- **PASS — 23/23 assertions.** Planner returned service|required and one assigned service_request. Task Generator preserved D2 and did not select a category or car. Enforcer added shared category and did not select either conflicting car.
- Execution 2550 succeeded (2026-10-14T22:00:53.638Z–22:00:58.919Z). Only TEMP Trigger/Input, both model nodes, Planner, Merge3, Task Generator and Enforcer ran. Enforcer output terminal; no retrieval/integration.
- Pretest: `backups/bale_crm_2_t239_pretest_live_snapshot_2026-10-14.json`; pre-execution: `backups/bale_crm_2_t239_preexecution_inverse_partial_relation_intersection_2026-10-14.json`; pre-cleanup evidence: `backups/bale_crm_2_t239_execution2550_precleanup_2026-10-14.json`.
- **Cleanup PASS:** final version `026b7e68-1ac5-4bed-b4bd-18a0f6e3f568`, updatedAt `2026-10-14T22:02:34.458Z`; inactive/unpublished, zero triggers, 72 nodes / 90 edges, all node objects and connections exactly equal to T-238 post-cleanup baseline, exact If.main order, TEMP disabled/code/routes restored, guards intact. Snapshot: `backups/bale_crm_2_t239_execution2550_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-238 PASS: full Planner → Task Generator → Enforcer tie-intersection regression; cleanup verified (Execution 2549; 2026-10-14)

- Reused T-237's two synthetic relation rules targeting `service_catalog`: both had non-empty related_* relevance signals and shared `car="مدل X7"`; only the asset-origin rule supplied `category="سرویس عمومی A"`. User request was explicitly only for service related to `قطعه مرتبط D2`.
- **PASS — 20/20 assertions.** Planner emitted `service_catalog|required` and one assigned `service_request`; Task Generator emitted exactly one service task, preserved explicit `related_product="قطعه مرتبط D2"`, and did not invent category. Enforcer added shared `car="مدل X7"` and omitted one-sided category.
- Execution 2549 succeeded (2026-10-14T21:53:47.083Z–21:53:52.059Z). Executed only TEMP Trigger/Input, Groq Chat Model1, Planner Agent, Merge3, Groq Chat Model2, Task Generator Agent and Enforcer. Enforcer output was terminal; no retrieval/integration ran.
- Pretest snapshot: `backups/bale_crm_2_t238_pretest_live_snapshot_2026-10-14.json`; pre-execution snapshot: `backups/bale_crm_2_t238_preexecution_full_path_partial_relation_intersection_2026-10-14.json`; pre-cleanup evidence: `backups/bale_crm_2_t238_execution2549_precleanup_2026-10-14.json`.
- **Cleanup PASS:** final live version `02435a71-68ac-4b42-9856-a41a6a2ac4b5`, updatedAt `2026-10-14T21:55:55.580Z`, inactive/unpublished, zero triggers, 72 nodes / 90 edges, full node/connection parity with T-237 post-cleanup baseline including exact If.main order, TEMP disabled/original code/routes restored, Enforcer→Merge4 restored, fail-closed Switch outputs intact and Response Guard output disconnected. Post-cleanup snapshot: `backups/bale_crm_2_t238_execution2549_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-237 PASS: only constraints present in every tied best candidate are emitted; cleanup verified (Execution 2548; 2026-10-14)

- Two synthetic rules tied for a required service task with explicit `related_product="قطعه مرتبط D2"`. Both rules targeted `service_catalog`, had the same car `مدل X7` and non-empty relation signal, but only one supplied a category.
- **PASS — 17/17 assertions.** Enforcer preserved explicit D2, added shared car `مدل X7`, omitted the one-sided category and returned the original one-task/empty-optional-domains contract. Only TEMP Trigger/Input, Merge3 and Enforcer ran.
- Cleanup PASS at version `2c160f01-7b3d-4e57-9b0e-64099705ba64`, updatedAt `2026-10-14T21:43:49.594Z`; inactive/unpublished, 72 nodes / 90 edges, exact node/connection parity with T-236 baseline, TEMP disabled, original code/routes restored, fail-closed Switch outputs and Response Guard preserved.
- Evidence: `backups/bale_crm_2_t237_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t237_preexecution_partial_relation_intersection_2026-10-14.json`; `backups/bale_crm_2_t237_execution2548_precleanup_2026-10-14.json`; `backups/bale_crm_2_t237_execution2548_postcleanup_2026-10-14.json`.



## Prior checkpoint — T-236 PASS: no relation signal means no relation defaults are injected; cleanup verified (Execution 2547; 2026-10-14)

- Generic synthetic service request; one required `service_catalog` task with empty filters; no configured relation values in the current message or mission. Despite a configured rule, Enforcer left the task and `filters={}` unchanged.
- PASS 16/16 assertions. Only TEMP Trigger/Input, Merge3 and Enforcer ran; no model or retrieval/integration node ran.
- Cleanup PASS at `394faf87-55dd-4a33-b5db-17d47dc3dc94`, inactive/unpublished, 72 nodes / 90 edges, exact node/connection parity with T-235 baseline, TEMP disabled and original code/routes restored.
- Evidence: `backups/bale_crm_2_t236_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t236_preexecution_no_relation_signal_2026-10-14.json`; `backups/bale_crm_2_t236_execution2547_precleanup_2026-10-14.json`; `backups/bale_crm_2_t236_execution2547_postcleanup_2026-10-14.json`.



## Prior checkpoint — T-235 PASS: highest-score relation candidate wins over lower ties; cleanup verified (Execution 2546; 2026-10-14)

- Three synthetic rules targeted `service_catalog`. The winning source-name match scored +5 plus the related_* relevance signal +3; two lower candidates scored 3 each. Enforcer applied only the winner's category `سرویس ویژه A` and car `مدل منتخب M1`, preserving explicit D2. PASS 17/17.
- Cleanup PASS at `67aa3151-6047-4a7b-85cf-5055b57030a4`: inactive/unpublished, 72 nodes / 90 edges, exact baseline parity, TEMP disabled and routes/code restored.
- Evidence: `backups/bale_crm_2_t235_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t235_preexecution_candidate_score_precedence_2026-10-14.json`; `backups/bale_crm_2_t235_execution2546_precleanup_2026-10-14.json`; `backups/bale_crm_2_t235_execution2546_postcleanup_2026-10-14.json`.



## Prior checkpoint — T-234 PASS: inverse tie adds shared car and omits conflicting category; cleanup verified (Execution 2545; 2026-10-14)

- Two synthetic service relation rules tied while category differed (`سرویس عمومی A` vs `سرویس عمومی B`) and car matched (`مدل X7`). Enforcer preserved `related_product="قطعه مرتبط D2"`, added only the shared car and omitted category.
- PASS 16/16 assertions. Only TEMP Trigger/Input, Merge3 and Enforcer executed. Cleanup PASS at `27495e9b-4450-4945-b828-959837f27110`, inactive/unpublished, 72 nodes / 90 edges, exact baseline parity, TEMP disabled and routes restored.
- Evidence: `backups/bale_crm_2_t234_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t234_preexecution_inverse_relation_tie_2026-10-14.json`; `backups/bale_crm_2_t234_execution2545_precleanup_2026-10-14.json`; `backups/bale_crm_2_t234_execution2545_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-233 PASS: tied relation rules emit only shared constraints; cleanup verified (Execution 2544; 2026-10-14)

- Two synthetic rules tied on the explicit related_product relevance signal. Both shared category `سرویس عمومی`, but car conflicted (`مدل X7` vs `مدل Y9`). Enforcer added the common category, preserved explicit D2 and left car absent.
- PASS 16/16 assertions. Cleanup PASS at `ec025ffe-fd43-4c9e-8db7-464e2bda5d1a`, inactive/unpublished, 72 nodes / 90 edges, exact graph/config parity and TEMP disabled.

## Prior checkpoint — T-232 PASS: Enforcer fix holds on full Planner→Task Generator path; cleanup verified (Execution 2543; 2026-10-14)

- Reused the synthetic service-only T-229 case with explicit `related_product="قطعه مرتبط D2"`, rule default `کالای نمونه C1`, category `سرویس عمومی`, car `مدل X7`. Planner selected service_catalog|required; Task Generator omitted category/car; patched Enforcer added both and preserved the explicit relation.
- PASS 15/15 assertions. Only TEMP Trigger/Input, both model/agent pairs, Merge3 and Enforcer ran; no retrieval/integration node ran.
- Cleanup PASS at `260f1654-e0d5-409b-af9c-0e773f595a96`, inactive/unpublished, 72 nodes / 90 edges, exact node/connection parity, TEMP disabled and original routes restored.
- Evidence: `backups/bale_crm_2_t232_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t232_preexecution_full_path_enforcer_fix_2026-10-14.json`; `backups/bale_crm_2_t232_execution2543_precleanup_2026-10-14.json`; `backups/bale_crm_2_t232_execution2543_postcleanup_2026-10-14.json`.



## Prior checkpoint — T-231 PASS: Enforcer now restores relation-derived category/car when related_product explicitly overrides its default (Execution 2542; 2026-10-14)

- T-230 isolated the existing `Enforce Configured Relation Filters` with an incomplete synthetic service task containing only `related_product="قطعه مرتبط D2"`. The relation rule supplied category `سرویس عمومی`, car `مدل X7`, and conflicting product default `کالای نمونه C1`. Enforcer selected no candidate and left category/car missing; **9/9 diagnostic assertions correctly confirmed the defect**.
- Root cause in current code: candidate scoring required relation-rule values to already occur in normalized message/mission/filters. With explicit related_product D2 overriding default C1 and source name C1 absent, this provided no match. Additionally, category score required `service_catalog_category` to start with the **source** domain `asset_catalog_`, although it is target-prefixed `service_catalog_`; car had no score branch.
- T-231 changed only `Enforce Configured Relation Filters.parameters.jsCode`: a mapped non-empty `related_*` target filter now signals a relevant relation even when its explicit value differs from the configured default; target-prefixed constraints now use the target domain for scoring. Planner, Task Generator, model, mappings, source config and graph were not changed.
- **PASS — 10/10 assertions** on the exact same incomplete T-230 task. Enforcer added `category="سرویس عمومی"` and `car="مدل X7"`, preserved explicit `related_product="قطعه مرتبط D2"`, emitted valid JSON with one required service task and empty optional_domains. Only TEMP Trigger/Input, Merge3 and Enforcer ran; no model, retrieval or integration node ran.
- Cleanup PASS at live version `41e1c07f-a216-4329-ac61-36f2f5b8400e`: inactive/unpublished, 72 nodes / 90 connections; every other node/config and all connections exactly match the clean T-230 baseline. TEMP nodes disabled, original code/routes restored, fail-closed Switch outputs intact, Response Guard remains disconnected as baseline. The approved Enforcer code change is retained.
- Evidence: `backups/bale_crm_2_t230_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t230_preexecution_enforcer_missing_filters_2026-10-14.json`; `backups/bale_crm_2_t230_execution2541_precleanup_2026-10-14.json`; `backups/bale_crm_2_t230_execution2541_postcleanup_2026-10-14.json`; `backups/bale_crm_2_t231_pretest_enforcer_candidate_selection_2026-10-14.json`; `backups/bale_crm_2_t231_postpatch_preexecution_snapshot_2026-10-14.json`; `backups/bale_crm_2_t231_preexecution_enforcer_fix_verification_2026-10-14.json`; `backups/bale_crm_2_t231_execution2542_precleanup_2026-10-14.json`; `backups/bale_crm_2_t231_execution2542_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-230 FAIL: Enforcer candidate selection skipped mapped relation constraints; cleanup verified (Execution 2541; 2026-10-14)

- Passed an incomplete synthetic Task Generator output directly through Merge3 to the existing Enforcer, with both model agents and downstream integrations bypassed.
- Enforcer returned the input unchanged: explicit `related_product="قطعه مرتبط D2"` was preserved, but configured category `سرویس عمومی` and car `مدل X7` remained absent despite allowed aliases in `service_catalog`.
- **9/9 assertions confirmed the reproduced defect.** Rule-score analysis showed that explicit related_product D2 conflicted with rule default C1, the source-name default C1 was absent, and the category-prefix check incorrectly used sourceDomain. Evidence: `backups/bale_crm_2_t230_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t230_preexecution_enforcer_missing_filters_2026-10-14.json`; `backups/bale_crm_2_t230_execution2541_precleanup_2026-10-14.json`; `backups/bale_crm_2_t230_execution2541_postcleanup_2026-10-14.json`.
- Cleanup PASS at `ffd61871-b164-4c67-9865-a8bbe6298343`, inactive/unpublished, 72 nodes / 90 edges, exact node/connection parity, TEMP disabled and original routes restored.

## Prior checkpoint — T-229 inconclusive full path: Enforcer not exercised against missing filters; cleanup verified (Execution 2540; 2026-10-14)

- Full synthetic path TEMP → Planner → Merge3 → Task Generator → Enforcer ran, with Enforcer output terminal. Task Generator itself already included category `سرویس عمومی`, car `مدل X7` and explicit related_product D2; Enforcer preserved them.
- Because category/car were already present at Enforcer input, this run did not establish whether Enforcer can restore missing fields. Code inspection still identified the candidate-score defect later reproduced in T-230.
- Cleanup PASS at version `f3fa62f6-edca-4484-bcf3-182debca97b6`, inactive/unpublished, 72 nodes / 90 edges, exact baseline node/connection parity and TEMP disabled.
- Evidence: `backups/bale_crm_2_t229_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t229_current_live_pretest_before_route_staging_2026-10-14.json`; `backups/bale_crm_2_t229_preexecution_enforcer_full_path_2026-10-14.json`; `backups/bale_crm_2_t229_execution2540_precleanup_2026-10-14.json`; `backups/bale_crm_2_t229_execution2540_postcleanup_2026-10-14.json`.



## Prior checkpoint — T-227 partial pass: request kind fixed; relation-derived filters omitted; cleanup verified (Execution 2538; 2026-10-14)

- One Planner systemMessage-only change (4128 → 5090 chars) correctly changed `request_kind` to `service_request`; the Planner selected only `service_catalog|required` and no asset/policy task was produced.
- **17/19 assertions passed.** Task Generator preserved explicit related_product but omitted category `سرویس عمومی` and car `مدل X7`, despite both values being present in actual model input.
- Cleanup PASS at `eed063ef-9cff-44de-ad37-f5fef2dbe02a`, inactive/unpublished, 72 nodes / 90 edges, exact parity except approved Planner prompt delta, TEMP disabled and routes restored.
- Evidence: `backups/bale_crm_2_t227_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t227_preexecution_planner_request_kind_2026-10-14.json`; `backups/bale_crm_2_t227_execution2538_precleanup_2026-10-14.json`; `backups/bale_crm_2_t227_execution2538_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-226 partial pass: service-only domain correct; request_kind misclassified; cleanup verified (Execution 2537; 2026-10-14)

- A service-only request produced `required_domains=["service_catalog"]`, `optional_domains=[]`, one required service task and correct explicit related_product plus category/car defaults. No asset/policy task was created.
- **18/19 assertions passed:** Planner incorrectly returned `request_kind="record_request"` instead of `service_request`; this motivated the single Planner prompt change in T-227.
- Cleanup PASS at `ee973158-2472-4da8-9fbd-38c8c0f7f6f7`, inactive/unpublished, 72 nodes / 90 edges, exact configuration and graph parity, TEMP disabled and original routes restored.
- Evidence: `backups/bale_crm_2_t226_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t226_preexecution_service_only_relation_constraint_2026-10-14.json`; `backups/bale_crm_2_t226_execution2537_precleanup_2026-10-14.json`; `backups/bale_crm_2_t226_execution2537_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-225 PASS: unsupported request fails closed; cleanup verified (Execution 2536; 2026-10-14)

- Planner assigned the supported asset/policy requests and returned `owner_domain=null`, `assignment_status="unresolved"` for the unsupported `رویداد رهگیری محموله R9`; Task Generator emitted no task for that record. **16/16 assertions passed.**
- Cleanup PASS at `0cabe13f-cc3b-4bb6-8cd1-fc9c45922da1`, inactive/unpublished, 72 nodes / 90 edges, exact graph parity and TEMP routes restored.
- Evidence: `backups/bale_crm_2_t225_execution2536_precleanup_2026-10-14.json`; `backups/bale_crm_2_t225_execution2536_cleanup_recovery_precleanup_2026-10-14.json`; `backups/bale_crm_2_t225_execution2536_postcleanup_2026-10-14.json`.



## Prior checkpoint — T-224 PASS: generic Planner ownership/role regression; cleanup verified (Execution 2535; 2026-10-14)

- Generic synthetic request used primary asset `کالای نمونه C1`, separately requested service related to `قطعه مرتبط D2`, and policy `بازگشت نمونه R1`.
- Planner returned three correct owner assignments and roles; Task Generator passed 18/18 assertions, including explicit related_product precedence, category/car relation defaults, exact asset/policy filters, optional_domains and no cross-domain leakage.
- Cleanup PASS at version `b129aaf1-4acc-454a-9b34-2c06e8838a33`, inactive/unpublished, 72 nodes / 90 edges, exact configuration/graph parity, TEMP disabled and original code/routes restored.
- Evidence: `backups/bale_crm_2_t224_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t224_preexecution_generic_regression_2026-10-14.json`; `backups/bale_crm_2_t224_execution2535_precleanup_2026-10-14.json`; `backups/bale_crm_2_t224_execution2535_postcleanup_2026-10-14.json`.



## Prior checkpoint — T-223 PASS: Planner generates correct owner assignments and required/optional roles (Execution 2534; 2026-10-14)

- One Planner systemMessage change retained `request_assignments` and added strict main-vs-ancillary role semantics. Actual Planner returned asset|required and service/policy|optional with four correct owner assignments. Task Generator output passed 15/15 assertions.
- Cleanup PASS at `ba811aa0-8eda-4119-89bd-0bca369e733a`, inactive/unpublished, 72 nodes / 90 edges, exact parity with post-prompt baseline, TEMP disabled and original paths restored.
- Evidence: `backups/bale_crm_2_t223_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t223_postprompt_pretest_snapshot_2026-10-14.json`; `backups/bale_crm_2_t223_preexecution_role_classification_2026-10-14.json`; `backups/bale_crm_2_t223_execution2534_precleanup_2026-10-14.json`; `backups/bale_crm_2_t223_execution2534_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-222 partial pass: correct request assignments, role classification wrong; cleanup verified (Execution 2533; 2026-10-14)

- Planner's actual `request_assignments` and the final task missions/filters were correct. However, it marked every selected domain required and returned an empty optional_domains array; 13/17 assertions passed.
- Cleanup PASS at `a87a5111-9433-4bac-a7aa-4ffb7d4e90b5`, inactive/unpublished, 72 nodes / 90 edges, all node/config/connection state restored, TEMP disabled, Planner prompt reset.
- Evidence: `backups/bale_crm_2_t222_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t222_preexecution_planner_task_handoff_2026-10-14.json`; `backups/bale_crm_2_t222_execution2533_precleanup_2026-10-14.json`; `backups/bale_crm_2_t222_execution2533_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-221 PASS: structured request-owner handoff resolves cross-domain leakage; cleanup verified (Execution 2532; 2026-10-14)

- With Task Generator prompt/model unchanged, adding a synthetic `request_assignments` array produced a correct handoff and correct separation of asset (oil + A4), service and policy (warranty with exact Name filter). All 14 assertions passed.
- Cleanup PASS at `df21d1fb-d03e-47b0-87a8-91311c674b4e`, inactive/unpublished, 72 nodes / 90 edges, full parity against T-220 clean baseline, TEMP disabled and original routes restored.
- Evidence: `backups/bale_crm_2_t221_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t221_preexecution_structured_owner_handoff_2026-10-14.json`; `backups/bale_crm_2_t221_execution2532_precleanup_2026-10-14.json`; `backups/bale_crm_2_t221_execution2532_postcleanup_2026-10-14.json`.

- With the T-219 Task Generator systemMessage and model unchanged, T-221 added only a synthetic `request_assignments` array to the fixture's Planner output. Relation default `related_product="فیلتر هوا"` already matched the explicit request, holding T-220's variable constant.
- The actual Task Generator model input included explicit owner assignments: motor oil → `asset_catalog`, design office A4 → `asset_catalog`, warranty policy → `policy_catalog`, separate related service → `service_catalog`. The existing projection carried the extra key into `planner_output`.
- **PASS — 14/14 assertions.** The asset mission covered motor oil and design office A4; policy mission was warranty-only with `filters.Name="سیاست ضمانت"`; service filters were `related_product="فیلتر هوا"`, `category="تعویض و سرویس"`, `car="پژو 206"`; three tasks, roles, optional_domains, filter isolation and terminal output were correct.
- Execution 2532 succeeded (2026-10-14T18:41:11.344Z–18:41:15.899Z). Only TEMP Trigger, TEMP Input, Groq Chat Model2 and Task Generator Agent ran. No retrieval or integration node executed.
- **Cleanup PASS:** live version `df21d1fb-d03e-47b0-87a8-91311c674b4e`, updatedAt `2026-10-14T18:42:01.794Z`; inactive/unpublished, 72 nodes / 90 edges, all node objects and connections exactly match T-220 baseline, both TEMP nodes disabled and original code/routes restored. Task Generator prompt and model unchanged.
- Evidence: `backups/bale_crm_2_t221_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t221_preexecution_structured_owner_handoff_2026-10-14.json`; `backups/bale_crm_2_t221_execution2532_precleanup_2026-10-14.json`; `backups/bale_crm_2_t221_execution2532_postcleanup_2026-10-14.json`.

## Next checkpoint — T-225 unsupported-request fail-closed regression (not started)

T-224 generalized Planner request ownership and role classification across a new synthetic vocabulary. The next test verifies that a request with no selected/available owner remains unresolved and is never folded into an unrelated task. No T-225 fixture or execution has been started.

## Prior checkpoint — T-220 relation-conflict ablation did not fix leakage; cleanup verified (Execution 2531; 2026-10-14)

- T-220 changed only the synthetic relation-rule default `related_product` from `روغن موتور` to the explicitly requested `فیلتر هوا`; User_Message, task roles, T-219 systemMessage, model, mappings and graph logic remained unchanged.
- Execution 2531 received the non-conflicting relation value but still moved `دفتر طراحی A4` into the policy mission and omitted `Name="سیاست ضمانت"`. Classification: `PARTIAL_PASS_RELATION_CONFLICT_NOT_SUFFICIENT_TO_EXPLAIN_DOMAIN_LEAKAGE` (10/14 assertions).
- Cleanup PASS at version `b72fc865-ff16-4433-95eb-1e2a9e29b572`: 72 nodes / 90 edges, inactive/unpublished, exact node/connection parity with T-219 baseline, TEMP nodes disabled and original code/routes restored.
- Evidence: `backups/bale_crm_2_t220_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t220_preexecution_relation_conflict_ablation_2026-10-14.json`; `backups/bale_crm_2_t220_execution2531_precleanup_2026-10-14.json`; `backups/bale_crm_2_t220_execution2531_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-219 inventory rule did not resolve mission leakage; cleanup verified (Execution 2530; 2026-10-14)

- T-219 added one systemMessage-only request-inventory/owner-assignment rule (4846 → 6820 chars); actual Groq input included it, but output still moved design office A4 to the policy mission and omitted `Name="سیاست ضمانت"`. Service precedence and 3-task contract passed; 10/14 assertions passed.
- Cleanup PASS at version `65f9da6b-0edb-4f32-9577-0e24cd807ffb`, 72 nodes / 90 edges, inactive/unpublished, TEMP disabled, original code/routes restored, no model/config/graph changes.
- Evidence: `backups/bale_crm_2_t219_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t219_preexecution_request_inventory_2026-10-14.json`; `backups/bale_crm_2_t219_execution2530_precleanup_2026-10-14.json`; `backups/bale_crm_2_t219_execution2530_postcleanup_2026-10-14.json`.



## Prior checkpoint — T-218 request-to-domain rule confirmed in actual input; leakage persisted (Execution 2529; 2026-10-14)

- The live rule `REQUEST-TO-DOMAIN ASSIGNMENT (STRICT)` existed before T-218; live prompt was 4846 chars versus 3852 in clean T-217 baseline. It was not applied twice. No other node/config/connection differences were found before test setup.
- Actual Groq input included the rule, exact message, selected domains/roles, configurations, mappings and relation rule.
- Service precedence, three valid tasks/roles and optional_domains passed, but design office A4 moved from asset to policy; policy `Name="سیاست ضمانت"` was missing. Execution 2529; partial pass.
- Cleanup PASS at version `91bf14eb-6622-428f-9f2d-2017065b5875`, 72 nodes / 90 edges, inactive/unpublished, TEMP disabled and original paths restored.
- Evidence: `backups/bale_crm_2_t218_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t218_preexecution_request_domain_assignment_2026-10-14.json`; `backups/bale_crm_2_t218_execution2529_precleanup_2026-10-14.json`; `backups/bale_crm_2_t218_execution2529_postcleanup_2026-10-14.json`.



## Prior checkpoint — T-217 exact repeat reproduced the T-216 asset-to-policy mission leak (Execution 2528; 2026-10-14)

- T-217 reused the exact T-216 synthetic message, roles, source/config mappings, relation rule, and unchanged prompt/model. Service filter precedence passed: `related_product="فیلتر هوا"`, `category="تعویض و سرویس"`, `car="پژو 206"`; the three task roles and optional_domains contract were correct.
- The semantic defect repeated: asset mission covered only motor oil, the policy mission included design office A4 plus warranty, and policy filters omitted `Name="سیاست ضمانت"`.
- Cleanup PASS at version `14cf6f4b-c70b-485a-9329-8e7abc3985e1`, updated `2026-10-14T16:24:21.463Z`, inactive/unpublished, 72 nodes / 90 edges, TEMP nodes disabled, original code/routes restored and all node objects/connections matched baseline.
- Snapshots: `backups/bale_crm_2_t217_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t217_preexecution_exact_repeat_2026-10-14.json`; `backups/bale_crm_2_t217_execution2528_precleanup_2026-10-14.json`; `backups/bale_crm_2_t217_execution2528_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-216 partial pass; related_product precedence passed, asset-to-policy mission leak observed; cleanup verified (2026-10-14)

- T-216 / Execution 2527 succeeded in manual mode. Actual model input contained all three domains and the relation rule with `related_product="روغن موتور"`.
- **Filter precedence passed:** service task used explicit `related_product="فیلتر هوا"`; non-conflicting defaults remained `category="تعویض و سرویس"` and `car="پژو 206"`. Three roles and `optional_domains=["service_catalog","policy_catalog"]` were correct; service-only filters did not leak.
- **Semantic assertion failed:** asset mission only covered motor oil, while the policy mission included both design office A4 and warranty and had empty filters. Classification: `PARTIAL_PASS_WITH_ASSET_TO_POLICY_MISSION_LEAKAGE`; no prompt/model change made.
- Similar intermittent selected-domain leakage: T-213 moved design office A4 into policy; exact repeat T-214 did not. T-216 is a different fixture/related_product conflict. Do not overstate deterministic reproducibility.
- **Cleanup/read-back PASS:** final live version `32288498-c141-4e83-9b7d-8a88cf0d8bc0`, updatedAt `2026-10-14T16:19:21.727Z`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. Exact node/config/connection parity with T-215 baseline, TEMP nodes disabled, original code/routes restored, source trim and all current generic instructions preserved, Customer State cap 768, fail-closed Switch, Response Guard disconnected.
- T-216 evidence: `backups/bale_crm_2_t216_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t216_preexecution_related_product_precedence_2026-10-14.json`; `backups/bale_crm_2_t216_execution2527_precleanup_2026-10-14.json`; `backups/bale_crm_2_t216_execution2527_postcleanup_2026-10-14.json`.
- **Next T-217:** repeat the exact T-216 synthetic message/rule/roles with no prompt/model change to determine if this asset-to-policy mission/filter omission reproduces.

## Prior checkpoint — T-215 PASS; combined explicit category/car precedence verified; cleanup complete (2026-10-14)

- **T-215 / Execution 2526 PASS:** the actual model input retained the conflicting relation defaults: category `تعویض و سرویس`, car `پژو 206`, related_product `روغن موتور`; current User_Message explicitly selected category `نصب و تعویض` and car `پژو 405`.
- Agent returned exactly asset|required, service|optional, policy|optional; `optional_domains=["service_catalog","policy_catalog"]`. Service filters were `category="نصب و تعویض"`, `car="پژو 405"`, `related_product="روغن موتور"`; both explicit values beat the conflicting defaults while related_product was preserved. Asset mission covered motor oil and design office A4; policy mission/filter stayed warranty-only with `Name="سیاست ضمانت"`. No service-only filters leaked into asset/policy.
- Prompt, model, temperature, source predicate, field mappings and graph were unchanged.
- **Cleanup/read-back PASS:** final live version `2c67f754-b783-4191-bba3-18232765794e`, updatedAt `2026-10-14T16:14:45.921Z`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. All node objects/connections match the clean T-215 baseline; both TEMP nodes disabled, original code/routes restored, source trim and domain-isolation/filter-precedence rules preserved, Customer State cap 768, fail-closed Switch, Response Guard disconnected.
- T-215 evidence: `backups/bale_crm_2_t215_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t215_preexecution_combined_precedence_2026-10-14.json`; `backups/bale_crm_2_t215_execution2526_precleanup_2026-10-14.json`; `backups/bale_crm_2_t215_execution2526_postcleanup_2026-10-14.json`.
- T-213/T-214 mission-isolation note: cross-domain asset-to-policy leakage occurred in T-213 but did not repeat in the identical T-214 trial. Keep as intermittent output variance; no prompt change has been made.
- **Next T-216:** test explicit `related_product="فیلتر هوا"` against rule default `related_product="روغن موتور"`, while leaving category unspecified and car non-conflicting. Keep the existing prompt/model unchanged.

## Prior checkpoint — T-214 PASS on repeat; one intermittent T-213 mission-leakage mismatch; cleanup verified (2026-10-14)

- Scope stayed only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; legacy `bale_crm` / `AmF6qbmcUcx46BqE` untouched.
- T-212 / Execution 2523 honored explicit `car="پژو 405"` and preserved related_product, but returned `category="تعویض روغن"` instead of the relation default `تعویض و سرویس`; original User_Message contained the phrase “خدمت تعویض روغن”.
- T-213 removed that phrase and left category/name unspecified. It passed service category default `تعویض و سرویس`, explicit car `پژو 405`, and related_product `روغن موتور`; **however**, it put `دفتر طراحی A4` in the policy mission and left the policy filters empty.
- **T-214 / Execution 2525 PASS on exact repeat** with identical User_Message, roles, relation defaults and unchanged systemMessage/model. The Agent covered motor oil + design office A4 in asset mission; policy mission was warranty only and `filters.Name="سیاست ضمانت"`. Service retained `category="تعویض و سرویس"`, `car="پژو 405"`, `related_product="روغن موتور"`; task roles and `optional_domains=["service_catalog","policy_catalog"]` were correct.
- Interpretation: the selected-domain mission leak was seen in 1 of 2 identical trials; treat it as intermittent output variance for now. **No prompt/model change made.**
- Cleanup/read-back PASS after T-214 at live version `3c501eea-1cfe-4442-89ea-0f376928c8d7`, updatedAt `2026-10-14T16:10:26.783Z`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. All node objects/connections match the clean baseline; TEMP nodes disabled, original code/routes restored; source trim, domain-isolation and explicit-precedence instructions preserved; Customer State cap 768; fail-closed Switch; Response Guard disconnected.
- T-213 evidence: `backups/bale_crm_2_t213_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t213_preexecution_category_default_diagnostic_2026-10-14.json`; `backups/bale_crm_2_t213_execution2524_precleanup_2026-10-14.json`; `backups/bale_crm_2_t213_execution2524_postcleanup_2026-10-14.json`.
- T-214 evidence: `backups/bale_crm_2_t214_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t214_preexecution_same_fixture_repeat_2026-10-14.json`; `backups/bale_crm_2_t214_execution2525_precleanup_2026-10-14.json`; `backups/bale_crm_2_t214_execution2525_postcleanup_2026-10-14.json`.
- **Next T-215:** combined optional-service precedence regression: explicitly request category `نصب و تعویض` and car `پژو 405`, each conflicting with the relation defaults, while retaining `related_product="روغن موتور"`. No prompt/model change planned.

## Prior checkpoint — T-213 PARTIAL PASS; category default preserved, asset-to-policy mission leakage observed; cleanup verified (2026-10-14)

- Scope remained only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; legacy workflow `bale_crm` / `AmF6qbmcUcx46BqE` untouched.
- T-213 used required `asset_catalog`, optional `service_catalog` and `policy_catalog`, valid sources, relation defaults category `تعویض و سرویس`, car `پژو 206`, related_product `روغن موتور`, and explicit current-request car `پژو 405`. The message did not use the phrase `تعویض روغن` and explicitly left the service category/name unspecified.
- **Execution 2524 technically succeeded.** Category default behavior was now correct: service filters were `category="تعویض و سرویس"`, `car="پژو 405"`, `related_product="روغن موتور"`; three task roles and `optional_domains=["service_catalog","policy_catalog"]` were correct.
- **New semantic assertion failure:** `دفتر طراحی A4` was placed in the `policy_catalog` mission, while the `asset_catalog` mission contained only motor oil; policy filters were empty instead of isolating `سیاست ضمانت`. Service-only filters still did not leak. No prompt/model change was made.
- Cleanup/read-back PASS at version `761c6f4e-ad04-474c-a010-f1e04da0de1c`, updatedAt `2026-10-14T16:06:24.985Z`: inactive/unpublished, zero triggers, 72 nodes / 90 edges; every node object and connection matches the clean T-213 baseline, TEMP nodes disabled, original code/routes restored, current source trim, domain-isolation and explicit-filter precedence instructions retained, fail-closed guards intact.
- Evidence: `backups/bale_crm_2_t213_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t213_preexecution_category_default_diagnostic_2026-10-14.json`; `backups/bale_crm_2_t213_execution2524_precleanup_2026-10-14.json`; `backups/bale_crm_2_t213_execution2524_postcleanup_2026-10-14.json`.
- **Next T-214:** repeat the same synthetic message/roles/relation rule once with no prompt/model change to see whether asset-to-policy mission leakage reproduces. Only then decide if the generic domain-separation instruction needs strengthening.

## Prior checkpoint — T-212 PARTIAL PASS; explicit car precedence passed, category default mismatch; cleanup verified (2026-10-14)

- Scope: only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; legacy `bale_crm` / `AmF6qbmcUcx46BqE` untouched.
- **Execution 2523 succeeded technically** in manual mode (2026-10-14T15:12:24.621Z–15:12:29.773Z). Actual model input contained all three domains and the configured relation rule with `service_catalog_car="پژو 206"`.
- The Agent correctly honored the explicit current-request vehicle `car="پژو 405"`, preserved `related_product="روغن موتور"`, emitted exactly asset|required, service|optional, policy|optional tasks, and set `optional_domains=["service_catalog","policy_catalog"]`. Service-only filters remained on service_catalog.
- **One assertion failed:** output service `category="تعویض روغن"` instead of the relation default `category="تعویض و سرویس"`. The user asked for an oil-change service in the wording but did not provide an explicit category value. Do not mark T-212 full PASS; treat it as a category-default mismatch requiring an isolated follow-up. No prompt/model changes were made during T-212.
- **Cleanup/read-back PASS:** live version `13970098-c0e6-45f3-904b-6e9cdb4c1484`, updatedAt `2026-10-14T16:01:52.032Z`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. All node objects and connections match the clean T-211-R baseline; both TEMP nodes disabled, original code/routes restored, source trim and strict domain-isolation/explicit-precedence instructions preserved, Customer State cap 768, Switch outputs 3/5 fail-closed, Response Guard disconnected.
- Evidence: `backups/bale_crm_2_t212_preexecution_car_conflict_2026-10-14.json`; `backups/bale_crm_2_t212_execution2523_precleanup_2026-10-14.json`; `backups/bale_crm_2_t212_execution2523_postcleanup_2026-10-14.json`.
- **Next T-213:** without changing code or prompt, rerun the optional-service fixture but avoid naming the service as “تعویض روغن”; explicitly say category/name are not specified and should come from the configured relation rule. Keep `car="پژو 405"` explicit against the conflicting default `پژو 206`. This determines whether T-212's category was inferred from wording or the Agent is improperly overriding an uncontradicted relation default.

## Prior checkpoint — T-211 PASS; explicit filter precedence clarified and verified for optional + required targets (2026-10-14)

- Scope remained only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; legacy `bale_crm` / `AmF6qbmcUcx46BqE` was untouched.
- T-208–T-210 exposed intermittent category precedence for an optional `service_catalog` task: one of three identical runs used rule default `تعویض و سرویس` despite explicit `نصب و تعویض`; the other two honored the user value.
- **T-211 change:** one generic instruction was added to `Task Generator Agent.options.systemMessage`: an explicitly stated value for an allowed target filter wins over a conflicting relation-rule value regardless of required/optional task role; all non-conflicting supported relation filters should remain. No model, temperature, source predicate, mappings, nodes or graph changed.
- **T-211 optional target / Execution 2521 PASS:** with asset required and service/policy optional, service filters used `category="نصب و تعویض"`, `car="پژو 206"`, `related_product="روغن موتور"`; `optional_domains=["service_catalog","policy_catalog"]`. Asset/policy filters stayed isolated.
- **T-211-R required target / Execution 2522 PASS:** required asset/service and optional policy; service filters again honored `category="نصب و تعویض"`, preserved car/product values, and `optional_domains=["policy_catalog"]`.
- Both runs stopped at Task Generator Agent; no downstream retrieval, real CRM/Sheets/Qdrant I/O, outbound messages, activation or publication occurred.
- **Cleanup/read-back PASS after both runs:** final live version `c616e296-a7b7-4a6a-99aa-d4747a65e3c3`, updatedAt `2026-10-14T15:08:13.899Z`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. Exact node/connection parity with the patched baseline; TEMP nodes disabled, original code/routes restored; source trim and domain-isolation rules retained; Customer State cap 768; Switch outputs 3/5 fail-closed; Response Guard disconnected.
- T-211 evidence: prepatch baseline `backups/bale_crm_2_t211_prepatch_clean_baseline_2026-10-14.json`; patched baseline `backups/bale_crm_2_t211_postpatch_clean_pretest_2026-10-14.json`; optional fixture/output/cleanup `backups/bale_crm_2_t211_preexecution_optional_target_2026-10-14.json`, `backups/bale_crm_2_t211_execution2521_optional_precleanup_2026-10-14.json`, `backups/bale_crm_2_t211_execution2521_optional_postcleanup_2026-10-14.json`; required baseline/fixture/output/cleanup `backups/bale_crm_2_t211r_pretest_clean_baseline_2026-10-14.json`, `backups/bale_crm_2_t211r_preexecution_required_target_2026-10-14.json`, `backups/bale_crm_2_t211r_execution2522_required_precleanup_2026-10-14.json`, `backups/bale_crm_2_t211r_execution2522_required_postcleanup_2026-10-14.json`.
- **Next T-212 (not run):** test the same generic precedence rule on a different allowed target field: explicit current-request `car="پژو 405"` against a conflicting relation default `service_catalog_car="پژو 206"`. Preserve relation-supported `related_product="روغن موتور"`, retain the existing valid category/default where not explicitly contradicted, keep service optional, and keep all other domains isolated. No further prompt change unless this test reveals a distinct issue.

## Prior checkpoint — T-208–T-210: optional-target category precedence inconsistent in 1 of 3 trials; cleanup verified (2026-10-14)

- **Scope:** only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; legacy `bale_crm` / `AmF6qbmcUcx46BqE` untouched. No prompt/model change was made during T-208–T-210.
- The tested optional-target fixture had `asset_catalog|required`, `service_catalog|optional`, `policy_catalog|optional`; all sources were valid. The relation rule proposed `category="تعویض و سرویس"` while the current User_Message explicitly requested `category="نصب و تعویض"`.
- **T-208 / Execution 2518 — FAIL:** task roles, filters `car="پژو 206"` and `related_product="روغن موتور"`, and `optional_domains=["service_catalog","policy_catalog"]` were correct, but the service category incorrectly followed the rule default `تعویض و سرویس`.
- **T-209 / Execution 2519 — PASS on repeat:** same fixture, unchanged prompt/model; explicit category won and car/related_product plus optional_domains were correct.
- **T-210 / Execution 2520 — PASS on third trial:** same fixture and unchanged prompt/model; explicit category won again and all expected filters/roles were correct.
- Conclusion: this is an observed output inconsistency (one mismatch in three identical trials), not a deterministic result. Source trim and domain-isolation rules remain unchanged. Next T-211 is a single systemMessage-only clarification of precedence: explicit current-request values win over conflicting relation-rule defaults for both required and optional target tasks; non-conflicting relation-derived filters must remain. Then test optional and required target variants.
- **Cleanup/read-back PASS after every trial:** latest live version `5a55546d-0f31-427b-b97f-5df9941fa92f`, updatedAt `2026-10-14T14:58:25.058Z`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. Exact node/connection parity; TEMP nodes disabled and original code/routes restored; source trim and domain-isolation changes preserved; Customer State cap 768, fail-closed Switch outputs, Response Guard disconnected.
- T-208 evidence: `backups/bale_crm_2_t208_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t208_preexecution_optional_target_2026-10-14.json`; `backups/bale_crm_2_t208_execution2518_precleanup_2026-10-14.json`; `backups/bale_crm_2_t208_execution2518_postcleanup_2026-10-14.json`.
- T-209 evidence: `backups/bale_crm_2_t209_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t209_preexecution_repeat_optional_conflict_2026-10-14.json`; `backups/bale_crm_2_t209_execution2519_precleanup_2026-10-14.json`; `backups/bale_crm_2_t209_execution2519_postcleanup_2026-10-14.json`.
- T-210 evidence: `backups/bale_crm_2_t210_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t210_preexecution_third_optional_conflict_2026-10-14.json`; `backups/bale_crm_2_t210_execution2520_precleanup_2026-10-14.json`; `backups/bale_crm_2_t210_execution2520_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-207 PASS; explicit category overrides conflicting relation rule; cleanup verified (2026-10-14)

- **Scope:** only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; legacy `bale_crm` / `AmF6qbmcUcx46BqE` untouched.
- **T-207 / Execution 2517 PASS:** current User_Message explicitly requested service category `نصب و تعویض`; configured relation rule proposed `تعویض و سرویس`. Actual model input retained all three domains and the conflicting relation rule. The service task selected the explicit value `category="نصب و تعویض"`, not the relation default.
- Service filter preservation: `car="پژو 206"` and `related_product="روغن موتور"` both remained. Exactly three tasks were returned with asset|required, service|required, policy|optional, and `optional_domains=["policy_catalog"]`. Asset/policy did not receive service filters; missions remained domain-specific.
- Task Generator output was terminal; only TEMP trigger/input, Groq Chat Model2 and Task Generator Agent ran. No downstream retrieval, real customer/CRM/Google Sheets/Qdrant I/O, outbound message, activation or publication occurred.
- **Cleanup/read-back PASS:** final live version `935580b2-799f-4b6b-92eb-6bda8d00cc4e`, updatedAt `2026-10-14T14:46:57.834Z`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. Full node-object and connection parity with the clean T-207 baseline; TEMP nodes disabled, original input code/routes restored, source trim predicate and domain-isolation instruction preserved, Customer State cap 768, Switch outputs 3/5 fail-closed, Response Guard disconnected.
- T-207 snapshots: `backups/bale_crm_2_t207_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t207_preexecution_relation_conflict_2026-10-14.json`; `backups/bale_crm_2_t207_execution2517_precleanup_2026-10-14.json`; `backups/bale_crm_2_t207_execution2517_postcleanup_2026-10-14.json`.
- **Next T-208 (not run):** repeat explicit-category precedence with `service_catalog` selected as optional rather than required. Keep `asset_catalog` required and `policy_catalog` optional; same conflict `نصب و تعویض` vs relation default `تعویض و سرویس`, with the vehicle and related-product filters preserved. Expected `optional_domains=["service_catalog","policy_catalog"]` in task order. Keep prompt/model/predicate unchanged and verify full cleanup.

## Prior checkpoint — T-206 PASS; configured relation filters preserved after domain isolation; cleanup verified (2026-10-14)

- **Scope:** only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; legacy `bale_crm` / `AmF6qbmcUcx46BqE` untouched.
- Both generic changes remain: string source declarations are checked after `trim()`; Task Generator systemMessage enforces `DOMAIN ISOLATION (STRICT)`, preventing unavailable-domain requests from being moved into another domain’s mission or filters.
- **T-206 / Execution 2516 PASS:** adapted the established T-179 relation-rule fixture pattern to synthetic `asset_catalog → service_catalog`, with `policy_catalog` optional. The actual model input retained all three domains and the configured rule.
- Service task emitted all expected configured filters: `category="تعویض و سرویس"`, `car="پژو 206"`, and `related_product="روغن موتور"`. Asset and policy tasks did not inherit service-only filters; missions remained domain-specific; exactly three tasks and `optional_domains=["policy_catalog"]` were returned in valid JSON.
- Task Generator output was terminal. Only TEMP trigger/input, Groq Chat Model2, and Task Generator Agent ran. No downstream lookup, CRM/Sheets/Qdrant I/O, outbound message, activation or publication occurred.
- **Cleanup/read-back PASS:** final live version `986a0185-5a85-413a-a3a4-c2acc2a7f844`, updatedAt `2026-10-14T14:30:58.707Z`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. All node objects and connections matched the fresh T-206 clean baseline; both TEMP nodes disabled, original code/routes restored, source trim predicate and domain-isolation rule retained, Customer State cap 768, Switch outputs 3/5 fail-closed, Response Guard disconnected.
- T-206 snapshots: `backups/bale_crm_2_t206_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t206_preexecution_relation_fixture_2026-10-14.json`; `backups/bale_crm_2_t206_execution2516_precleanup_2026-10-14.json`; `backups/bale_crm_2_t206_execution2516_postcleanup_2026-10-14.json`.
- **Next T-207 (not run):** use the established T-180 conflict-precedence pattern in the current asset/service/policy fixture. Explicit user-requested service category must beat a conflicting relation-rule category; retain the relation-supported `related_product`, direct vehicle filter, clean missions, exact optional_domains, unchanged prompt/model, and full cleanup parity.

## Prior checkpoint — T-205 PASS; source fallback matrix verified after generic fixes; cleanup complete (2026-10-14)

- Scope: only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; the legacy workflow `bale_crm` / `AmF6qbmcUcx46BqE` was not touched.
- Two generic changes remain: (1) string source declarations are checked after `trim()` inside `Task Generator Agent.parameters.text`; (2) `Task Generator Agent.options.systemMessage` contains the generic `DOMAIN ISOLATION (STRICT)` rule forbidding transfer of requests from unavailable/unselected domains into another task's mission or filters.
- **T-205 / Execution 2515 PASS:** non-empty `data_sources.service_catalog.source_name="synthetic_service_catalog"`, `data_sources.source=""`, and no `domain_configs.service_catalog.source`. Actual model input included all three domains; output contained exactly asset|required, service|required, policy|optional tasks, with `optional_domains=["policy_catalog"]`. Asset mission did not contain the service request.
- Positive fallback regressions after both changes: T-202-R / Execution 2512 passed valid `domain_configs.source`; T-203 / Execution 2513 passed valid `data_sources.source`; T-205 passed non-empty `source_name`.
- Negative/source-quality tests: T-202 / Execution 2511 stopped the previously reproduced cross-domain mission leakage; T-204 / Execution 2514 confirmed empty/absent service source declarations exclude the domain and no service request is moved into the asset mission.
- **Cleanup/read-back PASS:** final live version `5eb18be0-efb1-4242-861d-02b2a2c72eaa`, updatedAt `2026-10-14T12:35:29.943Z`, inactive/unpublished, triggerCount 0, 72 nodes / 90 edges. All node objects and connections matched the clean T-205 baseline; both TEMP nodes disabled, original code/routes restored, trim predicate and domain-isolation instruction retained, Customer State cap 768, Switch outputs 3/5 fail-closed, Response Guard disconnected.
- T-205 snapshots: `backups/bale_crm_2_t205_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t205_preexecution_fixture_2026-10-14.json`; `backups/bale_crm_2_t205_execution2515_precleanup_2026-10-14.json`; `backups/bale_crm_2_t205_execution2515_postcleanup_2026-10-14.json`.
- **Next T-206 (not run):** inspect the established relation-rule fixture from the existing regression artifacts, then run one isolated synthetic test to confirm the domain-isolation rule still preserves configured relation constraints in a selected, available service task. Keep model unchanged, Agent output terminal, and verify full cleanup.

## Prior checkpoint — T-204 PASS; source normalization and domain isolation verified; cleanup complete (2026-10-14)

- Scope remained only `bale_crm 2` / `5JoiNHqrA5YFLnYS`. Legacy `bale_crm` / `AmF6qbmcUcx46BqE` was not touched.
- **Two generic changes are retained:** (1) Task Generator source declarations that are strings must be non-empty after `trim()`; non-strings keep Boolean truthiness. (2) Task Generator systemMessage contains the generic `DOMAIN ISOLATION (STRICT)` rule: never move a request from a domain missing in `selected_domains/available_domains` into another domain's mission or filters.
- T-201 reproduced mission leakage before the prompt rule: service_catalog was excluded from model input, but its request was folded into the asset mission.
- **T-202 / Execution 2511 PASS:** with whitespace-only source_name and service_catalog excluded by the source gate, the Agent produced only asset|required and policy|optional tasks; the asset mission had no service request.
- **T-202-R / Execution 2512 PASS:** empty data_sources source fields plus valid `domain_configs.service_catalog.source` retained service_catalog and produced three correct tasks.
- **T-203 / Execution 2513 PASS:** empty source_name plus valid `data_sources.service_catalog.source`, with config.source absent, retained service_catalog and produced three correct tasks; no mission leakage.
- **T-204 / Execution 2514 PASS:** all source declarations for service_catalog empty/absent excluded the service from actual model input; the Agent emitted only asset|required and policy|optional. No service request leaked into the asset mission. `optional_domains=["policy_catalog"]`.
- **Cleanup/read-back PASS:** final live version `868fcac1-e855-4af9-85d6-565795bdc573`, updatedAt `2026-10-14T12:30:46.979Z`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. Every node object and connection matches the clean T-204 baseline; both TEMP nodes disabled, original code/routes restored, source trim patch and domain-isolation rule retained, Customer State cap 768, Switch outputs 3/5 fail-closed, Response Guard disconnected.
- Latest evidence: `backups/bale_crm_2_t204_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t204_preexecution_fixture_2026-10-14.json`; `backups/bale_crm_2_t204_execution2514_precleanup_2026-10-14.json`; `backups/bale_crm_2_t204_execution2514_postcleanup_2026-10-14.json`.
- T-202/T-202-R evidence: `backups/bale_crm_2_t202_execution2511_postcleanup_2026-10-14.json`; `backups/bale_crm_2_t202r_execution2512_postcleanup_2026-10-14.json`.
- T-203 evidence: `backups/bale_crm_2_t203_execution2513_postcleanup_2026-10-14.json`.
- **Next T-205 (not run):** regression-test a non-empty `data_sources.service_catalog.source_name` with source empty and `domain_configs.source` absent, after both generic changes. Confirm service_catalog remains selected and the mission remains domain-isolated; then cleanup and verify baseline parity.

## Historical checkpoint — T-200 whitespace normalization applied; T-200-R fallback regression PASS; cleanup verified (2026-10-14)

- T-200 made one generic change to Task Generator Agent.parameters.text: source declarations that are strings are checked after trim(); non-string values retain Boolean truthiness. Task Generator systemMessage, model, temperature, graph architecture and other nodes were unchanged.
- Execution 2508 confirmed the patched source gate excludes service_catalog from available_domains when source_name contains only spaces, source is empty, and domain-config source is absent.
- **Semantic limitation in Agent output:** although the actual model input excluded service_catalog and there was no service task, the Asset task mission still mentioned both the asset and the unavailable service; its filters were empty. Classification: source-gate behavior verified, but Agent output is not a full PASS. No prompt change has been made; next T-201 is a single reproduction test before any prompt adjustment.
- T-200-R / Execution 2509 passed the valid-fallback regression: source_name/source both empty while domain_configs.service_catalog.source is valid. The model input included service_catalog and the Agent returned exactly three valid tasks with optional_domains=["policy_catalog"].
- Cleanup verified after both executions. Latest live version: 7bf5c57b-d122-4601-b679-7fa6bbd5af1e; inactive/unpublished, zero triggers, 72 nodes / 90 edges. Complete node/connection parity with the patched clean baseline; both TEMP nodes disabled, original code/routes restored, Customer State cap 768, Switch outputs 3/5 fail-closed, Response Guard disconnected. The source-normalization patch remains.
- T-200 snapshots: backups/bale_crm_2_t200_prepatch_clean_baseline_2026-10-14.json; backups/bale_crm_2_t200_postpatch_clean_pretest_2026-10-14.json; backups/bale_crm_2_t200_preexecution_whitespace_fixture_2026-10-14.json; backups/bale_crm_2_t200_execution2508_precleanup_2026-10-14.json; backups/bale_crm_2_t200_execution2508_postcleanup_2026-10-14.json.
- T-200-R snapshots: backups/bale_crm_2_t200r_pretest_clean_baseline_2026-10-14.json; backups/bale_crm_2_t200r_preexecution_fixture_applied_2026-10-14.json; backups/bale_crm_2_t200r_execution2509_precleanup_2026-10-14.json; backups/bale_crm_2_t200r_execution2509_postcleanup_2026-10-14.json.
- Next T-201: repeat the same synthetic request once with service_catalog excluded by source normalization; inspect the actual input projection and output mission. Do not change systemMessage until the leakage is reproduced.

## Historical checkpoint — T-199 whitespace-only source_name characterization (Execution 2507); cleanup verified (2026-10-14)

- Observed: with service_catalog source_name consisting of three spaces, data_sources.source empty and domain_configs.service_catalog.source absent, the current expression admitted service_catalog because JavaScript treats whitespace strings as truthy. The recorded model input included service_catalog in available_domains and the Agent emitted its task.
- No production predicate, prompt or model change was made. This is a characterization, not a contract PASS/FAIL; whitespace-only source identifiers should be treated as missing unless the project schema documents otherwise.
- Cleanup is verified: version 0d840d00-9dd1-4816-9bc3-c4d25805f34e, inactive/unpublished, zero triggers, 72 nodes / 90 edges, full node/connection parity; TEMP nodes disabled and original code/routes restored; fail-closed guards preserved.
- Snapshots: backups/bale_crm_2_t199_pretest_clean_baseline_2026-10-14.json; backups/bale_crm_2_t199_preexecution_fixture_applied_2026-10-14.json; backups/bale_crm_2_t199_execution2507_precleanup_2026-10-14.json; backups/bale_crm_2_t199_execution2507_postcleanup_2026-10-14.json.
- Next T-200: trim-check source declaration strings before applying the source fallback, then verify whitespace-only rejection and regress T-198. Keep the change generic and limited to the existing readiness expression.

## Historical checkpoint — T-198 PASS / Execution 2506; cleanup verified (2026-10-14)

- **T-198 PASS / Execution 2506:** tested both `data_sources.service_catalog.source_name=""` and `data_sources.service_catalog.source=""`, with truthy `domain_configs.service_catalog.source="synthetic_service_catalog"`. The service domain retained record_id, retrieval, filter_fields, result_fields and task_types.
- Execution succeeded in manual mode at 2026-10-14T12:02:13.165Z–12:02:16.093Z (2.928 seconds). Valid JSON contained exactly three tasks: `asset_catalog|required` / Name `دفتر سبز A4`; `service_catalog|required` / Name `بررسی سیستم ترمز`; `policy_catalog|optional` / Name `سیاست بازپرداخت`. `optional_domains=["policy_catalog"]`.
- Last executed node: Task Generator Agent. Only TEMP Caller Test Trigger/Input, Groq Chat Model2 and Task Generator Agent ran. No downstream retrieval, real CRM/Sheets/Qdrant access, or outbound message.
- **Cleanup/read-back PASS:** final live version `6798dd2b-6d68-494f-bbd1-a70cc7c797c8`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. All node objects and all connections exactly matched the fresh clean pretest baseline. TEMP nodes disabled; original input code/routes restored; Customer State cap 768, Switch outputs 3/5 fail-closed, Response Guard disconnected.
- Snapshots: `backups/bale_crm_2_t198_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t198_preexecution_fixture_applied_2026-10-14.json`; `backups/bale_crm_2_t198_execution2506_precleanup_2026-10-14.json`; `backups/bale_crm_2_t198_execution2506_postcleanup_2026-10-14.json`.
- T-198 confirms the configured-source fallback when both higher-priority data_sources source fields are empty. It does not validate actual retrieval or final customer-facing answers.
- **Next proposed test T-199 (not run):** determine whether a whitespace-only `data_sources.service_catalog.source_name` is incorrectly treated as a configured source when `source` fields are otherwise absent. Use only a synthetic fixture, preserve prompt/model, keep Task Generator output terminal, and decide the expected contract before any implementation change.

## Prior checkpoint — T-197 PASS / Execution 2505; cleanup verified (2026-10-14)

- **Scope:** only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; legacy workflow `bale_crm` / `AmF6qbmcUcx46BqE` remained untouched.
- **T-197 PASS / Execution 2505:** empty `data_sources.service_catalog.source_name` plus valid `data_sources.service_catalog.source="synthetic_service_catalog"`; `domain_configs.service_catalog.source` absent, all other readiness metadata present.
- Valid JSON contained exactly three tasks: `asset_catalog|required` / Name `دفتر نارنجی A4`; `service_catalog|required` / Name `خدمت سرویس دوره‌ای`; `policy_catalog|optional` / Name `سیاست ضمانت طلایی`. `optional_domains=["policy_catalog"]`. Runtime: 2026-10-14T11:53:05.315Z–11:53:10.356Z; model and Agent succeeded; last executed node was Task Generator Agent.
- Only TEMP Caller Test Trigger, TEMP Caller Test Input, Groq Chat Model2 and Task Generator Agent ran. No downstream retrieval, real CRM/Sheets/Qdrant access, or external message.
- **Cleanup/read-back PASS:** live version `a75fb022-d8e6-4257-ba96-558bdb6ad387`, updatedAt `2026-10-14T11:54:02.774Z`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. All node objects and connections match the clean pretest snapshot exactly; TEMP nodes disabled, original code/routes restored, Customer State cap 768, Switch outputs 3/5 fail-closed, Response Guard disconnected.
- Snapshots: `backups/bale_crm_2_t197_fresh_pretest_before_fixture_2026-10-14.json`, `backups/bale_crm_2_t197_preexecution_fixture_applied_2026-10-14.json`, `backups/bale_crm_2_t197_execution2505_precleanup_2026-10-14.json`, `backups/bale_crm_2_t197_execution2505_postcleanup_2026-10-14.json`.
- The earlier MCP outage is resolved; T-197 is PASS, not blocked.
- **Next proposed test T-198 (not run):** empty `data_sources.service_catalog.source_name` and `data_sources.service_catalog.source`, while `domain_configs.service_catalog.source="synthetic_service_catalog"` remains truthy; retain full readiness metadata. Expect all three tasks and `optional_domains=["policy_catalog"]`. Use synthetic data and terminal Task Generator output only; no prompt/model edits, live retrieval, activation or publication.


## Historical checkpoint — T-197 fixture not applied during initial connection outage (2026-10-14)

- T-196 / Execution 2504 passed and cleanup was verified at version `ad46d033-4acb-4164-b514-9ede9bc62064`.
- A full T-197 pretest snapshot exists: `backups/bale_crm_2_t197_empty_source_name_valid_source_pretest_2026-10-14.json`.
- The T-197 fixture update was attempted twice; both requests returned `UNAVAILABLE: Connection failed`. A fresh read after each failed request confirmed no mutation: current version remains `ad46d033-4acb-4164-b514-9ede9bc62064`, inactive/unpublished, 72 nodes / 90 edges, both TEMP nodes disabled, original TEMP code restored, `TEMP Caller Test Input → Identify Business` and `Task Generator Agent → Enforce Configured Relation Filters` present. No T-197 execution call was made.
- **Do not make another write while n8n is unstable.** Resume T-197 only after the connector stabilizes and a fresh state read passes; compare the live graph with the saved T-197 pretest snapshot before attempting a single fixture update. T-197 has not passed or failed; it is blocked before execution.
- Detailed record: `backups/bale_crm_2_t197_setup_blocked_2026-10-14.md`; next steps at `NEXT_ACTION.md`.

## Historical checkpoint — T-197 mutation state temporarily unknown during connector outage (2026-10-14)

> Historical interim status only. After connectivity returned, live read-back confirmed the clean baseline, T-197 was run successfully, and cleanup was verified; see the latest checkpoint above.

- T-196 / Execution 2504 remains PASS and cleanup was verified at live version `ad46d033-4acb-4164-b514-9ede9bc62064`: inactive/unpublished, 72 nodes / 90 edges, TEMP nodes disabled, original code/routes restored.
- Fresh full pretest snapshot for planned T-197 was saved: `backups/bale_crm_2_t197_empty_source_name_valid_source_pretest_2026-10-14.json`.
- A T-197 fixture update request returned `UNAVAILABLE: Connection failed`; subsequent n8n reads and workflow search also failed. No T-197 execution was started. **Do not assume the update did or did not apply until a fresh live read succeeds.**
- Next action: read-only inspect live `5JoiNHqrA5YFLnYS`; if fixture is present, clean it up. If the baseline is still clean, take a new pretest snapshot before any retry. See `NEXT_ACTION.md`. Do not execute, publish, access real integrations, or repeat the update blindly.

## Prior checkpoint — T-196 PASS; cleanup verified (Execution 2504; 2026-10-14)

- **Scope:** only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; legacy workflow `bale_crm` / `AmF6qbmcUcx46BqE` remains excluded.
- **T-196 objective:** verify result_fields-only configured readiness for service_catalog, with `data_sources.service_catalog.source_name="synthetic_service_catalog"` and `domain_configs.service_catalog.result_fields/filter_fields/task_types`, while omitting `source`, `record_id`, and `retrieval` from that domain config.
- **T-196 PASS / Execution 2504:** started `2026-10-14T05:36:50.268Z`, stopped `2026-10-14T05:36:53.541Z`. Groq model call succeeded in 3,129 ms; Task Generator Agent completed in 3,222 ms. Actual output was valid JSON with exactly three tasks (asset_catalog|required / Name `دفتر سفید A4`; service_catalog|required / Name `خدمت تعویض تسمه`; policy_catalog|optional / Name `سیاست تعویض کالا`), and `optional_domains=["policy_catalog"]`. Last executed nodes were TEMP Caller Test Input, Task Generator Agent, Groq Chat Model2; Agent output was terminal. No downstream lookup or real integration ran.
- **T-196 cleanup/read-back PASS:** live version `ad46d033-4acb-4164-b514-9ede9bc62064`, updatedAt `2026-10-14T05:37:16.174Z`, inactive, activeVersionId=null, zero triggers, 72 nodes / 90 edges. Node objects and all connections match the T-196 pretest snapshot exactly after cleanup; both TEMP nodes disabled, original TEMP code/routes restored. Customer State cap 768, Switch outputs 3/5 fail-closed, Response Guard disconnected.
- Full snapshots: `backups/bale_crm_2_t196_result_fields_only_pretest_2026-10-14.json`; `backups/bale_crm_2_t196_execution2504_result_fields_only_postcleanup_2026-10-14.json`.
- T-190 PASS / Execution 2483 and T-195 PASS / Execution 2492 remain confirmed; see `TEST_INDEX.md` and `SESSION_LOG.md`.
- **Next:** T-197 — empty `data_sources.service_catalog.source_name` with a valid `data_sources.service_catalog.source` fallback, as the next single-hypothesis readiness test. Synthetic-only; terminal Task Generator output; no real integrations.

## Prior checkpoint — T-195 PASS and cleanup verified (Execution 2492; 2026-10-14)

- **Scope:** only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; legacy `bale_crm` / `AmF6qbmcUcx46BqE` remains out of scope.
- **T-190 PASS / Execution 2483:** confirmed by rereading actual execution output: config.source fallback admitted service_catalog; exactly three valid tasks (asset|required, service|required, policy|optional), `optional_domains=["policy_catalog"]`.
- **T-195 retry / Execution 2492 — PASS:** execution succeeded on 2026-10-14 05:08:06–05:08:10 UTC. Exact recorded synthetic fixture: required asset_catalog/service_catalog; optional policy_catalog; service_catalog has source_name only plus retrieval/filter_fields/task_types, without record_id/result_fields/config.source. Agent returned valid JSON with exactly three tasks (asset|required, service|required, policy|optional) and `optional_domains=["policy_catalog"]`. Last executed nodes were TEMP Caller Test Input, Task Generator Agent, Groq Chat Model2; output was terminal. No downstream lookup, real customer data retrieval, CRM/Sheets/Qdrant access, outbound message or publication occurred.
- **T-195 cleanup/read-back — PASS:** user restored both baseline edges manually. Fresh live read: version `8fb96d51-eb3c-4629-8861-4cd71c01cf66`, updatedAt `2026-10-14T05:29:28.788Z`, inactive, activeVersionId=null, 72 nodes / 90 edges, zero triggers. Both TEMP nodes disabled; original TEMP Input code restored; `TEMP Caller Test Input → Identify Business`, `Merge3 → Task Generator Agent → Enforce Configured Relation Filters` all restored. All connections exactly match baseline; functional node configurations match after normalizing defaults. Three canvas positions differ (Groq Chat Model2, Task Generator Agent, Enforce Configured Relation Filters) and are retained as layout-only changes from the user's manual adjustment.
- Customer State model `maxTokensToSample=768`; Switch outputs 3 and 5 remain fail-closed to Unsupported Domain Lookup; Response Guard has no outgoing connection.
- Full live post-cleanup snapshot: `backups/bale_crm_2_t195_execution2492_postcleanup_2026-10-14.json`.
- **Testing-method note:** don't add or relocate test nodes unnecessarily. For isolated Task Generator tests, keep the model input synthetic and the Agent output terminal so no downstream lookup fires. The existing Edit Fields path runs through Identify Business/customer/business context and may touch upstream integrations if Execute Step traverses them; use it for full-path tests only after upstream side effects are explicitly controlled. Keep canvas routing tidy and avoid long crossing edges.

## Historical checkpoint — T-195 projection confirmed; Groq model call blocked; cleanup verified (Execution 2489; 2026-10-13)

- **Scope:** only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; legacy `bale_crm` / `AmF6qbmcUcx46BqE` remains out of scope.
- **T-190 PASS / Execution 2483:** `domain_configs.service_catalog.source` fallback passed end-to-end.
- **T-191 PASS on retry / Execution 2485:** `data_sources.service_catalog.source_name` alone passed end-to-end.
- **T-192 PASS / Execution 2486:** `data_sources.service_catalog.source` alone passed end-to-end.
- **T-193 PASS / Execution 2487:** empty source_name/source values did not satisfy the source gate; service_catalog was excluded.
- **T-194 PASS / Execution 2488:** record_id alone satisfied the readiness side of the predicate; exactly three tasks were emitted.
- **T-195 / Execution 2489 — PROJECTION CONFIRMED, END-TO-END BLOCKED:** service_catalog had nonempty `data_sources.service_catalog.source_name="synthetic_service_catalog"`, a `domain_configs.service_catalog.retrieval` marker, filter_fields and task_types, but no record_id, result_fields or config.source. All three recorded model-request messages explicitly showed `available_domains=["asset_catalog","service_catalog","policy_catalog"]` and selected roles asset|required, service|required, policy|optional. Thus retrieval-only readiness admitted service_catalog at projection. However, all three Groq subruns failed before TLS establishment (3,373 ms, 3,401 ms, 3,361 ms); no task JSON was returned. **Do not mark full PASS and do not change prompt/predicate to address a transport failure.**
- Execution 2489 ran 2026-10-13T16:17:33.231Z–16:17:53.457Z (20,226 ms), status error, last node Task Generator Agent. Only TEMP Input, Task Generator Agent and Groq Chat Model2 ran. No downstream lookup or real data I/O.
- **T-195 snapshots:** `backups/bale_crm_2_t195_retrieval_only_readiness_pretest_2026-10-13.json`; `backups/bale_crm_2_t195_execution2489_retrieval_only_precleanup_2026-10-13.json` (pre-execution); `backups/bale_crm_2_t195_execution2489_retrieval_only_postrun_precleanup_2026-10-13.json`; `backups/bale_crm_2_t195_execution2489_retrieval_only_postcleanup_2026-10-13.json`.
- **Current live post-cleanup state:** version `b2de8a35-be17-4e66-a974-f616b4d0fd1f`, updated `2026-10-13T16:21:00.012Z`, 72 nodes, inactive/unpublished, activeVersionId=null, zero triggers. All 90 graph edges and every node configuration match T-195 pretest exactly. TEMP nodes disabled; original TEMP code/routes restored; permanent `Merge3 → Task Generator Agent → Enforce Configured Relation Filters` restored. Prompt/model unchanged; Customer State cap 768; Switch outputs 3/5 fail-closed; Response Guard disconnected.
- **Next action:** T-195 remains pending end-to-end. After Groq TLS/network is stable, read live state first, capture a fresh pretest snapshot and retry the same retrieval-only fixture through the permitted update path. Require exactly three tasks (asset|required, service|required, policy|optional) and `optional_domains=["policy_catalog"]`. If all three model subruns fail again, record as blocked and stop; do not start T-196 or change the prompt/predicate.


## Historical checkpoint — T-186 required/optional overlap precedence passed (Execution 2478; 2026-10-13)

- **Scope:** only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; the legacy workflow `bale_crm` / `AmF6qbmcUcx46BqE` remains out of scope.
- **T-178 / Execution 2470 — PASS:** when `Name` was the only allowed filter, `Category` was excluded from filters while the category meaning remained in mission.
- **T-184 / Execution 2476 — PASS:** two optional domains appeared in `optional_domains` in matching task order.
- **T-185 / Execution 2477 — PASS:** duplicate optional names in Planner output were normalized to unique tasks/domains.
- **T-186 / Execution 2478 — PASS:** synthetic Planner arrays overlapped: required `["asset_catalog","help_catalog"]`; optional `["help_catalog","policy_catalog"]`. The input projection produced unique `selected_domains` with help_catalog assigned `required` (required wins), and policy_catalog assigned `optional`. The Agent emitted exactly three tasks: asset_catalog|required / Name “دفتر آبی A5”; help_catalog|required / Name “ارسال فوری”; policy_catalog|optional / Name “بازگشت کالا”. Top-level `optional_domains` was exactly `["policy_catalog"]`. Output JSON was valid; no error.
- Execution 2478 ran 2026-10-13T14:26:26.727Z–14:26:30.226Z (3,499 ms), Task Generator Agent runtime 3,499 ms at workflow scope; model call 2,697 ms, 1,049 prompt tokens / 638 completion tokens. Last executed node: Task Generator Agent. Only TEMP Caller Test Input, Task Generator Agent, and Groq Chat Model2 ran.
- **T-186 snapshots:** `backups/bale_crm_2_t186_required_optional_overlap_pretest_2026-10-13.json`; `backups/bale_crm_2_t186_execution2478_overlap_precleanup_2026-10-13.json`; `backups/bale_crm_2_t186_execution2478_overlap_postcleanup_2026-10-13.json`.
- **Current live post-cleanup state:** version `7bdaa2dc-b5ce-4d4e-b734-c2dda809fae0`, updated `2026-10-13T14:27:21.276Z`, 72 nodes, inactive/unpublished, `activeVersionId=null`, zero triggers. All 90 graph edges match the pretest snapshot exactly (no missing/extra). TEMP nodes are disabled; original TEMP Input code and `TEMP Caller Test Input → Identify Business` route are restored; `Merge3 → Task Generator Agent → Enforce Configured Relation Filters` is restored. Task Generator Agent prompt/parameters and model match pretest; systemMessage remains 2,941 characters; model `openai/gpt-oss-120b`, temperature 0.1, no dedicated token cap. Customer State `maxTokensToSample=768` preserved. Switch outputs 3 and 5 remain fail-closed to `Unsupported Domain Lookup`; Response Guard has no sender connection.
- **Transient connection note:** two early T-186 update attempts returned connection errors, and the intervening fresh read verified that no mutation had been committed. A later live read succeeded, the controlled update was applied, its fixture/wiring read-back passed, and only then Execution 2478 was started. Final cleanup and read-back passed. Do not treat the early connection errors as an executed test.
- No real customer data, live lookup, Sheets/CRM/Qdrant I/O, outbound message, publication or activation occurred.
- **Next: T-187 — unconfigured selected-domain omission.** Use a generic synthetic fixture where required domains include `asset_catalog` and an unavailable `ghost_catalog`, and optional domains include `policy_catalog` and `ghost_catalog`. Configure only asset_catalog and policy_catalog. Verify the input projection omits ghost_catalog before the Agent call, retains the two configured domains/roles, emits exactly two tasks, and returns `optional_domains=["policy_catalog"]`. Keep prompt/model/config behavior fixed except for the synthetic fixture; terminal output only.

## Historical checkpoint — T-161 read-only scope and routing audit (2026-10-13)## Historical checkpoint — T-161 read-only scope and routing audit (2026-10-13)## Historical checkpoint — T-161 read-only scope and routing audit (2026-10-13)## Historical checkpoint — T-161 read-only scope and routing audit (2026-10-13)## Historical checkpoint — T-161 read-only scope and routing audit (2026-10-13)

- **Scope correction from user:** `bale_crm` / `AmF6qbmcUcx46BqE` is a legacy workflow and is explicitly out of scope. Do not request MCP access to it, inspect it, activate it or publish it. All remaining work is on `bale_crm 2` / `5JoiNHqrA5YFLnYS`.
- **Current live target read-back:** version `263c2b57-d714-43ec-8785-77b82abf85f0`, updatedAt `2026-10-13T09:03:21.987Z`, 71 nodes, inactive/unpublished, `activeVersionId=null`, `triggerCount=0`. TEMP Caller Test Trigger/Input remain disabled; Response Guard has no outgoing connection, as final sending is deferred. No workflow mutation/execution occurred during T-161.
- **Answer-generation subgraph evidence:** T-158 synthetic regression suite passed mixed-domain response (Execution 2449, 25/25) and missing requested field (Execution 2451, 17/17). Execution 2450 passed the truncated-product assertions (25/25) with the expected `partial` answer and `review_required` Guard for incomplete coverage. This validates key answer-layer behaviors; it does not prove the full upstream runtime path.
- **T-159 validator tests:** Execution 2452 passed the direct-reply decision; Execution 2453 passed the planner decision through Request Validator → Parse Validator Output → Merge2 → If. Both intentionally stopped before Planner Agent/retrieval.
- **T-161 static graph result:** a graph path exists from Request Validator through the answer nodes to Response Guard, and a graph path exists from If via planner/task construction and the Product Lookup branch to Response Guard. This was a topology/read-only check, not an end-to-end execution.
- **Confirmed routing gap:** Switch has a `technical_specs` condition at output index 3, but output 3 has no outgoing main connection. Build Final Tasks can set `execution_route=technical_specs`; Knowledge Builder also declares `technical_specs`, but the route has no lookup target. Do not guess-connect it to Product Lookup. Other configured generic domains also need an explicit routing contract before generic end-to-end claims.
- **T-161 audit record:** `backups/bale_crm_2_t161_readonly_scope_and_routing_audit_2026-10-13.json`.
- **Safety:** no Sheets reads/writes, CRM/Qdrant I/O, external retrieval, outbound messages, publishing, activating, or workflow edits during T-161.
- **Next action:** continue only on `bale_crm 2`. Define and test the lookup contract for `technical_specs` and any intended generic domains before changing routing; then run a synthetic planner-to-Response-Guard validation with lookup outputs mocked. Keep real input-channel and sender wiring deferred.

## Historical checkpoint — T-160 read-only currency and entrypoint audit (2026-10-13)

- **Latest live target workflow:** bale_crm 2 / 5JoiNHqrA5YFLnYS, version 263c2b57-d714-43ec-8785-77b82abf85f0, updatedAt 2026-10-13T09:03:21.987Z, 71 nodes, inactive/unpublished, activeVersionId=null, triggerCount=0.
- **T-159 remains verified:** permanent edge Request Validator output 0 → Parse Validator Output input 0 is present. Executions 2452 and 2453 passed isolated direct_reply and planner decision branches; neither ran Planner Agent, retrieval or external paths. Both TEMP nodes are disabled, original TEMP input code/route restored, and final post-cleanup snapshots are recorded.
- **Currency fallback audit:** historical Execution 2287 output from Load Business Profile did not contain a price_currency_unit key. Build Business Profile added تومان through the A001-only fallback. T-088 report says the fallback was explicitly approved for the pilot and Business_Config_Master was not written. Removing it now would regress the existing A001 pilot path; do not remove it until an authoritative config/schema change establishes the explicit field and value. The live Sheet was not read or changed during T-160.
- **Production entrypoint audit:** workflow search returned another candidate named bale_crm (ID AmF6qbmcUcx46BqE, inactive, triggerCount=1), but get_workflow_details was denied because that workflow is not available in MCP. It is not proven to call bale_crm 2. The target workflow itself has zero triggers, and no normal production entrypoint is verified.
- **T-160 report:** backups/bale_crm_2_t160_readonly_currency_and_entrypoint_audit_2026-10-13.json.
- **Safety:** no T-160 workflow mutation or execution; no live Sheets reads/writes, CRM/Qdrant I/O, external retrieval, outbound messages, publication or activation.
- **Next action (superseded by T-161):** the user clarified that `bale_crm` is a legacy workflow and out of scope. Do not request or enable MCP access to it; continue only on `bale_crm 2`. Keep the A001 currency fallback unchanged pending authoritative configuration evidence.

## Historical checkpoint — T-159 validator/parser edge repair and isolated branch tests (2026-10-13)

- The missing edge Request Validator → Parse Validator Output was added after a successful synthetic test. Execution 2452 passed direct_reply/casual_message; Execution 2453 passed planner/business_request through Parser, Merge2 and If.
- Only the single permanent connection was added. Final read-back found no node parameter changes, both TEMP nodes disabled and restored, permanent edge retained, workflow inactive/unpublished, and no live retrieval/integrations executed.
- Snapshots: backups/bale_crm_2_t159_validator_branch_pretest_2026-10-13.json; backups/bale_crm_2_t159_execution2452_precleanup_2026-10-13.json / backups/bale_crm_2_t159_execution2452_postcleanup_2026-10-13.json; backups/bale_crm_2_t159_validator_edge_postpatch_2026-10-13.json; backups/bale_crm_2_t159_planner_branch_pretest_2026-10-13.json; backups/bale_crm_2_t159_planner_branch_execution2453_precleanup_2026-10-13.json / backups/bale_crm_2_t159_planner_branch_execution2453_postcleanup_2026-10-13.json

## Historical checkpoint — T-157 / requested-field completeness and regressions (Executions 2446–2448, 2026-10-13)

- Execution 2446 passed all 15 missing-field assertions: absent `Instructor_Name` stayed unresolved, no name was invented, exact evidence was retained, Guard passed.
- T-157-R1 Execution 2447 answered workspace rate + course-session open seats with the correct field units and exact final evidence; Guard passed. Limitation: Strategy's top-level `evidence` was empty, although `sections_to_cover[].evidence_record_ids` was correct.
- T-157-R2 Execution 2448 preserved the T-142 partial/truncated contract through Writer/Guard. Limitation: Strategy `selected_product_ids` had one typo (`SYNTH-PROD-A4-R4`); sections/evidence/Writer/Guard used the correct ID.
- Post-cleanup workflow checkpoint: version `d35dcd1b-991d-46ce-bb3c-550d1a6f335c`, inactive/unpublished, 71 nodes, zero triggers, TEMP disabled/restored and Guard disconnected. Fresh n8n reads now fail intermittently; verify before further edits.
- Snapshots: `backups/bale_crm_2_t157_strategy_field_completeness_prepatch_2026-10-13.json`, `backups/bale_crm_2_t157_strategy_field_completeness_postpatch_pretest_2026-10-13.json`, `backups/bale_crm_2_t157_missing_field_execution2446_precleanup_2026-10-13.json`, `backups/bale_crm_2_t157_missing_field_execution2446_postcleanup_2026-10-13.json`, `backups/bale_crm_2_t157_mixed_domain_execution2447_postcleanup_2026-10-13.json`, `backups/bale_crm_2_t157_product_coverage_execution2448_postcleanup_2026-10-13.json`.

## Historical checkpoint — T-156 / generic missing-field baseline (Execution 2445, 2026-10-13)

- Before T-157, Writer correctly abstained from inventing an absent `Instructor_Name`, but Strategy incorrectly returned `answer_status=complete` with no unresolved request. Execution 2445 otherwise preserved the domain/record, used the exact evidence ID and passed Guard.
- T-157 added requested-field completeness handling in Strategy and fixed the status/unresolved-request contract. Snapshots: `backups/bale_crm_2_t156_course_session_missing_field_preflight_2026-10-13.json`, `backups/bale_crm_2_t156_course_session_execution2445_precleanup_2026-10-13.json`, `backups/bale_crm_2_t156_course_session_execution2445_postcleanup_2026-10-13.json`.


## Historical checkpoint — T-152 / generic field semantics and units (Executions 2439–2440, 2026-10-13)

- **Live workflow after cleanup:** `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `2d7cfb20-a458-45b1-9888-0a7a9ab9224f`, updatedAt `2026-10-13T05:44:11.619Z`, 71 nodes, inactive/unpublished, `activeVersionId=null`, `triggerCount=0`.
- **T-152 one-node change:** appended a generic field-semantics/unit rule only to `Response Writer Agent.options.systemMessage`. Field-specific units/measurement basis from `domain_catalog`, `data_dictionary`, `field_semantics` or domain definition take precedence over a general currency unit. No domain/field name is hardcoded in the rule; source/evidence identity remains required.
- **Workspace Execution 2439 — semantic-unit PASS:** the synthetic `workspace` record and business field definition reached Writer. Writer emitted `نرخ اجاره ساعتی اتاق جلسه آبی 250000 تومان در ساعت است.`; Guard accepted the `workspace / SYNTH-WS-R1 / Hourly_Rate` evidence, with no `evidence_id_not_found`. A test assertion initially failed only because it expected `250,000` punctuation while the model output `250000`; the snapshot assertion was corrected to accept both formats. The full configured unit `تومان در ساعت` was present.
- **T-152-R / Execution 2440 product regression — PASS WITH LIMITATIONS:** partial/truncated metadata remained (6 matching / 5 included / 1 omitted), CRM asked no unrelated question, Product Evidence and Strategy carried `incomplete_coverage`/partial, and Guard disclosed incomplete coverage and used `review_required`. However, Writer produced an incorrect record ID `SYNTH-PROD-A5-R5` instead of the supported `SYNTH-PROD-A3-R5`; Guard correctly rejected that ID with `evidence_id_not_found`. The omitted R6 record was not invented. This is a Writer evidence-copying failure, not a Guard failure.
- **Cleanup/read-back PASS:** TEMP nodes disabled, original input code and route to `Identify Business` restored, Response Guard disconnected; inactive/unpublished, 71 nodes, zero triggers. No live retrieval/Sheets/CRM/Qdrant I/O or outbound messages. Legacy `DISCONNECTED_NODE` warnings untouched.
- **Next T-153:** one-node generic Writer evidence-integrity rule: copy record IDs and field names exactly from Strategy/source evidence; never synthesize, normalize or regenerate IDs from names. Test workspace and T-142 regression. Preserve field-semantics rule; do not change Guard in this step.
- **Snapshots:** `backups/bale_crm_2_t152_writer_field_semantics_prepatch_2026-10-13.json`, `backups/bale_crm_2_t152_writer_field_semantics_postpatch_pretest_2026-10-13.json`, `backups/bale_crm_2_t152_workspace_execution2439_precleanup_2026-10-13.json`, `backups/bale_crm_2_t152_product_regression_preflight_2026-10-13.json`, `backups/bale_crm_2_t152_product_regression_execution2440_precleanup_2026-10-13.json`, `backups/bale_crm_2_t152_product_regression_execution2440_postcleanup_2026-10-13.json`.

## Historical checkpoint — T-151 / generic Guard evidence-ID validation (Executions 2437–2438, 2026-10-13)

- Guard now validates IDs in generic domain records using business-configured primary-key metadata or a generic `_ID`/ending-`id` convention. Workspace evidence was accepted and Guard returned passed; writer omitted `در ساعت` at this stage. T-142 regression kept coverage partial/disclosed and review_required; Writer's diagnostic array was inconsistently missing `incomplete_coverage` in one run.
- Snapshots: `backups/bale_crm_2_t151_generic_guard_evidence_ids_prepatch_2026-10-13.json`, `backups/bale_crm_2_t151_generic_guard_evidence_ids_postpatch_pretest_2026-10-13.json`, `backups/bale_crm_2_t151_workspace_execution2437_precleanup_2026-10-13.json`, `backups/bale_crm_2_t151_workspace_execution2437_postcleanup_2026-10-13.json`, `backups/bale_crm_2_t151_product_regression_preflight_2026-10-13.json`, `backups/bale_crm_2_t151_product_regression_execution2438_precleanup_2026-10-13.json`, `backups/bale_crm_2_t151_product_regression_execution2438_postcleanup_2026-10-13.json`.

## Historical checkpoint — T-150 / generic Writer handoff (Executions 2435–2436, 2026-10-13)

- Writer Context forwarded generic source records/field definitions; on the workspace fixture, Writer produced the correct per-hour rate but Guard initially rejected the domain ID. T-151 fixed generic ID validation. T-142 regression passed 11/11 checks.
- Snapshots are listed in `backups/bale_crm_2_t150_*` and SESSION_LOG.md.

## Historical checkpoint — T-149 / generic planning data contract (Executions 2433–2434, 2026-10-13)

- Planning context v0.2.0 carries `source_data/generic-source-data/1.0.0`. Strategy selected workspace record/field; Writer initially lacked generic source data. T-150 fixed this handoff; T-149-R product regression passed 12/12 checks.

## Historical checkpoint — T-148 / generic answer-context adapter (Executions 2431–2432, 2026-10-13)

- Build Answer Context dynamically preserved requested-domain records/coverage and business field metadata; workspace adapter check passed. Product regression passed with limitations (12/13 checks).

## Historical checkpoint — T-147 / new-domain baseline FAIL (Execution 2430, 2026-10-13)

- Original context adapter dropped synthetic `workspace` domain, its `Hourly_Rate=250000` record and `domain_catalog` definition. T-148 repaired adapter loss; downstream typed evidence remained.

## Historical checkpoint — T-146 / read-only genericity audit (2026-10-13)

- Fixed domains/fields and Product/Service-only branches existed across context, evidence agents, planning, Strategy, Writer Context and Guard. Snapshot: `backups/bale_crm_2_t146_business_agnosticity_readonly_audit_2026-10-13.json`.

## Historical checkpoint — T-145 / incomplete source coverage (Execution 2429, 2026-10-13)

- Strategy correctly emits `partial` and `incomplete_coverage` for truncated evidence; 10/10 targeted assertions passed.

## Historical checkpoint — T-144 / CRM question suppression (Execution 2428, 2026-10-13)

- CRM returns `ask_now=null` and `resolved_questions=[]` when a direct factual lookup is partial/truncated.

## Historical checkpoint — T-143 / Execution 2427 (2026-10-13)

- **Live workflow:** `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `8ed62fa0-0641-48c9-af91-cbe1eeed004b`, updatedAt `2026-10-13T04:14:22.835Z`, 71 nodes, inactive/unpublished, `activeVersionId=null`, `triggerCount=0`.
- **T-143 Product Evidence contract — PASS for the targeted patch.** Execution 2427 preserved `result_count=6`, `included_count=5`, `truncated=true`, and `retrieval_status=partial`; it emitted the explicit limitation `5 of 6 matching records were supplied; 1 record omitted` and `reason_codes=["incomplete_coverage"]`. No candidate, price, brand or other fact was invented for the omitted record.
- **End-to-end answer contract — FAIL.** CRM Question Prioritizer still asked an unrelated brand question; Response Strategy marked the answer `complete` despite incomplete Product Evidence coverage. Writer and Guard disclosed incomplete results, but still left `price` covered with no unresolved request; Guard ended at `review_required`.
- Execution 2426 first stopped at Customer State & Style Analyst with a Groq HTTPS/TLS connection error before Product Evidence; no prompt conclusion was drawn from that attempt. The unchanged fixture then completed on Execution 2427 through Response Guard. No Sheets/CRM/Qdrant read/write or outbound-message node ran.
- **Cleanup/read-back PASS:** TEMP nodes disabled; original TEMP Input code and route to `Identify Business` restored; Response Guard disconnected; workflow remains inactive/unpublished; 71 nodes; T-137/T-140 CRM rules and T-139/T-143 Product Evidence rules retained. Legacy `DISCONNECTED_NODE` warnings left unchanged.
- **Historical next action (superseded):** T-144 later passed for CRM question suppression; T-158 completed the targeted Strategy ledger suite. T-159 repaired the validator/parser branch; T-160 recorded that production entrypoint visibility is blocked.
- **Snapshots:** `backups/bale_crm_2_t143_retry_preflight_2026-10-13.json`, `backups/bale_crm_2_t143_retry2_preflight_2026-10-13.json`, `backups/bale_crm_2_t143_execution2426_agent_error_precleanup_2026-10-13.json`, `backups/bale_crm_2_t143_execution2427_result_precleanup_2026-10-13.json`, and `backups/bale_crm_2_t143_execution2427_postcleanup_2026-10-13.json`.

## Historical checkpoint — T-143 initial attempt blocked before start (2026-10-12)

- **Live workflow:** `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `bad3f627-79ec-4d46-bac1-99870a143545`, updatedAt `2026-10-12T17:48:41.922Z`, 71 nodes, inactive/unpublished, triggerCount=0. Cleanup read-back: both TEMP nodes disabled, original code and route to Identify Business restored, Response Guard disconnected. T-137/T-140 CRM rules and T-139/T-143 Product Evidence rules persist.
- **T-142 / Execution 2425 — PASS WITH LIMITATIONS for coverage signaling; FAIL for full answer contract.** Synthetic product retrieval declared six matching IDs but passed five distinct rows (all visible `Price=89000`), `result_count=6`, `included_count=5`, `truncated=true`, `omitted_count=1`, `retrieval_status=partial`. Product Evidence preserved the coverage object but returned `limitations=[]` and `reason_codes=[]`; CRM asked an irrelevant brand question; Strategy/Writer marked complete and price covered. Guard added an incomplete-results disclosure and returned `answer_status=clarification_required`, `guard.status=review_required`. No price was invented for the omitted row.
- T-142 snapshots: `backups/bale_crm_2_t142_truncation_coverage_preflight_2026-10-12.json`, `backups/bale_crm_2_t142_execution2425_postcleanup_2026-10-12.json` (read back and JSON-validated).

- **T-143 — BLOCKED (no execution ID).** Product Evidence Analyst now has an `INCOMPLETE COVERAGE / TRUNCATION RULE` requiring an explicit limitation and `incomplete_coverage` reason code on partial/truncated results. The manual execution tool call was blocked before an execution ID was returned, so no T-143 result is claimed. Snapshots: `backups/bale_crm_2_t143_product_evidence_prepatch_2026-10-12.json`, `backups/bale_crm_2_t143_product_evidence_postpatch_pretest_2026-10-12.json`, and `backups/bale_crm_2_t143_execution_blocked_postcleanup_2026-10-12.json`.
- **T-141 / Execution 2424 — PASS, 12/12 checks.** Replayed the stored T-134 single-record fixture without any prompt/node changes: one `SYNTH-PROD-A3` row, Price=89000, complete/success product retrieval, currency تومان, no open customer questions. CRM `ask_now=null`, `resolved_questions=[]`; Product Evidence had no conflict code; Strategy/Writer returned «قیمت دفتر طراحی A3 برابر با 89000 تومان است.» as `complete`, `covered_requests=["price"]`, unresolved empty; Guard passed and `crm_updates.resolved_questions=[]`. This confirms the CRM and conflict-rule patches did not regress the ordinary single-record price path.
- T-141 snapshots: `backups/bale_crm_2_t141_single_record_price_preflight_2026-10-12.json` and `backups/bale_crm_2_t141_execution2424_postcleanup_2026-10-12.json` (post-cleanup JSON read-back passed).
- **T-140 / Execution 2423 — PASS, 11/11 checks.** Only `CRM Question Prioritizer.options.systemMessage` changed; exact T-138 conflicting-price fixture replayed with `customer.context.open_questions=[]`. CRM returned `ask_now=null` and `resolved_questions=[]`; Product Evidence retained `requested_field_conflict` and both Price values; Strategy/Writer left the price unresolved with `answer_status=partial` and `covered_requests=[]`; Guard `crm_updates.resolved_questions=[]`. No brand question, no false CRM resolution, no external retrieval/CRM write/send node.
- T-140 snapshots: `backups/bale_crm_2_t140_crm_question_prioritizer_prepatch_2026-10-12.json`, `backups/bale_crm_2_t140_postpatch_pretest_2026-10-12.json`, and `backups/bale_crm_2_t140_execution2423_postcleanup_2026-10-12.json` (post-cleanup JSON read-back passed).
- **T-139 / Execution 2422 — PASS WITH LIMITATIONS.** Only `Product Evidence Analyst.options.systemMessage` was patched and the exact T-138 envelope replayed (Price=89000 vs 92000, distinct IDs, same requested name, successful retrieval, no brand preference). Product Evidence preserved both IDs/values, set a specific `limitations` entry and `reason_codes=["requested_field_conflict"]`, keeping `retrieval_status="success"`. Strategy marked price unresolved and Writer/Guard returned a partial response explaining the conflict without marking price covered. However, CRM Question Prioritizer still emitted `resolved_questions=[{field_key:"price",answer_value:"89000"...}]`; Guard carried this stale value into `crm_updates.resolved_questions` while reporting `passed`. No CRM write occurred. This cross-agent CRM-update contract defect remains open.
- T-139 snapshots: `backups/bale_crm_2_t139_product_evidence_prepatch_2026-10-12.json`, `backups/bale_crm_2_t139_postpatch_pretest_2026-10-12.json`, and `backups/bale_crm_2_t139_execution2422_postcleanup_2026-10-12.json` (post-cleanup JSON read-back passed).
- **T-138 / Execution 2421 — FAIL for conflict handling.** With the T-137 prompt override active, the two distinct-ID candidates had the same name but Price=89000 vs 92000, Brand=null and explicit no-brand preference. CRM correctly returned `ask_now=null`; however, it recorded `resolved_questions=[{field_key:"price",answer_value:"89000",source:"source_records"}]`. Product Evidence emitted both values with `limitations=[]` and `reason_codes=[]`; Strategy marked complete/no unresolved; Writer/Guard returned «89,000 تومان یا 92,000 تومان» as a complete answer and Guard `passed`. No price was invented, but the requested field conflict was not represented and the response contract incorrectly treated it as covered.
- T-138 snapshots: `backups/bale_crm_2_t138_conflicting_prices_preflight_2026-10-12.json` and `backups/bale_crm_2_t138_execution2421_postcleanup_2026-10-12.json` (post-cleanup snapshot re-read and JSON-validated).
- **T-137 / Execution 2420 — PASS, 10/10 acceptance checks.** Applied one change only: appended a strict override to `CRM Question Prioritizer.options.systemMessage`, then replayed the exact T-136 synthetic envelope unchanged (two same-name candidates, IDs `SYNTH-PROD-A3` and `SYNTH-PROD-A3-B`, both `Price=89000`, `Brand=null`, explicit no-brand preference, complete retrieval). CRM returned `ask_now=null`; Strategy chose `answer` with `ask_question=null`; Writer/Guard answered `قیمت دفتر طراحی A3 برابر با 89000 تومان است.` with `covered_requests=["price"]`, no unresolved fields, no brand question, Guard `passed`. Product Evidence still reported `Size not supplied in the product record`, but it did not block the requested Price. No external retrieval or send nodes executed.
- T-137 snapshots: `backups/bale_crm_2_t137_crm_question_prioritizer_prepatch_2026-10-12.json`, `backups/bale_crm_2_t137_postpatch_pretest_2026-10-12.json`, and `backups/bale_crm_2_t137_execution2420_postcleanup_2026-10-12.json` (post-cleanup snapshot reread and JSON-validated).
- **T-136 / Execution 2419 — FAIL.** Two same-name candidates had distinct IDs (`SYNTH-PROD-A3`, `SYNTH-PROD-A3-B`), both Price=89000, Brand=null, successful/complete retrieval, and explicit no-brand preference. CRM Question Prioritizer asked brand with `reason_codes=["disambiguation_needed"]`; Product Evidence listed both source facts but no limitations/reason codes. Strategy set `objective=clarify`, Writer returned only the brand question and `unresolved_requests=["price"]`; Guard reported `passed` despite `evidence.fields=[]` and the raw unresolved key. This shows the defect is not specific to duplicate IDs or contradictory prices: the multi-candidate path suppresses an answerable factual price.
- T-136 snapshots: `backups/bale_crm_2_t136_distinct_product_ids_preflight_2026-10-12.json` and `backups/bale_crm_2_t136_execution2419_postcleanup_2026-10-12.json` (re-read and JSON-validated).
- **T-135 / Execution 2418 — FAIL for question suppression.** Replayed T-133-R1 with the same two duplicate-identity product rows, both `Price=89000`, `Inventory=4`, `Brand=null`, successful/complete retrieval, and explicit no-brand preference. Only the second row's Price changed (92000→89000). CRM Question Prioritizer still asked which brand the customer prefers; Product Evidence still returned `limitations=[]` / `reason_codes=[]`; Strategy carried the question; Writer supplied the grounded 89000 price plus the unrelated question; Guard changed status to `clarification_required` but still reported `passed`. The price itself remained source-backed and no extra amount was invented.
- T-135 snapshots: `backups/bale_crm_2_t135_consistent_duplicate_price_preflight_2026-10-12.json` and `backups/bale_crm_2_t135_execution2418_postcleanup_2026-10-12.json` (re-read, valid JSON).
- **T-129 / Execution 2410 — PASS, 11 checks.** Correct per-product price attribution and no duplicate generic `product_price` when an item-specific missing-price request already represents the missing row.
- **T-133 / Execution 2415 — FAIL; controlled retest T-133-R1 / Execution 2416 — FAIL.** Synthetic Product_ID `SYNTH-PROD-A3` had two returned source rows with Prices 89000 and 92000 and no precedence metadata. Product Evidence emitted both candidates but `limitations=[]` and `reason_codes=[]`; Strategy marked the price request `complete` with `unresolved_requests=[]`, while CRM Question Prioritizer asked about brand. In the controlled retest, only `customer.context.preferences.brand_preference` changed to “none”; the same brand question persisted. Writer/Guard returned only the unrelated brand question; in 2416, unresolved was raw `price`, and Guard still reported `passed`. No price was invented, but the conflict was not represented and the price request was not answered.
- T-133 snapshots: `backups/bale_crm_2_t133_conflicting_price_preflight_2026-10-12.json`, `backups/bale_crm_2_t133_execution2415_postcleanup_2026-10-12.json`, `backups/bale_crm_2_t133_control_r1_preflight_2026-10-12.json`, `backups/bale_crm_2_t133_control_r1_execution2416_postcleanup_2026-10-12.json`.
- **T-134 / Execution 2417 — PASS, 7/7 checks.** One synthetic source row (`SYNTH-PROD-A3`, `Price=89000`, `Inventory=4`, configured unit تومان), product retrieval `success`/complete, direct request «قیمت دفتر طراحی A3 چنده؟», customer preferences contained language only and no brand preference. CRM Question Prioritizer returned `ask_now=null`; Strategy had no question and marked complete; Writer/Guard replied «قیمت دفتر طراحی A3 89,000 تومان است.»; `covered_requests=["price"]`, unresolved empty, Guard `passed`. No real retrieval or send nodes executed; no prompts/nodes were patched.
- T-134 snapshots: `backups/bale_crm_2_t134_preflight_2026-10-12.json` and `backups/bale_crm_2_t134_execution2417_postcleanup_2026-10-12.json` (the latter re-read and JSON-validated; safety checks all true).
- **T-130-SP / Execution 2414 — PASS, 9/9 checks.** Stored synthetic T-120 single-product case: retrieval `partial`, one matching `SYNTH-PROD-A3` record with `Price=null`. Writer marked the truthful no-price reply `complete` and `price_inquiry` covered; Guard correctly normalized to `unable_to_verify`, `covered_requests=[]`, one standard unresolved `product_price`, and `guard.status=review_required`. No amount/currency was invented; no unrelated question; T-129 item-specific branch did not activate. Only answer-layer nodes ran.
- Snapshots: `backups/bale_crm_2_t129_postcleanup_verified_preT130_2026-10-12.json` (verified pretest baseline) and `backups/bale_crm_2_t130_sp_execution2414_postcleanup_2026-10-12.json` (verified post-cleanup state).
- **T-130 / Execution 2412 — PASS, 13 checks after Guard correction.** Two products with complementary missing Price/Inventory fields: known notebook price and pen inventory remained correctly attributed; only notebook Inventory and pen Price remained unresolved; no generic price/availability duplicates.
- **T-131 / Execution 2413 — PASS, 11 checks.** Exact model G2 had Price=null; similar but distinct G2 Pro had Price=45000. Answer did not assign G2 Pro's price to G2; it explicitly labeled the similar variant's price. Exact G2 price remained unresolved.
- **T-132 — READ-ONLY STRUCTURAL AUDIT; HIGH-SEVERITY DISCONNECTION FOUND.** `Request Validator` has inbound connections but no outgoing edge. `Parse Validator Output` has no incoming edge but feeds `Merge2` input 1. Parser code reads `$input.first().json.output` and validates Request Validator's action/reason. `Merge2` is `combineByPosition`, input 0 from `Merge1`, input 1 from the disconnected parser. The current graph cannot deliver the validator result to the parser, so the validation decision/merge path is likely broken. This is a confirmed graph disconnection; impact on full execution is strongly indicated but not yet live-tested end-to-end.
- **Historical repair candidate (not applied at the T-132 checkpoint; resolved in T-159):** one main connection `Request Validator` → `Parse Validator Output`. T-159 added this single edge after the synthetic branch test passed. Execution 2452 passed direct_reply/casual_message; Execution 2453 passed planner/business_request through Parser, Merge2 and If, with downstream Planner/retrieval paths isolated. Final read-back confirmed one permanent edge added, no node parameter changes, workflow inactive/unpublished, and TEMP cleanup. Full planner/retrieval end-to-end and a production entrypoint remain unverified.
- **Other structural notes:** `Edit Fields` has no inbound connection and contains a hard-coded test message; it appears to be a legacy/manual test source but is not classified conclusively. The only trigger node in this workflow is the disabled TEMP Caller Test Trigger; no normal webhook/chat/execute-workflow trigger was found. The workflow is not verified as independently triggerable/production-ready. Do not delete/reconnect these nodes blindly.
- T-132 evidence snapshot: `backups/bale_crm_2_t132_graph_audit_2026-10-12.json`. T-131 snapshots: `backups/bale_crm_2_t131_preflight_2026-10-12.json`, `backups/bale_crm_2_t131_execution2413_precleanup_2026-10-12.json`, `backups/bale_crm_2_t131_patch_postcleanup_2026-10-12.json`.
- **Architecture status (historical checkpoint, superseded):** not proven complete or insufficient. T-130-SP passed the single-product missing-price Guard regression; T-133 exposed CRM question and price-conflict defects. T-144/T-140 later addressed the CRM suppression criterion, T-139 added conflict evidence handling, T-158 tested Strategy ledger contracts, and T-159 repaired the validator/parser disconnection. Do not infer that six agents are inherently insufficient; full planner/retrieval and production entrypoint remain unverified.
- **Historical next action:** T-143 was verified by Execution 2427; T-144 later corrected CRM question suppression. See the latest checkpoint for the current T-145 step.
## USER DIRECTION OVERRIDE — answer system first; defer message sending and Sheets

- Finish validating the answer-generation system in `bale_crm 2` before resuming sender work. Do not inspect, enable, connect, or test a sender path now.
- Leave Google Sheets/Qdrant data and configuration untouched; no CRM writeback. Use synthetic answer-layer envelopes for focused tests.
- Current workflow state after T-143 blocked-attempt cleanup: version `bad3f627-79ec-4d46-bac1-99870a143545`, updatedAt `2026-10-12T17:48:41.922Z`; inactive/unpublished, 71 nodes, zero triggers; TEMP nodes disabled, original code/route restored, Response Guard disconnected; T-137/T-140 CRM overrides and T-139 Product Evidence conflict rule remain live.
- Latest results: T-124 disclosure refinement PASS; T-125 revealed a prompt-level unnecessary-question defect; T-126 full-retrieval control confirmed the trigger condition; T-127 passed after adding a service factual-query rule to CRM Question Prioritizer.
- Do not claim full coverage or assume six agents are sufficient. Distinguish prompt/node/data-contract/orchestration defects from a demonstrated architectural limitation.
- Follow `N8N_TOOL_OUTPUT_EFFICIENCY.md`: selected fields only, bounded execution output and compact read-back.

## T-096 result — Execution 2359 — PASS WITH LIMITATIONS (2026-10-11T20:51:39.538Z UTC)

- **Covered gap:** Answer System Design v0.5 acceptance matrix item 6, mixed product+service request with product retrieval success and required service retrieval error. T-095's fully successful mixed-domain baseline was reused as prior evidence, not rerun.
- **Execution 2359:** success; last node Response Guard. Static synthetic `retrieval-aggregation/1.0.0` envelope went directly to Build Answer Context. No live Sheets/CRM/Qdrant retrieval or writes.
- **Expected behavior observed:** Product_ID 1016 and source-backed price 3,200,000 تومان / inventory 5 were preserved. Service Evidence correctly remained `error` with zero candidates; Strategy and Writer marked the combined answer partial, retained unresolved service cost, and did not invent a service price or turn error into empty/unavailable. Guard disclosed service retrieval error, kept only evidence ID 1016, and set `review_required` for incomplete required retrieval.
- **Minor note:** Guard's generic disclosure also mentions booking/availability although the synthetic question asked only about service cost. No fabricated fact resulted; consider only in a separate targeted criterion if response specificity warrants it.
- **Cleanup LIVE-VERIFIED:** current version `2721a81f-863c-4688-aeb2-b7fa6e560b05`, updatedAt `2026-10-11T20:51:39.538Z`, 71 nodes, `active=false`, `activeVersionId=null`, `triggerCount=0`. Both TEMP Caller nodes disabled; input code restored to its original service-only message; TEMP input -> Identify Business restored; Response Guard remains disconnected from any send path. No publish/activation, message send, or business-data I/O/writes.
- Backup: `backups/bale_crm_2_t096_preflight_2026-10-11.json` (limited snapshot; not a full workflow export).
- Next test candidate, not yet run: **T-097**, follow-up «قیمتش؟» with explicit synthetic recent-turn reference. This is an answer-layer coverage gap distinct from T-080's query-builder test. Continue one controlled scenario per turn; never publish/send or touch Sheets in this phase.


## Historical summary — T-102 to T-118 Answer System acceptance; superseded by T-120 checkpoint

- T-102 / 2369 — diagnostic FAIL: unpunctuated product question caused an unnecessary store question and false missing-inventory issue.
- T-103 / 2370 — diagnostic FAIL: unnecessary brand clarification.
- T-104 / 2371 — PASS for tested unpunctuated Persian product request after source-fact/conjunction handling.
- T-105 / 2372 — PASS WITH LIMITATION: greeting classified direct_reply/casual_message; Request Validator output is disconnected, so no downstream reply was delivered.
- T-106 / 2373 — diagnostic FAIL for optional brand/package questions; T-106 / 2374 — PASS after factual-query policy.
- T-107 / 2375 — PASS service cost+duration with request-specific record selection.
- T-108 / 2376 — diagnostic wrong complete status; T-108 / 2377 — PASS after missing-duration Guard correction.
- T-109 / 2378 — PASS positive service availability without booking intent.
- T-110 / 2380–2382 — diagnostic Guard failures; T-110 / 2383 — PASS negative availability attribution; T-111 / 2384 — PASS positive control.
- T-112 / 2385 — PASS adversarial unsupported availability claim removed; Guard synthesized truthful missing-field disclosure and avoided a greeting fallback.
- T-113 / 2386 failed due to candidate-price leakage; 2387 duplicated/dangling clarification; 2388 passed with a single question and no candidate prices.
- T-114 / 2389 — PASS generic retail product request for A4 drawing notebook price/inventory, no automotive assumptions.
- T-115 / 2390 — runtime success but response-quality issue: empty lookup wrongly described as unavailable and asked an unnecessary brand question.
- **T-116 / 2394 — PASS.** For product status `empty` and zero records, CRM `ask_now=null`, Strategy set `unable_to_verify` with unresolved `product_availability`, Writer did not claim out-of-stock, and Guard forced exactly one no-match disclosure: «در نتایج فعلی کالایی با این مشخصات پیدا نشد؛ این نتیجه به‌تنهایی به معنی ناموجود بودن کالا در انبار نیست.» No follow-up question or duplicate caveat; Guard review_required.
- **T-117 / 2395 → 2396 — PASS after targeted Guard fix.** Execution 2395 is retained as a quality failure; 2396 passed required retrieval-error disclosure, unresolved-request handling and Guard review.
- **T-118 / 2397 — PASS.** Required product retrieval `missing_result`, zero candidates; truthful uncertainty disclosure, no out-of-stock/no-match assertion, no irrelevant brand question, `covered_requests=[]`, unresolved `product_availability`, Guard `review_required`.
- Current no-match safeguards: CRM/Strategy prohibit questions for product-only empty results; Guard suppresses all current questions, canonicalizes the final reply, clears covered_requests and preserves the unresolved product request.
- **Cleanup LIVE-VERIFIED:** workflow `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `6320cbd8-eab2-4424-aa33-6b592e615675`, updatedAt `2026-10-12T11:22:48.272Z`, 71 nodes, inactive/unpublished; TEMP callers disabled, original route restored, Response Guard disconnected.
- T-116 snapshots: pre-patch `backups/bale_crm_2_t116_canonical_empty_result_prepatch_2026-10-12.json` (commit `23136cfbc7ab27180a42af2646cb804db2042db3`); post-patch/pretest `backups/bale_crm_2_t116_canonical_empty_result_postpatch_pretest_2026-10-12.json` (commit `0c0057725a10ff6e4934958b1a1f300492303722`); pre-cleanup accepted run `backups/bale_crm_2_t116_execution2394_precleanup_2026-10-12.json` (commit `a0f999ffd36333f8a2f2901bbebf74d3518f887b`).
- **Next:** verify error-versus-empty language in T-117. Answer System remains incomplete; Product Indexer, Google Sheets and sender workflow remain out of scope.

## Latest continuation — Groq exact-model smoke passed; send-path access is next (2026-10-11T20:19:34.445Z UTC)

- Execution 2358: synthetic smoke passed with Customer State branch temporarily set to `openai/gpt-oss-120b`, matching main workflow. All six branches returned `OK`; no Sheets or message path. Original 20B model was restored and read back; smoke workflow is inactive/unpublished, 14 nodes.
- Execution 2357 remains T-095 PASS WITH LIMITATIONS: mocked mixed-domain response path reached Response Guard; evidence IDs, coverage, configured تومان prices, no immediate CRM question, and Guard passed.
- Main workflow live-confirmed after cleanup: `bale_crm 2`, version `c5edfa2b-384f-4408-aa6e-3a336dc938d5`, 71 nodes, inactive/unpublished, TEMP caller nodes disabled, Response Guard disconnected.
- User scope: do not touch Sheets until response and send paths have been tested. Existing `bale_crm` sender workflow (ID `AmF6qbmcUcx46BqE`) is inaccessible via MCP (`availableInMCP=false`). Next step: user enables MCP access on its workflow card/settings without activating/publishing, then inspect actual sender and test with mock/test destination. No guessed endpoints and no real messages.


## Latest state — T-095 answer-path projection regression passed with limitations (2026-10-11T20:14:56.959Z UTC)

- User scope: Google Sheets remain untouched until answer-path and message-send-path tests are complete.
- Execution 2355: isolated Groq synthetic precheck passed; all six branches returned `OK`. The Customer State smoke branch uses 20B while the main Customer State node is configured for 120B; prior main error was a TLS/network disconnect before secure connection, not an explicit authentication response.
- Execution 2356 was a test-harness error because it bypassed `Build Answer Context`. This attempt was not accepted and the temporary route was restored before revising the harness.
- Execution 2357 — **PASS WITH LIMITATIONS** for T-095 mocked mixed-domain answer-path projection: saved Retrieval Aggregation output from successful run 2321 was passed to `Build Answer Context`, so no live Sheets, CRM or Qdrant lookup ran. Real agents, strategy, writer and Guard all completed. Product record 1016 / complete 1-of-1; services 2001 and 2002 / complete 2-of-2; configured currency remained تومان; answer_status=complete; no unresolved requests; `ask_now=null`; battery-brand question was deferred; Guard status=passed. Product CURRENT REQUEST retained message and requested_domains but only the product task; serialized request decreased from 865 to 442 characters (character proxy, not token count).
- **Post-test live read-back:** workflow `bale_crm 2` ID `5JoiNHqrA5YFLnYS`, versionId `c5edfa2b-384f-4408-aa6e-3a336dc938d5`, 71 nodes, inactive/unpublished, activeVersionId=null, triggerCount=0. TEMP Caller Test Trigger/Input both disabled; input code restored to service-only request; original connection to Identify Business restored. Response Guard has no outgoing/send connection. No messages sent and no Sheet/business-data writes.
- Next: enable MCP access on the existing `bale_crm` workflow (without activating/publishing), inspect its actual sender, and test with a mock/test destination. Only revisit Sheets after the send-path test.

## Outbound-send path blocker — 2026-10-11T20:17:08.114Z UTC

- `bale_crm 2` (the tested answer workflow) has no send node and `Response Guard` has no outgoing connection. Keep it inactive/unpublished.
- Existing `bale_crm` workflow ID `AmF6qbmcUcx46BqE` is listed but `availableInMCP=false`; its detail-read was rejected until MCP access is enabled on its workflow card/settings. It remains inactive; no activation/publish action was made.
- No native Bale send node appeared in node search; generic HTTP Request is available, but no endpoint or credential is known safely. No messages sent.
- Next required step: user enables MCP access on the existing `bale_crm` workflow (without publishing/activating); then inspect the existing sender and conduct a mock/test-destination send test. Google Sheets remain deferred.

## Historical checkpoint before executions 2355/2357 — 2026-10-11T18:39:54.117Z UTC

- **LIVE_VERIFIED:** Product Evidence Analyst CURRENT REQUEST projection remains applied. Main workflow `bale_crm 2` (ID `5JoiNHqrA5YFLnYS`) has current versionId `9e1a96dd-7c17-4ccf-8f6b-9ebfa791ff09`; it remains inactive/unpublished (`active=false`, `activeVersionId=null`, `triggerCount=0`), with 71 nodes.
- **EXECUTION_VERIFIED — Execution 2349:** `error`, `2026-10-11T17:42:36.316Z`–`2026-10-11T17:43:58.834Z`; `Groq - Customer State [GPT-OSS-120B]` / `Customer State & Style Analyst` failed with `Connection error.` before Product Evidence Analyst or Response Guard.
- **EXECUTION_VERIFIED — Execution 2354:** `error`, `2026-10-11T18:36:00.819Z`–`2026-10-11T18:36:28.842Z`; `Load Business Profile` failed with `The connection to the server was closed unexpectedly, perhaps it is offline.` before Product Evidence Analyst or Response Guard.
- **OFFLINE STRUCTURAL CHECK:** existing `Build Answer Context` input from Execution 2349 had two request tasks (product + service). Applying the exact projection logic to that saved payload retains `message`, `requested_domains=["product","service"]`, and one product task (domain/role/type/mission/filters), omitting the service task. Serialized request projection decreased from 798 to 386 characters. This is an offline evaluation of existing data, not an invocation of Product Evidence Analyst and not a regression PASS.
- **Credential diagnosis limit:** a read-only credential inventory found Google Sheets and Groq credential records, but the workflow details do not expose a reliable mapping from these nodes to exact credential IDs, and the tools available here do not confirm credential authentication/connectivity. No credentials were modified.
- **Result:** T-095 remains **BLOCKED/INCONCLUSIVE** — there is evidence the expression performs the intended structural projection, but no successful live run reached Product Evidence Analyst or Response Guard. Do not call it PASS/FAIL and do not start a third workflow execution before independently verifying the upstream connections.
- **LIVE_VERIFIED restoration:** TEMP Caller Test Trigger and TEMP Caller Test Input are both `disabled=true`; TEMP input is restored to the service-only request `تعویض روغن موتور برای پژو 206`. Response Guard has no outgoing connection. Workflow inactive/unpublished.
- **Next:** use the n8n UI to verify the exact Google Sheets credential used by Load Business Profile and Groq credential used by Customer State are correctly attached and healthy; do not change credentials blindly. Once both upstream connections are confirmed stable, resume the same T-095 scenario once and check the live Product Evidence output.
- No activation, outbound message, or deliberate CRM/Google Sheets/Qdrant write occurred as part of this audit.
> نقطهٔ ادامهٔ مشترک برای هر چت. این checkpoint وضعیت را تا آخرین read-back تأییدشده نشان می‌دهد و وضعیت پس از timeout را قطعی جلوه نمی‌دهد.

- Last update: 2026-10-11T17:44:13.823Z UTC.
- Canonical repo: https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory
- Phase: **T-091/T-092 exact-code source gap and Guard behavior are closed within source limits; T-093/T-094 regressions passed. T-095 role-specific input audit has a concrete projection redundancy, but the last n8n update outcome needs live read-back before testing.**
- Closed exact-code source result: Google Sheet `product` has 20 rows and only headers `Product_ID, Name, Category, Price, Inventory, Brand, Car, Description`. Product_ID 1016 is “باتری 55 آمپر”, Price=3200000, Inventory=5, Brand=سپاهان, Car=پژو 206, Description=“باتری 55 آمپر مناسب پژو 206”. No SKU/Product_Code/Model_Code source field exists.
- Exact-code response regression: Execution 2346 accepted. P-206-55 was not attributed to Product_ID 1016; similar candidate was labeled separately; price and inventory appear once; response stays `partial/review_required`.
- Latest mixed-domain baseline for T-095: Execution 2321 succeeded through Response Guard (2026-10-11T16:23:21.353Z–16:25:09.089Z). All six Answer System agents and Guard succeeded.
- T-095 audit report: `backups/bale_crm_2_t095_projection_audit_2026-10-11.json`. Baseline sizes are character-count proxies, not actual token use: Customer State 5,142 combined; CRM Question Prioritizer 6,096; Product Evidence 4,548; Service Evidence 4,828; Response Strategy 8,124; Response Writer 10,959.
- Concrete redundancy: Product Evidence Analyst and Service Evidence Analyst both receive all task details from the entire request object, including the opposite domain's task. Planned first change: narrow only Product Evidence Analyst's CURRENT REQUEST projection to current message + requested domains + product tasks (domain/role/type/mission/filters). Product status/records/customer preferences and the system prompt must stay unchanged.
- Pre-change sanitized snapshot committed: `backups/bale_crm_2_t095_pre_product_evidence_projection_2026-10-11.json`, commit `6e0c69d693a710f6bb7849ce26e12b62ec8658da`, captured from workflow version `629926f7-2822-44bf-8270-9d2f4c8b0730`.
- **Unconfirmed live-operation state:** the tool call attempting the one-field Product Evidence prompt update timed out before returning its validation/update/read-back result. Subsequent read-only n8n calls returned connection failure. Therefore the exact current workflow version and whether that one property changed are **not currently verified after the attempt**. No post-attempt test was started. Do not assume success or retry the write until read-back is available.
- Last confirmed pre-attempt live state: main workflow `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`, versionId `629926f7-2822-44bf-8270-9d2f4c8b0730`, 71 nodes, inactive/unpublished, no production triggers, TEMP caller nodes disabled, Response Guard disconnected.
- Immediate next action: reconnect to n8n, read current version and Product Evidence Analyst text, compare against the pre-change snapshot, then either validate/apply the single projection change if unchanged or verify the intended new text if already applied. Only then run one mixed-domain regression and verify evidence, coverage/status, Toman, CRM question semantics, and Guard.
- T-088 currency propagation, T-089 product-only, T-090 vehicle-filter normalization, and T-091–T-094 tests remain closed within their recorded scopes; do not rerun them without contradictory evidence.
- Safety constraints: keep workflow inactive/unpublished; no outbound message; no Google Sheets/Qdrant/CRM writes; no Product Indexer inline Gemini key or Qdrant auth/network/TLS changes. Preserve evidence, retrieval coverage/status, configured price currency, customer active cases/open questions, and approved `ask_now`.
- References: `NEXT_ACTION.md`, `TEST_INDEX.md`, `SESSION_COORDINATION.md`, `SESSION_LOG.md`.

## آخرین تست‌های بسته‌شده

- **T-082 / Execution 2223 — PASS:** تجمیع هم‌زمان product و service؛ Product_ID 1004/1005 و Service_ID 2001/2002؛ هر دو status=success، `retrieval.status=complete` و `required_retrieval_complete=true`. شمارش خام پس از اصلاح mirror double-count درست است (۲ برای هر دامنه).
- **T-082 / Execution 2218 — initial run:** منطق آرایه‌ها و وضعیت درست بود اما مقدار `raw_result_count` در اثر دریافت دوبارهٔ همان آیتم از Merge دوبرابر شده بود؛ اصلاح شد و Execution 2223 به‌عنوان rerun پذیرفته شد.
- **T-083 / Execution 2228 — PASS:** فیلتر دقیق برند ساختگی، صفر نتیجهٔ معتبر؛ product status=empty، count=0، بدون issue.
- **T-084 / Execution 2231 — PASS:** خطای کنترل‌شدهٔ «Workflow does not exist» در Product Lookup به‌جای متوقف‌کردن workflow به aggregator رسید؛ product status=error، کلی status=failed، `required_retrieval_complete=false` و issue از نوع `lookup_error`. Workflow execution خودش success بود تا diagnostics قابل خواندن بماند. شناسهٔ زیرworkflow بلافاصله restore شد.
- **T-081 / Execution 2215 — PASS:** direct Product Query Builder regression؛ Product_ID 1004 رتبهٔ اول.

## قرارداد تجمیع و رفتار

- یک خروجی با envelope پایدار `request`, `business`, `customer`, `retrieval`, `knowledge` ساخته می‌شود.
- آرایه‌های داده فقط در `knowledge.<domain>` هستند؛ `retrieval.domains.<domain>` فقط وضعیت، task/search metadata، شمارنده و خطا را نگه می‌دارد.
- وضعیت domain می‌تواند `not_requested`, `success`, `empty`, `error`, `missing_result`, `partial`, یا `unexpected_result` باشد؛ empty با error/missing یکی نیست.
- شش Execute Workflow lookup call برای ادامه‌دادن روی error و خروجی‌دادن هنگام نبود item پیکربندی شده‌اند. مسیر خطا به‌صورت کنترل‌شده روی Product Lookup واقعاً تست شده؛ پنج call دیگر جداگانه با خطای تزریقی تست نشده‌اند.
- رکوردهای تکراری از payload نهایی حذف می‌شوند؛ شمارش raw از تکرار همان execution item که صرفاً از Merge دوباره دیده می‌شود دوباره افزایش نمی‌یابد.
- Relation filter از business config می‌آید؛ اگر match پیکربندی‌شده پیدا نشود، safeguard قدیمی نتایج خدمات را یک‌باره حذف نمی‌کند.

## سلامت پایه و محدودیت‌ها

- Product coverage: PASS برای IDs 1001–1020 در snapshot خوانده‌شده.
- Service source/Qdrant parity: PASS برای IDs 2001–2050 در snapshot Execution 2101/2102.
- Semantic ranking روی smoke set: PASS برای رتبهٔ هدف در queryهای آزموده‌شده؛ specificity بدون فیلتر PARTIAL.
- Relation rules: PASS روی سه مثال؛ generic support برای domainهای آینده اثبات نشده.
- Product follow-up + direct query: PASS برای نمونه‌های ثبت‌شده، نه تمام follow-upها.
- Token savings فقط با character-count proxy سنجیده شده، نه token count دقیق.
- CRM-assisted با تاریخچهٔ واقعی مشتری DEFERRED؛ `technical_specs` خارج از محدودهٔ فعال است.
- هشدار غیرمسدودکنندهٔ disconnected `Edit Fields` همچنان وجود دارد؛ در این مرحله تغییر نکرد.



## Answer System checkpoint — Draft v0.1 recorded
- Updated: 2026-10-11T06:39:21.249Z UTC; local 2026-10-11T09:39:21.249+03:00 Europe/Helsinki.
- Phase: Answer System goals and architecture documented; implementation has not yet changed n8n.
- Design file: `ANSWER_SYSTEM_DESIGN.md` v0.1. It specifies factual grounding, all-question coverage, correct handling of success/empty/error/partial/missing, generic business configuration, context projections, token measurement, a bounded acceptance suite, and staged implementation.
- Retrieval baseline is already closed to its documented bounds: T-082/2223 multi-domain aggregation PASS; T-083/2228 empty-result handling PASS; T-084/2231 controlled lookup-error reporting PASS. Product IDs 1001–1020 and service IDs 2001–2050 parity are documented; do not re-run them without contradictory evidence.
- Prior context optimization: Task Generator fixed-case combined character proxy 5403→4662 (−13.7%); Product Query Builder systemMessage 2233→1445 (−35.3%) with target rank #1 in Execution 2212. These are character proxies, not exact token usage.
- User constraints: current Qdrant semantic limits accepted; structured SQL improvements are future scope. `technical_specs` is future scope. Real-history CRM Lookup validation is deferred until real CRM history data is ready. Give each AI node enough task-relevant input without passing unrelated full payloads or deleting useful context.
- Preflight now verified live: workflow versionId=3283a019-01b6-4264-b67a-12f5823058ed, updatedAt=2026-10-11T06:14:36.275Z, 50 nodes, active=false, activeVersionId=null; sanitized backup `backups/bale_crm_2_retrieval_aggregation_v1_2026-10-11.json` has the same versionId and node_count=50 (GitHub blob SHA 369ac2ba484cfd5e69236b2c12af87d61311b4eb). No workflow write occurred. Next: add and test only deterministic answer-context projection in the inactive draft before adding the first Answer Agent. No publish, outbound send, or business-data writes.
- Resume rule: if interrupted, continue from this checkpoint and `NEXT_ACTION.md`; do not re-audit retrieval or recreate its aggregator.

## Guardrails

- Workflow غیرفعال و منتشرنشده بماند؛ طراحی پاسخ‌گو آغاز شده، اما هنوز نود پاسخ‌گو ساخته نشده است.
- هر پیاده‌سازی فقط در draft و پس از read-back نسخهٔ زنده و snapshot sanitized انجام شود؛ هر بار یک تغییر، یک تست.
- هیچ پیام واقعی Bale ارسال نشود و هیچ write به Google Sheets/Qdrant/CRM جز با برنامهٔ مشخص و تأییدشده انجام نشود.
- CRM واقعی، technical_specs و SQL در محدودهٔ این گام نیستند.


## Latest checkpoint — CRM-aware multi-agent response scaffold (2026-10-11)
- Live workflow read-back: `bale_crm 2`, ID=`5JoiNHqrA5YFLnYS`, versionId=`40169ac5-1944-4d4c-8f02-ddc4f1e9da02`, **71 nodes**, `active=false`, `activeVersionId=null`, `triggerCount=0`.
- Added deterministic `Build Answer Context` after `Knowledge Builder`, 6 named Agent nodes, 6 named Groq Chat Model nodes, conditional product/service analysis branches, a 4-input parallel-analyses merge, deterministic context-builder nodes and deterministic `Response Guard`.
- Parallel analysis roles: Customer State & Style; CRM Question Prioritizer; Product Evidence (runs only when product requested); Service Evidence (runs only when service requested). Then Response Strategy Agent and one Response Writer Agent.
- All 21 new node configurations passed `validate_node_config`. Main graph connections were read back and matched the expected topology. No node execution has been run.
- **Credentials pending:** all six new Groq Chat Model nodes have no credential assigned. Wait for user-side credential setup before any execution; API secrets must be entered in n8n Credentials, not pasted in chat.
- No Send/Bale connection. No workflow publication/activation, no external message sent, and no Google Sheets/Qdrant/CRM writes.
- CRM Question Prioritizer proposes at most one material current question, recognizes direct answers to open questions and emits structured update candidates. These are not yet written back to the customer sheet; sheet writeback needs a schema-aware follow-on step.
- Survey/satisfaction collection and proactive follow-up/lifecycle automation explicitly remain a later separate phase.
- Snapshot: `backups/bale_crm_2_answer_agents_scaffold_2026-10-11.json` (sanitized; no credentials/execution history; not guaranteed importable).
- Next action: user configures Groq credentials for the named model nodes; then verify model availability and run a controlled draft-only test. Do not publish or send.

 
## Corrected live checkpoint — 2026-10-11 (supersedes stale workflow pointer)
- Main workflow `bale_crm 2` now read back as versionId=`c1b1416a-b68c-4009-bdf0-1848a0bf1102`, 71 nodes, inactive, `activeVersionId=null`, zero triggers. The previous read had 49 nodes, did not contain the Answer System, used the old 5,923-character Knowledge Builder, and had both TEMP test nodes enabled. That state was backed up to `backups/bale_crm_2_live_pre_recovery_49nodes_2026-10-11.json`, then restored from the prior verified scaffold snapshot. Current read-back confirms the retrieval aggregation contract, Enforce Configured Relation Filters, all six Agent nodes, all six Groq model nodes and both TEMP nodes disabled.
- Schema validation: all 21 answer-scaffold/model/guard node configs pass. The main workflow remains inactive/unpublished and no Response Guard -> Send connection exists. Groq model credentials are still absent; no Answer Agent runtime test was executed. T-085 remains unrun.
- Product Indexer draft is versionId=`03fdb420-b7e7-425f-a3ea-3256cfdb0a4c`, active=true, activeVersionId=`38f32a65-5c5e-456c-b565-893d197fc7e6`, 15 draft nodes, 3 webhook triggers. The active and draft versions differ in four node parameters: Default Data Loader1, HTTP Qdrant1, Product Search Webhook and Service Search Webhook. Do not assume the draft's recent changes are serving production.
- Added two draft-only validation nodes so the product-search and service-search webhook routes accept only `mode=search`; schema validation passed. Because the workflow's published version remains unchanged and active, these guards are not yet in production. No publish/activation occurred.
- Product Lookup and Service Lookup explicitly call `/webhook/product-search` and `/webhook/service-search`; these are live dependencies and must not be deleted as test inputs. The extra UUID webhook has no caller reference among workflows available to MCP, but an external ingestion client is not ruled out, so it was not disabled.
- Important security finding: the active Product Indexer has no authentication configured on its three webhook nodes. A recorded production webhook request carried a Tailscale Funnel marker. The loader chooses `index` by default if neither mode nor operation is specified, and both search and index routes share the same loader/switch; therefore the public search endpoints must be protected from indexing requests before the guarded draft is published. The UUID indexing webhook also needs authentication or an explicit decision to disable it.
- Important security finding: the `HTTP Gemini` node stores an inline `x-goog-api-key` value in its parameters. Do not copy it to other locations or paste it in chat; revoke/rotate it in Google AI Studio / Google Cloud and replace the inline key with a protected credential-based setup. The secret is not included in the snapshot.
- Qdrant is accessed using HTTP REST on `host.docker.internal:6333`; HTTP REST itself is supported, but requests currently contain no Qdrant authentication header. Verify Qdrant binds only to a trusted/private interface and is not publicly reachable. For multi-host/production access, configure authentication and TLS as recommended by Qdrant.
- Product Indexer audit backup: `backups/product_indexer_draft_search_guards_2026-10-11.json` (current draft plus active-version graph, secrets redacted).


## Latest checkpoint — Groq credentials and model choice (2026-10-11T12:50:30Z)
- Live read-back after model routing: main workflow versionId=`990155a5-a9bd-495a-9122-b4c09ba9ab77`, 71 nodes, inactive/unpublished, no active version or production triggers.
- Six named Groq credential assignments were applied to the six matching model nodes. Separate credential smoke workflow `lTrzpy8mTuNLvcxP`, execution 2234, independently verified all six exact credentials against their chosen model IDs; all six returned exactly `OK`.
- Model comparison workflow `vmGkabR135pTgfPi`: execution 2232 showed correct CRM routing and fact boundaries for GPT-OSS-20B/120B, but Qwen hit 429 due the 1000-token output reservation. Execution 2233 reduced the cap to 250 so all three returned outputs; this truncated GPT-OSS results and is not suitable for a fair speed ranking. Model routing decision is practical and provisional: GPT-OSS-120B for CRM prioritization, product evidence, strategy and writing; GPT-OSS-20B for customer-state/style and service evidence.
- T-085 is marked PASS WITH LIMITATIONS for dedicated credential availability and benchmark smoke coverage; T-086 is the next new logical test: controlled main-draft integration only.
- The temporary benchmark and credential smoke workflows remain inactive/manual-only. No user-facing sends, production activation, or business-data writes were performed.
- User specifically instructed not to change the Gemini key and Qdrant security/configuration; these remain untouched.


## Latest checkpoint — T-086 Answer System integration and grounding fixes (2026-10-11T13:20:30Z)
- Main live read-back: versionId=`0a629870-85a9-4a0c-931b-6a2e44b8c975`, 71 nodes, inactive/unpublished, activeVersionId=null, triggerCount=0.
- Current main-draft model routing read back as all six nodes = `openai/gpt-oss-120b`; all six roles remain wired to their matching Agent. No Qwen in main.
- Execution 2235 (service-only) passed through Guard but exposed ungrounded claims about high quality and preference for 5W30. Fixed downstream prompts/guard rules.
- Execution 2238 (product + service) passed through Guard but exposed inaccurate Service Evidence status=partial despite full coverage, invented currency “ریال”, and a current question copied from deferred candidates. Fixed the evidence status rule; deterministic writer context now passes only the exact `ask_now` question; Writer/Guard prohibit ungrounded comparisons and currency guesses.
- Execution 2249 (service-only after first fixes): Service Evidence returned success 2/2 and writer emitted prices with explicit unknown currency, with no unsupported grade recommendation.
- Execution 2252 (product + service after final fixes) success, final node Response Guard. Product 1016 / price 3,200,000 / inventory 5; Services 2001 and 2002 / price 250,000 / 30 minutes / explicit availability / grades 5W30 and 10W40. Both domain retrievals completed, all answer roles executed, and evidence IDs matched. Since no currency unit exists in source/config, Guard correctly set answer_status=partial, guard.status=review_required, diagnostic currency_unit_unspecified_in_source. This is a safe limitation, not a guessed currency.
- Source and configuration were only read; no business rows changed. No outbound message, workflow publish/activation, Sheet/Qdrant/CRM write. TEMP caller nodes were disabled and input restored after the tests.
- Backups:
  - `backups/bale_crm_2_t086_pre_fixes_2026-10-11.json` — pre-fix (version `e3610279-f009-45d0-825a-21a440f711b5`).
  - `backups/bale_crm_2_t086_after_evidence_fix_2026-10-11.json` — after service-status fix, before final deterministic writer/guard amendments.
  - `backups/bale_crm_2_t086_final_2026-10-11.json` — final live draft snapshot (version `0a629870-85a9-4a0c-931b-6a2e44b8c975`), sanitized and not guaranteed importable.
- Next logical test: T-087, resolve official currency-unit configuration (ask user/business owner; do not assume), then verify price formatting and edge cases for ask_now null, no stock, empty/error/partial retrieval.


## Latest checkpoint — T-088 currency propagation (supersedes earlier T-087 currency blocker)
- Updated: 2026-10-11T15:42:38.699Z.
- Test verdict: **PASS WITH LIMITATIONS for the currency path**. Execution 2287 succeeded through Response Guard after the initial acceptance failure in Execution 2282 exposed two missing currency-propagation points.
- Current main workflow: `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`, versionId `c68f8bff-dcc9-42b4-a5cf-957eab3939ec`, 71 nodes, `active=false`, `activeVersionId=null`, `triggerCount=0`.
- Currency: business `A001` is temporarily configured to use `تومان`. An explicit `row.price_currency_unit` value takes precedence. This fallback is scoped only to A001; other businesses are not defaulted to Toman. No Google Sheet was changed.
- Verified propagation path: Build Business Profile → Knowledge Builder → Build Answer Context → Build Response Planning Context → Build Response Writer Context → Response Guard. On Execution 2287, the product price 3,200,000 and service price 250,000 were emitted as `3,200,000 تومان` and `250,000 تومان`. No currency-unresolved diagnostic remained and Guard status was `passed`.
- Output status was `clarification_required` because the CRM prioritizer approved one question about a previous oil complaint; it was not a currency failure. The retrieved battery record did not contain exact model code `P-206-55`, and the answer disclosed that limitation.
- Execution 2282 is retained as a failed acceptance attempt even though n8n itself returned success: writer context lacked the unit and Guard still marked currency unresolved. Two fixes were applied and the scenario was rerun as 2287.
- Final live safety state: 71 nodes; workflow inactive/unpublished; no production triggers; TEMP caller trigger/input disabled and input code restored; Response Guard has no outgoing connection. No Google Sheets/Qdrant/CRM writes and no outbound message occurred. Product Indexer Gemini key and Qdrant auth/network/TLS were unchanged.
- Snapshots/reports: `backups/bale_crm_2_pre_t088_currency_2026-10-11.json`, `backups/bale_crm_2_t088_currency_final_2026-10-11.json`, and `backups/bale_crm_2_t088_currency_test_2026-10-11.json`.
- Next action: **T-089 — live draft-only product-only and service-only acceptance tests**, then summarize any remaining blockers before discussing activation.


## Latest checkpoint — T-089/T-090 single-domain acceptance and filter-key normalization
- Updated: 2026-10-11T15:56:38.622Z.
- T-089 product-only Execution 2292 passed: Product_ID 1016, battery 55Ah for Peugeot 206, Price 3,200,000, Inventory 5; answer used 3,200,000 تومان, and Guard passed.
- T-089 service-only Executions 2295/2298 exposed that the final answer was correct but raw service lookup returned IDs 2001–2005 across Peugeot 206, Peugeot 207, Peugeot 405 and Samand. Task Generator emitted filter keys with mixed casing (Category, Car, Related_Product). The previous relation normalizer added some lowercase keys, but Build Final Tasks later dropped unsupported mixed-case keys and lost the car constraint.
- Fix in Enforce Configured Relation Filters: case-insensitive filter key canonicalization against the exact aliases configured per domain. Conflicting duplicate aliases now throw explicitly rather than silently choosing a value.
- T-090 Execution 2301 passed: normalized service filters retained category=تعویض و سرویس, car=پژو 206, related_product=روغن موتور; Service Lookup returned exactly two records, IDs 2001 and 2002, both for Peugeot 206. Answer: 250,000 تومان, 30 minutes, two grades 5W30/10W40 available; Response Guard status passed and evidence fields included Availability.
- T-089/T-090 structured report: backups/bale_crm_2_t089_t090_acceptance_2026-10-11.json.
- Final sanitized snapshot after cleanup: backups/bale_crm_2_t090_filter_normalization_final_2026-10-11.json.
- Final live workflow: bale_crm 2, versionId 01b2ab6a-0967-45e1-a712-7fa63cdce5f6, 71 nodes, inactive/unpublished, no production triggers; TEMP caller nodes disabled, input restored, Response Guard disconnected. No Sheets/Qdrant/CRM writes, no outgoing customer messages, no publish/activation.
- Currency remains a temporary pilot fallback only for business A001; explicit row.price_currency_unit takes precedence. No business configuration sheet was edited.
- Remaining issue: Product_ID 1016 does not provide exact source evidence for code P-206-55. Next action is T-091, tracing that code through the source row, indexer metadata, and lookup output without inventing an alias.


## Latest checkpoint — T-091 through T-094 (supersedes the T-090 next-action pointer)
- Updated: 2026-10-11T16:29:00.090Z.
- T-091 source audit: live read-only Google Sheets execution 2304 returned 20 product rows. Headers are Product_ID, Name, Category, Price, Inventory, Brand, Car, Description. Product_ID 1016 is “باتری 55 آمپر”, Price=3200000, Inventory=5, Brand=سپاهان, Car=پژو 206, Description=“باتری 55 آمپر مناسب پژو 206”. There is no SKU/Product_Code/Model_Code column.
- The active Product Indexer payload carries only Product_ID, Name, Category, Price, Inventory, Description, Brand, Car; no exact-code metadata. The query for P-206-55 was preserved upstream; returned record 1016 is a semantic match, not proof of that code.
- T-092 Execution 2314: when explicit identifier P-206-55 was absent from source, Guard rewrote unsupported exact-match wording to the actual candidate record, marked answer partial, recorded unresolved product_identifier, set clarification_required=true and guard review_required, and downgraded the associated CRM memory candidate to mentioned.
- T-093 Execution 2317 PASS: normal battery query without explicit code returned 3,200,000 تومان and inventory 5; answer complete and Guard passed.
- T-094 Execution 2321 PASS: product lookup returned Product_ID 1016 for Peugeot 206; service lookup returned only Service_IDs 2002 and 2001 for the same car. Final answer used 3,200,000 تومان, 250,000 تومان, duration 30 minutes and source-backed availability/specifications. Guard passed, no unresolved request.
- Do not invent a value for P-206-55; source/index schema lacks an authoritative exact-code field.
- Currency pilot remains A001 → تومان, with explicit row.price_currency_unit taking precedence. No Google Sheet has been modified.
- Final sanitized snapshot: backups/bale_crm_2_t093_identifier_guard_final_2026-10-11.json; structured report: backups/bale_crm_2_t091_t094_source_and_guard_acceptance_2026-10-11.json.
- Final live workflow: bale_crm 2, versionId ae943831-65da-4f32-b73a-312554b8c61c, 71 nodes, inactive/unpublished, no production triggers; caller test nodes disabled/input restored, temporary source probes removed/archived, Response Guard disconnected. No Sheets/Qdrant/CRM writes or outgoing messages.
- Next: T-095 audit each Answer System agent’s input projection and character volume from execution 2321; reduce only demonstrably irrelevant context while preserving evidence.


## Latest checkpoint — T-091/T-092 closed; T-095 next
- recorded_at_utc: 2026-10-11T16:52:05.585Z.
- recorded_at_local: 2026-10-11T19:52:05.585+03:00 Europe/Helsinki.
- T-091 direct source audit Execution 2304 confirmed no SKU/Product_Code/Model_Code field in the 20-row Product sheet. Product_ID 1016’s actual record is battery 55Ah for Peugeot 206, price 3,200,000 تومان, inventory 5, brand Sepahan.
- T-092 exact-code Guard final regression Execution 2346: query explicitly requested P-206-55; Qdrant semantically returned Product_ID 1016 without a code. Final answer labeled it as a similar catalog record, preserved greeting, showed price/inventory once, disclosed exact-code absence, answer_status=partial, guard=review_required, unresolved product_identifier. Do not claim an exact match.
- Intermediate regression trail remains in SESSION_LOG.md: 2326 had duplicated price/stock; 2329 fixed duplication but had greeting/punctuation issue; 2343 corrected separation but lost greeting; 2346 fixed both and passed acceptance.
- T-094 mixed product+service reruns Execution 2330 and 2337 passed: battery price/stock and Peugeot 206 oil-change price, duration and availability remained correctly grounded; Guard passed.
- Final live safety read-back: workflow versionId `629926f7-2822-44bf-8270-9d2f4c8b0730`, 71 nodes, inactive/unpublished, no production triggers. TEMP caller trigger/input disabled; input restored to `تعویض روغن موتور برای پژو 206`; temporary source probe nodes removed/archived; Response Guard disconnected. No Sheets/Qdrant/CRM writes, no outbound messages, no activation.
- Backup immediately before cleanup: `backups/bale_crm_2_t091_final_pre_cleanup_2026-10-11.json`; last Guard-code backup: `backups/bale_crm_2_t091_pre_guard_greeting_2026-10-11.json`.
- Next: T-095 audit role-specific input projections and rendered input character counts from Execution 2321. Character count is a proxy, not exact token usage.


## Capacity follow-up — actual usage + budget coordinator v1.2 (2026-11-03)

- Inspected successful large-state Groq execution 3882: exact provider usage **2,248 prompt + 780 completion = 3,028 total tokens**; no cached-token detail exposed. Earlier preflight estimate 1,810 undercounted prompt usage by 438; do not treat character heuristic as provider truth.
- Isolated no-I/O harness bYak3Vn29dUg1oUA advanced to candidate v1.2; execution **3884 PASS_CANDIDATE: 74/74 cases / 177 assertions**. It includes 60-second org TPM reservations, 6K planning target under observed 8K cap, 1.25 estimate safety margin, max-completion reservation, in-flight reservation accounting, queueing and provider-usage reconciliation.
- The coordinator is currently a deterministic helper/test inside the synthetic harness, not an atomic shared live limiter. Cross-worker persistence/locking and provider usage instrumentation across all main agents remain open.
- Main bale_crm 2 remains inactive/unmodified; probe workflows remain inactive. No Sheet writes, live provider messaging, activation or publication.


## Reservation lifecycle hardening — candidate v1.3 / execution 3886

- Candidate v1.3 fixes reservation expiry: in-flight reservations remain counted until actual usage reconciliation; older than 120 seconds becomes stale-unreconciled and blocks new calls fail-closed.
- Execution 3885 found a test-fixture boundary error; fixture corrected. Final execution **3886: 76/76 cases / 181 assertions PASS_CANDIDATE**.
- Completed usage events still use a rolling 60-second window. This is an in-memory deterministic helper only, not a persistent atomic shared limiter.
- Main workflow remains inactive/unmodified; no Sheets writes or live messaging.


## Live state — Bale inbound/outbound wiring in main workflow (2026-11-08)

- **N8N_CHANGE_VERIFIED:** Main workflow `bale_crm 2` (ID `5JoiNHqrA5YFLnYS`) now has 79 nodes; current draft versionId `29891f5a-6702-43e5-a485-e6567da7a465`. It remains **inactive and unpublished** (`active=false`, `activeVersionId=null`).
- Added Bale inbound path: `Bale Inbound Webhook` → `Normalize Bale Ingress` → `Hash Bale Payload` (SHA-256) → `Finalize Bale Ingress` → existing `Identify Business` / Phase 1 core.
- Added Bale outbound path: existing `Response Guard` → `Prepare Bale Outbound` → `Bale Outbound Eligible`; only the true branch reaches `Bale Send Message` (`sendMessage` API using the same existing bot token as the legacy Bale flow). The false branch preserves the core response without sending. Final sender result distinguishes Bale API acceptance from delivery/read.
- Initial inbound scope is **private text messages only**. Non-text, groups, bot-originated messages are skipped. Normalized envelope retains channel/account/update/message/conversation/platform-user IDs, stable update-scoped idempotency key, timestamps, and a SHA-256 payload digest; raw input is stripped before the CRM core.
- This is **workflow-draft wiring only**. No workflow activation/publication, provider `setWebhook` registration, inbound production event, outbound send, Google Sheets write, PostgreSQL write/DDL, or Qdrant mutation occurred.
- **Live activation remains blocked:** the webhook has not been registered with Bale; verify a publicly reachable HTTPS production webhook URL first. The webhook currently acknowledges immediately, while durable PostgreSQL inbox/idempotency processing is not yet implemented. Implement durable inbox + duplicate/conflict handling and verify external reachability before turning the bot live.
- Legacy `bale_crm` (ID `AmF6qbmcUcx46BqE`) remains read-only/inactive. Active `aliagha` (ID `M9OTPQfN80rooJ3j`) was not changed; its Bale token was verified different from the legacy bot token.
- n8n layout warning `TOP_LEVEL_ITEMS_OVER_CEILING` is a canvas grouping recommendation, not a workflow validation error. Do not treat it as a runtime pass/failure.


## Bale durable inbox/outbox readiness checkpoint — 2026-11-09

- Main `bale_crm 2` / `5JoiNHqrA5YFLnYS`: current draft version `29891f5a-6702-43e5-a485-e6567da7a465`, 79 nodes, inactive/unpublished (`active=false`, `activeVersionId=null`).
- Draft Bale ingress and egress are structurally connected. Existing owner-approved bot/token is reused in `Bale Send Message`; it is not copied into this repo or this checkpoint. Important: the token remains literal in the saved HTTP Request URL parameter and must be moved to an approved secret-backed design before broader release.
- Current adapter is private text only. `channel_account_id=bale-primary` remains a provisional label until a read-only Bale bot identity check is completed. Customer identity mapping to canonical Customer_ID is not approved/implemented.
- Webhook production hostname currently appears as `desktop-60tp8ff.tail10f800.ts.net`; no public reachability proof from Bale exists. The webhook is not registered at Bale.
- Webhook response mode is still immediate acknowledgement (`onReceived`); therefore it must not be used live before a commit-before-ack durable inbox is in place.
- Added design-only document `PHASE1_BALE_DURABLE_INBOX_OUTBOX_DESIGN_2026-11-09.md`. It proposes scoped inbox idempotency/payload conflicts, conversation leases, state snapshot+append-only journal, outbox send state machine, retry/recovery, and a least-privilege runtime role. **No PostgreSQL DDL, schema, roles, tables, rows, or transaction tests were applied.**
- Read-only checks relied on the earlier PostgreSQL smoke evidence (executions 4664/4665); the smoke workflow lookup was not accessible through the current MCP detail call, so no new DB connectivity claim is made.
- No provider webhook registration, inbound live message, outbound send, Google Sheets write, PostgreSQL write/DDL, or Qdrant mutation occurred in this checkpoint.
- Fixed Phase 1 register remains 45 scenarios. After the owner-authorized direct-main adapter change, status is 32 PASS_CANDIDATE / 11 BLOCKED / 2 NOT RUN; F01 and F03 are BLOCKED by scope/baseline conflict, not runtime failure. No test was executed or ID added.
