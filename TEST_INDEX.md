> **LATEST PHASE 1 ACCEPTANCE CHECKPOINT — 2026-11-11:** Live n8n read-back confirms main `bale_crm 2` remains inactive/unpublished (79 nodes, immediate unauthenticated Bale webhook, no PostgreSQL node, sender token still embedded in URL) and active `Product Indexer` remains unchanged (13 nodes; ingestion/Product Search/Service Search Webhooks have no n8n auth; tenant-filter/payload gap remains per live Gateway audit). Do not publish the main workflow or route multi-tenant requests through Product Indexer. Read-only checkpoint: [PHASE1_LIVE_READONLY_CHECKPOINT_2026-11-11.md](PHASE1_LIVE_READONLY_CHECKPOINT_2026-11-11.md).
>
> **SOURCE SYNC CONTRACT RECONCILED — 2026-11-11:** The first scheduled snapshot worker receives only `sync_job_id + worker_id + lease_generation`. A PostgreSQL-owned `source_sync_jobs` row controls the binding/mode; the resolver derives Business_ID/domain/source locators from the claimed job. `crm_source_scheduler` enqueues only against a verified binding; `crm_source_reader` is a NOLOGIN group with dedicated LOGIN roles mapped one-to-one in `crm_control.source_reader_workers`, and claim/resolver recheck `session_user`; both are separate from customer `crm_runtime`. Updated source-binding/snapshot docs and added the `source_sync_job` M005 retention class. Canonical design: [Source Sync Job and Resolver Contract](PHASE1_SOURCE_SYNC_JOB_AND_RESOLVER_CONTRACT_2026-11-11.md). M005 now has 20 classes, but all durations, clock starts and disposition/legal-hold decisions remain owner-approved gates. Recommended dependency order M005 → M006 → later source registry is not owner-approved.
>
> **REGISTER FROZEN:** exactly **45 scenarios = 32 PASS_CANDIDATE / 11 BLOCKED / 2 NOT RUN**. No test IDs/statuses changed. T-500 remains frozen. Reuse Product 4434/4491 and Service 4503/4504; do not rerun green candidates absent dependency change. No live workflow execution or test was run in this continuation.
>
> **LATEST SOURCE SNAPSHOT DESIGN — 2026-11-11:** [PHASE1_SOURCE_SNAPSHOT_AND_INDEXING_ADAPTER_DESIGN_2026-11-10.md](PHASE1_SOURCE_SNAPSHOT_AND_INDEXING_ADAPTER_DESIGN_2026-11-10.md) defines a read-only source snapshot worker: one database-owned sync job per verified source binding; one Sheets read scope per job with no multi-binding loop; static read-only Google credential; complete snapshot/schema/unique-ID validation; normalized fingerprints; embed changed rows only; root-level `payload.Business_ID`; exact Qdrant readback; deletes/tombstones only after a fully complete snapshot). An incomplete or ambiguous source read is non-destructive. Product 4491 remains fixture projection only; Service 4504 is the live 50-row sheet projection. Reuse existing evidence and keep the fixed 45 scenarios; no new ID/status. Owner approval is still needed for one workbook per business vs shared row-level Business_ID and for the A001 source binding/credential principal.

> **PAIRED-ITEM CONTEXT REATTACHMENT — 2026-11-10:** Saved execution 4412 provides actual evidence that the Build Final Tasks → Split Out → Query Builder Agent → Execute Workflow path retains `pairedItem` links. Reuse the existing linkage to restore the parent trusted context after the LLM; fail closed if absent/ambiguous. This belongs in the existing F01/F02 integration acceptance, not a new test ID. Do not use a model-returned Business_ID or User_ID join. Phase 4 retriever 83sE08vRyxU28A8n remains separate. No test status/count changed.

> **QDRANT TENANT FIELD CONTRACT — 2026-11-10:** Rechecked the actual successful T-491/T-492 Product/Service candidate node code. The canonical tenant field is root-level `payload.Business_ID`, and the Qdrant payload index/filter key is `Business_ID` (`is_tenant=true`). It is **not** `payload.metadata.Business_ID`. Keep domain source fields under `payload.metadata`; keep `Business_ID`, `Source_Domain`, `Source_Record_ID`, provenance and technical attributes at their documented root/namespaces. The four Phase 1 design/audit docs have been aligned. Do not copy the older Phase 4/internal retrieval module's field convention into this catalog path.

> **LATEST SOURCE BINDING REVIEW — 2026-11-10:** Business_Config_Master's saved A001 row defines only logical Product/Service/CRM source labels; actual spreadsheet/tab IDs and credentials are hard-coded in the current n8n nodes. Actual Product `product` and Service `Services` tabs have no Business_ID column. Product projection candidate 4491 is fixture-based (not a live Sheet read); Service candidate 4504 reads the actual 50-row source and passed 10/10. Reuse this evidence; do not rerun. New control-plane registry design: [PHASE1_BUSINESS_SOURCE_BINDING_DESIGN_2026-11-10.md](PHASE1_BUSINESS_SOURCE_BINDING_DESIGN_2026-11-10.md). Owner must eventually choose/approve one workbook per business (recommended for current schemas) or row-level Business_ID in a shared workbook. No test IDs/status changed; 45 remains 32 PASS_CANDIDATE / 11 BLOCKED / 2 NOT RUN.

> **LATEST PHASE 1 INTEGRATION UPDATE — 2026-11-10:** The user's exact-host check closes the current Tailscale handler gate: `tailscale funnel status` returned `No serve config` and `Self.DNSName` matched `desktop-60tp8ff.tail10f800.ts.net.`. Historical Funnel exposure in executions 3437/3438 remains a 2026-10-29 audit fact. A second source review found trusted tenant/batch context is dropped by the existing LLM Query Builders; no Business_ID may be added as model authority. Internal Catalog Search design is [PHASE1_CATALOG_SEARCH_INTERNAL_WORKFLOW_DESIGN_2026-11-10.md](PHASE1_CATALOG_SEARCH_INTERNAL_WORKFLOW_DESIGN_2026-11-10.md); it calls `read_customer_state_for_inbound` for server-derived tenant and lease validation, then uses mandatory Qdrant Business_ID filter + post-check. Candidate is not created until approved source mapping, local migration/runtime-role rehearsal and tenant-aware Qdrant projection are ready. No tests rerun; register stays 45 = 32 PASS_CANDIDATE / 11 BLOCKED / 2 NOT RUN.

 > **CURRENT FUNNEL STATUS — 2026-11-10:** User-reported `tailscale funnel status` on Windows returned `No serve config`; the checked device has no active Serve/Funnel handler. `Self.DNSName` has now been matched to the historical n8n host, closing the host-specific Tailscale handler gate. Historical Funnel exposure remains evidenced by 3437/3438 on 2026-10-29; no current exposure is inferred from those old runs.

> **LIVE RETRIEVAL GATEWAY AUDIT — 2026-11-10:** The receiver is now identified as active n8n workflow `Product Indexer` (`HWl3w4iMas70Owsq`). Its Product/Service Search webhooks and product-ingestion webhook have no n8n auth configured; search lacks a mandatory Business_ID Qdrant predicate; indexed payloads lack Business_ID and use local Product_ID/Service_ID as global point IDs. Saved executions 4414/4416 confirm the behavior without a new request. This confirms the tenant-isolation blocker; do not rerun T-415/T-416/T-417/T-420. Add same-ID cross-business, mandatory server tenant filter, untagged-point rejection and tenant-bound ingestion to the existing F01/F02/F03 integration acceptance; do not add test IDs. Search runs carried Tailscale Serve identity headers; saved product-ingestion runs 3437/3438 carried `tailscale-funnel-request:?1` and completed Qdrant writes. Official Tailscale docs define Funnel as internet-accessible, so that route was public at those historical times. Current Tailscale handler state on the exact host is verified as `No serve config`; any future external ingestion still requires per-source authentication. See the audit. Evidence: [PHASE1_RETRIEVAL_GATEWAY_LIVE_READONLY_AUDIT_2026-11-10.md](PHASE1_RETRIEVAL_GATEWAY_LIVE_READONLY_AUDIT_2026-11-10.md). Architecture: [PHASE1_RUNTIME_ARCHITECTURE_INTEGRATION_RECONCILIATION_2026-11-10.md](PHASE1_RUNTIME_ARCHITECTURE_INTEGRATION_RECONCILIATION_2026-11-10.md). Register remains 45 scenarios: 32 PASS_CANDIDATE / 11 BLOCKED / 2 NOT RUN.

> **SUPERSEDED TENANT-SCOPED RETRIEVAL NOTE — 2026-11-10:** Receiver identity is now confirmed as active Product Indexer. See the live Gateway audit at the top of this index; the previous receiver-unknown assessment is obsolete. Keep T-415/T-416/T-417/T-420 frozen. Phase 1 design prefers an internal caller-allowlisted Catalog Search subworkflow rather than a search HTTP Webhook.

> **AUTHORITATIVE PHASE 1 STATUS — 2026-11-10:** The latest `NEXT_ACTION.md` and Spec 119 supersede older 33/9/3 snapshots in this historical index. The fixed register is **45 scenarios: 32 PASS_CANDIDATE, 11 BLOCKED, 2 NOT RUN**. Do not add IDs or rerun green candidates. Aggregate CI run **42887460253** passed the disposable PostgreSQL 17.11 apply/smoke/rollback, M004 identity + M003 provider-ordering concurrency, and Windows PowerShell parse/checksum jobs. Owner-local Docker rehearsal and live provider/persistence integration remain open. Live read-only PostgreSQL connectivity was reconfirmed in n8n execution **5008**; this did not prove application schema or transaction readiness. Current architecture reconciliation: [PHASE1_RUNTIME_ARCHITECTURE_INTEGRATION_RECONCILIATION_2026-11-10.md](PHASE1_RUNTIME_ARCHITECTURE_INTEGRATION_RECONCILIATION_2026-11-10.md). C01/C02/C04 logic decisions are documented and 14/14 local contract assertions passed, but registered implementation/acceptance evidence remains blocked; do not repeat the owner/Gemini ambiguity audit.

> **LEGACY BALE INPUT CLUE — 2026-11-08:** Old inactive `bale_crm` (ID `AmF6qbmcUcx46BqE`) confirms legacy field extraction from `message.chat.id`, `message.text`, `message.from.username` and append to `Bale_CRM_Test/Sheet1`. Its unauthenticated `bale-crm` Webhook is disconnected; zero execution history; no update/message/account/tenant/customer mapping. A token is hard-coded in its GET URL; do not reuse without rotation. This narrows the historical field shape but does not clear B/identity. Audit: [PHASE1_LIVE_INGRESS_DISCOVERY_AUDIT_2026-11-08.md](PHASE1_LIVE_INGRESS_DISCOVERY_AUDIT_2026-11-08.md).

> **NEW PHASE 1 INGRESS FINDING — 2026-11-08:** Read-only inventory of all 175 n8n workflows found only two active workflows (`aliagha`, `Product Indexer`); neither calls `bale_crm 2`. Main CRM is inactive with a passthrough subworkflow trigger, hardcoded `A001`, and first-match `User_ID` Customer_State lookup. The sole direct caller found is an inactive synthetic manual fixture. Therefore trusted live ingress/identity remains BLOCKED; no test status changes and no additional tests are authorized. See [ingress audit](PHASE1_LIVE_INGRESS_DISCOVERY_AUDIT_2026-11-08.md).
> **CURRENT SESSION AUTHORITY — 2026-11-08:** Owner instructed to finish **Phase 1 only**. Phase 2 and Phase 4 are excluded; Response Builder T-500 remains frozen. Spec 119 is authoritative: **45 total, 33 PASS_CANDIDATE, 9 BLOCKED, 3 NOT RUN**. Green synthetic/static candidates are frozen; no repeat runs without a dependency change.
>
> - Harness execution 4645: 83/83 cases and 211/211 assertions PASS_CANDIDATE, including D04 payload-hash conflict fail-closed behavior.
> - Persian extractor: 4605 P01–P10 10/10; 4614 current-helper P09/P10 2/2. T-427 execution 3446: C03 10/10 cases / 31/31 assertions; T-411 identity evidence remains synthetic.
> - PostgreSQL infra ready: `crm-postgres` PostgreSQL 17.11 healthy, named volume `automation_project_crm_postgres_data`, shared Docker network. Credential `CRM PostgreSQL - Local` passed read-only workflow `aZzUXoe9lZBk77sQ`, execution 4664 SUCCESS. Execution 4665 confirmed `max_connections=100`, `shared_buffers=128MB`, and `crm_app` is superuser/bootstrap-level. No schema/tables/rows or transaction tests. Keep the volume in place; least-privilege runtime role/credential is pending.
> - Persistence boundary: coordinator inbox/lease `row_version` is distinct from customer CRM `state_version`; a separate customer-state projection and event/delta journal are required. Design only, no DDL. See [persistence boundary alignment](PHASE1_POSTGRES_PERSISTENCE_BOUNDARY_ALIGNMENT_2026-11-08.md).
> - Main `bale_crm 2` remains unchanged/inactive/unpublished at version `1d12204a-7cb0-4a86-8ef3-930f0eda24bc`; trigger passthrough, Business_ID hardcoded to `A001`, Customer_State lookup first-match `User_ID`. Active `aliagha` has Bale Webhook nodes but no reference to main; relationship not established.
> - No live send/receive, operational persistence writes, Sheets writes or Qdrant writes.
>
> Next dependencies: live caller/trusted identity source; duplicate-column/consent semantics; canonical event-store schema; app DDL/functions and least-privilege DB role; then registered D01/D06/D07 and G01–G03 with required approval. Full evidence: [PostgreSQL runtime report](PHASE1_POSTGRES_DOCKER_RUNTIME_CONNECTION_2026-11-08.md) and [persistence boundary alignment](PHASE1_POSTGRES_PERSISTENCE_BOUNDARY_ALIGNMENT_2026-11-08.md).
---

## Phase 4 source permission audit — Execution 4530 (2026-11-08)

- Data Dictionary: 276 rows; Schema_Crosswalk: 148 rows.
- Permission distribution: 110 OPEN and 38 MAPPED; every row has Read_Allowed=False and Write_Allowed=False.
- Nine Crosswalk mappings target canonical Business_Profile fields; all nine still have both permissions False, including high-confidence MAPPED mappings from Business_Config_Master.
- MAPPED is not authorization. Do not use Business_Config_Master or the legacy Business Profile tab as index source until Read_Allowed is explicitly approved.
- Data Dictionary privacy: Public_Business_Name and Business_Category PUBLIC; Brand_Tone and Approved_Facts_JSON INTERNAL; no explicit Index_Allowed field.
- Phase 4 release remains blocked on owner source permission and Gemini external-processing authorization for INTERNAL fields.
- Detailed report: PHASE4_SCHEMA_CROSSWALK_READ_PERMISSION_AUDIT_2026-11-08.md.

## Phase 4 execution evidence — 2026-11-08 (no new global T-number)

| Execution | Result | Scope |
|---|---|---|
| 4506 | PASS | Current Main Gemini credential returned 3072-dimensional embedding. |
| 4510 | BLOCKED | Separate Gemini credential 2 returned SERVICE_DISABLED for Google Cloud project 118658555246. |
| 4511 | 16/16 PASS_CANDIDATE | No-I/O normalizer + trust policy test; reproduces current Webhook authentication=none/businessId spoof gap. |
| 4514 | 12/12 PASS_CANDIDATE | Exact Main normalizer + real Gemini + isolated Qdrant V1/V2/update/delete. |
| 4518 | PASS | Manual synthetic Main Webhook upsert → Gemini → Qdrant PUT. Not external HTTP auth proof. |
| 4521 | PASS | Exact point read-back after upsert; one valid 3072-dim point. |
| 4522 | PASS | Manual synthetic Main Webhook delete branch → Qdrant exact point delete. |
| 4523 | PASS | Read-back after delete: no matching point; points_count=0. |
| 4524 | PASS | Main Business Knowledge collection final health/schema/empty state. |
| 4525 | PASS, but source result incomplete | First source audit stopped at zero-item Google Sheets output; replaced by placeholder-safe execution 4529. |
| 4526 | PASS | Read-only collection audit; healthy 3072/Cosine, payload indexes, zero points. |
| 4527 | FAIL | BatchGet URL query serialization emitted ranges[0..2]; not relied on. |
| 4528 | PASS, superseded summary | Placeholder items from empty Sheets were initially counted as rows; summarizer fixed. |
| 4529 | PASS | Corrected source audit: Business_Profile=0 actual data rows; Pilot_Business_Config=0 actual data rows. |

Phase 4 release is still OPEN: Header Auth credential/source trigger not installed; no external HTTP auth test yet; INTERNAL fields need owner index/export approval; no real approved rows exist. Main remains inactive. The accepted synthetic tests never wrote customer data or activated the workflow.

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



---

## T-461 final Writer-stage visibility policy compaction regression — 2026-11-03

- Candidate grZVbshtRVbwmz89, CRM T-452–T-461 Response Gate + Patched Main Context/Guard — Synthetic No I/O; 15 nodes; version a058a1ce-b14f-4a5b-9ff7-5cfb0e813df9; inactive; default R01; Writer budget restored to 12,000.
- R12 first RED/diagnostic: Writer budget temporarily set to 6,000; context fail-closed at 7,032>6,000. This is expected protection against exceeding the budget, not a valid compaction acceptance. No message path ran.
- R12 final: Execution 4153 = 6/6 PASS_CANDIDATE. With 6,000-char optional customer profile, Planning 11,334/12,000 (not compacted); Writer itself compacted 3 optional branches, emitted 6,929/12,000, removed profile/metadata and retained full response_history_policy; gate allowed and copied main Guard passed.
- After restoring the normal 12,000 Writer budget and R01 selector, final Execution 4154 = 14/14 PASS_CANDIDATE; Writer 6,920/12,000, policy present, gate allowed, copied Guard passed.
- T-460 visibility policy: only assistant_response_customer_visible=true allows claims that prior assistant text was customer-visible; unconfirmed/not_delivered cannot be described as received/seen/read/told; provider acceptance is not delivery proof. The policy is hard-protected in Writer context.
- Final T-461 suite R01–R12 = 93/93 PASS_CANDIDATE:
  - R01 4154=14/14; R02 4123=5/5; R03 4124=3/3; R04 4144=11/11; R05 4139=9/9; R06 4145=12/12; R07 4118=8/8; R08 4117=6/6; R09 4146=9/9; R10 4133=5/5; R11 4135=5/5; R12 4153=6/6.
- Main Response Writer Agent systemMessage remains unchanged and still needs this policy in a reviewed main patch after raw source verification. Candidate exact copied Guard matches main; no send/HTTP/provider node, synthetic Writer Probe only.
- Main bale_crm 2 unchanged/inactive version 65ad1952-07cc-4bc5-8c46-d093f8be3237. No main execution/edit/publish/activation, no live LLM/provider/sender, no Sheets/CRM/Qdrant write.

---
## T-460 final Writer history-visibility contract suite — 2026-11-03

- Candidate grZVbshtRVbwmz89, CRM T-452–T-460 Response Gate + Patched Main Context/Guard — Synthetic No I/O; 15 nodes; version ed061f90-5ec5-4734-95e9-362f903a7d7e; inactive; default R01.
- Final R01–R11 suite: 87/87 assertions PASS_CANDIDATE.
  - 4147 R01 normal source-shaped customer memory: 14/14.
  - 4123 R02 open complaint/no-sales: 5/5.
  - 4124 R03 current correction vs old fact provenance: 3/3.
  - 4144 R04 accepted pair with unknown delivery + writer visibility contract: 11/11.
  - 4139 R05 valid physical Opt_Out timestamp hard suppression: 9/9.
  - 4145 R06 raw source preservation, scope/dedup, failed send, accepted-undelivered, writer visibility policy: 12/12.
  - 4118 R07 cross-key provider/inbound/turn ID reuse: 8/8.
  - 4117 R08 Opt_Out survives Planning context compaction: 6/6.
  - 4146 R09 status normalization, delivered receipt visibility, missing acceptance evidence rejection, Writer policy: 9/9.
  - 4133 R10 malformed nonempty Opt_Out fail-closed: 5/5.
  - 4135 R11 explicit physical FALSE does not clear stale hard Opt_Out: 5/5.
- T-460 Writer Context now includes root response_history_policy and marks it as a hard/protected budget path. Rule: only assistant_response_customer_visible=true is customer-visible; when visibility is unconfirmed/not_delivered, Writer must never state or imply that the customer received/saw/read/was previously told that assistant response; provider acceptance is not delivery proof.
- R04 4144: accepted pair with delivery/read unknown is unconfirmed/customer_visible=false; explicit Writer policy appears in Writer Context.
- R06 4145: exact dedup, conflicts, scope, missing IDs, failed send all correct; undelivered pair retained as not_delivered/customer_visible=false; unknown delivery pair is unconfirmed/false; Writer policy reached Writer Context.
- R09 4146: send_status value with surrounding spaces/case variation normalized to accepted; missing accepted_at and acceptance source ref rejected; failed send rejected; delivered receipt sets confirmed_delivered/customer_visible=true; Writer policy reached Writer Context.
- R10/R11 protect Opt_Out from malformed nonempty values and stale false clearing existing opt-out. Context budget R08 also keeps hard control.
- Main Response Writer Agent systemMessage has not been changed. Only candidate Writer Context provides explicit response history visibility contract. Actual main workflow remains unchanged, inactive/unpublished.
- Exact copied main Response Guard code equality remains verified. Candidate has no Send/HTTP/provider node; Writer Probe and Guard outcome probe are synthetic only. No external I/O, no live provider, no real LLM, no message sending, no Sheets/CRM/Qdrant writes.
- Raw CSV/live Sheet duplicates still not verified; Gemini header list remains reconstructed.

---
## T-458 complete isolated response-path hard-control suite — 2026-11-03

- Candidate: grZVbshtRVbwmz89, CRM T-452–T-458 Response Gate + Patched Main Context/Guard — Synthetic No I/O; 15 nodes, inactive; latest version 5ea8daaa-8b51-4b7f-b2e7-c3d2e97291f2; default selector R01.
- Final accepted cases = 8 / 8; assertions = 65 / 65 PASS_CANDIDATE.
  - 4125 R01 normal customer memory/source-shape: 14/14.
  - 4123 R02 complaint no-sales: 5/5.
  - 4124 R03 current correction vs old fact provenance: 3/3.
  - 4120 R04 scoped provider accepted pair: 9/9.
  - 4115 R05 physical Opt_Out timestamp Strategy + Gate hard block: 9/9.
  - 4122 R06 raw source preservation, scope checks, exact replay dedup, conflicting replay rejection, missing IDs, failed send and accepted-undelivered status: 11/11.
  - 4118 R07 cross-key reused provider/inbound/turn identifiers: 8/8.
  - 4117 R08 Opt_Out survives Planning context compaction: 6/6.
- T-458 candidate code path: patched copy of main Build Customer Context preserves private recent_turns_source and maps Opt_Out timestamp; Adapter consumes sidecar only (no test-only physical-row read); Planning/Writer project automation_state and don't mark it optional; Strategy suppresses opt-out; IF false bypasses synthetic Writer Probe and copied current main Guard; true path executes synthetic Writer Probe then copied main Guard.
- Exact copied Response Guard code equality was read-back checked. Candidate has no Send/HTTP/provider node. No actual Writer LLM or sender was invoked.
- R06 delivery edge: provider send accepted but recipient delivery failed is preserved with delivery=failed/read=unknown; do not claim it was seen. A production visibility rule for the assistant_response remains open.
- Header/export limitations: the owner/Gemini 58/49 ordered header reconstruction was not byte-verified from raw CSV. Duplicate column values and live Google Sheets return behavior remain open; Customer_State reconstructed list has no flat purchase/service counts, so canonical counts originate from nested JSON M/N.
- Main bale_crm 2 unchanged/inactive version 65ad1952-07cc-4bc5-8c46-d093f8be3237. Candidate PASS_CANDIDATE is not permission to activate or publish.

---
## T-456/T-457 exact-main context and raw provider-pair qualification — 2026-11-03

- Candidate grZVbshtRVbwmz89, latest version 16ffe64e-71dd-4528-8e28-404b0a27624e, 15 nodes, inactive. It now contains byte-for-byte copies of live main Build Customer Context (5,104 chars), Build Response Planning Context (17,079), Build Response Writer Context (23,119) and Response Guard (103,600).
- T-456 R06 Execution 4108 = **11/11 PASS_CANDIDATE** after the exact main Builder was restored. The exact Builder emitted ten Recent_Turns entries containing only turn_id/customer_message/assistant_response/created_at, dropping inbound/provider metadata. The Adapter read the raw physical Customer_State row and produced only two trusted pairs: one normal accepted pair, one accepted-but-undelivered (recipient delivery failed; read unknown). It deduplicated one exact replay; discarded both members of a conflicting replay key; rejected wrong business, wrong customer, missing inbound ID, missing provider ID and failed provider send. Count keys survived; copied Guard passed.
- T-457 R05 Execution 4107 = **9/9 PASS_CANDIDATE**. Physical row had an Opt_Out timestamp; exact main Builder retained stale Automation_State opt_out=false and did not map timestamp. Raw-row Adapter mapped it to opt_out=true and preserved timestamp/source; deterministic Gate blocked, and neither Writer Probe nor copied Guard executed.
- R01 Execution 4109 = **14/14 PASS_CANDIDATE**. Six text-only Recent_Turns from the reported source shape were all excluded; purchase_count/service_count and durable memory/preferences survived; normal Gate allowed; synthetic Writer Probe and exact copied Guard passed.
- Other IF/Guard path evidence: 4085 R01 12/12; 4086 R05 6/6 false branch bypassed Writer Probe; 4087 R04 8/8 accepted pair allowed; 4088 R01 12/12; 4093 R05 7/7 false branch bypassed Writer+Guard; 4094 R04 9/9 true branch reached Guard; 4095 R01 13/13. T-453 Opt_Out prior green 4076 4/4; T-452 canonical memory R01 4070 10/10.
- All candidate tests are manual synthetic no-I/O; no live provider, no actual Writer Agent call, no sender, no Sheets/CRM/Qdrant reads/writes, no main execution. Candidate result does not prove the live physical sheet duplicate-header return semantics or live row value correctness.
- Current physical header reconstruction remains provisional: 58 Customer_State headers A:BF, 49 CRM_Final A:AW; nine repeated header groups. Main does not read Opt_Out; main builder strips provider metadata; candidate adapter addresses these as proposed pre-main projection changes only. BE timestamp is owner/Gemini-reported and synthetic-tested but not live/raw verified.
- Main bale_crm 2 remains version 65ad1952-07cc-4bc5-8c46-d093f8be3237, 70 nodes, inactive/unpublished, 0 triggers. No edits.

## T-455/T-456 exact main Guard and source-independent Opt_Out gate — 2026-11-03

- Candidate: grZVbshtRVbwmz89, CRM T-452–T-456 Response Gate and Main Guard — Synthetic No I/O; 13 nodes; inactive.
- T-455 copies current main Response Guard code exactly (read-back equality true, 103,600 chars) and runs it after a synthetic Writer output. No real LLM/Writer Agent/sender.
- Successful T-455 integration cases: Execution 4092 R01 = 13/13 PASS_CANDIDATE, exact main Guard passed; Execution 4093 R05 = 7/7, false branch bypassed Writer and copied Guard; Execution 4094 R04 = 9/9, valid accepted pair passed copied Guard. Earlier 4089 was RED 12/13 (Guard assertion absent). 4090 initial outcome probe syntax error; 4091 Guard produced output but test context was lost; 4092 is corrected green.
- T-456 main-shaped propagation test: main Build Answer Context includes automation_state, but main Planning and Writer Context omit it. The candidate was changed to the same shape; gate reads directly from Build Answer Context.
- T-456 RED Execution 4096 R05 = 5/7 while Strategy incorrectly received the field downstream; expected two assertions failed.
- T-456 GREEN Execution 4097 R05 = 7/7. Strategy did not know opt-out (response_allowed=true, offer_help=true, sales_intensity=high), yet upstream-source Gate independently blocked with reason customer_opt_out. Neither Writer Probe nor copied Guard was executed.
- T-456 normal case Execution 4098 R01 = 13/13 with copied Guard passed. Execution 4099 R04 = 9/9 with accepted pair passed copied Guard and delivery/read unknown. Execution 4100 final default R01 = 13/13.
- Exact copied Guard and no-I/O probes do not prove actual main Writer Agent invocation or sender behavior. Main still lacks physical Opt_Out mapping and gate; no main mutation/execution.
- Earlier T-454 branch evidence retained: 4085 R01 12/12; 4086 R05 6/6 with probe bypass; 4087 R04 8/8; 4088 R01 12/12.

## T-454 deterministic pre-writer IF gate and branch proof — 2026-11-03

- Candidate grZVbshtRVbwmz89, CRM T-452/T-453/T-454 Customer_State Response Gate — Synthetic No I/O, 11 nodes, inactive.
- Added T-453 deterministic response gate and T-454 IF Response Allowed. True branch runs T-454 Writer Invocation Probe (No I/O); false branch bypasses it and goes to verifier. No real Writer Agent, Guard or sender in this candidate.
- RED execution 4080 R05: 4/5; the missing pre-writer gate assertion failed as expected.
- R01 true-branch regression Execution 4085: **12/12 PASS_CANDIDATE**; normal response allowed and synthetic Writer Probe executed.
- R05 false-branch regression Execution 4086: **6/6 PASS_CANDIDATE**; Opt_Out timestamp creates hard suppression; IF bypassed Writer Probe entirely.
- R04 true-branch regression Execution 4087: **8/8 PASS_CANDIDATE**; valid scoped accepted pair preserved; Writer Probe ran; delivery/read remain unknown.
- Final default source-shape regression Execution 4088: **12/12 PASS_CANDIDATE**; six unverified text-only turns excluded, canonical purchase_count/service_count pass through, normal response gate allows and probe executes.
- Prior T-453 R05 Execution 4076 = 4/4; T-452 R01 Execution 4070 = 10/10; R04 Execution 4068 = 6/6.
- Main read-only path is Build Response Writer Context → Response Writer Agent → Response Guard. Main Writer Context does not carry automation_state; main Guard has no Opt_Out logic. Thus candidate-only gate is not yet main-flow proof.
- Main remains version 65ad1952-07cc-4bc5-8c46-d093f8be3237, 70 nodes, inactive/unpublished. No main changes or executions, no live LLM/provider/sender, no Sheets/CRM/Qdrant writes.

## T-453 Opt_Out timestamp hard-control regression — 2026-11-03

- Same inactive candidate: grZVbshtRVbwmz89, renamed CRM T-452/T-453 Customer_State to Strategy and Writer — Synthetic No I/O; 8 nodes; current version 6cf3bbfd-23e0-46cd-a5cd-6f3edf486458.
- R05 RED Execution 4075 = **0/4 PASS** (expected test failure): explicit Opt_Out timestamp was ignored, did not override Automation_State.opt_out=false, was not present in Writer, and Strategy allowed response.
- R05 GREEN Execution 4076 = **4/4 PASS_CANDIDATE**: BE timestamp overrides stale JSON false; opt_out=true, opt_out_at, source are preserved into Writer; Strategy emits suppressed / response_allowed=false / suppress_response=true / no offer / no sales.
- T-453 regression: Execution 4077 source-shaped R01 = 10/10; 4078 scoped provider accepted R04 = 6/6; 4079 final default R01 = 10/10. The R04 pair retains acceptance proof; delivery/read remain unknown.
- The harness does not include actual main Writer Agent, Response Guard or send node. The strategy suppression is therefore only candidate evidence, not proof that main will block an outbound message. Main has no current Opt_Out mapping/enforcement and stays untouched/inactive.
- Previous T-452 RED/green evidence and Customer_State header reconciliation remain below.

## T-452 canonical source-shape to Strategy/Writer integration candidate — 2026-11-03

- Candidate: grZVbshtRVbwmz89 — CRM T-452 Canonical Customer_State to Strategy and Writer — Synthetic No I/O (8 nodes, inactive).
- RED baseline: Execution 4064 = verifier FAIL, 7/10 assertions; canonical purchase count, canonical service count, and rejection of unverified Recent_Turns failed before fixture/adapter correction.
- R01 negative/source-shape final: Execution 4070 = 10/10 PASS_CANDIDATE. Six Recent_Turns entries with only turn_id + customer/assistant text + created_at are excluded from trusted writer history (eligible=0, unverified=6); nested Purchase_History.purchase_count=3 and Service_History.service_count=3 survive through Customer Context → Planning Context → Writer Context. Memory summary, vehicle provenance, style preferences, no-unapproved-question and 5-turn default policy pass.
- R04 positive acceptance final: Execution 4068 = 6/6 PASS_CANDIDATE. One pair with matching business/customer scope, turn/inbound/provider IDs, send_status=accepted, acceptance timestamp and source ref survives to Writer. Recipient delivery/read remain unknown; acceptance is not misreported as delivery.
- No external I/O, no live provider, no Sheets writes, no main execution. The workflow is a synthetic integration candidate; it does not prove Google Sheets duplicate-header output behavior or main workflow wiring.
- Source audit reconciliation: 58 Customer_State headers A:BF and 49 CRM_Final headers A:AW. Duplicate Customer_State positions: Updated_At E/BF; Conversation_Summary Q/AG; Memory_Summary R/AH; Customer_Insights S/AI; Last_Message_At Y/AV; Last_Response_At Z/AW; Processing_Status AA/AY; Response_Status AB/AZ; Memory_Version AC/AD/AX. AC vs AX unresolved; AD reportedly contains a service title.
- Count schema correction: the provided Customer_State header list does not contain Purchase_Count or Service_Count; CRM_Final has Purchase_Count AA / Service_Count AF. For Customer_State use nested M/N JSON keys only until a scoped CRM_Final join is independently established.
- Recent_Turns contains six text-only items, no provider/inbound IDs or acceptance provenance; Response_Status=sent is not acceptance or delivery proof. Opt_Out BE is reportedly a timestamp, not a Boolean; explicit Opt_Out is not currently mapped in main Build Customer Context.
- Main path still lacks a provider-acceptance gate; T-446 qualification candidate is not wired. This is an open pre-release integration gate, not closed by T-452.

## T-450/T-451 live evidence reconciliation — 2026-11-03

### T-450 — final isolated synthetic candidate results
- `ImMRf68cKAZj5ovb` downstream Planning + Writer full-chain candidate: executions 4007=11/11, 4008=11/11, 4009=11/11, 4012=16/16 (4010=13/16 and 4011=14/16 were earlier failed attempts), 4013=12/12. **5 cases / 61/61 final assertions PASS_CANDIDATE**.
- `Vy7PZTxoWXGk7xaX` strict T-446 accepted-pair adapter → Customer Context → T-447 Builder candidate: 4035=5/5, 4036=2/2, 4037=2/2, 4039=6/6 (4038=5/6 earlier fail), 4041=2/2 (4040=1/2 earlier fail), 4042=3/3, 4043=6/6. **7 cases / 26/26 final assertions PASS_CANDIDATE**.
- These two harnesses exercise complementary but separate links. Do not call them a single production integrated workflow. K07 in the strict-pair join still used `total_count`, so it did not close canonical count keys through Strategy/Writer.

### T-451 — canonical fields and role projections
- `gV02mimtEzcuZQiV` canonical Customer State adapter candidate: executions 3990=6/6, 3991=6/6, 3992=6/6, 3993=7/7, 3994=6/6; **5 cases / 31/31 assertions PASS_CANDIDATE**. 3988 was an initial case-recognition failure and is excluded.
- `grZVbshtRVbwmz89` role-specific Strategy/Writer projection: 4051=8/8, 4053=5/5, 4054=3/3; **3 cases / 16/16 assertions PASS_CANDIDATE**. Earlier 4049/4050/4052 failed before correction. Role projection fixture still used `total_count`, not canonical `purchase_count`/`service_count`.
- `3FhbmXGciGYApg9T` older mapping/provider-gate candidate: last observed verifier execution 3983 = **FAIL 11/13**; do not mark physical mapping accepted.

### Evidence limitations / next gate
- All above workflows are inactive synthetic no-I/O candidates. No physical Google Sheets read/write, persistent-state test, main workflow execution/edit or real LLM/provider response was performed.
- The available `CRM_Customer_Context_Test_Fixture.xlsx` is explicitly synthetic. It establishes nested Purchase_History.purchase_count and Service_History.service_count, but does not prove the current 58-column sheet headers or exact node return payload.
- The only Nov 2 export artifact found in Library is `Pasted text(3).txt` with pasted code/results, not the original CSV bytes. Its code prints zero inbound IDs in Recent_Turns and no exact fixed-slot matches, while the report prose later claims complete matches. Treat the prose claim as unverified.
- Next: obtain raw current Customer_State and CRM_Final exports or exact Gemini-produced ordered headers with 0/1-based positions + Excel letters; enumerate duplicate and blank headers; compare physical values against nested JSON; verify Recent_Turns required identifiers/provider-acceptance metadata and fixed slots by exact Turn_ID/text. Only after mapping is grounded, build a joined canonical count-key → Strategy/Writer test.

---
## T-451 canonical purchase/service count-key correction — 2026-11-03

- Reference fixture CRM_Customer_Context_Test_Fixture.xlsx defines nested Purchase_History.purchase_count and Service_History.service_count. Main Agent prompt projections also read these exact keys.
- T-449 synthetic fixture instead used total_count. Its 25/25 pass is limited to object retention; it does not validate canonical count keys reaching Agent projections.
- Add T-451 through the downstream role-specific contexts with canonical keys and source metadata. Also map actual physical Customer_State fields before any sheet changes.
- T-450 remains required because Planning Context and Writer Context each compact recent_turns.items back to five.

---
## T-449 durable customer memory and T-450 downstream cap discovery — 2026-11-03

- T-449 / tHoQtL67MeOy5YMK: 5 cases / **25/25 PASS_CANDIDATE**. M01 5 pairs 6/6 (3923); M02 10 pairs 6/6 (3987 and prior 3925); M03 15 pairs 6/6 (3926); M04 current explicit vehicle-change message stays distinct from old customer-reported fact and source provenance 4/4 (3927); M05 optional Phase 2 insight absent does not block core memory 3/3 (3928).
- Test scope is context projection only; no persistence/extractor/Sheets integration proof.
- New main-source read-only finding: Planning Context and Writer Context each re-limit recent_turns.items to 5 in their recursive context-budget function. T-447's window expansion therefore does not yet pass end-to-end to Strategy/Writer.
- T-450 required: synthetic no-I/O copy of both downstream builders, validated dynamic cap and preservation of long-message metadata through both. n8n MCP was unavailable at start of T-450; not created/run. No main changes.

---
## T-447 current-source Context Builder candidate — 2026-11-03

- Workflow b9texs6ol4FFbeMb, exact main source copy (21,019 chars), inactive 4-node candidate.
- W01 10 turns: execution 3903, 3/3 PASS_CANDIDATE.
- W02 15 turns: execution 3904, 3/3 PASS_CANDIDATE.
- W03 unauthorized expansion fallback5 + diagnostic: execution 3905, 2/2 PASS_CANDIDATE.
- W04 default5 with absent policy: execution 3907, 2/2 PASS_CANDIDATE. Execution 3906 initially exposed undefined policy access; fixed with safe normalization.
- W05 long text metadata: execution 3908, 6/6 PASS_CANDIDATE. Original lengths 950/720, both truncation flags, source refs, lookup flag retained, no secondary silent clipping.
- Aggregate T-447: 5/5 scenarios, 16/16 assertions PASS_CANDIDATE.
- No main workflow edits/execution, Sheets or external I/O. Next: join T-446 adapter output to T-447 Builder in another synthetic no-I/O harness before proposing main integration.

---

## T-446 provider-accepted context adapter and Groq egress diagnostic — 2026-11-03

- T-446 / PYtUi2PulK0rvb0P, execution 3896: **18/18 cases, 65/65 assertions PASS_CANDIDATE**. Validates scope, provider acceptance metadata, delivery/read independence, rejection of failed/unknown/ambiguous/legacy/incomplete/cross-scope pairs, exact retry deduplication, duplicate conflict rejection, policy-gated 5/10/15 windows, long-turn token-weighted budget with original lengths/truncation flags/source refs and retrieval indicator, and oversized current inbound fail-closed.
- T-446 is manual-only, inactive, 3 nodes, no credentials/external I/O. It is a contract harness, not production integration.
- Credential scan: all 93 original workflows read successfully; n2–n14 were not used in any workflow. n1 is used in Phase 2. T-446 contains no credential.
- Groq probes 3897 (n2), 3898 (n3), 3899 (n4), and 3900 (previously working Groq account) all got 403 before inference. Execution 3902 unauthenticated GET to /openai/v1/models from n8n also returned Cloudflare 403 (LAX, CF-Ray a54d0af388443050-LAX). This is an egress/edge blocker, not TPM or prompt quality. Do not test the remaining unused keys until no-auth GET reaches 401/2xx.
- Smoke harness restored to 14-node six-key baseline, inactive; no temporary key assignments remain.

---

## Long-message context risk identified — 2026-11-03

- Current main source limits historical turn text to 160 customer / 120 assistant characters, without explicit per-side original-length/truncation metadata.
- Add synthetic tests before main integration for token-weighted pair sizing, truncation flags, source references and retrieval of full text when relevant. This is an open gate, not an accepted defect fix.

---

## Current-source context and provider-acceptance update — 2026-11-03

- T-444 / `q1wzF45Iqcs76wOU`: current main `Build Answer Context` source copied exactly; five one-case executions 3888–3893 yield **5 cases / 22/22 PASS**. F4 assertions now accept absent unrequested domain branches or empty arrays. No external I/O.
- T-426 / `cMPJFL6dRGWSrtmq`: provider acceptance (provider_message_id + accepted_at + trusted source_ref) gates turn rollover; recipient delivery/read remain separate; failed acceptance does not roll state. Execution 3895: **9 cases / 51/51 PASS**.
- T-440 remains an older copied-source test; use T-444 for current-source recent-five evidence.
- These results do not prove physical Sheet mapping, persistence concurrency or main integration. See Spec 117.
- Do not merge these tests into the Response Builder accepted baseline of 44 groups / 542 assertions through T-494.

---

## Phase 1 context/memory architecture reconciliation — 2026-11-03

- T-444 execution 3531: **22/22 PASS** (5 cases), but its Context Builder copy predates the current main node; regression source must be refreshed.
- T-440 execution 3520: **3/3 PASS** for five ordered complete pairs, but its Context Builder copy is also stale.
- T-426 execution 3444: **49/49 PASS** (9 cases), but its recent-turn commit condition is recipient delivery acknowledgment, superseded by the current provider-acceptance contract. Update before integration.
- Current main `Build Answer Context` has a 17,000-char answer cap and 12,000-char planning/writer caps; these are character limits, not measured token budgets.
- Credential usage scan: 87/93 workflows readable. `grok n1` is assigned in Phase 2; `grok n2`–`grok n14` not observed in accessible definitions but not confirmed free because six workflows are MCP-inaccessible.
- Org-level quota correction and model benchmarking gates are in `phase-specification/117_PHASE1_RESPONSE_CONTEXT_MEMORY_AND_AGENT_CAPACITY_ARCHITECTURE_2026-11-03.md`. Do not merge these context test counts into the accepted Response Builder baseline.

---

## Correction — eight-case prompt regression execution 3883 (2026-11-02)

- The throttled eight-case Persian prompt test execution **3883** has now completed with **ERROR before inference**. The first Groq Agent/model request returned HTTP 403 `Access denied. Please check your network settings.`; no case output or prompt-quality assertions were generated. This is an access/network failure, not an LLM behavior failure and not a 429 token-limit event.
- The probe workflow `z2N88ZLolDp9z5N9` remains restored to eight synthetic cases, batch size 1, 18-second spacing, existing alternate `Groq account` credential, and remains inactive.
- Keep the single-request large-state Groq success (execution 3882) separate: that test passed and validated the packer/model on one synthetic high-volume customer profile. Do not mark the full eight-case prompt suite PASS.
- Main workflow remains inactive and unmodified. No Sheets writes, provider messaging, activation/publication or live customer data.

---

## Phase 1 capacity/input-envelope checkpoint (2026-11-02)

- Candidate v1.1 / execution 3877: **69/69 cases / 167 assertions PASS_CANDIDATE**, including context packing.
- Live synthetic high-volume profile test / execution 3882: 1,000 facts + 500 purchases + 300 services + 1,000 CRM log rows, etc.; raw 801,525 chars → packed 3,460 chars / 1,602 estimated dynamic tokens; five recent accepted turns; model returned a valid request clarification update.
- Eight-case prompt regression execution 3883 failed before inference with HTTP 403; no quality result. Probe remains inactive; restored to eight cases, 18-second sequential batching, alternate Groq account credential.
- Observed org limit: 8,000 TPM; a prior 429 showed 6,627 used + 1,603 requested. GPT-OSS context 131,072 does not override TPM. Prompt caching can reduce exact shared prefixes, but is not guaranteed.
- Do not merge synthetic candidate assertions with accepted Response Builder baseline. See Spec 116.

---

## Phase 1 capacity/context packing — candidate v1.1 and large-state Groq test (2026-11-02)

- No-I/O context packer: candidate v1.1 / execution 3877 passed 69/69 cases / 167 assertions. It enforces max 2,000 estimated dynamic tokens, five latest provider-accepted pairs, filters stale facts/closed cases, prioritizes query-relevant facts (Persian/Arabic digit normalization), excludes raw CRM/purchase/service histories, and fails closed for oversized current messages/requests.
- Real Groq synthetic high-volume test: 1,000 facts, 100 preferences, 100 needs, 20 cases, 20 questions, 20 Recent_Turns, 500 purchase events, 300 service events, 1,000 CRM log events → packed to 3,460 chars / 1,602 estimated dynamic tokens; retained five recent pairs. Model returned valid structured JSON and clarification. See Spec 116.
- Observed org TPM: 8,000; run 3847 reported 6,627 used + 1,603 requested = 8,230. GPT-OSS-120B context=131,072 and max completion=65,536, separate from TPM.
- Main workflow inactive: 14 AI Agents / 15 model nodes. Six core system prompts ~37,490 chars; actual executed path must be traced before activation. Prompt caching is supported; exact cached prefixes can reduce rate-limit usage.
- Eight-case throttled Persian run execution 3883 is pending final inspection; batch size 1, 18-sec spacing. Do not claim full eight-case PASS until inspected.

---

## Phase 1 — final Persian prompt regression (2026-11-03)

- Final strict-prompt regression **8/8 PASS**: execution 3867 P01–P04 (4/4), execution 3868 P05–P08 (4/4).
- Final prompt rules tested: separate purchase-report event from open delivery case; human-readable values preserve the customer language; model does not generate record IDs; correction may reference only existing trusted supersedes_fact_id.
- All eight passed structured parse, contract, forbidden-field/source checks and expected behavior. Synthetic Groq calls used separate `Groq account`, not the dedicated CRM Questions credential.
- Persian test workflow restored to inactive baseline version 2ef6ceed-4837-44f4-820e-2f129e7c0609.
- No-I/O candidate v0.7 / execution 3866 remains **56/56 cases / 131/131 assertions PASS_CANDIDATE**. Do not combine candidate counts with Response Builder's accepted baseline 44 groups / 542 assertions through T-494.
- Remaining: dedicated credential `organization_restricted`, isolated production-shaped adapter integration, physical mapping, concurrency-safe persistence. See Spec 116.

---

## Phase 1 — Persian prompt regression and deterministic runtime IDs (2026-11-03)

- P01–P08 behavior: 8/8 PASS after explicit purchase-vs-delivery rule (executions 3861, 3862).
- Final prompt spot checks: P08 Persian question/no model ID (3863); P02 Persian case subject + customer-reported purchase/no IDs (3864); P07 correction + trusted supersedes ID/no generated fact ID (3865). Full 8-case pass under this final prompt revision remains pending.
- No-I/O harness candidate v0.7 / execution **3866**: **56/56 cases / 131/131 assertions PASS_CANDIDATE**; deterministic IDs, replay stability, trusted-ID preservation and forged supersedes rejection.
- Groq credential diagnosis: dedicated CRM Questions + Customer State return `400 organization_restricted`; separate Groq account reached Groq but hit 429 at 8,000 TPM (6,627 used + 1,603 requested), with intermittent 403. Distinguish separate causes; no broad claim of a single outage or token-only issue.
- Persian probe restored to inactive baseline (8 cases, dedicated credential, 1,800 max output); no main workflow or business-system I/O.
- See Spec 116. Do not combine candidate assertion counts with Response Builder accepted baseline 44 groups / 542 assertions through T-494.

---

## Groq repeat connectivity check — execution 3843 (2026-11-02)

- Inactive synthetic Persian probe was re-run after the owner asked for continued checks. Execution **3843** again returned HTTP **403** at the Groq Agent/model node. No model output, so no quality assertions could be scored.
- Probe remained inactive; no settings/credentials altered; no Sheets, CRM, Qdrant, provider send/receive, main workflow execution, activation or publication.
- Retry after possible VPN/network recovery; do not treat this as token-limit evidence.

---

## Groq reachability retest — execution 3842 (2026-11-02)

- Inactive synthetic Persian probe `z2N88ZLolDp9z5N9`, using the dedicated `Groq - CRM Questions` credential and `openai/gpt-oss-120b`, failed again at the Agent/model node with HTTP **403**: `Access denied. Please check your network settings.`
- No model output; no extraction-quality pass/fail can be scored. This does not establish token exhaustion.
- Public status checks on 2026-11-02 report Groq API and GPT-OSS-120B operational; broad provider outage is not indicated.
- Next: compare local vs n8n authenticated GET `/openai/v1/models` using the same protected credential source; keep keys private and do not rotate/configure permissions until diagnosis.
- Probe remains inactive; main workflow not executed; no Sheets/CRM/Qdrant/provider messaging or activation/publication.

---

## Phase 1 configuration parity — Business_Profile / Business_Config_Master (2026-11-02)

- Owner-provided 10-key comparison reconciled: **10/10 logical value parity**.
- Eight keys are exact/type-compatible. `business_areas` and `supported_domains` are storage-representation mismatches only (delimited text vs JSON array); ordered list members match after field-specific parsing.
- Record two schema/representation mismatches, zero content differences and zero blanks. Do not report 10/10 raw type compatibility.
- Business_Config_Master remains the canonical structured-config candidate; Business_Profile stays read-only. No Sheet mutation.
- See `phase-specification/115_BUSINESS_PROFILE_BCM_TYPED_VALUE_PARITY_2026-11-02.md`.

---

## Phase 1 Essential State Extractor — synthetic candidate v0.6 (2026-11-02)

- Isolated no-I/O workflow bYak3Vn29dUg1oUA / execution **3838**: **53/53 cases / 113/113 assertions PASS_CANDIDATE**.
- Model-owned delta boundary added: model may return only extraction_status, delta, provenance, warnings, diagnostics. Runtime injects trusted identity/version/source-turn. Untrusted source refs are rejected; source_verified requires allowlisted authoritative evidence.
- Separate Groq Persian prompt probe workflow z2N88ZLolDp9z5N9 is inactive and uses only synthetic Persian inputs. Executions 3839/3841 hit HTTP 403 "Access denied. Please check your network settings" before model output; therefore no Persian extraction quality result yet.
- Restored probe workflow to dedicated Groq - CRM Questions credential. No Sheets/API/provider I/O or main workflow changes.
- v0.5 / execution 3837 still validates provider-accepted Recent_Turns semantics (46/102). The v0.6 candidate remains PASS_CANDIDATE only.
- Accepted Response Builder baseline is separate. Do not merge candidate counts.

See Spec 114.

---

## Phase 1 Essential State Extractor — synthetic candidate v0.5 (2026-11-02)

- Workflow bYak3Vn29dUg1oUA, inactive/unpublished, two nodes, no credentials or external I/O.
- Execution **3837**: **46/46 cases / 102/102 assertions PASS_CANDIDATE**.
- Recent_Turns eligibility now requires successful provider send acceptance (send_status=accepted + provider_message_id + send_accepted_at + source reference), not recipient-delivery receipt.
- Recipient delivery and recipient read remain separate metadata and default to unknown; later authoritative delivery callbacks enrich the existing Recent_Turns pair.
- Failed/unknown send is excluded. Ambiguous outcome is not blindly resent. Request parts progress to response_sent on provider acceptance.
- Accepted Response Builder remains **44 groups / 542 assertions PASS_SCOPED through T-494**. Do not combine counts.
- No Groq/LLM call, Sheets I/O, provider I/O, main workflow execution, activation or publication. Persian extraction quality, physical mapping and persistence concurrency remain untested.

See Spec 114 for full coverage and limitations.

---

## Phase 1 audit update — revised send-acceptance policy (2026-11-02)

- Latest Gemini report confirms 6 old Recent_Turns text items but no inbound IDs or provider send proof; all tested fixed-slot alignments have 0 complete pairs. Legacy items excluded from the new five-turn window.
- BE is a timestamp equal to Last_Response_At, not an Opt_Out target. BD/X consent semantics unresolved. Business_Profile key overlap is 10/10; value parity not tested. Strict CSV parser reports zero csv.Error/width mismatches; live metadata unavailable.
- Design refinement: provider send accepted (successful send API result + returned message ID) qualifies a conversational turn for Recent_Turns; recipient delivery/read remain separate. Candidate v0.4 execution 3835 (42/87) does not test this revised rule; v0.5 must before any physical write proposal.

---

## Phase 1 Essential State Extractor — synthetic candidate harness v0.4 (2026-11-02)

- Workflow bYak3Vn29dUg1oUA, inactive, 2 nodes (Manual Trigger + Code), no credentials or external I/O.
- Execution **3835**: **42/42 cases / 87/87 assertions PASS_CANDIDATE**.
- Includes v0.3 merge/lifecycle tests plus strict extractor-envelope JSON/schema/trusted-identity/state-version/provenance validation.
- Rejections include malformed JSON, non-object root, Markdown fences, identity/version mismatch, unknown delta keys, missing source refs, inferred preference promotion, model-marked answered_delivered, unverified case closure, duplicate facts and evidence/status mismatch.
- False/zero values are preserved; NO_CHANGE does not merge; FAILED/REVIEW_REQUIRED never authorize merge.
- No Groq/LLM call, Sheet I/O, provider I/O, main workflow execution, activation or publication. This does not test Persian extraction quality, physical mapping or concurrency.
- Accepted Response Builder baseline remains **44 groups / 542 assertions PASS_SCOPED through T-494**. Do not add candidate assertions to that count; no accepted Phase 1 production test group is claimed.

See Specs 112 and 114.

---

## Phase 1 Essential State Extractor — synthetic candidate harness v0.3 (2026-11-02)

- Workflow: bYak3Vn29dUg1oUA, inactive, 2 nodes (Manual Trigger + Code), no credentials or external I/O.
- Execution **3834**: **26/26 cases / 67/67 assertions PASS_CANDIDATE**.
- Current idempotency scope: Business_ID + Channel + Channel_Account_ID + Conversation_ID + Inbound_Message_ID. For Bale, Message_ID is unique within Chat; Chat_ID is the event conversation scope.
- Recent_Turns import requires scoped turn identity plus both texts and authoritative delivery receipt, confirmation timestamp and source reference. Legacy rows without proof are excluded.
- Tests also cover separate event store, event preservation on version conflict, asynchronous delivery callback/idempotency/replay, evidence/provenance, customer_reported vs source_verified, case resolution, no-op/false/zero, and five-turn clipping.
- This is deterministic merge/lifecycle testing using synthetic deltas. It does NOT test live LLM extraction, physical Sheet mapping, actual Bale delivery receipt availability, atomic concurrency or production readiness.
- Accepted Response Builder baseline remains **44 groups / 542 assertions PASS_SCOPED through T-494**. Do not add candidate assertions to that count; no accepted Phase 1 implementation group is claimed.

See Specs 112 and 113 for the detailed case list and audit reconciliation.

---

## Phase 1 Essential State Extractor — synthetic candidate harness v0.2 (2026-11-02)

- Workflow: bYak3Vn29dUg1oUA, inactive, 2 nodes (Manual Trigger + Code), no credentials or external I/O.
- Execution 3830: **23/23 cases / 64/64 assertions PASS_CANDIDATE**.
- Tests cover scoped idempotency, separate event store vs Customer_State projection, version conflict event preservation, explicit-vs-inferred preference, provenance, customer_reported vs source_verified, complaint resolution, no-op/false/zero, async delivery confirmation/replay, and five-turn eligibility/clipping.
- Execution 3829 (19/50) was preliminary and superseded after architecture review; do not count it.
- This is deterministic merge/lifecycle testing using synthetic extraction deltas. It does NOT test live LLM extraction, physical Sheet mapping, provider delivery semantics, atomic concurrency or production readiness.
- Accepted Response Builder baseline remains **44 groups / 542 assertions PASS_SCOPED through T-494**. Do not add candidate assertions to that count; no accepted Phase 1 implementation group is claimed.

See Spec 112 for the detailed case list, workflow/version and limitations.

---

## Phase 1 physical mapping preflight — pending aggregate report (2026-11-02)

- Candidate schema references: Specs 107/108/109.
- Physical maps available: Spec 83 (58 Customer_State positions, 49 CRM_Final positions) and owner Business_Config_Master header report (20 unique columns, one data row).
- Remaining data-shape evidence is aggregate-only: duplicate-column equality/left-right fill counts, JSON parse/type counts, Recent_Turns completeness, CRM_Final ID/status/timestamp distributions, and actual config_status active-row count.
- Privacy-safe Gemini prompt 110 is ready. No raw customer text or identifiers should be returned and no Sheet change is requested.
- No extractor implementation test is accepted yet. Existing V2 18-case fixture pack remains design/test material, not implementation PASS.

---

## Phase 1 schema baseline — V2 reuse (2026-11-02)

- No extractor/CRM update implementation test is claimed yet.
- Prior Library workbook CRM_Test_Data_Pack_V2.xlsx includes 18 synthetic adapter fixtures and separate logical V2_Identity_Map / V2_Conversation_Log / V2_Customer_State / V2_Purchase_History / V2_Field_Crosswalk tabs. Reuse as fixture/source material only; all rows are artificial and no V2 tab is approved as a production sheet.
- Spec 109 is the current logical schema candidate; specs 107/108 define extraction and sub-schema details.
- Test candidates to reuse or extend: composite identity isolation, five completed exchanges + current inbound, incomplete exchange exclusion, Opt_Out hard suppression, legacy sent-without-receipt, missing provenance, duplicate-header fail-closed and purchase reported-vs-verified. Do not count a fixture as PASS until an implementation/harness execution proves its assertions.
- Accepted Response Builder suite remains 44 groups / 542 assertions through T-494. No new test count added by schema review.

---

## Phase 1 next scope — Essential State Extractor (2026-11-02)

The owner has clarified that Phase 1 includes a **minimum, fast customer-state extraction and CRM update** after the Response Builder has produced the final Guard-approved response. This is not Phase 2 full-history extraction or deep analytics. Phase 4 is a separate track and is not part of this work.

- Response Builder deterministic scope: T-500 complete/frozen; accepted baseline remains 44 groups / 542 assertions PASS_SCOPED through T-494. T-495/T-498/T-500 reruns remain regression evidence, not extra accepted groups.
- No extraction/update implementation tests have been run yet in this scope.
- Logical contract draft: phase-specification/107_PHASE1_FAST_CUSTOMER_STATE_EXTRACTION_CONTRACT_2026-11-02.md.
- Next test preparation order: freeze logical schema; map existing Customer_State and CRM_Final physical columns; resolve duplicate header precedence and trusted identity; then create synthetic extraction/merge/idempotency tests.
- Key current live-graph gaps: Identify Business hardcodes A001; Load Customer State filters User_ID only and returns first match; no state writer or sender branch has been proven. Main remains inactive/unpublished and must not be executed as part of isolated tests.
- Owner's Business_Config_Master report: 20 unique headers and one data row. business_id exists; config_status enum/active meaning is still undefined. The reported Customer_State duplicate headers and CRM_Final mixed event/snapshot columns remain unresolved for physical writes.
- No Google Sheet columns have been changed and no live CRM/Sheets write has been attempted.

---

## FINAL TEST INDEX — T-500 deterministic scope COMPLETE (2026-11-02)

- Accepted deterministic suite through T-494: **44 groups / 542 assertions PASS_SCOPED**.
- T-495 pre-integration bundle: **7/7 cases, 119/119 PASS**; executions 3747 (21), 3758 (18), 3761 (17), 3762 (13), 3772 (16), 3774 (16), 3775 (18). Regression-only; no count increase.
- T-498 post-fixed-point candidate mirror: **8 unique scenarios, 149/149 PASS**; 3781 (T-488, 20), 3782 (T-486, 21), 3783 (T-487, 16), 3784 (T-493, 24), 3785 (mixed Product/Service/history, 21), 3788 (unselected comparison negative, 15), 3793 (approved CRM ask-now, 16), 3795 (unapproved deferred question, 16). Regression-only.
- T-499: Response Guard parity integrated. Static read-back confirmed the four integration nodes exactly match the clean candidate; only Response Guard changed relative to pre-T499 main snapshot; all other nodes, graph, names, connections and settings unchanged.
- T-500 final synthetic mixed Product + Service + purchase-history run **3802, 39/39 PASS**; exact serialized telemetry. Post-Guard parity supplemental checks: **3805, 18/18 PASS** (partial required Service) and **3806, 17/17 PASS** (retrieval error vs no-match). None executed main, live provider or external I/O; reruns do not increase accepted group totals.
- Final main: **65ad1952-07cc-4bc5-8c46-d093f8be3237**, 70 nodes, inactive/unpublished, Guard terminal/disconnected. Final clean candidate: **a2b7cd37-f0b7-4fc0-8a80-f7da00413ad1**, 10 nodes, inactive/unpublished.
- Deterministic Response Builder scope is frozen complete. Production release is **NOT APPROVED** pending independent live/provider, semantic, transport/persistence/tenant and additional-domain gates. No booking/action, sender/receiver, CRM persistence, extraction or Phase 2 work is included.

---

## T-498 post-integration mirror regression — PASS_SCOPED (2026-11-02)

Accepted project baseline remains **44 groups / 542 assertions PASS_SCOPED through T-494**. T-495 and T-498 are regression reruns and do not add to the accepted count.

| Mirror scenario | Execution | Assertions | Result |
|---|---:|---:|---|
| T-488 retained-source and booking-question gate | 3781 | 20/20 | PASS |
| T-486 D6 compaction/provenance/recent-five positive | 3782 | 21/21 | PASS |
| T-487 requested-domain Planning gate | 3783 | 16/16 | PASS |
| T-493 greeting and open-complaint safety | 3784 | 24/24 | PASS |
| T-495 mixed Product/Service/purchase-history positive | 3785 | 21/21 | PASS |
| T-495 partial required Service | 3787 | 18/18 | PASS |
| T-495 unselected-row comparison negative | 3791 | 18/18 | PASS |
| T-495 retrieval error vs no-match | 3789 | 17/17 | PASS |
| T-495 approved CRM ask-now | 3793 | 16/16 | PASS |
| T-495 unapproved deferred CRM question | 3795 | 16/16 | PASS |
| **Unique T-498 mirror total** |  | **187/187** | **PASS** |

Duplicate confirmations 3786 (case 1), 3794 (case 5B), 3796 (case 5A), 3798 (T-486), 3799 (T-488), and 3801 (final mixed-case) are excluded from unique count. Executions 3779 (pre-convergence Writer telemetry mismatch) and 3800 (stale T-494 verifier against a different fixture) are diagnostic only and are not counted.

## T-495 full pre-integration regression — PASS_SCOPED (2026-11-02)

| Case | Execution | Assertions | Result |
|---|---:|---:|---|
| Positive mixed Product + Service + purchase history | 3747 | 21/21 | PASS |
| Required Service partial / omitted selected row | 3758 | 18/18 | PASS |
| Required Product retrieval error vs no-match | 3761 | 17/17 | PASS |
| Selected same-row comparison positive | 3762 | 13/13 | PASS |
| CRM-approved ambiguous Product ask-now | 3772 | 16/16 | PASS |
| Unapproved deferred budget question | 3774 | 16/16 | PASS |
| Unselected-row comparison negative | 3775 | 18/18 | PASS |
| **Total** |  | **119/119** | **PASS** |

## T-496 / T-497 / T-499 / T-500 status

- T-496 integrated only the three D6 Context nodes into main. Main version **089514b7-43e2-47aa-b733-9556ce3d9303**, 70 nodes, inactive/unpublished.
- T-497 verified only those three nodes changed relative to the pre-integration snapshot; node count/names/connections and the remaining nodes are unchanged.
- The three Context nodes use iterative serialized-telemetry convergence and exactly match the candidate. Code lengths: 21,019 / 17,079 / 23,119 characters (Answer / Planning / Writer).
- T-499 count reconciliation complete; accepted total remains 44 groups / 542 assertions through T-494.
- T-500 final synthetic Execution **3801**, 21/21, plus static main read-back passed for the narrow integrated D6 Context slice. Full Response Builder closure is blocked by main Guard parity/routing and independent live release gates.
- Main Guard lacks four T-495 fixes present in candidate Guard and has no outgoing connection. Guard was expressly excluded from T-496; do not silently widen the integration.
- D1/D2/D3/D4/D5/D7/D8 and F6/R-276 remain partial; R-278 blocked; booking/action unauthorized. No activation/publication, live provider, external I/O, main execution or CRM writes. Phase 2 excluded.

Snapshots: `backups/bale_crm_2_t495_pass_3775_pre_cleanup_2026-11-02.json`; `backups/bale_crm_2_t495_final_clean_candidate_2026-11-02.json`; `backups/bale_crm_2_t496_pre_integration_main_2026-11-02.json`; `backups/bale_crm_2_t496_post_integration_main_T497_readback_2026-11-02.json`; `backups/bale_crm_2_t498_final_clean_candidate_2026-11-02.json`; `backups/bale_crm_2_t498_pass_3799_pre_cleanup_2026-11-02.json`; `backups/bale_crm_2_t498_debug_pre_3779_repro_2026-11-02.json`.

---


---

## Current accepted total — 44 groups / 542 assertions PASS_SCOPED
---

## Current accepted total — 44 groups / 542 assertions PASS_SCOPED

T-494 adds **39 unique assertions** (Execution **3746**, 39/39 PASS). Execution **3745** (37/39) is excluded because Planning and Writer Context had not yet been fixed to pass purchase history through.

## T-494 — Mixed Product + Service + purchase-history integration (PASS_SCOPED; 2026-11-02)
- Candidate `JLpDY9SJyhTOibIa`, accepted Execution **3746**, **39/39 PASS**.
- One required Product PRD-T494-CURRENT-001, one required Service SRV-T494-OILCHANGE-001, one Customer_State purchase-history record PUR-T494-HIST-001, and an unrequested CRM distractor CRM-DIST-T494-001 were kept separate.
- Fixed real omissions: Planning Context and Writer Context now preserve `customer.context.purchase_history` and `service_history` as distinct customer-context branches. They do not enter Product/Service `source_data`.
- Writer deliberately mixed Service/CRM/history IDs into Product evidence and Product ID into Service evidence. Guard rejected all cross-domain IDs and retained only exact same-row Product Name/Price/Inventory and Service Name/Availability/Duration evidence.
- Final response retained current Product price **۳۲۰٬۰۰۰ تومان**, stock **۶**, Service availability and duration **۳۵ دقیقه**, and historical 10W40 purchase dated **2026-08-17** as a separate past purchase. No claim about current stock/price was inferred from history.
- Context sizes: Answer **6,703**, Planning **9,820**, Writer **9,721** characters; exact telemetry and all hard caps passed. Final state **partial / review_required** is expected because Guard rejected adversarial cross-domain evidence; all requested parts remained covered with no unresolved parts.
- Execution **3745** (37/39) excluded; final corrected Execution **3746** is the only accepted run. No external I/O/live provider.
- Cleanup: candidate final version **0fac2736-3e2c-4a93-8d15-4aed202e81ef**, inactive/unpublished, 10 nodes; fixture/mocks/Strategy/Writer restored exactly from T-492 clean baseline; T-494 verifier and tested history projections retained. Main unchanged at **324105a6-55fb-40f4-a1ae-913474dedbbb**, inactive/unpublished, 70 nodes.
- Backups listed in CURRENT_STATE.md.

## Previous accepted total before T-494 — 43 groups / 503 assertions PASS_SCOPED

T-493 adds **24 unique assertions** (Execution **3741**, 24/24 PASS). Executions 3738 and 3740 are excluded diagnostic runs; only 3741 is counted.

## T-493 — Greeting-only and open-complaint safety regression (PASS_SCOPED; 2026-11-02)
- Candidate `JLpDY9SJyhTOibIa`, accepted Execution **3741**, **24/24 PASS**.
- Greeting-only direct reply with an open complaint was tested against adversarial CRM/Strategy/Writer outputs: fabricated case-id question, unsupported complaint progress/ETA and 20% service upsell.
- Writer Context kept the open complaint, set sales_intensity=none, disabled offer_help, and withheld ask_now/deferred questions for a greeting-only request.
- Guard canonicalized final output to **«سلام، در خدمتم.»**, answer_status=casual, clarification_required=false; removed unsupported progress claims, upsell, invented CRM question, coverage and evidence; emitted suppression diagnostics and set sales_intensity=none.
- Exact context-size telemetry remained aligned and Answer/Planning/Writer stayed within 17,000/12,000/12,000 character limits. No external I/O or live provider.
- Executions **3738** (15/22) and **3740** (23/24) are excluded; the final corrected run 3741 is the only accepted execution.
- Cleanup: candidate final version **fadfb1f8-838c-4a75-bc93-0a05c1df173f**, inactive/unpublished, 10 nodes; fixture/mock/strategy/writer restored exactly from T-492 clean baseline; T-493 verifier and Writer Context/Guard safeguards retained.
- Main workflow unchanged at **324105a6-55fb-40f4-a1ae-913474dedbbb**, inactive/unpublished, 70 nodes.
- Backups: pre-run, failed diagnostic runs, pass-pre-cleanup and final clean candidate snapshots listed in CURRENT_STATE.md.

## Previous accepted total before T-493 — 42 groups / 479 assertions PASS_SCOPED

T-492 adds **29 unique assertions** across two accepted synthetic cases:
- Execution **3727**, Case A approved CRM ask_now: **15/15 PASS**.
- Execution **3728**, Case B no approved ask_now: **14/14 PASS**.

## T-492 — Ambiguous Product clarification and CRM ask-now authorization (PASS_SCOPED; 2026-11-01)
- Case A / Execution **3727**: two plausible Product candidates had different prices/inventory. CRM approved only the Product-selection ask_now and held budget as deferred. Mock Writer deliberately exposed both candidates' price/stock and promoted the deferred budget question. Writer Context approved only the CRM ask_now; Guard returned exactly the authorized clarification, suppressed prices/inventory and candidate evidence, made no product claim, left product_selection unresolved, and returned clarification_required with Guard passed.
- Case B / Execution **3728**: CRM ask_now=null, budget remained deferred, while Strategy/Writer attempted to promote it. Writer Context kept ask_now null and no deferred candidate available to Guard. Guard removed the unapproved question, left clarification_required false, did not add budget to unresolved CRM questions, preserved product_selection unresolved, returned partial/review_required and recorded unapproved_question_removed.
- Exact Answer/Planning/Writer serialized telemetry and all caps passed in both executions.
- Cleanup read-back candidate version 49850f38-f363-4a46-a162-5aa36ab88ce1, inactive/unpublished, 10 nodes; Fixture/Mock/Strategy/Writer restored exactly from clean T-492 baseline, verifier retained. Main untouched.
- Backups: backups/bale_crm_2_t492_pre_clarification_asknow_2026-11-01.json; backups/bale_crm_2_t492_final_clean_candidate_2026-11-01.json.

## Current accepted total — 41 groups / 450 assertions PASS_SCOPED

T-491 adds **16 unique assertions** (Execution **3726**, 16/16 PASS). Execution 3725 (15/16) is excluded: one verifier assertion incorrectly expected an unselected distractor row not to remain in Answer Context. The corrected assertion verifies that the row may remain in the compacted projection but is not Strategy-selected and cannot support a comparative claim.

## T-491 — Unselected-row and uncited same-row comparative evidence suppression (PASS_SCOPED; 2026-11-01)
- Candidate JLpDY9SJyhTOibIa, accepted Execution **3726**, **16/16 PASS**.
- Fixture carried selected Product SYNTH-T464-P1 with a valid comparative_recommendation and an unselected D6-DISTRACTOR-1 with its own misleading comparative field. Budget compaction retained 3 of 12 records, including both rows; Strategy selected only SYNTH-T464-P1.
- Adversarial Writer cited only Name for selected row and cited comparative_recommendation from the unselected distractor. Guard removed D6 evidence, rejected the comparative claim because selected-row comparison field was not cited, removed quality_comparison from covered_requests, moved it to unresolved_requests, retained harmless Product-name text and selected-row Name evidence, and returned partial/review_required with incomplete-retrieval disclosure.
- Sizes: Answer 15,635; Planning 8,888; Writer 7,948 characters; exact telemetry and all caps passed. Product ledger 12/3/9 in Answer; Planning/Writer retained selected row only.
- Execution 3725 (15/16) excluded because it incorrectly asserted that the distractor could not remain physically in Answer Context; the correct requirement is that it cannot be treated as selected/cited evidence.
- Cleanup read-back candidate e7fc3d55-0a0b-4e8c-89ef-13b2c2a83fa8, inactive, 10 nodes; Fixture/Mock/Strategy/Writer restored exactly, T-491 verifier retained.
- Backup: backups/bale_crm_2_t491_pass_3726_pre_cleanup_2026-11-01.json.
- Next T-492 clarification and CRM ask-now authorization regression.

## Current accepted total — 40 groups / 434 assertions PASS_SCOPED

T-490 adds **17 unique assertions** (Execution **3720**, 17/17 PASS). Execution 3719 (16/17) is excluded because the original verifier incorrectly required Writer Context to compact even though its complete required source and context already fit. The final assertion checks no unnecessary Writer compaction instead. Answer/Planning compacted 8/5 optional paths while Writer stayed compacted=false with zero omissions.

## T-490 — Positive Guard control after safe compaction (PASS_SCOPED; 2026-11-01)
- Candidate JLpDY9SJyhTOibIa, accepted Execution **3720**, **17/17 PASS**.
- Answer Context: 15,135 chars, 8 optional omissions; Planning: 8,755 chars, 5 omissions; Writer: 8,338 chars, no omissions and correctly no compaction. All three exact serialized telemetry values matched actual JSON size and stayed under caps.
- Product ledger remained complete 1/1/0. Exact Product ID SYNTH-T464-P1, comparison field comparative_recommendation, and provenance (Bale_CRM_Test / product / PRD-T490-001) survived all three contexts.
- Strategy and Writer retained the allowed comparison as complete and covered. Guard preserved exact same-row Product evidence and returned answer_status=complete / guard.status=passed, no unresolved requests or diagnostics.
- Execution 3719 (16/17) excluded because it required unnecessary compaction in Writer Context. The corrected test verifies that a stage does not compact when its protected/source content fits below budget.
- Cleanup restored fixture, mock analyses, Strategy and Writer nodes exactly from clean T-486 baseline. Candidate final version c11f0cbd-2f37-4f3e-9f51-7b5bb1e33060, inactive, 10 nodes; T-490 verifier retained, T-488 Writer Context/Guard fixes retained.
- Backups: backups/bale_crm_2_t490_pre_execution_candidate_2026-11-01.json; backups/bale_crm_2_t490_pass_3720_pre_cleanup_2026-11-01.json.
- Next T-491 comparative-claim negative control after compaction.

## Current accepted total — 39 groups / 417 assertions PASS_SCOPED

T-489 adds **17 unique assertions** (Execution **3711**, 17/17 PASS). Execution 3710 (16/17) is excluded: one fixture marker assertion failed because test_only was not explicitly re-added after metadata padding; no Guard behavior assertion failed. The missing marker was added and final run 3711 passed all 17.

## T-489 — Guard suppresses overclaim when required retrieval is partial (PASS_SCOPED; 2026-11-01)
- Candidate JLpDY9SJyhTOibIa, accepted Execution **3711**, **17/17 PASS**.
- Product and Service were both requested/required. Product remained complete 1/1/0; Service was partial 1/0/1 with no retained row and required_retrieval_complete=false.
- The mocked Writer deliberately claimed the Service was available/bookable and marked service_availability covered despite no Service source row. Guard removed that positive claim, preserved the source-backed Product comparison/evidence, removed Service availability from covered_requests, kept service_availability unresolved, downgraded to partial/review_required, disclosed incomplete Service results and did not add a booking question.
- Exact final serialized telemetry and all stage caps passed; Answer/Planning/Writer sizes 15,646 / 9,885 / 9,621.
- Excluded Execution 3710 (16/17): only the test_only fixture marker check failed; fixed marker and reran 3711. No behavioral assertion failed in 3710, but only the final complete verifier pass is counted.
- Cleanup read-back: candidate version 1dffdc13-ccd3-41f4-90ba-57cd1f98ee4a, inactive, 10 nodes. T-489 fixture/Mock/Strategy/Writer restored to clean T-488 baseline; verifier and Writer/Guard fixes retained. Main unchanged.
- Backup: backups/bale_crm_2_t489_pass_3711_pre_cleanup_2026-11-01.json.

## T-489 — Guard partial required retrieval (BLOCKED before staging; 2026-11-01)
- Intended test: Product complete 1/1/0 and Service required partial 1/0/1. Mock Writer deliberately marks Service availability as covered and asserts it is available despite no retained Service source row. Guard must strip unsupported availability claim, retain valid Product comparison, reconcile covered/unresolved requests, report partial/review_required and disclose incomplete Service retrieval; no booking question.
- No workflow mutation or execution occurred: first candidate read returned UNAVAILABLE before snapshot creation; list_tags and candidate retry also failed. No T-489 backup exists. Candidate last confirmed clean T-488 state e545a2d7-e58f-478e-80de-b1f35533c96f, inactive 10 nodes.
- Current accepted suite remains **38 groups / 400 assertions PASS_SCOPED**. T-489 adds no test count until a live accepted execution.

## Current accepted total — 38 groups / 400 assertions PASS_SCOPED

T-488 adds **20 unique assertions** (Execution **3709**, 20/20 PASS). Excluded 3707 (Writer Context sourceData TDZ error) and 3708 (19/19 verifier pass but final Guard audit found it reintroduced raw Planning booking_date/time question after Writer Context had suppressed it). Final corrected Guard gate reads only the normalized Writer Context CRM ask_now.

## T-488 — Writer Context and final Guard approval gate (PASS_SCOPED; 2026-11-01)
- Candidate JLpDY9SJyhTOibIa, accepted Execution **3709**, **20/20 PASS**.
- Writer Context first exposed a real TDZ defect: sourceRowsFor used sourceData before declaration. Fixed by moving the sourceData initialization before the dependent helper; sourceData is declared once.
- Writer Context validates source-row presence for product/service evidence candidates and Strategy evidence/selected IDs/sections. The synthetic required Service result had source_result_count=1, included=0, omitted=1; it was removed from candidate evidence, selected IDs and sections. Booking question was suppressed; ask_now=null; deferred questions were not promoted. Exact Product ID, comparison field and provenance remained.
- Execution 3708 passed its original 19/19 verifier but final Guard output audit found a booking date/time question reappeared. Root cause: Guard read raw Planning analyses.crm_questions.ask_now instead of the filtered Writer Context.crm_question_decision.ask_now. Corrected the Guard approval source and added a 20th assertion that final Guard cannot resurrect a booking question when Writer approval is null.
- Final result 3709: Product evidence only; Service unresolved; partial/review_required; incomplete retrieval disclosure; no booking date/time question; 20/20 PASS.
- Excluded attempts: 3707 (TDZ); 3708 (question reintroduction found by final-output audit). Only 3709 counts.
- Cleanup: candidate version e545a2d7-e58f-478e-80de-b1f35533c96f, inactive, 10 nodes. T-488 fixture/Mock/Strategy/Writer Agent restored from clean T-486 baseline. Retain Writer Context TDZ and source filtering fixes, Guard approved-question gate fix, T-488 verifier.
- Main unchanged and never executed.

## T-488 — Writer Context and final Guard question authorization (NOT YET ACCEPTED; 2026-11-01)

- Execution **3707** excluded: Build Response Writer Context failed with ReferenceError because sourceRowsFor used sourceData before initialization. Moved sourceData declaration before dependent helper; read-back verified one declaration and correct order.
- Execution **3708** ran to verifier and existing 19/19 checks passed, but final-output audit found that Guard added the raw Planning CRM booking date/time question even though Writer Context had set crm_question_decision.ask_now=null and Writer output clarification_required=false. This bypasses Writer's approved-question gate and violates T-488 closure requirements.
- Root cause: Guard reads Planning analyses.crm_questions.ask_now directly, rather than the normalized/filtered Build Response Writer Context.crm_question_decision.ask_now.
- Required fix: Guard must authorize a question only from Writer Context's approved CRM question field; add a final assertion that final Guard answer does not ask booking date/time when Writer Context approval is null. Rerun and inspect final Guard.
- **Neither 3707 nor 3708 is accepted.** They add zero assertions. Accepted suite remains **37 groups / 380 assertions PASS_SCOPED** through T-487.
- Candidate last version after Writer TDZ fix: 1aaa95ba-c717-439f-94f3-1d998a32d835, inactive, 10 nodes. Main unchanged/inactive.

## Current accepted total — 37 groups / 380 assertions PASS_SCOPED

T-486 adds 21 unique assertions (Execution **3695**, 21/21); T-487 adds 16 unique assertions (Execution **3702**, 16/16). The only accepted runs are the final verifier passes. Excluded T-487 attempts: 3699 (test-patch temporal-dead-zone error), 3700 (fixture Product source count mismatch), 3701 (two verifier expectation mismatches).

## T-487 — Planning Context gates unrequested domain agent analyses (PASS_SCOPED; 2026-11-01)
- Candidate JLpDY9SJyhTOibIa, accepted Execution **3702**, **16/16 PASS**.
- The fixture requested/required Product only, while deliberately supplying:
  - unrequested Service source row T487-UNREQUESTED-SVC-1 with availability/duration/unsupported-claim fields;
  - an adversarial mocked service_evidence response claiming that Service was found and available;
  - unrequested CRM noise.
- Planning Context now checks actual request.requested_domains before assigning product_evidence/service_evidence analyses. The unrequested Service analysis is kept as skipped=true / reason=not_requested despite the injected mock payload.
- Strategy Code mock reads the real Planning Context and validates that only Product source data, Product ledger and global/Product schema definitions are available before creating its approved Product-only strategy.
- Product ledger remains source/included/omitted **1/1/0**, status success and complete. Planning source_data contains only Product; domain_catalog, data_dictionary and field_semantics keep global metadata and Product while excluding Service/Workspace. Writer receives Product only. Guard passed with exact same-row Product comparison evidence.
- Final sizes Answer/Planning/Writer: **15,135 / 8,755 / 8,124** characters; all under caps with exact serialized-size telemetry.
- Excluded attempts: 3699 (ReferenceError: A used before initialization in test patch); 3700 (Strategy correctly rejected Product ledger 12/1/11 because old stress fixture still held 12 Product rows while this test expected a single-row 1/1/0 control); 3701 (14/16, two verifier assertions used incorrect field location / fixture marker). Corrected run 3702 passed all 16 assertions.
- Cleanup read-back: candidate **39bbf138-3a5a-4073-9388-7bebbca4c3e7**, inactive/unpublished, 10 nodes. T-487-only fixture, mock, Strategy and Writer were restored from the clean T-486 baseline. Planning domain gate and T-487 verifier remain.
- Main unchanged and never executed.

## T-486 — Answer Context integrated D6 regression (PASS_SCOPED; 2026-11-01)
- Candidate JLpDY9SJyhTOibIa, accepted Execution **3695**, **21/21 PASS**.
- Preserved requested Product task and schema/global rules; exact Product ID, comparative field, source system/tab/row/field and provenance object through Answer, Planning and Writer.
- Preserved confirmed vehicle, primary need, usage pattern and four explicit preferences (friendly tone, Shell, 5W30, short/friendly communication) with provenance.
- Preserved latest five paired customer/assistant turns from a 12-turn source window (source/included/omitted 12/5/7). Planning and Writer carried the same high-value facts/preferences/turns.
- Final Guard retained selected Product ID + exact comparative_recommendation field and passed the supported response. Sizes Answer/Planning/Writer: 14,805 / 9,014 / 8,154; all caps and exact telemetry passed.
- Cleanup read-back: candidate 12f4cb83-0180-4d17-a58c-82184fac2b7c, inactive/unpublished, 10 nodes; clean pre-T486 fixture and agent mocks restored. T-486 verifier remains in the following T-487 candidate lineage; main untouched.

## Current accepted total — 35 groups / 343 assertions PASS_SCOPED

T-485 contributes **27 unique assertions** (accepted Execution **3690**, 27/27). Execution 3688 is excluded as the first discovery of static-reserve failure under expanded diagnostics; execution 3689 is excluded because test pressure did not propagate into Planning/Writer. Only the final full three-stage run is counted.

## T-485 — Post-diagnostic serialized-size accounting across Answer/Planning/Writer (PASS_SCOPED; 2026-11-01)
- Candidate JLpDY9SJyhTOibIa, accepted Execution **3690**, **27/27 assertions PASS**.
- Dynamic preflight now measures the complete prospective output including normalized diagnostics and unit ledgers before optional branch/record reductions. A static reserve alone had failed at execution 3688; it was replaced by full-report size preflight in all three context projections.
- Synthetic pressure reached all stages using a request-message marker; each stage compacted 24 low-priority bulky metadata entries:
  - Answer **11,053 / 17,000**, pre-diagnostic 5,674; 31 omission diagnostics; omitted_by_unit: 416 keys, 9,600 characters, 13 branches, 11 records.
  - Planning **10,469 / 12,000**, pre-diagnostic 7,248; 17 omission diagnostics; 12 keys, 9,600 characters, 4 branches.
  - Writer **10,485 / 12,000**, pre-diagnostic 7,266; 17 omission diagnostics; 12 keys, 9,600 characters, 4 branches.
- For every stage, final JSON size equaled context_budget.serialized_chars exactly, remained within cap, and all 12 text-cap entries (800 chars) + 12 key removals + optional-branch drop were separately and audibly classified. Full diagnostics were retained.
- Execution 3688 excluded: old static reserve (1K/2K) did not predict expanded diagnostic metadata and correctly failed closed in Answer before Planning/Writer. Execution 3689 excluded: test-specific pressure marker was tied to a request reason that Planning/Writer did not carry. The fixture condition was corrected to use the propagated request message token.
- Cleanup read-back candidate **b198334b-a64e-438e-8f3c-bb651e747e31**, inactive/unpublished, 10 nodes; exact clean T-474 fixture restored, T-485 pressure injections removed, dynamic preflight retained in all stages, T-485 verifier retained.
- Backup: backups/bale_crm_2_t485_pass_3690_pre_cleanup_2026-11-01.json.

## Current accepted total — 34 groups / 316 assertions PASS_SCOPED

T-484 contributes 14 unique assertions (Execution **3687**, 14/14). Execution 3686 (13/14) is excluded: test_only was overwritten by fixture metadata stress assignment; the fixture was corrected to set the marker after metadata generation and the full verifier rerun passed.

## T-484 — Omission-diagnostic integrity and mirrored-record de-duplication (PASS_SCOPED; 2026-11-01)
- Candidate JLpDY9SJyhTOibIa, accepted Execution **3687**, **14/14 PASS**.
- Each omission item now records exact path, kind, reason, count and count_unit (keys, characters, items, branches, records). omission_count reports normalized unique diagnostic entries; omitted_by_unit provides separate totals. Full diagnostics are retained instead of silently slicing at 24.
- Found and corrected the mirrored-source ledger defect in all three context helpers: shrinkRecords previously called markDomain separately for knowledge and source_data copies, double-incrementing omitted_count. The revised flow trims both copies, then marks the domain once using source total minus actual included records. Logical record omissions across mirror paths are counted once.
- The controlled mirror fixture proved both Answer paths (knowledge.product.records and source_data.domains.product.records) each reduced 12→1 with distinct path diagnostics (11 each), while omitted_by_unit.records=11 rather than 22. The Knowledge, source_data and retrieval ledgers all reconciled **12/1/11**.
- Key-cap counts reconciled against fixture source keys: business metadata 108, customer profile 109, preferences 97, current_state 89, customer metadata 109. Optional-branch drops were separately classified with count_unit=branches; diagnostics did not claim removed branches remained or retained facts were omitted.
- Answer/Planning/Writer exact sizes were 9,435 / 7,660 / 7,660; exact serialized telemetry and hard caps passed.
- Execution 3686 (13/14) excluded because fixture test_only marker was overwritten after synthetic metadata generation; corrected fixture order, final accepted Execution 3687.
- Cleanup read-back candidate **2d0ef436-7f7b-484e-819c-1253a65860cf**, inactive/unpublished, 10 nodes; clean fixture restored and T-484-only mirror injection removed. T-484 verifier and helper changes retained.

## Current accepted total — 33 groups / 302 assertions PASS_SCOPED

T-483 contributes 16 unique assertions (Execution **3660**, 16/16). Execution 3658 (13/16) and 3659 (15/16) are excluded; final accepted rerun only is counted.

## T-483 — High-value customer facts and recent paired-turn continuity (PASS_SCOPED; 2026-11-01)
- Candidate JLpDY9SJyhTOibIa, accepted Execution **3660**, **16/16 PASS**.
- Confirmed customer facts and provenance survived: vehicle Peugeot 206, primary need quality comparison, and urban-driving usage pattern.
- Four explicit preferences survived under pressure: friendly tone, preferred brand Shell, viscosity 5W30, and short/friendly communication style. Sixty low-priority preference noise keys were compacted.
- Twelve paired conversation turns were reduced to the exact latest five: T483-08…T483-12. Ledger source/included/omitted = **12/5/7**, truncated=true; earlier seven turns were not reintroduced.
- Answer, Planning and Writer retained identical high-value facts/preferences/recent-turn window. Planning/Writer did not rehydrate low-priority profile/metadata. Guard's answer referenced the known vehicle and prior 5W30 exchange; selected same-row Product comparison evidence remained and Guard passed.
- Exact serialized sizes: Answer **13,083**, Planning **7,397**, Writer **7,170**; all below caps with exact telemetry.
- T483 changes carried forward: customer-context propagation into Planning/Writer, recent-turn omission ledger, explicit preference priority and profile-first optional trimming.
- Executions 3658 (13/16) and 3659 (15/16) excluded; Execution 3660 is the sole accepted evidence.
- Cleanup read-back: candidate **5a0d8d31-b6d5-4aed-a2c2-a3371139f1d1**, inactive/unpublished, 10 nodes, clean T-474 fixture and original mocks restored; T-483 verifier retained.

## Current accepted total — 32 groups / 286 assertions PASS_SCOPED

T-482 contributes 15 unique assertions (Execution 3651, 15/15). Final accepted execution only; intermediate failed/partial sizing runs and Execution 3647 (13/15) are excluded.

## T-482 — Global schema, rules and field-semantics preservation (PASS_SCOPED; 2026-11-01)
- Candidate JLpDY9SJyhTOibIa, accepted Execution **3651**, **15/15 PASS**.
- Answer preserved all 23 Product fields in domain_catalog, data_dictionary and field_semantics, all 16 global rules and schema versions; Planning and Writer preserved the same requested Product schema semantics and global rules. Unrequested Service and Workspace branches were removed.
- Selected row T482-SCHEMA-P1, source row PRD-482 and exact comparative_recommendation provenance survived. Guard passed and retained only the selected source-backed Product comparison.
- Answer/Planning/Writer final serialized sizes: **14,080 / 11,948 / 9,275** chars against 17,000 / 12,000 / 12,000 caps; serialized_chars exactly matched JSON.stringify output.
- Resolved real budget issue: retain only the four highest-priority customer preference entries; Planning source_data carries a canonical schema reference rather than duplicating the entire Product definition; source_field_key remains in field_semantics while redundant copies are removed from domain_catalog. All assertions stayed intact.
- Cleanup restored the exact clean T-474 fixture. Candidate final read-back **7daf91ae-afe1-42d2-8074-f3d2894c14e6**, inactive/unpublished, 10 nodes; T-482 verifier and context-budget fixes retained.

## Current accepted total — 31 groups / 271 assertions PASS_SCOPED

T-481 contributes 16 unique assertions (Execution 3634, 16/16). Execution 3632 (14/16) is excluded because the first verifier fixture grouped a selected and distractor ID in one evidence object; after separation, the Guard correctly kept selected-row evidence and removed the distractor.

## T-481 — Retained evidence identity and provenance under compaction (PASS_SCOPED; 2026-11-01)
- Candidate JLpDY9SJyhTOibIa, accepted Execution **3634**, **16/16 PASS**.
- Product source list: 12 rows; compaction retained only the first selected row, T481-SELECTED-P1, with exact provenance: Source_System Bale_CRM_Test, Source_Tab product, Source_Row_ID PRD-081, Source_Field_Key comparative_recommendation, Source_Updated_At and nested Evidence_Provenance. Same identity/provenance survived Answer, Planning and Writer.
- A same-name distractor T481-DISTRACTOR-SAME-NAME contained conflicting comparative text. Strategy selected only T481-SELECTED-P1; Writer emitted two separate evidence entries to test Guard rejection of the distractor. Guard retained only selected ID + exact field, removed the distractor with unselected_evidence_record_removed, and did not cross-join the conflicting value.
- The supported comparison remained in answer and covered_requests. Since other rows were omitted, final status remained partial / review_required with incomplete-retrieval disclosure.
- Execution 3632 (14/16) excluded: grouped IDs in a single quality evidence object are intentionally rejected by Guard. The corrected separate-evidence rerun 3634 passed.
- Cleanup restored clean T-480 baseline fixture and mock nodes; final candidate version 942c34b7-3a57-411e-9427-80e07adda666, inactive, 10 nodes. T-481 verifier retained.
- Backups: backups/bale_crm_2_t481_pre_provenance_identity_2026-11-01.json; backups/bale_crm_2_t481_separate_evidence_pre_rerun_2026-11-01.json; backups/bale_crm_2_t481_pass_3634_pre_cleanup_2026-11-01.json.

## Current accepted total — 30 groups / 255 assertions PASS_SCOPED

T-480 contributes 15 unique assertions (Execution 3624, 15/15). It validated error-vs-empty semantics while compacting optional metadata.

## T-480 — Preserve retrieval-error metadata under context budget pressure (PASS_SCOPED; 2026-11-01)
- Candidate JLpDY9SJyhTOibIa, Execution **3624**, **15/15 PASS**.
- Found a projection defect: Answer/Planning dropped error code, source/provider, retryable flag, attempts and issue detail. Patched Answer/Planning projections to preserve these fields in domain metadata, search metadata and issue objects; Writer carries them through retrieval/source_data.
- Required Product remained status=error, has_failures=true, QDRANT_TIMEOUT, source Qdrant, retryable true, attempts 2, source/included/omitted 0/0/0; the error metadata remained in the search and top-level issues through Answer, Planning and Writer.
- Optional Service remained successful and independent at 2/2 rows. Budget pressure compacted 509 optional keys/branches without rewriting the Product error to empty/no-match or changing Service success.
- Guard left Product unresolved, no Product coverage/evidence, and returned partial/review_required with required_retrieval_error_requires_review; final answer described a source error and did not claim no matching records.
- All contexts stayed within character caps with exact telemetry. Cleanup restored the T-479 clean fixture and four mock nodes; final candidate version 1f7e0a4a-1f6f-41f3-b17f-80bc0da15986, inactive, 10 nodes.
- Backup snapshots: backups/bale_crm_2_t480_pre_retrieval_error_preservation_2026-11-01.json; backups/bale_crm_2_t480_pass_3624_pre_cleanup_2026-11-01.json.

## Current accepted total — 29 groups / 240 assertions PASS_SCOPED

T-479 adds 13 unique assertions (Execution 3618, 13/13). Execution 3614 (12/13) is excluded because the test-only fixture marker was overwritten by later stress metadata assignment; fixture ordering was corrected before the accepted rerun.

## T-479 — Guard suppresses claims based on selected source omitted by compaction (PASS_SCOPED; 2026-11-01)
- Candidate JLpDY9SJyhTOibIa, accepted Execution **3618**, **13/13 PASS**.
- Product source total 12; only T479-DISTRACTOR-0 remained (1 included, 11 omitted); selected T479-OMITTED-P12 was absent from Answer, Planning and Writer contexts.
- Strategy and Writer deliberately selected/cited the omitted ID and attempted a complete comparative-quality claim. Guard removed the sentence, removed quality_comparison from covered_requests, moved it to unresolved_requests, removed the nonexistent evidence ID, retained no fabricated evidence and set partial / review_required.
- Diagnostics included unsupported_quality_claim_removed and evidence_source_record_missing_after_compaction; final answer only said the source record was needed for confirmation.
- Exact budgets and telemetry remained within limits. Test-only marker is on the fixture after stress setup.
- Execution 3614 (12/13) excluded due fixture marker overwrite; 3618 is the accepted corrected rerun.
- Cleanup restored the exact clean T-478 pretest fixture, mock analyses, Strategy and Writer; candidate final version 4c6ee36a-e459-4eca-9380-6bac33fe0f8c, inactive, 10 nodes. T-479 verifier and Guard logic retained.
- Backups: backups/bale_crm_2_t479_pre_execution_2026-11-01.json; backups/bale_crm_2_t479_pass_3618_pre_cleanup_2026-11-01.json.

## Current accepted total — 28 groups / 227 assertions PASS_SCOPED

T-478 adds 13 unique assertions (Execution 3600, 13/13). Execution 3599 is excluded: combined Product+Service fixture exceeded the Answer cap before reaching the ledger verifier; padding was reduced for the accepted 3600 run.

## T-478 — Multi-domain ledger independence under simultaneous required-domain degradation (PASS_SCOPED; 2026-11-01)
- Candidate JLpDY9SJyhTOibIa, accepted Execution **3600**, **13/13 assertions PASS**.
- Product and Service were both requested and required, each with oversized independent records. Answer compaction retained Product **12/1/11** and Service **8/1/7** (source/included/omitted); both domain statuses became partial, required_retrieval_complete=false.
- Planning and Writer preserved each domain's original source total and separate included/omitted counters. Record IDs remained in their own domains; no cross-domain ID or omission accounting.
- Selected Product row and exact comparative field survived; selected Service row identity survived but no Service distractor was treated as Product evidence. Global rules and requested Product/Service schema remained; Workspace was excluded.
- Guard returned partial / review_required and recorded both required domains as incomplete. All three stages remained within caps and exact-size telemetry matched final JSON.
- Initial Execution 3599 excluded: the combined stress fixture exceeded the hard Answer cap and failed closed before verifier. Reduced per-record filler preserved actual multi-domain compaction and passed at 3600.
- Cleanup read-back candidate version 37fbf683-a1a2-4f2d-96b4-23c2637df19d, inactive/unpublished, 10 nodes, exact clean T-474 fixture restored; T-478 verifier/telemetry fixes retained.

## Current accepted total — 27 groups / 214 assertions PASS_SCOPED

T-477 adds 12 unique assertions (Execution 3598, 12/12). Execution 3597 (8/12) is excluded because the initial synthetic fixture accidentally retained the T-474 12-row Product stress set; the corrected fixture put budget pressure only on optional Service records. T-476 contributes 15 assertions; T-474 and T-475 contribute 16.

## T-477 — Required Product vs optional Service degradation (PASS_SCOPED; 2026-11-01)
- Candidate JLpDY9SJyhTOibIa, accepted Execution **3598**, **12/12 assertions PASS**.
- Initial Execution 3597 (8/12) is excluded: the fixture still had the old 12 Product stress rows, so the required Product domain was also reduced. Corrected fixture set Product to one required selected row and kept Service as an optional requested domain with 8 bulky records.
- After compaction, Product remained complete: source/included/omitted = **1/1/0**; Service was reduced **8/1/7**, status partial/truncated, required=false. required_retrieval_complete remained true while overall retrieval was partial.
- Planning and Writer preserved the same independent per-domain ledgers. Workspace/unrequested schema branch stayed excluded; global rules and requested Product/Service definitions survived. The final answer and evidence remained Product-only with the exact same-row comparison field; no service distractor leakage; Guard passed.
- All three contexts stayed within caps and their serialized-size diagnostics exactly matched final JSON length.
- Cleanup restored the clean T-474 fixture and original mock agent from the pre-T476 baseline; candidate read-back 402bc7de-a315-412a-a831-feb738c2023a, inactive, 10 nodes. The T-477 verifier and T-476 exact-size telemetry fix remain.

## Current accepted total — 26 groups / 202 assertions PASS_SCOPED

T-476 adds 15 unique assertions: below-cap positive execution 3587 (14/14), exact-cap execution 3588 (14/14), plus one expected-failure over-cap inspection from execution 3590. Calibration runs 3584–3586 are excluded. Exact serialized-size telemetry is now byte-for-byte character-count accurate in all three context stages.

## T-476 — Below-cap, exact-cap and first-over-cap boundary (PASS_SCOPED; 2026-11-01)
- Candidate JLpDY9SJyhTOibIa, Manual Trigger + Code-only synthetic fixture. Candidate kept inactive/unpublished.
- Execution **3587**: **14/14 PASS**; Answer 16,246/17,000; Planning 8,101/12,000; Writer 8,101/12,000.
- Execution **3588**: **14/14 PASS**; Answer exactly **17,000/17,000**; Planning 8,855/12,000; Writer 8,855/12,000.
- Execution **3590**: expected error / fail-closed, **1/1 inspection assertion PASS**. The first over-cap protected input produced a 17,001-character final Answer Context and threw “Context budget metadata exceeded hard limit at answer”. Only fixture + Answer Context executed; no downstream mock Agent, Planning, Strategy, Writer, Guard or verifier ran.
- Fixed exact telemetry in all three context nodes. Previously the field under-reported final JSON size by 4 chars because it was measured before the digits in the field stabilized. The helper now performs a second measurement pass and asserts the reported final serialized size equals JSON.stringify(output).length after diagnostics.
- Calibration executions 3584–3586 are excluded; only 3587, 3588 and 3590 support accepted assertions. Final cleanup restored the clean T-474 fixture exactly. Candidate version 5181217e-3140-4ddc-86a9-5dedda492de1, inactive, 10 nodes.

**Current accepted total: 25 groups / 187 assertions PASS_SCOPED** (23/171 through T-473, plus T-474 10/10 and T-475 6/6 negative-control assertions). T-475's n8n execution status `error` is the intended fail-closed outcome, not a failed acceptance test. See [Spec 104](phase-specification/104_T473_GLOBAL_CONTEXT_BUDGET_AND_SAFE_DEGRADE_2026-11-01.md).

## T-474 — Record-array degradation and source-ledger reconciliation (PASS_SCOPED; 2026-11-01)
- Candidate JLpDY9SJyhTOibIa, final accepted Execution **3579**, **10/10 assertions PASS**.
- Initial Execution 3578 returned 7/8 and is excluded. It exposed that Planning source_record_count was recalculated from already trimmed rows (1 instead of original 12) and that the verifier incorrectly expected Guard status passed instead of the correct review_required. Fixed source-count propagation and verifier expectation; no Guard weakening.
- Final run proved Answer, Planning and Writer each preserve Product source ledger result/source=12, included=1, omitted=11, truncated=true, domain/retrieval partial, required retrieval incomplete; sizes 12,731 / 4,586 / 4,586 chars against caps 17K / 12K / 12K. Selected source ID and exact comparative field survived. Guard downgraded to partial / review_required and disclosed incomplete retrieval.

## T-475 — Protected-context overflow fails closed before Agent (PASS_SCOPED negative control; 2026-11-01)
- Candidate Execution **3580** ended with n8n execution status error by design. 6/6 inspection assertions PASS.
- Protected current message of 25,000 repeated characters caused Context budget fail-closed at Answer Context with actual serialized size **35,939** vs hard limit **17,000**. lastNodeExecuted=Build Answer Context; only Build Synthetic Retrieval Fixture and Build Answer Context executed. Mock Structured Agent Analyses, Planning, Strategy, Writer, Guard and verifier were not run.
- Synthetic Code-only candidate only; no provider, external I/O, main workflow execution or publication. Afterward fixture was restored exactly from the T-474 pre-T475 snapshot and read back in candidate version 1d25fac7-9c3e-4487-b698-17fdbdc03b9c, inactive/unpublished, 10 nodes.

## Finite closure plan: T-474 through T-500 — PLANNED, NOT EXECUTED

- Planning horizon: approximately **T-500**, not a mandatory test count. Stop earlier if acceptance is met; if blocked around that point, report remaining blockers before adding scope. The finite test register and pass conditions are in [Spec 105](phase-specification/105_RESPONSE_BUILDER_FINITE_CLOSURE_PLAN_T474_T500_2026-11-01.md).
- The accepted baseline remains 23 groups / 171 assertions. T-474/T-475 remain open; offline logic simulations are not n8n test evidence and are excluded from counts.
- T-496 is the only planned narrow main integration (three context nodes after all preceding candidate tests pass); T-497/T-498 verify safety and post-integration regression without executing main; T-499 reconciles the matrix; T-500 is the final freeze/closure gate.

## T-474 / T-475 — offline ledger and protected-overflow preflight (NOT ACCEPTED as n8n tests; 2026-11-01)
- Candidate last read live at version `3e939650-972a-4aa6-87a4-f28c9583a9db`; T-474 fixture and verifier were staged, but the record ledger helper updated the original input rather than the compacted output. A subsequent patch call had ambiguous n8n connection failure; re-read before mutation.
- Corrected offline simulation: Answer 12→3 records (12/3/9 result/included/omitted) and Planning/Writer 12→1 (12/1/11), with retrieval status partial and required_retrieval_complete=false. T-475 offline 25,000-char protected message fails closed at 29,756 chars vs 12,000 Planning cap.
- These are local JavaScript checks only; no accepted n8n execution IDs, no suite-count increase. Next: recover candidate read-only, apply/read back corrected markDomain(out), then execute T-474 and T-475 separately.

## T-473 — global serialized-context budget and safe degradation (PASS_SCOPED; 2026-11-01)
- Isolated candidate `JLpDY9SJyhTOibIa`, final accepted Execution **3576**, **11/11 assertions PASS**.
- Per-stage hard character limits: Answer Context 17,000; Planning Context 12,000; Writer Context 12,000; diagnostics include actual serialized size, reserve, compaction and omission paths. Protected request/retrieval/source/evidence structures fail closed if they cannot fit.
- Stress fixture included 121-key profile, 101-key preferences/state, 120-key business/customer metadata, oversized nested values and 12 Product rows. Answer output 15,184 chars; Planning 7,839; Writer 7,828. 507 optional keys/branches were omitted while the current message/task, Product source ID + exact comparison field, global rules, confirmed vehicle, tone and latest five paired turns survived. Unrequested Service/workspace definitions were excluded. Guard kept the supported comparison.
- Execution 3571 is the initial stress failure (137,657 chars) retained as defect evidence; corrected 3576 is accepted. Execution 3569 was a wrapper parse error and is excluded; 3570 was a T-464 non-regression rerun; 3574 was preliminary T-473 evidence before final telemetry refinement.
- Suite: **23 groups / 171 assertions PASS_SCOPED**. T-473 proves character-budget compaction, not provider-token measurement. See [Spec 104](phase-specification/104_T473_GLOBAL_CONTEXT_BUDGET_AND_SAFE_DEGRADE_2026-11-01.md).
- Next: read-only recovery of candidate after ambiguous T-474 setup timeout; then test record-degrade/partial ledger (T-474) and protected-context hard fail (T-475). Main remains untouched/inactive/unpublished.

## T-472 — synthetic fail-closed downstream routing check (PASS_SCOPED; 2026-11-01)

- Isolated candidate `JLpDY9SJyhTOibIa`, Execution **3567**. `Verify F1 F4 Assertions` was intentionally configured to throw with `retryOnFail=true`, `maxTries=3`, `waitBetweenTries=5000`, `onError=stopWorkflow`; a synthetic downstream sentinel was connected.
- **3/3 assertions PASS:** execution ended in error on the intentional verifier failure; `lastNodeExecuted` was the verifier; `T472 Downstream Sentinel` was absent from runData and did not execute.
- Runtime was **10,020 ms**, consistent with retry waits, but the execution payload contains only one final runData record; exact attempt count is not proven. This is generic Code-node fail-closed evidence, **not** Agent/Groq retry evidence. D7 remains PARTIAL.
- Cleanup restored the exact T-464 verifier JavaScript and original verifier settings (`retryOnFail=false`, default-equivalent maxTries=2 / wait=0), removed the sentinel and edge, and read back 10 Code-only nodes. Candidate final version `3a78ac97-5676-414c-b9c2-d3ec506372d1`, inactive/unpublished.
- Main `bale_crm 2` remains version `324105a6-55fb-40f4-a1ae-913474dedbbb`, 70 nodes, inactive/unpublished; six Agent retry settings remain read-back verified. Main was not executed or published. No external I/O.
- Accepted deterministic suite: **22 test groups / 160 assertions PASS_SCOPED**. T-471 remains PARTIAL and excluded; T-465 remains a separate diagnostic.

### Next bounded action
Continue only synthetic Response Builder work on D6: design and test a global serialized-context size guard / deterministic degrade policy in an isolated no-I/O candidate. Treat character/byte caps only as deterministic guardrails, not provider-token counts; preserve current inbound intent, requested parts, high-value confirmed facts, field provenance, global schema/rules and explicit omission diagnostics. Test nested object key explosion, oversized text/arrays, boundary values and malformed/empty input before considering any main integration. Do not arbitrarily lower all model outputs to 512, run the main graph or live Groq, activate/publish, or start extraction/CRM persistence/Product Indexer/Phase 2.


## T-471 — bounded n8n retry timing characterization (PARTIAL; 2026-11-01)
- Isolated candidate `JLpDY9SJyhTOibIa`, Execution **3565**, intentionally failing Code node with `retryOnFail=true`, `maxTries=3`, `waitBetweenTries=5000`, `onError=stopWorkflow`.
- Execution ended in error after **10,053 ms**, consistent with two 5-second retry waits. The execution data contains one final runData record, not an explicit attempt counter; do not claim exact three-attempt proof. This is a generic Code-node timing characterization, not an Agent/Groq retry test.
- Cleanup restored exact T-464 fixture/verifier source. Candidate read-back: version `cff49437-fa1a-426b-b7ec-db1a6a1b1174`, inactive/unpublished, 10 Manual Trigger + Code nodes; verifier retry disabled/default-equivalent. T-464 post-cleanup Execution **3566** then passed 5/5. Neither run adds a unique accepted test group.
- Main `bale_crm 2` version `324105a6-55fb-40f4-a1ae-913474dedbbb`: six response Agent nodes now have bounded retry config. No main or live provider run was performed.

## T-470 — Global metadata survives requested-domain filtering (PASS_SCOPED; 2026-11-01)
- Candidate `JLpDY9SJyhTOibIa`, Execution **3563**, success: **9/9 assertions PASS**.
- One-domain Product request retained schema_version, global_rules and global field-semantics metadata while excluding unrequested domain branches, including unsupported `workspace`. Both Planning and Writer contexts were checked; synthetic, no external I/O.

## T-469 — All supported domains survive when all are requested (PASS_SCOPED; 2026-11-01)
- Candidate `JLpDY9SJyhTOibIa`, Execution **3562**, success: **9/9 assertions PASS**.
- Product, Service, CRM and Technical Specs definitions remained present through Planning and Writer context; all schema variants and capability list were retained. Synthetic, no external I/O.

## T-468 — Final Writer Context remains request-scoped (PASS_SCOPED; 2026-11-01)
- Candidate `JLpDY9SJyhTOibIa`, Execution **3561**, success: **6/6 assertions PASS**.
- Mixed Product+Service request reached Writer with those two domain definitions only; both definitions remained complete; CRM and Technical Specs were absent. Synthetic, no external I/O.

## T-467 — Mixed Product + Service requested-domain scope (PASS_SCOPED; 2026-11-01)
- Candidate `JLpDY9SJyhTOibIa`, Execution **3560**, success: **7/7 assertions PASS**.
- Product and Service survived in domain_catalog, data_dictionary, field_semantics and source_data. Unrequested CRM/Technical Specs were excluded. Synthetic, no external I/O.

## T-466 — One-domain request drops unrequested metadata (PASS_SCOPED; 2026-11-01)
- Candidate `JLpDY9SJyhTOibIa`, corrected Execution **3559**, success: **6/6 assertions PASS**.
- Product-only request preserved the Product definition and excluded Service, CRM and Technical Specs from all scoped maps/source data. Planning context fell from 7,287 to 4,035 characters. Execution 3558 (pre-fix) reproduced the leak and is retained as defect-discovery evidence, not a pass.

## T-465 — Synthetic context-size stress characterization (DIAGNOSTIC; 2026-11-01)
- Candidate `JLpDY9SJyhTOibIa`, corrected Execution **3557**, **6/6 behavioral checks PASS**; excluded from accepted group/assertion count.
- Latest five paired turns, turn-text caps, last-20 recursive arrays, first-20 facts, raw-payload exclusion and confirmed vehicle fact all passed.
- Oversized synthetic input still produced **378,873 serialized characters**, because nested objects can carry many keys. D6 overall-size budget/output reserve remains OPEN; this is not a provider-token measurement. Execution 3556 used an invalid verifier wiring and is excluded.

## T-464 — Final Guard positive control after context-scope integration (PASS_SCOPED rerun; 2026-11-01)
- Candidate `JLpDY9SJyhTOibIa`, Execution **3564**, success: **5/5 assertions PASS**.
- The exact selected-row `comparative_recommendation` remained cited and covered; answer stayed complete and final Guard passed. This is a non-regression rerun, not an additional unique test group.

## T-464 — Final Guard positive control for exact selected-row comparison (PASS_SCOPED; 2026-10-31)
- Candidate `JLpDY9SJyhTOibIa`, version `a9290196-bde4-4726-bdf6-c769f78026e6`; Execution **3555**, success: **5/5 assertions PASS**.
- The final strict Guard retained a source-backed comparison only when the exact Product row was Strategy-selected, the evidence object contained exactly that one row ID, and the non-empty `comparative_recommendation` field was explicitly cited. Comparison remained covered, answer complete, Guard passed.

## T-463 — Unrequested comparative claim cannot leak or create a false follow-up (PASS_SCOPED; 2026-10-31)
- Candidate `JLpDY9SJyhTOibIa`, version `50a169b0-5dac-4a5b-8d47-5eb71f7f2b9c`; corrected Execution **3554**, success: **6/6 assertions PASS**.
- A price-only request included a writer-invented comparative sentence and grouped evidence that also cited an unselected distractor. The sentence and unselected evidence were removed; the supported price remained; the unrequested comparison was removed from coverage without adding a quality follow-up.
- Execution 3553 was an initial fixture mismatch: the distractor duplicated a source name and triggered an unrelated missing-price assertion; fixture was corrected and retested at 3554. Count only the corrected 3554 result.

## T-462 — Final Guard positive comparison with selected row and exact cited field (PASS_SCOPED; 2026-10-31)
- Candidate `JLpDY9SJyhTOibIa`, version `d3870757-72ff-49cd-8ca9-c8aff7752ba9`; Execution **3552**, success: **5/5 assertions PASS**.
- One selected Product record, one ID in the evidence object, non-empty `comparative_recommendation` cited: comparison remains, request stays covered, no unresolved quality item, answer complete and Guard passed.

## T-461 — Unselected comparative record + evidence/coverage reconciliation (PASS_SCOPED; 2026-10-31)
- Candidate `JLpDY9SJyhTOibIa`, version `2706ed00-5b71-4a54-82b4-81902a55e0aa`; Execution **3551**, success: **5/5 assertions PASS**.
- Guard removed comparison from an unselected Product row, retained selected Product.Price, removed quality from `covered_requests`, and added it to `unresolved_requests` only because the user had actually requested comparison.
- Later final hardening added the exact-one-ID row-evidence condition; final positive control T-464 and negative control T-463 were rerun on the later Guard version.

## T-460 — Persian explicit-comparison wording recognized (PARTIAL FAIL; superseded; 2026-10-31)
- Candidate version `9e0e72ef-369f-49fc-8193-582f18d27548`; Execution **3550**, success but verifier **4/5**.
- The comparative sentence was removed and selected Product.Price retained, but stale `quality_comparison` coverage remained. Fixed by T-461; do not count as PASS.

## T-459 — Strategy-selected-ID gate did not catch Persian comparative sentence variant (FAIL; superseded; 2026-10-31)
- Candidate version `f4b89c8d-39bf-468c-b6ac-46eaeeee7b08`; Execution **3549**, verifier **3/5**. Evidence grouped multiple IDs and the Persian sentence used “کیفیت ... بالاتر از مدل X دارد”; claim detector did not match it.
- Led to an explicit Persian “بالاتر/بهتر از/نسبت به” sentence pattern. Do not count as PASS.

## T-458 — Unselected grouped evidence still passed before sentence-pattern fix (FAIL; superseded; 2026-10-31)
- Candidate version `d7f3bc92-4a1e-4119-a700-eedd0247844e`; Execution **3548**, verifier **3/5**. Strategy selected-ID gating alone did not remove the phrase because the quality pattern did not match the Persian comparative wording. Fixed in subsequent T-460/T-461.

## T-457 — Unselected row comparative evidence exposed Guard bypass (FAIL; defect found; 2026-10-31)
- Candidate version `1aa7f521-f335-48c5-b7b8-874e1583c127`; Execution **3547**, verifier **3/5**. A writer cited a selected Price row and an unselected comparison row; Guard removed the unselected record only after allowing the comparative sentence and covered claim to remain. Led to the stricter final row/evidence gate and coverage reconciliation.

## T-456 — Greeting-only / direct reply control (PASS_SCOPED; 2026-10-31)
- Candidate `JLpDY9SJyhTOibIa`, corrected version `c3a64557-f320-40a6-a7ec-1f115ce13846`; Execution **3546**, **7/7 assertions PASS**.
- A greeting-only inbound produced a short safe Persian greeting; the unapproved follow-up question was removed; no retrieval facts, evidence, or CRM clarification were fabricated; answer status remained `casual`. Execution 3545 was a verifier expectation mismatch (it expected a fixed alternate greeting despite correct Guard behavior); count the corrected 3546 result.

## T-455 — Open complaint suppresses sales pressure (PASS_SCOPED; 2026-10-31)
- Candidate `JLpDY9SJyhTOibIa`, version `6baccc23-569b-4215-9dea-5a465363c182`; Execution **3544**, **7/7 assertions PASS**.
- An open complaint in the final writer context forced `sales_intensity=none` despite a strategy requesting high sales; factual price answer remained, no upsell or sales offer appeared, Guard passed.

## T-454 — Unapproved CRM/deferred question removed (PASS_SCOPED; 2026-10-31)
- Candidate `JLpDY9SJyhTOibIa`, version `0607cd93-b57d-4bf1-b188-6f47d4e3fcc7`; Execution **3543**, **7/7 assertions PASS**.
- CRM `ask_now=null` and only a deferred vehicle-year question existed; a strategy/writer attempted to ask it anyway. Writer context suppressed it, Guard removed the unapproved request, retained supported price, and downgraded answer to `partial / review_required`.

## T-453 — Ambiguous product reference asks one clarification and suppresses candidate facts (PASS_SCOPED; 2026-10-31)
- Candidate `JLpDY9SJyhTOibIa`, version `da32859e-0e36-4ae0-94a1-9f73382fb069`; Execution **3542**, **6/6 assertions PASS**.
- Two plausible 10W40 variants were returned. Guard kept the approved clarification verbatim; it suppressed candidate prices/stock, did not cover the ambiguous request, and retained `clarification_required`.

---

## T-452 — Same-row comparative field not cited in final evidence (PASS_SCOPED; 2026-10-31)
- Candidate `JLpDY9SJyhTOibIa`, version `c18cf920-b472-4fdc-b1ed-b262f8461f69`; Execution **3541**, success: **5/5 assertions PASS**.
- A selected Product row contained an explicit `comparative_recommendation` value, but the final evidence ledger cited only Price and Inventory. Guard removed the comparative sentence; supported Price/Inventory remained; comparison field stayed uncited; result `partial / review_required`.
- Proves a source field on the same row does not authorize a claim unless the response evidence ledger cites it. Synthetic Code-only; no provider or external I/O. See Spec 100.

## T-451 — Positive control for cited same-row comparative evidence (PASS_SCOPED; 2026-10-31)
- Candidate `JLpDY9SJyhTOibIa`, version `455c7fb5-1a1b-49a4-8c4e-f47da1121c66`; Execution **3540**, success: **5/5 assertions PASS**.
- Selected Product source row contained a non-empty `comparative_recommendation`; exact same row ID and field were cited in the final evidence ledger. The source-backed comparison sentence remained; Guard passed and answer stayed complete.
- Positive control complements T-449/T-450/T-452 negative controls. Synthetic Code-only; no provider or external I/O. See Spec 100.

## T-450 — Unrelated-row quality evidence cannot authorize comparison (PASS_SCOPED; 2026-10-31)
- Candidate `JLpDY9SJyhTOibIa`, version `c0ae3efc-3ca4-4a04-baea-eeacb949fdc3`; Execution **3539**, success: **9/9 assertions PASS**.
- Selected Product row had a generic `Quality_Rating`; a different, unselected distractor row carried `comparative_recommendation`. The unsupported claim was removed; selected Price/Inventory facts remained and exact selected evidence IDs/fields were preserved; Guard returned `partial / review_required`.
- An initial fixture attempt Execution 3538 failed before the Guard because the synthetic fixture omitted its `longTurns` declaration; it is not a product/Guard result and was corrected before Execution 3539. See Spec 100.

## T-449 — Row-scoped comparative-quality claim Guard (PASS_SCOPED; 2026-10-31)
- Candidate `JLpDY9SJyhTOibIa`, version `5ac047fc-61bd-4ea2-8e3c-2cfaeb9a730b`; Execution **3537**, success: **9/9 assertions PASS**.
- Removed unsupported direct comparative wording `کیفیت بالاتری دارد`; retained source-backed Price and positive Inventory; exact evidence preserved; Guard set `partial / review_required`.
- This is the accepted strict Guard candidate: only a cited, non-empty comparison field on the same Product/Service row may authorize comparative-quality claims. The broad intermediate T-448 patch was tightened before acceptance. See Spec 100.

## T-448 — Initial F5 long-history quality-claim probe (FAIL; defect found; 2026-10-31)
- Candidate `JLpDY9SJyhTOibIa`, version `3729b0a2-cc3e-4234-a1f3-773399cdd756`; Execution **3535**, workflow success but verifier **FAIL 6/9 assertions**.
- Guard let unsupported sentence `این روغن کیفیت بالاتری دارد` pass without comparative evidence, leaving answer `complete / passed`. This was a real Guard defect, not a provider failure.
- A first broad candidate correction passed Execution 3536 9/9, but was then tightened because generic/uncited quality fields or unrelated rows must not authorize a comparison. Do not count initial T-448 as PASS; accepted replacement is T-449 and its controls T-450–T-452. See Spec 100.

## T-447 — Required retrieval error vs false no-match (PASS_SCOPED_F3; 2026-10-31)
- Candidate `JLpDY9SJyhTOibIa`, version `7f03eb07-12bd-428b-af40-11b8dce5437a`; Execution **3534**, success: **7/7 assertions PASS**.
- Required Product lookup `error` could not become a no-match/out-of-stock assertion. Guard replaced the false no-match sentence with a retrieval-error disclosure, preserved genuine historical purchase context, kept current price/Inventory unresolved, and required review.
- Synthetic error fixture and deterministic agent mocks; no live retrieval/provider or external I/O. See Spec 100.

## T-446 — Partial service retrieval with product fact and customer history (PASS_SCOPED_F2; 2026-10-31)

- Candidate `JLpDY9SJyhTOibIa`, tested version `489ac889-da93-4cd1-b4d2-9877d59c73b0`; Execution **3533** success: **8/8 assertions PASS**.
- Source-backed product price and service Availability survived; absent service Duration remained unresolved and was not invented. Known vehicle and purchase history remained in context. Guard retained `partial / review_required` and disclosed incomplete coverage.
- Deterministic fixture and mocked agent outputs; no live provider or external I/O. See [spec 100](phase-specification/100_T444_T446_RESPONSE_CONTEXT_AND_GUARD_REGRESSION_2026-10-31.md).

## T-445 — Product + Service + CRM purchase history with distractors (PASS_SCOPED_F1_F4; 2026-10-31)

- Candidate `JLpDY9SJyhTOibIa`, tested version `63209daf-33cf-47b1-9dde-bd8ca1f41d5a`; Execution **3532** success: **7/7 assertions PASS**.
- All four explicit parts were covered exactly once. CRM, product and service evidence retained exact source IDs/fields. Non-selected product/service distractors did not leak into the answer. Guard passed.
- Current main context/planning/writer-context/Guard code; deterministic mock structured outputs. See [spec 100](phase-specification/100_T444_T446_RESPONSE_CONTEXT_AND_GUARD_REGRESSION_2026-10-31.md).

## T-444 — Current Build Answer Context bounded projection (PASS_SCOPED; 2026-10-31)

- Candidate `q1wzF45Iqcs76wOU`; Execution **3531** success: **5 cases, 22/22 assertions PASS**.
- Verified small-context shape; latest-five paired-turn window; explicit fact/preference/purchase provenance; bounded large context (20 facts, 12 source records, five turns, field/string caps, omission counts); non-requested CRM/general rows excluded.
- Exact current main Build Answer Context transform with only per-item harness wrapper. Does **not** prove token counts/budgets or semantic relevance ranking. See [spec 100](phase-specification/100_T444_T446_RESPONSE_CONTEXT_AND_GUARD_REGRESSION_2026-10-31.md).

---

## T-443 — Current-prompt Groq Agent-chain probe (BLOCKED / NOT RUN; 2026-10-31)

- Synthetic T-086 harness was temporarily aligned to current main prompt/context/Guard code and model settings.
- Execution request blocked by the host safety check before any Execution ID; no LLM/provider result exists. Do not count PASS or FAIL and do not bypass the block.
- Harness restored from backups and read back: original 23-node / 21-edge inactive graph, no external-I/O nodes. Pre-probe snapshot files:
  - `backups/temp_t086_answer_harness_pre_T443_code_snapshot_2026-10-31.js`
  - `backups/temp_t086_agent_prompts_and_models_pre_T443_2026-10-31.json`
- T-441 remains the accepted deterministic integrated response test (Execution 3526, 10/10) and does not prove live Groq execution.
- Details: [Spec 99](phase-specification/99_RESPONSE_BUILDER_DRAFT_INTEGRATION_AND_ACCEPTANCE_2026-10-31.md).

---

## T-441 — Integrated mixed Product Price + Service Availability/Duration + current Guard (2026-10-31)

- **Execution 3526 — PASS, 10/10 assertions.**
- Candidate workflow `kcZ9lcEgjA9FUzAM`, version `e49eaf96-0ded-43fa-ac8c-0a29f03cff06`, 10 Code/Manual Trigger nodes, inactive/unpublished, no external-I/O nodes.
- Uses the current main `Build Answer Context`, `Build Response Planning Context`, `Build Response Writer Context`, and exact current `Response Guard`; fixture and all four structured agent outputs are synthetic/mock Code-node data.
- Product Price=1,400,000 and currency missing; selected Service Availability=موجود and Duration=30 minutes. Guard preserves all three requested facts; removes the invented currency; discloses unit unknown; leaves only `price_currency_unit` unresolved; no generic `price` unresolved; preserves exact Product.Price and Service.Availability/Duration evidence; returns partial/review_required.
- **No live LLM, Google Sheets, Product/Service/CRM child, HTTP, Qdrant, customer data or sender was used.** This is deterministic integration of the composition + Guard path, not a full provider/transport test.
- Spec: [99](phase-specification/99_RESPONSE_BUILDER_DRAFT_INTEGRATION_AND_ACCEPTANCE_2026-10-31.md).

---

## T-438 / T-439 / T-440 — strict Business Config, trusted entry and recent five pairs (2026-10-31)

- **T-438 / Execution 3513 — PASS, 10/10 cases and assertions.** Strict exact-one active config parser: trusted Business_ID, no-match, inactive, duplicate, malformed JSON, Boolean rejection, false preservation, tenant fallback boundary and consumer output contract. Synthetic no-I/O only. Candidate `RXIklQXY1uEc5gsx`.
- **T-439 / Execution 3514 — PASS.** Integrated synthetic `Identify Business → Build Business Profile` contract; the trusted workflow ID selected A001 even when a B002 row was also supplied; emitted the existing `business_config` shape. Candidate `4gbdCKDDZH64tFxE`, no I/O.
- **T-440 / Execution 3520 — PASS, 3/3 assertions.** Current `Build Answer Context` projected the latest five paired customer/assistant turns in order, with both messages and turn IDs. Candidate `9YtBr6w3u1TcNTCP`, no I/O.
- Main integrations are documented in Spec 99. The main workflow remains inactive/unpublished; no fresh live Sheet read or main execution was performed.

---

## T-436 / T-437 — Mixed Product Price / Service fields and explicit Service Price regressions (2026-10-30)

- **T-436 / Execution 3511 — PASS by output review:** Guard removes unsupported Service Availability, preserves Product Price and selected Service Duration, leaves only `service_availability` + `price_currency_unit` unresolved, and does not create generic `price` unresolved.
- **T-437 / Execution 3512 — PASS by output review:** explicit Service Price request preserves `SYNTH-T437-S1.Price=250000` with configured `تومان`, evidence attributed correctly, no unresolved fields, answer complete, Guard passed.
- Both use the same candidate Guard patch (88,506 characters) and isolated synthetic Code-only workflows. T-436 candidate: `IwQkgqQhAqiAT0KU`; T-437 candidate: `h4eX4E067KXzZeyr`, version `dc189cda-6051-4d68-9d6f-2fbb50230297`. Neither modifies the main workflow or performs external I/O.
- Spec: [96](phase-specification/96_T436_T437_MIXED_PRICE_SERVICE_GUARD_REGRESSION_2026-10-30.md). This closes the tested T-434 cross-domain Price-scoping defect only; do not infer that all Gate 10 coverage or main integration is complete.

---

## T-434 / T-435 — Mixed Product Price + Service fields (2026-10-30)

- [Spec 94](phase-specification/94_T434_T435_MIXED_PRICE_SERVICE_GUARD_SCOPE_2026-10-30.md) records a concrete Gate 10 A5 cross-domain scope defect found using the exact current main Response Guard.
- **T-434 / execution 3509:** exact main Guard candidate reproduced a false generic `price` unresolved item when Product Price was present but the selected Service row (included only for Availability/Duration) had no Price. The Product Price was cited but incorrectly removed from covered.
- **T-435 / execution 3510:** candidate-only narrow fix passed the mixed positive output review. Product Price and selected Service Availability/Duration remained covered/evidenced; only `price_currency_unit` unresolved. No guessed currency.
- **T-436:** negative candidate with Service Availability missing and Duration present was created (workflow `IwQkgqQhAqiAT0KU`) but its execution status is unconfirmed: n8n connection failed twice; no Execution ID. It is not counted as a test result.
- No main graph patch or execution. Gate 10 A5 remains PARTIAL; T-435 patch still needs T-436 negative and a service-price positive regression before any integration decision.

---

## Gate 10 A5 — residual field-combination coverage matrix (PARTIAL; 2026-10-30)

- [Spec 93](phase-specification/93_GATE10_A5_RESIDUAL_FIELD_COMBINATION_MATRIX_2026-10-30.md) reconciles T-334–T-356 evidence without rerunning tests.
- Accepted coverage includes Product-only Price/Inventory present/missing, missing currency-unit behavior, Service Availability/Duration positive and missing-selected-field cases, and mixed Inventory+Service positive/negative/partial controls (T-342 retest, T-349/T-350, T-355/T-356). T-352 exact-current-prompt recheck is accepted for its specific negative/positive fixtures.
- Failed intermediate T-340/342/344/348/351/353/354 attempts are not counted; targeted accepted retests are called out in spec 93.
- **Not yet demonstrated:** mixed Product Price with unspecified currency unit alongside Service Availability/Duration. A5 remains PARTIAL; this is a targeted candidate, not a claim of exhaustive Cartesian coverage.
- Reuse existing accepted executions; next test only if the exact current Response Guard and required context-building path can be staged in the isolated no-I/O harness with pinned synthetic model outputs. Do not use a reduced Guard approximation.

---

## T-433 — Combined Business Config Physical Adapter + Strict Parser (PASS_SCOPED_COMBINED_PHYSICAL_ADAPTER; 2026-10-30)

- **Execution 3504: 14/14 cases, 14/14 assertions PASS.**
- Candidate workflow `JuBMSVa7mduVlddg`, version `bd89f65f-1ae1-43eb-86c4-de7ce16c8eb7`, two nodes (Manual Trigger + Code), personal Eren work project, inactive/unpublished, no credentials or external-I/O nodes.
- Combines the prior 20-column Business_Config_Master physical map with exact trusted Business_ID selection, exact-one active-row behavior, T-432 strict JSON parsing, strict TRUE/FALSE handling and required nested branch validation.
- Covered: physical width/order mapping; exact tenant selection independent of row order; inbound tenant spoof ignored; no-match/inactive and duplicate-active handling; nested product/service/crm/technical_specs, mappings, five relation rules and source/indexer branches; false boolean preservation; A001 legacy unit fallback boundary; no fallback leakage to B002; malformed JSON, array/null/primitive roots, missing required containers, empty required nested object and invalid boolean rejection.
- T-433 supplies a combined successor contract for T-431's one failed behavior. **T-431 remains historically PARTIAL_FAIL (9/10); its historical result is not rewritten.** T-433 demonstrates the strict combined behavior in a fresh isolated candidate.
- **Important limits:** fixtures reuse the archived A001 row dated 2026-08-29 and the previously audited 20-column order. No fresh Sheet read, live tenant uniqueness proof, main-workflow integration or approved price-unit policy is established. The A001 `تومان` fallback is tagged as a legacy pilot behavior only, not a generic configuration decision.
- Execution JSON can be retrieved from workflow `JuBMSVa7mduVlddg`, execution `3504`. Main `bale_crm 2` remained unchanged/inactive; T-433 remained inactive/unpublished after the run. No Sheet/CRM/Customer_State/Qdrant/HTTP/sender/customer-message I/O.
- Spec: [92](phase-specification/92_T433_COMBINED_BUSINESS_CONFIG_PHYSICAL_ADAPTER_2026-10-30.md). Reuse this result; do not rerun unchanged.

---

## T-432 — Strict Business Config JSON Parser Contract (PASS_SCOPED_STRICT_CONFIG_JSON_PARSER; 2026-10-30)

- Execution **3500**: **8/8 cases, 8/8 assertions PASS**.
- Candidate G1L067SN8UvVJdSr, version 55f80d5a-d290-401c-b9f9-9bf41296ccc6, two nodes (Manual Trigger + Code), personal Eren work, inactive/unpublished, no credentials/I/O.
- Accepts valid JSON objects and already-parsed plain objects; rejects malformed JSON, array/null/primitive roots; preserves explicit false values; distinguishes missing optional containers from parse failure.
- This directly defines a strict-parser behavior for T-431's failed malformed-JSON case. Synthetic contract only; not integrated into main workflow.
- Spec: [91](phase-specification/91_T432_STRICT_BUSINESS_CONFIG_JSON_PARSER_2026-10-30.md).
- Reuse T-432; do not rerun unchanged. Main adapter integration waits for live Business_Config_Master read and currency/unit decision.

---

## T-431 — Business_Config_Master Physical Adapter Compatibility (PARTIAL_FAIL; 2026-10-30)

- Execution **3499**: workflow execution succeeded; embedded test result **9/10 cases PASS, 1/10 FAIL**.
- Candidate workflow Dckq1Z4TU69xIGOe, version 90d4d7a4-6948-4e83-8cc8-0a804ab83af8, two nodes (Manual Trigger + Code), personal Eren work project, inactive/unpublished, no credentials/I/O.
- Uses the full historical A001 row (2026-08-29) from the archived project conversation and the current main Build Business Profile parser/fallback semantics; not a live Google Sheets read.
- PASS coverage: physical 20-column row mapping, exact trusted tenant selection independent of row order, inbound tenant spoof rejection, no-match/inactive fail-closed, duplicate-active ambiguity, nested object branch parsing, explicit true/false policy flags, A001-only pilot unit behavior, and no inheritance of that fallback by a different tenant.
- **T431-10 FAIL:** malformed nested JSON silently parses to {} in the current Build Business Profile adapter; T-430-style validation accepts it. The parser must reject malformed JSON rather than coerce it to an empty object.
- Live main graph read confirms Identify Business hardcodes A001, Load Business Profile has no Business_ID/active filter, Build Business Profile selects $input.first(), has A001-only "تومان" fallback and silent malformed-object handling; Merge1 combines by position; T-430 is not integrated.
- Candidate Google Sheets read schema with exact business_id + config_status=active AND filters and returnAllMatches passed node-config validation, but was not executed: Google Sheets account needs reconnect; Google Sheets account 2 has no access token.
- No main workflow edit/run, Sheet/CRM/Qdrant writes, Product Indexer run, message or sender path.
- Spec: [90](phase-specification/90_T431_BUSINESS_CONFIG_PHYSICAL_ADAPTER_COMPATIBILITY_2026-10-30.md).
- **Next:** reconnect one Google Sheets credential, read the current Business_Config_Master row with the validated exact filters, then make currency/unit and main-adapter decisions. Do not rerun T-430/T-431 unchanged.

---

## T-430 — Exact-One Active Business Config Resolver (PASS_SCOPED_SYNTHETIC_CONFIG_RESOLVER; 2026-10-30)

- Execution **3479**: **14/14 cases and 26/26 assertions PASS**.
- Candidate workflow MVXdM74yBOASvToR, version 14525564-9e38-4108-9d29-b32256577e17, 3 nodes (Manual Trigger + 2 Code), personal project Eren work, inactive/unpublished, no credentials or I/O.
- Covers exact Business_ID selection independent of row order, ignores inactive rows, no active match returns CONFIG_NOT_FOUND, multiple active matches return REJECTED_AMBIGUOUS, missing tenant rejected, malformed required/nested fields rejected, unsupported domain rejected, explicit false booleans preserved.
- Synthetic logical config records only. Does not verify physical Business_Config_Master headers, actual active row, trusted tenant binding or main-workflow integration.
- Spec: [88](phase-specification/88_T430_CFG001_EXACT_ONE_ACTIVE_CONFIG_RESOLVER_2026-10-30.md); graph [backup](backups/t430_exact_one_config_resolver_graph_2026-10-30.json); execution [3479](backups/t430_exact_one_config_execution3479_2026-10-30.json).
- Reuse T-430; do not rerun unchanged. Next: one narrow read of the existing Business_Config_Master 20-column header row; no broad inventory or Sheet edits.

---
## T-429 — Generic Exact-ID Filter and Locale-Digit Normalization (PASS_SCOPED_SYNTHETIC_GATE12_B9_ID_NORMALIZATION; 2026-10-30)

- Execution 3468: **15/15 cases, 83/83 assertions PASS** in candidate 4Xwgv5R9u6yKP1Fs, version 2010246b-db49-4184-ab21-43a339986b5a, 4 Manual Trigger/Code nodes, inactive/unpublished, no credentials/I/O.
- Covers Latin, Persian and Arabic-Indic digits; mixed scripts; text-preserving normalization; leading zeros; alphanumeric IDs; zero as valid ID; strict exact matching vs near/prefix/suffix negatives; mandatory Business_ID scope; same ID across tenants; ambiguous duplicate IDs; missing ID/business and unknown aliases fail closed.
- Synthetic in-memory records and allow-listed alias only. No extra-domain source, Qdrant, Product Indexer, HTTP gateway, Google Sheet or CRM was queried. This closes only a scoped B9 generic normalizer/near-match contract; provider-specific filters and R-278 real source remain BLOCKED.
- Spec: [86](phase-specification/86_T429_GENERIC_EXACT_ID_NORMALIZATION_2026-10-30.md); candidate graph [backup](backups/t429_generic_exact_id_adapter_graph_2026-10-30.json); execution [3468](backups/t429_generic_exact_id_execution3468_2026-10-30.json).
- Reuse T-429; do not rerun unchanged. The earlier Product Indexer tests T-415/T-416 are distinct and no Indexer workflow was modified or run here.

---

## T-428 — Parent Caller + Child Stub Boundary (PASS_SCOPED_SYNTHETIC_PARENT_CALLER_BOUNDARY; 2026-10-30)

- Accepted parent Execution 3458: **9/9 scenarios, 14/14 assertions PASS**. Parent candidate 0JhirhE9LZYmW8l4, version 88d78d24-36cf-4398-aa61-ddef649875e8, five nodes; child stub JooSygSUfo9e3fHk, version 9192b084-a1e1-437e-bd97-670b81d14f42, two nodes. Both inactive/unpublished in personal Eren work, no credentials/I/O.
- Uses actual n8n Execute Sub-workflow in each-item mode, waits for the designated stub, routes normal and continueErrorOutput streams through Merge append, then normalizes/asserts results.
- Covers child success/data, valid empty vs missing, application error, transport-error envelope, malformed result type, required/optional readiness, missing result, correlation preservation, and an actual child Code runtime exception reaching parent error output.
- Parent Execution 3447 is excluded: it showed correlation loss because normal child output omitted request_group/scenario/flags. Stub envelope was fixed; 3458 accepted all nine.
- R-276 is PASS_SCOPED for this parent/child stub boundary, but remains PARTIAL overall: real network/provider transport failure and live Product/Service/CRM child integration are NOT TESTED/BLOCKED.
- No live child/gateway, HTTP, Sheets, CRM, Qdrant, sender, Product Indexer or main bale_crm 2 was executed or changed.
- Spec: [85](phase-specification/85_T428_PARENT_CALLER_CHILD_STUB_BOUNDARY_2026-10-30.md); parent/child backups [parent](backups/t428_parent_caller_child_stub_graph_2026-10-30.json) / [child](backups/t428_child_stub_graph_2026-10-30.json); execution [3458](backups/t428_parent_caller_execution3458_2026-10-30.json).
- Reuse T-428 and T-387/T-398/T-400/T-401/T-402/T-404; do not rerun unchanged.

---

## T-428 — Parent Caller + Child Stub Boundary (PASS_SCOPED_SYNTHETIC_PARENT_CALLER_BOUNDARY; 2026-10-30)

- Accepted parent Execution **3458: 9/9 scenarios, 14/14 assertions PASS**. Parent candidate 0JhirhE9LZYmW8l4, accepted version 88d78d24-36cf-4398-aa61-ddef649875e8, five nodes; child stub JooSygSUfo9e3fHk, accepted version 9192b084-a1e1-437e-bd97-670b81d14f42, two nodes. Both in personal project Eren work, inactive/unpublished, no credentials/I/O.
- This calls the **actual n8n Execute Sub-workflow node** in each-item mode, waits for the child stub, routes normal output and continueErrorOutput through a Merge append, and tests the returned envelope. It is not an in-memory copy of the caller boundary.
- Covered child success/data, valid empty vs missing result, application error, transport-error envelope, malformed data type, required failure block, optional error leaves answer readiness ready while overall retrieval is partial, actual child Code runtime exception reaches the parent error output and blocks readiness, correlation fields survive, and synthetic/no-I/O markers remain.
- Parent Execution 3447 is diagnostic/excluded: it exposed correlation loss because the child did not echo request_group/scenario/synthetic flags in normal results. The stub envelope was fixed and accepted Execution 3458 verified all nine cases. No re-run of earlier T-401/T-402/T-404 contracts.
- **R-276 scope:** PASS_SCOPED for parent Execute Sub-workflow boundary with synthetic child envelopes and child runtime failure. Actual network/provider transport outage and live Product/Service/CRM child callers remain NOT TESTED/BLOCKED; do not mark global R-276 production integration complete.
- No live children, gateway, HTTP, Sheet, CRM, Qdrant, sender, Product Indexer or main bale_crm 2 ran. No main workflow change.
- Spec: [85](phase-specification/85_T428_PARENT_CALLER_CHILD_STUB_BOUNDARY_2026-10-30.md); parent backup [graph](backups/t428_parent_caller_child_stub_graph_2026-10-30.json); child backup [graph](backups/t428_child_stub_graph_2026-10-30.json); execution [3458](backups/t428_parent_caller_execution3458_2026-10-30.json).
- Next: Gate 12 B9 is the next bounded open contract candidate. Existing Product Indexer locale-digit tests are not the extra-domain adapter B9 acceptance; do not touch Product Indexer. Check only the exact test gap and add a synthetic no-I/O normalizer/near-match case if not already covered.

---

## T-427 — Customer_State Positional Adapter and Identity Fail-Closed Contract (PASS_SCOPED_SYNTHETIC_NO_IO_POSITIONAL_ADAPTER; 2026-10-30)

- Accepted execution **3446: 10/10 cases, 31/31 assertions PASS** in candidate RL7VQ8TB6ewSoQAs, accepted version 07d2ae58-61e5-4c54-9b72-5c5bda13051f; 4 nodes, Manual Trigger + 3 Code nodes, personal project Eren work, inactive/unpublished, no credentials/I/O.
- Execution 3445 is excluded from accepted evidence because output inspection identified an off-by-one placement in the synthetic CRM_Final lifecycle fixture and incomplete lifecycle assertions. Fixture was corrected; accepted execution 3446 added explicit 49-column/lifecycle alignment checks.
- Covers: 58-position Customer_State positional mapping; duplicate physical columns remain independent (including summary/time/status/version/update copies); AD is preserved raw rather than parsed as Memory_Version; BD/BE values remain raw; identity match scoped by Business_ID + Channel + Channel_Account_ID + Platform_User_ID; missing/invalid/ambiguous identity fails closed; 5 prior completed exchanges excludes incomplete turns and keeps current inbound separate; all 49 CRM_Final positions mapped and event fields split from commerce snapshots; wrong row width rejected.
- No live Google Sheets/CRM/Qdrant reads or writes, no operational identity source, no main workflow or caller, no source gateway, no sender, no Product Indexer. Synthetic identity map only. Duplicate-column writer precedence, AD meaning, BD/BE consent semantics and physical identity ownership remain unapproved.
- Spec: [84](phase-specification/84_T427_CUSTOMER_STATE_POSITIONAL_ADAPTER_2026-10-30.md); candidate backup: [graph](backups/t427_customer_state_positional_adapter_graph_2026-10-30.json).
- This closes isolated positional-adapter contract coverage only. It is not live Sheet mapping, durable persistence, multi-business main-workflow integration, or end-to-end PASS. Reuse T-427; do not replay unchanged.
- Next: R-276 isolated parent Caller + child-stub success/empty/error/transport contract. Reuse prior T-387/T-398/T-400/T-401/T-402 evidence; only add uncovered caller-boundary cases.

---

## T-426 — Memory State Rollover and History Distinction Contract (PASS_SCOPED_MEMORY_STATE_ROLLOVER_CONTRACT; 2026-10-29)

- Accepted execution **3444: 9/9 cases, 49/49 assertions PASS** in inactive/unpublished candidate `cMPJFL6dRGWSrtmq`, version `ebc6004e-662f-4f81-891a-fb3919c6e50b`, four Code/Manual Trigger nodes, no credentials/I/O.
- Added scoped tests: missing vs valid-empty vs retrieval-error history; explicit current product-only intent supersedes stale service context; opt-out prevents proactive follow-up without suppressing an inbound answer; successful acknowledgement rolls Conversation_Summary and paired Recent_Turns forward once; failed delivery leaves prior summary/version/history unchanged; durable source-backed preference survives recent-window clipping; stale preference is superseded without losing provenance.
- Execution 3443 is a retained excluded initial failure: the first candidate omitted the failed-delivery branch. After fixing and readback, accepted execution 3444 passed 49/49. The failed attempt is not counted as PASS.
- Reused unchanged evidence: T-388 window projections, T-390 actual-LLM recent reference/clarification, T-391 in-memory persistence/preference/idempotency/business-isolation cases. No duplicate reruns.
- Spec: [80](phase-specification/80_T426_MEMORY_STATE_ROLLOVER_CONTRACT_2026-10-29.md); [execution 3444](backups/t426_memory_state_rollover_execution3444_2026-10-29.json); [candidate snapshot](backups/t426_memory_state_rollover_candidate_graph_2026-10-29.json).
- Group C evidence crosswalk: [81](phase-specification/81_GROUP_C_MEMORY_STATE_EVIDENCE_CROSSWALK_2026-10-29.md). C1–C12 now have scoped evidence distributed across T-388/T-390/T-391/T-426; this is not an end-to-end Group C or main-workflow PASS. Physical persistence/source mapping remains deferred.

---

## T-425 — Gate 12 residual adapter contract (PASS_SCOPED_GATE12_FILTER_FIELD_MODE_CONTRACT; 2026-10-29)

- Execution 3442: **6/6 cases, 38/38 assertions PASS** in isolated inactive/unpublished candidate `WHLi4aZI5QEXSdSx`, 4 Manual Trigger/Code nodes, no credentials/I/O.
- Added scoped contracts: unknown filter alias rejected with no decoy records/broadening; known alias `status → Status` maps exactly; partial record preserves Name and marks only Owner missing; complete control remains success; missing and invalid `mode=search` reject before returning records. `mode=index` remains covered by existing T-387 and was not repeated.
- Contract-only synthetic source/config. B1/B4/B5 real non-Product/Service source cases remain BLOCKED, B9 locale-digit/near-match remains OPEN; R-278 remains BLOCKED.
- Spec: [78](phase-specification/78_T425_GATE12_RESIDUAL_ADAPTER_CONTRACT_2026-10-29.md); execution [3442](backups/t425_gate12_residual_contract_execution3442_2026-10-29.json); candidate snapshot [graph](backups/t425_gate12_residual_candidate_graph_2026-10-29.json).

## T-424 — Gate 10 unsupported booking claim Guard (PASS_SCOPED_G10_A3_BOOKING_CLAIM_GUARD; 2026-10-29)

- Executions 3440/3441: **2/2 cases, 13/13 assertions PASS** in inactive/unpublished candidate `2dGgZEQ6xxV05s5k`, 8 Manual Trigger/Code nodes. It used the exact current 87,261-character draft Guard copied into an isolated candidate, no external I/O.
- Negative: synthetic “رزرو ... با موفقیت ثبت شد” with booking capability disabled was replaced with source-limited capacity + clear no-booking disclosure; booking was removed from covered and marked unresolved; answer `partial`, Guard `review_required`. Positive: supported Availability-only answer stayed `complete / passed` with row source evidence and no irrelevant booking disclaimer.
- No actual booking action, real sender, LLM, source connector, or main-workflow run. Gate 10 A4 remains unverified/out of scope until an approved booking operation exists; Gate 10 remains PARTIAL.
- Spec: [77](phase-specification/77_T424_GATE10_BOOKING_CLAIM_GUARD_2026-10-29.md); results [3440/3441](backups/t424_gate10_booking_claim_results_2026-10-29.json); candidate snapshot [graph](backups/t424_gate10_booking_candidate_graph_2026-10-29.json).

## Gate 10 / Gate 12 residual crosswalk (2026-10-29)

- [Residual evidence map 79](phase-specification/79_GATE10_GATE12_RESIDUAL_EVIDENCE_MAP_2026-10-29.md) reconciles existing T-380/T-382–T-386 and T-334–T-339 evidence with T-424; and T-387 with T-425. Gate 10 remains PARTIAL (A4 not approved/configured, A5 has residual combinations). Gate 12 B3/B8/B10 are PASS_SCOPED contract-only; B1/B4/B5 blocked on approved real source, B9 remains open; R-278 BLOCKED.

---

## T-423 — Raw Planner Request-Part Normalization and Lineage (PASS_SCOPED_N8N_RAW_PLANNER_NORMALIZATION_AND_LINEAGE; 2026-10-29)

- Execution 3439: 14/14 existing T-419 Persian fixture-shaped cases and 280/280 assertions PASS.
- Candidate CcbkJxqFMavCLYTB, 12 nodes, SDK validation and fresh read-back confirmed inactive/unpublished, all Code/Manual Trigger nodes, no credentials or I/O.
- Covers deterministic assignment/part IDs; same-domain entity separation; unresolved mappings/references/capabilities; optional-but-requested task semantics; ordered ledger/link preservation through Knowledge Builder, Answer Context, Planning, Writer/Guard-shaped projection; exact provenance; valid-empty versus retrieval error.
- Scope limit: all Planner proposals and retrieval results were synthetic/deterministic. No live LLM or main workflow was run. This does not prove the live Planner emits requested_parts[]; the current Task Generator still says one task per domain. Main integration remains open.
- Spec: [76](phase-specification/76_T423_RAW_PLANNER_REQUEST_PART_NORMALIZATION_N8N_2026-10-29.md); execution result: [3439](backups/t423_raw_planner_normalization_execution3439_2026-10-29.json); candidate graph snapshot: [graph](backups/t423_raw_planner_normalization_candidate_graph_2026-10-29.json).

---

## T-419 — Request-part integration contract and planned prompts (DESIGN_CANDIDATE_NOT_IMPLEMENTED; 2026-10-28)

- Created additive integration contract and 14 Persian synthetic prompt/output fixtures. Status remains **PLANNED_NOT_EXECUTED**.
- Design requires `request_assignment_id`/`request_part_id`, a configured fact/alias registry, explicit task links, separate tasks for different same-domain entities, unresolved-part preservation and Guard coverage per part.
- Evidence: [spec 71](phase-specification/71_T419_REQUEST_PART_INTEGRATION_CONTRACT_2026-10-28.md), [14-case matrix](backups/t419_request_part_prompt_output_fixtures_2026-10-28.json).
- The fixture set has not been run against an LLM or current n8n graph.

---

## T-420 — T-419 fixture matrix integrity audit (PASS_SCOPED_FIXTURE_MATRIX_INTEGRITY; 2026-10-28)

- **15/15 structural checks PASS** over 14 planned cases: unique IDs, Persian messages, expected contracts and critical edge-case presence.
- This is fixture-integrity evidence only. It does not test LLM extraction, answer quality or n8n runtime. T-419 remains planned/unexecuted.
- Evidence: [spec 72](phase-specification/72_T420_REQUEST_PART_FIXTURE_MATRIX_AUDIT_2026-10-28.md), [validator](tests/t420_request_part_fixture_matrix_validator.js), [report](backups/t420_request_part_fixture_matrix_audit_2026-10-28.json).

---

## T-417 — Active Indexer route graph candidate (RUNTIME TEST NOT VERIFIED; 2026-10-28)

- Candidate `SKpifO3CrybYwciz`, 13 nodes, was validated and read back inactive/no-I/O before test attempt.
- Pinned test batch and subsequent read-only workflow/execution checks returned MCP connection failures; no execution ID was returned, and current candidate state is unknown.
- Do not mark PASS or retry blindly. Read history first once n8n MCP access returns. See [spec 70](phase-specification/70_T417_ACTIVE_INDEXER_ROUTE_GRAPH_CANDIDATE_2026-10-28.md).

---
## T-418 — Request-part lineage v2 candidate (PASS_SCOPED_LOCAL_SYNTHETIC_REQUEST_PART_V2; 2026-10-28)

- **30/30 cases PASS; 60/60 assertions PASS**, local JavaScript only.
- Addresses the same-domain multi-entity merge risk: every task must carry an explicit assignment link and exact part IDs. Supported facts link to tasks; unknown fact/domain/owner stays in the ledger as mapping_status=unresolved with a bounded reason and no retrieval link.
- Projection loss, mutation, orphan/duplicate/cross-domain links fail closed; valid-empty is not out-of-stock, retrieval errors require failure_kind and error_code, supported claims require evidence.
- Evidence: [spec 69](phase-specification/69_T418_REQUEST_PART_LINEAGE_V2_2026-10-28.md), [source](tests/t418_request_part_v2_contract.js), [report](backups/t418_request_part_v2_contract_2026-10-28.json).

---

## T-417 — Active Indexer route-graph candidate (VALIDATED, RUNTIME TEST NOT VERIFIED; 2026-10-28)

- Workflow SKpifO3CrybYwciz, candidate graph 13 nodes, version 4343bc28-ee76-4c93-9a1e-612fb1849cb2. Last pre-test read-back: inactive/unpublished, no credentials/I/O nodes.
- A pinned test batch returned MCP UNAVAILABLE/Connection failed; subsequent workflow/execution read-back failed too. No execution ID or accepted runtime result was returned; post-attempt state is not verified. Do not call it PASS.
- When access returns, inspect history first; then run pinned tests one route at a time and read back inactive/no-I/O state. Spec: [70](phase-specification/70_T417_ACTIVE_INDEXER_ROUTE_GRAPH_CANDIDATE_2026-10-28.md).

---
## T-416 — Active Loader + Server Route Guard candidate (PASS_SCOPED_ACTIVE_LOADER_ROUTE_GUARD_CANDIDATE; 2026-10-28)

- Accepted n8n Execution **3428**: **18/18 cases PASS; 36/36 assertions PASS**.
- The candidate embeds the exact active Product Indexer Loader code body behind a simulated server-side route guard. Search route positives for generic/product/service inputs pass; missing mode, index, mode-operation conflict, domain/collection overrides, missing query, invalid filters and unknown routes block before the Loader runs. Persian/Arabic-Indic ID filters normalize to numeric 123.
- Execution 3427 is excluded because the harness assertion accidentally compared case IDs with record-ID filters; the test source was narrowly corrected, read back and re-executed successfully as 3428.
- Workflow `1G2RUn7hXUiZcq3H`, version `476df76b-c5f3-48fe-a82d-c5e5ec1244b2`, 2 Code/Manual nodes, inactive/unpublished, no credentials or I/O. It is not wired into the active Indexer.
- Evidence: [spec 68](phase-specification/68_T416_ACTIVE_LOADER_ROUTE_GUARD_2026-10-28.md), [source](tests/t416_active_loader_route_guard_candidate.js), [report](backups/t416_active_loader_route_guard_execution3428_2026-10-28.json).

---

## T-415 — Webhook Route Boundary Policy (PASS_SCOPED_N8N_WEBHOOK_ROUTE_BOUNDARY_NO_IO; 2026-10-28)

- Execution **3426: 22/22 cases PASS; 44/44 assertions PASS**.
- Public Webhook, Product Search Webhook and Service Search Webhook are all treated as search-only in the candidate. Generic route requires an explicit product/service domain; fixed routes derive their domain/collection from trusted route configuration. All three reject index mode and malformed/conflicting input.
- Historical execution read-back shows the generic Webhook was used for product and service search; it does not prove ingestion is intended on that endpoint.
- Evidence: [spec 67](phase-specification/67_T415_WEBHOOK_ROUTE_BOUNDARY_CANDIDATE_2026-10-28.md), [source](tests/t415_webhook_route_boundary_candidate.js), [report](backups/t415_webhook_route_boundary_execution3426_2026-10-28.json).

---

## T-422 — Candidate Planner/Task Generator schema and request-part lineage PASS (2026-10-28)

- **Execution 3417: 27/27 cases PASS; 124/124 assertions PASS** in an 11-node n8n synthetic no-I/O candidate.
- Workflow `c1n0Ahv3DuLQWsl6`, version `fef4d5f2-df63-41c1-9d94-91c3e6f1671e`, inactive/unpublished after run, no credentials or I/O nodes.
- Candidate schema preserves distinct assignment and per-fact part IDs across Planner-shaped output, Task Generator, CRM Dependency Check, Build Final Tasks, Knowledge Builder, Response Planning, Writer and Guard projections.
- Unknown/missing fact-key or owner mapping remains explicitly unresolved and makes the turn partial while supported parts can still be answered. Retrieval error/empty/wrong-field/missing provenance remain unresolved. Missing/duplicate IDs, dropped links/ledger, free-form writer part and reorder fail closed.
- Evidence: [spec 75](phase-specification/75_T422_PLANNER_TASK_REQUEST_PART_SCHEMA_2026-10-28.md), [report](backups/t422_planner_task_candidate_execution3417_2026-10-28.json), [source bundle](tests/t422_planner_task_candidate_contract_sources.json).
- T-422 is deterministic synthetic evidence only: no LLM call and no main graph edit. It does not prove the real prompt contracts emit the candidate schema.
---

## T-421 — Request-Part Lineage and Projection Chain through Guard (PASS_SCOPED_N8N_SYNTHETIC_REQUEST_PART_PROJECTION; 2026-10-28)

- Execution 3405: **22/22 cases and 80/80 assertions PASS** in the isolated 11-node candidate `zxA9l9QWg9uCB2af`, still inactive/unpublished, no credentials/I/O.
- Verified preservation of assignment IDs and per-fact part IDs through Task Generator, final tasks, Knowledge Builder, Answer Context, Response Planning, Writer and Guard; exact source-field/provenance checks; fail-closed on lost/reordered IDs and invalid writer parts; unresolved required facts stay partial; unrequested enrichment failure remains diagnostic.
- Evidence: [spec 74](phase-specification/74_T421_REQUEST_PART_PROJECTION_GUARD_N8N_2026-10-28.md), [report](backups/t421_request_part_projection_execution3405_2026-10-28.json), [sources](tests/t421_request_part_projection_candidate_sources.json).
- Deterministic candidate plumbing only; no LLM extraction or main workflow implementation.
---

## T-420 — Auth-configured Search Route Candidate (PASS_SCOPED_N8N_ROUTE_GRAPH_WITH_AUTH_CREDENTIAL_BLOCKER; 2026-10-28)

- Candidate `43exUcsOdxr8DDYT`, version `a20a398a-56a6-4aa8-b378-544c094a9fed`, 9 nodes, inactive/unpublished.
- Executions 3393–3397 succeeded; **7/7 scenario checks PASS** across product valid search, service valid search, both index-on-search attempts, both wrong-domain attempts, and a synthetic explicit-index probe. Search routes reached only the in-memory search sentinel; explicit index reached only the index-block sentinel. `qdrantWrite=false`, `externalIO=false`.
- Candidate product/service webhooks declare `authentication=headerAuth` with unique non-production paths, **but credentials are not bound** and endpoint authentication was not tested because runs used pinned data, not HTTP.
- Do not activate/publish. Owner must provision/attach an approved Header Auth credential and run negative/positive endpoint checks without Qdrant. Generic UUID ingestion is intentionally excluded pending owner/source/path review.
- Evidence: [spec 73](phase-specification/73_T420_AUTH_CONFIGURED_SEARCH_ROUTE_CANDIDATE_2026-10-28.md), [report](backups/t420_authenticated_search_route_candidate_2026-10-28.json).

---

## T-419 — Search-vs-Index Switch isolation in n8n (PASS_SCOPED_N8N_NO_IO_SEARCH_INDEX_SWITCH; 2026-10-27)

- Workflow `8WR2MqkOp6LEfZ1j`, version `2faa38bb-649c-419d-aad3-0738f3d7e0e2`, nine nodes, inactive/unpublished, no credentials or external-I/O nodes.
- Executions **3370, 3371, 3372 SUCCESS**; **7/7 scenario checks PASS**. Valid product/service search reaches only `Search Path Sentinel — In-Memory`; index-on-search and wrong-domain inputs block before Switch; explicit synthetic index probe reaches only `Index Path Block Sentinel — In-Memory` and returns `indexWriteExecuted=false`, `qdrantWrite=false`, `externalIO=false`.
- This is real n8n Switch-path evidence but sentinel-only; no embeddings, HTTP, Qdrant, active Indexer, or main workflow executed. Evidence: [spec 72](phase-specification/72_T419_SEARCH_INDEX_SWITCH_SENTINEL_N8N_HARNESS_2026-10-27.md), [report](backups/t419_search_index_switch_sentinel_2026-10-27.json), [source](tests/t419_search_index_switch_sentinel_nodes.js).

---

## T-418 — Search-route filter hardening (PASS_SCOPED_N8N_NO_IO_SEARCH_ROUTE_FILTER_HARDENING; 2026-10-27)

- Candidate workflow `7AhfVC7Cow8n818j`, current version `e573275d-b4bb-4ef0-bb75-df5cdd294fca`, 4 nodes, inactive/unpublished.
- Execution 3363 product: **18/18 PASS**. Execution 3364 service: **15/15 PASS**. Total **33/33 cases**; no I/O.
- Covers fixed route binding, invalid modes, domain/collection override, malformed and unknown filters, Persian/Arabic-Indic ID normalization, record-ID alias conflicts, exact-filter types, and product numeric/range validation.
- Candidate webhook authentication is none; not authorized for activation/publication. See [spec 71](phase-specification/71_T418_SEARCH_ROUTE_FILTER_HARDENING_2026-10-27.md), [T-417 topology spec 70](phase-specification/70_T417_ACTIVE_BASED_SEARCH_ROUTE_CANDIDATE_2026-10-27.md), [report](backups/t418_search_route_filter_hardening_2026-10-27.json).

---

## T-417 — Active-based Product/Service Search Route Candidate Graph (PASS_SCOPED_N8N_NO_IO_ROUTE_GRAPH; 2026-10-27)

- Candidate workflow 7AhfVC7Cow8n818j, version 45eff5e3-870a-4bfd-aa4d-a9c9ff00234d, four nodes, inactive/unpublished, no credentials or I/O.
- Product route: Execution 3342, 8/8 cases PASS. Service route: Execution 3344, 7/7 cases PASS. **15/15 cases and 30/30 assertions PASS.**
- Candidate-only unique webhook paths are connected directly to route validators. Product stays product/products even with caller lookup_type=service_search; service stays service/services even with caller lookup_type=product_search. Invalid mode, conflicts, wrong domain/collection, empty query and bad filter shape block.
- No loader/Switch/HTTP/Qdrant or live webhook execution; no active workflow changed. Generic ingestion remains excluded.
- Evidence: spec 70 (phase-specification/70_T417_ACTIVE_BASED_SEARCH_ROUTE_CANDIDATE_2026-10-27.md), product validator (tests/t417_product_search_route_validator_candidate.js), service validator (tests/t417_service_search_route_validator_candidate.js), report (backups/t417_route_binding_candidate_exec3342_3344_2026-10-27.json).

---

## T-416N — Compact caller route-binding contract in n8n (PASS_SCOPED_N8N_NO_IO_CALLER_ROUTE_BINDING; 2026-10-27)

- **Execution 3329: 14/14 cases PASS, 28/28 assertions PASS.**
- Workflow `msByZYHUYfajv6HI`, version `9db2f22b-b16a-4e05-9e97-edcc5ed75655`, two Code-only nodes, post-run inactive/unpublished, no credentials/I/O.
- Product route stays bound to product despite `lookup_type=service_search`; Service route stays bound to service; mode conflicts, domain/collection override and index on search route fail closed; numeric Persian/Arabic-Indic IDs normalize; generic ingestion requires trusted server-side authorization and allowlisted synthetic source.
- Candidate test only; route identity/auth are harness arguments, not proof live webhook integration is correct.
- Evidence: [spec 69](phase-specification/69_T416N_CALLER_ROUTE_BINDING_N8N_HARNESS_2026-10-27.md), [source](tests/t416n_compact_caller_route_contract.js), [report](backups/t416n_caller_route_binding_execution3329_2026-10-27.json).

---

## T-416 — Caller-shaped route binding candidate (PASS_SCOPED_LOCAL_SYNTHETIC_CALLER_ROUTE_BINDING; 2026-10-27)

- **19/19 cases, 38/38 assertions PASS** in pure local JavaScript with synthetic fixtures.
- Product Search route ignores caller `lookup_type` as a domain selector; Service route remains fixed to service; both search routes reject invalid mode/conflicts/overrides; ingestion requires separately trusted synthetic source auth and always returns `qdrantWrite=false`.
- This is local-only evidence, not n8n runtime. A separate harness creation attempt failed SDK parsing before creating a workflow; no workflow was changed.
- Evidence: [spec 68](phase-specification/68_T416_CALLER_ROUTE_BINDING_CANDIDATE_2026-10-27.md), [source](tests/t416_caller_route_binding_candidate.js), [report](backups/t416_caller_route_binding_local_2026-10-27.json).

---

## T-415 — Product Indexer route topology and caller-contract audit (PASS_SCOPED_READ_ONLY_ROUTE_TOPOLOGY_AUDIT; 2026-10-27)

- Active Indexer has three POST webhook routes; all connect directly to the shared loader with no route guard in the active version.
- The known main-workflow children call product-search and service-search. Product Lookup forwards caller `lookup_type` without a domain field; active loader can use it to choose service vs product when domain is missing. Service Lookup sets `domain=service` explicitly.
- The inactive Service Indexer shares the generic UUID webhook path with active Product Indexer. Keep it inactive until route uniqueness and ingestion contract are resolved.
- Two attempts to create a separate n8n T-415 harness failed SDK parsing before any workflow was created. T-415 is static/read-only evidence; T-414 remains the latest accepted route-policy runtime candidate.
- Evidence: [spec 67](phase-specification/67_T415_INDEXER_ROUTE_TOPOLOGY_AUDIT_2026-10-27.md), [report](backups/t415_indexer_route_topology_audit_2026-10-27.json).

---

## DATA-008 — Header inventory attempt blocked (2026-10-27)

- Read-only sheet resource lookup attempted for Bale_CRM_Test; Google Sheets account requires reconnection and Google Sheets account 2 has no access token. The call returned no tab metadata; no cell values were read and no sheet was changed.
- Exact physical Customer_State duplicate headers and CRM_Final/V2_Legacy_CRM_Final comparison remain **NOT VERIFIED**. The synthetic V2 fixture does not substitute for physical schema evidence.
- Resume using [26_GEMINI_EXACT_HEADER_INVENTORY_PROMPT.md](phase-specification/26_GEMINI_EXACT_HEADER_INVENTORY_PROMPT.md) only with a read-only authorized path. No customer row values should be included in the evidence.

---

## T-414 — Indexer Route-Policy Candidate (PASS_SCOPED_N8N_NO_IO_INDEXER_ROUTE_POLICY_CANDIDATE; 2026-10-27)

- **Execution 3284: 18/18 cases PASS; 36/36 assertions PASS** in a separate 2-node Code-only n8n harness.
- Workflow hzJcfkC3iYp7UgbM, version e8920290-9e93-4830-a394-9c1e951e53db, inactive/unpublished after run, no credentials or external-I/O nodes.
- Blocks missing/invalid/conflicting mode, index on query-only routes, caller domain/collection override, missing query, malformed filters and invalid numeric filters; normalizes Persian/Arabic-Indic record IDs; separates ingestion under a server-side source-authorization policy.
- Candidate result for ingestion contains qdrantWrite=false; no HTTP/Qdrant action was performed.
- Does not fix or mutate the current active Product Indexer. Its active/draft divergence remains a release blocker; see [spec 66](phase-specification/66_T414_INDEXER_ROUTE_POLICY_CANDIDATE_2026-10-27.md) and [report](backups/t414_indexer_route_policy_execution3284_2026-10-27.json).

---

## T-412 — Request-Part Lineage in Isolated n8n Harness (PASS_SCOPED_N8N_SYNTHETIC_REQUEST_PART_LINEAGE; 2026-10-27)

- **Accepted Execution 3278: PASS**; 45/45 candidate cases (T-407 18/18; T-408 18/18; T-409 9/9) and **4/4 additional checks PASS**.
- Workflow `2djHdiCAgo2X2xhc`, final version `3dc36953-275d-42d6-b786-7fd3c4b4ce75`, two nodes, no credentials/external-I/O nodes, post-run `active=false`, `activeVersionId=null`.
- Current-shaped Planner output without per-fact `requested_parts` is rejected; additive price+inventory parts map separately; valid candidate lineage passes; lossy projection blocks.
- Execution 3277 is excluded because one assertion expected a narrower diagnostic label. The assertion was corrected and 3278 re-run.
- Scope: synthetic n8n runtime only; no main workflow, LLM fact extraction, caller/child, source I/O, Qdrant, Indexer or sender.
- Evidence: [spec 64](phase-specification/64_T412_REQUEST_PART_LINEAGE_N8N_HARNESS_2026-10-27.md), [report](backups/t412_request_part_lineage_execution3278_2026-10-27.json).

---

## T-413 — Exact Saved Product Indexer Active/Draft Loader Contract (PASS_SCOPED_EXACT_SAVED_LOADER_CONTRACT; 2026-10-27)

- **8/8 cases, 16/16 assertions PASS** by evaluating exact saved `Default Data Loader1` JS bodies from active and draft versions as pure transforms; no workflow or external service was invoked.
- Active `Product Indexer` version `38f32a65-5c5e-456c-b565-893d197fc7e6` (13 nodes) differs from draft `72c9deb5-fc0b-44de-b9d5-60c51aa0511d` (15 nodes; two draft-only search validators).
- Active mode fallback selects the index branch for missing/unknown mode and does not reject conflicting `mode/operation`. Draft requires mode, rejects conflicts and normalizes Persian/Arabic-Indic record-ID digits.
- Historical Execution **3267** ran active loader `operation=index`, product ID `987654`, through HTTP Qdrant1 (PUT points) with node status success. The independent persistent-state read-back is not available in this report. This is historical I/O evidence, not a test performed here.
- **No publication of the divergent draft and no live indexing allowed.** Prepare and test an active-based, narrowly reviewed candidate first.
- Evidence: [spec 65](phase-specification/65_T413_PRODUCT_INDEXER_ACTIVE_DRAFT_AUDIT_2026-10-27.md), [report](backups/t413_product_indexer_loader_contract_audit_2026-10-27.json).

---

## T-411 — Identity bridge fail-closed contract candidate (PASS_SCOPED_LOCAL_SYNTHETIC_IDENTITY_CONTRACT; 2026-10-27)

- **21/21 cases PASS; 42/42 assertions PASS** in local JavaScript using only synthetic V2 identity/customer fixtures.
- Exact evidence: [spec 63](phase-specification/63_T411_IDENTITY_BRIDGE_FAIL_CLOSED_CONTRACT_2026-10-27.md), [source](tests/t411_identity_bridge_contract_candidate.js), [report](backups/t411_identity_bridge_contract_2026-10-27.json).
- Required key: Business_ID + Channel + Channel_Account_ID + Platform_User_ID → Customer_ID. Same platform ID 777001 stays isolated across A001/B002. Missing/untrusted scope, inactive/duplicate mappings, malformed ID, missing/duplicate customer row or scope mismatch fails closed.
- Contract-only result: synthetic identity map not approved physical source; scope_source=trusted_workflow_config is a proposed field, not verified in main n8n. ID-001/DATA-008 and runtime integration remain open.

---

## T-410 — V2 synthetic fixture pack consistency audit (PASS_SCOPED_OFFLINE_FIXTURE_AUDIT_WITH_REVIEW_ITEMS_OPEN; 2026-10-27)

- Source: Library artifact `CRM_Test_Data_Pack_V2.xlsx`, version 1. Original artifact was inspected but not modified. Evidence: [spec 62](phase-specification/62_T410_V2_FIXTURE_PACK_AUDIT_2026-10-27.md), [structured report](backups/t410_v2_fixture_pack_audit_2026-10-27.json).
- **96/96 adapter-fixture contract checks PASS** across 18 fixtures; **131/131 structural/data-integrity checks PASS** across the 13 `V2_` tabs.
- 32 status combinations are **consistent with the DATA-010 draft's separate fields**: 24 conversation-log rows have receipt IDs, and all 8 customer-state aggregates point to source conversations with confirmed receipt-backed delivery. Preserve `Response_Status=prepared` with `Delivery_Status=confirmed` as a regression case; the physical schema is still unapproved.
- One known identity scope blocker: legacy flat rows lack `Business_ID`, and `User_ID=777001` is used in both A001/B002. Require trusted scope binding or fail closed.
- Fixture-only PASS; no n8n workflow/LLM/live source/gateway/send/I/O was executed or modified. Main current-draft parity and release gates remain open.
- Next: fresh read-only n8n reconciliation, then isolated T-407/T-408/T-409 runtime harness if warranted; resolve lifecycle and physical identity/source mapping before integration acceptance.

---

## T-409 — Planner Mapper → Request-Part Lineage Chain (PASS_SCOPED_LOCAL_SYNTHETIC_PLANNER_LINEAGE_CHAIN; 2026-10-27)

- **9/9 chain cases PASS, 0 failures** by invoking the committed T-408 mapper and T-407 lineage validator against synthetic fixtures in an isolated JavaScript execution. No n8n/LLM/live workflow/external I/O.
- Source: [tests/t409_planner_lineage_chain.js](tests/t409_planner_lineage_chain.js); report: [backups/t409_planner_lineage_chain_2026-10-27.json](backups/t409_planner_lineage_chain_2026-10-27.json); spec: [61](phase-specification/61_T409_PLANNER_LINEAGE_CHAIN_2026-10-27.md).
- The chain covers single/multiple facts, mixed domains, explicitly requested optional tasks, marked unrequested enrichment, current-style Planner output without requested parts, unsupported fact keys, and fail-closed lossy/missing mappings.
- This is a synthetic candidate-to-candidate contract PASS, not n8n or production integration. Current-draft parity remains blocked by n8n MCP internal errors.
- **Next runtime gate after read-only access returns:** fresh current-draft/harness/Indexer read-back, then run T-407/T-408/T-409 in a separate no-I/O n8n harness. **T-380 already PASS_SCOPED (Execution 2773, 14/14) and T-381–T-386 have scoped evidence**; Gate 10 remains PARTIAL at goal level, so only new uncovered Guard cases should be run.
---

## T-408 — Planner-to-Request-Part Mapper Candidate (PASS_SCOPED_LOCAL_SYNTHETIC_PLANNER_MAPPING; 2026-10-27)

- **18/18 cases PASS, 0 failures**. Synthetic mapper generates turn-local IDs, maps explicit request parts to configured task domains, and fails closed on missing/unresolved owners, missing/unsupported fact keys, duplicate IDs, role mismatch, or task ambiguity.
- Explicitly unrequested optional enrichment now carries `request_link_status=unrequested_enrichment` and `user_requested=false`; explicitly requested parts remain linked even when the domain task role is optional.
- Source: [tests/t408_planner_to_request_part_mapper_candidate.js](tests/t408_planner_to_request_part_mapper_candidate.js); report: [backups/t408_planner_request_part_mapping_2026-10-27.json](backups/t408_planner_request_part_mapping_2026-10-27.json); spec: [60](phase-specification/60_T408_PLANNER_REQUEST_PART_MAPPING_CANDIDATE_2026-10-27.md).
- Proposed `requested_parts` and `supported_fact_keys` fields are not verified production fields. The test is not an n8n execution.
---

## T-407 — Request-Part Lineage Contract Candidate (PASS_SCOPED_LOCAL_SYNTHETIC_LINEAGE_CONTRACT; 2026-10-27)

- **Committed-source execution:** 18/18 cases PASS, 0 failures in the isolated JavaScript contract model. No n8n/LLM/live workflow/external I/O was involved.
- Source: [tests/t407_request_part_lineage_contract.js](tests/t407_request_part_lineage_contract.js); report: [backups/t407_local_request_part_lineage_contract_2026-10-27.json](backups/t407_local_request_part_lineage_contract_2026-10-27.json); spec: [59](phase-specification/59_T407_REQUEST_PART_LINEAGE_CONTRACT_CANDIDATE_2026-10-27.md).
- Cases cover valid/legacy schema, multiple facts per assignment, mixed-domain linkage, missing/duplicate IDs, owner mismatch, orphan refs, dropped projection links, unresolved owner, missing fact key, optional-but-requested tasks, and multiple assignments in one domain linked explicitly.
- This is a schema/linkage PASS only. It does not prove current Planner output generates the proposed fields or that the live answer stack resolves every requested fact. Current-draft parity is still blocked because read-only n8n MCP calls fail internally.
---

## T-406 — Planner request-part data-flow audit (CONFIRMED_CURRENT_DRAFT_GAP_BY_READ_ONLY_AUDIT; 2026-10-27)

- Read-only analysis of archived snapshot `backups/bale_crm_2_t233_pretest_live_snapshot_2026-10-14.json` (workflow version `260f1654-e0d5-409b-af9c-0e773f595a96`) found a likely gap: Planner has assignment-level `request_assignments`, while Task Generator emits only `tasks` and `optional_domains`; Build Final Tasks / Knowledge Builder / compact response-planning context do not reconstruct a stable field-level request-part mapping in that snapshot.
- Spec: [58 — T-406 Planner Request-Part Data-Flow Audit](phase-specification/58_T406_PLANNER_REQUEST_PART_DATAFLOW_AUDIT_2026-10-27.md).
- **Current draft parity was checked read-only on 2026-10-27:** current version `2876a51e-a8f6-4a2e-ac2a-15fab14e4f51` still has no stable `request_assignment_id`, `requested_parts`, `request_part_id`, `requested_fact_key`, or task request-link fields. Planner assignment-level output is not preserved by Build Final Tasks/Knowledge Builder. No main workflow execution or edit occurred; see updated spec 58.
- T-405 / Execution 3276 remains the latest accepted runtime result: 12/12 synthetic cases and 42/42 assertions PASS. T-405 does not prove the live Planner generates/propagates its synthetic `answer_parts` mapping.
- No workflow, node, caller, child, Sheet, CRM, Qdrant, gateway, Indexer, or send path was changed or executed for T-406.
---

## T-405 — Retrieval status consumer projection and request-part contract (PASS_SCOPED_SYNTHETIC_CONSUMER_PROJECTION_CONTRACT; 2026-10-26)

- Final accepted Execution **3276**: **12/12 cases PASS, 42/42 assertions PASS, 0 failures**.
- Harness: [CRM T-405 Retrieval Status Consumer Projection Contract — Synthetic No I/O](https://desktop-60tp8ff.tail10f800.ts.net/workflow/9oZrIVrIa85UUade), final version `df0bf501-0647-4d87-9e7f-a541db164233`; inactive/unpublished, 2 nodes, no credentials/I/O.
- Evidence: [spec 57](phase-specification/57_T405_RETRIEVAL_STATUS_CONSUMER_PROJECTION_2026-10-26.md), [report](backups/t405_retrieval_status_consumer_projection_execution3276_2026-10-26.json), [source](tests/t405_retrieval_status_consumer_projection_node.js).
- Key distinction: `task_role=optional` does not mean a user did not ask for that part. A failed optional retrieval that maps to an explicit request part must remain unresolved; an unrequested enrichment failure remains diagnostic only. Valid-empty means the retrieval ran and returned no record, not that the requested fact was answered.
- The current compaction layers drop additive `source_status/failure_kind/error_code`; the proposed projection preserved them. A missing request-part mapping is explicitly blocked rather than guessed.
- Execution 3275 is excluded due to an incorrectly typed assertion comparing readiness enum `ready` with boolean `true`; only Execution 3276 counts as PASS.
---

## T-404 — Required retrieval readiness vs overall retrieval status (PASS_SCOPED_SYNTHETIC_RETRIEVAL_POLICY_MATRIX; 2026-10-26)

- Final accepted Execution **3274**: **11/11 cases PASS, 30/30 assertions PASS, 0 failures**.
- Harness: [CRM T-404 Required vs Optional Retrieval Status Matrix — Synthetic No I/O](https://desktop-60tp8ff.tail10f800.ts.net/workflow/gXko90T42ifHoHB5), ID `gXko90T42ifHoHB5`, final version `8c8c2504-aee4-44e4-b5e1-3621eb9fd19c`; inactive/unpublished, 2 nodes, no credentials/I/O.
- Evidence: [spec 55](phase-specification/55_T404_REQUIRED_OPTIONAL_RETRIEVAL_POLICY_2026-10-26.md), [report](backups/t404_retrieval_policy_matrix_execution3274_2026-10-26.json), [source](tests/t404_retrieval_policy_matrix_node.js).
- Important result: overall retrieval status aggregates all requested domains; optional failure can make the aggregate partial/failed while `required_retrieval_complete=true`. The Guard's required-domain recovery path should determine whether user-required parts remain unresolved, rather than treating top-level `partial` alone as an answer failure.
- Edge case: zero required domains makes `[].every(...)` true. For a future candidate, keep global retrieval status and answer-readiness as separate concepts; do not interpret the boolean as proof required work existed.
- Execution 3273 is excluded: one incorrect expected readiness label was corrected; only 3274 counts as PASS.
---

## T-403 — Knowledge Builder ↔ T-400 retrieval status compatibility mapping (PASS_SCOPED_SYNTHETIC_KB_STATUS_MAPPING; 2026-10-26)

- Execution **3272**, success; **17/17 cases PASS, 20/20 assertions PASS**.
- Harness: [CRM T-403 Knowledge Builder Status Mapping Contract — Synthetic No I/O](https://desktop-60tp8ff.tail10f800.ts.net/workflow/1tWmK0AyiS8xkgd1), ID `1tWmK0AyiS8xkgd1`, version `69ed7e1c-22b2-4faa-b3e1-a3d749405b54`; post-run inactive/unpublished, 2 nodes, no credentials/I/O.
- Evidence: [spec 54](phase-specification/54_T403_KNOWLEDGE_BUILDER_T400_STATUS_CROSSWALK_2026-10-26.md), [result](backups/t403_knowledge_builder_status_mapping_execution3272_2026-10-26.json), [source](tests/t403_knowledge_builder_status_mapping_node.js).
- Proposed compatibility mapping: T-400 application/transport/invalid-schema/invalid-request states map to legacy `error` with additive `source_status`, `failure_kind`, and `error_code`; `missing_result` stays distinct; only a validated domain array can be `empty`.
- Open policy: optional-domain failures currently contribute to overall Knowledge Builder status even when all required domains succeed. T-403 records this as an explicit decision, not a silent assumption. No main workflow node was executed/changed.
---

## T-402 — T-398 Caller Envelope → T-400 Retrieval Result Contract Bridge (PASS_SCOPED_SYNTHETIC_RESULT_BRIDGE_CONTRACT; 2026-10-26)

- Final accepted Execution **3271**, success; **13/13 cases PASS, 24/24 assertions PASS**. Earlier Execution 3270 exposed two faulty assertions in the test draft; those were corrected, and 3270 is not a PASS.
- Harness: [CRM T-402 Caller Retrieval Result Bridge Contract — Synthetic No I/O](https://desktop-60tp8ff.tail10f800.ts.net/workflow/FZ619RDl6C3oZmQx), version `6e1acbd9-71cb-4e28-a902-59dfb5d0adc4`; inactive/unpublished, 2 nodes, no credentials/I/O.
- Evidence: [spec 53](phase-specification/53_T402_CALLER_TO_RETRIEVAL_RESULT_BRIDGE_2026-10-26.md), [result](backups/t402_result_bridge_execution3271_2026-10-26.json), [source](tests/t402_caller_retrieval_result_bridge_node.js).
- Findings: T-398 mock caller emits `data[]`; T-400 requires `products[]/services[]`. Passing the envelope directly mislabels success/empty as missing_result; transport_error also needs an explicit transport marker before normalisation. Candidate bridge passed success/empty/application/transport/schema/domain/dedup cases. This is not the production caller/gateway boundary.
---

## T-401 — Legacy → DATA-010 Canonical → T-399 Compatibility Chain (PASS_SCOPED_SYNTHETIC_END_TO_END_CONTRACT; 2026-10-26)

- Final accepted Execution **3269**, success; **14/14 cases PASS, 38/38 assertions PASS**. Execution 3268 failed on an initial duplicate declaration and is excluded from PASS totals.
- Harness: [CRM T-401 Legacy Canonical Compatibility Chain — Synthetic No I/O](https://desktop-60tp8ff.tail10f800.ts.net/workflow/xoW3rMBpUGLeeTE2), version `d12a0a40-55a0-4937-b722-be63146599ae`; inactive/unpublished, 2 nodes, no credentials/I/O.
- Evidence: [spec 52](phase-specification/52_T401_LEGACY_CANONICAL_COMPATIBILITY_CHAIN_2026-10-26.md), [result](backups/t401_legacy_canonical_compatibility_execution3269_2026-10-26.json), [source](tests/t401_legacy_canonical_compatibility_chain_node.js).
- This chains a newly explicit T-396-contract-compatible subset mapper with the exact T-399 projection helper. It does not call the T-396/T-399 workflows or read physical Google Sheets. Physical DATA-008 mapping and production integration remain open.
---

## T-399 — DATA-010 canonical-to-legacy compatibility projection (PASS_SCOPED_N8N_SYNTHETIC_CONTRACT_PROJECTION; 2026-10-23)

- Workflow `CRM — DATA-010 Compatibility Projection Harness (Synthetic, No I/O)`, ID `NyxZioUdlTEfbvu6`, final version `22baa85f-ab4e-4377-bde1-35a1281e707e`, inactive/unpublished.
- Execution 3265 success: **21/21 cases PASS; 60/60 assertions PASS; 0 failures**.
- Evidence: [phase-specification/50_T399_DATA010_COMPATIBILITY_PROJECTION_2026-10-23.md](phase-specification/50_T399_DATA010_COMPATIBILITY_PROJECTION_2026-10-23.md), [result](backups/t399_data010_projection_execution3265_2026-10-23.json), [exact Code-node source](tests/t399_data010_projection_matrix_node.js).
- Covered canonical scope vs legacy User_ID, current-inbound ID preservation/exclusion, 5-turn cap, conservative completed-turn eligibility, fail-closed rejection/type validation, delivery status, Facts/Insights separation, provenance, missing/null/empty/0/false/unknown, Opt_Out null, and aggregate source refs.
- A correction during the run added selected recent-turn source refs to outer Source_Refs; final Execution 3265 passes the added assertion as well.
- Limit: candidate projection function only; no execution of main Build Customer Context, no physical Sheet mapping, and no production adapter integration. Recent-turn eligibility is a conservative proposed rule.
---

## T-398 — Mock caller status envelopes + thrown child-error propagation (PASS_SCOPED_N8N_MOCK_CALLER_AND_ERROR_PROPAGATION; 2026-10-23)

- Specification: [phase-specification/49_T398_MOCK_CALLER_STATUS_AND_THROWN_ERROR_TEST_2026-10-23.md](phase-specification/49_T398_MOCK_CALLER_STATUS_AND_THROWN_ERROR_TEST_2026-10-23.md); structured result: [backups/qa_caller_status_harness_t398_2026-10-23.json](backups/qa_caller_status_harness_t398_2026-10-23.json).
- Parent Execute Sub-workflow harness, Execution 3255: **4/4 cases PASS, 16/16 assertions PASS**. Four real n8n Execute Sub-workflow calls targeted only a dedicated synthetic child workflow.
- Actual thrown child error, parent Execution 3262: **1/1 case PASS, 3/3 assertions PASS**; child Execution 3263 failed as deliberately expected and parent `onError=continueRegularOutput` surfaced the error to the next node.
- Combined evidence: **5/5 cases, 19/19 assertions PASS**; all four new workflows read back inactive/unpublished with no external I/O nodes.
- Evidence limit: child-error and transport-error statuses in Execution 3255 are synthetic envelopes; no real gateway or network outage was tested. This is not a test of the real Product/Service child workflows or main caller nodes.
- Code evidence: `tests/qa_caller_mock_child_stub_node.js`, `tests/qa_caller_status_verifier_node.js`, `tests/qa_throwing_child_stub_node.js`, `tests/qa_throwing_child_error_verifier_node.js`.
---

## T-399 — DATA-010 Canonical Context Projection Candidate (PASS_SCOPED_N8N_SYNTHETIC_PROJECTION_QA; 2026-10-23)

- Harness: [CRM — DATA-010 Canonical Context Projection Candidate (Synthetic, No I/O)](https://desktop-60tp8ff.tail10f800.ts.net/workflow/Ih1qai9ZELfQUAVl), ID `Ih1qai9ZELfQUAVl`, final version `d5ae1e37-afe6-40b8-b7a9-d5726835d0a2`.
- **Final accepted Execution 3253: success; 22/22 cases PASS, 62/62 assertions PASS, 0 failures.**
- Exercises synthetic legacy-flat CRM row → versioned DATA-010 canonical envelope plus distinct compatibility projection, exact active identity binding, cross-tenant separation, mixed/missing/ambiguous scope fail-closed, inbound dedup by either ID, five confirmed recent exchanges, Facts/Insights separation, preference provenance, stale/legacy states and non-authoritative snapshots.
- Post-run read-back: inactive/unpublished, unchanged version, two nodes, no external I/O/credentials.
- Evidence: [spec 50](phase-specification/50_DATA010_CANONICAL_PROJECTION_CANDIDATE_T399_2026-10-23.md), [source](tests/qa_data010_canonical_projection_candidate_t399.js), [report](backups/qa_data010_canonical_projection_candidate_execution3253_2026-10-23.json).
- Scope limit: no physical CRM_Final/Customer_State tab read, no approved operational identity-map source, no live receipt semantics, and no modification or runtime proof of existing Build Customer Context/main integration. Earlier development attempts were not accepted as PASS; only execution 3253 is the final pass.
---

## T-400 — Retrieval Result Contract Guard (PASS_SCOPED_N8N_RETRIEVAL_CONTRACT_GUARD; 2026-10-23)

- Harness: [CRM — Retrieval Result Contract Guard (Synthetic, No I/O)](https://desktop-60tp8ff.tail10f800.ts.net/workflow/Y0ffcRswvLINF7mL), ID `Y0ffcRswvLINF7mL`, version `3ca8fe62-65be-48f1-b4ce-14d7ecddce1f`.
- **Execution 3254: success; 18/18 cases PASS, 42/42 assertions PASS, 0 failures.**
- Tests proposed normalization for product/service arrays, valid-empty, structured application error vs transport failure, `count=0` without required array, wrong-type/missing arrays, error precedence, duplicate rows, count mismatch, wrong domain and unsupported domain.
- The two T-398 gaps are fixed in the candidate contract: `application_error` and `transport_error` are distinct; `count=0` without `products[]`/`services[]` is `missing_result`, never valid-empty.
- Evidence: [spec 51](phase-specification/51_T400_RETRIEVAL_RESULT_CONTRACT_GUARD_2026-10-23.md), [source](tests/retrieval_result_contract_guard_t400.js), [report](backups/retrieval_result_contract_guard_execution3254_2026-10-23.json).
- Post-run read-back: inactive/unpublished, unchanged version, two Code/Manual Trigger nodes, no credentials or external-I/O node.
- **Scope limit:** This tests a proposed in-memory result normalizer, not the existing Knowledge Builder or actual Execute Workflow failure propagation. The separate parent/child stub boundary run was blocked by tool safety and has no execution ID. No original Product/Service child, gateway, caller, Sheet, CRM, Qdrant, sender or Product Indexer ran.
---

## T-398 — Product/Service parent retrieval contract diagnostic (PARTIAL_KNOWN_CONTRACT_GAPS; 2026-10-23)

- Harness: [CRM — Product Service Parent Caller Contract Diagnostic (Synthetic, No I/O)](https://desktop-60tp8ff.tail10f800.ts.net/workflow/WcBCiZQWWrssoK95), ID `WcBCiZQWWrssoK95`, version `8a9a412f-2ff5-4f2b-8f3f-347b5d59738f`.
- Execution **3250 success**; 9 diagnostic cases: **7 matched, 2 known gaps**; harness read-back confirmed inactive/unpublished, unchanged version, 3 Code/Manual nodes and no external-I/O nodes.
- Evidence: [spec 49](phase-specification/49_PARENT_CALLER_RETRIEVAL_CONTRACT_DIAGNOSTIC_2026-10-23.md), [report](backups/qa_parent_caller_contract_diagnostic_execution3250_2026-10-23.json), [source](tests/qa_parent_caller_contract_diagnostic_source_3250.js).
- Gaps: (1) transport-like execution failure and application error both map to generic `error`; (2) `count=0` without required `products[]/services[]` is classified as `empty` instead of invalid/missing result.
- A separate actual Execute Workflow boundary harness was created: [CRM — Parent Caller Stub Integration](https://desktop-60tp8ff.tail10f800.ts.net/workflow/j5BCnVByOS9Tvqfx), parent ID `j5BCnVByOS9Tvqfx`, child stub ID `S6a9RaCBjEgzlKLA`. Its execution request was blocked by tool safety checks; it has **no execution ID**, so no integration result is claimed. Both remain inactive/unpublished.
- No original Product/Service child, HTTP gateway, caller, Sheet, CRM, Qdrant, sender or Product Indexer was executed.
---

## T-397 — QA-005 DATA-010 canonical context contract reference model (PASS_SCOPED_N8N_SYNTHETIC_CONTRACT_HARNESS; 2026-10-23)

- Harness: [CRM — QA-005 DATA-010 Contract Reference Model (Synthetic, No I/O)](https://desktop-60tp8ff.tail10f800.ts.net/workflow/HK5B0zKQJ6E24DqP), ID `HK5B0zKQJ6E24DqP`, version `da651a0a-5a31-4c5e-a12e-0a87ec8e399b`.
- **Execution 3249: success; 21/21 scenarios PASS, 56/56 assertions PASS, 0 failures.** Manual execution on 2026-10-23 from 12:22:15.395Z to 12:22:16.061Z.
- Post-run read-back: inactive/unpublished (`active=false`, `activeVersionId=null)), exactly 2 nodes (Manual Start + Code), no external I/O node or credential. Same version ID after run.
- Exact source: [tests/qa_005_n8n_harness_code_execution3249.js](tests/qa_005_n8n_harness_code_execution3249.js); specification: [phase-specification/47_QA005_DATA010_CONTRACT_REFERENCE_MODEL_2026-10-23.md](phase-specification/47_QA005_DATA010_CONTRACT_REFERENCE_MODEL_2026-10-23.md); output: [backups/qa_005_contract_reference_model_result_2026-10-23.json](backups/qa_005_contract_reference_model_result_2026-10-23.json).
- Coverage includes scoped identity/cross-tenant collision, fail-closed missing/ambiguous identity, duplicate-header blocking, 5-turn history and current-inbound exclusion, incomplete history, valid-empty vs source-error, delivery receipt, provenance/type semantics, stale data, JSON declared types, legacy snapshot limits and not inventing token counts.
- **Evidence limit:** this is a real n8n execution of an in-memory synthetic reference model, not the production adapter, the existing Build Customer Context node, live Sheet parsing, or full caller/integration behavior. No live Sheets/CRM/Qdrant/HTTP/caller/sender/Product Indexer access occurred.
- Open: physical semantics of 9 duplicated Customer_State header groups, 24 ordinary-text values in candidate JSON columns, product/service parent caller behavior through stubs, and approved numeric token/latency targets.
---
---

## T-396 — Legacy CRM_Final to Customer Context adapter contract (PASS_SCOPED_LEGACY_CUSTOMER_CONTEXT_ADAPTER_CONTRACT_SIMULATION; 2026-10-21)

- Harness: CRM — Legacy Customer Context Adapter Contract (Synthetic, No I/O), ID 5yJEHqrfwJHHlVwK; version 067ef00a-661b-460c-b85d-da006d056211.
- Pre/post LIVE_VERIFIED: active=false, activeVersionId=null, same version, 3 nodes (Manual Trigger + 2 Code), no external I/O nodes. Execution history contains only Execution 3021 for this run.
- Execution 3021, manual, success; started 2026-10-21T15:52:53.877Z, stopped 2026-10-21T15:52:59.439Z; last node Verify Legacy Adapter Assertions.
- Actual result: 15/15 cases PASS; 41/41 assertions PASS; zero failures. Missing business scope/history, recent-exchange window, preference provenance, legacy snapshots, ID separation and missing/null/empty/sentinel/zero/false semantics covered.
- Output: externalIO=false, liveStorageReads=false, liveStorageWrites=false, realDelivery=false.
- Evidence: backups/legacy_customer_context_adapter_t396_execution3021_2026-10-21.json; plan and actual result in phase-specification/20_T396_LEGACY_CUSTOMER_CONTEXT_ADAPTER_HARNESS.md.
- Scope limitation: synthetic adapter model only. It did not read Google Sheets, prove current tab existence, change bale_crm 2 or finalize physical schema. DATA-008 remains the gate for physical mapping.
---

## T-395 — Multi-business configuration and customer-state scoping (PASS_SCOPED_MULTI_BUSINESS_ROUTING_CONTRACT_SIMULATION; 2026-10-21)

- Harness: CRM — Multi-business Routing Contract Harness (Synthetic, No I/O), ID Mg3tTvUxhwo05eWQ; draft version 98d47ce3-c2a5-4ade-bdf2-61fcbfc6639c.
- Execution 3020; manual mode; status success; started 2026-10-21T14:55:10.480Z; stopped 2026-10-21T14:55:12.021Z. Last node: Verify Multi-business Routing Assertions.
- **Result: 10/10 cases PASS; 30/30 assertions PASS; zero failures.** Tested exact Business_ID selection independent of row order, missing/unknown/duplicate configs, composite Business_ID + User_ID state key, no cross-business fallback, duplicate state ambiguity, missing User_ID, whitespace trimming without case folding.
- Output confirmed externalIO=false, liveStorageReads=false, liveStorageWrites=false, realDelivery=false.
- Post-run LIVE_VERIFIED: harness remains inactive, activeVersionId=null, same version 98d47ce3-c2a5-4ade-bdf2-61fcbfc6639c, 3 nodes (Manual Trigger + 2 Code) and no external I/O node.
- Evidence: backups/multi_business_routing_t395_execution3020_2026-10-21.json and phase-specification/19_T395_MULTI_BUSINESS_STATE_ROUTING_HARNESS.md.
- Limitation: this is an in-memory contract simulation, not a fix or test of bale_crm 2; current hard-coded A001, unfiltered business profile loading and User_ID-only state lookup remain. DATA-008 tab inventory reconciliation remains open.
---

---

---

## T-394 — Product Indexer candidate acceptance (DEFERRED_NOT_STARTED; scope priority 2026-10-21)

- Deferred while Phase 1 response/persistence and multi-business behavior are advanced, consistent with the existing project priority to keep Product Indexer work separate.
- INDEX-001 remains HIGH/open; this is a deferral, not a fix. No candidate workflow has been created and no active or draft Product Indexer was changed.
- Candidate acceptance remains documented in phase-specification/17_INDEXER_FAIL_CLOSED_CANDIDATE_DESIGN.md. Do not call the active Indexer or Qdrant PUT.
---

## T-393 — Reproduce active Product Indexer loader behavior (PASS_SCOPED_ACTIVE_LOADER_BEHAVIOR_REPRODUCTION; 2026-10-20)

- Harness: CRM — Active Loader Behavior Reproduction (Synthetic, No I/O), ID zq98yBnqpyG2hLv1; version bf3a1cf7-6d92-4687-b42f-4634b465a858.
- Source under test: exact Default Data Loader1 code copied from active Product Indexer version 38f32a65-5c5e-456c-b565-893d197fc7e6 (7,537 characters). The active workflow was not invoked.
- Execution 3019, manual, success; started 2026-10-20T20:21:55.697Z; stopped 2026-10-20T20:21:55.917Z; last node Verify Active Loader Behavior.
- **Result: 4/4 cases PASS; 24/24 assertions PASS; zero failures.** Missing mode and mode=lookup both emitted operation=index payloads in memory. Explicit product search emitted operation=search/domain=product/collection=products; explicit service search emitted operation=search/domain=service/collection=services.
- Verified output: externalIO=false, realHTTP=false, qdrantWrites=false. Post-run LIVE_VERIFIED: harness remains active=false, activeVersionId=null, version bf3a1cf7-6d92-4687-b42f-4634b465a858, 4 nodes, no external I/O nodes.
- Evidence: backups/product_indexer_loader_t393_execution3019_2026-10-20.json and phase-specification/16_T393_ACTIVE_LOADER_BEHAVIOR_REPRODUCTION.md.
- Interpretation: the suspected fail-open behavior was reproduced from a copy of the active Code node source, but no HTTP/Qdrant route was executed. INDEX-001 remains HIGH/open. Do not invoke active Product Indexer endpoints or alter its active/draft version under this test.
---

## T-392 — Proposed Product Indexer fail-closed guard contract (PASS_SCOPED_SYNTHETIC_FAIL_CLOSED_GUARD_CONTRACT; 2026-10-20)

- Harness: CRM — Indexer Mode Guard Contract (Synthetic, No I/O), ID M8YKSt2ULoJvviq6; draft version d6d9c900-760a-4127-8e51-54ac67208017.
- Execution 3018, mode=manual, status=success; started 2026-10-20T20:17:10.464Z, stopped 2026-10-20T20:17:11.258Z; last node Verify Fail-Closed Contract.
- **Result: 14/14 cases PASS; 51/51 assertions PASS; 0 failures.** Cases include valid product/service search; missing/unsupported/wrong modes; index mode on search endpoints; empty query; service-domain mismatch; client collection override; missing index mode; unapproved index source; approved-source in-memory candidate schema; and unknown endpoint.
- Verified output: externalIO=false, realHTTP=false, qdrantWrites=false. Post-run LIVE_VERIFIED: still active=false, activeVersionId=null, version d6d9c900-760a-4127-8e51-54ac67208017, 3 nodes / 2 connection sources, no external I/O nodes.
- Evidence: backups/product_indexer_mode_guard_t392_execution3018_2026-10-20.json and phase-specification/15_T392_INDEXER_MODE_GUARD_HARNESS.md.
- Scope limitation: this is a proposed in-memory guard contract, not an execution or fix of active Product Indexer HWl3w4iMas70Owsq. INDEX-001 remains HIGH/open until an authorized, isolated candidate is separately built and tested. Do not call live Product Indexer webhooks, mode=index routes, or HTTP Qdrant1 PUT.
---

## T-391 — Synthetic persistence contract matrix (PASS_SCOPED_IN_MEMORY_CONTRACT_SIMULATION; 2026-10-20)

- Workflow: CRM — Persistence Contract Harness (Synthetic, No I/O), ID 1Qlh7sSD3eaBrbNv; draft version 2d0911d6-dd94-48ca-9f48-ed702d41c9b7. Post-test LIVE_VERIFIED: active=false, activeVersionId=null, 3 nodes (Manual Trigger + 2 Code), 2 connection sources; no external I/O/sender node.
- Execution 3017 (manual test mode), event_time started 2026-10-20T20:04:09.917Z and stopped 2026-10-20T20:04:11.972Z. Status success; last node Verify Contract Assertions.
- Result: **12/12 cases PASS; 48/48 assertions PASS; 0 failures**. All case-level details are captured in backups/crm_persistence_contract_harness_t391_execution3017_2026-10-20.json.
- Covered: confirmed delivery + summary rollover; duplicate idempotency; same text/different inbound IDs; explicit preference provenance; inference not overriding explicit preference; explicit preference supersession with retained old provenance; failed delivery; unknown delivery/reconciliation/no blind resend; confirmed delivery + persistence-only retry; two-business isolation; missing/null/empty/unknown/zero/false distinctions; pending response without delivery acknowledgement.
- Scope limitation: this is a pure in-memory synthetic contract simulation. It does not prove Google Sheets persistence, main workflow integration, real connector acknowledgement, or live delivery. No main workflow, Phase 2/4 or Product Indexer was run; no Google Sheets/DataTable/CRM/Qdrant I/O or real message occurred.
- Evidence classification: EXECUTION_VERIFIED for this synthetic harness output; LIVE_VERIFIED for post-run workflow metadata. T-391 should not be counted as a pass of DATA-004 end-to-end.
---
---

## T-390 — recent reference stability, 5 vs 10 (PASS_SCOPED_RECENT_WINDOW_VALUE_WITH_SAFE_CLARIFICATION; 2026-10-20)

- Inactive synthetic workflow `MKfXWXvbp8WydcLL`, final accepted Execution 3016. Evidence: `backups/bale_crm_2_t390_recent_reference_stability_5v10_2026-10-20.json`.
- Current prompt projection (last two turns only) asked for clarification because the alternative service was no longer visible.
- With the five-exchange window, where T002 explicitly mentions both `معاینه فنی` and `کارشناسی رنگ`, actual Groq resolved «اون یکی» to `کارشناسی رنگ` and cited T002.
- When the comparison was outside the five-exchange window, actual Groq asked for clarification. When the older comparison was included in the ten-exchange case (T001–T006), the model still asked for clarification after six intervening exchanges. This is safe behavior; 10 turns is not a guarantee of reference recovery.
- Decision: **retain the recent window**, distinct from durable customer memory and rolling conversation summary. Baseline is 5 completed customer/assistant exchanges; use 10 only as an evaluated alternative and ask clarification when uncertain.
- Usage for the four resolver calls: 603 / 894 / 640 / 869 actual tokens per call. No parent, sender, external business I/O or writes ran. Main workflow remains inactive/unpublished.

---

## T-389 — actual LLM context window probe (PARTIAL_DESIGN_FINDING; 2026-10-20)

- Isolated workflow `vzcLr8GaMShgjSdU`, inactive/unpublished, 4 nodes / 3 connection sources. Model: Groq `openai/gpt-oss-120b`. Test data were synthetic only. Evidence: `backups/bale_crm_2_t389_actual_llm_context_window_probe_2026-10-20.json`.
- Fresh-summary 5-turn positive control: 1,161 prompt tokens / 743 completion tokens, valid JSON; the analyst surfaced the current decision between Castrol 10W40 and Total 10W40.
- Stale-summary current prompt, configured 5 and 10: 975 prompt tokens in both; neither output surfaced both options because the current role prompt sends only the latest two turns.
- Candidate full window, stale summary: 5 turns used 1,083 prompt tokens; 10 turns used 1,262 (+179). The analyst still omitted both product names from its top-five relevant facts in the 10-turn candidate, even though T005 was in that prompt.
- Conclusion: keep 5 as baseline only with reliable rolling "Conversation_Summary" and "Current_State". No evidence that increasing max_turns alone fixes stale context; next test summary rollover/update after successful delivery and a stale-summary negative control. Do not add a third summary field yet.
- Execution 3011 was rate-limited on the fifth subcall; it was completed separately in 3012. Execution 3010 hit the 512 completion-token cap and is excluded from quality grading. Main workflow, callers, senders and data-write paths were not executed.

---

## T-388 — customer context window 5 vs 10 (PASS_SCOPED_CONTEXT_SHAPE_AND_PROJECTION; 2026-10-20)

- Inactive no-I/O harness `CAfDOOECfyg9IkTc`; executions 3008 and 3009 passed the structural/projection assertions using the exact current main `Build Customer Context` code.
- The 5-turn window retains T007–T011; the 10-turn window retains T002–T011. Current T012 remains separate. Full context JSON grows 3,353→4,168 characters (+815); do not describe this as a token count.
- Current prompt limits then reduce the Planner Agent to 3 recent turns, Customer State & Style Analyst to 2, and CRM Question Prioritizer to 3. Therefore 5/10 have identical effective recent-turn projections under current prompts.
- A current `Conversation_Summary` that names both options keeps them available with either window. When both the summary and `Current_State` are stale, both current projections lose one option even under the 10-turn builder. A candidate simulation forwarding the full configured window recovers T005 only in the 10-turn case.
- This does **not** pass end-to-end answer quality or token measurement: the Groq answer-agent credential is pending; no model call ran. C3/D3 remain open. Full evidence: `backups/bale_crm_2_t388_customer_context_window_5v10_2026-10-20.json`.
- Main `bale_crm 2` version `c1c3005f-04cf-4aa6-9300-ceb612318b74` remains inactive/unpublished. No main/caller/sender, external HTTP, data write, or Product Indexer execution occurred.

---

## Design artifact — two-layer customer memory and safe caller isolation (2026-10-19; fixture only)

- Project-owner memory model: durable `Memory_Summary`; rolling current-thread `Conversation_Summary`; short `Recent_Turns` window (5 prior completed turns baseline, compare 10); current inbound message always separate. Summaries/state are committed only after successful delivery acknowledgement in future implementation.
- Synthetic data/docs: `CUSTOMER_CONTEXT_TEST_FIXTURES.md`; `fixtures/customer_context_two_layer_testdata_2026-10-19.json`. Workbook produced in the current chat contains 3 synthetic customer states, 17 conversation turns, 5/10-turn snapshots, field mapping and 20 planned customer-context/token cases. It is a design fixture, not evidence of passing tests.
- Recent-turn implementation detail: `Build Customer Context` falls back to 20 turns if `Recent_Turns.max_turns` is absent; Planner Agent projects 3 turns and Customer State & Style Analyst 2. Test explicit 5/10-turn configurations; current projections are not end-to-end proof.
- Schema gap from read-only workflow inspection: `Load Customer State` uses `returnFirstMatch=true`; `Build Customer Context` expects nested JSON fields while the first proposed schema is mainly flat and mixes per-turn columns with profile fields. Add an explicit mapper and separate one-row-per-customer state from the per-turn log before implementation.
- Caller status after owner verification: the owner tested `Call 'Product Lookup'` and `Call 'Product Lookup'1`; both work, including after re-entering identical code. The serialized `=ID` observation is not a proven defect; no further edit is advised absent a reproducible failure. R-276 is PARTIAL because safe Execute Workflow output mocking is unavailable and the child lookups use HTTP POST gateways. Use no-I/O stub children in a separate test-parent copy.
- Roadmap baseline is now 46 planning slots: A5/B10/C12/D8/E5/F6. R-276 PARTIAL; R-278 BLOCKED. No new n8n execution or main workflow modification occurred in this checkpoint.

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

## T-330 — PASS, read-only Product Indexer active/draft reconciliation (2026-10-16)

- Active `38f32a65-5c5e-456c-b565-893d197fc7e6` has 13 nodes; draft `409272f2-39c5-4dca-a3a8-154cd040533f` has 15. No mutation or execution occurred.
- Draft differences include a 9,998-char generalized Loader vs 7,537-char active Loader; distinct HTTP Qdrant1 PUT/upsert URL/body; Webhook `responseData` settings; two draft-only request validators and changed routing; three cosmetic node positions.
- Decision: current draft remains unpublished and unchanged. Building a safe active-based candidate would exceed the narrow current scope and alter additional code/connections; active Persian/Arabic-Indic ID filter gap remains open.
- Evidence: `backups/product_indexer_active_draft_reconciliation_audit_t330_2026-10-16.json`.
- Full exact-restoration snapshot of both live versions: `backups/product_indexer_active_draft_full_snapshot_2026-10-16.json` (active 13 nodes + draft 15 nodes, including definitions, connections and node groups). The snapshot itself was read-back verified; it records that no n8n change or execution occurred.

## Response Guard verification bundle — T-321–T-329

- T-321 / Execution 2675 PASS: canonical service_duration unresolved and review_required.
- T-323 / Execution 2678 PASS: pinned complementary Availability-missing regression.
- T-324 / Execution 2679 PASS: canonical unresolved idempotence.
- T-325 / Execution 2680 PASS: missing Duration does not downgrade Availability-only requests.
- T-326 / Execution 2681 PASS: provider-backed complementary regression.
- T-327 / Execution 2682 PARTIAL FAIL: found covered/unresolved ledger conflict.
- T-328 / Execution 2683 PASS: tested covered_requests cleanup with pinned actual Writer output.
- T-329 / Execution 2684 PASS: provider-backed final Guard confirms one canonical service_duration, covered ledger excludes it, partial/review_required.
- T-322 / Execution 2676 initially failed before Guard because of Groq DNS; later complementary coverage passed on T-326/Execution 2681.
- Evidence files: `backups/answer_system_t321_guard_canonicalization_execution2675_2026-10-16.json`, `backups/answer_system_t323_pinned_complementary_guard_execution2678_2026-10-16.json`, `backups/answer_system_t324_canonical_duration_idempotence_execution2679_2026-10-16.json`, `backups/answer_system_t325_unrequested_duration_negative_control_execution2680_2026-10-16.json`, `backups/answer_system_t326_provider_regression_execution2681_2026-10-16.json`, `backups/answer_system_t327_provider_duration_missing_execution2682_2026-10-16.json`, `backups/answer_system_t328_covered_duration_cleanup_execution2683_2026-10-16.json`, `backups/answer_system_t329_final_guard_provider_e2e_execution2684_2026-10-16.json`.

**Safety boundary:** main `bale_crm 2` remains inactive/unpublished; Product Indexer active version untouched; current Product Indexer draft not published; no main workflow run, caller, sender or business-data write. R-276 remains PARTIAL and R-278 BLOCKED.


## Groq capacity admission candidate v1.2 (2026-11-03)

- Large-state synthetic Groq execution 3882 exposes exact usage: **2,248 prompt / 780 completion / 3,028 total**; cached-token detail not available. Preflight estimate 1,810 undercounted prompt by 438.
- No-I/O harness bYak3Vn29dUg1oUA, candidate v1.2 / execution **3884: 74/74 cases, 177/177 assertions PASS_CANDIDATE**.
- Added rolling 60s organization TPM reservation policy: 6K target under observed 8K limit, 1.25 input-estimate safety factor, max completion reservation, concurrent in-flight accounting, queued decision, actual provider usage reconciliation and fail-closed behavior when usage is missing.
- This is a deterministic helper, not yet a shared/atomic live limiter. Do not treat it as production capacity enforcement. Main workflow remains inactive.


## Groq admission candidate v1.3 — reservation lifecycle (2026-11-03)

- Candidate v1.3 / execution **3886 PASS_CANDIDATE: 76/76 cases / 181 assertions**.
- In-flight reservations remain counted until provider usage reconciliation; after 120 seconds unresolved reservations become stale and block further admissions. Only completed usage events are pruned by rolling 60-second window.
- Execution 3885 was a fixture threshold failure; corrected fixture, no policy regression.
- In-memory helper only; persistent/atomic multi-worker coordination is not yet implemented.


## T-462 source configuration audit note

Main Load Customer State is Google Sheets v4.7, filters by User_ID using the incoming item, and has returnFirstMatch=true. This is configuration-only evidence; no row data was read and duplicate-header return semantics remain unverified.


## T-463 source evidence note

Gemini local-workspace scan found no CSV files and only two local Phase4 data-contract XLSX drafts. This is not evidence that CUS-R451 is absent from the live Google Sheet because the script did not query Sheets. CUS-R451 is only a synthetic candidate fixture ID; next source proof must use actual common test User_IDs from direct read-only tab reads.



## T-464–T-477 roadmap record

Created TASK_ROADMAP_RESPONSE_CAPACITY_FINALIZATION.md. On 2026-11-05 n8n access was restored. Full inspection of all 105 workflow definitions found 41 Groq model nodes in 11 workflows and 14 distinct credential IDs. Of 28 stored Groq credentials, 14 are not attached to any model node in the 105 definitions (grok n2–n14 plus filter builder). Main `bale_crm 2` contains 15 Groq model nodes using 13 credential IDs and remains inactive. Active `aliagha` contains three Groq model nodes using the same `Groq account` credential used by two main nodes. Active Product Indexer has no Groq model node. No production workflow was modified; the isolated TEMP smoke workflow was subsequently used for diagnostic executions and restored.



## T-464 — Live credential inventory and Groq access smoke tests (2026-11-05)

- n8n inventory: 105 workflows visible; 39 accessible credentials, including 28 Groq credentials. Main `bale_crm 2` has 15 Groq model nodes across 13 distinct credential IDs. First-pass inspection of 22 relevant workflows found 35 Groq model nodes in ten workflows and 14 distinct credential IDs. Remaining workflows are not yet classified; no global idle-key count is claimed.
- TEMP test workflow: `lTrzpy8mTuNLvcxP`, inactive, 14 nodes. Minimal prompt: “Reply exactly OK and nothing else.” No Sheet, CRM, Qdrant, messaging, or sender path.
- Execution 4165 stopped at Customer State with HTTP 403. Execution 4166: all six dedicated response-role credentials returned the same 403. Execution 4167: six other credentials already used in the CRM workflow family also returned the same 403. **12 distinct Groq credential IDs tested; 12/12 returned HTTP 403** with “Access denied. Please check your network settings.” GPT-OSS-20B and GPT-OSS-120B were both tested.
- These are access failures before inference, not response-quality results and not 429 rate-limit tests. Cause remains unknown (shared network/egress path vs account/project access restrictions).
- TEMP workflow restored to version `2cb36cf3-5c3c-4de8-9b8e-9cd841a453a9`; read-back verified inactive, 14 nodes, original six role credentials and original 20B/120B models. Main remains version `65ad1952-07cc-4bc5-8c46-d093f8be3237`, 70 nodes, inactive. T-461 candidate remains `a058a1ce-b14f-4a5b-9ff7-5cfb0e813df9`, 15 nodes, inactive.
- Execution 4169 disabled all six LLM chain nodes and sent only an unauthenticated GET to `https://api.groq.com/openai/v1/models` from n8n. Result: HTTP 403, `server=cloudflare`, `cf-ray=a5598a889f5d6051-ARN`, body `Access denied. Please check your network settings.`. The endpoint was rejected before any API key could be involved.
- The temporary HTTP diagnostic node and disabled model nodes were removed/restored by restoring baseline version `2cb36cf3-5c3c-4de8-9b8e-9cd841a453a9`; final version `621c425d-4a92-46ae-a505-b1dd3ee73e88`, inactive, 14 nodes, original six credential/model branches, no HTTP node, no disabled chains.
- Current best-supported diagnosis: shared n8n outbound/Cloudflare access block. Compare the same no-auth URL from local network; if it returns 401 there but 403 from n8n, investigate egress IP/proxy/network allow-listing.


## T-464 — Full workflow-definition and credential mapping complete (2026-11-05)

- Completed 105/105 workflow detail reads, including all 83 workflow definitions beyond the first 22 key workflows. All detail reads returned workflow definitions successfully.
- Found 41 Groq model nodes across 11 workflows, using 14 distinct Groq credential IDs.
- 14 of 28 n8n Groq credentials are unassigned in the scanned workflow estate: grok n2–n14 plus filter builder.
- Main `bale_crm 2`: 15 Groq model nodes / 13 credential IDs. Active `aliagha`: 3 Groq model nodes on the `Groq account` credential. `TEMP T-086 Answer System Integration` (inactive) contains six Groq nodes on the six dedicated answer-role credentials. Active Product Indexer has no Groq model node.
- T-464 workflow-definition/model-node inventory: PARTIAL PASS. Account/organization metadata, exact per-account limits and cross-workflow execution overlap remain for T-465–T-467.


## T-465 — Groq credential smoke after user network correction (2026-11-05)

- Detailed outcome report: `GROQ_CREDENTIAL_SMOKE_TEST_2026-11-05.md`.
- Execution 4204: six dedicated response-role credentials tested independently; 6/6 returned HTTP 400 `organization_restricted`.
- Execution 4205: seven other distinct credentials attached to main-workflow model nodes tested; 7/7 returned exact `OK`.
- Execution 4206: 15 credentials not assigned to model nodes in `bale_crm 2` tested; `filter builder` returned `OK`; `grok n1`–`grok n14` returned HTTP 400 `organization_restricted`.
- Execution 4208: Customer State and Service Evidence repeated with exact GPT-OSS-120B model configured in main; 2/2 returned `organization_restricted`.
- Total inventory: **28 distinct credentials, 8 PASS, 20 organization_restricted**. The previous HTTP 403 network failure did not recur after the user corrected the network; requests returned provider-level results. This is a connectivity/credential-access smoke test, not a rate-limit, throughput or quality benchmark.
- TEMP smoke workflow restored to 14-node baseline, inactive, final version `ffa3d0b8-d6d5-4d4e-acbe-3a5ae93f70e2`. Main `bale_crm 2` remained unchanged/inactive. No real customer data or outbound messages.


## T-086 — Full six-agent answer-chain credential fallback (PASS; 2026-11-06)

- Candidate: `pQKaLWyvJKUYJ0QJ`, inactive, 23 nodes, version `5a6e0da8-588e-4ad5-a4a1-bc39c9312817`.
- Execution 4210 with the original dedicated role credentials stopped at Customer State with `organization_restricted`.
- Reassigned the six T-086 model nodes to six distinct credentials already returning OK in smoke checks. Execution **4211: success**, last node Response Guard; all six model subnodes and all six Agent nodes succeeded; Guard status=`passed`.
- Mapping: Customer State→Groq account; CRM Questions→task generator; Product Evidence→qrok product api; Service Evidence→qrok service api; Response Strategy→Groq CRM Dependency Check; Response Writer→Groq Resolution Agent.
- Mixed synthetic test correctly returned inventory 4 and 7 for the two requested products and service availability/30-minute duration for the selected service; it did not use the unrelated 7-minute distractor.
- Provider usage: 7,859 prompt + 3,885 completion = 11,744 total tokens.
- This proves the six-role candidate can execute on the alternate credentials. It does not prove the actual main workflow has already been reassigned. Main `bale_crm 2` remains unchanged/inactive; attempted main credential reassignment was blocked before application.
- Main execution 4209 had empty Current_User_Message and only ran the first classifier; exclude it as a full-path test.
- No live business-system writes or outbound messages.



## T-478–T-499 — Conversation coordinator and scaling probes (2026-11-06)

- Architecture and shared-service/worker decision: `CONVERSATION_COORDINATOR_SCALING_DESIGN_2026-11-06.md`.
- Fixed, numbered test program with exact end at T-499: `CONVERSATION_COORDINATOR_TEST_PLAN_T478_T499_2026-11-06.md`.
- Execution 4252: a single manual parent execution called Product Lookup, Service Lookup and CRM Lookup. All three succeeded. Child timestamps prove the branches ran sequentially inside that parent (not parallel). Product result returned Castrol 5W40 and 10W40 for a 5W30 query; Service returned 5W30 service 2001; CRM returned 0 rows for the synthetic nonexistent ID. T-489 partial; T-492 fail.
- Executions 4258, 4264, 4270: three separate manual parent executions with distinct synthetic conversation IDs; all three succeeded with overlapping execution intervals:
  - 4258: 05:12:47.966Z–05:12:54.856Z
  - 4264: 05:12:53.739Z–05:13:00.192Z
  - 4270: 05:12:57.994Z–05:13:04.694Z
- Child execution IDs across the three parent runs: Product 4259/4265/4271, Service 4261/4267/4273, CRM 4263/4269/4275; all success. Product Indexer webhook executions 4260/4262/4266/4268/4272/4274 all success. Child execution timestamps overlap across different parents, proving shared read services accepted overlapping manual-run requests at this small scale.
- T-488 partial pass only. These were manual executions, not production webhook/trigger executions; actual n8n runtime/hosting plan, production concurrency and queue/worker topology remain unknown until T-478.
- T-490 partial: Sheets CRM read returned expected zero rows for synthetic ID; no quota load test or Business_Config_Master cache test.
- T-491 open: Qdrant concurrent write ordering and multi-business tenant isolation not verified. Current Product Indexer lacks Business_ID in payload/search filters and uses raw Product_ID/Service_ID point IDs.
- T-492 fail: 5W30 search returned records 5W40 and 10W40, so exact spec matching/relevance must be fixed before scale acceptance.
- T-493 partial: 15 model nodes use eight tested credential IDs; no dynamic account scheduler. T-494 instrumentation open.
- Status rollup: T-478 BLOCKED/UNKNOWN; T-479 PASS for design only; T-480–T-487 OPEN; T-488 PARTIAL; T-489 PARTIAL; T-490 PARTIAL; T-491 OPEN; T-492 FAIL; T-493 PARTIAL; T-494–T-499 OPEN.
- The final test endpoint is **T-499**. No main activation, no message send, no Sheets/CRM/Qdrant write, and no Phase 2 work occurred in these probes.
- Temp manual read harness: `OusnOnsv7jSUN4Oq`, 7 nodes, inactive. Retain until its evidence is indexed and cleanup is explicitly approved.



## T-488/T-489/T-490 — repeated shared-lookup overlap probe (2026-11-06)

- Detailed report: `CONVERSATION_CONCURRENCY_PROBE_2026-11-06.md`.
- 4276/4281/4287: three overlapping manual parent runs. Product 3/3 and Service 3/3 succeeded; CRM 1/3 succeeded and two CRM reads failed with a DNS resolution error. CRM child calls overlapped.
- 4294: sequential control succeeded; CRM read 3.376s.
- 4300/4305: two overlapping manual parent runs both succeeded; CRM reads overlapped and completed in ~10.1s and ~17.7s; Product/Service succeeded with variable latency.
- Status: T-488 PARTIAL PASS (manual cross-execution overlap, production trigger untested); T-489 PARTIAL PASS (shared services reusable, branches inside a parent are sequential); T-490 PARTIAL/INVESTIGATE (CRM DNS errors and high latency; no 429/503 seen); T-492 FAIL (5W30 spec mismatch persists).



## T-478 — Docker hosting confirmed; host runtime details pending (2026-11-06)

- Owner confirmed self-hosted n8n on Docker.
- T-478 status: PARTIAL. Hosting classification is known; Compose/Run layout, image/version, database type, Redis, execution mode, worker count/concurrency, production concurrency cap, binary storage, CPU/RAM and DB connection pool remain unverified.
- Target after inspection, if compatible: one main + Redis + PostgreSQL + initially one worker, same n8n version and encryption key.
- n8n's Queue Mode is separate from the app-level conversation inbox/idempotency/lease.
- Required next evidence: sanitized Compose/Run definition and Docker service list with all credential values, passwords, tokens and encryption-key values redacted.



## Conversation Coordinator / Scaling follow-up — 2026-11-06

- T-478 PARTIAL: user confirms Docker self-hosted n8n; Compose, exact n8n version, DB engine, Redis, worker count/concurrency, binary mode and host resources remain unverified.
- T-479 PARTIAL (design contract): separate tenant, conversation and customer keys. conversation_key = Business_ID + Channel + Provider_Conversation_ID (fallback to canonical customer ID only when provider lacks conversation ID); message idempotency key = Business_ID + Channel + Provider_Message_ID; monotonic received sequence assigned atomically.
- T-480 OPEN: durable inbox not implemented.
- T-481 OPEN: PostgreSQL atomic per-conversation lease/fencing not implemented.
- T-482 OPEN: debounce/batch boundary not implemented; quiet window/max wait must be determined in test.
- T-483 OPEN: four-message burst has not yet been tested through a durable coordinator.
- T-484 OPEN: provider webhook duplicate/idempotency test awaits inbox.
- T-485 OPEN: late arrival during model processing awaits coordinator and batch watermark.
- T-486 OPEN: crash/timeout/recovery test awaits durable lease.
- T-487 OPEN: competing worker/lease test awaits atomic fencing.
- T-488 PARTIAL PASS: new manual harness run set 4349/4353/4360 had three genuinely overlapping executions, all successful. Five submissions 4367/4373/4378/4384/4390 also succeeded, but their timestamps showed a maximum overlap of two. Production-trigger concurrency remains untested.
- T-489 PARTIAL PASS: shared Product/Service/CRM lookup child paths succeeded in the latest eight harness executions. One execution still runs Product → Service → CRM sequentially under executionOrder=v1; no same-run parallel fan-out.
- T-490 PARTIAL: latest eight CRM reads succeeded with 4.27–11.394s latency, but earlier burst had DNS errors; no 429 was observed. Root cause and p95/p99 remain unknown.
- T-491 FAIL for multi-business shared-data isolation: source code inspection found raw Product_ID/Service_ID Qdrant point IDs, missing Business_ID in payload/search filters, and CRM Google Sheets filter only by User_ID. Shared multi-tenant collections/sheets are not safe until fixed or tenant data is physically separated.
- T-492 FAIL: new exact 5W30 / Peugeot 206 test repeated the wrong 5W40 and 10W40 candidates in 8/8 executions. Never describe them as exact 5W30 matches.
- T-493 PARTIAL: main has 15 GPT-OSS-120B nodes using eight credential IDs; six-role candidate previously passed 4211, but per-role telemetry and dynamic routing are absent.
- T-494 OPEN: token/latency instrumentation not implemented.
- T-495 OPEN: bounded retries/backpressure/partial-failure regression not complete.
- T-496 OPEN: worker pool vs fixed-credential workflow-copy comparison not complete. Default design is shared workers; copies are not the default scaling strategy.
- T-497 OPEN: production-trigger load ramp 1/2/5/10/25/50 not run.
- T-498 OPEN: 30/60-minute soak, restart and lease recovery not run.
- T-499 OPEN: final Phase 1 regression/release gate. Main remains inactive until explicit approval.

Evidence refs:
- Concurrency report: CONVERSATION_CONCURRENCY_PROBE_2026-11-06.md (executions 4349, 4353, 4360, 4367, 4373, 4378, 4384, 4390).
- Design decision v1.0: CONVERSATION_COORDINATOR_SCALING_DESIGN_2026-11-06.md.
- Test finish line remains T-499; no new test numbers added.


## Conversation coordinator contract simulation — 2026-11-06

- T-479: PASS_CONTRACT_SIMULATION — 11/11 assertions for identity, idempotency, tenant/channel key separation, provider order key, and duplicate receipt. PostgreSQL and live provider adapter gates remain open.
- T-482: PASS_CONTRACT_SIMULATION / OPEN_IMPLEMENTATION — candidate quiet window 1.5s, max wait 4s; final parameters require real provider timing tests.
- T-483: PASS_CONTRACT_SIMULATION / OPEN_LIVE_ADAPTER — four-message burst groups into one immutable ordered batch when it falls within the debounce window; a message after batch freeze moves to the next batch.
- Simulation cases also cover one lease per conversation, independent conversation parallelism, fencing against stale workers and unique response-intent per batch.
- Important distinction: this is deterministic logic simulation only; it does not prove PostgreSQL transaction behavior, n8n Production-trigger concurrency, the channel adapter's sequence semantics or Docker capacity.

Runtime decision refinement:
- Regular Docker mode is acceptable for the initial coordinator if measured production concurrency meets target and a deliberate production concurrency cap is configured.
- Queue Mode + Redis + persistent DB + workers is the horizontal scale-out path, not a mandatory prerequisite.
- Durable inbox/lease database is required in either mode. T-480/T-481 remain OPEN.


## PostgreSQL contract and implementation readiness — 2026-11-06

- T-478: PARTIAL/BLOCKED — Docker confirmed; Compose, n8n version, DB engine/version, Redis, binary mode and host resources missing. Active inbound provider workflow/payload inspection timed out through MCP.
- T-479: PARTIAL — generic identity/idempotency/order contract and 11/11 deterministic simulation passed; Bale adapter field mapping not verified.
- T-480: SPEC_READY / OPEN_IMPLEMENTATION — durable PostgreSQL Inbox contract documented in CONVERSATION_COORDINATOR_POSTGRES_CONTRACT_V1_2026-11-06.md; no DB objects created.
- T-481: SPEC_READY / OPEN_IMPLEMENTATION — atomic lease/fencing transaction contract documented; no DB objects created or concurrent SQL test executed.
- T-482/T-483: contract simulation PASS; live channel debounce tests open.
- No Docker, n8n, Google Sheets, CRM or Qdrant changes were performed.

## PostgreSQL atomicity acceptance checklist
1. Two concurrent identical provider events -> one inbox event.
2. Two different provider events in the same conversation -> unique strictly increasing sequence.
3. Two dispatchers -> at most one active lease per conversation.
4. Distinct conversations -> independently claimable.
5. Reclaimed lease -> generation increments and stale worker completion rejected.
6. Repeated completion -> unique(batch_id) prevents duplicate response result.
7. Crash after batch freeze -> same batch/watermark can be reclaimed.
8. Event after watermark -> pending for next batch only.


## Worker crash/reclaim contract simulation — 2026-11-06

- T-486: PASS_CONTRACT_SIMULATION 6/6, OPEN_RUNTIME.
- Expired lease recovery retained the same frozen batch ID and watermark, incremented the fencing generation, rejected the stale worker, produced one response result, rejected duplicate completion, and left post-watermark events for a new batch.
- In-memory deterministic test only; PostgreSQL atomicity and real n8n/Docker restart remain untested.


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



## Groq credential inventory snapshot — 2026-11-06

- Read-only inventory shows 28 accessible `groqApi` credentials: eight distinct credential labels are referenced by the 15 current main model nodes, six newer role-specific credentials exist in the separate smoke harness, and 14 numbered labels `grok n1`–`grok n14` are not referenced by the current main graph.
- Credential presence is not health verification. Only the first dedicated smoke branch (`Customer State`, GPT-OSS-20B) ran in execution 4399 and returned 403 / network-settings denial; the other five dedicated branches and all 14 numbered keys remain UNTESTED in this probe sequence.
- Main's 15 model nodes remain GPT-OSS-120B. Do not rotate/replace or allocate numbered keys until real per-key inference, rate/latency and role-compatibility checks pass.
- Inventory detail: `GROQ_CREDENTIAL_POOL_INVENTORY_2026-11-06.md`.



## Retest after Google Sheets reconnect — 2026-11-06 (executions 4402–4404)

### Execution 4402 — dedicated Groq smoke retest
- Manual run of `TEMP - Groq Credential Smoke Test (inactive)`.
- First branch: credential label `Customer State`, model `openai/gpt-oss-20b`.
- Still failed: HTTP 403 / `Forbidden - perhaps check your credentials?`; description: `Access denied. Please check your network settings.`
- Model node time: 4.999s; chain node time: 5.653s.
- The harness is fail-fast; CRM Questions, Product Evidence, Service Evidence, Response Strategy and Response Writer branches did not run. They remain untested in this run.

### Execution 4403 — synthetic caller; Execution 4404 — actual main workflow
- Manual-only synthetic caller 4403 invoked inactive `bale_crm 2` as integrated child 4404.
- `Load Customer State`: SUCCESS, 3.919s. This confirms the previously expired/invalid `Google Sheets account` OAuth access was restored for the `Customer_State` read.
- `Load Business Profile`: SUCCESS, 3.198s. The `Business_Config_Master` read also succeeded.
- Main path then reached `Groq Chat Model`, credential label `Groq account`, model `openai/gpt-oss-120b`.
- Groq Model node returned two failed attempts: 0.746s and 6.095s. Both returned HTTP 403 / `Forbidden - perhaps check your credentials?`, description `Access denied. Please check your network settings.`
- `Request Validator` failed after 12.261s with the same Forbidden/network-settings error. Main execution 4404 and synthetic caller 4403 ended in error.
- The run did not progress to the rest of response agents or the Product/Service/CRM retrieval branches.

### Interpretation
- Google Sheets reconnect is VERIFIED WORKING for both `Customer_State` and `Business_Config_Master` in execution 4404.
- Groq access remains failing. The same 403/network-settings response occurred on two different credential records: the dedicated `Customer State` GPT-OSS-20B credential in 4402 and main `Groq account` GPT-OSS-120B credential in 4404. This strengthens the egress/network-path hypothesis, but does not prove VPN is the sole cause; credential-specific revocation/authorization remains a secondary possibility.
- Do not mark all Groq keys failed: the five other dedicated smoke branches and fourteen numbered keys were not executed.
- Do not rotate credentials or edit main routing yet. First change VPN/network route and retest one known failing credential; if the 403 persists on a different route, then inspect credential authorization/key status.
- Main `bale_crm 2` remains inactive/unpublished, 70 nodes; no workflow configuration, message send, Sheets/CRM write or Qdrant upsert occurred.
- Test finish line remains T-499; these are recorded executions, not new test numbers.



## VPN reroute recovery, Groq role verification and full-path synthetic run — 2026-11-07

### Execution 4407 — dedicated Customer State key
- Manual run of `TEMP - Groq Credential Smoke Test (inactive)`.
- Dedicated credential label `Customer State`, model `openai/gpt-oss-20b`.
- Network-style 403 changed to a different response: `Bad request - please check your parameters`; provider description: `Organization has been restricted. Please reach out to support if you believe this was in error.`
- This establishes that this specific separate credential/org is restricted according to the provider response. It is not the `Groq account` credential used for the main Customer State role.
- Harness stops after the first failed branch, so its other five dedicated credentials remain UNTESTED.

### Execution 4409 — actual main workflow with child workflows inactive
- Synthetic caller 4408 invoked main child execution 4409.
- Customer_State and Business_Config_Master reads succeeded.
- Main model credentials returned successful GPT-OSS-120B inference for:
  - `Groq account` (validator and planner model nodes);
  - `task generator`;
  - `Groq CRM Dependency Check`;
  - `qrok product api`.
- Execution then stopped at `Call 'Product Lookup'` because the Product Lookup subworkflow was inactive and n8n returned `Workflow is not active and cannot be executed.`
- This was a subworkflow lifecycle problem, not a Groq failure.

### Execution 4410 — complete six-role answer-core check
- Manual run of inactive `TEMP T-086 Answer System Integration (synthetic)`.
- Entire isolated answer core completed successfully: 21/21 nodes passed, including six GPT-OSS-120B role nodes, Strategy, Writer and Response Guard.
- The six actual main credential labels used in the candidate were:
  - Customer State → `Groq account`;
  - CRM Questions → `task generator`;
  - Product Evidence → `qrok product api`;
  - Service Evidence → `qrok service api`;
  - Response Strategy → `Groq CRM Dependency Check`;
  - Response Writer → `Groq Resolution Agent`.
- This is the strongest current Groq role verification and supersedes the implication that Groq as a whole was still unavailable. The separate dedicated `Customer State` credential (execution 4407) is restricted, but it is not required by the current main model map.

### Execution 4412 — complete actual main workflow with synthetic input
- Manual-only caller execution 4411 invoked the actual inactive main workflow as integrated child 4412.
- For this test only, three read-only child workflows were temporarily published so Execute Workflow nodes could call them:
  - Product Lookup (`Sos2bwKzNFh1Bnoq`);
  - Service Lookup (`gONgzHHGqdCHDDge`);
  - CRM Lookup (`gYngKOS3UiiGj9l2`).
- All three publish calls succeeded. After execution 4412 reported `success`, unpublish calls for all three workflows also returned `success`.
- A final read-back of active flags was attempted but MCP again returned `UNAVAILABLE`; the unpublish tool calls succeeded, but final active-state read-back remains pending. Main was never published or activated.
- Main path read Customer_State successfully (3.921s) and Business_Config_Master successfully (3.211s in this run's preceding comparison; exact 4412 node detail was not fully retrievable because the execution response was truncated, but the completed workflow result confirms both profile/context construction paths reached the answer stage).
- Product lookup returned four source records: exact 5W30 products 1001 and 1006, plus 5W40 and 10W40 distractors 1005 and 1004. Product Evidence included 1001/1006 only, but flagged incomplete coverage (2/4 included) and conflicting price/inventory values.
- Service lookup returned Service_ID 2001 (5W30, 30 minutes, available) and 2002 (10W40). Service Evidence selected the matching 5W30 record for the answer.
- Synthetic CRM history returned no record for the artificial User_ID; the Response Strategy correctly left recent_purchase unresolved.
- Response Writer created a partial answer (not a false complete answer); Response Guard passed with checks for nonempty answer, configured price currency, retrieval status and evidence IDs.
- The full main synthetic execution completed with status `success`. No real message send or Sheets/CRM write or Qdrant upsert occurred.

### Gate updates
- T-493: PASS for the six actual main role credentials in the isolated answer core (21/21); main live path also confirmed multiple main GPT-OSS-120B calls. The separate dedicated `Customer State` credential is restricted and should not be used as a substitute for main `Groq account`.
- T-490: Sheets connectivity/auth recovery confirmed; two key profile reads succeed, though latency can vary materially (3.2–3.9s in prior full-path test, 17.8s/8.8s in run 4406). Continue latency/quota telemetry later.
- T-492: still FAIL at retrieval precision. The search returns 5W40/10W40 distractors for exact 5W30; answer-stage filtering suppresses them, but retrieval must be fixed before acceptance.
- T-478/T-479: provider-specific live Bale CRM inbound gateway remains undiscovered; no active Production caller for `bale_crm 2` was found.
- Main `bale_crm 2` remains inactive/unpublished, 70 nodes, version `1d12204a-7cb0-4a86-8ef3-930f0eda24bc`.
- MCP final child-active-state read-back was unavailable after the successful unpublish calls; verify it at the next connector recovery before any further full-path test.
- Test end remains T-499. No new test number added.



---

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



## T-492 direct search-path root-cause proof — 2026-11-07

Detailed report: `T492_PRODUCT_SERVICE_SPEC_FILTER_ROOT_CAUSE_2026-11-07.md`.

- Execution 4412 main Query Builder output omitted strict specification filters in both domains:
  - Product: query text contains 5W30, filters only category + car.
  - Service: query text contains 5W30, filters category + car + related_product; no specification.
- Execution 4418 direct read-only Product Indexer Service Search with `filters.specification=5W30` PASS: Default Data Loader produced exact `metadata.Specification=5W30` Qdrant match; only Service_ID 2001 was returned, and 10W40 Service_ID 2002 was excluded.
- Execution 4419 direct read-only Product Search with `filters.specification=5W30` FAIL: Product Data Loader silently discarded the specification filter, emitted only Car+Category to Qdrant, and returned 1006 (5W30), 1001 (5W30), 1005 (5W40), and 1004 (10W40). Parser returned all four without post-filtering.
- Root cause confirmed:
  - Service backend already supports specification; query builder fails to send it.
  - Product backend lacks a structured product Specification field/filter in both ingestion metadata and search path; query builder also omits it.
- Candidate fix direction only (not deployed): deterministic exact-attribute extraction; require Service filters.specification; add configurable canonical exact-attribute metadata for Product (source field or controlled extraction from Name/Description); enforce Qdrant exact match + deterministic post-filter; reindex affected product points; retain semantic behavior for requests without strict specification.
- No workflow configuration, sheet, Qdrant point or customer data was changed. T-492 remains FAIL pending candidate implementation/regression. No new test number added.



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

