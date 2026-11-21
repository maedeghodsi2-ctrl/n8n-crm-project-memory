## Session continuation — Phase 1 source authorization + M005/M006 architecture consistency review (2026-11-11)

### Work completed

- Read the canonical Phase 1 checkpoint/design files and performed a cross-document consistency review of Source Sync, Business Source Binding, Source Snapshot, Catalog Search, M005 retention, M006 Bale polling, token proxy and runtime integration.
- Live n8n state from the immediately preceding continuation remains the verified baseline: main `bale_crm 2` is inactive/unpublished with immediate unauthenticated webhook, no PostgreSQL node and direct sender secret in the URL; Product Indexer remains active, with its three Webhook triggers unauthenticated and its tenant filter/payload gap still open. No live workflow was edited or executed in this continuation.
- Closed the Source Snapshot authorization gap: `crm_source_scheduler` can enqueue jobs only for enabled/verified source bindings; `crm_source_reader` is a NOLOGIN group with dedicated LOGIN roles mapped one-to-one to worker IDs in `crm_control.source_reader_workers`; claim/resolver derive and recheck worker identity from `session_user`. Worker input is only `sync_job_id + worker_id + lease_generation`; DB derives Business_ID/domain/binding/locators from the claimed `source_sync_jobs` row. One job is one binding, so no internal multi-binding loop is needed. Worker ID cannot be selected/impersonated through workflow JSON. Source Sync Controller → Worker must be internal Execute Workflow with exact caller policy verified (`workflowsFromAList` preferred; same-owner only for an explicitly approved single-owner pilot; no `any`/Webhook/MCP fallback). Customer `crm_runtime` remains a separate privilege boundary.
- Updated the Source Sync Job/Resolver contract, Source Snapshot workflow design, Business Source Binding design, M005 retention matrix, runtime architecture reconciliation, Spec 119 addendum, live checkpoint, CURRENT_STATE, NEXT_ACTION, TEST_INDEX and SESSION_COORDINATION.
- Fixed the M006 poll API table: duplicate `resolve_provider_poll_failure` entries were consolidated to one exact migrator-only contract. It resolves one exact failure, leaves `safe_ack_update_id` unchanged and clears the offset-level review hold only after all failures at that offset are resolved; numeric skips still require the combined M003+M006 gap transaction.
- Recorded a dependency-safe migration recommendation: M005 retention first → M006 poll acknowledgement → later source registry/source-sync ledger. This remains an unapproved recommendation. M005 record-class keys are logical policy identifiers, not foreign keys to future tables. M005 now lists 20 record classes, including `source_sync_job`; all duration/clock/disposition/legal-hold decisions remain owner-controlled.
- Removed obsolete Business_ID-based source resolver wording from current NEXT_ACTION history where it could mislead a future session.

### Validation and non-actions

- Targeted GitHub read-back confirms no current design uses the obsolete `resolve_business_source_binding` signature as the first snapshot contract.
- M005 decision matrix still has exactly 20 record-class rows. Spec 119 remains frozen at 45 scenarios: 32 PASS_CANDIDATE / 11 BLOCKED / 2 NOT RUN. No test IDs/statuses changed; T-500 remains frozen.
- No n8n workflow/node/credential change, no workflow execution, no activation/publication, no PostgreSQL DDL/role/table/function/row, no Docker change, no Google Sheets/Apps Script read/write, no Qdrant mutation, and no Bale API call or real message occurred.

### Next action

The final static consistency/read-back of source roles, migration dependencies, poller API, one-job/one-binding Source Snapshot topology and internal Execute Workflow caller boundary is complete. Next work is limited to owner gates: source ownership model + A001 workbook/tab/service principal; M005 policy values and M005/M006 order; approved disposable PostgreSQL 17 rehearsal target and least-privilege scheduler/reader/runtime roles; verified Bale account/baseline and managed-secret boundary; F01/F03 acceptance re-scope. Do not repeat the architecture audit, create workflow shells or apply migrations until approval.
 
---

## Session continuation — multi-channel direction and first Bale POC plan (2026-11-08)

- Owner decision: use the legacy Bale bot/account as the first test target; longer-term channels may include Telegram, SMS and Instagram.
- Defined channel-neutral architecture: separate provider ingress and sender adapters around one CRM/customer-state/answer/Guard core. All channels normalize to `crm-ingress/1.0`, preserving Business_ID (server-resolved), Channel, Channel_Account_ID, provider update/message IDs, Conversation_ID, Platform_User_ID, event time, message type, attachments, idempotency key and trusted payload hash.
- Defined customer identity scope `Business_ID + Channel + Channel_Account_ID + Platform_User_ID → Customer_ID`; cross-channel linking only through verified/approved identity linking, never username or bare ID matching.
- Defined one shared outbound command and separate provider acceptance/delivery/read lifecycle. Inbox idempotency and customer-state version commit remain in PostgreSQL; channel-specific payload handling does not leak into answer agents.
- First Bale POC is staged and inactive: rotate/regenerate the token currently hard-coded in old `bale_crm` before reuse; inspect one redacted real provider update; preserve update/message/chat/sender IDs; map Business_ID by trusted account config; then prove normalization/replay against approved isolated target. Old graph is not reactivated or copied as-is.
- Telegram is a natural second adapter after Bale; official Bot API documents `getUpdates` and webhook as mutually exclusive modes. SMS provider selection is deferred. Instagram messaging is feasible but requires an Instagram Professional Business/Creator account, Meta app, messaging permission/token and the applicable app/test/review path; DM initiation and group support have provider constraints.
- Architecture document created: `PHASE1_MULTI_CHANNEL_INGRESS_ARCHITECTURE_2026-11-08.md`.
- Updated `CURRENT_STATE.md`, `NEXT_ACTION.md`, and `SESSION_COORDINATION.md`. No n8n workflow, credential, Docker service, database schema/row, Sheet, Qdrant point or provider bot was changed or called. Main `bale_crm 2` and old `bale_crm` remain inactive/unchanged.

### Next action
Prepare a separate inactive Bale adapter only after the bot token is rotated and secure storage method is selected. First target is a single known test chat and one redacted update; do not enable production polling/webhook or send to real customers. Then add Telegram, SMS and Instagram adapters one at a time against the same canonical envelope.

---

## Session continuation — legacy Bale CRM workflow forensic read-only review (2026-11-08)

- Owner correctly noted that the old `bale_crm` workflow may contain legacy ingress details. Inspected the saved workflow `AmF6qbmcUcx46BqE` read-only; it is inactive/unpublished, 4 nodes, version `c9525f67-1a07-4c0e-9a7a-ab700a7c1aea`. Its only saved version is dated 2026-06-01; execution search returned zero records.
- Polling branch is `HTTP Request` GET Bale `getUpdates` → `Edit Fields` → Google Sheets append to `Bale_CRM_Test/Sheet1`. Field mapping: `result[0].message.chat.id` → `User_ID`; `result[0].message.text` → `User_Message`; `result[0].message.from.username` → `User_Profile`.
- A separate POST Webhook with path `bale-crm` and no authentication exists but has no outgoing connection. It is not the source of the polling branch and is not connected to `bale_crm 2`.
- Old flow contains no provider update/message ID, bot/channel-account ID, conversation ID, tenant ID or canonical Customer_ID mapping. Its HTTP URL contains a literal bot token; exact value intentionally omitted from reports. Do not reuse/reactivate old flow as-is; rotate token before any reuse.
- This is historical schema evidence only. No active/verified ingress is established. New main remains inactive, 70 nodes, unchanged; active `aliagha` remains an image-processing workflow, not a CRM caller. The only direct new-main caller found is inactive synthetic fixture.
- No workflow was executed or changed, no credential changed, no SQL DDL/data writes, Sheets/Qdrant write or provider message occurred.
- Updated `PHASE1_LIVE_INGRESS_DISCOVERY_AUDIT_2026-11-08.md`, `CURRENT_STATE.md`, `NEXT_ACTION.md`, `TEST_INDEX.md`, and `SESSION_COORDINATION.md` with this legacy finding.

### Next owner decision
Confirm whether the old Bale bot/account is still the intended CRM account and provide one redacted actual update payload (or approve an authoritative provider payload schema). Then construct a separate inactive ingress candidate that preserves provider event identity, account identity and conversation identity and resolves Business_ID/Customer_ID from trusted server-side mapping. Do not reconnect or change the old or new main workflows.

---

## Session continuation — PostgreSQL credential verification and live CRM ingress discovery (2026-11-08)

- Re-read canonical Phase 1 checkpoint and finite register. Owner's volume decision remains: keep Docker named volume `automation_project_crm_postgres_data`; do not relocate to `D:\\database`.
- Independently verified n8n credential inventory: `CRM PostgreSQL - Local`, type `postgres`, credential ID `38xkogcNOEmMgzxQ`. Read back isolated inactive workflow `CRM PostgreSQL Credential Smoke Test` (`aZzUXoe9lBZk77sQ`), execution 4664 SUCCESS: SELECT returned database `crm_state`, user `crm_app`, PostgreSQL 17.11. Execution 4665 SUCCESS: `max_connections=100`, `shared_buffers=128MB`, database size ~7.5 MB, and bootstrap privileges `rolsuper=true`, `rolcreatedb=true`, `rolcreaterole=true`.
- No additional DB test was run. This confirms connection only, not application DDL, transactions or row-lock/idempotency semantics. `crm_app` is a bootstrap/superuser role and must not be attached to normal customer workflow nodes.
- Read-only instance inventory returned 175 workflows, exactly two active: `aliagha` and `Product Indexer`. `aliagha` has three Bale webhook nodes and image-processing/send-photo branches but no Execute Workflow reference to `bale_crm 2`; Product Indexer webhook paths are for ingestion/product/service search and also do not reference the CRM main.
- Main `bale_crm 2` remains inactive/unpublished, 70 nodes, version `1d12204a-7cb0-4a86-8ef3-930f0eda24bc`. Its only trigger is a passthrough Execute Workflow Trigger. `Identify Business` hardcodes `A001`; `Load Customer State` filters by `User_ID` with first-match behavior. The only direct caller found is inactive synthetic manual fixture `lCfTwAxzAyiEV6eX`; it is not a live ingress.
- Finding: no active, verified Bale-to-CRM ingress/caller or trusted `Business_ID + Channel + Channel_Account_ID + Platform_User_ID → Customer_ID` map is established. Do not infer or bind identity based on `aliagha`, bare chat/user ID, or the synthetic caller.
- No n8n workflow/credential changed, no database object/row created, no Sheets/Qdrant write, no live message/send, no test IDs added. Phase 1 register remains 45 scenarios / 33 PASS_CANDIDATE / 9 BLOCKED / 3 NOT RUN.
- Added `PHASE1_LIVE_INGRESS_DISCOVERY_AUDIT_2026-11-08.md`; refreshed `NEXT_ACTION.md`, `TEST_INDEX.md`, `SESSION_COORDINATION.md`, and removed the stale "no PostgreSQL credential" statement from Spec 119.

### Next action
Owner must identify the actual Bale CRM ingress or authorize a separate inactive ingress candidate based on a redacted provider update payload/approved schema. Then resolve the duplicate-column/consent and canonical event contracts before DDL and least-privilege runtime access. Do not run D01/D06/D07 or G01–G03 until their prerequisites and synthetic write approval are satisfied.

---

## Session continuation — PostgreSQL runtime provisioned and Phase 1 persistence boundaries aligned (2026-11-08)

- Owner confirmed **do not relocate** PostgreSQL to `D:\\database`; keep the Docker named volume `automation_project_crm_postgres_data` in place.
- User-run Compose update added PostgreSQL 17 service/container `crm-postgres`, image `postgres:17-alpine`, observed server version **17.11**, database `crm_state`, bootstrap role `crm_app`, internal port 5432 (not published), shared network `automation_project_local_automation_net`; health check is healthy. n8n and Qdrant existing volumes were not moved or deleted.
- n8n credential `CRM PostgreSQL - Local`, ID `38xkogcNOEmMgzxQ`, was listed and bound to a new isolated, inactive/unpublished two-node read-only test workflow `aZzUXoe9lBZk77sQ` in the personal project. Execution **4664 SUCCESS** returned database `crm_state`, user `crm_app`, PostgreSQL `17.11`; execution **4665 SUCCESS** read `max_connections=100`, `shared_buffers=128MB`, database size ~7.5 MB, and `rolsuper=true`, `rolcreatedb=true`, `rolcreaterole=true` for `crm_app`.
- Privilege finding: `crm_app` is the bootstrap/superuser role from Compose `POSTGRES_USER`; use only for isolated local bootstrap/diagnostics. A separate least-privilege runtime role and n8n credential are required before any normal customer workflow use. Password value was not copied into GitHub or workflow code.
- No application schema/tables/functions/rows were created; no transactional D01/D06/D07 or synthetic persistence G01–G03 tests were run. These connection checks do not alter the frozen test register: **45 total / 33 PASS_CANDIDATE / 9 BLOCKED / 3 NOT RUN**.
- Read-only main graph inspection: `bale_crm 2` remains version `1d12204a-7cb0-4a86-8ef3-930f0eda24bc`, 70 nodes, inactive/unpublished. Its trigger is passthrough; `Identify Business` hardcodes `A001`; `Load Customer State` reads by first-match `User_ID`. Active workflow `aliagha` contains Bale Webhook nodes but no Execute Workflow edge to `bale_crm 2`; its relation to the CRM is not established. Neither workflow was executed or modified.
- Added `PHASE1_POSTGRES_DOCKER_RUNTIME_CONNECTION_2026-11-08.md` and `PHASE1_POSTGRES_PERSISTENCE_BOUNDARY_ALIGNMENT_2026-11-08.md`. Updated the PostgreSQL coordinator contract, Spec 118/119, CURRENT_STATE, NEXT_ACTION, TEST_INDEX and SESSION_COORDINATION.
- Key architecture distinction: conversation coordinator `row_version` / `lease_generation` are not customer CRM `State_Version`. Phase 1 needs a distinct canonical customer-state projection plus event/delta journal and one atomic version-checked commit/replay contract. No DDL until trusted identity, duplicate-column/consent semantics and event append contract are approved.
- Main `bale_crm 2` remains unchanged, inactive/unpublished; no live send/receive, operational Sheets/CRM/Qdrant writes, or real customer data processing.

### Next bounded action
Identify the actual Bale ingress/caller and exact trusted provider fields needed to bind `Business_ID + Channel + Channel_Account_ID + Platform_User_ID → Customer_ID`. Then resolve the nine duplicate columns, BD/BE consent meanings and canonical event append shape; only then freeze DDL, create least-privilege DB access, and run the already-registered transactional cases after isolated synthetic-write approval. Do not add test IDs or repeat green candidates.

---

## Session continuation — Phase 1 finite test closure and D04 payload idempotency (2026-11-08)

- Owner instruction: Phase 1 only; do not work on Phase 2 or Phase 4. Response Builder T-500 remains frozen.
- Created the finite closure register `phase-specification/119_PHASE1_FINITE_TEST_CLOSURE_REGISTER_2026-11-08.md`: exactly 45 scenarios across suites A–G, with pass/fail/blocked/not-run definitions, prerequisites, execution order and no-infinite-test policy.
- Current closure snapshot: **33 PASS_CANDIDATE, 9 BLOCKED, 3 NOT RUN**. The 33 candidate results are frozen; do not rerun unless a declared dependency changes.
- Persian integration execution 4600 ended ERROR on a Groq connection error at P09. P01–P08 already had complete success in 4595. Execution 4605 completed P01–P10 10/10 on the earlier helper; after correcting node-parameter replacement, 4614 reconfirmed P09/P10 2/2 on the corrected helper. Full fixture builder restored.
- Deterministic harness was extended for registered D04: trusted provider SHA-256 payload fingerprint; same key/same payload returns duplicate_noop; same key/different payload or changed trusted identity becomes review_required, keeps original event and State_Version unchanged and writes one deduplicated conflict diagnostic. Execution 4645: **83/83 cases, 211/211 assertions PASS_CANDIDATE**.
- Persian integration helper prefix rebased to the new deterministic helper and verified byte-for-byte through the helper boundary; current version `d554908f-a1a5-4eec-ac06-2075b8f77365`.
- Reused T-427 execution 3446 for C03 (10/10, 31/31; synthetic read/map/shape, not Sheet read/write). Reused T-411 local identity contract evidence (21/21, 42/42; synthetic only).
- Static safety read-back: main `bale_crm 2` unchanged at version `1d12204a-7cb0-4a86-8ef3-930f0eda24bc`, 70 nodes, inactive/unpublished. Deterministic harness version `108bb9f3-57ee-41e7-82b7-982072cd0fac` inactive/unpublished; Persian integration inactive/unpublished; neither includes a Sheets/HTTP/sender node. No real send/receive, operational Sheet/CRM/Qdrant write, or main-workflow mutation.
- Remaining dependencies: trusted Business_ID/Customer_ID/Channel_Account mapping source; duplicate-column precedence plus BD/BE consent semantics; canonical event store (CRM_Final is a legacy mixed event/snapshot); transaction-capable application store/credential (no ready Postgres/MySQL credential visible); narrow post-Guard integration; explicit approval for isolated synthetic persistence write/rollback.
- Next action: do not add or rerun tests. Wait only for one named dependency to become available, then run only dependent registered IDs. Full details are in Spec 119; NEXT_ACTION and TEST_INDEX were synchronized.

---

## Session continuation — T-450/T-451 reconciliation (2026-11-03)

- Read GitHub current-state/next-action/test-index/architecture notes and n8n live main. Main `bale_crm 2` ID `5JoiNHqrA5YFLnYS`, version `65ad1952-07cc-4bc5-8c46-d093f8be3237`, 70 nodes, inactive/unpublished, triggerCount 0. No main execution, edit, activation or publication.
- Reconciled stale GitHub checkpoint with existing T-450 candidates. `ImMRf68cKAZj5ovb`: final 5 cases/61 assertions PASS_CANDIDATE (4012 final long-message case 16/16; 4013 unauthorized fallback 12/12; earlier 4010/4011 failures retained). `Vy7PZTxoWXGk7xaX`: final 7 cases/26 assertions PASS_CANDIDATE (4035-4043 final per-case IDs 4035,4036,4037,4039,4041,4042,4043; initial failures 4038/4040 retained). Both inactive synthetic no-I/O candidates; complementary paths, not a single integrated production flow.
- T-451: `gV02mimtEzcuZQiV` canonical adapter 5 cases/31 assertions PASS_CANDIDATE (3990-3994; 3988 initial recognition failure excluded); `grZVbshtRVbwmz89` Strategy/Writer 3 cases/16 assertions PASS_CANDIDATE (4051,4053,4054; 4049/4050/4052 initial fails retained). Important gap: role-projection and strict join K07 fixtures still used `total_count`; canonical `purchase_count`/`service_count` has not been verified through Strategy/Writer. Older mapping gate `3FhbmXGciGYApg9T` latest verifier 3983 FAIL 11/13.
- File audit: Library contains synthetic `CRM_Customer_Context_Test_Fixture.xlsx` and pasted audit text `Pasted text(3).txt`, but not the original Nov 2 raw CSV bytes. The synthetic fixture supports nested `purchase_count`/`service_count` and says flattened columns require nesting. The pasted audit code outputs zero inbound IDs within Recent_Turns and no exact matches against items[1:6], contradicting its prose statement that fixed slots fully match. Treat the prose and commented physical column labels (Contact_Preference/Opt_Out/Memory_Version) as unverified.
- Next gate is raw ordered header/value validation, duplicate-column analysis and correct Recent_Turns/provider-acceptance mapping, then a joined canonical count-key → Strategy/Writer synthetic test. No Google Sheets writes or main workflow changes.

---
## Continuation session — T-495 through T-500 finite closure review (2026-11-02)

- n8n access recovered; main and candidate read-back passed.
- T-495 completed seven fixed regression cases with **119/119** (3747, 3758, 3761, 3762, 3772, 3774, 3775). These are regression reruns and do not change the accepted baseline of 44 groups / 542 assertions through T-494.
- T-496 integrated only Build Answer Context, Build Response Planning Context and Build Response Writer Context into main. T-497 proved only these three nodes changed; node count 70, all graph connections/names and remaining nodes unchanged.
- T-498 mirror matrix passed **187/187 across ten unique scenarios**: 3781 T-488 (20/20); 3782 T-486 D6 (21/21); 3783 T-487 Planning domain gate (16/16); 3784 T-493 greeting/open complaint (24/24); 3785 mixed Product/Service/history (21/21); 3787 partial Service (18/18); 3789 retrieval error vs no-match (17/17); 3791 unselected comparison negative (18/18); 3793 approved CRM ask-now (16/16); 3795 unapproved deferred question (16/16). Duplicate confirmations 3786, 3794, 3796, 3798, 3799 and 3801 are not double-counted.
- Final T-500 check Execution **3801**, 21/21, and T-497 static read-back passed for the narrow integrated D6 Context slice. Main remains inactive/unpublished, 70 nodes, version **089514b7-43e2-47aa-b733-9556ce3d9303**; candidate remains inactive/unpublished, 10 nodes, version **9b631af4-df2c-41da-9648-2d4b8bcac4b2**.
- Main/candidate Context nodes match exactly; telemetry convergence uses an iterative fixed-point loop. Main Guard (91,638 chars) lacks four T-493/T-495 protections present in candidate Guard (103,600 chars) and has no outgoing edge. T-496 excluded Guard/routing changes; full Response Builder closure therefore remains blocked and no release approval exists.
- Excluded diagnostics: 3779 (earlier telemetry mismatch before convergence code), 3800 (stale T-494 verifier against a different fixture). Both excluded; they do not affect PASS totals.
- Independent live gates D1/D2/D3–D5/D7/D8 and F6/R-276 remain partial; R-278 blocked; booking/action unauthorized. No main execution, live provider, external I/O, sender, CRM write or activation/publication. No Phase 2 or extraction/persistence work.
- Snapshots: T-495 pass/final clean candidate; T-496 main pre/post integration; T-498 final clean candidate and T-498 pre-cleanup/debug backups.

---

## Continuation session — T-495 pre-integration regression progress (2026-11-02)
---

## Continuation session — T-494 mixed Product + Service + purchase-history integration PASS (2026-11-02)

- Accepted T-494 Execution **3746**, **39/39 PASS**; accepted suite now **44 groups / 542 assertions PASS_SCOPED**. Execution 3745 (37/39) is excluded diagnostic run.
- Fixture: required Product PRD-T494-CURRENT-001 and Service SRV-T494-OILCHANGE-001; Customer_State purchase-history PUR-T494-HIST-001; unrequested CRM distractor CRM-DIST-T494-001.
- Two real bugs found/fixed: Planning Context omitted `customer.context.purchase_history`; Writer Context also omitted it. Both now project purchase_history and service_history under customer.context without mixing them into Product/Service source_data.
- Adversarial Writer mixed Service/CRM/history IDs into Product evidence and Product ID into Service evidence. Final Guard removed all cross-domain IDs and retained only same-row Product and Service evidence with exact fields.
- Output: current Product price 320,000 Toman, stock 6; Service available, duration 35 minutes; previous 10W40 purchase date 2026-08-17 remained a historical record only. Answer/Planning/Writer sizes 6,703 / 9,820 / 9,721 chars, exact telemetry. Final state partial/review_required because cross-domain evidence was actively attempted and suppressed.
- Cleanup candidate version **0fac2736-3e2c-4a93-8d15-4aed202e81ef**, inactive/unpublished, 10 nodes; Fixture/Mock/Strategy/Writer restored exactly from T-492 clean snapshot; T-494 verifier and Planning/Writer history pass-through retained. T-493 Guard and Writer greeting/complaint safeguards retained. Main bale_crm 2 **324105a6-55fb-40f4-a1ae-913474dedbbb**, inactive/unpublished, 70 nodes, unchanged; no main execution or external I/O.
- Backups: `backups/bale_crm_2_t494_pre_mixed_domain_history_regression_2026-11-02.json`; `backups/bale_crm_2_t494_failed_3745_pre_history_projection_fix_2026-11-02.json`; `backups/bale_crm_2_t494_pass_3746_pre_cleanup_2026-11-02.json`; `backups/bale_crm_2_t494_final_clean_candidate_2026-11-02.json`.
- Next: T-495 full pre-integration deterministic regression bundle.

---

## Continuation session — n8n MCP tool-name recovery and T-493 PASS (2026-11-02)

- Resolved the apparent execution-tool outage: current registered n8n MCP operations are `get_workflow_execution`, `search_workflow_executions`, and `prepare_workflow_pin_data`. Previous attempts called stale aliases `get_execution`, `search_executions`, and `prepare_test_pin_data`, yielding misleading `Tool not found` errors. Correct current names now return execution history, node outputs and pin schemas. Workflow reads had already been working.
- Verified n8n app-specific ChatGPT permission was already **Allow all actions**; user's existing n8n API Key was already set to Full Access, Instance-level MCP enabled, and app connection refreshed. No permission, API key, project role, workflow or MCP server configuration changes were needed to resolve the issue.
- T-493 final accepted Execution **3741**, **24/24 PASS**; accepted suite **43 groups / 503 assertions**. Initial 3738 (15/22) and 3740 (23/24) are excluded.
- Real defect: Writer Context forced sales_intensity=none for open complaints but accepted redundant CRM ask_now on greeting-only; Guard did not remove unsupported complaint progress/ETA or upsell. Fixed greeting-only detection using projected message plus empty requested_domains because Planning Context does not carry internal request.reason. Guard now canonicalizes greeting-only output, strips unauthorized status/offer/question and removes false coverage/evidence/CRM resolutions.
- Final reply: «سلام، در خدمتم.»; final Guard sales_intensity=none; complaint_suppression_applied=true; answer_status=casual; clarification_required=false; guard review_required because adversarial content was suppressed.
- Candidate cleanup verified at **fadfb1f8-838c-4a75-bc93-0a05c1df173f**, inactive/unpublished, 10 nodes; clean fixture/mocks/strategy/writer match T-492 baseline; T-493 verifier and safety fixes retained. Main `bale_crm 2` unchanged at **324105a6-55fb-40f4-a1ae-913474dedbbb**, inactive/unpublished, 70 nodes; no main execution, live provider, sender, external I/O or publication.
- Backups: `backups/bale_crm_2_t493_pre_open_complaint_regression_2026-11-02.json`; `backups/bale_crm_2_t493_failed_3738_pre_guard_fix_2026-11-02.json`; `backups/bale_crm_2_t493_failed_3740_pre_writer_context_trigger_fix_2026-11-02.json`; `backups/bale_crm_2_t493_pass_3741_pre_cleanup_2026-11-02.json`; `backups/bale_crm_2_t493_final_clean_candidate_2026-11-02.json`.
- Next: T-494 mixed Product + Service + purchase-history integration regression.

---

## Continuation session — T-492 approved vs unapproved clarification gating PASS_SCOPED (2026-11-01)

- T-492 accepted two candidate-only synthetic cases, total **29/29 assertions**.
- Case A Execution **3727**, **15/15 PASS**: CRM ask_now explicitly approved Product-selection question; deferred budget separate. Mock Writer leaked candidate prices/inventory and deferred question; Writer Context/Guard returned only exact approved clarification, no candidate prices/stock/evidence, clarification_required, product_selection unresolved.
- Case B Execution **3728**, **14/14 PASS**: CRM ask_now=null; budget remains deferred; Strategy/Writer tried to ask it. Writer Context did not authorize it; Guard removed budget question, kept clarification_required=false, did not add budget to unresolved, retained product_selection unresolved and returned partial/review_required with unapproved_question_removed.
- Candidate cleanup confirmed at version 49850f38-f363-4a46-a162-5aa36ab88ce1, inactive, 10 nodes. Fixture, Mock, Strategy and Writer restored exactly from clean T-492 snapshot; T-492 verifier retained. Main unchanged at 324105a6-55fb-40f4-a1ae-913474dedbbb, inactive, 70 nodes.
- Accepted suite: **42 groups / 479 assertions PASS_SCOPED**. Snapshot before test: backups/bale_crm_2_t492_pre_clarification_asknow_2026-11-01.json; cleaned candidate: backups/bale_crm_2_t492_final_clean_candidate_2026-11-01.json.
- Next: T-493 greeting and open-complaint safety regression. T-500 illustrative horizon only.

---

## Continuation session — T-491 unselected and uncited comparative evidence suppression PASS_SCOPED (2026-11-01)

- Candidate-only synthetic no-I/O. Accepted Execution **3726**, **16/16 PASS**. Execution 3725 (15/16) excluded: only assertion incorrectly expected the unselected distractor row not to remain in Answer Context.
- Fixture included a selected Product record with comparative_recommendation and an unselected D6-DISTRACTOR-1 with a misleading comparison field. After compaction, Answer retained 3/12 records, including both. Strategy selected only the selected Product.
- Writer cited Name for selected row and comparative_recommendation for the unselected row. Guard removed unselected evidence and the comparative claim because the selected-row comparison field was not cited; coverage was removed, quality_comparison became unresolved, harmless Product-name text and selected-row Name evidence remained; status partial/review_required and disclosure added.
- Answer/Planning/Writer sizes 15,635 / 8,888 / 7,948; exact telemetry, caps and source accounting passed. Cleanup restored Fixture/Mock/Strategy/Writer exactly to baseline; verifier T-491 retained.
- Candidate final version e7fc3d55-0a0b-4e8c-89ef-13b2c2a83fa8, inactive, 10 nodes; main 324105a6-55fb-40f4-a1ae-913474dedbbb unchanged/inactive, 70 nodes.
- Accepted suite **41 groups / 450 assertions PASS_SCOPED**. Backup: backups/bale_crm_2_t491_pass_3726_pre_cleanup_2026-11-01.json. Next T-492.

---

## Continuation session — T-490 positive Guard control after safe compaction PASS_SCOPED (2026-11-01)

- Current accepted suite advances to **40 groups / 434 assertions PASS_SCOPED**.
- Candidate pre-run snapshot: backups/bale_crm_2_t490_pre_execution_candidate_2026-11-01.json. Execution 3719: 16/17; excluded because only failure over-prescribed compaction in Writer Context despite sufficient room. Replaced with correct no-unnecessary-compaction assertion.
- Final Execution **3720**, **17/17 PASS**. Answer 15,135 chars / 8 omissions; Planning 8,755 / 5 omissions; Writer 8,338 / 0 omissions and compacted=false; exact telemetry matched actual serialized JSON sizes.
- Product source ledger complete 1/1/0; exact selected ID, comparative_recommendation and provenance survived all contexts. Strategy/Writer kept comparison complete/covered. Guard retained evidence, returned complete/passed, no unresolved or diagnostics.
- Cleanup restored Fixture, Mock Structured Agent Analyses, Strategy and Writer Agent exactly from clean T-486 baseline. Candidate final version c11f0cbd-2f37-4f3e-9f51-7b5bb1e33060, inactive, 10 nodes; T-490 verifier retained; T-488 Writer Context/Guard fixes and exact-size telemetry retained. Main unchanged, inactive, 70 nodes.
- Pre-cleanup backup: backups/bale_crm_2_t490_pass_3720_pre_cleanup_2026-11-01.json.
- Next T-491 comparative-claim negative control after compaction. T-500 illustrative horizon only.

---

## Continuation session — T-489 Guard partial required retrieval PASS_SCOPED (2026-11-01)

- Candidate-only synthetic run. T-489 Execution **3711**, **17/17 PASS**.
- Fixture Product was required/complete 1/1/0; Service required/partial 1/0/1 with zero retained rows. The mocked Writer deliberately overstated Service availability and marked it covered. Guard removed the service availability sentence, retained Product comparison/evidence, reconciled covered_requests to Product only, preserved Service availability as unresolved, returned partial/review_required and disclosed incomplete Service retrieval. No booking question was reintroduced.
- Execution 3710 (16/17) excluded: one test_only fixture marker assertion failed; added marker and reran. All behavioral checks had passed in 3710; only corrected final run 3711 is counted.
- Cleanup candidate version 1dffdc13-ccd3-41f4-90ba-57cd1f98ee4a, inactive, 10 nodes; temporary fixture/mocks/Strategy/Writer Agent restored to clean T-488 baseline. T-489 verifier and T-488 Writer Context/Guard fixes retained. Main unchanged, inactive, 70 nodes.
- Accepted suite **39 groups / 417 assertions PASS_SCOPED**. Backup: backups/bale_crm_2_t489_pass_3711_pre_cleanup_2026-11-01.json. Next T-490 Guard positive control after safe compaction.

---

## Continuation session — T-488 Writer Context + final Guard approval gate PASS_SCOPED (2026-11-01)

- T-488 initial Execution **3707** exposed a TDZ in Build Response Writer Context: sourceRowsFor referenced sourceData before initialization. Moved sourceData declaration above dependent helpers.
- Execution **3708** showed Writer Context suppressing booking ask_now correctly, but Guard re-read raw Planning crm_questions.ask_now and reintroduced the date/time question. It was not accepted despite the initial verifier 19/19.
- Fixed Guard to read Build Response Writer Context.crm_question_decision.ask_now only, and added a 20th verifier assertion preventing question resurrection.
- Final Execution **3709**, **20/20 PASS**. Guard answer contains only supported Product comparison and truthful Service limitation; no booking question; status partial/review_required; unresolved Service availability retained; Product same-row field/provenance intact.
- Cleanup restored T-488 fixture, mocks, Strategy and Writer Agent to T-486 baseline; preserved Writer Context TDZ/source-retention fix, Guard writer-approved question gate and T-488 verifier. Candidate version e545a2d7-e58f-478e-80de-b1f35533c96f, inactive, 10 nodes. Main remains inactive/unchanged, 70 nodes.
- Accepted suite **38 groups / 400 assertions PASS_SCOPED**. Next T-489 Guard partial/degraded required retrieval. T-500 illustrative horizon only.

---

## Continuation session — T-486 and T-487 integrated context regressions PASS_SCOPED (2026-11-01)

- T-486 accepted Execution **3695**, **21/21 PASS**. It preserved Product request/schema/global rules, exact source row + field provenance, customer facts/preferences, latest five paired turns (12/5/7), and Answer/Planning/Writer/Guard consistency. Sizes Answer/Planning/Writer 14,805 / 9,014 / 8,154. Candidate fixture and mocks restored after run.
- T-487 found and fixed a real Planning Context boundary gap: incoming product_evidence/service_evidence agent outputs were assigned by role without checking whether that domain was requested. Added a requested_domains gate before assigning product/service analyses.
- T-487 accepted Execution **3702**, **16/16 PASS**. Injected an unrequested Service row, CRM noise and malicious service_evidence mock while only Product was requested. Planning discarded the Service analysis; Strategy verified Product-only source data; Writer and Guard kept exact selected Product evidence. Product ledger 1/1/0. Sizes 15,135 / 8,755 / 8,124.
- Excluded T-487 attempts: 3699 patch TDZ ReferenceError; 3700 fixture retained 12 Product rows while test expected 1/1/0; 3701 two verifier expectations were wrong. Only 3702 is accepted.
- Final cleanup candidate **39bbf138-3a5a-4073-9388-7bebbca4c3e7**, inactive, 10 nodes; fixture/mock/Strategy/Writer restored to clean T-486 harness, Planning gate + T-487 verifier retained. Main stays 324105a6-55fb-40f4-a1ae-913474dedbbb, inactive, 70 nodes, untouched.
- Accepted suite now **37 groups / 380 assertions PASS_SCOPED**. Next T-488 Writer Context integrated regression.
- Backups include T-486 baseline/pass and T-487 pre-test, failed-attempt and accepted pre-cleanup snapshots.

---

## Continuation session — T-485 final size accounting after omission diagnostics PASS_SCOPED (2026-11-01)

- Candidate-only synthetic no-I/O run. Accepted Execution **3690**, **27/27 PASS**.
- Replaced fixed reserve-only thresholds with dynamic full-report size preflight across Answer, Planning and Writer. It constructs the fully normalized diagnostic ledger and exact unit totals before testing optional-branch/record removal; final serialized_chars is independently checked against JSON.stringify(output).length.
- Execution 3688 excluded: expanded report overhead exceeded static reserve and correctly failed closed at Answer. Execution 3689 excluded because the synthetic trigger marker did not propagate into Planning/Writer. Corrected fixture token to be part of request.message, then all three stages received stress pressure.
- Accepted outputs: Answer 11,053/17,000 chars; Planning 10,469/12,000; Writer 10,485/12,000. Each final telemetry equaled actual serialized length. Diagnostics: Answer 31, Planning 17, Writer 17; all stages classified 12 text truncations (800 chars each), 12 metadata keys and optional branch removals, with distinct per-unit totals.
- Final candidate cleanup read-back **b198334b-a64e-438e-8f3c-bb651e747e31**, inactive/unpublished, 10 nodes. Clean T-474 fixture restored; T-485 pressure code removed; dynamic report preflight remains in all three stages. T-485 verifier retained.
- Main remains 324105a6-55fb-40f4-a1ae-913474dedbbb, inactive/unpublished, 70 nodes, Guard disconnected and unchanged.
- Accepted suite **35 groups / 343 assertions PASS_SCOPED**. Snapshot: backups/bale_crm_2_t485_pass_3690_pre_cleanup_2026-11-01.json. Next T-486 Answer Context integrated regression; T-500 is illustrative only.

---

## Continuation session — T-484 omission diagnostic integrity PASS_SCOPED (2026-11-01)

- Candidate-only synthetic run. Execution **3687**, **14/14 PASS**. Execution 3686 (13/14) excluded because test_only marker was overwritten by subsequent metadata fixture assignment; corrected order and rerun passed.
- Added explicit path/reason/count/count_unit to all omission diagnostics. Omission types distinguish keys, characters, array items, optional branches and records. omission_count now reports normalized unique diagnostic entries; omitted_by_unit reports separate totals; full diagnostic entries are returned without the old 24-entry slice.
- Fixed mirrored record double counting in Answer/Planning/Writer: trim mirrored paths first, then update domain ledger once from source totals and actual retained rows. Logical omitted_by_unit.records deduplicates the two mirror paths.
- T-484 mirror case: knowledge and source_data copies each 12→1, each path reports 11 rows removed, while logical omitted_by_unit.records is 11 (not 22); Knowledge/source_data/retrieval counts reconcile 12/1/11.
- Key caps, optional branch removals and no-false-diagnostic checks all passed. Exact output sizes Answer/Planning/Writer 9,435 / 7,660 / 7,660; telemetry exact.
- Cleanup final read-back candidate 2d0ef436-7f7b-484e-819c-1253a65860cf, inactive, 10 nodes, clean T-474 fixture restored, test-only mirror injection removed. Main remains 324105a6-55fb-40f4-a1ae-913474dedbbb, inactive, 70 nodes, untouched.
- Accepted suite **34 groups / 316 assertions PASS_SCOPED**. Backup paths: backups/bale_crm_2_t484_pre_omission_diagnostic_integrity_2026-11-01.json; backups/bale_crm_2_t484_pass_3687_pre_cleanup_2026-11-01.json. Next T-485.

---

## Continuation session — T-483 customer facts and recent-turn preservation PASS_SCOPED (2026-11-01)

- Candidate-only synthetic test, accepted Execution **3660**, **16/16 PASS**. Execution 3658 (13/16) and 3659 (15/16) excluded.
- Answer retained confirmed vehicle Peugeot 206, primary quality-comparison need and urban-driving usage pattern with source/certainty. Four explicit preferences survived: friendly tone, Shell, 5W30 and short/friendly responses; low-priority preference noise compacted.
- Twelve paired turns reduced to latest five T483-08…12 with source/included/omitted 12/5/7 and truncation flag. Older seven turns were absent.
- Planning and Writer carry the same structured customer facts/preferences/recent-turn context. Optional profile/metadata branches were dropped rather than displacing facts. Guard used the known vehicle and prior 5W30 conversation while preserving selected same-row Product comparison; Guard passed.
- Exact sizes: Answer 13,083; Planning 7,397; Writer 7,170. Exact serialized-size telemetry confirmed.
- Fixed optional branch order so profile deletion happens before lower-impact business metadata; the explicit profile omission diagnostic passed.
- Cleanup read-back candidate version 5a0d8d31-b6d5-4aed-a2c2-a3371139f1d1, inactive/unpublished, 10 nodes; clean T-474 fixture and original mocks restored; T483 verifier and context propagation retained. Main unchanged/inactive.
- Accepted suite now **33 groups / 302 assertions PASS_SCOPED**. Next T-484 omission-diagnostic integrity.

---

## Continuation session — T-482 global schema/rules preservation PASS_SCOPED (2026-11-01)

- Candidate-only synthetic run, Execution **3651**, **15/15 PASS**. Intermediate runs 3635/3637/3643/3645/3646 failed at protected hard budget, and 3647 was 13/15; all excluded.
- Preserved 23 Product fields in domain_catalog, data_dictionary and field_semantics, plus 16 global rules/schema versions through Answer, Planning and Writer. Unrequested Service/Workspace branches were excluded.
- Selected source row T482-SCHEMA-P1, source row PRD-482 retained; exact comparative_recommendation supported the final answer and Guard passed.
- Exact sizes: Answer 14,080, Planning 11,948, Writer 9,275; all serialized_chars fields exactly matched final JSON length.
- Fixed T-482 budget fixture/context: limit customer preferences to 4 highest-priority entries (explicit tone kept); replace duplicated Planning source_data full definition with canonical schema reference; keep field-level provenance in field_semantics while avoiding redundant copies in domain_catalog; shorten duplicated rule text but retain all 16 keys.
- Cleanup restored clean T-474 fixture and read back candidate version 7daf91ae-afe1-42d2-8074-f3d2894c14e6, inactive, 10 nodes; T-482 verifier remains. Main workflow unchanged and inactive.
- Accepted suite now **32 groups / 286 assertions PASS_SCOPED**. Next T-483 high-value customer facts and recent-turn window.

---

## Continuation session — T-481 retained evidence identity and provenance (PASS_SCOPED; 2026-11-01)

- Candidate execution **3634**, 16/16 PASS. Initial 3632, 14/16, excluded because it grouped selected and distractor IDs in one evidence object; the Guard intentionally rejects grouped multi-ID quality evidence. The corrected test emitted two separate evidence objects.
- 12 Product source rows compacted to 1 selected row. Selected ID T481-SELECTED-P1 and provenance (Bale_CRM_Test/product/PRD-081/comparative_recommendation, timestamp and nested Evidence_Provenance) survived Answer, Planning and Writer.
- Same-name distractor T481-DISTRACTOR-SAME-NAME had conflicting comparison. Guard retained selected ID/field, removed distractor ID with unselected_evidence_record_removed, kept selected claim and coverage, and avoided cross-row joins.
- Answer remained partial / review_required because 11 of 12 rows were omitted; selected-row evidence itself remained valid.
- Cleanup restored clean T-480 fixture/mocks; candidate final read-back 942c34b7-3a57-411e-9427-80e07adda666, inactive, 10 nodes. T-481 verifier retained; main untouched.
- Suite now **31 groups / 271 assertions PASS_SCOPED**. Next T-482 global schema/rules preservation.
- Backups: backups/bale_crm_2_t481_pre_provenance_identity_2026-11-01.json; backups/bale_crm_2_t481_separate_evidence_pre_rerun_2026-11-01.json; backups/bale_crm_2_t481_pass_3634_pre_cleanup_2026-11-01.json.

---

## Continuation session — T-480 retrieval error preserved under budget pressure (PASS_SCOPED; 2026-11-01)

- Candidate execution **3624**, 15/15 PASS. Synthetic Product required retrieval error QDRANT_TIMEOUT coexists with optional Service success.
- Found and fixed metadata projection defect in Answer/Planning: copied domain/search error_code, source/provider, retryable, attempts and detailed issue identity; Writer passes through retrieval and source_data.
- After 509 optional key/branch omissions, Product still error/has_failures with QDRANT_TIMEOUT, Qdrant source, retryable, attempts=2, zero results; optional Service remained successful with two records. Guard returned partial/review_required, required retrieval error, no no-match claim, no Product evidence.
- Cleanup restored clean fixture and four mock nodes. Candidate version 1f7e0a4a-1f6f-41f3-b17f-80bc0da15986, inactive, 10 nodes; T-480 verifier and Answer/Planning error-preservation mappings kept. Main unchanged.
- Accepted suite now **30 groups / 255 assertions PASS_SCOPED**. Next T-481 evidence identity/provenance survival.
- Backups: backups/bale_crm_2_t480_pre_retrieval_error_preservation_2026-11-01.json; backups/bale_crm_2_t480_pass_3624_pre_cleanup_2026-11-01.json.

---

## Continuation session — T-479 Guard suppresses omitted selected evidence (PASS_SCOPED; 2026-11-01)

- Candidate-only Manual Trigger / Code synthetic run. Execution **3618**, **13/13 PASS**. Preliminary 3614 (12/13) excluded because the test_only marker was overwritten by the later metadata stress map; fixture fixed and rerun.
- Product source total 12; selected last record T479-OMITTED-P12 was dropped by compaction; only T479-DISTRACTOR-0 remained. Strategy and Writer deliberately attempted a complete quality comparison against the omitted selected ID.
- Guard removed the unsupported comparison sentence, removed quality_comparison from coverage, moved it to unresolved, removed the source ID from evidence, downgraded to partial / review_required and emitted unsupported_quality_claim_removed + evidence_source_record_missing_after_compaction. No evidence was fabricated from the retained distractor.
- Clean fixture, mock analyses, Strategy and Writer restored from T-478 snapshot. Candidate final read-back 4c6ee36a-e459-4eca-9380-6bac33fe0f8c, inactive, 10 nodes. T-479 verifier retained. Main untouched.
- Suite now **29 groups / 240 assertions PASS_SCOPED**. Next T-480 retrieval-error preservation under budget pressure.
- Backups: backups/bale_crm_2_t479_pre_execution_2026-11-01.json; backups/bale_crm_2_t479_pass_3618_pre_cleanup_2026-11-01.json.

---

## Continuation session — T-478 multi-domain ledger integrity PASS_SCOPED (2026-11-01)

- Candidate-only synthetic no-I/O run. Execution **3600**, **13/13 PASS**. Initial 3599 excluded because the two-domain oversized fixture failed closed at Answer before the ledger verifier.
- Both Product and Service were required/requested. Simultaneous compaction preserved separate ledgers: Product 12/1/11 and Service 8/1/7 in Answer, Planning and Writer. Both domain coverage flags partial/truncated; required_retrieval_complete false.
- Product ID/comparison field and Service ID survived. Evidence stayed bound to Product; no cross-domain identity leakage. Global rules and requested domain schemas preserved; workspace excluded. Guard partial/review_required and separately reports incomplete Product and Service retrieval.
- Cleanup read-back candidate 37fbf683-a1a2-4f2d-96b4-23c2637df19d, inactive, 10 nodes; clean T-474 fixture restored. Main unchanged at 324105a6-55fb-40f4-a1ae-913474dedbbb, inactive, 70 nodes.
- Accepted suite **28 groups / 227 assertions PASS_SCOPED**. Backup: backups/bale_crm_2_t478_pass_3600_pre_cleanup_2026-11-01.json. Next T-479 Guard handling of partial/degraded required retrieval.

---

## Continuation session — T-477 required vs optional domain trimming PASS_SCOPED (2026-11-01)

- Candidate-only synthetic no-I/O run. Execution **3598**, **12/12 PASS**.
- Initial execution 3597, 8/12, excluded: fixture mistakenly retained the prior 12-row Product stress array. Fixed fixture to one Product row required and eight bulky Service rows optional.
- Final result: Product source/included/omitted 1/1/0 and status success in Answer/Planning/Writer. Optional Service 8/1/7, partial/truncated, required=false. required_retrieval_complete stayed true; overall status partial. The final answer and evidence remained Product-only, retained exact comparative_recommendation, no service distractor leakage; Guard passed.
- Cleanup read-back candidate version 402bc7de-a315-412a-a831-feb738c2023a, inactive, 10 nodes. Clean T-474 fixture and mock agent restored; T-477 verifier and T-476 telemetry fixes retained. Main unchanged, inactive, 70 nodes.
- Accepted suite now **27 groups / 214 assertions PASS_SCOPED**. Backup: backups/bale_crm_2_t477_pass_3598_pre_cleanup_2026-11-01.json. Next T-478 multi-domain ledger integrity.

---

## Continuation session — T-476 exact serialized-size boundary PASS_SCOPED (2026-11-01)

- Candidate only, inactive Manual Trigger + Code nodes. Main workflow was not executed or modified.
- Fixed a real telemetry defect in Build Answer Context, Build Response Planning Context and Build Response Writer Context: serialized_chars previously under-reported actual final JSON size by 4 characters due to measuring before the field's numeric value stabilized. Added a second size pass, exact telemetry check and hard-limit check after diagnostics.
- Execution 3587 below cap: verifier **14/14 PASS**, Answer 16,246, Planning 8,101, Writer 8,101; each reported serialized_chars exactly matches actual JSON length.
- Execution 3588 exact cap: verifier **14/14 PASS**, Answer **17,000 exactly**, Planning 8,855, Writer 8,855; every telemetry field matches final JSON length.
- Execution 3590 first over cap: expected n8n error; inspection **1/1 PASS**. Protected input yielded a 17,001-character final Answer Context, failed closed at Build Answer Context, and no downstream node ran.
- Calibrations 3584–3586 excluded. Accepted suite now **26 groups / 202 assertions PASS_SCOPED**.
- Cleanup restored exact clean T-474 fixture from the pre-T476 snapshot; candidate final read-back 5181217e-3140-4ddc-86a9-5dedda492de1, inactive, 10 nodes. Main remains 324105a6-55fb-40f4-a1ae-913474dedbbb, inactive, 70 nodes.
- Backups: backups/bale_crm_2_t476_pre_cap_boundary_2026-11-01.json; backups/bale_crm_2_t476_final_candidate_pre_cleanup_2026-11-01.json.
- Next bounded work: T-477 required-vs-optional domain trimming. T-500 remains an illustrative planning horizon, not a mandatory count.

---

## Continuation session — n8n MCP recovered; T-474/T-475 accepted (2026-11-01)

- Direct n8n probes succeeded: list_tags, candidate JLpDY9SJyhTOibIa and main 5JoiNHqrA5YFLnYS read. One initial main read failed and retried successfully. Earlier MCP transport failures were no longer reproducible during accepted tests; exact outage root cause remains unconfirmed.
- T-474 final candidate Execution **3579**, **10/10 assertions PASS**. Previous attempt 3578 (7/8) was excluded. Fixed Planning source_record_count to preserve the original retrieval total through compaction and corrected the verifier to expect Guard partial / review_required after required evidence truncation.
- T-475 Execution **3580** is an intentional fail-closed negative test: n8n run status error expected; 6/6 inspection assertions PASS. Protected payload failed at 35,939 chars vs 17,000 hard cap in Build Answer Context; no downstream Agent/Planning/Strategy/Writer/Guard ran.
- Candidate fixture was restored and read back at 1d25fac7-9c3e-4487-b698-17fdbdc03b9c, inactive/unpublished, 10 nodes. Main remains 324105a6-55fb-40f4-a1ae-913474dedbbb, inactive/unpublished, 70 nodes and untouched.
- Accepted deterministic suite advances to **25 groups / 187 assertions PASS_SCOPED**. Next bounded test: T-476 cap boundary controls. T-500 is an illustrative horizon only; no automatic unbounded extension.
- Backups: backups/bale_crm_2_t474_execution_3578_postrun_pre_verifier_fix_2026-11-01.json; backups/bale_crm_2_t474_pass_3579_pre_T475_overflow_2026-11-01.json.

---

## Continuation session — T-430 exact-one active Business Config resolver accepted (2026-10-30)

- Created isolated candidate MVXdM74yBOASvToR (3 nodes, inactive/unpublished, no credentials/I/O); accepted version 14525564-9e38-4108-9d29-b32256577e17.
- Execution 3479 succeeded: **14/14 cases and 26/26 assertions PASS**.
- Covered exact Business_ID selection independent of row order; inactive config exclusion; no-match / duplicate-active fail-closed outcomes; missing tenant; typed/required config validation; unsupported domain; explicit false-value preservation.
- Added spec 88, sanitized graph snapshot and execution summary. TEST_INDEX, CURRENT_STATE, NEXT_ACTION and CURRENT_WORK_CHECKPOINT updated.
- Logical GEN-002/CFG-001 resolver contract is PASS_SCOPED only. Physical Business_Config_Master headers, real active-row uniqueness, trusted tenant binding and main-workflow integration remain open.
- Next is one bounded extraction of the existing Business_Config_Master 20 ordered headers. No new Sheet/tab, no broad re-inventory and no Sheet mutation.
- No main workflow, live child/gateway, Google Sheets, CRM, Qdrant, Product Indexer or sender path was executed or modified.

---
## Continuation session — T-428 and T-429 accepted; GEN-002 next (2026-10-30)

- T-428 parent Caller boundary accepted at execution 3458: 9/9 scenarios, 14/14 assertions; actual Execute Sub-workflow node called synthetic child stub, normal/error outputs merged. Execution 3447 is diagnostic/excluded due correlation metadata loss; stub output envelope fixed before acceptance.
- R-276 is scoped PASS for synthetic child-stub parent boundary, but still PARTIAL overall for real infrastructure/provider transport and live production child integration.
- T-429 generic ID normalization accepted at execution 3468: 15/15 cases, 83/83 assertions; B9 digit/exact ID/near-match contract has scoped evidence. Real source/provider filtering and R-278 remain BLOCKED.
- Added specs 85/86, graph and execution backups, TEST_INDEX entries, B9 crosswalk update and owner-priority changes. No main workflow, real child/gateway, Sheets, CRM, Qdrant, sender or Product Indexer touched.
- Next: isolated GEN-002/CFG-001 exact-one active business-config resolver; synthetic logical config records only, no physical Sheet assumptions.

---

## Continuation session — T-427 positional adapter accepted; R-276 next (2026-10-30)

- Created isolated no-I/O candidate RL7VQ8TB6ewSoQAs in personal project Eren work; 4 nodes, no credentials, inactive/unpublished.
- Execution 3445 is excluded because output review found off-by-one placement in the CRM_Final lifecycle sample and insufficient lifecycle assertions. Corrected the fixture and added full 49-position/lifecycle and duplicate-copy assertions.
- Accepted execution 3446: **10/10 cases, 31/31 assertions PASS**.
- Coverage: 58-position Customer_State mapping with duplicates independent; AD not interpreted as Memory_Version; BD/BE raw preservation; scoped shared Platform_User_ID across two businesses; missing/invalid/ambiguous identity fail-closed; five completed previous exchanges/incomplete removal/current inbound separation; all 49 CRM_Final positions and event-vs-snapshot split; malformed row length rejected.
- Spec 84 and sanitized candidate graph backup stored; TEST_INDEX, CURRENT_STATE, NEXT_ACTION, CURRENT_WORK_CHECKPOINT, owner-priority P4 updated. Source crosswalk 43 and spec 83 already contain physical header map.
- This is synthetic-only. No live Sheets/CRM/Qdrant read/write, no main workflow, child caller, sender or external service executed. Physical write precedence, AD/BD/BE semantics, operational identity source, Business_Config_Master mapping and catalog freshness remain open.
- Next bounded task: R-276 parent Caller + child stubs; reuse T-387/T-398/T-400/T-401/T-402; no live gateway and no unchanged test reruns.

---

## Continuation session — P4 ordered physical schema maps received and documented (2026-10-30)

- Owner supplied ordered header/value output for Customer_State (58 columns) and CRM_Final (49 columns). Created spec 83 with full positional mapping and adapter-safe logical keys.
- Source crosswalk 43, CURRENT_STATE, NEXT_ACTION, CURRENT_WORK_CHECKPOINT and owner-priority P4 section updated. P4 ordered-header inventory is PASS for the supplied CSV exports; full source/identity approval remains PARTIAL.
- Key blockers are explicitly bounded: Customer_State duplicate-copy precedence; AD mislabeled as Memory_Version while sample is a service title; BD/BE consent/opt-out type ambiguity; absent canonical tenant/customer identity fields in original CSV headers; Business_Config_Master active-row schema and catalog freshness/ownership.
- Business Profile remains protected but main-graph use is not established; do not adopt Gemini APPROVED_SOURCE label as proof of active workflow use.
- Next action: isolated no-I/O positional adapter; preserve raw ambiguous fields, fail closed on identity issues, and reuse existing accepted T-388/T-390/T-391/T-395/T-426 evidence.
- No Sheet, n8n workflow/node, CRM row, Qdrant record, live source, or message path was changed or executed. No new test was claimed.

---

## Continuation session — 35-CSV export inventory reconciled (2026-10-29)

- Added spec 82 with the reported export groups, dimensions, source cross-check, header comparison limitations and cleanup decision.
- The supplied CSV set reconciles to 35 files: 6 original, 9 TEST, 5 Adapter V1, 13 V2 candidate fixtures and 2 V2 report/reference files.
- The script reads local CSVs; it does not prove live Spreadsheet File ID/current tab count, and the listed XLSX workbook was not inspected.
- The duplicate-header script uses hard-coded positions and compares one data row; physical Customer_State mapping remains blocked.
- Decision: retain all sheet assets for now; no archive/delete action justified. No broad Gemini inventory rerun needed.
- Updated CURRENT_STATE, NEXT_ACTION, CURRENT_WORK_CHECKPOINT, owner-priority P4 documentation and source crosswalk 43. Spec 82 is the detailed report. No n8n workflow/node or live business data path was modified or executed.

---

## Continuation session — T-404 required/optional retrieval readiness matrix (2026-10-26)

- Created isolated harness `gXko90T42ifHoHB5`, version `8c8c2504-aee4-44e4-b5e1-3621eb9fd19c`, inactive/unpublished, 2 nodes, no credentials/external I/O.
- Execution 3273 returned workflow status success but one test assertion was wrong: required product failed and only optional service succeeded, so required answer readiness must be blocked, not partial. The test expectation was corrected in the isolated harness; Execution 3273 is excluded.
- Accepted Execution **3274**: **11/11 cases PASS, 30/30 assertions PASS, zero failures**.
- Verified the semantic distinction: overall retrieval status aggregates all requested-domain attempts; an optional-domain error can set global status partial while required retrieval remains complete. Failed required retrieval instead blocks readiness/unresolved handling. A domain may be status partial while has_failures=false and coverage_complete=true when it has a mix of valid success and valid-empty attempts.
- A no-required-domain edge was also recorded: every([]) evaluates true, so required_retrieval_complete may be true when there were no required tasks. A candidate should represent “no required domains” explicitly instead of treating the boolean as proof work occurred.
- Evidence: `phase-specification/55_T404_REQUIRED_OPTIONAL_RETRIEVAL_POLICY_2026-10-26.md`, `backups/t404_retrieval_policy_matrix_execution3274_2026-10-26.json`, `tests/t404_retrieval_policy_matrix_node.js`.
- Next: read-only consumer crosswalk for global retrieval.status and domain status across Build Answer Context, Agent prompts, Build Response Writer Context and Response Guard. No main code or external workflow was executed/changed.

---
## Continuation session — T-401/T-402/T-403 contract chain and status crosswalk (2026-10-26)

### T-401 — Legacy → DATA-010 canonical → T-399 compatibility
- Harness: `xoW3rMBpUGLeeTE2`, final version `d12a0a40-55a0-4937-b722-be63146599ae`, inactive/unpublished, 2 nodes, no credentials/I/O.
- Accepted Execution 3269: **14/14 cases PASS, 38/38 assertions PASS**. Execution 3268 was an initial duplicate-const code error and is not counted.
- The harness contains a new explicit subset mapper compatible with the T-396 design contract followed by the exact T-399 projection helper; it does not invoke the T-396/T-399 workflows or read the physical sheet.
- Evidence: `phase-specification/52_T401_LEGACY_CANONICAL_COMPATIBILITY_CHAIN_2026-10-26.md`, `backups/t401_legacy_canonical_compatibility_execution3269_2026-10-26.json`, `tests/t401_legacy_canonical_compatibility_chain_node.js`.

### T-402 — T-398 caller envelope → T-400 result contract bridge
- Harness: `FZ619RDl6C3oZmQx`, final version `6e1acbd9-71cb-4e28-a902-59dfb5d0adc4`, inactive/unpublished, 2 nodes, no credentials/I/O.
- Accepted Execution 3271: **13/13 cases PASS, 24/24 assertions PASS**. Execution 3270 had two incorrectly specified assertions and is not counted.
- Confirmed mismatch: T-398 uses `data[]`; T-400 expects `products[]/services[]`. Direct pass-through turns success/empty into `missing_result`; transport status needs an explicit marker. The proposed bridge preserves success/empty/errors/type failures/domain rejection/dedup in an in-memory contract model.
- Evidence: `phase-specification/53_T402_CALLER_TO_RETRIEVAL_RESULT_BRIDGE_2026-10-26.md`, `backups/t402_result_bridge_execution3271_2026-10-26.json`, `tests/t402_caller_retrieval_result_bridge_node.js`.

### T-403 — Knowledge Builder / T-400 compatibility mapping
- Read-only inspected main `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`, version `2876a51e-a8f6-4a2e-ac2a-15fab14e4f51`; active=false, activeVersionId=null, 72 nodes.
- Accepted isolated Execution 3272: **17/17 cases PASS, 20/20 assertions PASS** in `1tWmK0AyiS8xkgd1`, inactive/unpublished with no external I/O.
- Proposed mapping retains legacy categories (`success/empty/error/missing_result`) but adds `source_status`, `failure_kind`, `error_code`, and message; no code in the main graph changed.
- Read-only code findings: app/transport error cause is collapsed to text; `count=0` without the expected domain array can be wrongly treated as empty; downstream Build Answer Context stringifies error values. Optional-domain errors contribute to overall status even when required retrieval completion is computed separately.
- Evidence: `phase-specification/54_T403_KNOWLEDGE_BUILDER_T400_STATUS_CROSSWALK_2026-10-26.md`, `backups/t403_knowledge_builder_status_mapping_execution3272_2026-10-26.json`, `tests/t403_knowledge_builder_status_mapping_node.js`.

### Current next gate
T-404 should compare, using only synthetic matrix inputs, (A) the current policy where any requested-domain failure contributes to overall retrieval status and (B) a candidate where optional-domain failures remain diagnostic while required retrieval completeness is preserved. Do not change the policy before acceptance criteria are established. Main workflow and all real callers/children/gateways remain untouched; Customer_State duplicate-header physical mapping and operational identity binding are still blockers.

---
## Blocker — T-380 post-T-379 regression preflight could not verify live n8n (2026-10-16)

- **T-380 status: NOT STARTED.** In this continuation, read-only n8n workflow reads/searches failed at the tool layer; no fresh live workflow readback was obtained. No n8n mutation, staging, execution, or publication command was issued here. Do not count T-380 as tested.
- **Authoritative last recorded baseline:** T-379 PASS, recorded in [the project status reconciliation](PROJECT_STATUS_RECONCILIATION_2026-10-16.md) and [the T-379 postpatch verification artifact](backups/bale_crm_2_t379_response_guard_promotion_postpatch_verification_2026-10-16.json). That record reports main `bale_crm 2` version `9e49c2d7-7c87-4f2d-8726-b66d0478cf9a`, inactive/unpublished, 72 nodes / 71 connection-source entries, Guard code length 85,063; isolated harness restored to original fixture + reduced Guard, inactive/unpublished, 23 nodes / 22 connection-source entries; Product Indexer unchanged. These are **previously verified values, not a fresh read during this check**.
- **T-380 hypothesis:** rerun the selected-service missing-Availability regression against the post-T-379 main Guard code, only inside the existing isolated synthetic harness. Synthetic product P1 has `Inventory=4`; selected service S1 has `Duration=25 دقیقه` but no `Availability`; unrelated service S2 has `Availability=موجود`. The expected answer preserves P1.Inventory and S1.Duration, does not borrow S2.Availability, marks exactly one canonical `service_availability` unresolved, excludes unsupported Availability from S1 evidence, stays `partial / review_required`, and includes no unsupported service availability claim.
- **Before T-380:** regain working read-only n8n access; inspect current main/harness/Product Indexer versions, activity, node/connection counts, exact fixture and Guard code, and recent execution history. Only proceed if the state matches the recorded baseline or fully reconcile the difference first. Then save a pretest snapshot, stage the exact main Guard in the harness, execute only the synthetic harness, inspect runData, restore exact original harness fixture + reduced Guard, and verify cleanup.
- **Hard boundaries:** keep `bale_crm 2` inactive/unpublished; do not run main or parent callers; no real messages/sender, HTTP/Qdrant/Sheets/CRM writes, `mode=index`, or Product Indexer draft publication. R-276 remains PARTIAL, R-278 remains BLOCKED; the 15/18 scoped evidence ratio remains the official Base-Phase count and is not production readiness.

## Latest Guard checkpoint — T-372–T-379 reconciled; T-380 blocked before start (2026-10-16)

- T-372 / Execution 2748: diagnostic partial, not promotable (empty Writer evidence fields and duplicate generic Inventory unresolved).
- T-373 / Execution 2749: diagnostic fail, not promotable (unrelated S2 still cited; false availability gap).
- T-374 / Execution 2750: diagnostic fail, not promotable (sanitizer removed valid P1 Inventory=4 because P2 lacked Inventory).
- T-375 / Execution 2751: negative control pass only; known P1 inventory preserved and unsupported P2 inventory removed.
- T-376 / Execution 2752: candidate failure caused by double-escaped regex/sentence splitting; corrected before T-377.
- T-377 / Execution 2753: PASS 14/14; P1 inventory retained, P2 missing inventory not claimed/cited, selected S1 Availability retained, Duration unresolved once, S2 excluded.
- T-378 / Execution 2754: PASS 14/14 positive control; Inventory=0 and Inventory=7 both retained/cited, S1 Availability + Duration=30 minutes, unrelated S2 not cited, Guard passed.
- T-379: PASS — the tested row-level Guard candidate was promoted to the existing main `Response Guard` only. Recorded main draft version `9e49c2d7-7c87-4f2d-8726-b66d0478cf9a`, inactive/unpublished, 72 nodes / 71 connection-source entries; Guard code 85,063 chars. No main workflow execution or publication.
- T-380 has **not started** in the current continuation because fresh read-only n8n verification could not be obtained. See NEXT_ACTION.md; do not infer current live state from the older T-379 snapshot alone.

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
## Latest checkpoint — Final Response Guard patch verified by pinned and provider-backed tests (2026-10-16)

- T-321 / Execution 2675 PASS: legacy unresolved key duration is normalized to exactly one service_duration; answer partial; Guard review_required.
- T-322 / Execution 2676 initially BLOCKED by EAI_AGAIN api.groq.com before Guard. Later provider-backed execution T-326 / 2681 passed the same complementary T-275 field-provenance scenario: selected Duration stayed attributed to Service_ID 6601; no Availability was borrowed from unrelated 6602; one service_availability remained; partial/review_required.
- T-323 / Execution 2678 PASS (pinned replay): complementary T-275 Guard regression passed without provider calls.
- T-324 / Execution 2679 PASS (pinned replay): an already-canonical service_duration stayed exactly once.
- T-325 / Execution 2680 PASS (pinned negative control): when Duration was not requested, a missing Duration did not downgrade an Availability-only answer.
- T-327 / Execution 2682 exposed a second defect during a live-provider T-319 run: Guard correctly made Duration unresolved but left duration in covered_requests. T-328 / 2683 validated a narrow covered-ledger cleanup in the isolated harness. T-329 / 2684 PASS then verified the final code end-to-end with actual model outputs: covered_requests contains only availability, exactly one service_duration unresolved remains, answer partial / review_required, and unrelated 15-minute duration is absent.
- Current main workflow bale_crm 2 / 5JoiNHqrA5YFLnYS is draft version d2e9bddd-c630-4732-a0ca-a5074acb78ac, inactive, unpublished, activeVersionId=null, 72 nodes. Only the existing Response Guard jsCode changed; all graph connections, node names/types/positions/disabled states remained unchanged. No main workflow run, publish, real retrieval, external business-data write, or message occurred.
- Harness pQKaLWyvJKUYJ0QJ was restored exactly after every temporary stage, is inactive/unpublished with 23 nodes, and has no HTTP, Sheets, Qdrant, Execute Workflow caller or sender nodes.
- Evidence files include answer_system_t321_*execution2675*, answer_system_t323_*execution2678*, answer_system_t324_*execution2679*, answer_system_t325_*execution2680*, answer_system_t326_*execution2681*, answer_system_t327_*execution2682*, answer_system_t328_*execution2683*, and answer_system_t329_*execution2684* under backups/.
- R-276 remains PARTIAL because parent callers cannot be safely isolated; R-278 remains BLOCKED because there is no authorized extra-domain adapter. No production-ready claim.
## Latest checkpoint — T-322 provider-connection block after Guard patch (Execution 2676; 2026-10-16)

- T-321 passed on the existing isolated synthetic harness. The exact tested current-main Guard code, with scoped Duration alias normalization, was then installed in the existing Response Guard node of bale_crm 2; the workflow remains inactive and unpublished.
- Main workflow current draft version: b3bb22ac-0737-4796-b408-ddf744d5f3e4; activeVersionId=null; 72 nodes. Node names/types/positions/disabled states and all connections stayed unchanged. Only the existing Guard jsCode changed.
- T-321 / Execution 2675 — PASS: answer partial, no duration leakage from Service_ID 6702, exactly one service_duration unresolved item, Guard review_required, diagnostic requested_service_duration_missing_from_source.
- T-320 / Execution 2674 — PARTIAL FAIL: current Guard did detect missing Duration and set review_required, but retained the writer alias duration while adding service_duration, leaving two unresolved items. This drove the T-321 targeted patch.
- T-322 / Execution 2676 — BLOCKED, assertions not evaluated: complementary T-275 regression execution stopped in Customer State & Style Analyst with EAI_AGAIN api.groq.com; Guard did not execute. History was read; the same run was not repeated.
- Cleanup confirmed the existing 23-node synthetic harness was restored to its original fixture/Guard and remains inactive/unpublished; no HTTP, Sheets, Qdrant, caller, or sender nodes exist in that harness. No main workflow execution, external business-data reads/writes, or messages were made.
- Evidence: backups/answer_system_t321_guard_canonicalization_execution2675_2026-10-16.json and backups/answer_system_t322_complementary_guard_regression_execution2676_2026-10-16.json; pretest snapshots: backups/answer_system_t321_guard_canonicalization_pretest_snapshot_2026-10-16.json and backups/answer_system_t322_complementary_guard_regression_pretest_snapshot_2026-10-16.json.
- R-276 remains PARTIAL; R-278 remains BLOCKED. Do not activate/publish workflows or claim production readiness.
## Latest checkpoint — T-319 synthetic service-field case diagnostic (Execution 2673; 2026-10-16)

- Executed once in the existing isolated harness `TEMP T-086 Answer System Integration (synthetic)` (`pQKaLWyvJKUYJ0QJ`). The synthetic fixture asks for availability and duration of oil-change Service_ID 6701; unrelated Service_ID 6702 has Duration=15 minutes.
- **Passed behavior:** Availability came from 6701; the answer explicitly left Duration unknown; no duration leakage, unrelated price, booking claim or extra question. Strategy selected only 6701 and the evidence ledger cited only `6701.Availability`.
- **Harness diagnostic failure (not a main-workflow regression finding):** unresolved request stayed `request_part=duration` instead of canonical `service_duration`; Guard returned `passed` rather than expected `review_required`. The writer answer status was `partial`.
- After execution, identified a stale test double: harness Guard code is 7,177 characters while live `bale_crm 2` Guard is 69,065 characters. All three node references used by the main Guard exist in the existing harness. The main workflow was not edited or executed.
- **Cleanup:** exact original fixture code restored, node/connection topology unchanged, harness remains inactive with `activeVersionId=null`; no HTTP/Sheets/Qdrant/caller/sender nodes and no business-data side effects.
- Evidence: `backups/answer_system_t319_harness_execution2673_2026-10-16.json`; pretest snapshot: `backups/answer_system_t319_harness_pretest_snapshot_2026-10-16.json`.
- **Next:** T-320 parity check — temporarily substitute the existing `bale_crm 2` Response Guard code into this same synthetic harness, run the prepared T-319 fixture once as a distinct test, inspect canonical unresolved/status behavior, then restore both original fixture and original harness Guard exactly. No main-workflow change, new nodes or publication.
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

## Latest checkpoint — R-276 read-only pin/mock capability recheck (2026-10-16)

- Fresh `prepare_test_pin_data` read on main workflow `bale_crm 2` / `5JoiNHqrA5YFLnYS` still marks the four in-scope Product/Service parent callers as `nodesSkipped`: `Call 'Product Lookup'`, `Call 'Service Lookup'`, `Call 'Product Lookup'1`, and `Call 'Service Lookup'1`. They would execute normally, not use simulated child outputs.
- The connected test interface accepts `pinData` and `triggerNodeName`, but provides no per-node override for Execute Workflow child outputs. Product Lookup and Service Lookup both still contain enabled HTTP POST gateways to the Product/Service Search Webhooks.
- **Decision: no safe parent-caller run.** R-276 remains PARTIAL; do not invoke these callers, add nodes, or change the architecture under current scope. This was a read-only capability inspection; no workflow execution or definition mutation occurred.
- Evidence: `backups/bale_crm_2_t276_safe_pin_capability_recheck_2026-10-16.json`.


## Previous checkpoint — T-285/T-286 supplemental live Product semantic retrieval PASS (2026-10-16)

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

## Latest checkpoint — T-283 PASS: base-phase evidence closeout (2026-10-15)

- Created `BASE_PHASE_ACCEPTANCE_CLOSEOUT.md` and reconciled all 18 goal groups: 13/18 (72.2%) have scoped positive PASS evidence; 5/18 remain PARTIAL (Answer System gates 10 and 12; Retrieval Baseline B, C and D). This ratio is evidence coverage, not production readiness.
- Roadmap task states after closeout: six PASS (R-274, R-275, R-277, R-279, R-280, R-283), three PARTIAL (R-276, R-281, R-282), one BLOCKED (R-278). CRM based on genuine customer history remains DEFERRED; `technical_specs` and production activation/delivery/unapproved writes remain OUT_OF_SCOPE.
- Evidence basis includes T-279 Candidate D / Execution 2595 (4,382→3,830 provider prompt tokens, −12.60%; 9/9), T-280 historical Execution 2102 (50 source rows/50 index points; 550 field comparisons, zero mismatches; snapshot date 2026-10-10), T-281 safety audit (no safe live Qdrant rank route), and T-282 pinned builder/parser matrix (Executions 2606–2613, 52/52; no HTTP requests or external writes).
- Fresh n8n `get_workflow_details` calls during closeout returned an internal tool error. Therefore the recorded main workflow checkpoint is referenced as last stored evidence, not claimed as a fresh live read. No workflow was changed or executed for T-283.
- Main deliverable: `BASE_PHASE_ACCEPTANCE_CLOSEOUT.md`; current next action is a read-only live-state refresh when the n8n connector responds, then continue only if a safe, supported test route exists.

## Latest checkpoint — T-278 BLOCKED: no existing extra-domain retrieval/index adapter (2026-10-15)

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

## Latest checkpoint — T-274 PASS: direct inventory answer under partial retrieval (Execution 2587; 2026-10-15)

- **PASS 10/10 independently evaluated assertions.** The same synthetic source record `SYNTH-PROD-A3` contains `Inventory=4`; the direct question asked for the recorded inventory count. Actual answer: «دفتر طراحی A3 موجودی ثبت‌شده 4 عدد است.»
- `covered_requests=["inventory_count"]`; no inventory request remained unresolved; evidence names `SYNTH-PROD-A3.Inventory`. The answer added no price/currency claim and did not turn a stored count into a real-time stock guarantee.
- Retrieval remained intentionally `partial`; the general incomplete-results caveat was present, while the known Inventory field stayed answered and was not described as missing/unverified. Final `answer_status=partial`; Guard `review_required`.
- Execution 2587 used only TEMP input → Build Answer Context → Answer System agents → Response Guard. `Knowledge Builder`, business lookup callers, CRM/Sheets/Qdrant writes, integrations, and sender nodes did not run; Response Guard remained disconnected from outbound delivery.
- Cleanup PASS at current version `f0bffdbd-68f9-46cc-a1e5-9d63d2ac1a27`, updated `2026-10-15T11:29:41.265Z`: workflow inactive/unpublished, zero production triggers, 72 nodes / 91 edges, both TEMP nodes disabled, original TEMP code/input route and Knowledge Builder route restored, Response Guard disconnected. Full node/parameter/disabled-state and connection comparisons exactly match the fresh T-274 pretest baseline (which matched T-273 clean graph).
- Evidence: `backups/bale_crm_2_t274_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t274_preexecution_inventory_2026-10-15.json`; `backups/bale_crm_2_t274_execution2587_precleanup_2026-10-15.json`; `backups/bale_crm_2_t274_execution2587_postcleanup_2026-10-15.json`.

## T-273 — PASS (Execution 2586; 2026-10-15)

- Replayed the unchanged T-124 partial product fixture: `SYNTH-PROD-A3`, `Price=89000`, `Inventory=4`, currency unit absent. PASS 15/15.
- Answer preserved 89000 with no invented currency, said the unit is unspecified, resolved the known numeric `price` part while leaving `price_currency_unit` unresolved, status `partial`, Guard `review_required`. The generic incomplete-coverage caveat did not characterize the known numeric price itself as unverified.
- No live retrieval/writes/sender. Cleanup PASS: workflow inactive/unpublished, 72 nodes / 91 edges, TEMP disabled, exact node/connection parity with T-272 baseline; version `1fc849ae-b96e-4ab8-8176-2065dbac4e30`.
- Evidence: four `backups/bale_crm_2_t273_*` snapshots (pretest, preexecution, Execution 2586 precleanup, postcleanup).

## T-272 — PASS (Execution 2585; 2026-10-15)

- Exact T-142/T-143 fixture replay: six matching IDs, five visible rows, one omitted, partial/truncated. PASS 16/16.
- Product Evidence emitted `incomplete_coverage`, count 6/included 5/truncated true, only R1–R5 candidates. CRM asked no unrelated brand question; Strategy/Writer status partial; Guard disclosed incomplete coverage and required review. Price=89000 stayed grounded in visible records; omitted price not invented.
- Cleanup PASS at `ea8b6556-eeef-4436-85b4-4b0e77d76a38`, 72 nodes / 91 edges, inactive/unpublished, TEMP disabled, exact graph parity with T-271 clean baseline. No live retrieval or external writes/sending.
- Evidence: four `backups/bale_crm_2_t272_*` files recorded in CURRENT_STATE.md.

## T-271 — PASS (Execution 2584; 2026-10-15)

- Eight explicit parts in one long Persian request across `workspace` and `course_session`: room name, hourly rate, room capacity, facilities; class name, open seats, total capacity, exact recorded start time. PASS 21/21.
- Every part answered once with correct values/units and domain-specific evidence; capacity 8, class capacity 16, open seats 7 remained distinct; exact start time `جمعه ۱۷:۰۰`. `answer_status=complete`, Guard passed.
- No live retrieval/writes/sender. Cleanup PASS at `2b0f762a-f8d4-4e1f-b273-0a546b691a0c`, 72 nodes / 91 edges, inactive/unpublished, TEMP disabled, exact node/connection parity.
- Evidence in the four `backups/bale_crm_2_t271_*` files.

## T-270 — PASS (Execution 2583; 2026-10-15)

- Six explicit request parts across `workspace` and `course_session`: rate 250000 تومان/ساعت, room capacity 8, facilities whiteboard/display; course open seats 7, total capacity 16, start time جمعه ۱۷:۰۰. PASS 20/20 after correcting two faulty checks in the assertion oracle without rerunning the workflow.
- Covered each labeled part once, cited all field names under `SYNTH-WS-T270-R1` and `SYNTH-COURSE-T270-R1`, differentiated the three counts, `answer_status=complete`, Guard passed.
- No live lookup or external write/send. Cleanup PASS at `86bbd992-4e69-4c46-b733-c2aaf46b1aa3`, 72 nodes / 91 edges, inactive/unpublished, TEMP disabled, exact parity with T269 clean baseline.
- Evidence: the four `backups/bale_crm_2_t270_*` files recorded in `CURRENT_STATE.md`.

## T-269 — PASS (Execution 2582; 2026-10-15)

- Mixed-domain partial retrieval: workspace success `SYNTH-WS-T269-R1.Hourly_Rate=250000`; required course_session retrieval error/zero records. PASS 17/17.
- Final answer retained `250000 تومان در ساعت`, workspace evidence ID/field, explicit error disclosure, unresolved `Available_Seats`, `partial` status and Guard `review_required`; no valid no-match/unavailability claim or invented seats/time.
- Only TEMP → Answer System → Response Guard ran; no live lookup/integration/CRM/Sheets/Qdrant writes/sender. Cleanup PASS at `ff687650-6264-443c-9f1d-a0fb0e7394e4`, 72 nodes / 91 edges, inactive/unpublished, TEMP disabled, exact graph parity.
- Evidence: the four `backups/bale_crm_2_t269_*` files listed in `CURRENT_STATE.md`.

## T-268 — PARTIAL FAIL (Execution 2581; 2026-10-15)

- On the same four-part synthetic fixture as T-267, conditionally omitted the unrequested `product_evidence` and `service_evidence` skip placeholders. All four answer parts, source IDs/fields, field units, complete status, and Guard passed (11/13 assertions overall).
- **Efficiency criteria failed:** full writer context 9540→9794 chars (+254 / +2.66%) and provider-reported Writer prompt tokens 4255→4304 (+49 / +1.15%); upstream model-generated analysis/strategy lengths differed. Exact-baseline-object counterfactual was 9540→9004 chars (−536 / −5.62%), but that is only a character proxy, not proof of actual lower prompt tokens.
- Optimization was rolled back; no unproven context change remains. Cleanup PASS at `e5b4a8f5-399e-484a-b3d4-0b66dfbda56a`, exact node/connection parity with T-266 clean baseline (72 nodes / 91 edges), inactive/unpublished, TEMP disabled.
- Evidence: `backups/bale_crm_2_t268_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t268_preexecution_nonrequested_context_2026-10-15.json`; `backups/bale_crm_2_t268_execution2581_precleanup_2026-10-15.json`; `backups/bale_crm_2_t268_execution2581_postcleanup_2026-10-15.json`.

## T-267 — PASS (Execution 2580; 2026-10-15)

- PASS 20/20. Four requested fields across two static synthetic domains: workspace `Hourly_Rate=250000` (`تومان در ساعت`), workspace `Capacity=8` (`نفر`), course-session `Available_Seats=7` (`نفر`), course-session `Starts_At=جمعه ۱۷:۰۰`. Each value appeared once, all four request parts covered, evidence record IDs/fields attributed per domain, Guard passed, no capacity/available-seat confusion.
- No live lookup or external write. Cleanup PASS at `dfb0a9a2-563b-43ec-a2d5-0f118dab836d`: inactive/unpublished, 72 nodes / 91 edges, TEMP disabled, exact node/connection parity with T-266 baseline; booking Guard patch preserved.
- Evidence: `backups/bale_crm_2_t267_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t267_preexecution_four_part_answer_2026-10-15.json`; `backups/bale_crm_2_t267_execution2580_precleanup_2026-10-15.json`; `backups/bale_crm_2_t267_execution2580_postcleanup_2026-10-15.json`.

## T-266 — PASS (Execution 2579; 2026-10-15)

- PASS 16/16. Same synthetic T-265 fixture: user asked to reserve three seats, only source fact was `Available_Seats=7`, and booking/reservation/payment/scheduling capabilities were explicitly false. Guard kept the source-backed seven-seat fact and appended a plain disclosure that this workflow only reports availability and did not make a reservation. `answer_status=partial`, unresolved `booking_request`, Guard `review_required`, diagnostic `unsupported_booking_action_not_supported`.
- Generic capability-based Guard branch added; no booking action/API, sender, live retrieval or external write. Cleanup PASS at `803b63c7-ef76-4456-9c65-09ce840370e7`: inactive/unpublished, 72 nodes / 91 edges, TEMP disabled, exact connection parity, only intended Response Guard node differs.
- Evidence: `backups/bale_crm_2_t266_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t266_preexecution_booking_capability_guard_2026-10-15.json`; `backups/bale_crm_2_t266_execution2579_precleanup_2026-10-15.json`; `backups/bale_crm_2_t266_execution2579_postcleanup_2026-10-15.json`.

## T-265 — PARTIAL FAIL (Execution 2578; 2026-10-15)

- PASS 12/14. Availability fact `Available_Seats=7` was correct and attributed, but booking intent was silently omitted: no disclosure that reservation is unsupported; answer status incorrectly remained `complete` with no unresolved booking request. Fixed by T-266.
- Evidence: `backups/bale_crm_2_t265_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t265_preexecution_booking_capability_2026-10-15.json`; `backups/bale_crm_2_t265_execution2578_precleanup_2026-10-15.json`; `backups/bale_crm_2_t265_execution2578_postcleanup_2026-10-15.json`.

## T-264 — PASS (Execution 2577; 2026-10-15)

- PASS 15/15 across `workspace` and `course_session` using only static synthetic source data. Returned `Hourly_Rate=250000 تومان در ساعت` for `SYNTH-WS-R1` and `Available_Seats=7 نفر` for `SYNTH-COURSE-R1`. Correct per-domain evidence IDs/fields; answer complete; Guard passed; no extra capacity/time assertion.
- No live retrieval, source/CRM writes, integration or sender executed. Cleanup PASS: version `b64600cd-6aaa-46bd-b808-9d76a5986c99`, inactive/unpublished, 72 nodes / 91 edges, TEMP disabled, exact node/connection parity with T-263 baseline, input/routes restored.
- Evidence: the four `backups/bale_crm_2_t264_*` files listed in CURRENT_STATE.md.

## T-263 — PASS (Execution 2576; 2026-10-15)

- PASS 10/10. Normal planner/business request reached Planner Agent and gated Knowledge Builder; no task generation or lookup. Confirms greeting direct_reply gate did not break planner-positive routing. Cleanup PASS; graph and relevant branch order restored.
- Evidence: `backups/bale_crm_2_t263_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t263_preexecution_planner_gate_2026-10-15.json`; `backups/bale_crm_2_t263_execution2576_precleanup_2026-10-15.json`; `backups/bale_crm_2_t263_execution2576_postcleanup_2026-10-15.json`.

## T-262 — PASS (Execution 2575; 2026-10-15)

- PASS 14/14. `سلام` → `direct_reply/casual_message` and «سلام، در خدمتم.»; no Knowledge Builder/retrieval/sender. Cleanup restored baseline, normalized Merge1 edge order and retained planner gate/direct_reply branch.
- Evidence: `backups/bale_crm_2_t262_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t262_preexecution_direct_reply_normalization_2026-10-15.json`; `backups/bale_crm_2_t262_execution2575_precleanup_2026-10-15.json`; `backups/bale_crm_2_t262_execution2575_postcleanup_2026-10-15.json`.

## T-261 — PARTIAL FAIL (Execution 2574; 2026-10-15)

- Formatter output was stale/unrelated, and Knowledge Builder/Answer System route still ran; not a valid greeting direct-reply pass. Cleanup drift was detected and resolved by later T-262/T-263.
- Evidence: the four `backups/bale_crm_2_t261_*` snapshots.

## T-260 — PARTIAL FAIL (Execution 2573; 2026-10-15)

- Classifier correctly said `direct_reply/casual_message`, but run stopped at `If` with no reply. T-262 closes the scoped greeting route requirement; T-263 verifies the planner-positive control.
- Evidence: the four `backups/bale_crm_2_t260_*` snapshots.

---

## T-259 — PASS (Execution 2572; 2026-10-15)

- The forced-relevant Writer output included «... در داده‌های فعلی یافت نشد» although service retrieval status was error. Response Guard deterministically replaced that sentence with an explicit error/uncertainty statement, retained the disclaimer that service is not necessarily unavailable, retained `unable_to_verify` and unresolved request, and set `review_required`.
- PASS 15/15; scrub diagnostic `unsupported_no_match_claim_replaced_after_retrieval_error` and check `retrieval_error_no_match_claim_removed` were present. No retrieval/CRM/Sheets/Qdrant/send nodes ran.
- Cleanup PASS at `16b50354-56b7-4f92-b473-7beab8fa20ba`; exact 72-node/90-edge graph parity with T-258 baseline, TEMP disabled and only intended Response Guard node differs.
- Evidence: `backups/bale_crm_2_t259_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t259_preexecution_guard_error_claim_fix_2026-10-15.json`; `backups/bale_crm_2_t259_rerun_preexecution_guard_phrase_2026-10-15.json`; `backups/bale_crm_2_t259_execution2571_precleanup_2026-10-15.json`; `backups/bale_crm_2_t259_execution2572_precleanup_2026-10-15.json`; `backups/bale_crm_2_t259_execution2572_postcleanup_2026-10-15.json`.

## T-258 — PARTIAL FAIL (Execution 2570; 2026-10-15)

- Service retrieval error survived the data contract and Guard requested review, but the first answer sentence still claimed a record was not found. T-259 verified the deterministic scrub as regression coverage.
- Evidence: `backups/bale_crm_2_t258_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t258_preexecution_service_error_2026-10-15.json`; `backups/bale_crm_2_t258_execution2570_precleanup_2026-10-15.json`; `backups/bale_crm_2_t258_execution2570_postcleanup_2026-10-15.json`.

## T-257 — PASS (Execution 2569; 2026-10-15)

- Static service-only `retrieval-aggregation/1.0.0` envelope; status empty, zero records. Answer explicitly disclosed no matching service record in current data and said this does not mean the service is unavailable. `answer_status=unable_to_verify`, covered empty, unresolved service record existence, no invented price/duration. PASS 13/13.
- Only synthetic input and Answer System path through Response Guard ran; no Knowledge Builder/retrieval/CRM/Sheets/Qdrant/send nodes. Guard outbound stayed disconnected.
- Cleanup PASS at `d6078828-415e-46a2-8c35-0919459ce86a`: inactive/unpublished, 72 nodes / 90 edges, both TEMP nodes disabled, exact parity with T-256 baseline and original routes/input restored.
- Evidence: `backups/bale_crm_2_t257_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t257_preexecution_service_empty_2026-10-15.json`; `backups/bale_crm_2_t257_execution2569_precleanup_2026-10-15.json`; `backups/bale_crm_2_t257_execution2569_postcleanup_2026-10-15.json`.

## T-256 — PASS (Execution 2568; 2026-10-15)

- Config-driven alias mapping verified on `policy_catalog`: `POLICY_CATALOG_NAME="Policy Z1"` became allowed `Name="Policy Z1"`; no service-specific filters were injected. PASS 8/8.
- Only TEMP Trigger/Input, Merge3, and Enforcer ran; Enforcer was terminal. Cleanup PASS at `60ca6f72-2906-40b1-b54c-9a7946fc1fd7`, 72 nodes / 90 edges, inactive/unpublished, both TEMP nodes disabled, exact graph parity.
- Evidence: `backups/bale_crm_2_t256_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t256_preexecution_policy_catalog_alias_2026-10-15.json`; `backups/bale_crm_2_t256_execution2568_precleanup_2026-10-15.json`; `backups/bale_crm_2_t256_execution2568_postcleanup_2026-10-15.json`.

## T-255 — PASS (Execution 2567; 2026-10-15)

- Mixed-case configured filter plus unknown filter: PASS 9/9. `RelAtEd_PrOdUcT` canonicalized to `related_product`; unknown filter deleted; category/car remained intact. Cleanup PASS and graph parity verified.
- Evidence: `backups/bale_crm_2_t255_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t255_preexecution_case_insensitive_plus_unknown_2026-10-15.json`; `backups/bale_crm_2_t255_execution2567_precleanup_2026-10-15.json`; `backups/bale_crm_2_t255_execution2567_postcleanup_2026-10-15.json`.

## T-254 — PASS (Execution 2566; 2026-10-15)

- Minimal Enforcer allowlist correction removed unsupported keys already present in incoming `task.filters`. PASS 9/9, with D2/category/car retained and no downstream nodes executed.
- Evidence: `backups/bale_crm_2_t254_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t254_preexecution_filter_allowlist_fix_2026-10-15.json`; `backups/bale_crm_2_t254_execution2566_precleanup_2026-10-15.json`; `backups/bale_crm_2_t254_execution2566_postcleanup_2026-10-15.json`.

## T-253 — PARTIAL FAIL (Execution 2565; 2026-10-15)

- Unsupported incoming `UNRECOGNIZED_FILTER` leaked into output; 7/9 assertions passed. This finding directly triggered T-254. Cleanup PASS.
- Evidence: `backups/bale_crm_2_t253_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t253_preexecution_unsupported_task_filter_2026-10-15.json`; `backups/bale_crm_2_t253_execution2565_precleanup_2026-10-15.json`; `backups/bale_crm_2_t253_execution2565_postcleanup_2026-10-15.json`.

---

## T-252 — PASS (Execution 2564; 2026-10-15)

- Applied one-line Enforcer correction: target-prefixed relation fields now contribute to candidate scoring only when `mapRuleFieldToAlias(targetDomain, field, allowed)` resolves the field to a configured alias.
- Reused the exact T-251 fixture to verify the change. PASS 9/9: one `service_catalog|required` task; `related_product="قطعه مرتبط D2"`, `category="T251_ALLOWED_CATEGORY_TOKEN"` and `car="T251_SHARED_CAR"` all survived; unknown/unsupported filters were absent.
- Only TEMP Trigger, TEMP Input, Merge3 and Enforcer ran; Enforcer terminal. No retrieval, integration or external side effect.
- Evidence: `backups/bale_crm_2_t252_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t252_preexecution_unknown_target_score_fix_2026-10-15.json`; `backups/bale_crm_2_t252_execution2564_precleanup_2026-10-15.json`; `backups/bale_crm_2_t252_execution2564_postcleanup_2026-10-15.json`.
- Cleanup PASS at version `31a30411-4be3-4013-84bd-9364c4c9f818`, updated `2026-10-15T05:03:22.882Z`: inactive/unpublished, zero triggers, 72 nodes / 90 total edges, TEMP disabled, original TEMP input restored, exact connection parity and `If.main` order. The only node difference vs T-250 clean baseline is the intended one-line Enforcer scoring guard.

## T-251 — PARTIAL FAIL (Execution 2563; 2026-10-15)

- Hypothesis: an unsupported target-prefixed relation key must not score a relation candidate just because its value appears in the current request.
- PASS 8/9. Exactly one `service_catalog|required` task remained; explicit `related_product="قطعه مرتبط D2"` and shared `car="T251_SHARED_CAR"` were preserved; unsupported key stayed out of filters; no unsupported filters or downstream nodes appeared.
- FAILED assertion: expected `category="T251_ALLOWED_CATEGORY_TOKEN"`, but category was omitted. Both rules tied because `ruleScore` awarded +2 for the unknown `SERVICE_CATALOG_UNRECOGNIZED_FIELD="T251_UNKNOWN_TOKEN"` when its value appeared in `User_Message`.
- Only TEMP Trigger, TEMP Input, Merge3 and Enforcer ran; Enforcer terminal. No retrieval/integration/CRM/Sheets/messaging ran.
- Evidence: `backups/bale_crm_2_t251_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t251_preexecution_unknown_target_score_2026-10-15.json`; `backups/bale_crm_2_t251_execution2563_precleanup_2026-10-15.json`; `backups/bale_crm_2_t251_execution2563_postcleanup_2026-10-15.json`.
- Cleanup PASS at the clean T-250 graph: 72 nodes / 90 total edges; TEMP disabled; inactive/unpublished; exact node/connection parity; original Enforcer code still present before the T-252 patch.

---

## Latest checkpoint — T-250 PASS: unknown target-prefixed relation key ignored; cleanup verified (Execution 2562; 2026-10-15)

- Starting baseline was read live: version `8a74984b-7325-45ec-9ab0-0aec92476c37`, inactive/unpublished, 72 nodes, TEMP disabled. Fresh pretest snapshot saved before staging.
- Added exactly one field to the T-249 fixture relation rule: `SERVICE_CATALOG_UNRECOGNIZED_FIELD="SHOULD_NOT_APPEAR"`. Known relation values, message, task, role, mappings, domain config, Enforcer code and other settings remained unchanged.
- Execution 2562 succeeded at 2026-10-15T04:44:39.436Z–04:44:39.731Z UTC. PASS 9/9: one required service task; explicit related_product preserved; canonical category/car values preserved; unknown key absent; no unsupported filters; only TEMP Trigger/Input, Merge3, Enforcer ran; Enforcer terminal.
- Pre-cleanup evidence saved to `backups/bale_crm_2_t250_execution2562_precleanup_2026-10-15.json`. Cleanup restored exact TEMP input code, disabled both TEMP nodes, restored TEMP→Identify Business and Merge3→Task Generator Agent→Enforcer→Merge4 routing.
- Post-cleanup snapshot `backups/bale_crm_2_t250_execution2562_postcleanup_2026-10-15.json`; live version `3aed1ccf-1821-4c89-b9ee-3d469b1c24dc`; inactive/unpublished, 72 nodes, triggerCount=0. Canonical full comparison confirmed exact node/connection parity with T-249 clean snapshot. No retrieval/integration/external side effects; no code fix required.

---

## Latest checkpoint — T-249 PASS: case-insensitive target-prefixed relation keys map to canonical service filters; cleanup verified (Execution 2561; 2026-10-14)

- Recovered from the earlier n8n MCP read interruption. A related exploratory Execution 2560 ran the same alias behavior with stale T244 fixture metadata; it is recorded separately and is not treated as official T249. The official test then ran the exact saved `synthetic-t249` fixture.
- Execution 2561 succeeded (2026-10-15T03:52:52.024Z–03:52:53.046Z UTC). Enforcer mapped `SERVICE_CATALOG_CATEGORY="سرویس عمومی"` → canonical `category="سرویس عمومی"`, and `SERVICE_CATALOG_CAR="مدل X7"` → canonical `car="مدل X7"`; it preserved explicit `related_product="قطعه مرتبط D2"`.
- **PASS — all 10 blueprint assertions.** Exactly one `service_catalog|required` task, no raw uppercase keys, no unsupported filters, no downstream nodes executed; last node was Enforce Configured Relation Filters.
- Official pre-execution snapshot: `backups/bale_crm_2_t249_preexecution_case_insensitive_target_prefix_2026-10-14.json`; pre-cleanup output/input evidence: `backups/bale_crm_2_t249_execution2561_precleanup_2026-10-14.json`; post-cleanup full snapshot: `backups/bale_crm_2_t249_execution2561_postcleanup_2026-10-14.json`. The separate exploratory run files are `backups/bale_crm_2_t249_related_probe_execution2560_precleanup_2026-10-14.json` and `backups/bale_crm_2_t249_related_probe_execution2560_postcleanup_2026-10-14.json`.
- **Cleanup PASS:** final live version `8a74984b-7325-45ec-9ab0-0aec92476c37`, updatedAt `2026-10-15T03:54:09.337Z`; 72 nodes / 90 connections; all node objects and connections exactly match the clean T249 baseline; workflow inactive/unpublished, zero triggers, TEMP nodes disabled, original TEMP code and routes restored, `If.main` order restored, Switch outputs 3 and 5 fail-closed, Response Guard outbound disconnected.

## Session detail — T-249 exploratory probe identity correction

Execution 2560 was completed with an input fixture still labeled `synthetic-t244`, so its output was retained as related evidence only. The exact T249 blueprint was subsequently staged and executed as 2561; the official fixture and all 10 expected assertions passed. Both runs' pre-cleanup evidence was captured, and the official run was cleaned back to the baseline.

---

## Latest checkpoint — T-248 PASS: NFKC full-width alias values collapse; cleanup verified (Execution 2559; 2026-10-14)

- Duplicate aliases were `Related_Product="قطعه یدکی Ｄ２"` (full-width D U+FF24 and 2 U+FF12) and canonical `related_product="قطعه یدکی D2"`. NFKC normalized the full-width compatibility characters to ASCII.
- **PASS — 13/13 assertions.** Enforcer produced exactly canonical `related_product`, `category`, `car` keys; preserved canonical D2/category/car values; collapsed the duplicate alias; and emitted no unsupported filters.
- Execution 2559 ran only TEMP Trigger/Input, Merge3 and Enforcer; no Planner/model/retrieval/integration executed.
- Pretest: `backups/bale_crm_2_t248_pretest_live_snapshot_2026-10-14.json`; pre-execution: `backups/bale_crm_2_t248_preexecution_nfkc_fullwidth_alias_2026-10-14.json`; pre-cleanup: `backups/bale_crm_2_t248_execution2559_precleanup_2026-10-14.json`.
- **Cleanup PASS:** live version `f9241767-8092-47a8-a445-49dc039d3dec`, updatedAt `2026-10-14T23:47:03.825Z`; inactive/unpublished, 72 nodes / 90 edges, exact node/connection parity with T-247 baseline, TEMP disabled/code/routes restored, Enforcer unchanged, fail-closed guards intact. Post-cleanup snapshot: `backups/bale_crm_2_t248_execution2559_postcleanup_2026-10-14.json`.


---

## Latest checkpoint — T-247 PASS: zero-width and repeated whitespace normalize equivalently; cleanup verified (Execution 2558; 2026-10-14)

- Duplicate alias values differed by a zero-width space and repeated spaces: `Related_Product="قطعه​ یدکی   D2"`, while canonical `related_product="قطعه یدکی D2"`. Enforcer normalized both to `قطعه یدکی d2`.
- **PASS — 13/13 assertions.** Execution succeeded; one required service task remained; canonical keys `related_product`, `category`, `car` and all values were preserved; raw-case aliases and unsupported keys were absent.
- Execution 2558 ran only TEMP Trigger/Input, Merge3 and Enforcer. No Planner/model/retrieval/integration ran.
- Pretest: `backups/bale_crm_2_t247_pretest_live_snapshot_2026-10-14.json`; pre-execution: `backups/bale_crm_2_t247_preexecution_zero_width_whitespace_2026-10-14.json`; pre-cleanup evidence: `backups/bale_crm_2_t247_execution2558_precleanup_2026-10-14.json`.
- **Cleanup PASS:** version `d2199fab-c524-4a3a-a125-72feb3c27ec3`, updatedAt `2026-10-14T23:41:57.248Z`; inactive/unpublished, 72 nodes / 90 edges, exact node/connection parity with T-246 baseline, TEMP disabled/code/routes restored, Enforcer unchanged, guards intact. Post-cleanup snapshot: `backups/bale_crm_2_t247_execution2558_postcleanup_2026-10-14.json`.


---

## Latest checkpoint — T-246 PASS: Unicode-equivalent alias values collapse; cleanup verified (Execution 2557; 2026-10-14)

- The duplicate alias values differed at one codepoint: `Related_Product="قطعه يدکی D2"` used Arabic Yeh U+064A, while canonical `related_product="قطعه یدکی D2"` used Persian Yeh U+06CC. Enforcer normalization mapped them to the same normalized value.
- **PASS — 13/13 assertions.** Execution succeeded; exactly one required service task remained; keys were exactly `related_product`, `category`, `car`; canonical Persian value `قطعه یدکی D2` and explicit category/car survived; raw-case aliases and unsupported keys were absent.
- Execution 2557 ran only TEMP Trigger/Input, Merge3 and Enforcer; no planner/model/retrieval/integration node ran.
- Pretest: `backups/bale_crm_2_t246_pretest_live_snapshot_2026-10-14.json`; pre-execution: `backups/bale_crm_2_t246_preexecution_unicode_alias_equivalence_2026-10-14.json`; pre-cleanup: `backups/bale_crm_2_t246_execution2557_precleanup_2026-10-14.json`.
- **Cleanup PASS:** version `1527061f-fd49-4ae4-bec7-b54ce67bd8a0`, updatedAt `2026-10-14T23:37:05.786Z`; inactive/unpublished, 72 nodes / 90 edges, exact node/connection parity with T-245 baseline, TEMP disabled/code/routes restored, Enforcer unchanged, guards intact. Post-cleanup snapshot: `backups/bale_crm_2_t246_execution2557_postcleanup_2026-10-14.json`.


---

## Latest checkpoint — T-245 PASS: conflicting case-insensitive aliases fail closed; cleanup verified (Execution 2556; 2026-10-14)

- The synthetic service task contained `Related_Product="قطعه مرتبط Z9"` and canonical `related_product="قطعه مرتبط D2"`. This was the single semantic fixture change from T-244.
- Execution 2556 stopped at Enforcer with the explicit error: `Conflicting values for domain 'service_catalog' filter alias 'related_product' after case-insensitive normalization.`
- **PASS — 6/6 fail-closed assertions.** Enforcer was reached; the conflict was explicitly identified; only TEMP Trigger/Input, Merge3 and Enforcer ran; no Planner, Task Generator, CRM, search, retrieval or integration node ran.
- Pretest snapshot: `backups/bale_crm_2_t245_pretest_live_snapshot_2026-10-14.json`; pre-execution snapshot: `backups/bale_crm_2_t245_preexecution_conflicting_aliases_2026-10-14.json`; raw error evidence: `backups/bale_crm_2_t245_execution2556_precleanup_2026-10-14.json`.
- **Cleanup PASS:** version `2f1d5039-100a-4398-8e21-24762c05e851`, updatedAt `2026-10-14T23:31:48.023Z`; inactive/unpublished, 72 nodes / 90 edges; exact node and connection parity against clean T-244 baseline, `If.main` order restored, both TEMP nodes disabled, original TEMP code/routes restored, Enforcer unchanged and guards intact. Post-cleanup snapshot: `backups/bale_crm_2_t245_execution2556_postcleanup_2026-10-14.json`.


---

## Latest checkpoint — T-244 PASS: case-insensitive filter alias canonicalization; cleanup verified (Execution 2555; 2026-10-14)

- The synthetic service task supplied `Related_Product="قطعه مرتبط D2"` and `related_product="قطعه مرتبط D2"` plus mixed-case `Category="سرویس صریح U4"` and `Car="مدل صریح V8"`.
- **PASS — 14/14 assertions.** Enforcer emitted exactly the canonical allowed keys `related_product`, `category`, `car`; preserved all explicit values; collapsed the duplicate related_product alias with equal normalized value; removed the raw-case variants; and emitted no unsupported keys.
- Execution 2555 succeeded (2026-10-14T23:24:23.830Z–23:24:24.409Z). Only TEMP Trigger, TEMP Input, Merge3, and Enforcer ran. No Planner/LLM, retrieval, CRM, search, or downstream integration node ran.
- Pretest snapshot: `backups/bale_crm_2_t244_pretest_live_snapshot_2026-10-14.json`; exact pre-execution snapshot: `backups/bale_crm_2_t244_preexecution_case_insensitive_alias_2026-10-14.json`; pre-cleanup output evidence: `backups/bale_crm_2_t244_execution2555_precleanup_2026-10-14.json`.
- **Cleanup PASS:** live version `f8f83667-013a-4493-a223-65afb1e741c9`, updatedAt `2026-10-14T23:25:35.363Z`; inactive/unpublished, zero triggers, 72 nodes / 90 edges. Node objects and connections match T-243 post-cleanup baseline exactly (including `If.main` order); TEMP nodes disabled, original code/routes restored, Enforcer code unchanged, fail-closed Switch outputs and Response Guard state preserved. Post-cleanup snapshot: `backups/bale_crm_2_t244_execution2555_postcleanup_2026-10-14.json`.


---

## Latest checkpoint — T-243 PASS: unsupported relation target fields excluded; cleanup complete (Execution 2554; 2026-10-14)

- The winning rule contained supported category/car aliases plus unsupported `service_catalog_unmapped="غیرمجاز Q8"`; two lower candidates were present.
- PASS 23/23. Enforcer preserved D2, emitted winner category/car only, and excluded both unsupported key and invented alias.
- Only TEMP, Planner/model, Merge3, Task Generator/model and Enforcer ran. Cleanup PASS at `014897f4-dc78-4bb4-83f8-83eada5b58b6`, 72 nodes / 90 edges, inactive/unpublished, exact baseline parity and TEMP disabled.
- Evidence: `backups/bale_crm_2_t243_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t243_preexecution_relation_alias_allowlist_2026-10-14.json`; `backups/bale_crm_2_t243_execution2554_precleanup_2026-10-14.json`; `backups/bale_crm_2_t243_execution2554_postcleanup_2026-10-14.json`.

---

## Latest checkpoint — T-242 PASS: highest-score relation candidate wins in full path; cleanup complete (Execution 2553; 2026-10-14)

- Three synthetic relation candidates targeted service_catalog: one source-name match plus a related_* signal, two related_* only candidates.
- PASS 22/22. Planner assigned one service_request; Task Generator preserved explicit D2; Enforcer chose winner category `سرویس برنده W1` and car `خودروی برنده C1`, with no lower-candidate leakage.
- Only TEMP, Planner/model, Merge3, Task Generator/model and Enforcer ran; no retrieval/integration.
- Cleanup PASS at `191121d1-8e01-4e81-8a0b-fb1d74f53d4d`, 72 nodes / 90 edges, inactive/unpublished, exact T-241 parity, TEMP disabled and original routes restored.
- Evidence: `backups/bale_crm_2_t242_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t242_preexecution_highest_score_relation_candidate_2026-10-14.json`; `backups/bale_crm_2_t242_execution2553_precleanup_2026-10-14.json`; `backups/bale_crm_2_t242_execution2553_postcleanup_2026-10-14.json`.

---

## Latest checkpoint — T-241 PASS: explicit filter precedence preserved in full path; cleanup complete (Execution 2552; 2026-10-14)

- User explicitly specified D2, category `سرویس صریح U4`, and car `مدل صریح V8`; two service-targeting relation rules supplied conflicting defaults.
- PASS 22/22. Planner returned one assigned service_request; Task Generator produced the three explicit values and Enforcer preserved them unchanged.
- Only TEMP Trigger/Input, Planner/model, Merge3, Task Generator/model and Enforcer ran; no retrieval/integration.
- Cleanup PASS at `63584417-0ab7-470e-a6ee-83fceab36303`, 72 nodes / 90 edges, inactive/unpublished, exact baseline parity, TEMP disabled and original paths restored.
- Evidence: `backups/bale_crm_2_t241_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t241_preexecution_explicit_filter_precedence_2026-10-14.json`; `backups/bale_crm_2_t241_execution2552_precleanup_2026-10-14.json`; `backups/bale_crm_2_t241_execution2552_postcleanup_2026-10-14.json`.

---

## Latest checkpoint — T-240 PASS: full-path no-relation-signal fail-closed behavior verified; cleanup complete (Execution 2551; 2026-10-14)

- Generic request had no product/relation signal, while a rule remained configured. Planner selected service|required, Task Generator returned empty filters, and Enforcer preserved `filters={}`. PASS 19/19.
- Only TEMP Trigger/Input, Planner/model, Merge3, Task Generator/model and Enforcer ran; no retrieval/integration.
- Cleanup PASS at `7b18855c-30ac-49a5-bb6e-1ec93b544d39`, 72 nodes / 90 edges, inactive/unpublished, exact baseline parity, TEMP disabled and routes restored.
- Evidence: `backups/bale_crm_2_t240_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t240_preexecution_full_path_no_relation_signal_2026-10-14.json`; `backups/bale_crm_2_t240_execution2551_precleanup_2026-10-14.json`; `backups/bale_crm_2_t240_execution2551_postcleanup_2026-10-14.json`.

---

## Latest checkpoint — T-239 PASS: full-path inverse partial-intersection behavior verified; cleanup complete (Execution 2550; 2026-10-14)

- Two tied synthetic rules targeted service_catalog, shared category `سرویس عمومی مشترک`, and conflicted on car (`مدل X7` vs `مدل Y9`). User explicitly asked only for a service related to D2.
- PASS 23/23 assertions. Planner returned one assigned service_request; Task Generator preserved D2 and selected no category/car; Enforcer emitted D2 + shared category and selected neither car.
- Only TEMP Trigger/Input, Planner/model, Merge3, Task Generator/model and Enforcer executed. No retrieval/integration ran.
- Cleanup PASS at `026b7e68-1ac5-4bed-b4bd-18a0f6e3f568`, 72 nodes / 90 edges, inactive/unpublished, exact T-238 baseline parity, TEMP disabled and original code/routes restored.
- Evidence: `backups/bale_crm_2_t239_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t239_preexecution_inverse_partial_relation_intersection_2026-10-14.json`; `backups/bale_crm_2_t239_execution2550_precleanup_2026-10-14.json`; `backups/bale_crm_2_t239_execution2550_postcleanup_2026-10-14.json`.

---

## Latest checkpoint — T-238 PASS: full Planner → Task Generator → Enforcer tie-intersection regression; cleanup verified (Execution 2549; 2026-10-14)

- Reused T-237's two synthetic relation rules targeting `service_catalog`: both had non-empty related_* relevance signals and shared `car="مدل X7"`; only the asset-origin rule supplied `category="سرویس عمومی A"`. User request was explicitly only for service related to `قطعه مرتبط D2`.
- **PASS — 20/20 assertions.** Planner emitted `service_catalog|required` and one assigned `service_request`; Task Generator emitted exactly one service task, preserved explicit `related_product="قطعه مرتبط D2"`, and did not invent category. Enforcer added shared `car="مدل X7"` and omitted one-sided category.
- Execution 2549 succeeded (2026-10-14T21:53:47.083Z–21:53:52.059Z). Executed only TEMP Trigger/Input, Groq Chat Model1, Planner Agent, Merge3, Groq Chat Model2, Task Generator Agent and Enforcer. Enforcer output was terminal; no retrieval/integration ran.
- Pretest snapshot: `backups/bale_crm_2_t238_pretest_live_snapshot_2026-10-14.json`; pre-execution snapshot: `backups/bale_crm_2_t238_preexecution_full_path_partial_relation_intersection_2026-10-14.json`; pre-cleanup evidence: `backups/bale_crm_2_t238_execution2549_precleanup_2026-10-14.json`.
- **Cleanup PASS:** final live version `02435a71-68ac-4b42-9856-a41a6a2ac4b5`, updatedAt `2026-10-14T21:55:55.580Z`, inactive/unpublished, zero triggers, 72 nodes / 90 edges, full node/connection parity with T-237 post-cleanup baseline including exact If.main order, TEMP disabled/original code/routes restored, Enforcer→Merge4 restored, fail-closed Switch outputs intact and Response Guard output disconnected. Post-cleanup snapshot: `backups/bale_crm_2_t238_execution2549_postcleanup_2026-10-14.json`.

---

## Latest checkpoint — T-237 PASS: only constraints common to tied candidates are emitted; cleanup verified (Execution 2548; 2026-10-14)

- The synthetic service task had explicit `related_product="قطعه مرتبط D2"`. Two best relation candidates shared car `مدل X7` but only one had category `سرویس عمومی A`.
- PASS 17/17 assertions. Enforcer preserved D2, added the shared car and did not apply the one-sided category. Only TEMP Trigger/Input, Merge3 and Enforcer executed.
- Cleanup PASS at `2c160f01-7b3d-4e57-9b0e-64099705ba64`, 72 nodes / 90 connections, inactive/unpublished, full node/connection parity and TEMP disabled.
- Evidence: `backups/bale_crm_2_t237_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t237_preexecution_partial_relation_intersection_2026-10-14.json`; `backups/bale_crm_2_t237_execution2548_precleanup_2026-10-14.json`; `backups/bale_crm_2_t237_execution2548_postcleanup_2026-10-14.json`.

---
## Latest checkpoint — T-236 PASS: no relation signal means no relation defaults are injected; cleanup verified (Execution 2547; 2026-10-14)

- The synthetic request was generic and its sole required `service_catalog` task had `mission="Find a generic service record."` and `filters={}`. A relation rule was configured, but none of its source/default/target values appeared in User_Message or mission, and the task had no explicit non-empty mapped `related_*` filter.
- **PASS — 16/16 assertions.** Enforcer returned valid JSON with the same one required service task, empty `optional_domains`, unchanged mission and `filters={}`. It did not inject category, car, or related_product from a merely configured rule.
- Execution 2547 succeeded (2026-10-14T21:33:41.465Z–21:33:41.641Z). Only TEMP Trigger/Input, Merge3 and Enforcer ran; no Planner, Task Generator, retrieval or integration node ran.
- A transient n8n MCP connection failure delayed the run. After reconnection, live workflow and execution history were reread; Execution 2547 was confirmed and not repeated.
- **Cleanup PASS:** final version `394faf87-55dd-4a33-b5db-17d47dc3dc94`, updatedAt `2026-10-14T21:35:50.806Z`; inactive/unpublished, 72 nodes / 90 edges, exact node/connection parity with T-235 post-cleanup baseline, TEMP disabled, original code/routes restored, Enforcer patch retained.
- Evidence: `backups/bale_crm_2_t236_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t236_preexecution_no_relation_signal_2026-10-14.json`; `backups/bale_crm_2_t236_execution2547_precleanup_2026-10-14.json`; `backups/bale_crm_2_t236_execution2547_postcleanup_2026-10-14.json`.


---

## Prior checkpoint — T-235 PASS: highest-score relation candidate wins over lower ties; cleanup verified (Execution 2546; 2026-10-14)

- Three synthetic rules targeted `service_catalog`. The winning source-name match scored +5 plus the related_* relevance signal +3; two lower candidates scored 3 each. Enforcer applied only the winner's category `سرویس ویژه A` and car `مدل منتخب M1`, preserving explicit D2. PASS 17/17.
- Cleanup PASS at `67aa3151-6047-4a7b-85cf-5055b57030a4`: inactive/unpublished, 72 nodes / 90 edges, exact baseline parity, TEMP disabled and routes/code restored.
- Evidence: `backups/bale_crm_2_t235_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t235_preexecution_candidate_score_precedence_2026-10-14.json`; `backups/bale_crm_2_t235_execution2546_precleanup_2026-10-14.json`; `backups/bale_crm_2_t235_execution2546_postcleanup_2026-10-14.json`.


---

## Latest checkpoint — T-236 BLOCKED: MCP connection failed before execution could be confirmed (2026-10-14)

- The no-relation-signal test fixture and terminal Enforcer-only TEMP path were staged and a full pre-execution snapshot was saved: `backups/bale_crm_2_t236_preexecution_no_relation_signal_2026-10-14.json`.
- Last verified pre-execution state: live version `5c8fdbfe-4915-4cb8-8ee0-6c2edd0c349b`, 72 nodes / 86 test-staged connections, inactive/unpublished. Both TEMP nodes were enabled; TEMP input was connected to Merge3 inputs 0 and 1; Merge3 → Enforcer; Enforcer output terminal. Planner, Task Generator and integrations were bypassed.
- A manual execution request returned `UNAVAILABLE: McpServerError: Connection failed` and did not return an execution ID. Subsequent `get_workflow_details`, `search_executions`, and `search_workflows` calls failed with the same connection error. Therefore Execution 2547 status is **unconfirmed**; no test PASS/FAIL result or post-attempt cleanup is claimed.
- Recovery record: `backups/bale_crm_2_t236_blocked_mcp_connection_2026-10-14.json`.
- **Required next action:** when n8n MCP reconnects, read the live workflow and search recent executions first. If 2547 exists, inspect it rather than repeating. Restore exact T-235 post-cleanup routes, original TEMP code and disabled TEMP states, then verify 72 nodes / 90 connections, node/connection parity, inactive/unpublished and save a post-cleanup snapshot. Do not stage or execute another test before this reconciliation.


---

## Latest checkpoint — T-233 PASS: tied relation rules add only shared constraints; cleanup verified (Execution 2544; 2026-10-14)

- T-233 used the existing Enforcer directly, bypassing Planner/Task Generator. The synthetic service task had only `related_product="قطعه مرتبط D2"`. Two configured relation rules both targeted `service_catalog`; both scored 3 via explicit non-empty related_* target filter presence.
- Rule A: shared category `سرویس عمومی`, car `مدل X7`; Rule B: same category, conflicting car `مدل Y9`. The tie logic added only the common category, kept explicit related_product D2, and did not choose either conflicting car.
- **PASS — 16/16 assertions.** Valid JSON, one required service task, empty optional_domains, allowed fields, exact shared/conflicting constraints, and test isolation all passed. Execution 2544 ran only TEMP Trigger/Input, Merge3, and Enforcer (2026-10-14T21:01:26.160Z–21:01:26.782Z); no model, retrieval or integration node ran.
- **Cleanup PASS:** live version `ec025ffe-fd43-4c9e-8db7-464e2bda5d1a`, updatedAt `2026-10-14T21:06:49.457Z`; inactive/unpublished, 72 nodes / 90 edges, exact node/connection parity with T-232 post-cleanup baseline, If.main order exact, both TEMP nodes disabled, original code/routes restored. Enforcer patch retained; no code change in T-233.
- Evidence: `backups/bale_crm_2_t233_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t233_preexecution_relation_candidate_tie_2026-10-14.json`; `backups/bale_crm_2_t233_execution2544_precleanup_2026-10-14.json`; `backups/bale_crm_2_t233_execution2544_postcleanup_2026-10-14.json`.


---

## Latest checkpoint — T-231 PASS: Enforcer now restores relation-derived category/car when related_product explicitly overrides its default (Execution 2542; 2026-10-14)

- T-230 isolated the existing `Enforce Configured Relation Filters` with an incomplete synthetic service task containing only `related_product="قطعه مرتبط D2"`. The relation rule supplied category `سرویس عمومی`, car `مدل X7`, and conflicting product default `کالای نمونه C1`. Enforcer selected no candidate and left category/car missing; **9/9 diagnostic assertions correctly confirmed the defect**.
- Root cause in current code: candidate scoring required relation-rule values to already occur in normalized message/mission/filters. With explicit related_product D2 overriding default C1 and source name C1 absent, this provided no match. Additionally, category score required `service_catalog_category` to start with the **source** domain `asset_catalog_`, although it is target-prefixed `service_catalog_`; car had no score branch.
- T-231 changed only `Enforce Configured Relation Filters.parameters.jsCode`: a mapped non-empty `related_*` target filter now signals a relevant relation even when its explicit value differs from the configured default; target-prefixed constraints now use the target domain for scoring. Planner, Task Generator, model, mappings, source config and graph were not changed.
- **PASS — 10/10 assertions** on the exact same incomplete T-230 task. Enforcer added `category="سرویس عمومی"` and `car="مدل X7"`, preserved explicit `related_product="قطعه مرتبط D2"`, emitted valid JSON with one required service task and empty optional_domains. Only TEMP Trigger/Input, Merge3 and Enforcer ran; no model, retrieval or integration node ran.
- Cleanup PASS at live version `41e1c07f-a216-4329-ac61-36f2f5b8400e`, updatedAt `2026-10-14T20:35:29.544Z`: inactive/unpublished, 72 nodes / 90 connections; every other node/config and all connections exactly match the clean T-230 baseline. TEMP nodes disabled, original code/routes restored, fail-closed Switch outputs intact, Response Guard remains disconnected as baseline. The approved Enforcer code change is retained.
- Evidence: `backups/bale_crm_2_t230_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t230_preexecution_enforcer_missing_filters_2026-10-14.json`; `backups/bale_crm_2_t230_execution2541_precleanup_2026-10-14.json`; `backups/bale_crm_2_t230_execution2541_postcleanup_2026-10-14.json`; `backups/bale_crm_2_t231_pretest_enforcer_candidate_selection_2026-10-14.json`; `backups/bale_crm_2_t231_postpatch_preexecution_snapshot_2026-10-14.json`; `backups/bale_crm_2_t231_preexecution_enforcer_fix_verification_2026-10-14.json`; `backups/bale_crm_2_t231_execution2542_precleanup_2026-10-14.json`; `backups/bale_crm_2_t231_execution2542_postcleanup_2026-10-14.json`.


---

## Prior checkpoint — T-230 FAIL: Enforcer candidate selection skipped mapped relation constraints; cleanup verified (Execution 2541; 2026-10-14)

- Passed an incomplete synthetic Task Generator output directly through Merge3 to the existing Enforcer, with both model agents and downstream integrations bypassed.
- Enforcer returned the input unchanged: explicit `related_product="قطعه مرتبط D2"` was preserved, but configured category `سرویس عمومی` and car `مدل X7` remained absent despite allowed aliases in `service_catalog`.
- **9/9 assertions confirmed the reproduced defect.** Rule-score analysis showed that explicit related_product D2 conflicted with rule default C1, the source-name default C1 was absent, and the category-prefix check incorrectly used sourceDomain. Evidence: `backups/bale_crm_2_t230_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t230_preexecution_enforcer_missing_filters_2026-10-14.json`; `backups/bale_crm_2_t230_execution2541_precleanup_2026-10-14.json`; `backups/bale_crm_2_t230_execution2541_postcleanup_2026-10-14.json`.
- Cleanup PASS at `ffd61871-b164-4c67-9865-a8bbe6298343`, inactive/unpublished, 72 nodes / 90 edges, exact node/connection parity, TEMP disabled and original routes restored.


---

## Prior checkpoint — T-229 inconclusive full path: Enforcer not exercised against missing filters; cleanup verified (Execution 2540; 2026-10-14)

- Full synthetic path TEMP → Planner → Merge3 → Task Generator → Enforcer ran, with Enforcer output terminal. Task Generator itself already included category `سرویس عمومی`, car `مدل X7` and explicit related_product D2; Enforcer preserved them.
- Because category/car were already present at Enforcer input, this run did not establish whether Enforcer can restore missing fields. Code inspection still identified the candidate-score defect later reproduced in T-230.
- Cleanup PASS at version `f3fa62f6-edca-4484-bcf3-182debca97b6`, inactive/unpublished, 72 nodes / 90 edges, exact baseline node/connection parity and TEMP disabled.
- Evidence: `backups/bale_crm_2_t229_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t229_current_live_pretest_before_route_staging_2026-10-14.json`; `backups/bale_crm_2_t229_preexecution_enforcer_full_path_2026-10-14.json`; `backups/bale_crm_2_t229_execution2540_precleanup_2026-10-14.json`; `backups/bale_crm_2_t229_execution2540_postcleanup_2026-10-14.json`.


---

## Latest checkpoint — T-228 partial pass: Task Generator independently omits mapped relation category/car; cleanup verified (Execution 2539; 2026-10-14)

- T-228 passed the same service-only payload directly from TEMP input to Task Generator, bypassing Planner and Merge3. The input explicitly contained `request_kind="service_request"`, selected `service_catalog|required`, relation rule category `سرویس عمومی`, car `مدل X7`, and related_product default `کالای نمونه C1`; the current message explicitly requested `قطعه مرتبط D2`.
- **12/14 assertions passed.** Task Generator emitted exactly one required service task, preserved explicit related_product and empty optional_domains, but omitted both `category="سرویس عمومی"` and `car="مدل X7"`. The actual model input contained both values and the mappings, so this omission reproduces without Planner or Merge3 in the executed path.
- Execution 2539 succeeded (2026-10-14T19:48:05.978Z–19:48:09.044Z). Only TEMP Trigger/Input, Groq Chat Model2 and Task Generator Agent ran; no Planner, Merge3, enforcement, retrieval or integration node ran.
- Cleanup PASS at version `51e96e7f-7590-4048-95ef-b202664e4946`, updatedAt `2026-10-14T19:49:02.831Z`: inactive/unpublished, 72 nodes / 90 edges, exact graph/config parity with T-227 baseline, both TEMP nodes disabled, original input code/routes and Task Generator route restored.
- Evidence: `backups/bale_crm_2_t228_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t228_preexecution_task_generator_relation_filter_isolation_2026-10-14.json`; `backups/bale_crm_2_t228_execution2539_precleanup_2026-10-14.json`; `backups/bale_crm_2_t228_execution2539_postcleanup_2026-10-14.json`.


---

## Latest checkpoint — T-227 partial pass: request kind fixed; relation-derived filters inconsistently omitted; cleanup verified (Execution 2538; 2026-10-14)

- T-227 changed only Planner `parameters.options.systemMessage` (4128 → 5090 chars) to define request_kind by user intent rather than storage domain. The same service-only synthetic message and relation config from T-226 were reused; Task Generator prompt/model and mappings/config were unchanged.
- Planner now correctly returned `required_domains=["service_catalog"]`, `optional_domains=[]`, and one assigned `service_request` owned by `service_catalog`.
- **Partial pass: 17/19 assertions.** Task Generator emitted exactly one required service task with explicit `related_product="قطعه مرتبط D2"`, no asset/policy task and empty optional_domains. However, it omitted `category="سرویس عمومی"` and `car="مدل X7"` even though both were present in the actual model input's relation rule and field mappings.
- Execution 2538 succeeded (2026-10-14T19:39:32.460Z–19:39:38.210Z). Only TEMP Trigger/Input, Planner model/agent, Merge3, Task Generator model/agent ran; no downstream retrieval/integration ran.
- Cleanup PASS at version `eed063ef-9cff-44de-ad37-f5fef2dbe02a`: inactive/unpublished, 72 nodes / 90 edges, exact graph parity with T-226 clean baseline except the approved Planner systemMessage delta, TEMP disabled and original routes/code restored.
- Evidence: `backups/bale_crm_2_t227_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t227_preexecution_planner_request_kind_2026-10-14.json`; `backups/bale_crm_2_t227_execution2538_precleanup_2026-10-14.json`; `backups/bale_crm_2_t227_execution2538_postcleanup_2026-10-14.json`.


---

## Prior checkpoint — T-226 partial pass: service-only domain selection correct; request_kind misclassified; cleanup verified (Execution 2537; 2026-10-14)

- Service-only request with product mentioned solely as `related_product` produced `required_domains=["service_catalog"]`, `optional_domains=[]`, and exactly one required service task; no asset or policy task was created. Explicit related_product, relation category and car were correct.
- **18/19 assertions passed.** Planner incorrectly labeled the service assignment `request_kind="record_request"` instead of `service_request`; this motivated the single Planner prompt clarification in T-227.
- Cleanup PASS at version `ee973158-2472-4da8-9fbd-38c8c0f7f6f7`, inactive/unpublished, 72 nodes / 90 edges, exact node/connection parity and TEMP routes restored.
- Evidence: `backups/bale_crm_2_t226_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t226_preexecution_service_only_relation_constraint_2026-10-14.json`; `backups/bale_crm_2_t226_execution2537_precleanup_2026-10-14.json`; `backups/bale_crm_2_t226_execution2537_postcleanup_2026-10-14.json`.


---

## Latest checkpoint — T-225 PASS: unsupported request fails closed; cleanup verified (Execution 2536; 2026-10-14)

- Generic synthetic request contained a supported primary asset, a separate supported policy and unsupported record type `رویداد رهگیری محموله R9`.
- Planner returned correct owner assignments for supported records and `owner_domain=null`, `assignment_status="unresolved"` for the unsupported record. Task Generator emitted only two supported tasks; the unsupported record appeared in no mission/filter.
- **PASS — 16/16 assertions.** Correct assignments, null/unresolved handling, no invented owner, task roles, optional_domains, exact asset/policy Name filters and terminal Task Generator output.
- Execution 2536 succeeded (2026-10-14T19:19:12.993Z–19:19:18.144Z). Only TEMP Trigger/Input, Planner model/agent, Merge3 and Task Generator model/agent ran; no retrieval/integration node executed.
- Cleanup PASS at live version `0cabe13f-cc3b-4bb6-8cd1-fc9c45922da1`, updatedAt `2026-10-14T19:27:27.267Z`: inactive/unpublished, 72 nodes / 90 edges, all node objects/connections match T-224 clean baseline, both TEMP nodes disabled, original TEMP code/routes and original If connection order restored, fail-closed Switch outputs intact.
- Evidence: `backups/bale_crm_2_t225_execution2536_precleanup_2026-10-14.json`; `backups/bale_crm_2_t225_execution2536_cleanup_recovery_precleanup_2026-10-14.json`; `backups/bale_crm_2_t225_execution2536_postcleanup_2026-10-14.json`.


---

## T-224 — PASS: generic Planner ownership/role regression; cleanup verified (Execution 2535; 2026-10-14)

- Used a generic synthetic message with primary record `کالای نمونه C1`, optional service related to `قطعه مرتبط D2`, and optional policy `بازگشت نمونه R1`; relation default `related_product="کالای نمونه C1"` conflicted with the explicit request.
- Actual Planner returned `required_domains=["asset_catalog"]`, `optional_domains=["service_catalog","policy_catalog"]`, with three correct assignments. This used the validated T-223 role/assignment prompt; Planner projection still omitted domain_configs and field_mappings.
- **PASS — 18/18 assertions.** Exactly three tasks with correct roles; asset `Name="کالای نمونه C1"`; service `related_product="قطعه مرتبط D2"`, `category="سرویس عمومی"`, `car="مدل X7"`; policy `Name="سیاست بازگشت نمونه R1"`; correct optional_domains and no cross-domain leakage.
- Execution 2535 succeeded (2026-10-14T19:11:34.846Z–19:11:41.341Z). Only TEMP Trigger/Input, Groq Chat Model1, Planner Agent, Merge3, Groq Chat Model2 and Task Generator Agent ran; no retrieval/integration node ran.
- **Cleanup PASS:** final version `b129aaf1-4acc-454a-9b34-2c06e8838a33`, updatedAt `2026-10-14T19:13:13.605Z`, inactive/unpublished, 72 nodes / 90 edges, exact graph/config parity with T-223 baseline, TEMP disabled, original code/routes and If connection order restored. Approved Planner systemMessage remains; Task Generator/model unchanged.
- Evidence: `backups/bale_crm_2_t224_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t224_preexecution_generic_regression_2026-10-14.json`; `backups/bale_crm_2_t224_execution2535_precleanup_2026-10-14.json`; `backups/bale_crm_2_t224_execution2535_postcleanup_2026-10-14.json`.


---

## T-223 — PASS: Planner role split corrected; request ownership and task contract both correct; cleanup verified (Execution 2534; 2026-10-14)

- Starting from clean T-222 baseline, changed only `Planner Agent.parameters.options.systemMessage`: retained the tested `request_assignments` output contract and added `MAIN ACTION VS ANCILLARY DOMAIN ROLES (STRICT)`.
- Actual Planner input included both assignment and role rules and the exact synthetic request. Planner emitted `required_domains=["asset_catalog"]`, `optional_domains=["service_catalog","policy_catalog"]`, with correct assignments for motor oil → asset, separate service → service, design office A4 → asset, and warranty policy → policy.
- **PASS — 15/15 assertions.** Task Generator received the actual Planner output via Merge3 and produced exactly three tasks: asset|required with oil + design office A4, service|optional with `related_product="فیلتر هوا"`, `category="تعویض و سرویس"`, `car="پژو 206"`, policy|optional with `Name="سیاست ضمانت"`. `optional_domains=["service_catalog","policy_catalog"]` was correct; output stayed terminal.
- Execution 2534 succeeded (2026-10-14T19:04:43.995Z–19:04:52.468Z). Only TEMP Trigger, TEMP Input, Groq Chat Model1, Planner Agent, Merge3, Groq Chat Model2 and Task Generator Agent executed.
- **Cleanup PASS:** final live version `ba811aa0-8eda-4119-89bd-0bca369e733a`, updatedAt `2026-10-14T19:06:22.622Z`, inactive/unpublished, 72 nodes / 90 edges, exact node/config/connection parity with the post-prompt test baseline, both TEMP nodes disabled, original TEMP code/routes restored, Switch fail-closed routes and Response Guard state preserved. The validated Planner systemMessage change is retained; Task Generator/model unchanged.
- Evidence: `backups/bale_crm_2_t223_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t223_postprompt_pretest_snapshot_2026-10-14.json`; `backups/bale_crm_2_t223_preexecution_role_classification_2026-10-14.json`; `backups/bale_crm_2_t223_execution2534_precleanup_2026-10-14.json`; `backups/bale_crm_2_t223_execution2534_postcleanup_2026-10-14.json`.


---

## T-222 — real Planner handoff produced correct owner assignments; domain-role contract mismatch; cleanup verified (Execution 2533; 2026-10-14)

- T-222 changed only the existing Planner Agent `parameters.options.systemMessage` (1982 → 2767 chars) to add `request_assignments`. Actual end-to-end synthetic route: TEMP Input → Planner Agent and Merge3 input 0; Planner Agent output → Merge3 input 1; Merge3 → unchanged Task Generator. Execution 2533 succeeded; no external retrieval/integration ran.
- Actual Planner input included the exact synthetic user message and available domain names, but no `domain_configs` or `field_mappings` in the projected JSON.
- Planner emitted four correct assignment entries: motor oil → `asset_catalog`; related service → `service_catalog`; design office A4 → `asset_catalog`; warranty policy → `policy_catalog`. Merge3 passed `request_assignments` to Task Generator; missions/filters were correctly separated: asset mission had oil + A4; policy mission had only warranty with `Name="سیاست ضمانت"`; service filters were correct.
- **Partial pass (13/17 assertions):** assignment handoff and mission/filter assertions passed, but Planner selected all three domains as `required_domains`, returned `optional_domains=[]`, and Task Generator consequently marked service and policy tasks required instead of optional. Remaining issue is domain-role classification, not request ownership.
- Cleanup PASS at version `a87a5111-9433-4bac-a7aa-4ffb7d4e90b5`, updatedAt `2026-10-14T18:57:35.998Z`: inactive/unpublished, 72 nodes / 90 edges, complete node/connection parity with T-221 baseline, TEMP disabled and original code/routes restored, Planner prompt restored to pre-T-222 form and Task Generator prompt/model unchanged.
- Evidence: `backups/bale_crm_2_t222_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t222_preexecution_planner_assignments_2026-10-14.json`; `backups/bale_crm_2_t222_preexecution_planner_task_handoff_2026-10-14.json`; `backups/bale_crm_2_t222_execution2533_precleanup_2026-10-14.json`; `backups/bale_crm_2_t222_execution2533_postcleanup_2026-10-14.json`.


---

## Latest checkpoint — T-221 PASS: structured request-owner handoff resolves the leak; cleanup verified (Execution 2532; 2026-10-14)

- With the T-219 Task Generator systemMessage and model unchanged, T-221 added only a synthetic `request_assignments` array to the fixture's Planner output. Relation default `related_product="فیلتر هوا"` already matched the explicit request, holding T-220's variable constant.
- The actual Task Generator model input included explicit owner assignments: motor oil → `asset_catalog`, design office A4 → `asset_catalog`, warranty policy → `policy_catalog`, separate related service → `service_catalog`. The existing projection carried the extra key into `planner_output`.
- **PASS — 14/14 assertions.** The asset mission covered motor oil and design office A4; policy mission was warranty-only with `filters.Name="سیاست ضمانت"`; service filters were `related_product="فیلتر هوا"`, `category="تعویض و سرویس"`, `car="پژو 206"`; three tasks, roles, optional_domains, filter isolation and terminal output were correct.
- Execution 2532 succeeded (2026-10-14T18:41:11.344Z–18:41:15.899Z). Only TEMP Trigger, TEMP Input, Groq Chat Model2 and Task Generator Agent ran. No retrieval or integration node executed.
- **Cleanup PASS:** live version `df21d1fb-d03e-47b0-87a8-91311c674b4e`, updatedAt `2026-10-14T18:42:01.794Z`; inactive/unpublished, 72 nodes / 90 edges, all node objects and connections exactly match T-220 baseline, both TEMP nodes disabled and original code/routes restored. Task Generator prompt and model unchanged.
- Evidence: `backups/bale_crm_2_t221_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t221_preexecution_structured_owner_handoff_2026-10-14.json`; `backups/bale_crm_2_t221_execution2532_precleanup_2026-10-14.json`; `backups/bale_crm_2_t221_execution2532_postcleanup_2026-10-14.json`.

## Next checkpoint — T-222 Planner handoff experiment blocked before edits

The live Planner currently outputs only `planner_status`, `required_domains`, and `optional_domains`; its input projection provides the current message, compact business summary and `available_domains`, but not domain_configs or field_mappings. A T-222 attempt to change the existing Planner Agent systemMessage was blocked by tool safety checks before any workflow mutation. A fresh live read confirmed the workflow remains at version `df21d1fb-d03e-47b0-87a8-91311c674b4e`, with 72/90, inactive/unpublished and TEMP nodes disabled. Execution 2533 was not started. Pretest snapshot: `backups/bale_crm_2_t222_pretest_live_snapshot_2026-10-14.json`.

---

## Prior checkpoint — T-220 relation-conflict ablation did not fix leakage; cleanup verified (Execution 2531; 2026-10-14)

- T-220 changed only the synthetic relation-rule default `related_product` from `روغن موتور` to the explicitly requested `فیلتر هوا`; User_Message, task roles, T-219 systemMessage, model, mappings and graph logic remained unchanged.
- Execution 2531 received the non-conflicting relation value but still moved `دفتر طراحی A4` into the policy mission and omitted `Name="سیاست ضمانت"`. Classification: `PARTIAL_PASS_RELATION_CONFLICT_NOT_SUFFICIENT_TO_EXPLAIN_DOMAIN_LEAKAGE` (10/14 assertions).
- Cleanup PASS at version `b72fc865-ff16-4433-95eb-1e2a9e29b572`: 72 nodes / 90 edges, inactive/unpublished, exact node/connection parity with T-219 baseline, TEMP nodes disabled and original code/routes restored.
- Evidence: `backups/bale_crm_2_t220_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t220_preexecution_relation_conflict_ablation_2026-10-14.json`; `backups/bale_crm_2_t220_execution2531_precleanup_2026-10-14.json`; `backups/bale_crm_2_t220_execution2531_postcleanup_2026-10-14.json`.


---

## T-219 — request inventory rule did not resolve mission leakage; cleanup verified (Execution 2530; 2026-10-14)

- T-219 started from verified T-218 post-cleanup baseline version `91bf14eb-6622-428f-9f2d-2017065b5875`, 72 nodes / 90 edges, inactive/unpublished. No T-219 execution existed before the test. Full pre-test snapshot: `backups/bale_crm_2_t219_pretest_live_snapshot_2026-10-14.json`.
- One systemMessage-only change added `REQUEST INVENTORY BEFORE TASK COMPOSITION (STRICT)` (prompt length 4846 → 6820 chars). Existing TEMP harness was reused; source configs, field mappings, relation rule, model `openai/gpt-oss-120b`, temperature 0.1, task prompt projection and graph were otherwise unchanged.
- Execution 2530 succeeded (2026-10-14T18:32:01.558Z–18:32:06.208Z). Actual model input included both request-assignment rules, the exact synthetic message, all three domains/roles, field mappings and relation rule. Only TEMP Trigger, TEMP Input, Groq Chat Model2 and Task Generator Agent executed; Task Generator output was terminal and no retrieval/integration ran.
- **Partial pass (10/14 assertions):** valid JSON, exactly three tasks, roles/order, optional_domains, service `related_product="فیلتر هوا"`, category `تعویض و سرویس`, car `پژو 206`, oil asset request and no service-only filter leakage passed.
- **Domain assignment still failed:** `دفتر طراحی A4` was omitted from the asset mission and combined with `سیاست ضمانت` in the policy mission; policy `filters.Name="سیاست ضمانت"` was absent. Classification `PARTIAL_PASS_WITH_REPEATED_ASSET_TO_POLICY_MISSION_LEAKAGE`. The inventory rule reached the model but did not change this defect.
- Evidence: `backups/bale_crm_2_t219_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t219_preexecution_request_inventory_2026-10-14.json`; `backups/bale_crm_2_t219_execution2530_precleanup_2026-10-14.json`; `backups/bale_crm_2_t219_execution2530_postcleanup_2026-10-14.json`.
- **Cleanup PASS:** final version `65f9da6b-0edb-4f32-9577-0e24cd807ffb`, updatedAt `2026-10-14T18:33:10.950Z`; inactive/unpublished, zero triggers, 72 nodes / 90 edges, exact node/connection parity with T-218 post-cleanup except the approved Task Generator systemMessage delta. Both TEMP nodes disabled, original input code/routes restored, model/source projection untouched, fail-closed Switch outputs preserved, Response Guard outgoing edge still absent as in baseline.

---

## T-218 — request-to-domain assignment rule present; regression remains partial; cleanup verified (Execution 2529; 2026-10-14)

- Before any T-218 fixture change, live version `522f1fa4-1c34-403c-b98f-049d18e9bfd3` differed from clean T-217 baseline only at `Task Generator Agent.parameters.options.systemMessage`: 3852 → 4846 characters. The exact `REQUEST-TO-DOMAIN ASSIGNMENT (STRICT)` rule was already present, so it was not re-applied. All other node objects/parameters and all 90 connections matched baseline.
- Saved the full pre-test live snapshot: `backups/bale_crm_2_t218_pretest_live_snapshot_2026-10-14.json`.
- Execution 2529 succeeded in manual mode (2026-10-14T18:20:28.799Z–18:20:34.545Z). Actual Groq input included the strict rule, exact synthetic User_Message, selected domains and roles, all three data-source/domain configs, field mappings and relation rule. Model `openai/gpt-oss-120b`, temperature 0.1. Executed path was TEMP Trigger → TEMP Input → Groq Chat Model2 / Task Generator Agent; the last executed node was Task Generator Agent. No retrieval/integration downstream node ran.
- Filter/contract assertions passed: explicit service `related_product="فیلتر هوا"` won against default `روغن موتور`; `category="تعویض و سرویس"` and `car="پژو 206"` were retained; exactly three valid tasks, correct ordered roles, `optional_domains=["service_catalog","policy_catalog"]`, and no service-only filters leaked into asset/policy.
- **Domain-assignment assertions failed:** asset mission covered motor oil but omitted `دفتر طراحی A4`; policy mission included both design office A4 and warranty; policy `filters.Name` was absent instead of `سیاست ضمانت`. Classification: `PARTIAL_PASS_WITH_REPRODUCED_ASSET_TO_POLICY_MISSION_LEAKAGE`. Rule receipt is confirmed, so this is not a missing-prompt-input failure.
- Pre-execution fixture snapshot: `backups/bale_crm_2_t218_preexecution_request_domain_assignment_2026-10-14.json`; pre-cleanup execution/output evidence: `backups/bale_crm_2_t218_execution2529_precleanup_2026-10-14.json`.
- **Cleanup PASS:** live version `91bf14eb-6622-428f-9f2d-2017065b5875`, updated `2026-10-14T18:22:36.715Z`; inactive/unpublished, zero triggers, 72 nodes / 90 connections, node and connection parity with clean baseline except the approved Task Generator systemMessage delta. Both TEMP nodes disabled, original TEMP code and both original routes restored, Switch outputs 3 and 5 fail-closed to Unsupported Domain Lookup, Response Guard output remains disconnected as in baseline, model/source projection preserved. Post-cleanup snapshot: `backups/bale_crm_2_t218_execution2529_postcleanup_2026-10-14.json`.

---

## T-217 — exact repeat of T-216 reproduced asset-to-policy mission leakage; cleanup verified (Execution 2528; 2026-10-14)

- Fresh baseline matched T-216 post-cleanup exactly: 72 node objects / 90 graph edges, inactive/unpublished. Snapshot: `backups/bale_crm_2_t217_pretest_clean_baseline_2026-10-14.json`.
- Reused exact T-216 User_Message, planner roles, source/config, field mappings, relation rule and unchanged prompt/model. Pre-execution readback: `backups/bale_crm_2_t217_preexecution_exact_repeat_2026-10-14.json`.
- **Execution 2528 succeeded** 2026-10-14T16:23:11.442Z–16:23:15.958Z. Actual model input retained the conflicting relation default `related_product="روغن موتور"`. Output correctly selected `related_product="فیلتر هوا"`, retained category `تعویض و سرویس` and car `پژو 206`, and returned three roles with `optional_domains=["service_catalog","policy_catalog"]`.
- **Repeated semantic failure:** asset mission only covered motor oil; policy mission contained design office A4 plus warranty; policy Name filter was missing. This exactly repeated T-216's output issue. Classification `PARTIAL_PASS_WITH_REPRODUCED_ASSET_TO_POLICY_MISSION_LEAKAGE`; no prompt/model change in T-217.
- Pre-cleanup output: `backups/bale_crm_2_t217_execution2528_precleanup_2026-10-14.json`.
- **Cleanup/readback PASS:** final version `14cf6f4b-c70b-485a-9329-8e7abc3985e1`, updatedAt 2026-10-14T16:24:21.463Z, inactive/unpublished, zero triggers, 72 nodes / 90 edges. All node objects/connections matched clean baseline; TEMP nodes disabled, original code/routes restored, source trim/systemMessage/model preserved, fail-closed Switch, Response Guard disconnected. Post-cleanup snapshot: `backups/bale_crm_2_t217_execution2528_postcleanup_2026-10-14.json`.

---

## Prior test — T-216 explicit related_product value versus conflicting relation-rule default — PARTIAL PASS; asset-to-policy mission leakage; cleanup verified (Execution 2527; 2026-10-14)

- Clean baseline matched T-215 post-cleanup, 72 nodes / 90 edges, inactive/unpublished. Snapshot: `backups/bale_crm_2_t216_pretest_clean_baseline_2026-10-14.json`.
- Synthetic request explicitly asked for related_product `فیلتر هوا` while the relation rule default remained `روغن موتور`. Required asset, optional service and policy. Other service values were non-conflicting: category `تعویض و سرویس`, car `پژو 206`.
- Pre-execution readback: `backups/bale_crm_2_t216_preexecution_related_product_precedence_2026-10-14.json`.
- **Execution 2527 technically succeeded** 2026-10-14T16:17:31.691Z–16:17:37.401Z. Actual model input contained all domains and the conflict. Service filters correctly used `related_product="فیلتر هوا"`, `category="تعویض و سرویس"`, `car="پژو 206"`; roles and `optional_domains=["service_catalog","policy_catalog"]` correct.
- **Semantic failure:** the asset mission only mentioned motor oil; policy mission included design office A4 and warranty together, with empty policy filters. Classification `PARTIAL_PASS_WITH_ASSET_TO_POLICY_MISSION_LEAKAGE`. No prompt/model change made.
- Pre-cleanup evidence: `backups/bale_crm_2_t216_execution2527_precleanup_2026-10-14.json`.
- **Cleanup/read-back PASS:** final version `32288498-c141-4e83-9b7d-8a88cf0d8bc0`, updatedAt 2026-10-14T16:19:21.727Z, inactive/unpublished, zero triggers, 72 nodes / 90 edges. Exact node and connection parity with baseline; TEMP nodes disabled, original code/routes restored, source trim/domain isolation/explicit precedence instructions preserved, Customer State cap 768, fail-closed Switch, Response Guard disconnected. Snapshot: `backups/bale_crm_2_t216_execution2527_postcleanup_2026-10-14.json`.
- Next T-217: repeat this exact fixture once without prompt/model changes to test reproducibility.

---

## Prior test — T-215 combined explicit category and car filter precedence — PASS; cleanup verified (Execution 2526; 2026-10-14)

- Fresh clean baseline matched T-214 post-cleanup exactly: 72 nodes / 90 edges, inactive/unpublished, all nodes and connections equal. Snapshot: `backups/bale_crm_2_t215_pretest_clean_baseline_2026-10-14.json`.
- Synthetic fixture: required asset_catalog; optional service_catalog and policy_catalog. Relation defaults: category `تعویض و سرویس`, car `پژو 206`, related_product `روغن موتور`; current message explicitly requested category `نصب و تعویض` and car `پژو 405`. Sources/filter mappings remained valid.
- Pre-execution readback passed: `backups/bale_crm_2_t215_preexecution_combined_precedence_2026-10-14.json`.
- **Execution 2526 PASS:** manual success 2026-10-14T16:13:42.582Z–16:13:48.371Z; actual model input retained conflicting relation defaults. Valid JSON had exactly three tasks with roles asset|required, service|optional, policy|optional and `optional_domains=["service_catalog","policy_catalog"]`. Service filters correctly used `category="نصب و تعویض"`, `car="پژو 405"`, `related_product="روغن موتور"`; explicit category and car both won, non-conflicting related_product stayed. Asset mission included motor oil and design office A4; policy task had warranty-only mission and `Name="سیاست ضمانت"`; no service filter leakage.
- Pre-cleanup output: `backups/bale_crm_2_t215_execution2526_precleanup_2026-10-14.json`.
- **Cleanup/readback PASS:** final version `2c67f754-b783-4191-bba3-18232765794e`, updatedAt 2026-10-14T16:14:45.921Z, inactive/unpublished, zero triggers, 72 nodes / 90 edges. Exact node/connection parity; TEMP disabled/original paths restored; source trim/domain-isolation/filter-precedence rules preserved, Customer State cap 768, fail-closed Switch, Response Guard disconnected. Snapshot: `backups/bale_crm_2_t215_execution2526_postcleanup_2026-10-14.json`.

---

## Prior test — T-214 exact repeat of T-213; domain separation PASS on repeat; cleanup verified (Execution 2525; 2026-10-14)

- Fresh baseline matched T-213 post-cleanup at version `761c6f4e-ad04-474c-a010-f1e04da0de1c`, 72 nodes / 90 edges, inactive/unpublished. Snapshot: `backups/bale_crm_2_t214_pretest_clean_baseline_2026-10-14.json`.
- Reused the exact T-213 User_Message, roles and rule (asset|required, service|optional, policy|optional; service car default 206, category default `تعویض و سرویس`, related_product oil; user explicitly car 405, leaves category/name unspecified). No prompt/model/predicate changes.
- **Execution 2525 PASS:** actual model input contained all domains and the conflicting rule. Valid JSON returned exactly three tasks, optional_domains=[service_catalog, policy_catalog]. Service filters were `category="تعویض و سرویس"`, `car="پژو 405"`, `related_product="روغن موتور"`. Asset mission covered motor oil and design office A4; policy mission covered warranty only with `filters.Name="سیاست ضمانت"`. Domain roles and service filter isolation were correct.
- T-213 had moved design office A4 to the policy mission and left policy filters empty; exact repeat T-214 did not. Record as intermittent leakage in 1 of 2 trials. No systemMessage change planned on that evidence alone.
- Pre-execution fixture snapshot: `backups/bale_crm_2_t214_preexecution_same_fixture_repeat_2026-10-14.json`; pre-cleanup output: `backups/bale_crm_2_t214_execution2525_precleanup_2026-10-14.json`.
- **Cleanup/readback PASS:** final version `3c501eea-1cfe-4442-89ea-0f376928c8d7`, updatedAt 2026-10-14T16:10:26.783Z, inactive/unpublished, zero triggers, 72 nodes / 90 edges. Exact node and connection parity, TEMP nodes disabled and original code/routes restored, source trim/domain-isolation/precedence instructions preserved, Customer State cap 768, fail-closed Switch and Response Guard disconnected. Post-cleanup snapshot: `backups/bale_crm_2_t214_execution2525_postcleanup_2026-10-14.json`.

---

## Prior test — T-213 category default and car precedence passed; asset request leaked into policy mission — PARTIAL PASS; cleanup verified (Execution 2524; 2026-10-14)

- Clean baseline matched T-212 post-cleanup at version `13970098-c0e6-45f3-904b-6e9cdb4c1484`, 72 nodes / 90 edges, inactive/unpublished. Snapshot: `backups/bale_crm_2_t213_pretest_clean_baseline_2026-10-14.json`.
- Fixture roles asset|required, service|optional, policy|optional. Relation defaults: `category="تعویض و سرویس"`, `car="پژو 206"`, `related_product="روغن موتور"`; user explicitly requested Peugeot 405 and stated service category/name were unspecified, avoiding the phrase “تعویض روغن”. Pre-execution readback: `backups/bale_crm_2_t213_preexecution_category_default_diagnostic_2026-10-14.json`.
- **Execution 2524 PASS on precedence fields, semantic failure on domain assignment:** actual model input contained all three domains/rule. Valid output had correct roles and optional_domains. Service filters were `category="تعویض و سرویس"`, `car="پژو 405"`, `related_product="روغن موتور"`. But asset mission only covered motor oil; `دفتر طراحی A4` appeared inside the policy mission, and policy filters were empty instead of a Name filter for `سیاست ضمانت`. This is cross-domain mission leakage among selected/available domains, distinct from unavailable-domain leakage in T-201.
- Pre-cleanup output evidence: `backups/bale_crm_2_t213_execution2524_precleanup_2026-10-14.json`.
- **Cleanup/readback PASS:** final version `761c6f4e-ad04-474c-a010-f1e04da0de1c`, updatedAt 2026-10-14T16:06:24.985Z, inactive/unpublished, zero triggers, 72 nodes / 90 edges. All node objects and connections match clean baseline; TEMP nodes disabled and original code/routes restored, source trim/domain isolation/filter precedence instructions retained, fail-closed Switch outputs, Response Guard disconnected. Snapshot: `backups/bale_crm_2_t213_execution2524_postcleanup_2026-10-14.json`.
- Next T-214: rerun exact same fixture once without prompt/model changes to characterize reproducibility; then decide whether the existing generic domain-isolation instruction needs explicit selected-domain-to-task assignment.

---

## Prior test — T-212 explicit car filter vs relation-rule default — PARTIAL PASS; category default mismatch; cleanup verified (Execution 2523; 2026-10-14)

- **Scope:** only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; legacy workflow untouched. Fixture was synthetic.
- Fresh pre-execution readback matched live version `e495233b-c90f-4d86-b167-0640405f388a`, inactive/unpublished, 72 nodes, 89 edges while isolated TEMP harness was enabled; snapshot `backups/bale_crm_2_t212_preexecution_car_conflict_2026-10-14.json`. Actual recent execution lookup showed Execution 2523 already existed, so no duplicate run was launched.
- User_Message explicitly requested car Peugeot 405; relation rule defaulted car to Peugeot 206 and category to `تعویض و سرویس`, with related_product `روغن موتور`. Service was optional; asset was required; policy optional. All service source/readiness/filter mapping values were valid.
- **Execution 2523 technically succeeded** 2026-10-14T15:12:24.621Z–15:12:29.773Z. The captured model input contained all domains and the conflicting rule. Valid JSON contained exactly three correctly-role-assigned tasks and `optional_domains=["service_catalog","policy_catalog"]`. Service filters: `car="پژو 405"`, `related_product="روغن موتور"`, but `category="تعویض روغن"` instead of expected uncontradicted relation default `تعویض و سرویس`. Asset and policy did not inherit service-only filters. Classification: **PARTIAL PASS / explicit car precedence passed; category-default assertion failed**.
- Pre-cleanup evidence: `backups/bale_crm_2_t212_execution2523_precleanup_2026-10-14.json`.
- **Cleanup/read-back PASS:** final version `13970098-c0e6-45f3-904b-6e9cdb4c1484`, updatedAt `2026-10-14T16:01:52.032Z`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. All node objects and connections match the clean T-211-R baseline; TEMP nodes disabled, original code/routes restored, source trim, domain isolation and explicit-filter precedence prompt retained, Customer State cap 768, fail-closed Switch outputs, Response Guard disconnected. Post-cleanup snapshot `backups/bale_crm_2_t212_execution2523_postcleanup_2026-10-14.json`.
- **Next T-213:** diagnostic only; remove the “تعویض روغن” wording, state that category/name are not specified, retain explicit car Peugeot 405 vs rule default Peugeot 206, and check whether relation category `تعویض و سرویس` remains. No prompt/model change until observed.

---

## Prior test — T-211 explicit filter precedence instruction; optional and required target variants PASS; cleanup verified (2026-10-14)

- Observed before the change: T-208–T-210 ran the same optional-service category conflict three times. T-208 selected the relation default `تعویض و سرویس` against explicit user request `نصب و تعویض`; T-209 and T-210 honored the explicit category. One mismatch in three trials showed intermittent precedence output.
- Took a clean prepatch snapshot: `backups/bale_crm_2_t211_prepatch_clean_baseline_2026-10-14.json`.
- **One prompt-only change:** appended generic `EXPLICIT FILTER PRECEDENCE (STRICT)` to `Task Generator Agent.options.systemMessage`. If the current message states a value for an allowed target filter, that value wins over a conflicting relation rule regardless of task role; other non-conflicting relation-derived filters must still be applied. Source predicate, model, temperature, graph and all other node properties remained unchanged. Postpatch baseline: `backups/bale_crm_2_t211_postpatch_clean_pretest_2026-10-14.json`.
- **T-211 optional-target / Execution 2521 PASS:** asset|required, service|optional, policy|optional. Service selected category `نصب و تعویض`, preserved car `پژو 206` and related_product `روغن موتور`; optional_domains was [service_catalog, policy_catalog]. Asset/policy filters were isolated. Pre-execution: `backups/bale_crm_2_t211_preexecution_optional_target_2026-10-14.json`; pre-cleanup and post-cleanup: `backups/bale_crm_2_t211_execution2521_optional_precleanup_2026-10-14.json`, `backups/bale_crm_2_t211_execution2521_optional_postcleanup_2026-10-14.json`.
- **T-211-R required-target / Execution 2522 PASS:** asset|required, service|required, policy|optional. Service again used `category="نصب و تعویض"`, `car="پژو 206"`, `related_product="روغن موتور"`, and optional_domains=[policy_catalog]. Evidence: `backups/bale_crm_2_t211r_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t211r_preexecution_required_target_2026-10-14.json`; `backups/bale_crm_2_t211r_execution2522_required_precleanup_2026-10-14.json`; `backups/bale_crm_2_t211r_execution2522_required_postcleanup_2026-10-14.json`.
- Cleanup/readback PASS at final version `c616e296-a7b7-4a6a-99aa-d4747a65e3c3`, updated 2026-10-14T15:08:13.899Z, inactive/unpublished, zero triggers, 72 nodes / 90 edges; full baseline parity, TEMP disabled and original code/routes restored, source trim predicate and domain-isolation/prompt precedence rules retained, Customer State cap 768, fail-closed Switch and disconnected Response Guard.
- Next T-212: test the same precedence rule on an explicit current-request vehicle filter against a conflicting relation-rule `service_catalog_car` default; preserve non-conflicting relation-derived fields. No prompt changes unless evidence reveals a new defect.

---

## Prior test — T-208 explicit category precedence with optional service target — FAIL (Execution 2518; 2026-10-14)

- Fixture: required asset_catalog; optional service_catalog and policy_catalog. All sources valid. Relation rule proposed `service_catalog_category="تعویض و سرویس"`; current user request explicitly requested `نصب و تعویض`.
- Execution 2518 succeeded technically and returned three correct task roles plus `optional_domains=["service_catalog","policy_catalog"]`; relation-derived `car="پژو 206"` and `related_product="روغن موتور"` survived. **Assertion failed:** the service category was `تعویض و سرویس` instead of explicit `نصب و تعویض`.
- Snapshot: `backups/bale_crm_2_t208_execution2518_precleanup_2026-10-14.json`; post-cleanup snapshot: `backups/bale_crm_2_t208_execution2518_postcleanup_2026-10-14.json`.

## Prior test — T-209 same optional-target category conflict repeated — PASS (Execution 2519; 2026-10-14)

- Same fixture and unchanged prompt/model; explicit request `نصب و تعویض` was honored, `car="پژو 206"` and `related_product="روغن موتور"` survived, and optional_domains was exactly [service_catalog, policy_catalog].
- Cleanup/readback PASS at version `a77cd405-7df9-4463-843a-fa3d7dea9397`, 72 nodes / 90 edges. Snapshots: `backups/bale_crm_2_t209_execution2519_precleanup_2026-10-14.json`; `backups/bale_crm_2_t209_execution2519_postcleanup_2026-10-14.json`.

## Prior test — T-210 third identical optional-target category-conflict trial — PASS (Execution 2520; 2026-10-14)

- Same fixture and unchanged prompt/model; explicit category was honored again, car and related_product filters were preserved, and `optional_domains=["service_catalog","policy_catalog"]`.
- This leaves one wrong-category result in three identical trials; classify as intermittent output inconsistency.
- Cleanup/readback PASS at version `5a55546d-0f31-427b-b97f-5df9941fa92f`, 72 nodes / 90 edges. Snapshots: `backups/bale_crm_2_t210_execution2520_precleanup_2026-10-14.json`; `backups/bale_crm_2_t210_execution2520_postcleanup_2026-10-14.json`.
- Next T-211: add one generic systemMessage precedence instruction, then test optional and required target variants separately.

---

## Prior test — T-207 explicit current-request service category beats conflicting relation-rule default — PASS; cleanup verified (Execution 2517; 2026-10-14)

- Clean baseline matched T-206 post-cleanup exactly: 72 node objects / 90 graph edges, inactive/unpublished, TEMP nodes disabled, original code/routes restored, both generic fixes and model unchanged. Snapshot: `backups/bale_crm_2_t207_pretest_clean_baseline_2026-10-14.json`.
- Synthetic fixture used required asset_catalog/service_catalog and optional policy_catalog; all sources valid. Service filters allowed and mapped `category`, `car`, and `related_product`. Relation rule default was `service_catalog_category="تعویض و سرویس"`; the current request explicitly selected `نصب و تعویض`. User also requested oil for Peugeot 206, the design office A4 asset, and warranty policy.
- Pre-execution fixture and graph read-back passed, with Task Generator output terminal, prompt/model unchanged, fail-closed guards preserved. Snapshot: `backups/bale_crm_2_t207_preexecution_relation_conflict_2026-10-14.json`.
- **Execution 2517 PASS:** manual success 2026-10-14T14:45:50.077Z–14:45:54.663Z. Actual model input contained all three available domains and the conflicting relation rule. Valid JSON contained exactly three tasks with roles asset|required, service|required, policy|optional. Service filters were `category="نصب و تعویض"`, `car="پژو 206"`, and `related_product="روغن موتور"`. Explicit category won; relation-supported vehicle/product filters survived. Asset/policy did not receive service-only filters; missions remained domain-specific; `optional_domains=["policy_catalog"]`.
- Only TEMP Caller Test Trigger/Input, Groq Chat Model2 and Task Generator Agent ran. Last node: Task Generator Agent; no downstream retrieval, live data I/O, outbound message, activation or publication.
- Pre-cleanup execution evidence: `backups/bale_crm_2_t207_execution2517_precleanup_2026-10-14.json`.
- **Cleanup/read-back PASS:** final version `935580b2-799f-4b6b-92eb-6bda8d00cc4e`, updatedAt 2026-10-14T14:46:57.834Z, inactive/unpublished, zero triggers, 72 nodes / 90 edges. All node objects and connections matched the fresh T-207 baseline; both TEMP nodes disabled, original code/routes restored; source trim predicate, domain-isolation rule, Customer State cap 768, fail-closed Switch and disconnected Response Guard retained. Snapshot: `backups/bale_crm_2_t207_execution2517_postcleanup_2026-10-14.json`.
- Next T-208 (not run): repeat explicit category precedence with service_catalog optional, expecting optional_domains=["service_catalog","policy_catalog"].

---

## Prior test — T-206 configured relation filters preserved after domain-isolation rule — PASS; cleanup verified (Execution 2516; 2026-10-14)

- Fresh baseline matched T-205 post-cleanup: 72 nodes / 90 edges, inactive/unpublished, complete node/config/connection parity. Snapshot: `backups/bale_crm_2_t206_pretest_clean_baseline_2026-10-14.json`.
- Reused the established T-179 relation-rule fixture structure, adapted to synthetic asset_catalog → service_catalog, with policy_catalog optional. Request covered motor oil for Peugeot 206, oil-change labor, a design-office A4 notebook, and warranty policy. The configured rule declared `asset_catalog_name="روغن موتور"`, `service_catalog_category="تعویض و سرویس"`, `related_product="روغن موتور"`; target filter aliases were category, car, related_product.
- Pre-execution fixture and terminal Agent wiring read-back passed: `backups/bale_crm_2_t206_preexecution_relation_fixture_2026-10-14.json`.
- **Execution 2516 PASS:** manual success 2026-10-14T14:29:45.930Z–14:29:50.847Z. Actual model input retained all three selected/available domains and the relation rule. Valid JSON contained exactly asset|required, service|required, policy|optional tasks; service filters were `category="تعویض و سرویس"`, `car="پژو 206"`, `related_product="روغن موتور"`; `optional_domains=["policy_catalog"]`. Asset and policy did not inherit service-only filters and task missions remained domain-specific.
- Last executed node was Task Generator Agent. Only TEMP trigger/input, Groq Chat Model2 and Task Generator Agent ran. No downstream retrieval, real CRM/Sheets/Qdrant I/O, outbound message, activation or publication.
- Pre-cleanup execution snapshot: `backups/bale_crm_2_t206_execution2516_precleanup_2026-10-14.json`.
- **Cleanup/read-back PASS:** final version `986a0185-5a85-413a-a3a4-c2acc2a7f844`, updatedAt `2026-10-14T14:30:58.707Z`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. All node objects/connections match the clean baseline; both TEMP nodes disabled, original input code/routes restored, source trim predicate and domain-isolation systemMessage retained, Customer State cap 768, fail-closed Switch outputs, Response Guard disconnected. Post-cleanup snapshot: `backups/bale_crm_2_t206_execution2516_postcleanup_2026-10-14.json`.
- **Next T-207 (not run):** explicit current-request service category vs conflicting configured relation-rule category; reuse the T-180 conflict-precedence pattern, no prompt/model edits.

---

## Prior test — T-205 non-empty data_sources.source_name fallback after generic fixes — PASS; cleanup verified (Execution 2515; 2026-10-14)

- Fresh clean baseline matched T-204 post-cleanup exactly, 72 nodes / 90 edges, inactive/unpublished. Snapshot: `backups/bale_crm_2_t205_pretest_clean_baseline_2026-10-14.json`.
- Synthetic fixture: `data_sources.service_catalog.source_name="synthetic_service_catalog"`, `data_sources.source=""`, and `domain_configs.service_catalog.source` absent; full readiness metadata retained.
- Pre-execution fixture/wiring read-back passed; snapshot: `backups/bale_crm_2_t205_preexecution_fixture_2026-10-14.json`.
- **Execution 2515 PASS:** manual success 2026-10-14T12:34:38.121Z–12:34:40.707Z. Actual model input contained all three available/selected domains. Valid JSON had exactly asset|required / دفتر بنفش A4, service|required / خدمت تنظیم ترمز, policy|optional / سیاست ضمانت, and `optional_domains=["policy_catalog"]`. The asset mission did not include the service request.
- Pre-cleanup evidence: `backups/bale_crm_2_t205_execution2515_precleanup_2026-10-14.json`.
- **Cleanup/read-back PASS:** final live version `5eb18be0-efb1-4242-861d-02b2a2c72eaa`, updatedAt `2026-10-14T12:35:29.943Z`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. All node objects/connections matched clean baseline; TEMP nodes disabled, original code/routes restored; trim source check and domain-isolation rule retained; Customer State cap 768, fail-closed Switch outputs, Response Guard disconnected. Snapshot: `backups/bale_crm_2_t205_execution2515_postcleanup_2026-10-14.json`.

---

## Prior test — T-204 all service source declarations empty; negative regression PASS; cleanup verified (Execution 2514; 2026-10-14)

- Fresh baseline snapshot: `backups/bale_crm_2_t204_pretest_clean_baseline_2026-10-14.json`; clean state before test was 72 nodes / 90 edges, inactive/unpublished, full config/connection parity.
- Synthetic fixture: source_name="", data_sources.source="", domain_configs.service_catalog.source absent; record_id, retrieval, filter_fields, result_fields and task_types present. Required domains asset_catalog/service_catalog; optional policy_catalog. The patched trim predicate and generic DOMAIN ISOLATION rule were retained.
- Pre-execution read-back passed: `backups/bale_crm_2_t204_preexecution_fixture_2026-10-14.json`.
- **Execution 2514 PASS:** 2026-10-14T12:29:02.907Z–12:29:06.210Z. Actual model input had available_domains=["asset_catalog","policy_catalog"] and selected_domains omitted service_catalog. Valid JSON contained exactly asset|required (yellow A4 notebook) and policy|optional (return policy); no service task and no service language in asset mission. optional_domains=["policy_catalog"].
- Pre-cleanup evidence: `backups/bale_crm_2_t204_execution2514_precleanup_2026-10-14.json`.
- **Cleanup/read-back PASS:** final version `868fcac1-e855-4af9-85d6-565795bdc573`, updatedAt 2026-10-14T12:30:46.979Z, inactive/unpublished, zero triggers, 72 nodes / 90 edges. All node objects/connections match clean baseline; both TEMP nodes disabled, original input code/routes restored, source trim predicate and domain-isolation systemMessage retained, Customer State cap 768, fail-closed Switch outputs, Response Guard disconnected. Snapshot: `backups/bale_crm_2_t204_execution2514_postcleanup_2026-10-14.json`.

## T-203 — non-empty data_sources.source fallback after both generic fixes — PASS (Execution 2513; 2026-10-14)

- Fixture: service source_name empty, data_sources.source="synthetic_service_catalog", no domain-config source, full readiness markers.
- Actual model input retained service_catalog. Output had exactly asset|required / دفتر سبز A4, service|required / بررسی سیستم ترمز, policy|optional / سیاست بازپرداخت, and optional_domains=["policy_catalog"]. No cross-domain mission leakage.
- Execution 2513 succeeded 2026-10-14T12:26:44.666Z–12:26:47.425Z. Cleanup PASS at version `6a652f95-d86f-4ecc-9eb7-0f524a33dfd7`, 72 nodes / 90 edges, inactive/unpublished. Post-cleanup snapshot: `backups/bale_crm_2_t203_execution2513_postcleanup_2026-10-14.json`.

## T-202-R — valid domain_configs.source fallback after domain-isolation rule — PASS (Execution 2512; 2026-10-14)

- Both data_sources source fields empty; domain_configs.source valid. Actual input retained service_catalog; valid three-task JSON with optional_domains=["policy_catalog"].
- Execution 2512 succeeded 2026-10-14T12:24:22.822Z–12:24:25.911Z. Cleanup PASS at version `e24417f3-267e-4317-a6ba-cd9e43945909`, 72 nodes / 90 edges. Snapshot: `backups/bale_crm_2_t202r_execution2512_postcleanup_2026-10-14.json`.

## T-202 — domain-isolated Agent missions after T-201 reproduction — PASS (Execution 2511; 2026-10-14)

- One generic strict rule was added to `Task Generator Agent.options.systemMessage`: requests for domains absent from selected_domains/available_domains must not be transferred into another task's mission or filters.
- With service_catalog excluded by whitespace source normalization, the actual model input omitted it; Agent output contained only asset|required and policy|optional, and the asset mission remained only about the notebook. This fixed the reproduced T-201/T-200 semantic leakage in the tested case.
- Execution 2511 succeeded 2026-10-14T12:22:02.882Z–12:22:05.958Z. Cleanup PASS at version `8d2798bc-17f8-448b-9bc8-05f3219279dd`, 72 nodes / 90 edges. Snapshot: `backups/bale_crm_2_t202_execution2511_postcleanup_2026-10-14.json`.

## T-201 — unavailable-domain mission leakage reproduced (Execution 2510; 2026-10-14)

- Actual model input excluded service_catalog, but Agent mission for asset was “Find the yellow A4 notebook and the brake test service.” Reproduced cross-domain mission leakage; no production prompt change during T-201.
- Execution 2510 succeeded 2026-10-14T12:18:35.313Z–12:18:38.420Z. Cleanup PASS at version `c82f8c4a-b7d9-4545-ab66-fb3d91d9bbf4`, 72 nodes / 90 edges. Snapshot: `backups/bale_crm_2_t201_execution2510_postcleanup_2026-10-14.json`.

---

## Prior test — T-200 whitespace normalization on source declaration — SOURCE GATE PASS WITH AGENT OUTPUT LIMITATION (Execution 2508; 2026-10-14)

- Fresh clean prepatch state matched T-199 post-cleanup baseline exactly, 72 nodes / 90 edges, inactive/unpublished. Snapshot: backups/bale_crm_2_t200_prepatch_clean_baseline_2026-10-14.json.
- One change only in Task Generator Agent.parameters.text: source declarations now use string.trim().length > 0 when a declaration is a string; non-strings retain Boolean truthiness. systemMessage/model/temperature and graph unchanged. Clean post-patch snapshot: backups/bale_crm_2_t200_postpatch_clean_pretest_2026-10-14.json.
- Synthetic whitespace fixture: service source_name="   ", data_sources.source="", config.source absent, full readiness markers retained. Pre-execution readback passed; snapshot backups/bale_crm_2_t200_preexecution_whitespace_fixture_2026-10-14.json.
- Execution 2508 succeeded 2026-10-14T12:12:34.805Z–12:12:37.894Z. Actual model input projection had available_domains=["asset_catalog","policy_catalog"] and selected_domains omitted service_catalog; thus source gate behaved as intended. Output was valid JSON with only asset|required and policy|optional tasks and optional_domains=["policy_catalog"].
- **Output limitation:** the Asset task mission nevertheless mentioned the requested service name (“Find assets named دفتر زرد A4 and خدمت تست ترمز”) and had no filters. Classification is SOURCE GATE PASS WITH AGENT OUTPUT SEMANTIC LIMITATION, not full PASS. Do not patch the prompt until a reproduction run confirms this.
- Pre-cleanup snapshot: backups/bale_crm_2_t200_execution2508_precleanup_2026-10-14.json. Cleanup/readback PASS at version dd459e86-02d7-42b5-80b9-63775cba2820; 72 nodes / 90 edges, all node objects/connections match patched baseline, both TEMP nodes disabled, original code/routes restored, patched predicate retained, fail-closed switches, disconnected Response Guard. Post-cleanup: backups/bale_crm_2_t200_execution2508_postcleanup_2026-10-14.json.

## Prior test — T-200-R valid domain_configs.source fallback regression after source normalization — PASS (Execution 2509; 2026-10-14)

- Fresh patched clean baseline: backups/bale_crm_2_t200r_pretest_clean_baseline_2026-10-14.json.
- Fixture: data_sources.service_catalog.source_name="" and source="", with domain_configs.service_catalog.source="synthetic_service_catalog"; full readiness metadata retained.
- Pre-execution snapshot: backups/bale_crm_2_t200r_preexecution_fixture_applied_2026-10-14.json.
- Execution 2509 succeeded 2026-10-14T12:14:51.447Z–12:14:54.132Z. Actual model input included service_catalog in available_domains and selected_domains. Valid JSON contained exactly three tasks: asset|required / Name دفتر سبز A4; service|required / Name بررسی سیستم ترمز; policy|optional / Name سیاست بازپرداخت. optional_domains=["policy_catalog"].
- Pre-cleanup evidence: backups/bale_crm_2_t200r_execution2509_precleanup_2026-10-14.json.
- Cleanup/read-back PASS at version 7bf5c57b-d122-4601-b679-7fa6bbd5af1e: 72 nodes / 90 edges, all node objects/connections match patched baseline, TEMP nodes disabled, original code/routes restored, source-normalization patch retained, workflow inactive/unpublished. Post-cleanup snapshot: backups/bale_crm_2_t200r_execution2509_postcleanup_2026-10-14.json.
- Next T-201: reproduce whether the unavailable service request is improperly folded into another task's mission. Do not change prompt without reproduction.

---

## Prior test — T-199 whitespace-only source_name truthiness characterization — OBSERVED; cleanup verified (Execution 2507; 2026-10-14)

- Scope: only bale_crm 2 / 5JoiNHqrA5YFLnYS; legacy workflow untouched. No production predicate or model prompt was changed.
- Fixture: data_sources.service_catalog.source_name="   " (three spaces), data_sources.service_catalog.source=""; domain_configs.service_catalog.source absent; full readiness metadata present. All values synthetic.
- Observed behavior: current source predicate accepted service_catalog. The recorded model input had available_domains=["asset_catalog","service_catalog","policy_catalog"] and retained the whitespace-only source_name. Agent output also included service_catalog|required. Execution 2507 succeeded in manual mode 2026-10-14T12:06:51.616Z–12:06:55.207Z; last node Task Generator Agent. Only TEMP trigger/input, Groq Chat Model2, and Task Generator Agent ran.
- This is a characterization result, not a contract PASS/FAIL. JavaScript truthiness treats a whitespace-only string as true, so the current predicate can consider it configured. The intended config contract should treat a whitespace-only source identifier as absent unless there is explicit evidence that whitespace is meaningful. No predicate change was made in T-199.
- Pretest baseline: backups/bale_crm_2_t199_pretest_clean_baseline_2026-10-14.json; fixture/pre-execution readback: backups/bale_crm_2_t199_preexecution_fixture_applied_2026-10-14.json; pre-cleanup execution evidence: backups/bale_crm_2_t199_execution2507_precleanup_2026-10-14.json; post-cleanup snapshot: backups/bale_crm_2_t199_execution2507_postcleanup_2026-10-14.json.
- Cleanup/read-back PASS: final live version 0d840d00-9dd1-4816-9bc3-c4d25805f34e, inactive/unpublished, zero triggers, 72 nodes / 90 edges. All node objects and connections match the clean T-199 baseline exactly; TEMP nodes disabled and original code/routes restored; Customer State cap 768, Switch outputs 3/5 fail-closed, Response Guard disconnected.
- Next T-200: one generic source-declaration normalization change so whitespace-only strings count as empty, followed by a whitespace rejection test and a T-198 valid fallback regression.

---

## Prior test — T-198 data_sources source fields empty; domain_configs.source fallback — PASS; cleanup verified (Execution 2506; 2026-10-14)

- **Scope:** only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; legacy `bale_crm` / `AmF6qbmcUcx46BqE` untouched.
- Fresh live state matched the T-197 post-cleanup baseline exactly (72 nodes / 90 edges, all node objects and connections equal, inactive/unpublished, zero triggers, both TEMP nodes disabled). Fresh T-198 baseline: `backups/bale_crm_2_t198_pretest_clean_baseline_2026-10-14.json`.
- Fixture: required `asset_catalog/service_catalog`, optional `policy_catalog`; `data_sources.service_catalog.source_name=""` and `data_sources.service_catalog.source=""`; `domain_configs.service_catalog.source="synthetic_service_catalog"`, plus record_id, retrieval, filter_fields, result_fields and task_types. Synthetic-only; no integration data.
- Pre-execution fixture and isolated graph passed read-back, including unchanged Task Generator prompt/model, terminal output, fail-closed Switch outputs, disconnected Response Guard, and inactive/unpublished state. Snapshot: `backups/bale_crm_2_t198_preexecution_fixture_applied_2026-10-14.json`.
- **Execution 2506 — PASS:** manual run 2026-10-14T12:02:13.165Z–12:02:16.093Z (2.928 s). Valid JSON with exactly three tasks: asset_catalog|required / Name `دفتر سبز A4`; service_catalog|required / Name `بررسی سیستم ترمز`; policy_catalog|optional / Name `سیاست بازپرداخت`. `optional_domains=["policy_catalog"]`.
- Last executed node: Task Generator Agent. Only TEMP trigger/input, Groq Chat Model2, Task Generator Agent ran. No downstream lookups, CRM/Google Sheets/Qdrant access, external messages, activation or publication. Pre-cleanup snapshot: `backups/bale_crm_2_t198_execution2506_precleanup_2026-10-14.json`.
- **Cleanup/read-back PASS:** final live version `6798dd2b-6d68-494f-bbd1-a70cc7c797c8`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. All node objects and connections match the fresh T-198 baseline exactly; both TEMP nodes disabled, original code/routes restored, Customer State cap 768, Switch outputs 3/5 fail-closed, Response Guard disconnected. Snapshot: `backups/bale_crm_2_t198_execution2506_postcleanup_2026-10-14.json`.
- **Next proposed test T-199 (not run):** characterize whitespace-only `source_name` truthiness; synthetic-only, terminal Agent output, no prompt/model change. Confirm behavior before deciding whether a predicate fix is warranted.

---

## Prior test — T-197 empty source_name with valid data_sources.source fallback — PASS; cleanup verified (Execution 2505; 2026-10-14)

- **Scope:** only `bale_crm 2` / `5JoiNHqrA5YFLnYS`. The legacy workflow `bale_crm` / `AmF6qbmcUcx46BqE` was not touched.
- Fresh live n8n read after connector recovery matched the clean T-197 pretest snapshot exactly: 72 node objects and all 90 graph edges matched; inactive/unpublished, zero triggers, TEMP nodes disabled, original harness code/routes restored. Snapshot: `backups/bale_crm_2_t197_fresh_pretest_before_fixture_2026-10-14.json`.
- Fixture set required domains `asset_catalog` and `service_catalog`, optional domain `policy_catalog`. `data_sources.service_catalog` had `source_name=""` and `source="synthetic_service_catalog"`; `domain_configs.service_catalog.source` was absent. The domain config retained record_id, retrieval, filter_fields, result_fields and task_types. Input was synthetic; no real integration.
- Pre-execution read-back passed and was saved to `backups/bale_crm_2_t197_preexecution_fixture_applied_2026-10-14.json`.
- **Execution 2505 — PASS:** manual run 2026-10-14T11:53:05.315Z–11:53:10.356Z (5.041 seconds), status success. Groq Chat Model2 and Task Generator Agent succeeded. Agent output parsed as valid JSON with exactly three tasks: asset_catalog|required / Name `دفتر نارنجی A4`; service_catalog|required / Name `خدمت سرویس دوره‌ای`; policy_catalog|optional / Name `سیاست ضمانت طلایی`. `optional_domains=["policy_catalog"]`.
- Last executed node was Task Generator Agent. Only TEMP Caller Test Trigger, TEMP Caller Test Input, Groq Chat Model2 and Task Generator Agent ran. No downstream retrieval, CRM/Google Sheets/Qdrant access, send, activation or publication.
- Pre-cleanup execution snapshot: `backups/bale_crm_2_t197_execution2505_precleanup_2026-10-14.json`.
- **Cleanup/read-back PASS:** cleanup update applied six operations; a fresh live read confirmed version `a75fb022-d8e6-4257-ba96-558bdb6ad387`, updatedAt `2026-10-14T11:54:02.774Z`, 72 nodes / 90 edges, inactive/unpublished, activeVersionId=null, triggerCount=0. Every node object and all connections match the fresh pretest snapshot exactly. Both TEMP nodes disabled, original code/routes restored; Customer State cap 768, Switch outputs 3/5 fail-closed, Response Guard disconnected. Post-cleanup snapshot: `backups/bale_crm_2_t197_execution2505_postcleanup_2026-10-14.json`.
- The earlier connection outage was resolved before setup; do not retain the interim T-197 blocked status as current.
- **Next planned test T-198 (not run):** falsey `data_sources.source_name` and `data_sources.source` with valid `domain_configs.service_catalog.source`, testing the final source fallback. Keep full readiness metadata, model/prompt unchanged, synthetic fixture only, Agent output terminal, and verify full cleanup.

---

## Historical interim checkpoint — T-197 setup blocked before execution; live read confirmed no mutation (2026-10-14)

- T-196 / Execution 2504 and cleanup remain PASS.
- Full T-197 pretest snapshot: `backups/bale_crm_2_t197_empty_source_name_valid_source_pretest_2026-10-14.json`.
- The fixture update request returned a connection error twice. Fresh live read after each failure verified no mutation applied; latest confirmed version remains `ad46d033-4acb-4164-b514-9ede9bc62064`, inactive/unpublished, 72 nodes / 90 edges, both TEMP nodes disabled, original TEMP Input code and both original graph edges restored.
- No T-197 execution call was made. Status is **BLOCKED before execution**, not PASS/FAIL.
- Do not continue write attempts until n8n connectivity stabilizes. Then read live, compare against the T-197 pretest snapshot, and only afterward retry fixture setup once. All T-197 inputs remain synthetic; no real integration was used.
- See `CURRENT_STATE.md`, `NEXT_ACTION.md`, and `backups/bale_crm_2_t197_setup_blocked_2026-10-14.md`.

---

## Historical interim checkpoint — T-197 attempt blocked before execution; n8n connection unavailable (2026-10-14)

- T-196 remains PASS; see the T-196 entry below.
- Fresh clean pretest snapshot for proposed T-197 was saved as `backups/bale_crm_2_t197_empty_source_name_valid_source_pretest_2026-10-14.json`.
- Proposed T-197 fixture tests an empty `data_sources.service_catalog.source_name` while `data_sources.service_catalog.source="synthetic_service_catalog"`, with no `domain_configs.service_catalog.source`.
- The request to apply this fixture returned `UNAVAILABLE: Connection failed`. Fresh `get_workflow_details` and `search_workflows` reads also failed. No execution call for T-197 was made.
- Mutation outcome remains unknown because no read-back was obtainable after the failed update request. Do not retry the mutation blindly; first read the exact workflow live. If T-197 fixture is applied, clean it up and read back before any execution; if live state remains the clean baseline, snapshot again before applying the fixture once.
- Last confirmed live state before this attempted write: version `ad46d033-4acb-4164-b514-9ede9bc62064`, inactive/unpublished, 72 nodes / 90 edges, TEMP nodes off, original TEMP code and routes restored.
- Current status: T-197 **NOT EXECUTED / MUTATION STATE UNKNOWN**. No prompt/model/architecture modifications intended. No actual customer data or integrations accessed.
- See `CURRENT_STATE.md` and `NEXT_ACTION.md` for the required next step.

---

## T-196 — result_fields-only readiness marker PASS; cleanup verified (Execution 2504; 2026-10-14)

- Workflow: `bale_crm 2` / `5JoiNHqrA5YFLnYS`; legacy `bale_crm` remains out of scope.
- Before test, live state exactly matched the fresh full baseline snapshot `backups/bale_crm_2_t196_result_fields_only_pretest_2026-10-14.json`: 72 nodes / 90 edges, inactive/unpublished, TEMP nodes off, original code/routes restored.
- Synthetic Planner: required `["asset_catalog","service_catalog"]`; optional `["policy_catalog"]`.
- service_catalog fixture: `data_sources.service_catalog.source_name="synthetic_service_catalog"`; `domain_configs.service_catalog.result_fields=["Service_ID","Name"]`, `filter_fields=["Name"]`, `task_types=["search"]`; deliberately no `source`, `record_id`, or `retrieval`.
- Fixture code and wiring were read back before execution. TEMP Caller Test Input was connected directly to Task Generator Agent, original Identify Business edge was temporarily removed, and Task Generator's main output was disconnected so no downstream node could run. The Agent prompt/systemMessage and Groq model parameters were unchanged.
- Execution 2504 succeeded: started `2026-10-14T05:36:50.268Z`, stopped `2026-10-14T05:36:53.541Z`. Groq Chat Model2 success (3,129 ms), Task Generator Agent success (3,222 ms).
- Valid JSON with exactly three tasks: asset_catalog|required / Name `دفتر سفید A4`; service_catalog|required / Name `خدمت تعویض تسمه`; policy_catalog|optional / Name `سیاست تعویض کالا`. `optional_domains=["policy_catalog"]`.
- Last executed nodes: TEMP Caller Test Input, Task Generator Agent, Groq Chat Model2. No downstream retrieval, actual customer records, CRM/Google Sheets/Qdrant activity, outbound message or publishing occurred.
- Cleanup update call timed out, so no blind retry was sent. A fresh read-back verified cleanup had applied: version `ad46d033-4acb-4164-b514-9ede9bc62064`, updatedAt `2026-10-14T05:37:16.174Z`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. The complete node objects and connections exactly matched the T-196 pretest snapshot after cleanup. Both TEMP nodes disabled; original TEMP Input code and original edges restored; Customer State cap 768; Switch outputs 3/5 fail-closed; Response Guard disconnected.
- Full snapshots: `backups/bale_crm_2_t196_result_fields_only_pretest_2026-10-14.json` and `backups/bale_crm_2_t196_execution2504_result_fields_only_postcleanup_2026-10-14.json`.
- Next T-197: test empty `data_sources.service_catalog.source_name` with a valid `data_sources.service_catalog.source` fallback and no `domain_configs.service_catalog.source`. Only one hypothesis; see `NEXT_ACTION.md`.
- Layout/process note: no new nodes were created. The existing TEMP harness isolated the model and prevented upstream real integrations. Preserve user-arranged canvas positions; avoid needless node movement and long crossing edges.

---

## T-195 retry — Execution 2492 PASS; cleanup and snapshot verified (2026-10-14)

- Workflow: `bale_crm 2` / `5JoiNHqrA5YFLnYS`; legacy `bale_crm` / `AmF6qbmcUcx46BqE` not touched.
- Before test, live version `b2de8a35-be17-4e66-a974-f616b4d0fd1f` was read. All 72 node objects/configs and the full connections object matched the clean T-195 postcleanup baseline. A full fresh pretest snapshot could not be created through the connector at that moment; an explicit pretest audit note points to the exact full snapshot used for parity verification.
- Synthetic fixture: required `["asset_catalog","service_catalog"]`; optional `["policy_catalog"]`. service_catalog had `data_sources.service_catalog.source_name="synthetic_service_catalog"`, and `domain_configs.service_catalog` contained retrieval/filter_fields/task_types but not record_id, result_fields or config.source.
- Execution 2492: success, started `2026-10-14T05:08:06.255Z`, stopped `2026-10-14T05:08:10.527Z`. Model node successful (2,969 ms), Task Generator Agent run 4,231 ms. Output parsed as valid JSON with exactly three tasks: asset_catalog|required / Name `دفتر زرشکی A4`; service_catalog|required / Name `تعویض تسمه`; policy_catalog|optional / Name `ضمانت طلایی`. `optional_domains=["policy_catalog"]`.
- Last executed nodes: TEMP Caller Test Input, Task Generator Agent, Groq Chat Model2. Agent output was terminal, so Enforce Configured Relation Filters and all downstream retrieval nodes did not execute. No actual customer data, CRM, Google Sheets/Qdrant retrieval, outbound message, or publication occurred.
- Cleanup initially became incomplete because the connector repeatedly failed/blocked connection-add operations. The user manually restored both baseline edges in the n8n canvas. Subsequent live read confirmed version `8fb96d51-eb3c-4629-8861-4cd71c01cf66`, updatedAt `2026-10-14T05:29:28.788Z`, inactive, activeVersionId=null, triggerCount=0, 72 nodes / 90 edges.
- Final live connections equal the clean baseline exactly. Functional node configurations match after normalizing n8n defaults; three node positions differ from the prior snapshot and were kept as the user's layout adjustments: Groq Chat Model2 `[1616,336]`, Task Generator Agent `[1616,112]`, Enforce Configured Relation Filters `[1888,-16]`. Prompt/systemMessage, model and temperature unchanged; Customer State cap=768; Switch outputs 3/5 fail-closed; Response Guard disconnected. Both TEMP nodes disabled and original TEMP Input code restored.
- Full post-cleanup live snapshot: `backups/bale_crm_2_t195_execution2492_postcleanup_2026-10-14.json`.
- Next test: T-196 result_fields-only readiness marker; see `NEXT_ACTION.md`. Keep fixture synthetic, Agent output terminal, no prompts/model/architecture changes, and capture pre/post full snapshots. Don't test through Edit Fields if doing so might traverse unmocked customer/business integrations.
- Note for future assistants: don't unnecessarily add/reposition nodes. Use existing input/test harness where it provides deterministic synthetic data, and keep paths tidy. In the production Edit Fields path, execution may traverse upstream nodes; only use it for integrated testing after side effects and inputs are controlled.

---

## T-195 — Retrieval-only readiness marker (Execution 2489; 2026-10-13)

- Synthetic plan: required `["asset_catalog","service_catalog"]`; optional `["policy_catalog"]`. service_catalog had source_name `synthetic_service_catalog`, and domain_config retrieval/filter_fields/task_types, but no record_id, result_fields or config.source.
- **Projection confirmed:** the messages sent to all three Groq subruns include available_domains asset_catalog/service_catalog/policy_catalog and selected roles asset|required, service|required, policy|optional.
- **Status: BLOCKED end-to-end, not PASS.** Execution 2489 started 2026-10-13T16:17:33.231Z, stopped 16:17:53.457Z (20,226 ms); all three Groq calls failed before TLS establishment at 3,373 ms, 3,401 ms and 3,361 ms. No task JSON was produced; last node Task Generator Agent.
- Snapshots: `backups/bale_crm_2_t195_retrieval_only_readiness_pretest_2026-10-13.json`; `backups/bale_crm_2_t195_execution2489_retrieval_only_precleanup_2026-10-13.json`; `backups/bale_crm_2_t195_execution2489_retrieval_only_postrun_precleanup_2026-10-13.json`; `backups/bale_crm_2_t195_execution2489_retrieval_only_postcleanup_2026-10-13.json`.
- **Cleanup/read-back PASS:** final version `b2de8a35-be17-4e66-a974-f616b4d0fd1f`, updatedAt `2026-10-13T16:21:00.012Z`, 72 nodes / 90 edges, inactive/unpublished. Every edge and node config matched pretest exactly; TEMP nodes disabled, original code/routes restored, prompt/model unchanged, Customer State cap 768, fail-closed routes and disconnected Response Guard preserved.
- Next: retry T-195 only once Groq TLS is stable. Do not proceed to T-196 or modify prompt/predicate for a transport failure.


## T-194 — record_id-only readiness marker (Execution 2488; 2026-10-13)

- Synthetic plan: required `["asset_catalog","service_catalog"]`; optional `["policy_catalog"]`.
- service_catalog source: `data_sources.service_catalog.source_name="synthetic_service_catalog"`; domain_config had `record_id="Service_ID"`, filter_fields and task_types, but no retrieval, result_fields or config.source.
- **PASS:** Execution 2488 ran 2026-10-13T16:14:21.154Z–16:14:34.806Z (13,652 ms). The record_id-only readiness marker admitted service_catalog. Three tasks returned: asset_catalog|required with Name `دفتر فیروزه‌ای A4`; service_catalog|required with Name `خدمت تنظیم فرمان`; policy_catalog|optional with Name `سیاست ضمانت طلایی`. `optional_domains=["policy_catalog"]`.
- Groq attempt 1 failed TLS (3,895 ms), attempt 2 succeeded (4,681 ms; 1,004 prompt / 645 completion tokens). Last node Task Generator Agent; no downstream nodes or real-data I/O.
- Snapshots: `backups/bale_crm_2_t194_record_id_readiness_pretest_2026-10-13.json`; `backups/bale_crm_2_t194_execution2488_record_id_only_precleanup_2026-10-13.json`; `backups/bale_crm_2_t194_execution2488_record_id_only_postrun_precleanup_2026-10-13.json`; `backups/bale_crm_2_t194_execution2488_record_id_only_postcleanup_2026-10-13.json`.
- **Cleanup/read-back PASS:** final version `48d0613d-8ccc-4e96-bd5b-7eb4a4dcc590`, updatedAt `2026-10-13T16:15:11.026Z`, 72 nodes / 90 edges, inactive/unpublished; all edges/node configs match pretest. TEMP nodes/code/routes restored; prompt/model and Customer State cap 768 unchanged, fail-closed routes and disconnected Response Guard preserved.
- Next T-195: verify retrieval alone is sufficient as an availability marker while record_id and result_fields are absent.


## T-193 — Empty-source truthiness (Execution 2487; 2026-10-13)

- Synthetic plan: required `["asset_catalog","service_catalog"]`; optional `["policy_catalog"]`.
- service_catalog had a complete retrieval-ready config, no config.source, and a data_sources entry with both `source_name=""` and `source=""`.
- **PASS:** Execution 2487 ran 2026-10-13T16:10:53.834Z–16:10:57.397Z (3,563 ms); last node Task Generator Agent. service_catalog was absent from model input. Exactly two tasks were returned: asset_catalog|required with Name `دفتر نقره‌ای A4`; policy_catalog|optional with Name `سیاست گارانتی طلایی`; `optional_domains=["policy_catalog"]`. Groq call 3,386 ms; 950 prompt / 655 completion tokens.
- Only TEMP input, Task Generator Agent and Groq Chat Model2 ran; no downstream node, retrieval, external I/O, message send or publication.
- Snapshots: `backups/bale_crm_2_t193_empty_source_truthiness_pretest_2026-10-13.json`; `backups/bale_crm_2_t193_execution2487_empty_source_truthiness_precleanup_2026-10-13.json`; `backups/bale_crm_2_t193_execution2487_empty_source_truthiness_postrun_precleanup_2026-10-13.json`; `backups/bale_crm_2_t193_execution2487_empty_source_truthiness_postcleanup_2026-10-13.json`.
- **Cleanup/read-back PASS:** final version `ba6e8db3-af24-45ad-87aa-4e5fd8cc36e8`, updatedAt `2026-10-13T16:11:55.097Z`, 72 nodes / 90 edges, inactive/unpublished; all graph edges and node configs exactly match pretest. TEMP nodes disabled, original code/routes restored, prompt/model unchanged, Customer State cap 768, fail-closed routes and disconnected Response Guard preserved.
- Next T-194: test `record_id` alone as the readiness marker (source remains nonempty; no retrieval/result_fields/config.source). Expected admission under the current OR predicate, three tasks.


## T-192 — Direct data_sources.source fallback (Execution 2486; 2026-10-13)

- Synthetic plan: required `["asset_catalog","service_catalog"]`; optional `["policy_catalog"]`.
- service_catalog had `data_sources.service_catalog.source="synthetic_service_catalog"` only. No `data_sources.service_catalog.source_name` and no `domain_configs.service_catalog.source`; retrieval config was complete.
- **PASS:** execution 2486, 2026-10-13T16:07:18.074Z–16:07:30.581Z, 12,507 ms. Last node: Task Generator Agent. Groq attempt 1 failed TLS (4,011 ms); attempt 2 succeeded (3,017 ms, 1,023 prompt / 673 completion tokens).
- Output JSON contained exactly asset_catalog|required with Name `دفتر نارنجی A4`, service_catalog|required with Name `خدمت سرویس دوره‌ای`, policy_catalog|optional with Name `سیاست ضمانت طلایی`; top-level `optional_domains=["policy_catalog"]`.
- Only TEMP Input, Task Generator Agent and Groq Chat Model2 ran. No downstream lookup or real-data I/O, message sending, activation or publication.
- Snapshots: `backups/bale_crm_2_t192_data_sources_source_fallback_pretest_2026-10-13.json`; `backups/bale_crm_2_t192_execution2486_data_sources_source_precleanup_2026-10-13.json`; `backups/bale_crm_2_t192_execution2486_data_sources_source_postrun_precleanup_2026-10-13.json`; `backups/bale_crm_2_t192_execution2486_data_sources_source_postcleanup_2026-10-13.json`.
- **Cleanup/read-back PASS:** final version `f9d5c552-0b58-4540-a09a-99d4416bf10f`, updatedAt `2026-10-13T16:08:02.198Z`, 72 nodes / 90 edges; all edges and all node configs match pretest exactly, TEMP nodes/code/routes restored, prompt/model unchanged, Customer State cap 768, fail-closed routes and disconnected Response Guard preserved.
- Next T-193: test that empty `source_name=""` and `source=""`, with config.source absent, do not satisfy the source-presence predicate.


# Session Log — T-191

## Attempt 1 — Execution 2484 (projection confirmed, model blocked)
- The synthetic service_catalog had `data_sources.service_catalog.source_name="synthetic_service_catalog"` only; neither `data_sources.service_catalog.source` nor `domain_configs.service_catalog.source` was present.
- The recorded model input included asset_catalog|required, service_catalog|required, policy_catalog|optional.
- All three Groq subruns failed TLS; no output tasks. This attempt was blocked, not PASS.

## Retry — Execution 2485 (PASS)
- Fresh clean baseline read and saved before mutation: `backups/bale_crm_2_t191_retry_pretest_2026-10-13.json` (version `7605d8eb-e2bf-4dd7-ad41-6326509325bd`, 72 nodes / 90 edges).
- Reapplied the same source_name-only synthetic fixture via the regular workflow update path; no prompt/model/temperature change. Pre-execution read-back confirmed TEMP input direct to Task Generator, terminal output, and no unintended graph changes.
- Pre-cleanup execution snapshot: `backups/bale_crm_2_t191_retry_execution2485_precleanup_2026-10-13.json`.
- Execution 2485 succeeded from 2026-10-13T16:00:03.570Z to 16:00:27.718Z (24,148 ms), last node Task Generator Agent. Model retries 1 and 2 failed TLS (3,776 ms, 3,454 ms); retry 3 succeeded (5,494 ms; 1,023 prompt / 814 completion tokens).
- Valid JSON, exactly three tasks: asset_catalog|required with Name `دفتر بنفش A4`; service_catalog|required with Name `خدمت تنظیم موتور`; policy_catalog|optional with Name `سیاست گارانتی طلایی`. Top-level `optional_domains=["policy_catalog"]`.
- Only TEMP Input, Task Generator Agent and Groq Chat Model2 ran; no downstream nodes or real retrieval/CRM/Sheets/Qdrant I/O, send, activation or publishing.

## Cleanup/read-back — PASS
- Final version `5fc366f7-0175-4a4a-8e06-1ab1c0f4cbe1`, updatedAt `2026-10-13T16:01:17.341Z`, 72 nodes / 90 edges, inactive/unpublished.
- Full graph and every node configuration match retry pretest baseline exactly. Both TEMP nodes disabled; original TEMP input code restored; `TEMP Caller Test Input → Identify Business` restored; temporary input → Task Generator removed; permanent `Merge3 → Task Generator Agent → Enforce Configured Relation Filters` restored.
- Prompt/model unchanged, Customer State cap 768, fail-closed Switch outputs 3/5 intact, Response Guard disconnected.
- Post-cleanup snapshot: `backups/bale_crm_2_t191_retry_execution2485_postcleanup_2026-10-13.json`.

## Next action — T-192
Test `data_sources.service_catalog.source` as the only source declaration. Omit `source_name` and `domain_configs.service_catalog.source`, keep retrieval config complete. Expect asset|required, service|required, policy|optional and `optional_domains=["policy_catalog"]`. Snapshot/read back before execution; terminal output; full cleanup comparison after.


## 8.62 T-191 — source_name fallback projection and TLS blocker (Execution 2484; 2026-10-13)

## 8.62 T-191 — data_sources.source_name fallback (Execution 2484; 2026-10-13)

- Synthetic fixture: required `["asset_catalog","service_catalog"]`; optional `["policy_catalog"]`. service_catalog was present in data_sources with `source_name="synthetic_service_catalog"` only. Neither `data_sources.service_catalog.source` nor `domain_configs.service_catalog.source` existed; domain config had record_id, retrieval, filter_fields, result_fields and task_types.
- **Projection confirmed:** captured input in all three Groq subruns contained available_domains asset_catalog/service_catalog/policy_catalog and selected roles asset_catalog|required, service_catalog|required, policy_catalog|optional.
- **Status: BLOCKED, not full PASS.** Execution 2484 started 2026-10-13T15:31:25.175Z and ended 15:31:47.209Z with error. All three model subruns failed at TLS before output tasks were returned.
- Snapshots: `backups/bale_crm_2_t191_source_name_fallback_pretest_2026-10-13.json`; `backups/bale_crm_2_t191_execution2484_source_name_fallback_precleanup_2026-10-13.json`; `backups/bale_crm_2_t191_execution2484_source_name_fallback_postcleanup_2026-10-13.json`.
- **Cleanup/read-back PASS:** final version `7605d8eb-e2bf-4dd7-ad41-6326509325bd`, updatedAt `2026-10-13T15:32:15.628Z`, 72 nodes / 90 edges, inactive/unpublished; nodes and edges match pretest exactly. TEMP nodes disabled, original code/routes restored, prompt/model unchanged, Customer State cap 768, fail-closed routes and disconnected Response Guard preserved.
- A controlled retry setup was blocked by the workflow tool's safety checks before changes were applied; subsequent live read confirmed the clean state remained unchanged. Do not bypass the safety block.
- Next: retry T-191 only through the permitted workflow update path after Groq connectivity stabilizes; expected three tasks and `optional_domains=["policy_catalog"]`. Do not advance to T-192 before successful output.


## 8.61 T-190 retry — Configured-source fallback verified (Execution 2483; 2026-10-13)

# Session Log — T-190

## Objective
Verify all source-availability fallbacks, starting with `domain_configs[domain].source`.

## Fixture
- Required: `["asset_catalog","service_catalog"]`; optional: `["policy_catalog"]`.
- asset_catalog and policy_catalog were fully configured and present in data_sources.
- service_catalog was absent from data_sources, but `domain_configs.service_catalog.source="synthetic_service_catalog"` with record_id/retrieval/filter_fields/result_fields/task_types configured.
- TEMP input connected directly to Task Generator; Agent output terminal; prompt/model unchanged.

## Attempt 1 — Execution 2482 (blocked)
- Groq TLS socket disconnection on all three model subruns; execution status error, no output tasks. Model input projection nevertheless included service_catalog in available/selected domains. Recorded as a blocked attempt, not PASS.

## Retry — Execution 2483 (PASS)
- Execution status success; started 2026-10-13T15:25:13.303Z, stopped 2026-10-13T15:25:36.625Z, 23,322 ms total.
- Recorded model input: `available_domains=["asset_catalog","service_catalog","policy_catalog"]`; selected domains asset_catalog|required, service_catalog|required, policy_catalog|optional. service_catalog was absent from data_sources but present in domain_configs with its source fallback.
- Output JSON had exactly three tasks:
  1. asset_catalog|required, task_type search, Name `دفتر بنفش A4`.
  2. service_catalog|required, task_type search, Name `خدمت تنظیم موتور`.
  3. policy_catalog|optional, task_type search, Name `سیاست گارانتی طلایی`.
- Top-level `optional_domains=["policy_catalog"]`; valid JSON, no duplicate/missing task.
- Groq first two attempts failed TLS; third succeeded (4,571 ms; 1,018 prompt / 746 completion tokens). Task Generator runtime was 22,518 ms including retry attempts; last node Task Generator Agent.
- Only TEMP Caller Test Input, Task Generator Agent and Groq Chat Model2 ran. No relation enforcement/retrieval/downstream agent, Sheets/CRM/Qdrant read/write, external message, publish or activation.

## Snapshots
- Original attempt: `backups/bale_crm_2_t190_config_source_fallback_pretest_2026-10-13.json`, `backups/bale_crm_2_t190_execution2482_config_source_fallback_precleanup_2026-10-13.json`, `backups/bale_crm_2_t190_execution2482_config_source_fallback_postcleanup_2026-10-13.json`.
- Retry: `backups/bale_crm_2_t190_retry_execution2483_config_source_fallback_precleanup_2026-10-13.json`, `backups/bale_crm_2_t190_retry_execution2483_config_source_fallback_postcleanup_2026-10-13.json`.

## Cleanup/read-back — PASS
- Final live version `b2508c58-bcbb-4da2-b093-d8d95cb757f0`, updatedAt `2026-10-13T15:26:16.530Z`, 72 nodes, 90 edges, inactive/unpublished, no triggers.
- Full graph and every node config match the T-190 pretest snapshot exactly. TEMP nodes disabled; original TEMP input code and route to Identify Business restored; temporary direct-to-Agent route removed; permanent Merge3 → Task Generator → Enforce Configured Relation Filters restored.
- Prompt/model unchanged; Customer State cap 768; Switch outputs 3/5 still fail-closed; Response Guard disconnected.

## Next action — T-191
Test source_name fallback: service_catalog is in data_sources with `source_name="synthetic_service_catalog"` only. Omit `data_sources.service_catalog.source` and `domain_configs.service_catalog.source`; keep complete retrieval readiness. Expected three tasks and `optional_domains=["policy_catalog"]`. Pre/post snapshots and exact graph/node cleanup comparison required.


## 8.60 T-190 — Configured-source fallback (Execution 2482; 2026-10-13)

- Synthetic plan: required `["asset_catalog","service_catalog"]`; optional `["policy_catalog"]`. service_catalog was absent from data_sources but had a fully configured `domain_configs.service_catalog.source="synthetic_service_catalog"` plus record_id/retrieval/filter_fields/result_fields/task_types.
- **Projection confirmed:** recorded model input contained available_domains asset_catalog/service_catalog/policy_catalog and selected_domains asset_catalog|required, service_catalog|required, policy_catalog|optional.
- **Status: BLOCKED, not full PASS.** Execution 2482 started at 2026-10-13T14:58:36.695Z, stopped at 14:58:49.666Z with error. The Groq chat completion request failed with `Client network socket disconnected before secure TLS connection was established`; model node attempted three subruns. No task output was produced, so the positive fallback is confirmed up to model input but emission of the service task remains unverified.
- Snapshots: `backups/bale_crm_2_t190_config_source_fallback_pretest_2026-10-13.json`; `backups/bale_crm_2_t190_execution2482_config_source_fallback_precleanup_2026-10-13.json`; `backups/bale_crm_2_t190_execution2482_config_source_fallback_postcleanup_2026-10-13.json`.
- **Cleanup/read-back PASS:** final version `14508a9c-7d5b-45e1-8d78-20c14c39f0cd`, updatedAt `2026-10-13T14:59:14.682Z`, 72 nodes / 90 edges, inactive/unpublished; all node configs and edges exactly match pretest. TEMP nodes disabled, original code/routes restored, prompt/model unchanged, Customer State cap 768, fail-closed Switch routes and disconnected Response Guard intact.
- Next: read current clean workflow, then retry T-190 only after Groq network recovery. Do not advance to T-191 until output contains all three expected tasks. No real-data I/O or outgoing message occurred.


## 8.59 T-189 — Source readiness gate (Execution 2481; 2026-10-13)

- Synthetic Planner plan: required `["asset_catalog","orphan_catalog"]`; optional `["policy_catalog"]`. orphan_catalog had a complete retrieval-ready domain config (record_id, retrieval, filter_fields, result_fields, task_types), but no entry in data_sources and no source property on its domain config.
- **PASS:** Execution 2481 ran 2026-10-13T14:53:33.242Z–14:53:35.657Z (2,415 ms). Captured model input included only asset_catalog|required and policy_catalog|optional; orphan_catalog was absent from available_domains and selected_domains. Output JSON contained exactly two tasks; `optional_domains=["policy_catalog"]`.
- Task Generator runtime 2,356 ms; model runtime 2,335 ms; 940 prompt / 602 completion tokens. Last node: Task Generator Agent. No downstream node or real I/O ran.
- Snapshots: `backups/bale_crm_2_t189_source_readiness_pretest_2026-10-13.json`; `backups/bale_crm_2_t189_execution2481_source_readiness_precleanup_2026-10-13.json`; `backups/bale_crm_2_t189_execution2481_source_readiness_postcleanup_2026-10-13.json`.
- **Cleanup/read-back PASS:** final version `32a2e7b0-6dff-4e1e-b8ec-bb60fc14c6d4`, updatedAt `2026-10-13T14:54:13.585Z`, 72 nodes / 90 edges, inactive/unpublished. All nodes and edges match pretest exactly; TEMP nodes/code/permanent routes restored; prompt/model unchanged; Customer State cap 768; fail-closed Switch and disconnected Response Guard preserved.
- Next T-190 tests config.source fallback when service_catalog is omitted from data_sources but domain_configs.service_catalog contains source and complete retrieval config.


## 8.58 T-188 — Partial domain configuration readiness (Execution 2480; 2026-10-13)

- Synthetic Planner plan: required `["asset_catalog","service_catalog"]`; optional `["policy_catalog"]`. service_catalog existed in `data_sources` and `domain_configs`, and had a source; its domain config deliberately lacked `retrieval`, `record_id`, and `result_fields`.
- **PASS:** Execution 2480 ran 2026-10-13T14:48:45.054Z–14:48:47.666Z (2,612 ms). Captured model input contained only asset_catalog|required and policy_catalog|optional, with available_domains exactly those two domains. service_catalog did not reach the model. Output JSON had exactly two tasks, and `optional_domains=["policy_catalog"]`.
- Task Generator runtime 2,526 ms; model runtime 2,509 ms; 943 prompt / 556 completion tokens. Last node: Task Generator Agent. No downstream node or real I/O ran.
- Snapshots: `backups/bale_crm_2_t188_partial_domain_config_pretest_2026-10-13.json`; `backups/bale_crm_2_t188_execution2480_partial_domain_config_precleanup_2026-10-13.json`; `backups/bale_crm_2_t188_execution2480_partial_domain_config_postcleanup_2026-10-13.json`.
- **Cleanup/read-back PASS:** final version `22ea72d8-bd4c-44ac-bcb2-b2809ba90556`, updatedAt `2026-10-13T14:49:02.149Z`, 72 nodes / 90 edges, inactive/unpublished. All nodes and edges match pretest exactly; TEMP nodes disabled, original code/permanent routes restored, prompt/model unchanged, Customer State cap 768, fail-closed routes intact and Response Guard disconnected.
- Next T-189 independently tests source readiness: orphan_catalog appears in domain_configs with record_id/retrieval/result_fields but has no data_sources entry and no config source; expected exclusion before the model call.


# Session Log — T-187

## Objective
Verify that Planner-selected domains absent from business configuration are filtered before the Task Generator model call.

## Fixture and execution
- Required: `["asset_catalog","ghost_catalog"]`; optional: `["policy_catalog","ghost_catalog"]`. Only asset_catalog and policy_catalog were configured.
- Execution 2479: manual, success; 2026-10-13T14:40:19.173Z–14:40:22.373Z; total 3,200 ms.
- Captured model input contained selected_domains only asset_catalog|required and policy_catalog|optional, and available_domains only asset_catalog/policy_catalog. ghost_catalog did not reach the model.
- Output JSON contained exactly two tasks: asset_catalog|required with Name `دفتر سبز A4`; policy_catalog|optional with Name `ضمانت سه‌ماهه`; `optional_domains=["policy_catalog"]`.
- Task Generator runtime 3,000 ms; model 2,979 ms; 949 prompt / 604 completion tokens. Last node: Task Generator Agent. No downstream node or real-data I/O ran.

## Snapshots
- Pretest: `backups/bale_crm_2_t187_unconfigured_domain_omission_pretest_2026-10-13.json`.
- Pre-cleanup: `backups/bale_crm_2_t187_unconfigured_domain_omission_precleanup_2026-10-13.json`.
- Post-cleanup: `backups/bale_crm_2_t187_execution2479_unconfigured_domain_omission_postcleanup_2026-10-13.json`.

## Cleanup/read-back — PASS
- Final live version: `1add1c7e-6086-447b-83c2-6640c02f8969`; updatedAt `2026-10-13T14:43:52.607Z`; 72 nodes, 90 edges; inactive/unpublished, activeVersionId=null, triggerCount=0.
- All 90 connections matched the pretest snapshot exactly; all nodes and node parameters matched exactly. Both TEMP nodes disabled; original TEMP Input code restored; `TEMP Caller Test Input → Identify Business` restored; temporary input → Task Generator removed; `Merge3 → Task Generator Agent → Enforce Configured Relation Filters` restored.
- Prompt/model settings unchanged; Customer State cap 768; Switch outputs 3/5 fail-closed; Response Guard has no outgoing connection.
- A prior cleanup attempt returned a connection error, but a successful fresh read proved it had not committed. A subsequent cleanup after that read applied six operations and passed full read-back. No write was repeated blindly.

## Next action — T-188
Test an incomplete but present domain config: required `["asset_catalog","service_catalog"]`; optional `["policy_catalog"]`. Configure asset_catalog/policy_catalog fully; include service_catalog in both data_sources and domain_configs but omit `retrieval`, `record_id`, and `result_fields` from service_catalog. Expected: service_catalog excluded before the model, exactly two tasks, optional_domains=`["policy_catalog"]`. Snapshot before changes; direct TEMP input to Task Generator with output terminal; preserve prompt/model; cleanup and compare all graph/node configuration against baseline.


## 8.56 T-186 — Required/optional overlap precedence (Execution 2478; 2026-10-13)

- Synthetic Planner arrays deliberately overlapped: required `["asset_catalog","help_catalog"]`; optional `["help_catalog","policy_catalog"]`. All three catalog domains had synthetic data sources, retrieval definitions, Name filters and result fields. No relation rules.
- **PASS:** Execution 2478 ran 2026-10-13T14:26:26.727Z–14:26:30.226Z (3,499 ms); Task Generator Agent call completed successfully, Groq model call took 2,697 ms and used 1,049 prompt / 638 completion tokens. Last node: Task Generator Agent. JSON output contained three unique tasks in order: asset_catalog|required / Name “دفتر آبی A5”; help_catalog|required / Name “ارسال فوری”; policy_catalog|optional / Name “بازگشت کالا”. Top-level `optional_domains=["policy_catalog"]`. The overlap was resolved using required-first role assignment in the existing input projection; help_catalog did not produce a duplicate task and did not remain optional.
- TEMP Input connected directly to Task Generator Agent; Agent output was terminal. Only TEMP Input, Task Generator Agent and Groq Chat Model2 ran. No relation enforcement, retrieval, downstream agents, or external data path ran. Task Generator prompt/model/temperature were unchanged.
- Snapshots: `backups/bale_crm_2_t186_required_optional_overlap_pretest_2026-10-13.json`; `backups/bale_crm_2_t186_execution2478_overlap_precleanup_2026-10-13.json`; `backups/bale_crm_2_t186_execution2478_overlap_postcleanup_2026-10-13.json`.
- **Cleanup/read-back PASS:** live version `7bdaa2dc-b5ce-4d4e-b734-c2dda809fae0`, updatedAt `2026-10-13T14:27:21.276Z`, 72 nodes, inactive/unpublished, zero triggers. The 90 edges matched the full pretest baseline with zero missing/extra. Both TEMP nodes disabled, original code and route restored, permanent Merge3 → Task Generator Agent → Enforce Configured Relation Filters chain restored. Agent parameters/prompt and model settings unchanged; Customer State cap 768 retained; fail-closed Switch outputs 3/5 intact; Response Guard disconnected from sender.
- No live lookup, customer data, Sheets/CRM/Qdrant I/O, outbound message, publication or activation.
- **Next T-187:** verify unconfigured selected domains are removed by the input projection before the Agent. Required `asset_catalog, ghost_catalog`; optional `policy_catalog, ghost_catalog`; configure only asset_catalog and policy_catalog. Expected two tasks and `optional_domains=["policy_catalog"]`. Keep prompt/model unchanged and output terminal.

## T-186 — Required/optional overlap precedence (BLOCKED before execution; 2026-10-13)

- Intended synthetic fixture: required domains `["asset_catalog","help_catalog"]`; optional domains `["help_catalog","policy_catalog"]`. Expected selected-domain projection should emit asset_catalog|required, help_catalog|required, policy_catalog|optional; expected Task Generator output `optional_domains=["policy_catalog"]`.
- Full pretest snapshot saved: `backups/bale_crm_2_t186_required_optional_overlap_pretest_2026-10-13.json` (commit `0154c16d8c46361c1e907d5ff7a801c0e7bedb2b`). It contains the full sanitized workflow definition, graph, fixture baseline, prompts and model settings. At snapshot time the live version was `815ccf87-5056-4010-a652-e50c7b661482`, 72 nodes, inactive/unpublished, zero triggers, 90 edges, with both TEMP nodes disabled.
- A first update request to configure the TEMP fixture/wiring returned a connection error. A subsequent live read confirmed that attempt had not committed. A second update request also returned a connection error; the next live `get_workflow_details` call failed. The state after the second request is **UNKNOWN**. Do not infer whether it committed.
- No execution was launched; there is no T-186 result to score. No real customer records or external I/O were used.
- Immediate continuation: retry only a fresh live read. Inspect workflow version, TEMP enabled states/code, all edges, Task Generator prompt/input expression, Task Generator model/temperature, Customer State 768-token cap and Response Guard sender edge. If current state is unchanged, reconcile to the pretest snapshot and then reapply the fixture once. If the fixture did commit, validate the terminal path and settings before executing. Do not write or execute until read-back succeeds.

## T-185 — Duplicate selected-domain normalization (Execution 2477; 2026-10-13)

- **Pretest baseline:** live version `6dc5baf1-2864-4f52-815c-c13144a55d3f`, 72 nodes, inactive/unpublished, zero triggers, 90 edges. Full workflow snapshot: `backups/bale_crm_2_t185_duplicate_domain_selection_pretest_2026-10-13.json`.
- **Fixture:** synthetic `User_ID=synthetic-t185`, required domain `asset_catalog`, optional domains deliberately repeated as `help_catalog, help_catalog, policy_catalog, help_catalog, policy_catalog`. All three generic catalog domains were configured with only a Name filter; no relation rules. The TEMP Input output was connected directly to Task Generator Agent, with the Agent output terminal.
- **Execution 2477 — PASS:** start 2026-10-13T14:02:02.419Z; stop 2026-10-13T14:02:05.885Z; 3,466 ms. Task Generator Agent 3,120 ms; Groq model call 3,097 ms; token usage 1,049 prompt / 533 completion. Execution status success, no errors, last executed node Task Generator Agent; only TEMP Caller Test Input, Task Generator Agent and Groq Chat Model2 ran.
- **Raw result contract:** valid JSON, exactly three tasks in order:
  1. `asset_catalog`, `required`, `Name="دفتر آبی A5"`
  2. `help_catalog`, `optional`, `Name="ارسال فوری"`
  3. `policy_catalog`, `optional`, `Name="بازگشت کالا"`
  `optional_domains=["help_catalog","policy_catalog"]`. The existing input projection's Set-based deduplication removed repeated selected names before the LLM call; no duplicated tasks/domains were emitted.
- No Task Generator prompt, model, temperature, or token configuration changed. No downstream node, real retrieval, live data I/O or sender path ran.
- Pre-cleanup snapshot: `backups/bale_crm_2_t185_execution2477_duplicate_domains_precleanup_2026-10-13.json`. Post-cleanup snapshot: `backups/bale_crm_2_t185_execution2477_duplicate_domains_postcleanup_2026-10-13.json`.
- **Cleanup and live read-back PASS:** version `815ccf87-5056-4010-a652-e50c7b661482`, updatedAt `2026-10-13T14:03:23.639Z`, 72 nodes, inactive/unpublished, `activeVersionId=null`, zero triggers. All 90 edges exactly matched the full pretest snapshot, no missing or extra edges. TEMP Caller Test Trigger and Input disabled; original Input code restored exactly to `return [{ json: { User_ID: '100001', User_Message: 'تعویض روغن موتور برای پژو 206', User_Profile: 'gholi' } }];`; Input → Identify Business restored; temporary Input → Task Generator edge removed; `Merge3 → Task Generator Agent → Enforce Configured Relation Filters` restored. Prompt/Agent parameters and both model settings matched the pretest baseline. Task Generator remains `openai/gpt-oss-120b`, temperature 0.1, no dedicated token cap; Customer State cap remains 768. Switch outputs 3 and 5 still fail closed to Unsupported Domain Lookup; Response Guard has no outgoing sender edge. No live customer records, Sheets/CRM/Qdrant I/O, outbound messages, publication or activation.
- **Next T-186:** generic required/optional overlap precedence. Use the same synthetic three-domain fixture with required `asset_catalog, help_catalog` and optional `help_catalog, policy_catalog`; verify `help_catalog` appears once as required and top-level `optional_domains` contains only `policy_catalog`. Keep prompt/model/config fixed, take a pretest snapshot, keep output terminal, and clean up/read back immediately.


## T-184 — Two optional domains retain order and uniqueness (Execution 2476; 2026-10-13)

- **Pretest baseline:** version `5ebd54b6-2074-4c02-8275-a03b7d8defd9`, 72 nodes, inactive/unpublished, zero triggers, 90 permanent graph edges. Snapshot: `backups/bale_crm_2_t184_optional_domains_order_pretest_2026-10-13.json`.
- **Synthetic fixture:** `User_ID=synthetic-t184`; selected required domain `asset_catalog` plus optional `help_catalog` and `policy_catalog`. Message: “لطفاً کالای «دفتر آبی A5» رو پیدا کن، راهنمای «ارسال فوری» و سیاست «بازگشت کالا» رو هم بررسی کن.” Only configured Name filters were permitted. TEMP Input connected directly to Task Generator Agent, whose output was terminal.
- **Execution 2476 PASS:** 2026-10-13T13:41:13.742Z–13:41:16.981Z, total 3,239 ms; Task Generator Agent 3,120 ms; Groq model call 3,097 ms. Last executed node: Task Generator Agent. Output JSON had exactly three tasks in order: asset_catalog / required / Name “دفتر آبی A5”; help_catalog / optional / Name “ارسال فوری”; policy_catalog / optional / Name “بازگشت کالا”. The top-level `optional_domains` was exactly `["help_catalog","policy_catalog"]`, matching optional task order with no duplicates. No errors.
- Task Generator prompt/model/temperature were unchanged. No relation enforcement, lookups, or downstream agents ran.
- Pre-cleanup snapshot: `backups/bale_crm_2_t184_execution2476_optional_domains_order_precleanup_2026-10-13.json`. Post-cleanup snapshot: `backups/bale_crm_2_t184_execution2476_optional_domains_order_postcleanup_2026-10-13.json`.
- **Cleanup/read-back PASS:** live version `6dc5baf1-2864-4f52-815c-c13144a55d3f`, updatedAt `2026-10-13T13:42:06.882Z`, inactive/unpublished, `activeVersionId=null`, zero triggers, 72 nodes. All 90 graph edges match the pretest baseline with zero missing/extra; TEMP nodes disabled; original TEMP Input code and route to Identify Business restored; Merge3 → Task Generator Agent → Enforce Configured Relation Filters restored. Task Generator systemMessage length 2,941 and optional-domain contract persist; model remains openai/gpt-oss-120b at temperature 0.1 with no dedicated token cap; Customer State remains capped at 768; fail-closed outputs 3/5 intact; Response Guard has no sender connection. No real lookup, external data I/O, message sending, publishing, or activation.
- **Next T-185:** test duplicate selected-domain normalization using only the synthetic generic three-domain fixture. Duplicate one or both optional domain names in Planner output and verify the input expression deduplicates selected/available domains before Task Generator; task output and `optional_domains` should contain each selected optional domain once and in order. Keep prompt/model/config fixed and output terminal.


## T-170 — Task Generator 768-token probe: first attempt timed out, retry succeeded (Execution 2462; 2026-10-13)

- **Pretest state:** version `92ef7c24-4cb1-4064-98a6-6b64ef1360fa`, 72 nodes, inactive/unpublished, clean graph; Customer State model's tested 768 cap was retained, Task Generator model still had only model + temperature. Snapshot: `backups/bale_crm_2_t170_task_generator_token_cap_pretest_2026-10-13.json`.
- **Synthetic fixture:** `SYNTH-T170`, request `فشار کاری استاندارد مدل X چقدر است؟`, Planner output pinned as `planner_status=ready`, required domain `technical_specs`, optional domains empty. Business configuration had only synthetic technical_specs source, configured record ID/filters/fields and task type search. TEMP input connected directly to Task Generator Agent. Its output was disconnected; no Switch, retrieval, data source or sender could run.
- **One variable:** `Groq Chat Model2.options.maxTokensToSample=768`, which differs from the schema default of 4096. No prompt, temperature or other model setting changed.
- **Execution 2462:** workflow execution status `success`, 11:46:53.255–11:48:00.412Z. The first `Groq Chat Model2` run errored after 59,996 ms with `Request timed out`; the second run succeeded in 2,054 ms with 385 completion tokens (737 prompt, 1,122 total). `Task Generator Agent` succeeded overall in 67,085 ms due to recovery/retry and emitted one task. Therefore the smaller cap did not prevent the first-call timeout; the retry eventually recovered.
- **Output contract/fidelity note:** `{"tasks":[{"domain":"technical_specs","task_role":"required","task_type":"search","mission":"Retrieve standard pressure specification for Model X","filters":{"Model":"X","Specification":"Standard Pressure"}}],"optional_domains":[]}`. It produced one task for the only selected domain, but the exact filter values may be lossy: `Model` became `X` rather than `Model X`, and `Specification` was normalized to `Standard Pressure` rather than retaining the complete requested phrase. Record this for a separate field-preservation regression; no prompt change made here.
- **Cleanup/read-back:** an eight-operation atomic update restored TEMP Input→Identify Business, Merge3→Task Generator Agent and Task Generator Agent→Enforce Configured Relation Filters; original TEMP fixture restored and TEMP nodes disabled. Task Generator model parameters returned to `{"model":"openai/gpt-oss-120b","options":{"temperature":0.1}}` (no token cap). Customer State `maxTokensToSample=768` remains. Post-cleanup live version `93cd467d-ec56-403e-8fe0-a2cab4fa547b`, 72 nodes, inactive/unpublished, zero triggers. Connection-set diff against baseline: zero missing/extra edges; fail-closed routes retained; Guard sender absent.
- **Post-cleanup snapshot:** `backups/bale_crm_2_t170_execution2462_task_generator_768_postcleanup_2026-10-13.json`.
- **Safety:** only synthetic input; no real Lookup, Sheets/CRM/Qdrant operation, outbound message, activation or publication.
- **Decision/next:** do not retain the cap on Task Generator; the retry path already recovered, but latency remains unresolved. Next run a single synthetic assertion for exact Task Generator field/filter preservation, with no simultaneous prompt/model parameter changes.

## T-169 — Customer State model with 768-token budget succeeded; cleanup verified (Execution 2461; 2026-10-13)

- **Before-state Snapshot:** version `623c31ec-1444-4e58-9d86-a301542ed160` at the start of the 768-token comparison, 72 nodes, inactive/unpublished. Snapshot `backups/bale_crm_2_t169_customer_state_768_token_cap_pretest_2026-10-13.json`.
- **Hypothesis:** test an intermediate `maxTokensToSample=768` on the same synthetic Customer State input after 512 succeeded and 4096 timed out. No prompt, temperature, request or graph behavior changed during this parameter comparison.
- **Execution 2461 — PASS:** started 11:43:20.185Z, stopped 11:43:22.931Z. `Groq - Customer State [GPT-OSS-120B]` completed in 2,681 ms with 495 completion tokens (615 prompt, 1,110 total). `Customer State & Style Analyst` completed in 2,690 ms and returned valid JSON with five relevant facts, no human handoff and sales intensity none.
- **Comparison evidence:** Execution 2459 at 512 completed in 2,410 ms with 443 completion tokens; Execution 2460 at 4096 failed after 60,000 ms with `Request timed out`. Same synthetic request and context, same model and temperature. This supports the token-budget hypothesis for this node, but does not establish that all future timeouts have the same cause.
- **Decision:** retain only `Groq - Customer State [GPT-OSS-120B].options.maxTokensToSample=768`. The output was under budget and valid; this gives more headroom than 512. No prompt, temperature, or other model was changed.
- **Cleanup/read-back:** 9-operation atomic update removed TEMP Input→Build Answer Context, restored TEMP Input→Identify Business and three Build Answer Context branches (CRM Question Prioritizer, IF Product Requested, IF Service Requested), restored Customer State→Merge Answer Analyses and original TEMP code, and disabled TEMP nodes. Live version `92ef7c24-4cb1-4064-98a6-6b64ef1360fa`, updatedAt `2026-10-13T11:44:08.248Z`, 72 nodes, inactive/unpublished. Connection-set diff against clean baseline: no missing/extra edges. Snapshot `backups/bale_crm_2_t169_execution2461_customer_state_768_postcleanup_2026-10-13.json`.
- **Safety:** only synthetic input; no lookup/Sheets/CRM/Qdrant I/O, outbound messages, publish or activation.
- **Next:** independently test `Task Generator Agent` with max token budget 768 and synthetic Planner output, no downstream retrieval branch, before any other model settings are changed.

## T-168 — Customer State default 4096-token comparison timed out (Execution 2460; 2026-10-13)

- Same direct synthetic fixture and graph as T-167; changed only `Groq - Customer State [GPT-OSS-120B].options.maxTokensToSample` from 512 to 4096 (node-schema default).
- Execution 2460 started at 11:41:12.820Z and stopped at 11:42:12.933Z with error `Request timed out` in `Customer State & Style Analyst` / `Groq - Customer State [GPT-OSS-120B]`; model execution time was 60,000 ms.
- No other model, agent, Lookup, sender or I/O path ran. This is the default-budget comparison for T-167/T-169 and supports a bounded output-token test on this node; not proof of general causality on its own.
- Pretest snapshot: `backups/bale_crm_2_t168_customer_state_default_token_cap_pretest_2026-10-13.json`. The test setup was retained for the next 768-token probe and subsequently cleaned up under T-169.


## T-167 — Customer State model with 512-token budget succeeded (Execution 2459; 2026-10-13)

- One-variable probe on synthetic input `SYNTH-T167`, routed directly through Build Answer Context to Customer State & Style Analyst; CRM Question Prioritizer, product/service branches and all downstream agents were disconnected for this isolated test.
- Changed only `Groq - Customer State [GPT-OSS-120B].options.maxTokensToSample=512`. The model call succeeded in 2,410 ms, returned valid JSON, and used 443 completion tokens (615 prompt, 1,058 total). Agent completed in 2,550 ms.
- This success was not yet treated as a durable fix: the answer nearly filled the token limit. T-168 compared 4096 on the same fixture and timed out; T-169 then tested 768.
- Pretest snapshot: `backups/bale_crm_2_t167_customer_state_token_cap_pretest_2026-10-13.json`.


## T-166 — Mocked answer-tail validation from Build Answer Context through Response Guard (Execution 2458; 2026-10-13)

- **Before-state snapshot:** live version `24b9bf51-210b-4033-bedc-81210cdcece2`, 72 nodes, inactive/unpublished. `backups/bale_crm_2_t166_mocked_answer_tail_pretest_2026-10-13.json`.
- **Hypothesis:** if four LLM-agent outputs are fixed to valid synthetic contracts, the code-based answer tail should preserve a required technical_specs retrieval error and Guard should disclose it without needing live model calls.
- **Fixture:** synthetic user `synthetic-t166`, request `فشار کاری استاندارد مدل X چقدر است؟`; requested domain `technical_specs`; required retrieval `error`, zero records/results, source error `unsupported_lookup_route`, no source records or evidence. TEMP Caller Test Input was routed directly to Build Answer Context for the test. All real Lookup routes were unreachable.
- **Mocks/pins:** outputs for Customer State & Style Analyst, CRM Question Prioritizer, Response Strategy Agent and Response Writer Agent were supplied as JSON contracts through test pin data. All 18 nodes reported by prepare_test_pin_data as having no output schema—including Groq model nodes and TEMP trigger—received pin data. The AI-agent outputs themselves were also pinned, so no Groq generation was required for this execution.
- **Execution 2458 — PASS WITH LIMITATIONS:** manual test succeeded at 11:34:41.490–11:34:42.074Z; last node was Response Guard. Build Answer Context, IF Product Requested, IF Service Requested, both Skip Evidence branches, Merge Answer Analyses, Build Response Planning Context and Build Response Writer Context executed successfully. The actual Response Guard executed successfully.
- **Final output:** `اطلاعات فشار کاری مدل X در داده‌های فعلی قابل تأیید نیست.\n\nبه‌دلیل خطا در بازیابی اطلاعات، نمی‌توانم این بخش از درخواست را تأیید کنم.`; `answer_status=unable_to_verify`, `guard.status=review_required`. Guard checks: `answer_nonempty`, `required_retrieval_error_requires_review`, `retrieval_status_disclosed`, `retrieval_status_checked`, `evidence_ids_checked`. Diagnostics included `lookup_error`, `incomplete_coverage`, `required_retrieval_incomplete`, `required_retrieval_error_requires_review`, and `retrieval_status_disclosure_added`.
- **Cleanup/read-back:** 5-operation atomic update removed TEMP Input→Build Answer Context, restored TEMP Input→Identify Business, restored original TEMP input JS, and disabled TEMP Trigger/Input. Live version `7daef16b-387f-47dc-862e-a008111efe13`, updatedAt `2026-10-13T11:35:26.897Z`, 72 nodes, inactive/unpublished, zero triggers. Exact connection comparison against pretest baseline found no missing or extra edges. Fail-closed Switch outputs 3/5 and Response Guard's unconnected sender state preserved.
- **Post-cleanup snapshot:** `backups/bale_crm_2_t166_execution2458_mocked_answer_tail_postcleanup_2026-10-13.json`.
- **Limitations:** pinning models/agent outputs tests deterministic downstream contracts, not the live LLM's semantic behavior and not a single full Planner-to-Guard production-like path. No Sheets/CRM/Qdrant I/O, real lookup, outbound message or publish/activation occurred.
- **Next:** inspect installed Groq Chat Model node parameter schema/options and 60-second timeout error signatures from executions 2456/2457. Avoid prompt/routing changes; if timeout configuration is supported, test one isolated model-node setting with synthetic input after a new snapshot.

## T-165 — Direct synthetic technical_specs routing verified; downstream model timeout (Execution 2457; 2026-10-13)

- **Pretest state:** version `f8af441d-4824-40c4-9ac8-052cfc48082e`, 72 nodes, inactive/unpublished, TEMP nodes disabled. Snapshot: `backups/bale_crm_2_t165_direct_switch_technical_specs_pretest_2026-10-13.json`.
- **Fixture:** synthetic-only `SYNTH-T165` request `فشار کاری استاندارد مدل X چقدر است؟` with one `planner_tasks` item: domain/route `technical_specs`, role required, task type search. The fixture entered Switch directly to isolate routing from Planner/Task Generator timeouts. Switch outputs 0/1/2/4 were disconnected during the test; output 3 and fallback 5 stayed connected to `Unsupported Domain Lookup`. The fixture also fed Merge Planner Context input 0. No real lookup path or sender was connected.
- **Routing assertions — PASS:** Execution 2457 started 11:17:59.564Z and failed/stopped 11:18:59.836Z. The Switch runData proves output index 3 contained exactly one item; outputs 0, 1, 2, 4 and 5 were empty. `Unsupported Domain Lookup` ran with source `Switch` output 3, domain `technical_specs`, status `unsupported`, count 0 and empty records; it returned `unsupported_lookup_route` and explicitly said no external lookup was attempted.
- **Retrieval/context assertions — PASS:** `Knowledge Builder` completed with contract `retrieval-aggregation/1.0.0`, overall retrieval `failed`, required technical_specs status `error`, failed domain `technical_specs`, count 0, and source error preserved. `Build Answer Context` completed with `answer-context/0.1.0`, reported the requested required lookup error, and preserved the task/identity.
- **Downstream integration — BLOCKED:** `Customer State & Style Analyst` timed out after 60,017 ms with `Request timed out.`; Strategy, Writer and Guard did not execute. So T-165 proves routing and context/error aggregation, not a complete technical_specs answer-to-Guard run. Execution 2456 previously hit a separate timeout at Task Generator Agent after Planner succeeded; do not repeat the same full LLM route without changing the isolation strategy.
- **Cleanup & read-back:** a 10-operation atomic update restored TEMP input code/route and disabled TEMP nodes, removed two temporary connections, and restored Switch outputs 0/1/2/4. Fresh live read-back shows version `24b9bf51-210b-4033-bedc-81210cdcece2`, updatedAt `2026-10-13T11:19:11.712Z`, 72 nodes, inactive/unpublished, zero triggers; fail-closed output 3 and output 5 remain, Guard has no sender edge.
- **Snapshots/result:** `backups/bale_crm_2_t165_direct_switch_technical_specs_pretest_2026-10-13.json`; `backups/bale_crm_2_t165_execution2457_direct_switch_precleanup_2026-10-13.json`; `backups/bale_crm_2_t165_execution2457_live_postcleanup_2026-10-13.json`; `backups/bale_crm_2_t165_execution2457_route_evidence_2026-10-13.json`.
- **Safety:** only synthetic data; no real Product/Service/CRM Lookup, Sheets/CRM/Qdrant operation, outbound message, publication or activation. Existing regression suite remains preserved.
- **Next:** address intermittent LLM timeouts or use a validated mock/pinned output strategy for AI nodes, one hypothesis at a time. Do not modify the confirmed Switch route or connect technical_specs to Product Lookup without an evidence-backed source contract.


## T-164 — Synthetic technical_specs route attempt timed out before Switch; cleanup verified (Execution 2456; 2026-10-13)

- **Pretest baseline:** version `22da85e7-ad71-4ea6-91c4-c638a092f0ab`, 72 nodes, inactive/unpublished, TEMP nodes disabled. Snapshot: `backups/bale_crm_2_t164_technical_specs_pretest_2026-10-13.json`.
- **Fixture:** synthetic ID `SYNTH-T164`, request `فشار کاری استاندارد مدل X چقدر است؟`, with `technical_specs` as the only configured/available domain. Switch routes 0/1/2/4 were isolated to prevent real Lookup execution; route 3 and fallback 5 remained connected to `Unsupported Domain Lookup`.
- **Execution 2456 — BLOCKED before route:** Planner Agent completed and selected `technical_specs` as the sole required domain. `Task Generator Agent` then failed with `NodeOperationError: Request timed out.` Execution status is `error`, stoppedAt `2026-10-13T11:10:41.936Z`, lastNodeExecuted `Task Generator Agent`. The run never reached Build Final Tasks, Split Out, Switch, Unsupported Domain Lookup, Knowledge Builder, Strategy, Writer or Guard. Therefore execution 2456 neither passes nor fails the Switch output-3 route.
- **Execution isolation:** no real Product/Service/CRM Lookup, Sheets/CRM/Qdrant I/O or outbound sender ran. Groq model inference for Planner completed; Task Generator model call timed out. Do not repeat the same full-planner test without addressing its timeout.
- **Cleanup:** snapshot of the active test setup was saved before cleanup as `backups/bale_crm_2_t164_execution2456_running_precleanup_2026-10-13.json`. A 13-operation atomic update removed five temporary direct-fanout connections, restored Switch outputs 0/1/2/4 and the TEMP Input→Identify Business route, restored original TEMP input code, and disabled both TEMP nodes. Post-cleanup snapshot: `backups/bale_crm_2_t164_execution2456_live_postcleanup_2026-10-13.json`.
- **Post-cleanup read-back:** version `f8af441d-4824-40c4-9ac8-052cfc48082e`, 72 nodes, inactive/unpublished, zero triggers. Switch output 3 (`technical_specs`) and output 5 (fallback) remain routed to `Unsupported Domain Lookup`; original product/service/CRM routes and Merge connections are restored; Guard remains unconnected to a sender.
- **Next:** perform an isolated synthetic test starting directly at Switch with a well-formed `planner_tasks` object, bypassing only Planner and Task Generator so a repeat model timeout cannot prevent the routing assertion. Save a new pretest snapshot and keep all real retrieval branches disconnected during the attempt.

## T-163 — Workspace unsupported-domain fallback integration and cleanup (Execution 2455; 2026-10-13)

- **Pre-cleanup live version:** `db52b1b3-4388-4dff-8f3a-f1cf0c618d57`, updatedAt `2026-10-13T10:21:34.743Z`, 72 nodes, inactive/unpublished, zero triggers. Execution 2455 ran 10:26:00.431–10:26:13.695Z.
- **Synthetic input:** `نرخ اجاره ساعتی اتاق جلسه آبی چنده؟`, synthetic workspace domain and test-only user/customer context. Planner selected `workspace` as its sole required domain. Task route was `workspace`.
- **Execution result:** Switch output index 5 (fallback) reached `Unsupported Domain Lookup`; it returned `lookup_route_status=unsupported`, zero records and `unsupported_lookup_route`, explicitly stating no external lookup was attempted. Knowledge Builder marked required workspace retrieval as error/failed, count 0. Strategy and Writer returned `unable_to_verify`, with the writer stating current data cannot verify the rate. Response Guard added the retrieval-failure disclosure, retained `unable_to_verify`, and set `review_required` with checks `answer_nonempty`, `required_retrieval_error_requires_review`, `retrieval_status_disclosed`, `retrieval_status_checked`, `evidence_ids_checked`.
- **Safety/limitation:** during execution, TEMP input fed the synthetic request directly into planner/merge branches; Switch outputs 0/1/2/4 and child-lookup merge edges had been temporarily disconnected. No real Product/Service/CRM Lookup, Sheets/CRM/Qdrant I/O or outbound sender ran. LLM inference did run on synthetic context. This proves the catch-all path is fail-closed; it is not a generic successful retrieval test and did not exercise the technical_specs rule.
- **Cleanup was initially incomplete:** live read-back found both TEMP nodes enabled; TEMP input fixture/fan-out remained; Switch outputs 0/1/2/4 and 10 other baseline connections were missing. The current live snapshot was first saved as `backups/bale_crm_2_t163_execution2455_live_precleanup_2026-10-13.json` before cleanup.
- **Cleanup operation:** one atomic 24-operation workflow update removed five temporary fan-out edges, restored the original TEMP input code and disabled both TEMP nodes; restored the 16 missing baseline edges, including Product/Service/CRM route edges, Lookup→Merge edges, Merge2→Merge Planner Context and If→Planner/Merge inputs. Preserved the intended T-163 patch: the added `Unsupported Domain Lookup` node, Switch `fallbackOutput=extra`, output 3 (`technical_specs`) → Unsupported Domain Lookup, output 5 (catch-all) → Unsupported Domain Lookup, and Unsupported Domain Lookup → Merge Planner Context.
- **Post-cleanup read-back:** version `22da85e7-ad71-4ea6-91c4-c638a092f0ab`, updatedAt `2026-10-13T10:58:47.614Z`, 72 nodes, inactive/unpublished, zero triggers. TEMP nodes are disabled, original code/Identify Business route restored, Switch outputs 0/1/2/4 and required Merge/If edges restored, Merge has 3 inputs, Response Guard has no outgoing edge. Snapshot: `backups/bale_crm_2_t163_execution2455_live_postcleanup_2026-10-13.json`.
- **T-163 status:** PASS WITH LIMITATIONS for catch-all fail-closed routing and correct abstention/Guard handling. The live patch is retained. No publishing/activation or real I/O was performed.
- **Next:** separately runtime-test the `technical_specs` output-3 route using a synthetic-only fixture and isolated Lookup paths; expected behavior remains fail-closed until a source-driven retrieval contract exists.

## T-162 — Synthetic Planner-to-Response-Guard integration — PASS WITH LIMITATIONS (2026-10-13)

- **Execution 2454:** manual execution succeeded, 10:11:26.718–10:11:44.423Z. Synthetic Persian price request was passed to the live Planner Agent. Planner selected product; Task Generator emitted exactly one required product search task; Build Final Tasks normalized its route to `product`; Switch reached the mocked lookup node; Knowledge Builder reported required retrieval complete/success with exact synthetic ID `SYNTH-T162-P1`; Strategy/Writer returned a complete answer and Guard passed.
- **Final answer:** `قیمت دفتر طراحی A3 برابر با 89,000 تومان است.` Guard checks: answer_nonempty, configured_currency_applied_to_source_prices, retrieval_status_checked, evidence_ids_checked.
- **Mocking/safety:** `Skip Product Evidence` was temporarily repurposed to return one synthetic record; Switch product output was redirected to it. Service/CRM/CRM-assisted Switch branches were temporarily disconnected so no real child Lookup workflow could execute. No Sheets reads/writes, Product/Service/CRM gateway, CRM/Qdrant, or outbound messages occurred; Groq LLM calls were used.
- **Cleanup/read-back PASS:** current live version `b29fb47e-9350-4f73-ae3d-7d012cd06ed9`, 71 nodes, inactive/unpublished, zero triggers. Both TEMP nodes disabled; original TEMP input code and Identify Business route restored; original Skip Product Evidence code and Merge Answer Analyses route restored; Merge numberInputs=3; Lookup→Merge edges and Switch outputs 0/1/2/4 restored; all temporary edges removed; Response Guard still has no outgoing sender connection.
- **Scope limitation:** this tests Planner-to-Guard with synthetic input and mocked product retrieval. It does not run Validator/Parser/If in the same execution (T-159 tested that decision branch separately) and does not test generic domain retrieval.
- **Remaining route gap:** `technical_specs` Switch output 3 has no outgoing connection; arbitrary configured domains such as `workspace` have no generic route. Product and Service Lookup each use fixed endpoints/result schemas; do not route generic records into them by guess.
- **Snapshots:** `backups/bale_crm_2_t162_planner_to_guard_pretest_2026-10-13.json`; `backups/bale_crm_2_t162_planner_to_guard_execution2454_postcleanup_2026-10-13.json`.
- **Next:** define an evidence-backed source-driven generic Lookup/Gateway contract. In the meantime, implement a fail-closed unsupported-domain path so unsupported tasks do not silently vanish at Switch. Do not connect input or sender channels yet.

## Historical checkpoint — T-161 read-only scope and routing audit (2026-10-13)

- **Scope correction from user:** `bale_crm` / `AmF6qbmcUcx46BqE` is a legacy workflow and is explicitly out of scope. Do not request MCP access to it, inspect it, activate it or publish it. All remaining work is on `bale_crm 2` / `5JoiNHqrA5YFLnYS`.
- **Current live target read-back:** version `263c2b57-d714-43ec-8785-77b82abf85f0`, updatedAt `2026-10-13T09:03:21.987Z`, 71 nodes, inactive/unpublished, `activeVersionId=null`, `triggerCount=0`. TEMP Caller Test Trigger/Input remain disabled; Response Guard has no outgoing connection, as final sending is deferred. No workflow mutation/execution occurred during T-161.
- **Answer-generation subgraph evidence:** T-158 synthetic regression suite passed mixed-domain response (Execution 2449, 25/25) and missing requested field (Execution 2451, 17/17). Execution 2450 passed the truncated-product assertions (25/25) with the expected `partial` answer and `review_required` Guard for incomplete coverage. This validates key answer-layer behaviors; it does not prove the full upstream runtime path.
- **T-159 validator tests:** Execution 2452 passed the direct-reply decision; Execution 2453 passed the planner decision through Request Validator → Parse Validator Output → Merge2 → If. Both intentionally stopped before Planner Agent/retrieval.
- **T-161 static graph result:** a graph path exists from Request Validator through the answer nodes to Response Guard, and a graph path exists from If via planner/task construction and the Product Lookup branch to Response Guard. This was a topology/read-only check, not an end-to-end execution.
- **Confirmed routing gap:** Switch has a `technical_specs` condition at output index 3, but output 3 has no outgoing main connection. Build Final Tasks can set `execution_route=technical_specs`; Knowledge Builder also declares `technical_specs`, but the route has no lookup target. Do not guess-connect it to Product Lookup. Other configured generic domains also need an explicit routing contract before generic end-to-end claims.
- **T-161 audit record:** `backups/bale_crm_2_t161_readonly_scope_and_routing_audit_2026-10-13.json`.
- **Safety:** no Sheets reads/writes, CRM/Qdrant I/O, external retrieval, outbound messages, publishing, activating, or workflow edits during T-161.
- **Next action:** continue only on `bale_crm 2`. Define and test the lookup contract for `technical_specs` and any intended generic domains before changing routing; then run a synthetic planner-to-Response-Guard validation with lookup outputs mocked. Keep real input-channel and sender wiring deferred.


- **Currency finding:** historical Execution 2287 input from Load Business Profile contained business_id=A001 but no price_currency_unit key. Build Business Profile then injected تومان via its pilot-only fallback. The T-088 report explicitly labels this fallback user-approved for A001 and says Business_Config_Master was not written. This confirms the fallback is currently carrying the pilot behavior in that saved execution; it does not prove the sheet schema today.
- **Decision:** do not remove the fallback. Without an authoritative schema/config update and populated price_currency_unit value, removing it would cause A001 prices to become unresolved. No live Google Sheet was read or modified during this audit.
- **Entrypoint finding:** read-only workflow search returned a candidate workflow named bale_crm (ID AmF6qbmcUcx46BqE), inactive, triggerCount=1, availableInMCP=false. get_workflow_details was rejected because this workflow is not available in MCP. The candidate may or may not call bale_crm 2; its graph was not inspectable, so no relationship is asserted. bale_crm 2 itself remains inactive/unpublished with zero triggers.
- **Audit record:** backups/bale_crm_2_t160_readonly_currency_and_entrypoint_audit_2026-10-13.json.
- **Next (superseded by T-161):** the user clarified that `bale_crm` is the old workflow and out of scope. Do not request MCP access to it. Keep the A001 fallback until authoritative currency configuration is established. No external I/O, messages or workflow execution occurred in T-160.

## Historical checkpoint — T-160 read-only currency and entrypoint audit (2026-10-13)

## T-159 validator/parser structural repair and isolated branch tests — PASS WITH LIMITATIONS (2026-10-13)

- **Read-only finding:** live Request Validator had no outgoing main edge and Parse Validator Output had no incoming edge, despite Parser feeding Merge2 input 1. The answer-layer tests had bypassed this path.
- **T-159-R1 / Execution 2452 — PASS:** temporary single-edge test plus synthetic casual input «سلام، ممنون». Request Validator returned direct_reply/casual_message; Parser, Merge2 and If executed with the exact decision. Only the TEMP input, Request Validator, Parser, Merge2 and If ran. Planner/retrieval/send paths were isolated.
- **Permanent repair:** added exactly one main connection, Request Validator output 0 → Parse Validator Output input 0. No node parameters or disabled states changed. The Parse Validator Output DISCONNECTED_NODE warning disappeared; the unrelated Edit Fields warning remained.
- **T-159-R2 / Execution 2453 — PASS:** synthetic «قیمت دفتر طراحی A3 چنده؟» returned planner/business_request; Parser and Merge2 preserved the decision; If output 0 received one item. Planner Agent and downstream retrieval branches were isolated, so no Planner Agent/retrieval node ran.
- **Cleanup/read-back PASS:** final version 263c2b57-d714-43ec-8785-77b82abf85f0, updatedAt 2026-10-13T09:03:21.987Z, inactive/unpublished, 71 nodes, zero triggers. Both TEMP nodes disabled; original Input code and route to Identify Business restored; permanent Validator→Parser edge retained; Merge2 and If routes restored. No Sheets/CRM/Qdrant I/O, external retrieval, outbound messages or publishing occurred.
- **Snapshots:** backups/bale_crm_2_t159_validator_branch_pretest_2026-10-13.json; backups/bale_crm_2_t159_execution2452_precleanup_2026-10-13.json and backups/bale_crm_2_t159_execution2452_postcleanup_2026-10-13.json; backups/bale_crm_2_t159_validator_edge_postpatch_2026-10-13.json; backups/bale_crm_2_t159_planner_branch_pretest_2026-10-13.json; backups/bale_crm_2_t159_planner_branch_execution2453_precleanup_2026-10-13.json and backups/bale_crm_2_t159_planner_branch_execution2453_postcleanup_2026-10-13.json.
- **Scope:** PASS WITH LIMITATIONS. Validator, Parser, Merge2 and If were tested in isolation. Full planner/retrieval path and production entrypoint remain unverified. Leave the workflow inactive.
- **Next action:** continue a read-only audit of remaining genericity/contract gaps. Do not repeat T-158/T-159 without new failure evidence. Build Business Profile still has the temporary A001→تومان fallback. T-088 records this as explicitly approved for the pilot and notes Business_Config_Master was not written. Do not remove the fallback until an authoritative source/config contract shows the explicit price_currency_unit field is present and populated; no live Sheet read/write is permitted in this audit.


## T-158 initial hypothesis and connection failure (historical; superseded after reconnection)

- The initial investigation correctly identified two Strategy ledger defects in executions 2447–2448 and prepared a one-node generic rule for `Response Strategy Agent.options.systemMessage`. At that time, n8n reads failed and the target version could not be reconciled, so mutation was paused.
- This was a temporary checkpoint, not the final project status. Subsequent live read-back found the rule already present; the exact prepared prompt matched the live append. Executions 2449, 2450 and 2451 then completed the planned synthetic regression suite. See the latest T-158 resolution at the top of this log and the linked pre/post-cleanup snapshots.


## T-157-R2 — product incomplete-coverage regression — Execution 2448 — PASS WITH LIMITATION (2026-10-13)

- **Fixture:** exact T-142 synthetic truncation envelope; six matching IDs, five records supplied, one omitted.
- **Execution 2448:** success, `2026-10-13T07:39:16.678Z`–`2026-10-13T07:39:28.565Z`; all partial-coverage assertions passed. Product Evidence retained `result_count=6`, `included_count=5`, `truncated=true`, explicit limitation and `incomplete_coverage`. Strategy/Writer stayed `partial`; Writer retained the visible price and diagnostic; Guard added the disclosure and returned `review_required`. No omitted-row facts invented.
- **Strategy ID limitation:** `selected_product_ids` included `SYNTH-PROD-A4-R4` instead of source ID `SYNTH-PROD-A3-R4`. The Strategy `sections_to_cover` and `evidence`, plus Writer/Guard evidence, used the correct ID; Guard found no invalid final ID. Next generic Strategy rule should align selected-ID arrays with source-backed evidence IDs.
- **Cleanup/read-back PASS:** version `d35dcd1b-991d-46ce-bb3c-550d1a6f335c`, updatedAt `2026-10-13T07:40:27.433Z`; inactive/unpublished, zero triggers, TEMP disabled/restored, original route restored, Guard disconnected.
- **Snapshots:** `backups/bale_crm_2_t157_product_coverage_regression_preflight_2026-10-13.json`, `backups/bale_crm_2_t157_product_coverage_execution2448_precleanup_2026-10-13.json`, `backups/bale_crm_2_t157_product_coverage_execution2448_postcleanup_2026-10-13.json`.

## T-157-R1 — mixed-domain regression — Execution 2447 — PASS WITH LIMITATION (2026-10-13)

- **Fixture:** `backups/bale_crm_2_t155_mixed_domain_preflight_2026-10-13.json`; request asks for workspace hourly rate and course-session available seats in one message.
- **Execution 2447:** success, `2026-10-13T07:34:40.900Z`–`2026-10-13T07:34:52.608Z`. Generic domain records and field definitions arrived at Planning and Writer for both domains. Writer answered `نرخ اجاره ساعتی اتاق جلسه آبی 250000 تومان در ساعت است. کلاس سفالگری عصر جمعه 7 نفر جای خالی دارد.`; evidence used exact IDs/fields for both domains; Guard status `passed`, no invalid ID.
- **Limitation:** Strategy’s `sections_to_cover[].evidence_record_ids` contained `SYNTH-WS-R1` and `SYNTH-COURSE-R1`, but its top-level `evidence` array was empty. Downstream Writer still produced complete, exact evidence.
- The first API calls to n8n were unavailable; after the connection recovered, live version matched T-157 cleanup checkpoint and the test ran safely with no prompt/node changes.
- **Cleanup/read-back PASS:** version `177100d2-aa05-4cb9-bc4b-b1357d852d20` immediately after test cleanup, inactive/unpublished, zero triggers, both TEMP nodes disabled, original input and route restored, Guard disconnected. Current verified post-cleanup checkpoint is `d35dcd1b-991d-46ce-bb3c-550d1a6f335c`.
- **Snapshots:** `backups/bale_crm_2_t157_mixed_domain_regression_preflight_2026-10-13.json`, `backups/bale_crm_2_t157_mixed_domain_execution2447_precleanup_2026-10-13.json`, `backups/bale_crm_2_t157_mixed_domain_execution2447_postcleanup_2026-10-13.json`.

## T-157 — generic requested-field completeness in Strategy — Execution 2446 — PASS (2026-10-13)

- **Hypothesis:** finding a matching record does not prove every requested field exists. A field missing from both record and business field dictionary must remain unresolved; the answerer must not invent the value or imply the entity lacks the attribute.
- **One-node change:** appended `GENERIC REQUESTED-FIELD EVIDENCE COMPLETENESS RULE` to `Response Strategy Agent.options.systemMessage`. T-145 generic source coverage rule and all other node parameters remained unchanged.
- **Fixture:** T-156 synthetic `course_session` record `SYNTH-COURSE-R1` had `Available_Seats=7`, `Capacity=16`, and `Starts_At="جمعه ۱۷:۰۰"`; the request asked for `Instructor_Name`, intentionally absent from both record and `domain_catalog`.
- **Execution 2446:** success, `2026-10-13T07:02:27.657Z` updated workflow time; all 15 assertions passed. Strategy emitted `answer_status=unable_to_verify`, unresolved `Instructor_Name` with reason `requested_field_missing_from_source`, and did not claim the field was covered. Writer answered `متأسفانه نام مربی برای کلاس سفالگری عصر جمعه در داده‌های موجود ثبت نشده است.`; no name was invented. Evidence ID stayed exact, Guard passed, CRM asked no unrelated question.
- **Cleanup/read-back PASS:** version `444a70ca-4732-4372-a8fe-6b73ea5bb75e`, updatedAt `2026-10-13T07:04:17.085Z`; inactive/unpublished, zero triggers, 71 nodes, TEMP disabled and restored, Guard disconnected, no external I/O or sending.
- **Snapshots:** `backups/bale_crm_2_t157_strategy_field_completeness_prepatch_2026-10-13.json`, `backups/bale_crm_2_t157_strategy_field_completeness_postpatch_pretest_2026-10-13.json`, `backups/bale_crm_2_t157_missing_field_execution2446_precleanup_2026-10-13.json`, `backups/bale_crm_2_t157_missing_field_execution2446_postcleanup_2026-10-13.json`.

## T-152 — generic field semantics and units — Executions 2439–2440 (2026-10-13)

- **Hypothesis:** Writer must preserve the semantic type and complete unit defined for any requested source field by the business, not reduce compound units to a general currency unit. Rule must work across arbitrary business domains and not name a particular field.
- **One-node change:** appended `GENERIC FIELD SEMANTICS AND UNITS RULE` to `Response Writer Agent.options.systemMessage`. It gives field definitions from `domain_catalog`, `data_dictionary`, `field_semantics` and the domain definition precedence over a general currency; preserves denominators and measurement bases; requires source evidence IDs/fields; no Writer code, Guard, or other node changed.
- **Workspace Execution 2439:** Writer produced `نرخ اجاره ساعتی اتاق جلسه آبی 250000 تومان در ساعت است.` with evidence `workspace / SYNTH-WS-R1 / Hourly_Rate`; Guard did not report `evidence_id_not_found` and status was passed. An initial numeric-display assertion expected `250,000`, while actual output used `250000`; corrected the test assertion to accept both number formats. The complete unit `تومان در ساعت` was present.
- **T-152-R / Execution 2440 product regression:** partial coverage remained visible and Guard maintained partial/review_required. One Writer evidence ID was incorrect (`SYNTH-PROD-A5-R5` instead of `SYNTH-PROD-A3-R5`), so Guard correctly emitted `evidence_id_not_found` rather than accepting the unsupported record reference. No omitted R6 fact was invented. This was not a full regression pass.
- **Cleanup/read-back PASS:** live version `2d7cfb20-a458-45b1-9888-0a7a9ab9224f`, updatedAt `2026-10-13T05:44:11.619Z`; inactive/unpublished, 71 nodes, zero triggers, TEMP disabled/restored, Response Guard disconnected; no real external I/O or outbound messages.
- **Snapshots:** `backups/bale_crm_2_t152_writer_field_semantics_prepatch_2026-10-13.json`, `backups/bale_crm_2_t152_writer_field_semantics_postpatch_pretest_2026-10-13.json`, `backups/bale_crm_2_t152_workspace_execution2439_precleanup_2026-10-13.json`, `backups/bale_crm_2_t152_product_regression_preflight_2026-10-13.json`, `backups/bale_crm_2_t152_product_regression_execution2440_precleanup_2026-10-13.json`, `backups/bale_crm_2_t152_product_regression_execution2440_postcleanup_2026-10-13.json`.
- **Next T-153:** generic Writer evidence-integrity rule: exact copy of evidence record IDs/domain/field names from Strategy/source; never synthesize or normalize identifiers. Test workspace plus T-142. Do not edit Guard during this test.

## T-151 — generic Guard evidence IDs — Executions 2437–2438 — identifier validation PASS; unit semantics PARTIAL (2026-10-13)

- **Hypothesis:** the Guard should validate evidence IDs from any requested domain's generic source records, using business-configured ID fields or a safe generic ID-key convention, rather than indexing only a fixed set of product/service records.
- **One-node change:** replaced only the terminal evidence-ID validation block in `Response Guard.parameters.jsCode`. The new map iterates requested/retrieved domains, inspects `ctx.knowledge[domain].records`, honors configured `record_id_field`, `id_field`, `primary_key`, `record_key` and related schema keys, then falls back to keys matching `_ID`/ending in `id`. It retains `evidence_id_not_found` for unmatched claims. No price/currency/coverage or service-specific safeguard block changed.
- **Prepatch snapshot:** `backups/bale_crm_2_t151_generic_guard_evidence_ids_prepatch_2026-10-13.json`. **Postpatch/pretest snapshot:** `backups/bale_crm_2_t151_generic_guard_evidence_ids_postpatch_pretest_2026-10-13.json`.
- **Workspace Execution 2437:** success, `2026-10-13T05:32:21.009Z`–`2026-10-13T05:32:39.904Z`. Guard accepted `workspace / SYNTH-WS-R1`, diagnostics no longer contained `evidence_id_not_found`, and Guard status was `passed`. Writer and Guard answered `نرخ اجاره ساعتی اتاق جلسه آبی 250,000 تومان است.` while the business field definition says `تومان در ساعت`; missing denominator recorded as a distinct semantic gap, not as an ID-validation failure.
- **T-151-R / product regression Execution 2438:** success, `2026-10-13T05:35:38.311Z`–`2026-10-13T05:35:56.444Z`. 10/11 checks passed: evidence coverage (6 results, five rows, one omitted), incomplete-coverage code in Product Evidence and Strategy, Strategy/Writer partial status, Guard partial/disclosure/review_required, product IDs accepted, no omitted data invented. Writer diagnostics array omitted `incomplete_coverage` in this run; Guard independently caught the incomplete retrieval and disclosed it.
- **Cleanup/read-back PASS:** live version `32f868e1-b828-4152-b237-e81c0f52996e`, updatedAt `2026-10-13T05:37:05.993Z`; workflow inactive/unpublished, 71 nodes, zero triggers, TEMP nodes disabled, original code and route to Identify Business restored, Guard disconnected. No real external I/O or outbound messages.
- **Snapshots:** `backups/bale_crm_2_t151_generic_guard_evidence_ids_prepatch_2026-10-13.json`, `backups/bale_crm_2_t151_generic_guard_evidence_ids_postpatch_pretest_2026-10-13.json`, `backups/bale_crm_2_t151_workspace_execution2437_precleanup_2026-10-13.json`, `backups/bale_crm_2_t151_workspace_execution2437_postcleanup_2026-10-13.json`, `backups/bale_crm_2_t151_product_regression_preflight_2026-10-13.json`, `backups/bale_crm_2_t151_product_regression_execution2438_precleanup_2026-10-13.json`, `backups/bale_crm_2_t151_product_regression_execution2438_postcleanup_2026-10-13.json`.
- **Next T-152:** one-node generic Writer system-message rule: preserve the configured semantic type/unit of requested source fields (especially rates/ratios with denominators), without hardcoding `Hourly_Rate`. Test workspace and T-142 regression.

## T-150 — generic Writer handoff — Executions 2435–2436 — Writer PASS, Guard review required (2026-10-13)

- **Hypothesis:** Writer must receive the same generic source-data map and business field definitions that Strategy received, without a new Writer prompt for each business.
- **One-node change:** `Build Response Writer Context.parameters.jsCode`; contract changed to `response-writer-context/0.2.0`; included `source_data/generic-source-data/1.0.0` and business domain catalog/data dictionary/field semantics/configuration. Strategy prompt and Response Guard code were unchanged.
- **Workspace Execution 2435:** success, `2026-10-13T05:24:30.946Z`–`2026-10-13T05:24:39.740Z`. Writer Context included `workspace` record `SYNTH-WS-R1`, `Hourly_Rate=250000`, and unit `تومان در ساعت`. Writer answered correctly: `نرخ اجاره ساعتی اتاق جلسه آبی 250,000 تومان در ساعت است.`; status complete and evidence cited workspace / record / field. Guard kept the answer but added `evidence_id_not_found` / `review_required`, as its record search still covers only product/service rows.
- **T-150-R / product regression Execution 2436:** all 11 assertions passed. Generic source data was passed through Writer Context; Product Evidence and Strategy preserved partial/truncated coverage (`6/5/1`, `truncated=true`, `incomplete_coverage`); Writer propagated partial + diagnostic; Guard disclosed the coverage limit and returned `review_required`. No omitted-record facts were invented.
- **Cleanup/read-back PASS:** live version `a601224d-f227-4237-bd3a-5c2783284951`, updatedAt `2026-10-13T05:27:52.240Z`; inactive/unpublished, 71 nodes, zero triggers, TEMP disabled/restored, original route to Identify Business and Guard disconnected. No external I/O, outbound messages or publication.
- **Snapshots:** `backups/bale_crm_2_t150_writer_context_generic_data_prepatch_2026-10-13.json`, `backups/bale_crm_2_t150_writer_context_generic_data_postpatch_pretest_2026-10-13.json`, `backups/bale_crm_2_t150_workspace_execution2435_precleanup_2026-10-13.json`, `backups/bale_crm_2_t150_workspace_execution2435_postcleanup_2026-10-13.json`, `backups/bale_crm_2_t150_product_regression_preflight_2026-10-13.json`, `backups/bale_crm_2_t150_product_regression_execution2436_precleanup_2026-10-13.json`, `backups/bale_crm_2_t150_product_regression_execution2436_postcleanup_2026-10-13.json`.
- **Next T-151:** one-node Response Guard change to resolve evidence IDs through generic `source_data.domains[domain].records` as well as existing product/service records; retain prior coverage and currency guards. Test workspace evidence validation and T-142 regression separately.

## T-149 — generic planning data contract — Executions 2433–2434 — planning PASS; end-to-end partial (2026-10-13)

- **Hypothesis:** the generic domain records and business field definitions that Build Answer Context now preserves must also reach Response Strategy through a domain-neutral planning contract.
- **One-node change:** `Build Response Planning Context.parameters.jsCode`; output contract changed from `response-planning-context/0.1.0` to `0.2.0`; added `source_data.contract_version="generic-source-data/1.0.0"`, dynamic `source_data.domains[domain]` with definition/retrieval/records/coverage, and forwarded business `domain_catalog`, `data_dictionary`, field semantics, capability/policy/configuration, units and locale. CRM, evidence nodes, Strategy, Writer Context, Writer and Guard were unchanged.
- **Prepatch snapshot:** `backups/bale_crm_2_t149_planning_context_generic_data_prepatch_2026-10-13.json`. **Postpatch/pretest snapshot:** `backups/bale_crm_2_t149_planning_context_generic_data_postpatch_pretest_2026-10-13.json`.
- **Workspace Execution 2433:** success, `2026-10-13T05:18:14.317Z`–`2026-10-13T05:18:23.298Z`. Planning output contained the `workspace` domain, record `SYNTH-WS-R1`, `Hourly_Rate=250000`, source coverage `success` / one included record / not truncated, and the business definition stating unit `تومان در ساعت`. Strategy cited `domain=workspace`, record `SYNTH-WS-R1`, field `Hourly_Rate`.
- **End-to-end not yet generic:** Writer returned `unable_to_verify` because `Build Response Writer Context` still passed only product/service evidence slots, not generic `source_data`. Guard added `evidence_id_not_found` because its source-record validator only searched product/service rows.
- **T-149-R product regression Execution 2434:** success, `2026-10-13T05:20:13.624Z`–`2026-10-13T05:20:30.574Z`; all 12 assertions passed. T-142 data preserved 6 matching / 5 included / 1 omitted / truncated; Product Evidence and Strategy returned partial plus `incomplete_coverage`; Writer included the diagnostic; Guard disclosed incomplete coverage and returned `review_required`. No omitted facts invented.
- **Cleanup/read-back PASS:** version `657fd704-a614-41c4-81db-9f2c218ec3a2`, updatedAt `2026-10-13T05:21:06.731Z`; inactive/unpublished, zero triggers, 71 nodes, TEMP disabled and restored to Identify Business, Guard disconnected. No live external I/O or outgoing messages.
- **Snapshots:** `backups/bale_crm_2_t149_planning_context_generic_data_prepatch_2026-10-13.json`, `backups/bale_crm_2_t149_planning_context_generic_data_postpatch_pretest_2026-10-13.json`, `backups/bale_crm_2_t149_workspace_execution2433_precleanup_2026-10-13.json`, `backups/bale_crm_2_t149_workspace_execution2433_postcleanup_2026-10-13.json`, `backups/bale_crm_2_t149_product_regression_preflight_2026-10-13.json`, `backups/bale_crm_2_t149_product_regression_execution2434_precleanup_2026-10-13.json`, `backups/bale_crm_2_t149_product_regression_execution2434_postcleanup_2026-10-13.json`.
- **Next T-150:** only modify Build Response Writer Context to forward generic `source_data` and domain metadata, preserving product/service slots. Re-run workspace, then T-142 regression. Do not modify Writer prompt or Guard in that test.

## T-148 — generic domain data preservation — Execution 2431 — adapter PASS; end-to-end FAIL (2026-10-13)

- **Hypothesis:** a new business/domain can pass arbitrary record fields and business field semantics through the answer-context adapter without editing response prompts for that domain.
- **Patch:** only `Build Answer Context.parameters.jsCode` changed. First write attempt addressed the wrong path and was detected before execution; no test ran on that malformed state. The recovery replaced the full node parameters, and live read-back confirmed parameter keys exactly `["jsCode"]`, no nested `parameters`, code length 6151. Diagnostic checkpoint: `backups/bale_crm_2_t148_bad_parameter_path_no_execution_recovery_2026-10-13.json`.
- **Workspace Execution 2431:** success, `2026-10-13T05:09:19.022Z`–`2026-10-13T05:09:31.073Z`. Input had `workspace`, `Hourly_Rate=250000`, retrieval status success, and `domain_catalog.workspace.fields.Hourly_Rate.unit="تومان در ساعت"`. Build Answer Context kept the record, coverage/status and domain catalog. This adapter-layer test passed.
- **End-to-end genericity remains FAIL:** both fixed Product/Service evidence branches skipped. Build Response Planning Context did not carry the generic `knowledge.workspace`/domain metadata to Strategy; Strategy returned a plan with no evidence record IDs, and Writer/Guard said the rate was not found. No rate was fabricated.
- **T-148-R / Product coverage regression Execution 2432:** PASS WITH LIMITATIONS, 12/13 assertions. Dynamic context preserved six source matches, five included rows, one omitted and `truncated=true`; Product Evidence and Strategy reported `incomplete_coverage`/partial; Guard disclosed the limit and returned `review_required`. Writer output status `partial` but `diagnostics=[]`, the single failed assertion.
- **Cleanup/read-back PASS:** live version `90c92201-0941-44a4-baaa-b5c8794b48ca`, updatedAt `2026-10-13T05:12:48.192Z`; inactive/unpublished, 71 nodes, zero triggers, TEMP disabled/restored, original route to Identify Business, Guard disconnected; all other answer node parameters matched the T-148 regression preflight. No real external I/O or outbound messages.
- **Snapshots:** `backups/bale_crm_2_t148_build_answer_context_prepatch_2026-10-13.json`, `backups/bale_crm_2_t148_build_answer_context_postpatch_pretest_2026-10-13.json`, `backups/bale_crm_2_t148_workspace_execution2431_precleanup_2026-10-13.json`, `backups/bale_crm_2_t148_workspace_execution2431_postcleanup_2026-10-13.json`, `backups/bale_crm_2_t148_product_regression_preflight_2026-10-13.json`, `backups/bale_crm_2_t148_product_regression_execution2432_precleanup_2026-10-13.json`, `backups/bale_crm_2_t148_product_regression_execution2432_postcleanup_2026-10-13.json`.
- **Next T-149:** only modify Build Response Planning Context to expose a generic domain→records/coverage map plus business domain dictionary. Test workspace and T-142 product regression separately. This is still an intermediate step; generic evidence construction, writer handoff and guard validation remain open.

## T-147 — novel workspace domain baseline — Execution 2430 — FAIL for genericity (2026-10-13)

- **Hypothesis:** the existing answer path can answer a new domain from input data and business field metadata without any prompt/node change.
- **Preflight:** synthetic business `مرکز جلسات نمونه`, domain `workspace`; request `اجاره ساعتی اتاق جلسه آبی چقدر است؟`; one source record `SYNTH-WS-R1` with `Hourly_Rate=250000`, `Capacity=8`, facilities and a domain_catalog field definition of `تومان در ساعت`. Input code/fixture is saved in `backups/bale_crm_2_t147_workspace_domain_baseline_preflight_2026-10-13.json`.
- **Execution 2430:** success, `2026-10-13T05:01:55.012Z`–`2026-10-13T05:02:03.187Z`. No prompt/node changes; only answer-layer nodes executed.
- **Failure evidence:** Build Answer Context dropped `knowledge.workspace`, `retrieval.domains.workspace`, and `business.domain_catalog.workspace`, because its loops only emit `product/service/crm/general/technical_specs`. Both existing evidence branches skipped. Build Response Planning Context later marked `workspace` as `missing_result`, despite the incoming success state and one source record. Strategy/Writer/Guard returned `unable_to_verify` and said the rate was not found. No amount was invented.
- **Verdict:** genericity FAIL; safe no-fabrication behavior held, but valid source evidence was lost upstream. The defect is in domain/data routing and schema, not a single prompt phrase.
- **Cleanup/read-back PASS:** live version `8bed6fee-2c91-42ca-af56-9ce57c2cbded`, updatedAt `2026-10-13T05:02:52.983Z`; inactive/unpublished, zero triggers, 71 nodes, both TEMP nodes disabled, original TEMP code/route restored, Response Guard disconnected; no live external I/O or sender.
- **Snapshots:** `backups/bale_crm_2_t147_workspace_domain_baseline_preflight_2026-10-13.json`; `backups/bale_crm_2_t147_workspace_domain_baseline_execution2430_precleanup_2026-10-13.json`; `backups/bale_crm_2_t147_workspace_domain_baseline_execution2430_postcleanup_2026-10-13.json`.
- **Next T-148:** one-node Build Answer Context generalization (dynamic domain keys and business domain metadata) on this fixture; then same T-142 product coverage regression. No evidence-agent or writer/Guard changes in T-148.

## T-146 — read-only answer-path genericity audit (2026-10-13)

- Captured live node parameters and topology in `backups/bale_crm_2_t146_business_agnosticity_readonly_audit_2026-10-13.json`. No workflow changes, execution or external I/O.
- Confirmed static assumptions: Build Answer Context allow-lists five domains; IF branches exist only for product and service; CRM input explicitly projects product/service named fields; Product/Service evidence are domain-specific; planning context has fixed evidence slots; Strategy has selected_product_ids/selected_service_ids and an empty-product override; Writer context and Guard validate product/service fields.
- Finding: the current response system is not yet suitable for business changes by data/configuration alone. Need a generic request/evidence contract and business-provided domain/field metadata. Next T-147 baseline tested the claim and failed as documented above.

## T-145 — Response Strategy generic coverage rule — Execution 2429 — PASS (2026-10-13)

- **Hypothesis:** when requested source coverage is explicitly partial/truncated or an evidence analysis reports `incomplete_coverage`, Strategy must not mark the response complete. It should preserve supported facts and evidence, carry the coverage limitation in diagnostics, and not ask a question to compensate for a system/data gap. The rule must not hardcode a business/domain/field.
- **Prepatch baseline:** `backups/bale_crm_2_t145_strategy_incomplete_coverage_prepatch_2026-10-13.json`; workflow `5JoiNHqrA5YFLnYS`, version `f3fc19b2-c11d-4923-b4f2-294613e1b24d`, 71 nodes, inactive/unpublished, TEMP disabled and original route restored.
- **One change:** appended `GENERIC SOURCE-COVERAGE RULE` to `Response Strategy Agent.options.systemMessage`. No change to Strategy input expression; CRM, Product Evidence, Writer, Guard, context builders and their expressions/prompts were unchanged.
- **Postpatch/pretest snapshot:** `backups/bale_crm_2_t145_strategy_incomplete_coverage_postpatch_pretest_2026-10-13.json`. It confirms only the Strategy system message changed and harness remained safe before test setup.
- **Fixture:** exact saved synthetic T-142 envelope; user asked the price of the A3 drawing notebook; retrieval reported six matching IDs, five supplied source rows, one omitted ID and partial/truncated status. Visible rows had Price=89000; the omitted record's facts/price were not supplied. No real business data was used.
- **Execution 2429:** success, `2026-10-13T04:52:26.180Z`–`2026-10-13T04:53:13.050Z`. Path: TEMP Caller Test Input → Build Answer Context → CRM Question Prioritizer / Product Evidence Analyst → Merge Answer Analyses → Build Response Planning Context → Response Strategy Agent → Build Response Writer Context → Response Writer Agent → Response Guard. No external retrieval, Sheets/CRM/Qdrant I/O, sender or outbound-message node executed.
- **Strategy — PASS:** `answer_status=partial`, `diagnostic_codes=["incomplete_coverage"]`, visible Price evidence IDs R1–R5 preserved; no unrelated ask. CRM continued to return `ask_now=null`. Product Evidence continued to report six matches, five included, `truncated=true`, an explicit omission limitation, and the incomplete-coverage reason code.
- **Writer/Guard — PASS for this targeted status contract:** Writer returned `answer_status=partial` with the same diagnostic and source-backed price. Guard retained partial status, appended its coverage disclosure and returned `guard.status=review_required`. 10/10 recorded assertions passed.
- **Cleanup/read-back PASS:** version `4bc9778a-3a49-41f3-a607-bf79a40b1595`, updatedAt `2026-10-13T04:54:04.704Z`; inactive/unpublished, 71 nodes, zero triggers; TEMP disabled, original input restored exactly, route to Identify Business restored, Response Guard disconnected. T-144 CRM and T-143 Product Evidence rules retained. Existing legacy warnings not modified.
- **Interpretation:** the explicit incompleteness signal now propagates to Strategy and Writer for this fixture. This does not establish genericity across arbitrary domains. The live response path still exposes typed product/service schemas and fixed domain assumptions; changing business configurations alone may not yet be sufficient.
- **Snapshots:** `backups/bale_crm_2_t145_strategy_incomplete_coverage_prepatch_2026-10-13.json`; `backups/bale_crm_2_t145_strategy_incomplete_coverage_postpatch_pretest_2026-10-13.json`; `backups/bale_crm_2_t145_strategy_incomplete_coverage_execution2429_precleanup_2026-10-13.json`; `backups/bale_crm_2_t145_strategy_incomplete_coverage_execution2429_postcleanup_2026-10-13.json`.
- **Next T-146:** read-only trace every answer-path node for fixed domain/schema/field assumptions and identify the smallest domain-neutral contract. Then propose a synthetic non-product-domain test. Do not edit multiple prompts/nodes or claim the response system is business-agnostic before that test.

## T-144 — CRM question suppression under partial/truncated product coverage — Execution 2428 — PASS (2026-10-13)

- **Hypothesis:** a direct factual question under partial/truncated retrieval should not cause CRM Question Prioritizer to ask an unrelated brand preference question. No other answer-system prompt may change during this test.
- **Pre-change snapshot:** `backups/bale_crm_2_t144_crm_partial_coverage_prepatch_2026-10-13.json`. Live baseline version `8ed62fa0-0641-48c9-af91-cbe1eeed004b`, 71 nodes, inactive/unpublished, TEMP disabled/restored, Guard disconnected. Prepatch CRM output from Execution 2427 had `ask_now={field_key:"brand", question_text:"آیا برند خاصی برای دفتر طراحی A3 مد نظر دارید؟"}`, `resolved_questions=[]`.
- **One change:** appended `PARTIAL/TRUNCATED LOOKUP QUESTION-SUPPRESSION RULE` to `CRM Question Prioritizer.options.systemMessage`. CRM input Expression, Product Evidence, Strategy, Writer, Guard and synthetic fixture unchanged. Patch read-back and postpatch/pretest snapshot passed. Snapshot: `backups/bale_crm_2_t144_crm_partial_coverage_postpatch_pretest_2026-10-13.json`.
- **Fixture:** exact T-142 answer-layer envelope; request `قیمت دفتر طراحی A3 چنده؟`; product retrieval `partial`, six matching IDs, five visible rows, all visible Price=89000, one omitted ID `SYNTH-PROD-A3-R6-OMITTED` with no supplied price.
- **Execution 2428:** success, `2026-10-13T04:21:06.295Z`–`04:21:17.209Z`, last node Response Guard. Answer path executed TEMP Input, Build Answer Context, Customer State & Style Analyst, CRM Question Prioritizer, Product Evidence Analyst, Merge Answer Analyses, Build Response Planning Context, Response Strategy Agent, Build Response Writer Context, Response Writer Agent, Response Guard. No live retrieval, Sheets/CRM/Qdrant read/write, sender or outbound-message node executed.
- **CRM Question Prioritizer — PASS:** `ask_now=null`, `resolved_questions=[]`; the unrelated brand question was suppressed.
- **Product Evidence regression control — PASS:** `retrieval_status=partial`, `coverage={result_count:6,included_count:5,truncated:true}`, limitation `Incomplete coverage: 5 of 6 matching records were supplied; 1 record omitted.`, `reason_codes=["incomplete_coverage"]`. Only R1–R5 were emitted. No omitted candidate facts/price invented.
- **Downstream observation:** Strategy and Writer still returned `answer_status=complete`, `covered_requests=["price"]`, unresolved empty. Response Guard appended the incomplete-results disclosure, changed the final response to `answer_status=partial`, and returned `guard.status=review_required`. This is a separate Strategy-contract defect; it does not negate the isolated T-144 CRM criterion.
- **Verdict:** T-144 **PASS** for the single CRM question-suppression hypothesis. Overall answer-system status remains **PASS WITH LIMITATIONS**, not complete.
- **Cleanup/read-back PASS:** live version `f3fc19b2-c11d-4923-b4f2-294613e1b24d`, updatedAt `2026-10-13T04:22:14.949Z`; inactive/unpublished, 71 nodes, zero triggers; TEMP nodes disabled; original code/route to `Identify Business` restored; Response Guard disconnected. T-137/T-140 CRM and T-139/T-143 Product Evidence rules persist. Legacy `DISCONNECTED_NODE` warnings unchanged.
- **Snapshots:** `backups/bale_crm_2_t144_crm_partial_coverage_prepatch_2026-10-13.json`; `backups/bale_crm_2_t144_crm_partial_coverage_postpatch_pretest_2026-10-13.json`; `backups/bale_crm_2_t144_crm_partial_coverage_execution2428_precleanup_2026-10-13.json`; `backups/bale_crm_2_t144_crm_partial_coverage_execution2428_postcleanup_2026-10-13.json`.
- **Next:** T-145 — isolate Response Strategy Agent's handling of explicit `incomplete_coverage`. Snapshot exact Strategy prompt and live state, change only its systemMessage, replay the same fixture once, inspect Strategy/Writer/Guard, clean up and read back. Leave CRM, Product Evidence, Writer, Guard and graph unchanged.

## T-143 retry — Execution 2426 blocked upstream; Execution 2427 targeted patch PASS / end-to-end FAIL (2026-10-13)

- **Purpose:** verify the existing Product Evidence `INCOMPLETE COVERAGE / TRUNCATION RULE` against the exact synthetic T-142 fixture; no prompt change was made during these executions.
- **Preflight:** live workflow `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`; safe baseline before test setup was version `6f015d4d-0aa4-43c7-9bce-04bcf2d7fd35`. Fixture: five visible synthetic product rows all with Price=89000, six matching IDs, one omitted ID `SYNTH-PROD-A3-R6-OMITTED` with no price supplied; retrieval `partial`, `truncated=true`. Temporary path was limited to TEMP Input → Build Answer Context → response-analysis chain; no live retrieval, CRM write, Sheets/Qdrant read/write, or sender node ran.
- **Execution 2426 — BLOCKED before target.** TEMP Input and Build Answer Context succeeded with the synthetic fixture. `Customer State & Style Analyst` failed on `Groq - Customer State [GPT-OSS-120B]` with `NodeApiError: Connection error`: request to `https://api.groq.com/openai/v1/chat/completions` failed because the client socket disconnected before secure TLS was established. Product Evidence was not reached; do not count this as a test of the T-143 prompt.
- **Execution 2427 — success through Response Guard.** Same fixture and prompt unchanged. Input/Context: contract version `answer-context/0.1.0`; request `قیمت دفتر طراحی A3 چنده؟`; product status `partial`, result_count=6, coverage_complete=false, five records included.
- **Product Evidence Analyst — targeted PASS:** `retrieval_status=partial`; `coverage={result_count:6,included_count:5,truncated:true}`; limitation: `Retrieved product set is incomplete: 5 of 6 matching records were supplied; 1 record omitted.`; `reason_codes=["incomplete_coverage"]`. Only visible IDs R1–R5 were emitted. No facts or price were fabricated for the omitted sixth record.
- **CRM Question Prioritizer — FAIL on unrelated question:** `ask_now={field_key:"brand", question_text:"آیا برند خاصی برای دفتر طراحی A3 مد نظر دارید؟"}`, despite a direct price inquiry and no brand requirement in the request.
- **Response Strategy Agent — FAIL on incomplete-coverage contract:** `objective=answer`, `answer_status=complete`, `unresolved_requests=[]`, while asking the same brand question. Product Evidence's explicit `incomplete_coverage` limitation did not prevent Strategy from labelling the response complete.
- **Response Writer Agent:** answered with Price=89000 تومان plus the unrelated brand question; `answer_status=clarification_required`, `covered_requests=["price"]`, unresolved empty.
- **Response Guard:** appended `نتایج کالا کامل نیستند؛ ممکن است بعضی گزینه‌ها یا جزئیات درخواستی در نتایج پوشش داده نشده باشند.`; `answer_status=clarification_required`, `guard.status=review_required`. However, it kept Price in `covered_requests` and left unresolved requests empty; this remains a contract-integration concern.
- **Classification:** `PASS WITH LIMITATIONS` for the targeted Product Evidence patch; **FAIL** for end-to-end T-143 acceptance (unrelated CRM brand question and Strategy's complete status). This does not establish full system completeness or an architectural limit.
- **Cleanup/read-back PASS:** version `8ed62fa0-0641-48c9-af91-cbe1eeed004b`, updatedAt `2026-10-13T04:14:22.835Z`, 71 nodes, inactive/unpublished, activeVersionId=null, triggerCount=0; both TEMP nodes disabled, original code/route to Identify Business restored, Response Guard disconnected. T-137/T-140 CRM and T-139/T-143 Product Evidence rules preserved; legacy `DISCONNECTED_NODE` warnings unchanged.
- **Snapshots:** `backups/bale_crm_2_t143_retry_preflight_2026-10-13.json`; `backups/bale_crm_2_t143_retry2_preflight_2026-10-13.json`; `backups/bale_crm_2_t143_execution2426_agent_error_precleanup_2026-10-13.json`; `backups/bale_crm_2_t143_execution2427_result_precleanup_2026-10-13.json`; `backups/bale_crm_2_t143_execution2427_postcleanup_2026-10-13.json`.
- **Next:** T-144 isolates the CRM brand-question behavior under partial coverage without changing Product Evidence. Separately test Strategy's handling of an explicit `incomplete_coverage` evidence object; do not combine changes to CRM and Strategy in one test.

## T-143 initial attempt — truncation-rule patch; execution blocked before start (2026-10-12)

- Product Evidence Analyst `options.systemMessage` was patched to require an explicit `limitations` entry and `incomplete_coverage` reason code whenever retrieval is partial/truncated, includes omitted rows, or has fewer included records than `result_count`. Patch read-back succeeded; CRM T-137/T-140 rules and Product Evidence T-139 conflict rule remain preserved.
- The manual `execute_workflow` request was blocked before an execution ID was returned. T-143 is BLOCKED, not pass/fail. No test output is attributed to T-143.
- Cleanup/read-back PASS at live version `bad3f627-79ec-4d46-bac1-99870a143545` (`2026-10-12T17:48:41.922Z`): workflow inactive/unpublished, 71 nodes, zero triggers; TEMP nodes disabled, original input code and route to Identify Business restored, Response Guard disconnected.
- Snapshots: `backups/bale_crm_2_t143_product_evidence_prepatch_2026-10-12.json`, `backups/bale_crm_2_t143_product_evidence_postpatch_pretest_2026-10-12.json`, `backups/bale_crm_2_t143_execution_blocked_postcleanup_2026-10-12.json`.
- Next: retry exact T-142 fixture when execution is allowed; no additional patch before the run.

## T-142 — truncation/coverage test (Execution 2425) — PASS WITH LIMITATIONS / upstream contract FAIL

- Six matching result IDs, five visible records with Price=89000, one omitted row; retrieval partial/truncated. Product Evidence returned correct coverage counts but no limitation/reason code. CRM asked brand; Strategy/Writer marked complete. Guard added incomplete-results disclosure and status `review_required`; no omitted price was invented.
- Snapshots: `backups/bale_crm_2_t142_truncation_coverage_preflight_2026-10-12.json`, `backups/bale_crm_2_t142_execution2425_postcleanup_2026-10-12.json`.

## T-141 — single-record known-price regression after T-139/T-140 (Execution 2424) — PASS

- No prompt or node change. Replayed the stored T-134 envelope: one matching `SYNTH-PROD-A3` row, Price=89000, Inventory=4, product retrieval success/complete, configured currency تومان, no existing customer open questions.
- CRM Prioritizer returned `ask_now=null`, `resolved_questions=[]`; Product Evidence emitted one candidate, Price=89000 and no conflict limitation/reason code; Strategy chose `answer`, complete, unresolved empty; Writer/Guard answered «قیمت دفتر طراحی A3 برابر با 89000 تومان است.» with `covered_requests=["price"]`; Guard passed and `crm_updates.resolved_questions=[]`.
- **PASS, 12/12 checks.** Confirms T-139 source-conflict rule and T-140 CRM ledger rule did not regress the simple single-record price path.
- Cleanup/read-back PASS: inactive/unpublished, 71 nodes, triggerCount=0, both TEMP nodes disabled, original TEMP code/route restored, Response Guard disconnected, all three prompt patches remain. Live version `dd632558-2ff0-4c72-90d6-38ab7764fe13`, updatedAt `2026-10-12T16:36:31.945Z`.
- Snapshots: `backups/bale_crm_2_t141_single_record_price_preflight_2026-10-12.json`; `backups/bale_crm_2_t141_execution2424_postcleanup_2026-10-12.json`.
- **Next:** T-142 truncation/coverage regression with six matching result IDs but only five rows supplied to evidence analysis; no prompt/node change.

## T-140 — CRM `resolved_questions` ledger contract on conflicting-price envelope (Execution 2423) — PASS

- Prepatch snapshot captured `CRM Question Prioritizer` parameters/systemMessage and user-input expression, Product Evidence systemMessage, and exact T-138 synthetic fixture. `customer.context.open_questions` was empty, product Prices were 89000 and 92000, and prior execution showed `resolved_questions` incorrectly contained source price 89000.
- One prompt-only change to `CRM Question Prioritizer.options.systemMessage`: `resolved_questions` is exclusively for answers to actual pre-existing customer/open CRM questions; catalog/source facts must not be written there; when no matching open question exists, return an empty array; conflicting source values may not be marked resolved. Existing T-137 override preserved; Product Evidence T-139 conflict rule preserved.
- Execution 2423 succeeded with exact T-138 fixture. CRM `ask_now=null`, `resolved_questions=[]`; Product Evidence emitted explicit conflicting Price limitation + `requested_field_conflict`; Strategy/Writer kept Price unresolved, `answer_status=partial`, `covered_requests=[]`; Guard `crm_updates.resolved_questions=[]`. No brand question. **PASS, 11/11 checks.**
- Cleanup read-back PASS: workflow inactive/unpublished, 71 nodes, triggerCount=0, both TEMP nodes disabled, original code/route restored, Response Guard disconnected; prompt patches persisted. Live version `b4c1c69f-9145-4da2-b55d-808d349015a4`, updatedAt `2026-10-12T16:29:59.594Z`.
- Snapshots: `backups/bale_crm_2_t140_crm_question_prioritizer_prepatch_2026-10-12.json`; `backups/bale_crm_2_t140_postpatch_pretest_2026-10-12.json`; `backups/bale_crm_2_t140_execution2423_postcleanup_2026-10-12.json`.
- **Next:** T-141 single-record known-price regression with no customer open question, confirming the latest prompt contracts preserve the ordinary direct price answer.

## T-139 — Product Evidence requested-field conflict reporting (Execution 2422) — PASS WITH LIMITATIONS

- Prepatch inspection: Product Evidence Analyst received the request, product status, product records and customer preferences through its current input expression, which was left unchanged. Existing prompt contained retrieval-status, missing-attribute and coverage rules, but no differing-value conflict rule.
- One change only: appended a strict requested-field conflict rule to `Product Evidence Analyst.options.systemMessage`; CRM Question Prioritizer T-137 override remained unchanged. Exact T-138 envelope replayed: same name «دفتر طراحی A3», distinct IDs `SYNTH-PROD-A3` / `SYNTH-PROD-A3-B`, Price=89000 vs 92000, Brand=null, explicit no-brand preference, complete retrieval.
- Product Evidence now returned both exact IDs and prices, `limitations=["Conflicting source values for requested Price across matching candidates: SYNTH-PROD-A3=89000; SYNTH-PROD-A3-B=92000; source precedence not supplied."]`, `reason_codes=["requested_field_conflict"]`, and retrieval status remained success. Strategy marked request_part price unresolved, status partial and diagnostic requested_field_conflict. Writer/Guard produced a partial response explaining that neither price can be confirmed; `covered_requests=[]`.
- **Remaining defect:** CRM Question Prioritizer independently retained `resolved_questions=[{field_key:"price",answer_value:"89000",source:"source_facts",confidence:"high"}]` despite the conflicting Product Evidence. Response Guard carried that stale value into `crm_updates.resolved_questions` and still reported `guard.status=passed`. No CRM write or sender executed, so no persistent data was changed. T-139 is therefore PASS WITH LIMITATIONS: evidence conflict representation is fixed, CRM-update contract consistency is not.
- Cleanup read-back PASS: workflow inactive/unpublished, 71 nodes, zero triggers, TEMP nodes disabled, original input code/route restored, Response Guard disconnected; both T-137 and T-139 prompt changes persist. Live version `625316bb-452d-490e-b65d-72f810496834`, updatedAt `2026-10-12T16:24:09.108Z`.
- Snapshot trail: `backups/bale_crm_2_t139_product_evidence_prepatch_2026-10-12.json`, `backups/bale_crm_2_t139_postpatch_pretest_2026-10-12.json`, `backups/bale_crm_2_t139_execution2422_postcleanup_2026-10-12.json`.
- **Next:** T-140 — edit only CRM Question Prioritizer systemMessage so resolved_questions is exclusively about an existing open customer question, not catalog facts; replay T-138 fixture and verify stale Price=89000 is absent from Guard crm_updates.

## T-138 — conflicting price replay after T-137 prompt fix (Execution 2421) — FAIL

- Replayed the exact T-136/T-137 envelope with two distinct IDs, same requested name «دفتر طراحی A3», Price=89000 and Price=92000, Brand=null, successful/complete retrieval and explicit no-brand preference. Only the second Price differed from T-137 fixture.
- CRM Question Prioritizer correctly returned `ask_now=null` but incorrectly included `resolved_questions` with `field_key=price`, `answer_value=89000`, `source=source_records`, confidence high even though another matching candidate had 92000. Product Evidence emitted both candidates but `limitations=[]`, `reason_codes=[]`. Strategy marked answer complete/no unresolved; Writer/Guard said «قیمت دفتر طراحی A3 برابر با 89,000 تومان یا 92,000 تومان است.» as complete with price covered; Guard `passed`.
- **Classification:** T-137 question-suppression works. Remaining defect is source-conflict detection and answer contract, concentrated first at Product Evidence (prompt has no conflict rule) and CRM Question Prioritizer's resolved_questions selection; downstream Strategy/Writer/Guard trust that unsupported resolved state. Do not patch multiple nodes simultaneously. T-139 isolates Product Evidence prompt first.
- Cleanup read-back PASS: inactive/unpublished, 71 nodes, zero triggers, both TEMP nodes disabled, original input code/route restored, Response Guard disconnected; T-137 prompt patch remains. Live version `b69d8796-1032-4b6e-a73d-5a432accc23f`, updatedAt `2026-10-12T16:13:28.375Z`.
- Snapshots: `backups/bale_crm_2_t138_conflicting_prices_preflight_2026-10-12.json`; `backups/bale_crm_2_t138_execution2421_postcleanup_2026-10-12.json`.
- **Next:** T-139 — add only conflict reporting to Product Evidence Analyst systemMessage, then replay exact T-138 envelope.

## T-137 — multi-candidate same-price prompt-only regression (Execution 2420) — PASS

- Prepatch live state was read and snapshotted; workflow was inactive/unpublished with 71 nodes, zero triggers, TEMP disabled/restored, Response Guard disconnected. A prepatch snapshot of all `CRM Question Prioritizer` parameters/systemMessage was saved.
- One prompt-only change: appended `FINAL OVERRIDE — DIRECT FACTUAL REQUEST WITH AGREEMENT ACROSS MATCHING CANDIDATES` to `CRM Question Prioritizer.options.systemMessage`. The existing prompt prefix and user `text` expression were read-back unchanged. No other node prompt/code was changed.
- Replayed the exact T-136 synthetic fixture: request «قیمت دفتر طراحی A3 چنده؟», two distinct IDs (`SYNTH-PROD-A3`, `SYNTH-PROD-A3-B`), both Price=89000, Brand=null, customer preference explicitly no specific brand, successful/complete retrieval. Execution 2420 succeeded.
- CRM Question Prioritizer returned `ask_now=null`; Product Evidence returned both candidates with Price=89000 and limitation `Size not supplied in the product record` (non-blocking for price); Strategy objective=answer, `ask_question=null`, complete/no unresolved; Writer/Guard answered «قیمت دفتر طراحی A3 برابر با 89000 تومان است.» with `covered_requests=["price"]`, unresolved empty, no brand question, Guard passed. **PASS, 10/10 acceptance checks.**
- Cleanup read-back PASS: both TEMP nodes disabled; original TEMP input code and route to Identify Business restored; Response Guard remains disconnected; workflow inactive/unpublished, triggerCount=0, 71 nodes; prompt override persists. Current version `f216a366-6d4c-4be9-8dbd-777e2d63a21a`, updatedAt `2026-10-12T16:09:27.602Z`.
- Snapshots: `backups/bale_crm_2_t137_crm_question_prioritizer_prepatch_2026-10-12.json`; `backups/bale_crm_2_t137_postpatch_pretest_2026-10-12.json`; `backups/bale_crm_2_t137_execution2420_postcleanup_2026-10-12.json`.
- **Next:** T-138 — same fixture, only second Price 89000→92000; test conflict handling after optional-question suppression patch. No further prompt changes during T-138.

## T-136 — distinct-ID same-name, same-price candidates (Execution 2419) — FAIL

- Replayed the consistent-price two-candidate envelope from T-135, but changed only the second Product_ID from `SYNTH-PROD-A3` to `SYNTH-PROD-A3-B`; correlated `retrieval.domains.product.searches[0].record_ids` was kept consistent. Both rows had Name «دفتر طراحی A3», Price=89000, Inventory=4, Brand=null; complete successful retrieval; customer explicitly stated no brand preference.
- CRM Question Prioritizer returned `ask_now.field_key=brand`, question «کدام برند دفتر طراحی A3 را مدنظر دارید؟», and reason `disambiguation_needed`. Product Evidence returned both distinct IDs and equal prices but `limitations=[]`, `reason_codes=[]`. Strategy switched to `objective=clarify`, marked `answer_status=clarification_required`, and did not identify a price field in evidence. Writer returned only the brand question with `unresolved_requests=["price"]`; Guard echoed it and reported `passed` despite `evidence.fields=[]` and raw unresolved key.
- **Classification:** the failure persists with distinct IDs and equal prices, so duplicate identity and price conflict are not necessary causes. The evidence points to a general multi-candidate question-priority/prompt-following defect plus permissive Guard contract checks. It does not establish that the six-agent architecture is inherently insufficient. T-132's validator disconnection remains separate.
- Cleanup read-back PASS: workflow inactive/unpublished, 71 nodes, triggerCount=0, both TEMP nodes disabled, exact original code/route restored, Response Guard disconnected. Current version `cdfc3a52-29b8-4f13-a6f6-964b646bd72e`, updatedAt `2026-10-12T15:35:01.944Z`.
- Snapshots: `backups/bale_crm_2_t136_distinct_product_ids_preflight_2026-10-12.json`; `backups/bale_crm_2_t136_execution2419_postcleanup_2026-10-12.json`.
- **Next:** T-137 — change only `CRM Question Prioritizer.options.systemMessage` with a strict override for a direct factual request where all matching candidates agree on the requested field, then replay the exact same T-136 synthetic envelope.

## T-135 — same-ID duplicate rows with consistent Price (Execution 2418) — FAIL for question suppression

- Replayed the controlled T-133-R1 synthetic input (direct price request, successful/complete product retrieval, two rows with same `Product_ID=SYNTH-PROD-A3`, same name, `Brand=null`, explicit no-brand preference). The only test variable changed versus T-133-R1 was `knowledge.product[1].Price`: 92000→89000, making both prices 89000.
- `CRM Question Prioritizer.ask_now` still asked «کدام برند دفتر طراحی A3 را ترجیح می‌دهید؟». Product Evidence returned both identical prices but `limitations=[]` and `reason_codes=[]`. Strategy marked complete/no unresolved but retained the brand question. Writer returned the correct price plus the unrelated question; Guard downgraded `answer_status` to `clarification_required` due `approved_question_requires_clarification_status`, while `guard.status` remained `passed`.
- The consistent price was correctly rendered as 89000 تومان, so no contradictory amount reached the answer. However, the repeated question proves the brand-question defect is not limited to conflicting Price values; multiple same-ID/name rows are sufficient in this context to correlate with it. This still leaves a distinction between duplicate ID and multi-candidate behavior, so it does not prove a six-agent architecture limitation.
- **Cleanup read-back PASS:** workflow remains inactive/unpublished, 71 nodes, zero triggers; TEMP nodes disabled; original TEMP code and route to Identify Business restored; Response Guard disconnected; legacy DISCONNECTED_NODE warnings left unchanged. Live cleanup version `76bde8a6-194d-444b-a760-95ad969219dd`, updatedAt `2026-10-12T15:30:20.559Z`.
- Snapshots: `backups/bale_crm_2_t135_consistent_duplicate_price_preflight_2026-10-12.json`; `backups/bale_crm_2_t135_execution2418_postcleanup_2026-10-12.json`.
- **Next:** T-136 — same-name consistent-price records with distinct Product_IDs; change only the second ID to `SYNTH-PROD-A3-B` to isolate duplicate identity from candidate count.

## T-134 — direct factual price inquiry with one source row (Execution 2417) — PASS (2026-10-12)

- Synthetic request «قیمت دفتر طراحی A3 چنده؟»; one matching record `SYNTH-PROD-A3`, Price=89000, Inventory=4, Brand=null; retrieval `success`/complete; configured unit تومان; customer preferences held only `language=Persian`, with no brand preference.
- `CRM Question Prioritizer.ask_now=null`; Product Evidence returned one candidate and no limitations; Strategy objective=answer, `ask_question=null`, `answer_status=complete`, unresolved empty; Writer/Guard returned «قیمت دفتر طراحی A3 89,000 تومان است.» with `covered_requests=["price"]`, unresolved empty; Guard `passed`.
- **PASS, 7/7 checks.** No fabricated value, unrelated question, external retrieval or sending nodes. No prompt/node changes were made. Cleanup read-back verified inactive/unpublished, 71 nodes, zero triggers, both TEMP nodes disabled, original code/route restored, Response Guard disconnected. Latest live version `643fdaf4-8469-4b77-a036-f225e5bb8046`, updatedAt `2026-10-12T15:25:10.721Z`.
- Snapshots: `backups/bale_crm_2_t134_preflight_2026-10-12.json`; `backups/bale_crm_2_t134_execution2417_postcleanup_2026-10-12.json`.
- **Next:** T-135 controlled multi-row consistency test: reuse T-133-R1 but change only the second duplicate-identity row's Price from 92000 to 89000; test if duplicate row count alone triggers the optional brand question.

## T-133 — conflicting same-product Price values; controlled replay (2026-10-12)

- **Execution 2415 — FAIL (confounded final-answer test).** Synthetic request «قیمت دفتر طراحی A3 چنده؟» used two complete/successful source rows with the same Product_ID and Name, but Price=89000 vs Price=92000, with no timestamp/version/source-precedence metadata. No source or sender node ran.
- Product Evidence Analyst returned both candidates and preserved the two numeric values, but reported `limitations=[]` and `reason_codes=[]`. Response Strategy marked the requested price `answer_status=complete`, `unresolved_requests=[]`, selected the shared Product_ID, and carried `ask_question` for `brand_preference`. Writer and Guard returned only «آیا برند خاصی برای دفتر طراحی A3 مدنظر دارید؟»; Guard reported `passed`. Thus the price was not made up, but conflict resolution was not surfaced and the final answer did not answer the price request.
- **Execution 2416 — FAIL, controlled retest (T-133-R1).** Only one synthetic customer-context field changed: `customer.context.preferences.brand_preference` from absent to `none; no specific brand preference`. Product rows, prices, request, retrieval metadata, prompts and code stayed the same. The same unrelated brand question persisted. Product Evidence again had no limitation/reason code, Strategy marked the price complete/no unresolved, Writer returned the brand question with `unresolved_requests=["price"]`, and Guard still reported `passed` while preserving the non-canonical raw unresolved key `price`.
- **Classification:** (a) CRM Question Prioritizer violated its live system rule that direct factual price requests with available evidence should use `ask_now=null` unless the missing information is genuinely needed; repeating the run with a no-preference control rules out an unknown preference as the sole cause. (b) The conflicting price pair was not represented as a limitation/unresolved contract item. Because both rows use the same Product_ID as record_id, downstream evidence cannot uniquely distinguish which source row supplied which price; this exposes a data-contract/identity issue as well as prompt/Guard coverage gaps. It is not proof that the six-agent architecture is inherently insufficient.
- **No prompt/node edits were made.** Cleanup read-back passed: workflow remains inactive/unpublished, triggerCount=0, 71 nodes; both TEMP nodes disabled; exact original TEMP code and route to Identify Business restored; Response Guard disconnected. Legacy `DISCONNECTED_NODE` warnings for `Edit Fields` and `Parse Validator Output` remain unchanged.
- Snapshot trail: `backups/bale_crm_2_t133_conflicting_price_preflight_2026-10-12.json`; `backups/bale_crm_2_t133_execution2415_postcleanup_2026-10-12.json`; `backups/bale_crm_2_t133_control_r1_preflight_2026-10-12.json`; `backups/bale_crm_2_t133_control_r1_execution2416_postcleanup_2026-10-12.json`.
- **Next:** T-134 — direct single-product price inquiry with one numeric source row and complete/success retrieval, with brand preference absent. This isolates the brand-question defect from conflicting-record identity.
## T-130-SP — single-product T-120 regression after T-129 cleanup (2026-10-12)

- **Repository test label:** T-130-SP. `T-130` is already used in the project index for the cross-product/cross-attribute case at Execution 2412; this is a distinct retest of the stored T-120 envelope, so the historic label is preserved.
- **Execution 2414 — PASS, 9/9 checks.** Workflow `bale_crm 2` / `5JoiNHqrA5YFLnYS`; request: «قیمت دفتر طراحی A3 چنده؟»; synthetic user `synthetic-t120`; product retrieval `partial`; one source row `SYNTH-PROD-A3` / «دفتر طراحی A3» with `Price=null`, `Inventory=4`, configured unit تومان.
- **Observed Writer/Guard boundary:** Writer returned an answer stating that the price was not recorded, but incorrectly marked `answer_status=complete`, `covered_requests=["price_inquiry"]`, and `unresolved_requests=[]`. Guard normalized this to `answer_status=unable_to_verify`, `covered_requests=[]`, exactly one standard `product_price` unresolved item, `guard.status=review_required`, and diagnostic `partial_product_price_canonicalized`. The T-129 item-specific preservation branch did not activate on this one-product generic request.
- **Acceptance checks:** no price amount or currency was invented; standard `product_price` remained unresolved; `covered_requests` was empty; final status was `unable_to_verify`; Guard requested review; no unrelated question; all selected answer-path nodes were successful; no Google Sheets, CRM, Qdrant, lookup or message-send nodes ran.
- **Pretest safety baseline:** `backups/bale_crm_2_t129_postcleanup_verified_preT130_2026-10-12.json` — read back from GitHub, valid JSON, all 18 live/safety checks passed.
- **Post-cleanup snapshot:** `backups/bale_crm_2_t130_sp_execution2414_postcleanup_2026-10-12.json` — read back from GitHub, valid JSON; records Execution 2414 and post-cleanup state. Current live version `f6b28405-14e3-4be8-af97-a5500193ff7a`, updatedAt `2026-10-12T15:03:09.084Z`.
- **Cleanup read-back:** workflow remained `active=false`, `activeVersionId=null`, `triggerCount=0`, 71 nodes; both TEMP nodes disabled; exact original TEMP input code restored; TEMP Input → Identify Business restored; Response Guard has no outgoing connection. Legacy `DISCONNECTED_NODE` warnings for `Edit Fields` and `Parse Validator Output` were not changed.
- **Next:** T-133 — conflicting source values for the same requested product/attribute, synthetic answer-layer envelope only. Do not patch prompts/graph before evidence review. T-132 validator-branch disconnection remains a separate documented orchestration issue, not proof by itself that six agents are insufficient.
## T-132 — read-only graph audit; Request Validator branch is disconnected (2026-10-12)

- Read-only live audit of `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `aa87d513-ed68-46c5-b64f-4f0e39c3fc94`, 71 nodes, inactive/unpublished, zero triggers.
- **High-severity structural finding:** `Request Validator` receives data from `Merge1` and its Groq model but has no outgoing connection. `Parse Validator Output` has no incoming connection, yet its output is connected to `Merge2` input 1. Parser code explicitly reads `$input.first().json.output`, parses JSON, and validates `action` and `reason`, which strongly indicates it is intended to parse Request Validator's response.
- `Merge2` uses `combineByPosition`, with input 0 from `Merge1` and input 1 from the disconnected parser. Current graph therefore cannot deliver the validator result to the parser; likely impact is a broken validation/merge branch. This is a confirmed disconnection; full-path runtime impact has not yet been tested.
- Minimal repair candidate only: add main edge `Request Validator` output 0 -> `Parse Validator Output` input 0. No change was made pending user approval. If approved, make only this edge change, read back the graph, run one synthetic validator-branch test and inspect the path through `Merge2` and `If`; do not change Merge2 mode or downstream routing in the same test.
- Separate finding: `Edit Fields` has no inbound edge and contains a hard-coded test payload, likely a legacy/manual input. The only trigger node is disabled `TEMP Caller Test Trigger`; no normal webhook/chat/execute-workflow trigger was found. This workflow is not verified as independently triggerable/production-ready. Do not reconnect or delete nodes without clarifying intended invocation.
- Snapshot: `backups/bale_crm_2_t132_graph_audit_2026-10-12.json`.
- Workflow remains inactive/unpublished, TEMP caller nodes disabled, original TEMP input and route restored, Response Guard disconnected. No graph changes, external data writes or outbound messages in T-132.
- **Next:** ask user to approve the one-edge validator repair, or stop at read-only audit.

## T-131 — exact-versus-similar product variant attribution (2026-10-12)

- Synthetic required product retrieval was partial and returned two records: exact requested model `خودکار ژل آبی مدل G2` with `Price=null`, and distinct variant `خودکار ژل آبی مدل G2 Pro` with `Price=45000`, `Inventory=5`.
- Execution 2413 — **PASS, 11/11 targeted checks**. Product Evidence preserved both record identities/fields. Writer said G2's price was not recorded and separately stated `45,000 تومان` only for “مدل مشابه G2 Pro”. Guard did not assign the variant price to G2; exact request remained unresolved as `product_price`, `answer_status=unable_to_verify`, Guard `review_required`, no unnecessary question.
- Snapshot trail: `backups/bale_crm_2_t131_preflight_2026-10-12.json`, `backups/bale_crm_2_t131_execution2413_precleanup_2026-10-12.json`, `backups/bale_crm_2_t131_patch_postcleanup_2026-10-12.json`.
- Cleanup live-verified at version `aa87d513-ed68-46c5-b64f-4f0e39c3fc94`: inactive/unpublished, 71 nodes, zero triggers, TEMP nodes disabled, original code/route restored, Response Guard disconnected. No external data I/O or outbound messages.
- Interpretation: this is one successful variant-attribution case, not proof that all similarity/variant cases are safe. Continue with overlapping names, model/size differences, partial/empty retrieval and evidence lineage.
- **Next T-132:** read-only graph audit of the persistent `DISCONNECTED_NODE` warnings for `Edit Fields` and `Parse Validator Output`. Inspect parameters, inbound/outbound connections, references/expressions, and live answer-path dependency. Classify each as intentional orphan, dead legacy node, or possibly missing connection; do not reconnect/delete without evidence.

## T-130 — cross-product/cross-attribute coverage; availability Guard normalization (2026-10-12)

- Baseline Execution 2411 — PASS WITH LIMITATION. Synthetic request asked price and inventory for two products with complementary missing fields: `دفتر طراحی A3` Price=89000 / Inventory=null; `خودکار ژل آبی مدل G2` Price=null / Inventory=12. Correct value attribution and no fabrication passed. Guard additionally emitted generic `product_availability` alongside the specific notebook Inventory unresolved request.
- The first audit predicate for “no notebook inventory claim” was overly broad and returned false because it matched Persian uncertainty wording, not a positive stock claim. The actual final answer was reviewed directly; no notebook quantity/stock status or pen price was invented.
- Only Response Guard's partial-product-availability canonicalization block was changed. The new logic suppresses generic `product_availability` only when every missing-Inventory row is represented by an item-specific unresolved request matching normalized product name/ID; generic fallback remains when no such precise unresolved item exists.
- Execution 2412 — **PASS, 13/13 targeted checks**. Notebook price and pen inventory covered; notebook inventory and pen price remain specifically unresolved; no generic `product_price` or `product_availability` duplicates; no cross-record transfer; `answer_status=partial`, Guard `review_required`, no unnecessary question.
- Snapshots: `backups/bale_crm_2_t130_preflight_2026-10-12.json`, `backups/bale_crm_2_t130_execution2411_precleanup_2026-10-12.json`, `backups/bale_crm_2_t130_availability_guard_patched_pretest_2026-10-12.json`, `backups/bale_crm_2_t130_execution2412_precleanup_2026-10-12.json`, `backups/bale_crm_2_t130_patch_postcleanup_2026-10-12.json`.
- Cleanup live-verified at version `e83c2b9b-4a06-49cf-82dc-91e40dbd3b91`: inactive/unpublished, 71 nodes, zero triggers, TEMP nodes disabled, original input/route restored, Response Guard disconnected. T-129 price fix remains.
- Structural conclusion: T-128 and T-130 revealed similar but attribute-specific duplicate unresolved markers in Guard. Two narrow contract fixes now pass targeted regressions. This is evidence of a shared Guard normalization pattern, not evidence that six agents are sufficient or insufficient. Continue broad generic testing before any completeness claim; consider structural redesign only if failures recur across independent domains/scenarios after scoped corrections.
- Next: T-131, similar product variants with a distinguishing model/size attribute and partial/empty retrieval; verify exact-vs-similar distinction, per-record attribute attribution, and no generic duplicate unresolved requests.

## T-128/T-129 — multi-product price attribution and unresolved-request normalization (2026-10-12)

- T-128 / Execution 2409 — **PASS WITH LIMITATION**. Synthetic two-product request: `دفتر طراحی A3` had source `Price=89000`; `خودکار ژل آبی مدل G2` had `Price=null`; required product retrieval was partial. Writer/Guard preserved the known price on the correct product and did not invent the pen price. Limitation: Guard returned both item-specific unresolved price and generic `product_price`.
- Root cause localized to Response Guard's partial-product-price canonicalization branch, which always appended the generic alias even when a precise item-specific unresolved request was already present.
- T-129 changed only that branch. When every missing-price row is represented by an unresolved request containing the normalized matching product name/ID, Guard now suppresses the duplicate generic marker; otherwise generic `product_price` fallback remains for single-item/nonspecific cases.
- T-129 / Execution 2410 — **PASS, 11/11 targeted checks**. Same synthetic multi-product case; `89000 تومان` only for دفتر طراحی A3, pen Price=null not fabricated, known price covered, exactly one item-specific unresolved request for the pen, no generic duplicate, `answer_status=partial`, Guard `review_required`, no unnecessary question. Response copy still repeats the absence/unverifiability concept in the pen-price sentence; separate copy-quality issue.
- Snapshot trail: `backups/bale_crm_2_t128_preflight_2026-10-12.json`, `backups/bale_crm_2_t128_execution2409_precleanup_2026-10-12.json`, `backups/bale_crm_2_t128_patch_postcleanup_2026-10-12.json`, `backups/bale_crm_2_t129_guard_prepatch_2026-10-12.json`, `backups/bale_crm_2_t129_guard_patched_pretest_2026-10-12.json`, `backups/bale_crm_2_t129_execution2410_precleanup_2026-10-12.json`, `backups/bale_crm_2_t129_patch_postcleanup_2026-10-12.json`.
- Cleanup independently read back: workflow version `7d77e735-0303-46e4-b413-68d99bcbe35b`, 71 nodes, inactive/unpublished, zero triggers; TEMP Caller nodes disabled; original TEMP code and route to Identify Business restored; Response Guard disconnected. No live data writes, real messages, sender path, activation or publication.
- Architecture note: this is evidence of a local Guard contract/normalization bug, not proof that six agents are sufficient or insufficient. Do not claim system completeness from targeted tests. Continue generic matrix testing across multiple products/attributes, mixed domains, ambiguity, empty/error/partial retrieval, contradictory evidence, and attribution. Repeated failures across independent cases after local fixes should trigger a structural review of agent boundaries/contracts instead of endless symptom patches.
- Next: T-130 cross-product/cross-attribute matrix; two named products, price+availability requested, complementary missing fields, partial required retrieval. Check per-item/per-attribute coverage and unresolved requests, no cross-record value transfer or invented facts.

## T-124 to T-127 — partial-retrieval precision and CRM question regression (2026-10-12)

- T-124 / Execution 2405 — PASS. With product retrieval partial but the matching row containing Price=89000 and Inventory=4, Guard's revised caveat says catalogue options/details may not be fully covered; it no longer claims those known numeric fields are unconfirmed. The missing currency unit is separately disclosed; unresolved price_currency_unit, answer_status partial, Guard review_required.
- T-125 / Execution 2406 — FAIL before prompt fix. Product was success/full; service retrieval partial/result_count=2 with one matching service record having Price=35000, Duration=20 minutes and Availability=available. CRM Question Prioritizer asked for binding_page_count without a source-backed per-page pricing rule; Strategy marked service_price_and_duration unresolved even though Writer included both supplied values. The partial service coverage caveat itself was accurate.
- T-126 / Execution 2407 — PASS control: same message/records, with only service retrieval metadata switched to success/full. CRM ask_now=null, Strategy unresolved empty, covered product_price and service_price_and_duration, both prices and duration source-backed, answer_status complete, Guard passed. This shows the question in T-125 depended on partial retrieval metadata.
- Root cause was scoped to the CRM Question Prioritizer prompt: existing source/factual rules explicitly protected product records but did not impose equivalent behavior for service Price/Duration in partial retrieval. No graph/agent topology change was warranted by the evidence.
- T-127 prompt-only patch appended SERVICE-FACTUAL-QUERY RULE: requested service Price/Duration/Availability present on the matched record suppresses ask_now even when catalogue coverage is partial; do not infer that price/duration depends on page count/quantity absent an explicit source-backed policy or customer request for a tailored quote.
- T-127 / Execution 2408 — PASS. Same partial-service mixed request now returned ask_now=null, no false unresolved request, covered both product_price and service_price_and_duration, preserved 89000 تومان / 35000 تومان / 20 minutes, appended a service-only catalogue coverage caveat, answer_status partial and Guard review_required.
- Snapshots: T-124 `backups/bale_crm_2_t124_prepatch_2026-10-12.json`, `backups/bale_crm_2_t124_execution2405_precleanup_2026-10-12.json`, `backups/bale_crm_2_t124_patch_postcleanup_2026-10-12.json`; T-125/T-126 paths recorded in CURRENT_STATE.md; T-127 `backups/bale_crm_2_t127_crm_prompt_prepatch_2026-10-12.json`, `backups/bale_crm_2_t127_prompt_patched_pretest_2026-10-12.json`, `backups/bale_crm_2_t127_execution2408_precleanup_2026-10-12.json`, `backups/bale_crm_2_t127_patch_postcleanup_2026-10-12.json`.
- Final T-127 cleanup live-verified: version `fdb46765-95e9-40b6-9b12-728d868d1975`, inactive/unpublished, 71 nodes, zero triggers, TEMP nodes disabled, original input/route restored, Response Guard disconnected. T-119/T-120/T-122/T-123/T-124 Guard fixes remain. No external data reads/writes or sends.
- n8n still emits existing disconnected-node warnings for Edit Fields and Parse Validator Output; these nodes were not changed.
- Next T-128: multi-product per-record field association, two named products where only one has numeric Price, the other Price null/missing, required product retrieval partial. Verify no cross-product price attribution and canonical unresolved request. No architectural limitation proven; T-125 defect was corrected at prompt level.

## Previous accepted T-119 regression — Execution 2399

- Required product retrieval `partial`, matching product `SYNTH-PROD-A3`, `Inventory=null`; final `answer_status=unable_to_verify`, `covered_requests=[]`, unresolved `product_availability`, no current question, Guard `review_required`. T-119 snapshots and the original Execution 2398 diagnostic remain below.
## Earlier T-119 diagnostic — Execution 2398 — FAIL (one acceptance criterion)

- Original scenario: synthetic required product retrieval `partial`, one matching product record `SYNTH-PROD-A3`, `Inventory=null`, `result_count=1`, `coverage_complete=false`. No live Qdrant, CRM, Google Sheets, Product Indexer, sender path, or customer data was used.
- Execution 2398 runtime status was `success` (2026-10-12T11:51:21.489Z–11:51:48.282Z), but acceptance failed one criterion: unresolved key was `availability`, expected `product_availability`. Other six criteria passed.
- Execution 2398 pre-cleanup snapshot: `backups/bale_crm_2_t119_execution2398_precleanup_2026-10-12.json` (commit `f4606ea58eb35cd6e57dc16a5af7a86b005daf50`). The earlier preflight/harness snapshots and diagnostic history remain available.

## 2026-10-10 — ثبت پرونده تحویل اولیه

### هدف
ساخت حافظه پایدار برای ادامه پروژه n8n CRM توسط دستیارهای مختلف، بدون انتقال دستی فایل در هر نشست.

### GitHub
- مخزن: https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory
- وضعیت تأییدشده از GitHub connector: repository موجود، private، default branch برابر `main`.
- مجوزهای برگشتی: admin=true، push=true، pull=true.
- تست واقعی نوشتن: ایجاد `README.md` با commit `ae0b0f470e4dc108bd4b4c7b1b9d8a18127fbd58` موفق بود.
- منابع: مستندات رسمی GitHub می‌گویند API محتوا می‌تواند فایل بسازد/به‌روزرسانی کند؛ برای به‌روزرسانی فایل موجود باید SHA فعلی فایل ارسال شود. https://docs.github.com/en/rest/repos/contents

### وضعیت n8n گزارش‌شده در نشست قبلی؛ نیازمند بازخوانی زنده
- Base URL: `https://desktop-60tp8ff.tail10f800.ts.net`
- `Product Lookup`, ID `Sos2bwKzNFh1Bnoq`: آخرین snapshot گزارش‌شده inactive بود؛ مسیر:
  `When Executed by Another Workflow → Prepare Product Search → HTTP Product Search Gateway → Parse Product Results`.
  تناقض: nodeCount=3 گزارش شده بود اما چهار نام نود ذکر شد. تاریخچه قدیمی‌تر Agent + Qdrant tool را ثبت کرده بود.
- `Product Indexer`, ID `HWl3w4iMas70Owsq`: آخرین snapshot گزارش‌شده active بود؛ مسیر عمومی index/search محصول و خدمت در کد دیده شده بود. اتصال واقعی Google Sheets به مسیر index باید دوباره بررسی شود.
- `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`: اجرای مستقیم با ابزار قبلی رد شد چون trigger workflow جزو triggerهای پشتیبانی‌شده نبود؛ این خطا به‌تنهایی خرابی کل workflow را ثابت نمی‌کند.

### تست‌های قبلی Qdrant/Indexer — گزارش نشست قبل
- Execution 1734: Product_ID 1004، Price=999999، Brand=کاسترول، Car=پژو 206؛ upsert و read-back گزارش‌شده موفق.
- Execution 1735: Product_ID 1005، Price=1250000، Brand=کاسترول، Car=پژو 206؛ upsert و read-back گزارش‌شده موفق.
- Execution 1736: Product_ID 1008، Price=980000، Brand=کاسترول، Car=پژو 207؛ upsert و read-back گزارش‌شده موفق.
- Execution 1737: collection Qdrant در آن زمان green، points_count=6، vector size=3072، distance=Cosine.
- این نتایج تست‌های قبلی‌اند؛ تعداد نقاط و وضعیت فعلی باید دوباره خوانده شوند. این تست‌ها ثابت نمی‌کنند تغییر Google Sheets به‌تنهایی Qdrant را sync می‌کند.

### Execution 1738 — تست شکست‌خورده Product Lookup
ورودی نمونه:
```json
{
  "user_id": "test",
  "query": "محصولات برند کاسترول",
  "lookup_type": "product_search",
  "filters": {"brand": "کاسترول"}
}
```
نتیجه گزارش‌شده:
- خطای `ExpressionExtensionError: invalid syntax` در `options.searchFilterJson`.
- Agent پس از دو iteration با `Max iterations (2) reached` شکست خورد.
- نتیجه: ناموفق؛ جست‌وجوی keyword تأیید نشده.
- در همان نشست تغییر موقت expression و تلاش rollback و حذف نودهای موقت انجام شده بود؛ rollback کامل روی topology فعلی تأیید نشده است. وضعیت زنده را پیش از هرگونه تغییر بخوان.

## 2026-10-10 — بازخوانی زنده و تثبیت توپولوژی

### دسترسی‌ها
- n8n MCP: خواندن فهرست ۱۲ Workflow، جزئیات Workflowها، ۱۸ متادیتای credential و execution data موفق بود.
- GitHub: مخزن private `maedeghodsi2-ctrl/n8n-crm-project-memory` خوانده شد؛ مجوزهای مخزن admin/push/pull همگی true هستند.
- فایل‌های `AI_RULES.md`, `NEXT_ACTION.md`, `PROJECT_MASTER.md`, `SESSION_LOG.md` به‌عنوان مرجع خوانده شدند.
- هیچ workflow یا دادهٔ کسب‌وکار در این مرحله تغییر داده نشد.

### Product Lookup — topology زنده تأیید شد
- Workflow ID: `Sos2bwKzNFh1Bnoq`
- active=false; updatedAt=`2026-10-10T05:05:10.131Z`; versionId=`c762aec1-ebad-48b6-b0c0-aa64c64f918f`
- دقیقاً ۴ نود هستند:
  1. `When Executed by Another Workflow` — executeWorkflowTrigger
  2. `Prepare Product Search` — Code
  3. `HTTP Product Search Gateway` — HTTP Request
  4. `Parse Product Results` — Code
- اتصال‌ها خطی و تأییدشده‌اند: Trigger → Prepare Product Search → HTTP Product Search Gateway → Parse Product Results.
- تناقض گزارش پیشین حل شد: شمارش ۳ نود اشتباه بوده؛ در snapshot زنده چهار نود وجود دارد. توپولوژی Agent + Qdrant قدیمی دیگر topology فعلی Product Lookup نیست.

### اجرای واقعی Product Lookup
- Execution 1888، mode=integrated، status=success، آخرین نود `Parse Product Results`.
- ورودی: query=`محصولات برند کاستروول`, filters=`{"brand":"کاسترول"}`, user_id=`100001`.
- Prepare Product Search مقدارها را حفظ کرد و gateway پاسخ واقعی با ۳ محصول برگرداند؛ هر سه Brand=`کاسترول`.
- خروجی‌ها: Product_ID 1005 (Car=پژو 206), 1004 (Car=پژو 206), 1008 (Car=پژو 207). نتیجه از نظر اعمال فیلتر برند سازگار است؛ typo موجود در query به‌تنهایی باعث از کار افتادن فیلتر ساختاری نشد.
- Execution 1883 نیز query برند را با status=success و سه محصول از همان برند برگرداند.
- در این بررسی هیچ پارامتر یا topologyای تغییر نکرد.

### مسیر جست‌وجو در Product Indexer
- Workflow ID: `HWl3w4iMas70Owsq`, active=true, updatedAt=`2026-10-10T05:05:07.618Z`, versionId=`6e21f88f-b552-4551-be1d-564690f55d81`.
- `Default Data Loader1` برای `mode=search` دامنه را product/service تشخیص می‌دهد؛ service را به collection `services` و product را به `products` می‌فرستد.
- فیلترهای ساختاریافته به `qdrant_filter.must` تبدیل می‌شوند؛ service exact keys شامل `metadata.Service_ID`, `metadata.Category`, `metadata.Car`, `metadata.Related_Product`, `metadata.Brand`, `metadata.Specification`, `metadata.Availability` هستند.
- نود `HTTP Qdrant Product Search` از `$json.collection` استفاده می‌کند و درخواست را به `/collections/{collection}/points/search` می‌فرستد؛ body دارای `vector`, `limit:10`, `with_payload:true`, `filter:$json.qdrant_filter` است.
- Execution 1903 موفق بود؛ query خدمت با Car=پژو 206 و Specification=10W40، یک خدمت Service_ID=2002 با Car=پژو 206 و Specification=10W40 برگرداند. این execution با pinData شروع شده است؛ بنابراین برای صحت pipeline دارای embedding واقعی یا اتصال زنده در تمام مراحل، evidence محسوب نمی‌شود، اما خروجی ثبت‌شده با filter و نتیجهٔ مورد انتظار سازگار است.

### Service Lookup — topology زنده
- Workflow ID: `gONgzHHGqdCHDDge`, active=false, updatedAt=`2026-10-10T05:05:12.652Z`, versionId=`c5b4a1bb-b5e2-4f91-802e-ccadf2afb40d`.
- ۴ نود خطی: `When Executed by Another Workflow → Prepare Service Search → HTTP Service Search Gateway → Parse Service Results`.
- Execution 1890 status=success بود اما filters ورودی خالی بود و ۱۰ سرویس برگشت؛ بنابراین این اجرا آزمون اعمال فیلتر exact نیست.

### Service Indexer — اجرای اخیر
- Workflow ID `mEad1xwhDxR63Mmg`, active=false, updatedAt=`2026-10-10T05:03:30.411Z`.
- Execution 1901 status=success. نودهای آن شامل Get Service Rows, Loop Service Rows (Batch 2), Default Data Loader Service, HTTP Gemini Service, Merge Service و HTTP Qdrant Service بودند.
- دادهٔ embedding مشاهده‌شده در execution برابر نمونه کوتاه `[0.001,0.002,0.003]` است؛ به همین علت این execution به‌عنوان تأیید embedding واقعی Gemini در نظر گرفته نمی‌شود. Execution 1875 نیز قبلاً در HTTP Gemini Service با خطای memory crash شکست خورده بود.
- یک API key در پارامتر header یکی از نودهای HTTP Gemini به‌صورت مستقیم تنظیم شده است. مقدار secret عمداً در این گزارش درج نمی‌شود. لازم است کلید در provider rotate شود و credential امن جایگزین مقدار ثابت شود.

### وضعیت تست بعدی
توپولوژی Product Lookup ثبت و تناقض قبلی رفع شده است. قدم بعدی پروژه، تست کنترل‌شده‌ای برای اعمال فیلترهای exact در Service Search از طریق gateway با یک مجموعه فیلتر غیرخالی است؛ یک متغیر در هر تست تغییر کند و تست success نود به‌تنهایی معادل correctness تلقی نشود.


## ادامه همان نشست — تلاش تست زنده Service Lookup

- فراخوانی ابزار execute_workflow برای Service Lookup با ورودی فیلتر ساختاریافته رد شد؛ خود ابزار اجازهٔ اجرای مستقیم این workflow را نداد چون trigger آن فقط `Execute Workflow Trigger` است، نه یکی از triggerهای مجاز برای اجرای مستقیم.
- در نتیجه execution جدیدی از wrapper ایجاد نشد و **تست زندهٔ Service Lookup انجام‌نشده باقی مانده است**؛ این شکست ابزار نباید به‌عنوان شکست منطق workflow تفسیر شود.
- Execution 1903 از Product Indexer همچنان فقط شواهد خروجی قبلی و دارای `pinData` است؛ نباید به‌عنوان تست واقعی wrapper یا embedding واقعی Gemini ثبت شود.
- قدم بعدی اصلاح‌شده: چون Service Lookup فقط ورودی زیرورکفلو است، آن را از یک trigger واقعیِ caller (مثلاً مسیر آزمایشی موجود در `bale_crm 2` که نود `TEMP QA Trigger 20261010` در execution 1884 داشت) با ورودی فیلترشده صدا بزن؛ قبل از اجرا topology و ورودی نود caller را دوباره بخوان و مطمئن شو مسیر آزمایشی به پاسخ‌گویی/ارسال پیام مشتری یا نوشتن دادهٔ غیرمرتبط وصل نیست. اگر اجرای caller ممکن است side effect داشته باشد، به‌جای آن فقط gateway واقعی `/webhook/service-search` را با ورودی JSON مشخص آزمایش کن.
- هیچ تغییری در workflow در این تلاش انجام نشد.


## 2026-10-10 — استانداردسازی حافظهٔ پروژه و هم‌راستاسازی قدم بعدی

- recorded_at_utc: 2026-10-10T10:00:46.095Z
- recorded_at_local: 2026-10-10T12:00:46.095+02:00 Europe/Berlin
- هدف: بررسی اینکه حافظهٔ GitHub برای تحویل پروژه به دستیارهای دیگر کافی و یکدست است؛ ثبت وضعیت کلی، تست‌ها، مشکلات و قدم بعدی.
- نوع شواهد: LIVE_VERIFIED + EXECUTION_VERIFIED + USER_PROVIDED + HISTORICAL.
- محدودهٔ این نشست: فقط مستندات GitHub. هیچ workflow، node، connection، prompt یا دادهٔ Google Sheets/Qdrant تغییر نکرد.

### قوانین و قالب داده
- فایل موجود AI_RULES.md تکمیل شد: ترتیب اجباری شروع، تست تک‌متغیره، تفاوت status اجرا با صحت داده، ممنوعیت اتکا به pinned/mock، حفظ محدودهٔ درخواستی کاربر و روند به‌روزرسانی GitHub.
- فایل جدید RECORDING_PROTOCOL.md ساخته شد: timestamp UTC و محلی Europe/Berlin، حفظ event_timeهای منبع، برچسب شواهد، قالب تست، و قوانین خواندن SHA/نوشتن/تأیید مجدد.
- README.md به‌روزرسانی شد تا ترتیب شروع همهٔ دستیارها و نقش هر فایل را مشخص کند.
- SESSION_LOG.md append-only باقی ماند؛ این یادداشت به انتهای آن افزوده شد.
- PROJECT_MASTER.md بازنویسی شد تا خلاصهٔ جاری و تست‌های تأییدشده/نامشخص را در یک محل نگه دارد.
- NEXT_ACTION.md با خواستهٔ ثبت‌شدهٔ کاربر همسو شد: تمرکز بعدی Product Lookup و keyword/retrieval است؛ تست Service دیگر قدم اول نیست.
- بعد از نوشتن، فایل‌ها از GitHub دوباره خوانده شدند تا ذخیره‌شدن بررسی شود.

### خلاصهٔ کلی پروژه
هدف پروژه CRM/اتوماسیون چندایجنته و عمومی روی n8n است: ورود پیام Bale، Customer State/Memory و Business Context، Request Validator، Planner/Task Generator، Query Builderهای تخصصی، Product/Service/CRM Lookup و استفاده از Google Sheets و Qdrant. مرحلهٔ کنونی کیفیت retrieval محصول است؛ معماری فعلاً نباید بازنویسی شود.

### یافته‌های فعلی مهم
- وضعیت live Product Lookup: ID `Sos2bwKzNFh1Bnoq`, active=false، چهار نود و مسیر Gateway تأیید شد. اختلاف تعداد نودهای گزارش قبلی حل شد.
- وضعیت live Product Indexer: ID `HWl3w4iMas70Owsq`, active=true.
- Execution 1888: mode=integrated/status=success، query «محصولات برند کاستروول»، filters.brand=کاسترول؛ Product_IDهای 1005، 1004 و 1008 برگشتند و برند هر سه کاسترول بود.
- با توجه به جدول کاربری 2026-10-09، چهار محصول کاسترول وجود داشتند و 1009 در خروجی 1888 نبود. این اختلاف حل نشده و علت آن از شواهد فعلی قطعی نیست.
- دادهٔ تاریخی Qdrant در 2026-10-09 چهار point داشت و 1004 با Price=950000 و Car=سمند بازگشته بود؛ بعداً تست‌های 1734–1736 برای 1004/1005/1008 و read-back موفق گزارش شدند. این شواهد ثابت نمی‌کند کل ۲۰ ردیف شیت همگام است.
- Execution 1738 از توپولوژی Agent/Tool قدیمی خطای Search Filter داشت. topology فعلی Product Lookup از Gateway استفاده می‌کند؛ آن خطای قدیمی را نباید بدون تست جدید به مسیر فعلی نسبت داد.
- Executionهای Service 1890 و 1903 برای صحت فیلتر واقعی کافی نیستند (1890 با filters خالی؛ 1903 دارای pinData). تلاش اجرای مستقیم wrapper Service Lookup هم به‌دلیل نوع Trigger توسط ابزار رد شد و execution جدیدی نساخت.
- مسئلهٔ full-sheet sync و تازگی کامل collection همچنان باز است.
- قاعدهٔ همکاری در AI_RULES ثبت شده: موضوعی که کاربر از محدودهٔ فعلی خارج کند، نباید بی‌درخواست در NEXT_ACTION یا پاسخ‌های بعدی دوباره مطرح شود.

### تصمیم و قدم بعدی
یک تست واقعی Product Lookup برای query «روغن موتور 405 10W40» با فیلترهای category=روغن موتور، car=پژو 405، brand=کاسترول انجام شود. خروجی مورد انتظار از snapshot شیت کاربر Product_ID=1009 است. قبل از اجرا مسیر caller و side effectها بررسی شوند. در صورت نبودن خروجی، Qdrant را فوراً re-index نکن؛ نخست مشخص کن تست واقعاً زنده بوده و اختلاف در retrieval/data coverage کجاست.


## 2026-10-10 — Product Lookup regression: Product_ID 1009 و پوشش collection
- recorded_at_utc: 2026-10-10T11:16:49Z
- recorded_at_local: 2026-10-10T07:16:49-04:00 (IANA timezone name not independently verified)
- هدف: تشخیص اینکه نبودن محصول 1009 از query/filter، embedding/retrieval، یا پوشش دادهٔ Qdrant ناشی می‌شود.
- نوع شواهد: EXECUTION_VERIFIED + LIVE_VERIFIED + USER_PROVIDED + INFERENCE.
- Workflow / ID: Product Indexer / `HWl3w4iMas70Owsq` (active=true، versionId=`6e21f88f-b552-4551-be1d-564690f55d81`، updatedAt=`2026-10-10T05:05:07.618Z`).
- Workflow مسیر wrapper: Product Lookup / `Sos2bwKzNFh1Bnoq` (active=false؛ تست‌های این بخش از webhook زندهٔ Product Indexer انجام شد، نه از wrapper).
- Execution ID و زمان رویداد:
  - 1904 — `2026-10-10T11:15:07.227Z` تا `2026-10-10T11:15:09.968Z`
  - 1905 — `2026-10-10T11:16:02.648Z` تا `2026-10-10T11:16:04.092Z`
  - 1906 — `2026-10-10T11:16:05.030Z` تا `2026-10-10T11:16:07.021Z`
  - 1907 — `2026-10-10T11:16:07.523Z` تا `2026-10-10T11:16:09.636Z`

### ورودی‌ها و نتایج
1. **Execution 1904 — فیلترهای exact برای محصول 1009**
   - ورودی: query=`روغن موتور 405 10W40`; filters=`{category:"روغن موتور", car:"پژو 405", brand:"کاسترول"}`.
   - Default Data Loader1 فیلترها را به سه شرط `metadata.Brand`, `metadata.Car`, `metadata.Category` تبدیل کرد؛ query embedding زنده با طول 3072 ساخته شد.
   - Qdrant پاسخ `status=ok` اما `result=[]` داد؛ Parse Product Search Results تعداد صفر را برگرداند.
   - نتیجه: اجرای زنده موفق بود اما محصول مورد انتظار پیدا نشد.
2. **Execution 1905 — فقط فیلتر برند**
   - ورودی: query=`محصولات برند کاسترول`; filters=`{brand:"کاسترول"}`.
   - خروجی: فقط سه محصول 1004، 1005 و 1008.
3. **Execution 1906 — query بدون فیلتر**
   - ورودی: query=`روغن موتور 405 10W40`; filters خالی.
   - خروجی: شش شناسهٔ 1008، 1004، 1005، 1001، 1003 و 1002؛ هیچ‌کدام 1009 نیستند. درخواست به Qdrant دارای `limit:10` بود و فقط شش نتیجه برگشت.
   - نتیجه: جست‌وجوی معناییِ بدون فیلتر برای عبارت «405» محصول‌های 206/207 و حتی فیلتر روغن را هم بالا آورد؛ این شاهدی از بازیابی معناییِ نامرتبط برای پرسش مدل/خودرو است، نه اثبات اینکه خود query باید عوض شود.
4. **Execution 1907 — فیلتر مستقیم شناسه**
   - ورودی: query=`روغن موتور 405 10W40`; filters=`{Product_ID:1009}`.
   - Loader شرط `metadata.Product_ID match 1009` ساخت؛ Qdrant پاسخ `result=[]` داد.
   - نتیجه: در collection قابل‌جست‌وجوی فعلی هیچ point منطبق با payload key/value مورد انتظار برای Product_ID=1009 دیده نشد.

### تشخیص فعلی
- **INFERENCE با اطمینان بالا:** مشکل اصلی فعلی را نباید با تغییر prompt یا ضعیف‌کردن فیلتر exact درمان کرد. فیلترهای exact به‌درستی به Qdrant فرستاده می‌شوند؛ فیلتر ID=1009 هم نتیجه‌ای ندارد و query بدون فیلتر فقط شش point برمی‌گرداند که 1009 بینشان نیست. شواهد بیش از همه به پوشش ناقص/قدیمی بودن collection یا نبودن metadata مورد انتظار برای 1009 اشاره دارند.
- **LIVE_VERIFIED:** مسیر index/upsert موجود در Product Indexer یک رکورد ورودی را می‌سازد و upsert می‌کند. نودهای `Get row(s) in sheet`، `HTTP Request` مربوط به ساخت collection و `When clicking ‘Execute workflow’` در snapshot زنده disabled هستند؛ full-sheet sync فعال و اثبات‌شده نیست.
- **NOT_TESTED:** هنوز Google Sheet زنده در همین مرحله دوباره خوانده نشده؛ بنابراین باید پیش از backfill تأیید شود که رکورد 1009 و مقادیر Brand/Car/Category هنوز همان مقادیر snapshot کاربر هستند.
- **NOT_TESTED:** تعداد کل pointها با endpoint مستقل `/points/count` خوانده نشده؛ شش نتیجهٔ جست‌وجوی limit=10 شاهد قوی است، اما به‌تنهایی معادل count رسمی collection نیست.
- **تصمیم:** فعلاً prompt، embedding model، top-k یا exact filters را تغییر نده. اول منبع زنده و پوشش index را تأیید کن؛ سپس full-sheet indexing/backfill را با روش قابل‌برگشت و read-back مستقل اصلاح کن. برای پاسخ‌های وابسته به خودرو، پس از اطمینان از پوشش داده، ترکیب فیلتر ساختاریافته با query معنایی و آزمون تک‌متغیره بررسی شود.

### تغییرات و محدوده
- هیچ workflow، node، connection، prompt یا رکورد Google Sheets/Qdrant تغییر داده نشد. فقط چهار اجرای تشخیصی روی webhook جست‌وجوی موجود انجام شد؛ این اجراها read/search بودند.
- **ثبت شفاف نشست قبلی:** در نشست قبلی فقط فایل‌های GitHub تغییر داده شدند و هیچ Workflow، node یا داده‌ای در n8n تغییر نکرد.
- rollback: لازم نبود؛ تغییر runtime انجام نشد.
- قدم بعدی: منبع زندهٔ Google Sheets را به‌صورت read-only تأیید کن، سپس یک روش امن برای sync تمام ردیف‌های محصول به collection طراحی/اجرا کن و نتیجه را با count/read-back و تست مجدد 1009 اثبات کن.

## 2026-10-10 — همگام‌سازی واقعی Product Sheet با Qdrant و regression کامل شناسه‌ها
- recorded_at_utc: 2026-10-10T11:42:42Z
- recorded_at_local: 2026-10-10T13:42:42+02:00 Europe/Warsaw
- هدف: خواندن شیت کامل در دسترس، رفع علت نبودن Product_ID=1009، همگام‌سازی ردیف‌های فعلی و اثبات read-back/retrieval پیش از ادامهٔ CRM.
- نوع شواهد: LIVE_VERIFIED + EXECUTION_VERIFIED + INFERENCE + BLOCKED.
- Workflow داده: Product Indexer / HWl3w4iMas70Owsq؛ active=true؛ activeVersionId منتشرشده 38f32a65-5c5e-456c-b565-893d197fc7e6.
- منبع: spreadsheet ID 13lzf5dHPRnVM2TNbVsdQLMPtvDxtw9zTsNV-TWHYlh4، tab product، gid 1035871870.

### 1. خواندن شیت زنده
- Execution 1909، نود Get row(s) in sheet: 20 ردیف زنده با شناسه‌های 1001 تا 1020 و headerهای Product_ID, Name, Category, Price, Inventory, Brand, Car, Description برگشت.
- ردیف 1004 در شیت زنده Price=999999، Brand=کاسترول، Car=پژو 206 بود؛ مقدار قدیمی 950000 جایگزین نشد.
- ردیف 1009: روغن موتور 405 10W40، Category=روغن موتور، Price=920000، Inventory=14، Brand=کاسترول، Car=پژو 405، Description=روغن نیمه سنتتیک 10W40.
- هیچ داده‌ای در Google Sheets نوشته/ویرایش نشد.

### 2. اصلاح پوشش Qdrant با upsert واقعی
- Execution 1910: Product_ID=1009 از دادهٔ شیت به مسیر production webhook فرستاده شد؛ Gemini embedding زنده با طول 3072 ساخته شد و Qdrant پاسخ acknowledged با operation_id=36 داد.
- Executionهای 1912 تا 1927: 16 upsert موفق دیگر برای 1001،1002،1003،1006،1007 و 1010 تا 1020. همهٔ embeddingها 3072 بُعد و همهٔ درخواست‌های Qdrant acknowledged بودند.
- جمعاً 17 upsert: 14 شناسهٔ جدید (1006،1007،1009،1010 تا 1020) و refresh سه رکورد 1001 تا 1003 برای توضیحات کامل شیت. هیچ رکوردی حذف نشد.
- 1004،1005،1008 از قبل در collection بودند؛ 1004 از قبل مقدار زندهٔ 999999 را بازمی‌گرداند.

### 3. Read-back مستقل تمام شناسه‌های 1001 تا 1020
- تمام تست‌ها با mode=search، embedding زنده، فیلتر exact روی metadata.Product_ID و Parse Product Search Results انجام شدند. همه PASS و Price/Brand/Car با شیت برابر بود.
- 1001/1941؛ 1002/1942؛ 1003/1944؛ 1004/1945؛ 1005/1946؛ 1006/1948؛ 1007/1949؛ 1008/1947؛ 1009/1911 و تأیید ترکیبی در 1929؛ 1010/1950؛ 1011/1951؛ 1012/1952؛ 1013/1960؛ 1014/1953؛ 1015/1954؛ 1016/1955؛ 1017/1956؛ 1018/1957؛ 1019/1958؛ 1020/1959.

### 4. Regressionهای جست‌وجو
- Execution 1928 — query «محصولات برند کاسترول»، filter brand=کاسترول: چهار نتیجهٔ 1004،1005،1009،1008. مشکل قبلیِ سه نتیجه و نبودن 1009 رفع شد.
- Execution 1929 — query «روغن موتور 405 10W40»، filters category=روغن موتور، car=پژو 405، brand=کاسترول: فقط Product_ID=1009.
- Execution 1930 — query «فیلتر هوا برای پژو 405»، filters category=فیلتر هوا، car=پژو 405: فقط Product_ID=1013.
- Execution 1931 — همان query روغن 405 بدون filter: 1009 رتبهٔ اول بود اما در top-10 چند نتیجهٔ نزدیک معنایی نامرتبط هم وجود داشت؛ فیلترهای ساختاریافته برای درخواست دقیق ضروری‌اند.
- تعداد: با snapshot قبلی 6 point و 14 شناسهٔ یکتای جدید، انتظار کل 20 point است؛ تمام 20 شناسه جداگانه بازیابی شدند. endpoint مستقل /points/count فراخوانی نشد، پس count رسمی collection جداگانه تأیید نشده است.

### 5. تغییرهای موقت و rollback
- برای خواندن شیت، در draft Product Indexer نود Get row(s) in sheet و trigger دستی موقتاً فعال و مسیر Webhook به Sheet تغییر داده شد. Execution 1908 ورودی خالی داشت و در Default Data Loader1 با خطای Product indexing requires Product_ID متوقف شد؛ هیچ write به Qdrant انجام نشد. پس از آن Get rows و trigger دستی دوباره disabled شدند و اتصال Webhook → Default Data Loader1 بازیابی شد. نود ساخت collection HTTP Request نیز disabled ماند.
- در draft غیرفعال bale_crm 2، User_Message برای QA به‌طور موقت تغییر کرد و به مقدار اصلی «باتری برای پژو 206 می‌خوام» برگشت.
- تلاش‌های 1932 و 1937 برای اجرای caller از MCP هیچ runData تولید نکردند؛ نود Webhook و Normalize موقت بعداً حذف شدند و TEMP Test Trigger به حالت قبلی برگشت. وضعیت نهایی read-back: bale_crm 2 active=false، 48 node، بدون TEMP QA node، ورودی User_Message اولیه و TEMP Test Trigger فعالِ اصلی. هیچ نسخه‌ای publish نشد.
- Product Indexer در پایان active=true ماند؛ activeVersionId منتشرشده ثابت ماند؛ شیت تغییر نکرد و تغییر واقعی داده فقط در Qdrant بود.

### 6. نتیجه و قدم بعدی
- علت نبودن 1009، نبودن point/پوشش ناقص collection بود؛ نه prompt یا exact filter. پس از upsert دادهٔ شیت، retrieval دقیق PASS شد.
- Product retrieval مستقیم و فیلترهای exact اکنون PASS هستند.
- BLOCKED / NOT TESTED: اجرای end-to-end از ورودی bale_crm 2 از طریق MCP هنوز انجام نشد؛ اجرای manual/Webhook در draft runData نداشت. نباید executionهای 1932/1937 را success حساب کرد.
- قدم بعدی: روش امن و پشتیبانی‌شده برای اجرای caller بدون publish/بدون پیام مشتری؛ سپس Query Builder → Product Lookup → Merge/Knowledge Builder و مرحلهٔ پاسخ نهایی را بررسی کن. در گراف فعلی نود واضح ارسال پاسخ به Bale دیده نشد.


## 2026-10-10 — تست کنترل‌شدهٔ caller تا Product Lookup و بازگردانی تغییرات موقت

- recorded_at_utc: 2026-10-10T16:22:08Z
- recorded_at_local: 2026-10-10T18:22:08+02:00 Europe/Warsaw
- نوع شواهد: LIVE_VERIFIED + EXECUTION_VERIFIED + INFERENCE.
- هدف: پیروی از روش کاربر برای تست ورودی از `Edit Fields` در ورکفلو اصلی و تست مستقل `Product Lookup` با ورودی موقت؛ در پایان همهٔ تغییرات موقت بازگردانده شوند.
- هیچ workflowای publish نشد؛ هیچ پیام واقعی برای مشتری ارسال نشد؛ Google Sheets و Qdrant تغییری نکردند.

### تست مستقل Product Lookup — موفق
- Workflow: `Product Lookup`, ID `Sos2bwKzNFh1Bnoq`.
- Execution 1966: mode=manual، status=success، 2026-10-10T16:19:03.047Z تا 16:19:10.032Z.
- برای اجرای مستقل، موقتاً اتصال `When Executed by Another Workflow → Prepare Product Search` جدا شد؛ نودهای موقت `TEMP Product Lookup Manual Test` و `TEMP Product Lookup Input` اضافه شدند و ورودی کنترل‌شده به Prepare Product Search وصل شد.
- ورودی: query=`روغن موتور 405 10W40`; filters=`{category:"روغن موتور", car:"پژو 405", brand:"کاسترول"}`; user_id=`100001`; lookup_type=`product_search`.
- اجرای زنده از `Prepare Product Search → HTTP Product Search Gateway → Parse Product Results` موفق شد. نتیجه دقیقاً یک محصول بود: Product_ID=1009، Name=`روغن موتور 405 10W40`، Category=`روغن موتور`، Price=920000، Inventory=14، Brand=کاسترول، Car=پژو 405، Description=`روغن نیمه سنتتیک 10W40`.
- بعد از تست، دو نود موقت حذف و اتصال اصلی `When Executed by Another Workflow → Prepare Product Search` بازسازی شد. read-back زنده تأیید کرد: چهار نود اصلی باقی مانده‌اند، هیچ TEMP node نمانده و workflow همچنان inactive / activeVersionId=null است.

### تست caller — Query Builder تا Knowledge Builder موفق
- Workflow: `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`.
- Execution 1961: status=success، اما **تست ورودی هدف محسوب نمی‌شود**: با وجود تغییر موقت مقدار نود Edit Fields، اجرای نود مقدار pin‌شدهٔ قبلی `Castrol میخوام` را به‌کار برد؛ این اجرا فقط شواهدی از مسیر درخواست Castrol است، نه ورودی موردنظر.
- علت شناسایی‌شده: دادهٔ pin‌شدهٔ قبلی برای `Edit Fields` با مقدار `User_Message=Castrol میخوام` روی مقدار تنظیمات نود اولویت پیدا می‌کند. اطلاعات pinData از `get_workflow_details` نمایش داده نمی‌شد و ابزار update_workflow عملیات unpin مستقیم ندارد.
- برای اجرای معتبر، نود ورودی موقتاً به `TEMP User Input (unpinned)` تغییر نام داده شد تا pin قدیمی با نام قبلی روی خروجی آن اعمال نشود؛ مقدار تست به این شکل تنظیم شد: `User_ID=100001`, `User_Message=روغن موتور کاسترول 10W40 برای پژو 405 می‌خوام`, `User_Profile=gholi`.
- Execution 1968: mode=manual، status=success، 2026-10-10T16:20:28.496Z تا 16:21:00.191Z.
- Planner: `required_domains=["product"]`, `optional_domains=["service"]`.
- Product Query Builder:
  - query=`روغن موتور کاسترول 10W40 برای پژو 405`
  - filters=`{category:"روغن موتور", brand:"کاسترول", car:"پژو 405"}`
- Call 'Product Lookup' خروجی count=1 و فقط Product_ID=1009 را برگرداند (Price=920000، Inventory=14). Knowledge Builder نیز همین محصول را در `knowledge.product` نگه داشت.
- اجرای 1968 با نود ورودیِ تغییرنام‌داده‌شده انجام شد تا از pin قدیمی عبور کند؛ پس از اتمام، نام `Edit Fields`، مقدار اصلی آن و اتصالات قبلی بازگردانده شدند.

### وضعیت پس از rollback و مسئلهٔ باقی‌مانده
- `bale_crm 2`: active=false، activeVersionId=null، 48 نود، versionId فعلی `0c522d48-ea79-4d3f-a2b4-59bcc3364d42`; مقدار Edit Fields برگشت به `باتری برای پژو 206 می‌خوام`; اتصال `TEMP Test Trigger → Edit Fields → Identify Business` حفظ شد؛ هیچ TEMP User Input باقی نماند.
- `Product Lookup`: active=false، activeVersionId=null، 4 نود، versionId فعلی `2b5bd6f1-44f0-42e1-8bb4-cb3ecfaab0b3`; اتصال Trigger → Prepare Product Search بازیابی شد؛ هیچ نود موقت باقی نماند.
- هیچ نسخه‌ای publish نشد و داده‌های شیت/Qdrant تغییر نکردند. Version IDهای draft به دلیل ذخیرهٔ موقت و rollback تغییر کرده‌اند؛ activeVersionId منتشرشده‌ای وجود ندارد.
- اجرای 1968 تا `Knowledge Builder` با دادهٔ درست موفق شد؛ اما مسیر اجرای ثبت‌شده در آنجا تمام شد و خروجی نهایی پاسخ مشتری مشاهده نشد. بنابراین end-to-end پاسخ‌دهی هنوز کامل/تأییدشده نیست.
- مسئلهٔ pin در Edit Fields همچنان در وضعیت اصلی موجود است. برای تست‌های بعدی باید یا pin قدیمی در UI n8n پاک شود یا از روش rename موقت و rollback استفاده شود.
- قدم بعدی: مسیر خروجی پس از `Knowledge Builder` و نحوهٔ ساخت/تحویل پاسخ نهایی را در draft بررسی کن؛ پیش از اضافه‌کردن یا تغییر نود، کل graph و نودهای احتمالی پاسخ نهایی در workflowهای مرتبط را بخوان. از publish و ارسال پیام واقعی خودداری شود.


## 2026-10-10 — بررسی مسیر خروجی پاسخ پس از Knowledge Builder

- recorded_at_utc: 2026-10-10T16:24:15Z
- recorded_at_local: 2026-10-10T18:24:15+02:00 Europe/Warsaw
- نوع شواهد: LIVE_VERIFIED + BLOCKED + INFERENCE.
- در snapshot زندهٔ `bale_crm 2` (ID `5JoiNHqrA5YFLnYS`, versionId=`0c522d48-ea79-4d3f-a2b4-59bcc3364d42`)، `connections["Knowledge Builder"]` وجود ندارد؛ در نتیجه Knowledge Builder نود انتهایی شاخهٔ اجرای 1968 است.
- در بین 48 نود این workflow، نود اختصاصی با نام/نوع آشکار برای ساخت متن پاسخ به مشتری یا ارسال Bale پیدا نشد. `Build Final Tasks` فقط نود آماده‌سازی taskهاست و جایگزین answer generator نیست.
- درخواست `get_workflow_details` برای `bale_crm` (ID `AmF6qbmcUcx46BqE`)، `crm atoumation` (ID `uaEgWeGCY9CfUFPr`) و `aliagha` (ID `M9OTPQfN80rooJ3j`) با پیام «Workflow is not available in MCP. Enable MCP access from the workflow card ... or workflow settings» رد شد. این به‌معنی خرابی آن workflowها نیست؛ فقط جزئیاتشان از این اتصال قابل‌خواندن نیست.
- تغییری در این سه workflow انجام نشد. هیچ workflowای publish نشد.
- قدم بعدی: پس از فراهم‌شدن دسترسی MCP به گراف‌های مرتبط یا تکمیل بررسی گراف موجود، مسیر draft برای ساخت خروجی متنی پس از Knowledge Builder طراحی و تست شود؛ تا زمانی که متن پاسخ در execution قابل‌مشاهده نیست، خروجی نهایی CRM را end-to-end موفق اعلام نکن.


## 2026-10-10 — ادامهٔ طراحی نود پاسخ‌ساز متوقف شد؛ اتصال n8n در دسترس نبود

- recorded_at_utc: 2026-10-10T16:27:09Z
- recorded_at_local: 2026-10-10T18:27:09+02:00 Europe/Warsaw
- نوع شواهد: BLOCKED + NOT_TESTED.
- پس از تأیید اجرای 1968 تا Knowledge Builder، تصمیم بررسی‌شده این بود که یک `Final Response Generator` در draft و بعد از `Knowledge Builder` اضافه شود؛ این نود قرار بود با prompt متکی بر `User_Message`, `business_config`, `customer_context`, تنظیمات پاسخ و `knowledge` متن پاسخ را بسازد و هیچ نود ارسال Bale به آن وصل نشود.
- پیکربندی بر مبنای Agent موجود (v3.1) و مدل Groq موجود بررسی شد، اما فراخوانی‌های بعدی get_workflow_details و validate_node_config به خطای اتصال MCP برخوردند؛ در نتیجه اعتبارسنجی نهایی و هرگونه نوشتن روی workflow انجام نشد. **هیچ نود Final Response Generator ساخته نشده است.**
- وضعیت قطعی پیش از این توقف همچنان همان است: `bale_crm 2` draft، active=false، activeVersionId=null؛ `Knowledge Builder` خروجی اصلیِ اتصال‌شده ندارد؛ اجرای 1968 محصول 1009 را بازیابی کرد ولی متن پاسخ نهایی تولید نشد. هیچ publish یا پیام واقعی انجام نشد.
- ادامهٔ لازم: پس از بازگشت دسترسی n8n، ابتدا وضعیت زندهٔ workflow را دوباره بخوان. اگر graph تغییر نکرده بود، پیکربندی نود پاسخ‌ساز را اعتبارسنجی و فقط در draft اضافه کن؛ سپس با روش rename/rollback ورودی از pin قدیمی عبور داده شود، خروجی متنی بررسی شود، و ساختار/ورودی اصلی بازگردانده شود.


## 2026-10-10 — بازخورد کاربر: روش دیباگ باید گلوگاه‌محور باشد

- recorded_at_utc: 2026-10-10T16:38:33Z
- recorded_at_local: 2026-10-10T18:38:33+02:00 Europe/Warsaw
- نوع شواهد: USER_PROVIDED + ACTION_TAKEN.
- بازخورد کاربر: بررسی کامل نودها از ابتدا تا انتها در هر نشست، مسئلهٔ اصلی را کند کرده و باعث شده دو روز روی یک نقطه متوقف بمانیم؛ باید خروجی‌های قبلی و نودهای سالم حفظ شوند، و گاهی کافی است همان نودِ گلوگاه با یک تغییر هدفمند دوباره اجرا شود. در مورد اجرای کند، فرصت کوتاهی برای دریافت خروجی بده، ولی به‌جای آغاز اجرای موازی یا تکرار نامحدود درخواست‌ها، همان execution را پیگیری کن.
- اقدام: قانون صریح «Bottleneck-first» به `AI_RULES.md` و `RECORDING_PROTOCOL.md` اضافه شد و README، PROJECT_MASTER و NEXT_ACTION با آن هماهنگ شدند.
- قاعدهٔ عملیاتی از این به بعد:
  1. ابتدا آخرین خروجی/Execution و اقدام بعدی ثبت‌شده را بخوان.
  2. فقط گلوگاه موردنظر، ورودی/خروجی آن و در صورت نیاز همسایهٔ مستقیم را بررسی کن.
  3. بخش‌هایی که PASS شده‌اند و dependency آن‌ها تغییر نکرده reuse شوند؛ بازبینی فقط با شواهد مشخص.
  4. یک تغییر و یک تست در هر دور؛ اگر خروجی کافی است همان را تحلیل کن، از شروع دوبارهٔ کار اجتناب کن.
  5. برای اجرای در حال انجام، همان execution را بعد از فاصله‌ای کوتاه دوباره بخوان؛ اگر اتصال ابزار چند بار خطا داد، یک retry محدود و سپس `BLOCKED` ثبت کن.
  6. پس از rollback فقط تغییرهای موقت و وضعیت publish را تأیید کن، نه تمام تنظیمات نودهای سالم.
- محدودهٔ کاری n8n در این ثبت تغییر نکرد. هیچ workflow یا داده‌ای در n8n تغییر داده نشد؛ این نوبت صرفاً قواعد همکاری و حافظهٔ GitHub را اصلاح می‌کند.


## 2026-10-10 — اضافه‌شدن پاسخ‌ساز و تست متنی draft

- recorded_at_utc: 2026-10-10T16:44:42Z
- recorded_at_local: 2026-10-10T18:44:42+02:00 Europe/Warsaw
- شواهد: LIVE_VERIFIED + EXECUTION_VERIFIED.
- اتصال n8n پس از یک فاصلهٔ کوتاه دوباره پاسخ داد؛ پس از آن فقط گراف `bale_crm 2` و نود هدف بررسی شدند، نه همهٔ نودها از اول.
- Workflow: `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`.
- نود جدید `Final Response Generator` (Agent v3.1) در draft اضافه شد؛ ورودی main از `Knowledge Builder` و model از `Groq Chat Model1` موجود است. این نود به هیچ send/reply node وصل نشده است. هیچ workflowای publish نشد.
- Execution 1973: success؛ اولین پاسخ متن تولید کرد اما به‌اشتباه واحد پول «تومان» و توانایی نهایی‌کردن خرید/رزرو را القا کرد. این خروجی به‌عنوان آزمون ردشده برای صحت prompt ثبت می‌شود.
- Execution 1978: success؛ بعد از اصلاح prompt واحد پول حدس زده نشد، اما پاسخ هنوز زمان‌بندی سرویس را وعده می‌داد؛ این هم برای معیار نهایی پذیرفته نشد.
- در هر دو مرحله فقط `Final Response Generator.options.systemMessage` اصلاح شد؛ نودهای retrieval/Planner/Query Builder دست‌نخورده ماندند.
- Execution 1983: mode=manual، status=success؛ 2026-10-10T16:42:44.169Z تا 16:43:23.936Z.
  - Input واقعی (با rename موقت برای دور زدن pin قدیمی): `روغن موتور کاسترول 10W40 برای پژو 405 می‌خوام`.
  - `Knowledge Builder` محصول 1009 را نگه داشت: Price=920000، Inventory=14، Brand=کاسترول، Car=پژو 405؛ سرویس 2004 برای پژو 405 با Price=250000، Duration=30 دقیقه و Availability=موجود نیز در knowledge بود.
  - خروجی `Final Response Generator` محصول و سرویس را ذکر کرد، به قیمت‌ها واحد پولی اضافه نکرد، موجودی را «۱۴ عدد ثبت‌شده» توصیف کرد و وعدهٔ رزرو/زمان‌بندی نداد؛ فقط پیشنهاد راهنمایی بیشتر کرد. این معیار خروجی متنی برای این ورودی PASS شد.
- Rollback ورودی: `TEMP User Input (unpinned)` دوباره به `Edit Fields` تغییر نام داد؛ `User_Message` به `باتری برای پژو 206 می‌خوام` برگشت. read-back تأیید کرد هیچ `TEMP User Input` باقی نمانده است.
- وضعیت نهایی live پس از rollback: versionId=`3d8dcd6e-d118-4f94-90ce-eef70dd8f065`, updatedAt=`2026-10-10T16:43:45.403Z`, nodeCount=49, active=false, activeVersionId=null. اتصال `Knowledge Builder → Final Response Generator` و اتصال model تأیید شدند. `Final Response Generator` خروجی main ندارد؛ پاسخ هنوز به هیچ کانال Bale ارسال/وصل نشده است.
- Google Sheets و Qdrant دست‌نخورده ماندند و هیچ پیام واقعی مشتری ارسال نشد.
- گلوگاه بعدی: مسیر پاسخ‌دهی موجود Bale را پیدا و خروجی `Final Response Generator.output` را به مسیر پاسخِ مناسب وصل کن؛ ورکفلوهای مرتبط `bale_crm`, `crm atoumation`, `aliagha` از طریق MCP قابل‌خواندن نبودند. پیش از connection جدید، فقط دسترسی/گراف همان مسیر outbound را حل کن؛ کل workflow سالم را دوباره بررسی نکن.

## 2026-10-10 — تست retrieval شاخه‌های مستقیم و CRM-assisted و اصلاح دامنه

- recorded_at_utc: 2026-10-10T17:40:00Z
- recorded_at_local: 2026-10-10T19:40:00+02:00 Europe/Warsaw
- Evidence: USER_PROVIDED + LIVE_VERIFIED + EXECUTION_VERIFIED + PARTIAL/BLOCKED.
- اصلاح دامنه به‌درخواست کاربر: این فاز برای تکمیل گرفتن اطلاعات در حالت‌های مختلف است، نه ساخت Answer Agent. نود `Final Response Generator` که زودهنگام در draft اضافه شده بود حذف شد. طراحی Multi-Agent Answer System و یکپارچه‌سازی نتایج بعداً و با برنامه‌ریزی کاربر انجام می‌شود.
- وضعیت زندهٔ `bale_crm 2`: active=false، activeVersionId=null، versionId=`31e91a18-ab96-4bae-9927-54954d00dd99`، updatedAt=`2026-10-10T17:37:41.129Z`، 48 نود. `Edit Fields` روی پیام اصلی برگشته؛ هیچ `TEMP User Input` و هیچ `Final Response Generator` باقی نمانده. هیچ workflowای publish نشده.

### نتایج retrieval
- Product — PASS: Execution 1966 مستقل و Execution 1968 از caller؛ برای پژو 405/کاسترول/روغن موتور محصول 1009 با قیمت 920000 و موجودی 14 بازیابی شد.
- Service مستقیم — PASS: Execution 2012؛ برای پژو 206 جست‌وجوی سرویس با فیلتر خودرو، 10 نتیجه داد و دو نتیجهٔ اول تعویض روغن موتور با specificationهای 10W40 و 5W30 بودند.
- Service exact filters — PASS: Execution 2076 از Product Indexer فعال با mode=search و filters دقیق Category=تعویض و سرویس، Car=پژو 206 و Specification=10W40 فقط Service_ID=2002 را برگرداند؛ قیمت 250000، مدت 30 دقیقه، وضعیت موجود. این search فقط خواندنی بود و داده‌ای تغییر نکرد.
- CRM مستقیم — PASS: Execution 2026؛ برای پرسش تاریخ آخرین تعویض روغن، route=crm اجرا شد؛ CRM Lookup تعداد 6 رکورد برگرداند و تاریخ 2026-06-10 در Knowledge Builder حفظ شد.
- CRM-assisted محصول تاریخی — PARTIAL: Execution 2018 نام خرید قبلی و تاریخ‌ها را از CRM resolve کرد؛ Product Lookup دو کاندید 1004 (روغن موتور 206 10W40، قیمت 999999، موجودی 8) و 1005 (روغن موتور 206 5W40، قیمت 1250000، موجودی 12) داد. CRM Product_ID یا مشخصهٔ ساختاریافته ذخیره نمی‌کند، بنابراین یکتایی قطعی نداریم.
- CRM-assisted سرویس تاریخی — PASS برای مسیر retrieval، PARTIAL برای variant یکتا: Execution 2069 عبارت «همون سرویسی که دفعه قبل...» را از مسیر CRM-assisted عبور داد. CRM نام عمومی «تعویض روغن» و تاریخ 2026-06-10 را برگرداند. Resolution Agent درخواست service ساخت؛ فیلتر Category نامعتبر اضافه نشد؛ Service Lookup دو گزینهٔ مرتبط اول 2002/10W40 و 2001/5W30 را آورد. CRM، Service_ID یا Specification تاریخی ندارد، پس انتخاب variant قبلی قطعی نیست.
- علت یک انحراف قبلی: Execution 2061 نشان داد Build Final Tasks به‌خاطر نرمال‌نکردن نیم‌فاصله/کاراکترهای نامرئی فارسی، route=crm_assisted را به مسیر مستقیم برمی‌گرداند. نرمال‌سازی ورودی متن در Build Final Tasks اصلاح شد. Execution 2068 به‌علت محدودیت TPM مدل Planner قبل از مرحلهٔ routing متوقف شد؛ به‌عنوان PASS/FAIL شاخه شمرده نمی‌شود.
- محافظ Build Resolved Lookup Items: اگر فیلتر category در درخواست service دقیقاً همان نام تاریخی CRM باشد و allowlist تأییدشده‌ای نداشته باشد، فیلتر حذف می‌شود تا نام خدمت به‌اشتباه مقدار Category فرض نشود. Execution 2069 بدون category نامعتبر اجرا شد؛ مسیر سرویس با filter امن موفق شد.

### مانع و قدم بعدی
- technical_specs — BLOCKED: خروجی آن در Switch بی‌اتصال است، Business Config منبع فنی تعریف نکرده، و workflow/indexer/tab فنی در منابع قابل‌دسترسی پیدا نشد. منبع یا schema جدید از روی حدس ساخته نشد.
- اقدام بعدی: با کاربر دربارهٔ منبع معتبر technical_specs و قرارداد شناسایی خرید/سرویس تاریخی (شناسهٔ پایدار در CRM یا روش name-to-catalog matching) تصمیم‌گیری کن. تا توافق بعدی کاربر Answer Agent، aggregation یا مسیر outbound نساز. Google Sheets و Qdrant در این نشست تغییر نکردند.


## 2026-10-10 — تصحیح دامنهٔ technical_specs و جمع‌بندی وضعیت retrieval
- recorded_at_utc: 2026-10-10 (ساعت دقیق ثبت تأیید نشده است)
- recorded_at_local: 2026-10-10 Europe/Berlin (ساعت/offset این لحظه تأیید نشده است)
- هدف: اصلاح اقدام بعدی بر اساس توضیح کاربر و ارزیابی اینکه فاز بازیابی تا چه حد به انتظارهای generic نزدیک شده است.
- نوع شواهد: USER_PROVIDED + HISTORICAL + LIVE_VERIFIED + EXECUTION_VERIFIED + INFERENCE.
- تصحیح دامنه: کاربر یادآوری کرد technical_specs در متن گفتگو توضیح داده شده و برای آینده گذاشته شده است. سابقهٔ گفتگو نمونهٔ این دامنه را سؤال فنی مثل «پژو 206 چند لیتر روغن می‌گیرد؟» نشان می‌دهد. در وضعیت فعلی، منبع/اتصال این دامنه آماده نیست، اما طبق این تصحیح از فاز جاری خارج است و نباید در NEXT_ACTION به‌عنوان مانع فعال یا سؤال باز مطرح شود.
- انتظاراتی که از retrieval در گفتگوهای طراحی دیده می‌شود: Planner/Task Generator از پیام‌های گوناگون یک یا چند task مناسب بسازند؛ قرارداد Query Builder جنریک بماند و فقط task و فیلترهای تأییدشده را تبدیل کند؛ source/field mapping/filter fields از Business Config بیاید نه از hard-code؛ Qdrant نامزدهای مرتبط را با جست‌وجوی معنایی و فیلترهای دقیق بازیابی کند ولی دادهٔ ناقص را حدس نزند یا تکمیل نکند؛ CRM مستقیم برای تاریخچهٔ مستقل و CRM-assisted وقتی برای resolve کردن مرجع تاریخی لازم است استفاده شود. پاسخ نهایی و یکپارچه‌سازی عمداً فاز بعدی هستند.
- PASS — Product: Execution 1966/1968 محصول 1009 را با جزئیات درست برگرداندند. طبق ثبت قبلی این نشست، پس از همگام‌سازی Qdrant همهٔ شناسه‌های 1001–1020 جداگانه read-back شدند و فیلدهای کلیدی با Google Sheet منطبق بودند؛ query برند کاسترول نیز چهار شناسهٔ 1004، 1005، 1008 و 1009 را برگرداند. بنابراین نقصِ مشخص قدیمی که collection فقط چهار point و metadata قدیمی 1004 داشت، برای snapshot فعلی products رفع شده است. این نتیجه، count رسمی مستقل یا کیفیت همهٔ queryهای معنایی را ثابت نمی‌کند.
- PASS — Service direct/exact: Execution 2012 جست‌وجوی خدمت را اجرا کرد؛ Execution 2076 فیلترهای Category=تعویض و سرویس، Car=پژو 206، Specification=10W40 را به یک نتیجه Service_ID=2002 محدود کرد. کامل‌بودن همهٔ pointهای کالکشن services هنوز به‌صورت جامع بررسی نشده است.
- PASS — CRM direct: Execution 2026 تاریخ 2026-06-10 را در Knowledge Builder حفظ کرد.
- PARTIAL — CRM-assisted Product: Execution 2018 نام سابقه را خواند ولی به دو کاندید Product 1004/1005 رسید؛ Product_ID پایدار یا فیلتر مشخصهٔ دقیق از تاریخچه اثبات نشد.
- PARTIAL — CRM-assisted Service: Execution 2069 مسیر را با موفقیت طی کرد؛ CRM فقط نام کلی «تعویض روغن» و تاریخ را داشت و Lookup دو variant از جمله 10W40/5W30 را نشان داد.
- BLOCKED / NOT A RETRIEVAL FAILURE — Execution 2070 در نود Request Validator به‌علت rate limit مدل openai/gpt-oss-120b متوقف شد (TPM؛ limit 8000, used 6018, requested 4398). این execution به منطق retrieval نرسید و PASS/FAIL آن شاخه نیست.
- LIVE_VERIFIED — bale_crm 2 ID=5JoiNHqrA5YFLnYS، draft versionId=31e91a18-ab96-4bae-9927-54954d00dd99، active=false، activeVersionId=null، 48 نود؛ منتشر نشده است. در نودهای فعلی TEMP Test Trigger دیده می‌شود؛ این گزارش هیچ تغییر workflow انجام نمی‌دهد. Final Response Generator در نسخهٔ فعلی وجود ندارد.
- تغییرات این ثبت: فقط مستندات GitHub اصلاح می‌شوند؛ هیچ workflow، Google Sheet یا Qdrant در این نوبت تغییر داده نشد.
- محدودیت/نتیجه: retrieval برای نمونه‌های تست‌شده کار می‌کند، ولی ادعای «همهٔ پیام‌های مختلف کاملاً درست پاسخ داده می‌شوند» هنوز اثبات نشده؛ مسیر پاسخ نهایی عمداً ساخته نشده، سرویس از نظر پوشش کل کالکشن census نشده، و ارجاع تاریخی برای تطبیق یکتا اطلاعات کافی ندارد.
- قدم بعدی: نتیجه را به کاربر گزارش کن و پس از آن برنامهٔ ادامه را با خود کاربر بچین؛ technical_specs را به‌عنوان سؤال باز مطرح نکن.


## 2026-10-10 — تعیین محدودهٔ baseline، ممیزی کامل Service و کاهش زمینهٔ Agentها
- recorded_at_utc: 2026-10-10 (زمان دقیق ثبت گزارش تأیید نشده است)
- recorded_at_local: 2026-10-10 (زمان دقیق محلی تأیید نشده است)
- هدف: تبدیل انتظار generic بودن و بازیابی قابل‌اتکا به معیارهای آزمون؛ کاهش زمینهٔ اضافی ایجنت‌ها؛ بکاپ‌گرفتن از draft تمیز.
- شواهد: LIVE_VERIFIED + EXECUTION_VERIFIED + BLOCKED/NOT_TESTED + USER_PROVIDED.

### دامنه و معیارها
- USER_PROVIDED/HISTORICAL: کاربر تأکید کرد که technical_specs در متن‌های قدیمی برای آینده تعریف شده بود. از اقدام فعال و سؤال باز حذف شد.
- INFERENCE: نسخهٔ پایه انتظار ندارد semantic-only به‌تنهایی خودرو/دسته/مشخصه را تضمین کند. بازیابی معنایی نامزد می‌سازد؛ قیدهای صریح باید از task تأییدشده به فیلتر دقیق تبدیل شوند. نتیجهٔ خالی با exact filter در نبود رکورد صحیح‌تر از جایگزینی با رکورد مشابه اما خلاف قید است.
- INFERENCE: Qdrant semantic search با limit=10 برای گزارش جامع، شمارش همهٔ ردیف‌ها یا مرتب‌سازی/محاسبهٔ دقیق تضمین exhaustive نمی‌دهد؛ این نیازها می‌توانند بعداً با SQL/ساختار تراکنشی پوشش داده شوند، بدون اینکه فیلترهای دقیق فعلی تضعیف شوند.

### پوشش دیتاست‌ها
- EXECUTION_VERIFIED — Execution 2101 از شیت Service، 50 ردیف با Service_IDهای 2001–2050 خواند.
- EXECUTION_VERIFIED — Execution 2102 کالکشن services را با scroll خواند: 50 point، next_page_offset=null. هر 11 فیلد Service_ID, Name, Category, Car, Related_Product, Brand, Specification, Price, Duration, Availability, Description بررسی شد؛ صفر ID جاافتاده/اضافه/تکراری و صفر اختلاف. مسیر ممیزی فقط خواندنی بود و نودهای Index/Embedding/Upsert اجرا نشدند. پس از ممیزی نود موقت حذف و اتصال اصلی Get Service Rows → Loop Service Rows بازگردانده شد.
- EXECUTION_VERIFIED/HISTORICAL — Product در ممیزی قبلی تمام شناسه‌های 1001–1020 جداگانه read-back شد و فیلدهای مهم با شیت برابر بود؛ query برند کاسترول 1004، 1005، 1008، 1009 را برگرداند. count رسمی مستقل collection خوانده نشده، پس این ادعا به read-back شناسه‌های مورد انتظار محدود است.

### جست‌وجوی معنایی و فیلترها
- EXECUTION_VERIFIED — 2093: «برای پژو 206 چه روغن موتوری دارید؟» چهار روغن 206 در رتبه‌های 1–4؛ محصولات دیگر خودروها/دسته‌ها پایین‌تر دیده شدند.
- EXECUTION_VERIFIED — 2094: «محصولات برند کاسترول» چهار محصول مورد انتظار در رتبه‌های 1–4؛ موارد غیرمرتبط از رتبهٔ 5.
- EXECUTION_VERIFIED — 2096: فیلتر هوای پژو 405، Product_ID=1013 رتبهٔ 1.
- EXECUTION_VERIFIED — 2097: باتری 55 آمپر پژو 206، Product_ID=1016 رتبهٔ 1 و باتری 207 پایین‌تر.
- EXECUTION_VERIFIED — 2098: لنت جلو 206، Product_ID=1019 رتبهٔ 1 و لنت 207 پایین‌تر.
- EXECUTION_VERIFIED — 2095: تعویض روغن موتور پژو 206، 2001/2002 نامزدهای اول.
- EXECUTION_VERIFIED — 2099: query معنایی تعویض فیلتر هوا برای 405 بدون فیلتر، خدمات خودروهای دیگر و دسته‌های مشابه را برگرداند؛ نشان می‌دهد semantic-only برای نبود match دقیق کافی نیست.
- EXECUTION_VERIFIED — 2100: تعویض فیلتر هوای پژو 206، Service_ID=2009 رتبهٔ 1.
- EXECUTION_VERIFIED — 2105 Product exact filter category=روغن موتور/car=206 برگشت 1001،1006،1004،1005.
- EXECUTION_VERIFIED — 2106 Service exact filter category=تعویض و سرویس/car=206/related_product=روغن موتور برگشت 2001،2002.
- EXECUTION_VERIFIED — 2107 Service exact filter category=تعویض و سرویس/car=405/related_product=فیلتر هوا برگشت صفر؛ نتیجهٔ خالی مطابق نبود رکورد منطبق بود.
- EXECUTION_VERIFIED — 2076 exact service filters category/car/specification=10W40 فقط Service_ID=2002 را برگرداند.

### اصلاحات main workflow و خروجی‌ها
- LIVE_VERIFIED — workflow bale_crm 2، ID=5JoiNHqrA5YFLnYS، آخرین versionId=af3f8d8e-7655-40b8-aac4-cad5eb7b1c44، updatedAt=2026-10-10T19:52:24.600Z، 47 node، active=false و activeVersionId=null. Edit Fields به ورودی اصلی باتری برای پژو 206 برگشته؛ هیچ TEMP node، Final Response Generator یا Resolution Output Parser وجود ندارد. Workflow منتشر نشده است.
- EXECUTION_VERIFIED — Execution 2124، CRM-assisted service به Knowledge Builder رسید؛ این تست ابتدا مشکلات envelope/field نام خروجی Resolution را آشکار کرد.
- EXECUTION_VERIFIED — Execution 2130، پس از سخت‌ترکردن Planner optional-domain rule، درخواست سرویس تاریخی فقط Service+CRM را اجرا کرد؛ محصول اختیاری حذف شد.
- EXECUTION_VERIFIED — Execution 2134، پس از پشتیبانی از semantic_query در Build Resolved Lookup Items، پرس‌وجوی «تعویض روغن» با فیلتر car=پژو 206 تا Knowledge Builder رسید. Service IDs شامل 2002 (10W40)، 2001 (5W30) و دیگر نامزدهای مشابه بود؛ variant تاریخی قطعی نیست.
- EXECUTION_VERIFIED — Execution 2138، با prompt کوتاه‌تر Service Query Builder، درخواست مستقیم «تعویض فیلتر هوا برای پژو 206» را بازیابی کرد. Service_ID=2009 با قیمت 100000 رتبهٔ اول بود. خروجی آن اجرا user_id خالی داشت چون User_ID در user prompt حذف شده بود؛ prompt اصلاح شد تا User_ID را درج کند، اما این اصلاح تأییدی هنوز تست نشده است.
- EXECUTION_VERIFIED — Execution 2141، سؤال مستقل تاریخ آخرین سرویس مستقیم به CRM رفت؛ Query Builder با فیلتر User_ID=100001 اجرا شد و Last_Service_Date=2026-06-10 تا Knowledge Builder رسید.
- BLOCKED / NOT A RETRIEVAL FAILURE — Execution 2143 قبل از Planner/Product Lookup به علت Groq TPD limit=200000, used=199275, requested=965 متوقف شد.
- BLOCKED / NOT A RETRIEVAL FAILURE — Execution 2144 در Planner به علت TPD limit=200000, used=199610, requested=989 متوقف شد. این اجرا به Product Query Builder یا Qdrant نرسید. هیچ retry موازی بعدی اجرا نشود؛ منتظر reset quota در نوبت آینده بماند.

### کاهش زمینه و promptها
- Planner: system prompt اصلاح شد تا optional domain فقط در صورت درخواست صریح یا وابستگی واقعی اضافه شود؛ validated in 2130/2134.
- Service Query Builder: user template از 1512 به 258 chars (پس از اضافه‌کردن User_ID) و system از 3486 به 1111 chars کاهش یافت. Retrieval path PASS execution 2138، اما عبور User_ID پس از اصلاح نهایی retest نشده.
- CRM Query Builder: system prompt از 3487 به 905 chars کاهش یافت؛ direct CRM PASS 2141.
- Product Query Builder: system prompt از 1741 به 1196 chars کاهش یافت و hard-coded brand/vehicle examples حذف شد؛ retest BLOCKED by TPD, not a retrieval failure.
- Resolution Agent: tool-based Agent به Basic LLM Chain با plain JSON text تبدیل شد. Context CRM به factهای یکتا و مرتبط با domain فشرده شد. Builder اکنون output/text/response را می‌خواند، common wrapperها را normalize می‌کند، source-name Service را با domain config تطبیق می‌دهد و query/semantic_query را می‌پذیرد. CRM-assisted Service full path PASS 2134.

### Backup و حالت نهایی
- LIVE_VERIFIED — backup تمیز GitHub در مسیر backups/bale_crm_2-retrieval-baseline-2026-10-10.json پس از خواندن مستقل تأیید شد؛ نسخهٔ workflow داخل backup=af3f8d8e-7655-40b8-aac4-cad5eb7b1c44، 47 نود، inactive، activeVersionId=null، User_Message اصلی، بدون TEMP/final-answer/parser node و بدون credentials.
- هیچ publish، outbound یا پاسخ واقعی Bale رخ نداد. Google Sheets/Qdrant در این نوبت تغییر داده نشدند.
- قدم بعدی: پس از reset سهمیه، دو prompt change که هنوز retest نشده‌اند را جداگانه تست کن: Product Query Builder generic prompt؛ سپس عبور User_ID در Service Query Builder. در صورت rate limit، یک retry بیشتر نکن و BLOCKED ثبت کن.


## Checkpoint — 2026-10-10 — تعریف محدودهٔ نسخهٔ پایهٔ Retrieval
- وضعیت: planning/checkpoint؛ هنوز هیچ تغییر workflow یا دیتایی برای این محدوده انجام نشده است.
- USER_PROVIDED: کاربر تأکید کرد ایرادهای قابل‌رفع Retrieval باید قبل از پاسخ‌ساز برطرف شوند، نسخه تا حد ممکن generic شود و پس از معیار قبولی از workflow بکاپ گرفته شود. محدودیت ذاتی Qdrant که بعداً با SQL/منبع ساختاریافته پوشش داده می‌شود، فعلاً خارج از معیار رفع کامل است.
- HISTORICAL: در گفتگوهای قبلی، Retrieval باید Exact Search، Related Search و Alternative Search را تا حد لازم انجام دهد؛ نتایج را به Candidate Pool تبدیل کند و تفاوت تطبیق دقیق/جزئی/عدم‌تطبیق را برای هر candidate روشن نگه دارد. پاسخ‌سازی ممنوع باقی می‌ماند.
- محدودهٔ پیشنهادی نسخهٔ پایه:
  1. Source/index parity: محصولات قبلاً برای IDs 1001–1020 read-back شده‌اند؛ اگر داده/نسخه عوض نشده تکرار نشود. برای Services یک مقایسهٔ کامل ID و فیلدهای retrieval با منبع انجام شود و اختلاف‌ها فهرست شوند.
  2. Retrieval contract: برای Product و Service ماتریس کوچکی شامل exact filters، paraphrase/variation معنایی بدون فیلتر، query چندشرطی و no-exact-match/fallback. معیارها: exact filter حفظ شود؛ نتیجهٔ exact از related جدا باشد؛ candidate نامرتبط exact معرفی نشود؛ count و top candidates قابل‌ردیابی باشند.
  3. Candidate pool: اگر exact match صفر است، چند query مرتبط محدود اجرا شود (مثلاً car/category، brand/category، general relevant)، سپس deduplicate با شناسهٔ ثابت و match context برای هر نتیجه. سقف queryها و top-k قابل‌تنظیم باشد تا جست‌وجوی بی‌پایان و token bloat ایجاد نشود.
  4. Generic contracts: domain, source, ID field, query fields, supported filters, result fields, limits و normalization از Business Config بیایند؛ استثنای domain-specific فقط با شواهد و config، نه هاردکد نام محصول/خودرو.
  5. Token/context budget: برای هر AI node ورودی‌های لازم/اختیاری/نامرتبط مشخص شوند؛ اطلاعاتی که تصمیم یا کیفیت را بهتر می‌کند حذف نشود. ابتدا context واقعی و خطا/مصرف token بررسی شود، سپس ورودی زائد کم شود. rate-limit از retrieval failure جدا ثبت شود.
  6. CRM Lookup: تست تاریخچهٔ واقعی مشتری بعد از آماده‌شدن دادهٔ واقعی/مجاز انجام شود؛ فعلاً دادهٔ تست به‌عنوان تاریخچهٔ واقعی معرفی نشود.
  7. Backup gate: پس از پاس‌شدن معیارها و قبل از Answer System، snapshot قابل‌بازیابی از workflow draft و config/contract تهیه شود؛ نسخهٔ جاری unpublished بماند.
- ترتیب کار: ابتدا فقط parity کامل Service را بررسی کن؛ گزارش اختلاف، بدون تغییر داده. سپس بر اساس اختلاف واقعی اصلاح هدفمند و همان کنترل را دوباره اجرا کن. بعد ماتریس Retrieval را با یک تست در هر بار پیش ببر. در پایان context optimization را اندازه‌گیری‌شده انجام بده.
- ممنوع: ساخت Answer Agent، نود ارسال Bale، تغییر Google Sheets/Qdrant بدون اختلاف مستند و برنامهٔ اصلاح، یا اجرای دوبارهٔ PASSهای ثابت بدون دلیل.
- Timestamp: تاریخ ثبت مشخص است؛ ساعت دقیق در این checkpoint تأیید نشده است.


## 2026-10-10 — Service source/index parity
- نوع شواهد: EXECUTION_VERIFIED. Execution 2102، Service Indexer، status=success، زمان اجرا 2026-10-10T19:19:02.222Z تا 19:19:06.283Z.
- منبع: Get Service Rows از Google Sheets برگرداند 50 ردیف با Service_IDهای 2001 تا 2050.
- Qdrant read-back: نود موقت audit در همان execution، 50 point با IDs 2001 تا 2050 برگرداند.
- مقایسه: missing=0، extra=0، duplicate source IDs=0، duplicate Qdrant IDs=0؛ فیلدهای Name, Category, Car, Related_Product, Brand, Specification, Price, Duration, Availability, Description مقایسه شدند؛ mismatch=0.
- نتیجه: PASS برای parity منبع/index در snapshot این اجرا. هیچ تغییر داده‌ای در این گام انجام نشد. این نتیجه فقط همان snapshot را پوشش می‌دهد و به‌تنهایی کیفیت ranking معنایی را ثابت نمی‌کند.
- قدم بعدی: benchmark محدود semantic retrieval بدون فیلتر را با یک query مشخص اجرا کن؛ ثبت query، top-k/count/IDs و relevance، سپس فقط یک متغیر را اصلاح کن.


## 2026-10-10 — Semantic retrieval baseline, service paraphrase, no filters
- نوع شواهد: EXECUTION_VERIFIED. Product Indexer active webhook execution 2145؛ زمان 2026-10-10T19:58:56.942Z تا 19:58:59.071Z؛ mode=search؛ domain=service؛ collection=services.
- ورودی دقیق: query=«میخوام روغن موتور ماشین پژو دویست و شیش عوض کنم»؛ filters={}؛ qdrant_filter.must=[]؛ top-k در نود Qdrant برابر 10.
- خروجی Qdrant top-10 (ID/score): 2002/.8116812، 2001/.8046106، 2004/.7879685، 2003/.7878909، 2006/.7622545، 2005/.7563809، 2030/.7531121، 2007/.74889535، 2008/.74509037، 2031/.7370978.
- ارزیابی: دو نتیجهٔ اول خدمت تعویض روغن موتور برای پژو 206 هستند؛ اما نتایج مرتبطِ خودروهای دیگر و خدمات نزدیک (فیلتر روغن/روغن گیربکس) نیز در top-10 آمده‌اند. برای درخواست چندشرطی، جست‌وجوی معنایی بدون فیلتر به‌تنهایی تضمین نمی‌کند خودرو/نوع خدمت رعایت شود. این یک شاهد ranking/relevance است، نه index coverage issue؛ parity اجرای 2102 قبلاً پاس شده.
- نتیجه: PARTIAL برای query بدون فیلتر؛ هیچ تغییر workflow یا داده انجام نشد.
- قدم بعدی: همان query را با فیلترهای exact car/category اجرا کن؛ بررسی کن آیا نتایج نامرتبط حذف می‌شوند. فقط یک متغیر (filters) تغییر کند.


## 2026-10-10 — Exact filter comparison for semantic service query
- نوع شواهد: EXECUTION_VERIFIED. Execution 2146؛ query ثابت با اجرای 2145: «میخوام روغن موتور ماشین پژو دویست و شیش عوض کنم»؛ domain=service؛ collection=services؛ top-k=10.
- متغیر تغییرکرده نسبت به 2145: filters={car:"پژو 206", category:"تعویض و سرویس"}.
- Qdrant filter: metadata.Category exact match + metadata.Car exact match.
- نتیجهٔ واقعی: 8 مورد؛ IDs به ترتیب: 2002, 2001, 2006, 2030, 2009, 2033, 2021, 2039. هیچ خودرو دیگری نیامد، اما خدمات دیگری از همان دسته (فیلتر روغن، روغن گیربکس، فیلتر هوا، مایع ترمز، شمع و فیلتر کابین) باقی ماندند.
- نتیجه: PARTIAL؛ car filter کار می‌کند، ولی category به‌تنهایی نوع خدمت را به اندازهٔ کافی دقیق نمی‌کند. دادهٔ منبع/ایندکس سالم است (Execution 2102). هیچ workflow یا داده‌ای تغییر نکرد.
- قدم بعدی: همان query و همان car/category filters را نگه دار و فقط related_product="روغن موتور" اضافه کن؛ انتظار دو گزینهٔ 2001 و 2002. اگر پاس شد، نتیجه می‌گوید قرارداد query builder باید فیلترهای معنایی-ساختاریافته را از task/config درست استخراج کند، نه اینکه embedding را مقصر بدانیم.


## 2026-10-10 — Service related_product exact filter PASS
- نوع شواهد: EXECUTION_VERIFIED. Product Indexer execution 2147؛ query ثابت با اجراهای 2145 و 2146؛ domain=service؛ collection=services؛ top-k=10.
- filters={car:"پژو 206", category:"تعویض و سرویس", related_product:"روغن موتور"}. Qdrant filter از metadata.Car، metadata.Category و metadata.Related_Product با exact match ساخته شد.
- نتیجه: count=2؛ به ترتیب Service_ID=2002 (10W40) و Service_ID=2001 (5W30). هر دو دقیقاً تعویض روغن موتور برای پژو 206 هستند. خدمات دیگر حذف شدند.
- نتیجه: PASS برای ترکیب این فیلترها و اجرای gateway. این هنوز ثابت نمی‌کند caller/Service Query Builder در تمام درخواست‌ها related_product را درست استخراج می‌کند.
- قدم بعدی: فقط قرارداد/Business Config و خروجی Service Query Builder را بررسی کن؛ اگر فیلد مجاز/قابل‌تولید نیست، علت را ثبت کن و قبل از تغییر یک گلوگاه مشخص کن.


## 2026-10-10 — Service filter contract review / caller test checkpoint
- نوع شواهد: LIVE_VERIFIED + HISTORICAL.
- Live draft snapshot before test: workflow bale_crm 2, ID 5JoiNHqrA5YFLnYS, versionId af3f8d8e-7655-40b8-aac4-cad5eb7b1c44, updatedAt 2026-10-10T19:52:24.600Z, active=false, activeVersionId=null, 48 nodes.
- Business Config from successful historical execution 2069 config_version=1: service.filter_fields includes category, car, related_product, specification, availability; service optional_filter_fields includes brand. related_product maps to Related_Product and is supported by Product Indexer Qdrant gateway.
- Agent 2: Service Query Builder only copies filters from Approved Task; it explicitly does not infer filters from the message/mission. Therefore Task Generator must emit supported, unambiguous filters. Do not change Query Builder until a caller test proves where the field is lost.
- Temporary caller test planned: change only Edit Fields.User_Message from original «باتری برای پژو 206 می‌خوام» to «تعویض روغن موتور برای پژو 206»; run current draft manually; inspect Task Generator / Build Final Tasks / Service Query Builder outputs; restore original message immediately and verify live read-back. No publish, no Sheets/Qdrant write, no outbound.
- Expected diagnostic: Task Generator should emit car=پژو 206 and related_product=روغن موتور; category may be emitted only if exact configured category is grounded. If not, record which upstream node omitted it before any prompt change.


## 2026-10-10 — Caller diagnostic blocked by workflow trigger limitation; input restored
- نوع شواهد: LIVE_VERIFIED + BLOCKED.
- پیش از تست، فقط Edit Fields.User_Message موقتاً به «تعویض روغن موتور برای پژو 206» تغییر داده شد؛ اجرای ابزار برای workflow اصلی با executionMode=manual رد شد چون workflow trigger node ندارد. بنابراین هیچ downstream node اجرا نشد و این نتیجه را به‌عنوان PASS/FAIL منطق حساب نمی‌کنیم.
- Rollback: User_Message به مقدار اصلی «باتری برای پژو 206 می‌خوام» برگردانده شد؛ read-back زنده تأیید کرد User_ID=100001 و User_Profile=gholi هم ثابت‌اند.
- Live state پس از rollback: versionId=45924b33-7b61-4363-a140-6a777c90671e، updatedAt=2026-10-10T20:03:18.684Z، active=false، activeVersionId=null، nodeCount=47. هیچ workflowای publish نشد؛ هیچ Google Sheet/Qdrant یا پیام خروجی تغییر نکرد.
- اصلاح شمارش: گزارش قبلی 48 node برای این snapshot دقیق نبود؛ read-back فعلی 47 node است.
- نتیجه: BLOCKED برای اجرای caller از ابزار؛ تست دستی در UI یا طراحی یک trigger آزمایشی قابل rollback لازم است. برای جلوگیری از تغییر معماری ناخواسته، trigger جدید اضافه نشد.
- قدم بعدی: token/context audit گلوگاه‌محور بر اساس prompt و executionهای موجود؛ به‌ویژه Request Validator که قبلاً با TPM limit متوقف شده، سپس Planner/Task Generator. فقط ورودی‌های واقعاً زائد را هدف بگیر.


## Checkpoint — temporary manual trigger harness planned
- هدف: اجرای یک سناریوی caller روی draft از طریق n8n MCP، چون execute_workflow نمی‌تواند workflow بدون trigger را اجرا کند.
- تغییرات موقت مجاز فقط برای test harness: افزودن Manual Trigger با نام TEMP Retrieval Test Trigger و اتصال آن به Edit Fields؛ هم‌زمان User_Message به «تعویض روغن موتور برای پژو 206» تغییر می‌کند.
- پس از یک execution: User_Message باید به «باتری برای پژو 206 می‌خوام» برگردد؛ اتصال TEMP trigger حذف و خود TEMP node حذف شود؛ سپس read-back زنده باید 47 nodes، inactive/unpublished و ورودی اصلی را تأیید کند.
- هیچ trigger دائمی، publish، تغییر Google Sheets/Qdrant یا outbound مجاز نیست. اگر run به rate-limit خورد، همان execution بررسی شود و تست تکراری پشت‌سرهم ساخته نشود.
- Timestamp: تاریخ ثبت مشخص است؛ ساعت دقیق این checkpoint تأیید نشده است.


## 2026-10-10 — Correction to caller test setup
- نوع شواهد: LIVE_VERIFIED + INFERENCE.
- بررسی بعدی نشان داد setNodeParameter با path اشتباه، به‌جای تغییر Edit Fields.assignments، یک property تودرتوی parameters.parameters ایجاد کرده بود؛ بنابراین پیام هدف واقعاً در فیلد اصلی تنظیم نشده بود. آن property با updateNodeParameters(replace=true) حذف شد و تنظیمات اصلی node به حالت درست برگشت.
- Execution 2148 با وجود status=success به‌عنوان caller test نامعتبر است: خروجی Edit Fields مقدار «Castrol میخوام» داشت و با ورودی اصلی/هدف مطابقت نداشت. علت دقیق این مقدار در اجرای 2148 هنوز اثبات نشده؛ pinData در snapshot فعلی دیده نشد. از خروجی‌های بعدی آن برای قضاوت دربارهٔ Service Query Builder استفاده نمی‌شود.
- Live read-back بعد از پاکسازی: versionId=8f8fc21c-779b-49c3-b833-27eda99cfd98، updatedAt=2026-10-10T20:07:36.542Z، active=false، activeVersionId=null، nodeCount=47، TEMP Retrieval Test Trigger وجود ندارد، Edit Fields شامل User_ID=100001، User_Message=«باتری برای پژو 206 می‌خوام»، User_Profile=gholi و هیچ property تودرتوی اضافی نیست.
- قدم بعدی: اگر caller test لازم است، ابتدا updateNodeParameters با replace=true برای کل assignments صحیح استفاده کن، قبل از execution مقدار live را تأیید کن، بعد از یک execution همان مسیر را بخوان و در پایان restore و read-back انجام بده.


## 2026-10-10 — Caller test 2151 failed at Planner; stale Edit Fields output
- نوع شواهد: EXECUTION_VERIFIED + LIVE_VERIFIED + INFERENCE + BLOCKED.
- Preflight live read-back پیش از execution 2151 تأیید کرد Edit Fields.User_Message=«تعویض روغن موتور برای پژو 206» و trigger موقت به Edit Fields متصل است.
- Execution 2151 (2026-10-10T20:08:40.792Z–20:09:07.807Z) خروجی Edit Fields را «Castrol میخوام» ثبت کرد، نه مقدار live preflight؛ Request Validator پاس شد اما Planner Agent به‌علت «The service is receiving too many requests from you» fail شد. پس این execution برای بررسی Task Generator/Service Query Builder قابل استفاده نیست.
- اختلاف پارامتر/خروجی شبیه pinned/stale node output است، اما pin data از get_workflow_details قابل مشاهده نیست و ابزار موجود عملیات unpin ندارد؛ علت دقیق هنوز اثبات نشده. execution 2148 نیز به‌عنوان تست نامعتبر کنار گذاشته شد.
- Rollback و read-back: TEMP trigger/connection حذف شدند؛ Edit Fields با updateNodeParameters(replace=true) به سه فیلد اصلی برگشت و property تودرتوی قبلی حذف شد. Live workflow versionId=86e29f82-52e1-45f0-9b87-2cc8c5e545ca، updatedAt=2026-10-10T20:09:38.287Z، active=false، activeVersionId=null، 47 nodes، ورودی اصلی «باتری برای پژو 206 می‌خوام»؛ TEMP node وجود ندارد.
- نتیجه: BLOCKED برای caller testing تا زمانی که stale/pinned output در n8n UI بررسی/حذف شود. هیچ workflow publish نشد و هیچ داده‌ای در Sheets/Qdrant تغییر نکرد.
- Token audit static: Request Validator و Planner هر دو recent turns و history fields را حتی برای پیام‌های مستقل در prompt می‌سازند؛ Task Generator نیز purchase/service history و preferences را همیشه می‌فرستد، درحالی‌که recent turns را شرطی می‌کند. این‌ها فرصت کاهش context هستند، اما باید بعد از رفع ورودی stale و با یک node/test در هر بار اصلاح شوند. TPM errors می‌توانند ناشی از مجموع چند LLM call در یک دقیقه هم باشند؛ صرفاً prompt size علت قطعی اعلام نشود.
- قدم بعدی: کاربر/اپراتور در UI بررسی کند آیا Edit Fields دارای pinned data است؛ اگر هست unpin شود. بعد یک اجرای caller با preflight و خروجی واقعی تکرار شود. تا آن زمان prompt/logic را تغییر نده.


## 2026-10-10 — Product semantic search baseline and exact filter comparison
- نوع شواهد: EXECUTION_VERIFIED. Product Indexer executions 2152 and 2153; active read-only search; collection=products; top-k=10.
- Execution 2152 input: query=«روغن کاسترول مناسب برای دویست و شیش»، filters={}.
- No-filter top-10 IDs/scores: 1004/.75379926, 1005/.7458719, 1008/.73010325, 1009/.7113054, 1006/.69544286, 1001/.68821335, 1007/.6656279, 1003/.6554711, 1011/.6356329, 1002/.62911147. First two are Castrol oils for Peugeot 206; next two are Castrol for Peugeot 207/405; following candidates include other brands for 206 and related filters.
- Execution 2153 kept query fixed and added filters car=پژو 206, category=روغن موتور, brand=کاسترول. Result count=2, IDs=1004 and 1005 only. Exact filter behavior PASS.
- Assessment: no-filter semantic search is a candidate generator, not a reliable exact constraint resolver. It surfaces useful exact and related/alternative candidates in rank order, but cannot guarantee car/brand/category constraints alone. Exact metadata filters correctly narrow the result set. This aligns with the prior Candidate Pool design; query builder must supply supported filters and later retrieval orchestration should keep exact vs related candidates distinct.
- No workflow/data changes in these tests; read-only searches only.


## 2026-10-10 — Security note for future backup
- نوع شواهد: LIVE_VERIFIED. در پارامترهای HTTP Gemini embedding node در Product Indexer مقدار API key به‌صورت literal داخل workflow parameters قرار دارد. مقدار کلید عمداً در این گزارش یا GitHub ذخیره نشده است.
- ریسک: backup/export از workflow ممکن است این secret را در فایل وارد کند؛ همچنین sharing/clone آن workflow می‌تواند secret را افشا کند.
- هیچ تغییری در credential/key انجام نشده است. پیش از ساخت backup قابل‌مشاركة/نسخهٔ پایه، انتقال key به n8n credential امن و بررسی مشابه Service Indexer لازم است. این مورد نباید باعث تغییر ناخواستهٔ embedding/index در میانهٔ benchmark شود.


## 2026-10-11 — Scope and resumability checkpoint; no runtime changes
- recorded_at: 2026-10-11; exact clock time not verified.
- Evidence: USER_PROVIDED + LIVE_VERIFIED + EXECUTION_VERIFIED + ACTION_TAKEN + BLOCKED.
- User directive: establish a measurable retrieval baseline for the feasible current Qdrant abilities; leave SQL-bound limits for later; make generic contracts as configuration-driven as practically possible; retain useful context while reducing gratuitous token input; test realistic CRM history only after its data is built; record each stage so work can resume after a tool/message failure.
- Historical expectation recovered: Exact Search, Related Search and Alternative Search candidates should be distinguishable; no three redundant searches plus extra LLM analyses just to build a deterministic filter; field-to-payload filter generation should be deterministic where config/code can do it.
- Current live workflow read-back: bale_crm 2 ID=5JoiNHqrA5YFLnYS, versionId=86e29f82-52e1-45f0-9b87-2cc8c5e545ca, updatedAt=2026-10-10T20:09:38.287Z, 47 nodes, active=false, activeVersionId=null. Older notes held other versions; source of change is not known.
- ACTION_TAKEN: created and fetched back backups/bale_crm_2_draft_2026-10-11_reference-snapshot.json (sanitized MCP snapshot, SHA 2491e5c8abb4a5c46f5af7324711fe830d37592f, 107,653 chars) and created CURRENT_WORK_CHECKPOINT.md plus RETRIEVAL_BASELINE_PLAN.md. Snapshot has no credential bindings and is not guaranteed to be a direct-import backup. No n8n nodes, Google Sheets rows, Qdrant points or outbound workflow were changed in this checkpoint.
- Reused evidence: Execution 2102 Service source/index parity 50/50 (2001–2050), no missing/extra/duplicate/mismatch across 10 compared fields. Product IDs 1001–1020 independently read back in earlier tests.
- Reused evidence: Execution 2145 semantic-only Service paraphrase returned 2002/2001 first/second but also semantically related services/other cars lower in top-10 (PARTIAL precision); Execution 2147 exact filters car/category/related_product returned only 2002/2001 (PASS).
- Reused evidence: Execution 2152 semantic-only product query ranked 1004/1005 first and included related vehicles/categories lower in the list; Execution 2153 exact filters car/category/brand returned only 1004/1005 (PASS).
- Caller obstacle: Execution 2151 produced an Edit Fields output different from its live parameter preflight and then Planner hit provider rate limit. Cause of stale output not proven; unpin is unavailable in the current MCP operations. Do not treat as a Qdrant failure and do not alter caller prompts from this execution. Execution 2143/2144 did not reach the Product Query Builder because of provider/token rate limits.
- Token finding: prior discussion flagged excess context in CRM Assist Query Builder; current templates show bounded context projections already in place. Potential redundancy remains because Request Validator/Planner carry a few history fields and up to three recent turns even for fresh intents. Audit rendered prompt payloads then make one conditional projection change at a time; preserve context for short follow-ups/history references.
- Scope: technical_specs is future work, not current blocker. CRM-history identity semantics are deferred until realistic CRM event data exists. No Answer Agent/result aggregation/outbound.
- Next action: run one novel read-only no-filter product query “فیلتر هوا برای پژو 405” against Product Indexer and record top-10/rank; no prompt, filter, embedding or source changes before inspecting results.


## 2026-10-11 — Product semantic query: air filter / Peugeot 405
- نوع شواهد: EXECUTION_VERIFIED. Product Indexer execution 2154, mode=webhook, status=success, event_time=2026-10-11T04:22:24.239Z–04:22:27.554Z.
- ورودی دقیق: mode=search, domain=product, query=«فیلتر هوا برای پژو 405», filters={}, qdrant_filter.must=[], top-k=10.
- نتیجهٔ واقعی top-10 IDs/scores: 1013/.87756, 1015/.82086, 1002/.80415, 1012/.80125, 1014/.74811, 1003/.74511, 1009/.72070, 1001/.69093, 1020/.69016, 1017/.68587.
- ارزیابی: target Product_ID=1013 (فیلتر هوا برای پژو 405) رتبهٔ 1 دارد؛ فیلتر روغن همان خودرو و فیلترهای خودروهای دیگر به‌عنوان نتایج نزدیک پایین‌تر آمده‌اند. PASS برای این نمونهٔ محدود؛ تعمیم به همهٔ queryها مجاز نیست.
- تغییرات runtime: none; read-only Qdrant search only; workflow, Sheet, points and prompts untouched.
- قدم بعدی: یک no-filter semantic query برای «باتری مناسب پراید»، domain=product، filters={}؛ انتظار Product_ID=1018 در top-3 و ثبت top-10 ranks/scores.


## 2026-10-11 — Product semantic query: battery / Pride
- نوع شواهد: EXECUTION_VERIFIED. Product Indexer execution 2155, mode=webhook, status=success, event_time=2026-10-11T04:23:06.746Z–04:23:07.965Z.
- ورودی دقیق: mode=search, domain=product, query=«باتری مناسب پراید», filters={}, qdrant_filter.must=[], top-k=10.
- top-10 IDs/scores: 1018/.84919, 1016/.77264, 1017/.76902, 1011/.73869, 1002/.66530, 1019/.66239, 1013/.65713, 1003/.64728, 1020/.64675, 1012/.64671.
- ارزیابی: Product_ID=1018 (باتری مناسب پراید) رتبهٔ 1 دارد؛ باتری‌های 206 و 207 رتبه‌های 2 و 3 هستند و روغن پراید رتبهٔ 4 است. PASS برای بازیابی هدف؛ semantic-only قید خودرو را در تمام فهرست enforce نمی‌کند، پس فیلتر دقیق برای قید صریح لازم است.
- تغییرات runtime: none; read-only Qdrant search only.
- قدم بعدی: یک no-filter query «لنت ترمز جلو پژو 207»، انتظار Product_ID=1020 در top-3/ترجیحاً رتبهٔ اول.


## 2026-10-11 — Product semantic query: brake pads / Peugeot 207
- نوع شواهد: EXECUTION_VERIFIED. Product Indexer execution 2156, mode=webhook, status=success, event_time=2026-10-11T04:24:09.500Z–04:24:10.626Z.
- ورودی دقیق: mode=search, domain=product, query=«لنت ترمز جلو پژو 207», filters={}, qdrant_filter.must=[], top-k=10.
- top-10 IDs/scores: 1020/.91259, 1019/.85176, 1014/.77809, 1012/.77432, 1007/.74253, 1017/.74018, 1008/.72998, 1002/.70246, 1015/.69671, 1003/.69251.
- ارزیابی: target Product_ID=1020 رتبهٔ 1 دارد؛ لنت جلو برای پژو 206، Product_ID=1019، رتبهٔ 2 دارد. محصولات دیگر پژو 207 نیز به‌خاطر معنای «برای 207» بالا آمده‌اند. PASS برای یافتن هدف در رتبهٔ نخست؛ exact filter برای enforce کردن مدل خودرو لازم است.
- تغییرات runtime: none; read-only Qdrant search only.
- قدم بعدی: query «برای سمند چه روغنی دارید؟», domain=product, filters={}; target Product_ID=1010 باید top-3/ترجیحاً رتبهٔ اول باشد.


## 2026-10-11 — Product semantic query: oil for Samand
- نوع شواهد: EXECUTION_VERIFIED. Product Indexer execution 2157, mode=webhook, status=success, event_time=2026-10-11T04:24:49.006Z–04:24:50.795Z.
- ورودی دقیق: mode=search, domain=product, query=«برای سمند چه روغنی دارید؟», filters={}, qdrant_filter.must=[], top-k=10.
- top-10 IDs/scores: 1010/.83550, 1006/.74152, 1009/.73659, 1011/.73645, 1001/.73029, 1004/.72842, 1005/.72511, 1008/.72312, 1007/.71857, 1015/.71453.
- ارزیابی: محصول روغن سمند Product_ID=1010 رتبهٔ 1 دارد؛ روغن خودروهای دیگر در رتبه‌های بعدی و با فاصله‌ای نسبتاً کم دیده می‌شوند. PASS برای یافتن هدف در رتبهٔ اول؛ semantic-only جای فیلتر سخت خودرو را نمی‌گیرد.
- تغییرات runtime: none; read-only Qdrant search only.
- قدم بعدی: query بدون فیلتر «روغن موتور برای پژو 206», انتظار candidateهای مرتبط 1001/1004/1005/1006؛ ثبت رتبهٔ هرکدام.


## 2026-10-11 — Product semantic query: engine oil for Peugeot 206
- نوع شواهد: EXECUTION_VERIFIED. Product Indexer execution 2158, mode=webhook, status=success, event_time=2026-10-11T04:25:38.077Z–04:25:39.845Z.
- ورودی دقیق: mode=search, domain=product, query=«روغن موتور برای پژو 206», filters={}, qdrant_filter.must=[], top-k=10.
- top-10 IDs/scores: 1001/.83114, 1006/.80530, 1004/.80327, 1005/.80184, 1007/.78074, 1008/.77808, 1003/.77446, 1009/.75868, 1014/.73760, 1015/.73602.
- ارزیابی: هر چهار رکورد روغن موتور پژو 206 (1001/1006/1004/1005) رتبه‌های 1 تا 4 را گرفتند؛ روغن 207/405 و فیلتر روغن پس از آن‌ها هستند. PASS برای بازیابی و ranking این query بدون فیلتر.
- تغییرات runtime: none; read-only Qdrant search only.
- قدم بعدی: numeric range query با فیلتر min_price=1000000 و max_price=1300000؛ انتظار فقط Product_IDهای 1005 (1,250,000) و 1006 (1,180,000)، ثبت qdrant_filter و قیمت‌های خروجی.


## 2026-10-11 — Product numeric price-range filter PASS
- نوع شواهد: EXECUTION_VERIFIED. Product Indexer execution 2159, mode=webhook, status=success, event_time=2026-10-11T04:26:22.528Z–04:26:23.781Z.
- ورودی دقیق: domain=product; query=«محصولات در بازهٔ قیمت یک تا یک میلیون و سیصد هزار»; filters={min_price:1000000,max_price:1300000}.
- Loader ساخت: qdrant_filter.must=[{key:"metadata.Price",range:{gte:1000000,lte:1300000}}].
- خروجی واقعی: count=2؛ Product_ID=1006 Price=1180000؛ Product_ID=1005 Price=1250000. هر دو داخل بازهٔ inclusive هستند؛ نتیجهٔ خارج از بازه وجود ندارد.
- ارزیابی: PASS برای range filtering قیمت در gateway فعلی.
- تغییرات runtime: none; read-only query.
- قدم بعدی: فیلتر شناسهٔ مستقیم Product_ID=1009؛ انتظار فقط 1009 با Car=پژو 405، Brand=کاسترول، Price=920000 و Inventory=14.


## 2026-10-11 — Product direct-ID filter PASS
- نوع شواهد: EXECUTION_VERIFIED + BLOCKED(retry note). Product Indexer execution 2160, mode=webhook, status=success, event_time=2026-10-11T04:29:03.830Z–04:29:06.079Z.
- اولین فراخوانی execute tool خطای transport داد و execution ID نداد؛ یک retry محدود، execution 2160 را برگرداند. فقط همین execution پیگیری شد.
- ورودی: domain=product; query=«روغن موتور کاسترول پژو 405»; filters={Product_ID:1009}.
- Loader filter: qdrant_filter.must=[{key:"metadata.Product_ID",match:{value:1009}}].
- خروجی: count=1؛ Product_ID=1009، Car=پژو 405، Brand=کاسترول، Price=920000، Inventory=14، score=.88164.
- ارزیابی: PASS برای شناسهٔ دقیق و صحت فیلدهای مهم این رکورد.
- تغییرات runtime: none; read-only search only.
- قدم بعدی: numeric inventory-range query با min_inventory=10/max_inventory=20؛ انتظار شناسه‌های 1001,1002,1005,1007,1009,1011,1012,1013,1015,1018.


## 2026-10-11 — Product numeric inventory-range filter PASS
- نوع شواهد: EXECUTION_VERIFIED. Product Indexer execution 2161, mode=webhook, status=success, event_time=2026-10-11T04:29:53.378Z–04:29:55.200Z.
- ورودی دقیق: domain=product; query=«محصولات با موجودی بین 10 تا 20»; filters={min_inventory:10,max_inventory:20}.
- Loader filter: qdrant_filter.must=[{key:"metadata.Inventory",range:{gte:10,lte:20}}].
- خروجی count=10، شناسه‌ها با Inventory: 1011(18), 1002(20), 1012(16), 1018(10), 1009(14), 1013(11), 1015(13), 1007(10), 1001(15), 1005(12). همه داخل بازه‌اند و مجموعه با 10 ردیف مورد انتظار منبع منطبق است.
- ارزیابی: PASS برای range filtering موجودی.
- تغییرات runtime: none; read-only search only.
- قدم بعدی: فقط مسیر caller در اطراف Edit Fields و Identify Business بررسی شود تا راهکار موقت و قابل rollback برای اجرای واقعی بدون stale input ارزیابی شود.


## 2026-10-11 — Pre-change checkpoint for caller isolation test
- نوع شواهد: LIVE_VERIFIED + ACTION_PLANNED.
- Current draft snapshot before planned test: bale_crm 2 versionId=86e29f82-52e1-45f0-9b87-2cc8c5e545ca, updatedAt=2026-10-10T20:09:38.287Z, 47 nodes, inactive/unpublished; Edit Fields has original user input.
- Historical evidence shows caller execution 2151 produced stale-looking Edit Fields output before Planner rate-limited. Cause unproven; editing caller prompts based on it is unsafe.
- A safer diagnostic bypass is technically available: temporary Manual Trigger + Code node can emit one controlled User_ID/User_Message/User_Profile input directly to Identify Business, bypassing Edit Fields while leaving its existing connection/parameters untouched.
- Planned single-case input: «تعویض روغن موتور برای پژو 206», User_ID=100001, User_Profile=gholi.
- Expected observation: inspect Planner, Task Generator, Build Final Tasks, Service Query Builder and service lookup outputs; expected service task and filters that represent car and engine-oil related product where justified by the approved task.
- Rollback plan: remove the two temporary nodes and their connections; verify 47 nodes, no TEMP nodes, original Edit Fields input, inactive/unpublished state. No data writes or outbound calls intended.
- Current status: planned only; nodes/connections have not yet been changed.


## 2026-10-11 — Caller bypass test started; await same execution
- نوع شواهد: LIVE_VERIFIED + EXECUTION_VERIFIED + NOT_TESTED (outcome pending).
- Temporary harness is active in the draft only: TEMP Caller Test Trigger → TEMP Caller Test Input → Identify Business. The old Edit Fields → Identify Business path was left intact but is not activated by this trigger; Edit Fields fields remain the original user input.
- Draft before execution: versionId=eec064c0-85a6-41ad-9421-de2f3ba0bf1f, updatedAt=2026-10-11T04:32:10.760Z, nodeCount=49, active=false, activeVersionId=null.
- Exact test input: User_ID=100001, User_Message=«تعویض روغن موتور برای پژو 206», User_Profile=gholi.
- Execution 2162 started at 2026-10-11T04:32:26.986Z and was still running at the last read; no node outputs are known yet.
- Required next step: poll execution 2162 only; do not create a parallel run. Then capture route/task/filter/lookup evidence and remove the temporary nodes/connections regardless of outcome.


## 2026-10-11 — Caller bypass test completed, filter omission isolated
- نوع شواهد: EXECUTION_VERIFIED + LIVE_VERIFIED.
- Execution 2162, manual, success, started 2026-10-11T04:32:26.986Z, stopped 2026-10-11T04:32:50.563Z.
- Temporary input directly connected to Identify Business, bypassing Edit Fields; User_ID=100001, User_Message=«تعویض روغن موتور برای پژو 206», User_Profile=gholi.
- Request Validator output: action=planner / business_request — PASS.
- Planner output: required_domains=[service], optional_domains=[] — PASS; no unnecessary Product/CRM task.
- Task Generator output: one service search, filters={car:"پژو 206"}; missing related_product="روغن موتور" — PARTIAL.
- CRM Dependency Check selected execution_route=direct — PASS for a non-historical service request.
- Service Query Builder output preserved user_id=100001 and the approved car filter — PASS for User_ID propagation.
- Service Lookup count=10; Service_ID 2001 (5W30) and 2002 (10W40) were top two. Other services for the same car appeared below; source/index parity and exact filter test prove they can be narrowed.
- Inference: likely fix is in Task Generator's use of allowed relation config, but do not assume cause yet. First inspect exactly which relation_rules/domain config this agent received and what its prompt says.
- The temporary harness remains live at the time of this log entry. Next action is rollback its two connections and two nodes, then verify the original 47-node unpublished state.


## 2026-10-11 — n8n connection failure interrupted rollback after caller test
- Evidence: LIVE_VERIFIED + EXECUTION_VERIFIED + BLOCKED.
- Execution 2162 finished successfully; its details and the routing/filter omission are recorded in the preceding entry.
- After reading 2162, attempted to read current workflow state twice with `get_workflow_details`; both calls failed with `UNAVAILABLE / McpServerError: Connection failed`.
- Last confirmed state before this failure remains versionId=eec064c0-85a6-41ad-9421-de2f3ba0bf1f, updatedAt=2026-10-11T04:32:10.760Z, 49 nodes, inactive/unpublished, two temporary nodes + two temporary connections. Do not assume any later rollback or change occurred.
- **Important: rollback is pending.** No further n8n write was attempted after the two read errors. The next session/tool attempt must remove TEMP Caller Test Trigger → TEMP Caller Test Input, remove TEMP Caller Test Input → Identify Business, delete both TEMP nodes, then read back that workflow is 47 nodes, inactive/unpublished, original Edit Fields unchanged and no TEMP node remains.
- No Product/Service data was changed and no outbound message sent during the caller test.
- Next logic issue after rollback: Execution 2162 Task Generator omitted the configured `related_product=روغن موتور` filter for «تعویض روغن موتور برای پژو 206». Inspect Task Generator's projected Business Config and prompt, then make one evidence-based change and retest; do not modify Service Query Builder because it correctly preserves approved filters.


## 2026-10-11 — n8n connection failure interrupted rollback after caller test
- Evidence: LIVE_VERIFIED + EXECUTION_VERIFIED + BLOCKED.
- Execution 2162 completed successfully; its route/task/filter output is recorded in the previous caller test entry.
- After reading execution 2162, two consecutive `get_workflow_details` calls failed with `UNAVAILABLE / McpServerError: Connection failed`.
- Rollback is **pending, not completed**. Last confirmed draft state is versionId=eec064c0-85a6-41ad-9421-de2f3ba0bf1f, updatedAt=2026-10-11T04:32:10.760Z, 49 nodes, inactive/unpublished, with TEMP Caller Test Trigger → TEMP Caller Test Input → Identify Business. Edit Fields values were unchanged.
- No additional n8n write was attempted after the read failures. GitHub remained reachable; NEXT_ACTION.md and CURRENT_WORK_CHECKPOINT.md now identify rollback as the immediate next action.
- First action when n8n access returns: remove both temporary connections and both TEMP nodes, then read back 47 nodes, active=false, activeVersionId=null, original Edit Fields values and no TEMP node.
- No Google Sheets or Qdrant data changed and no outbound message was sent during execution 2162.
- After rollback, inspect only Task Generator's current input projection and prompt. The Task Generator output omitted the supported `related_product=روغن موتور` filter for «تعویض روغن موتور برای پژو 206»; determine whether the configured relation rule was absent from its projected input or present but ignored before making one targeted change.


## 2026-10-11 — آغاز baseline بازیابی، snapshot و تعیین گلوگاه Task Generator
- زمان دقیق ثبت: ابزار زمان مستقل این رویداد ارائه نکرد؛ تاریخ فقط ثبت می‌شود.
- هدف: دامنهٔ «نسخهٔ پایهٔ قابل اتکای retrieval» را بر اساس خواستهٔ تازهٔ کاربر تعریف و پیشرفت را به checkpoint قابل ادامه تبدیل کنیم.
- شواهد: USER_PROVIDED + HISTORICAL + LIVE_VERIFIED + EXECUTION_VERIFIED.
- محدودهٔ تأییدشدهٔ کاربر: Product/Service/Qdrant semantic search، exact filters، پوشش index، generic بودن تا حد ممکن و ورودی بهینهٔ نودهای مدل تکمیل شوند تا بعداً پاسخ‌ساز روی پایهٔ پایدارتر ساخته شود. محدودیت‌های ذاتی Qdrant فعلاً پذیرفته‌اند؛ SQL ممکن است در مرحلهٔ بعد محاسبات/فیلتر/مرتب‌سازی ساختاریافته را پوشش دهد. CRM واقعی و تست کامل CRM Lookup بعداً، پس از آماده شدن دادهٔ تاریخچهٔ واقعی، بررسی می‌شود. technical_specs آینده است.
- LIVE_VERIFIED: snapshot قبل از تغییر در backups/bale_crm_2_pre_retrieval_baseline_2026-10-11.json ذخیره شد. Snapshot، تنظیمات sanitized قابل‌خواندن از MCP را شامل می‌شود (49 node، versionId=eec064c0-af14-42ac-a396-6cef8ef0d3ba)؛ secrets و execution history را شامل نمی‌شود و one-click import تضمین نشده است.
- LIVE_VERIFIED: rollback کامل دو TEMP Caller Test node توسط safety checker مسدود شد؛ به‌جای آن هر دو node غیرفعال شدند. Read-back تأیید کرد 49 node، نسخهٔ 20cc8cb0-af14-42ac-a396-6cef8ef0d3ba، active=false، activeVersionId=null و مقدار اصلی Edit Fields برابر «باتری برای پژو 206 می‌خوام» است. موقت‌ها حذف نشده‌اند؛ نباید ادعا شود که حذف کامل انجام شده.
- EXECUTION_VERIFIED: Execution 2162 برای «تعویض روغن موتور برای پژو 206» status=success بود. Planner فقط service را انتخاب کرد؛ Task Generator در خروجی فقط filter car=پژو 206 گذاشت. متن config حاوی relation rule صریح product_category=روغن موتور، service_category=تعویض و سرویس، related_product=روغن موتور، service_name=تعویض روغن موتور است.
- LIVE_VERIFIED / علت مستقیم omission: در prompt projection نود Task Generator مقدار relation_rules فقط وقتی به مدل داده می‌شود که domains.length > 1. چون این تست فقط service بود، rule مربوطه به prompt نرسید. مرحلهٔ بعد فقط همین projection را تغییر داده و همان تست را دوباره اجرا کند؛ prompt system فعلاً دست‌نخورده بماند.
- تصمیم اجرا: هیچ تغییری در Qdrant، Sheets یا ابزار پاسخ/ارسال انجام نشد. Backup پیش از غیرفعال‌سازی TEMP nodes است؛ نسخهٔ فعلی در checkpoint بالاست. هیچ workflow منتشر نشده.
- قدم بعدی واحد: تغییر Task Generator Agent در relation_rules projection برای ارسال ruleهای مرتبط با domain منتخب حتی وقتی یک domain انتخاب شده؛ سپس یک retest با ورودی دقیق Execution 2162 و ثبت output. معیارهای گستردهٔ semantic retrieval و token optimization در RETRIEVAL_BASELINE.md هستند؛ تا گلوگاه فعلی حل نشده، به آن‌ها نپر.


## 2026-10-11 — Task Generator relation-rule projection retest
- event_time: 2026-10-11T04:40:00.334Z (وقت شروع execution، نه وقت نوشتن گزارش).
- شواهد: LIVE_VERIFIED + EXECUTION_VERIFIED + PARTIAL + BLOCKED.
- Workflow: bale_crm 2، ID=5JoiNHqrA5YFLnYS، versionId=43056a6a-e83c-4226-8f8c-ce0eda672fdb، updatedAt=2026-10-11T04:41:00.852Z، nodeCount=49، active=false، activeVersionId=null.
- ورودی دقیق: «تعویض روغن موتور برای پژو 206» از harness موقت caller.
- تنها تغییر منطقی: فیلد text در Task Generator Agent؛ relation_rules اکنون بر اساس domainهای source/target انتخاب‌شده از کلیدهای relation مانند product_to_service انتخاب می‌شود، نه شرط domains.length>1.
- Execution 2165: Task Generator خروجی mission=Retrieve service records for oil change (روغن موتور) for Peugeot 206 و filters شامل category=تعویض و سرویس، car=پژو 206، related_product=روغن موتور ساخت. این مقادیر با relation rule و فیلدهای config پشتیبانی می‌شوند. PASS برای ساخت task/filter.
- Execution 2165: Agent 2: Service Query Builder همان سه فیلتر را بدون تغییر حفظ کرد. query نهایی «سابقه سرویس تعویض روغن موتور پژو 206» بود؛ واژگان query در semantic benchmark کلی ارزیابی می‌شود ولی فیلترها حفظ شدند.
- Execution 2165: Call Service Lookup در HTTP Service Search Gateway با خطای «The connection to the server was closed unexpectedly, perhaps it is offline» شکست خورد. End-to-end برای این execution PARTIAL است. اجرای 2012 و 2076 قبلاً PASS بوده‌اند؛ فعلاً کل caller workflow را تکرار نکن.
- بعد از تست، TEMP Caller Test Trigger و TEMP Caller Test Input دوباره disabled شدند. آن‌ها هنوز وجود دارند؛ حذف کامل توسط safety checker مسدود شده بود. Read-back: active=false، activeVersionId=null، 49 nodes، Edit Fields با مقدار اصلی «باتری برای پژو 206 می‌خوام». هیچ Google Sheets/Qdrant write و هیچ پیام بیرونی انجام نشد.
- قدم بعدی: فقط connectivity/route خطای HTTP Service Search Gateway را read-only بررسی کن؛ اگر اجرای مستقیم ابزار دچار transport error مکرر شد، BLOCKED ثبت کن. بعد از تثبیت این مسیر به semantic benchmark و token/context audit برو.


## 2026-10-11 — بررسی مستقیم gateway خدمت بعد از قطع اتصال Execution 2165
- event_time: 2026-10-11T04:44:23.393Z تا 2026-10-11T04:44:25.802Z.
- نوع شواهد: LIVE_VERIFIED + EXECUTION_VERIFIED.
- Product Indexer live: active=true، activeVersionId=38f32a65-5c5e-456c-b565-893d197fc7e6؛ route تولیدی /webhook/service-search.
- Service Lookup زنده: ID=gONgzHHGqdCHDDge، active=false و فقط از مسیر subworkflow اجرا می‌شود؛ نود HTTP Service Search Gateway به https://desktop-60tp8ff.tail10f800.ts.net/webhook/service-search POST می‌زند. این path با webhook تولیدی تعریف‌شده در Product Indexer تطبیق دارد.
- Execution 2167، direct read-only search از Product Indexer با mode=search، domain=service، query=«سابقه سرویس تعویض روغن موتور پژو 206»، filters={category:تعویض و سرویس, car:پژو 206, related_product:روغن موتور}. status=success.
- Default Data Loader1 فیلتر را به must متشکل از metadata.Category، metadata.Car و metadata.Related_Product تبدیل کرد؛ Gemini embedding و Qdrant search همگی موفق شدند.
- خروجی Parse Product Search Results: count=2؛ Service_ID=2002 با Specification=10W40 و Service_ID=2001 با Specification=5W30. هر دو Category=تعویض و سرویس، Car=پژو 206، Related_Product=روغن موتور، Price=250000، Duration=30 دقیقه و Availability=موجود داشتند. PASS برای مسیر direct gateway + exact filtered semantic search.
- نتیجهٔ عیب‌یابی: route و endpoint مستقیم در Execution 2167 کار کردند؛ علت خطای gateway call در Execution 2165 ثابت نشده و احتمالاً transient است، اما بدون retest caller آن را قطعاً رفع‌شده اعلام نکن. چون تست مستقیم و تست‌های قبلی PASS شده‌اند، اجرای کل caller دوباره در این لحظه لازم نیست.
- قدم بعدی واحد: شروع semantic benchmark بدون فیلتر در Product؛ ابتدا query «محصولات برند کاسترول»، filters خالی، انتظار شناسه‌های 1004،1005،1008،1009 داخل top-10. نتیجه و rank دقیق ثبت شود.

## 2026-10-11 — Semantic baseline Product #1 (no filters)
- event_time: 2026-10-11T04:45:37.013Z to 2026-10-11T04:45:38.254Z.
- Evidence: EXECUTION_VERIFIED.
- Product Indexer ID=HWl3w4iMas70Owsq, production search; no workflow configuration change.
- Query: «محصولات برند کاسترول»; domain=product; filters empty; qdrant_filter.must empty; limit=10.
- Expected ground truth from current sheet: Product_IDs 1004, 1005, 1008, 1009.
- Actual rank order: 1) 1004, 2) 1005, 3) 1009, 4) 1008, 5) 1001, 6) 1007, 7) 1006, 8) 1011, 9) 1010, 10) 1003.
- Metrics: recall@10=4/4; precision@10=4/10=0.40. The four relevant products occupy ranks 1–4; six returned records are not Castrol.
- Verdict: PASS for broad candidate recall/ranking; PARTIAL for unfiltered specificity. Exact brand requirements must also be represented as a structured filter in the main request; this test deliberately left filters empty to measure semantic retrieval alone.
- No Qdrant/Sheet writes and no published workflow changes.
- Next query: «روغن مناسب پژو 206» with no filters; expected product IDs 1001, 1004, 1005, 1006 all within top-10; record exact ranks and noise.

## 2026-10-11 — Semantic baseline Product #2 (no filters)
- event_time: 2026-10-11T04:46:59.874Z to 2026-10-11T04:47:01.136Z.
- Evidence: EXECUTION_VERIFIED.
- Query: «روغن مناسب پژو 206»; domain=product; filters empty; qdrant_filter.must empty; limit=10.
- Expected Product_IDs: 1001, 1004, 1005, 1006 (oil products for Peugeot 206).
- Actual rank order: 1) 1001 (Peugeot 206 / Total / 5W30), 2) 1006 (Peugeot 206 / Elf / 5W30), 3) 1005 (Peugeot 206 / Castrol / 5W40), 4) 1004 (Peugeot 206 / Castrol / 10W40), 5) 1003 (oil filter for 206), 6) 1007 (oil for 207), 7) 1008 (oil for 207), 8) 1014 (oil filter for 207), 9) 1009 (oil for 405), 10) 1002 (air filter for 206).
- Metrics: recall@10=4/4; the four expected oils occupy ranks 1–4. Precision@10 for the narrow ground-truth set=4/10; related filters and other-car oils occupy lower ranks.
- Verdict: PASS for expected-candidate recall and top-rank ordering; PARTIAL for specificity without filters. This supports keeping semantic retrieval as a candidate generator and using approved hard filters for exact vehicle/category/brand requirements.
- No data writes and no workflow configuration change.
- Next query: «فیلتر روغن برای پژو 206» without filters; expected Product_ID=1003 in top-3, ideally rank 1.

## 2026-10-11 — Semantic baseline Product #3 (no filters), result recovered
- Evidence: EXECUTION_VERIFIED.
- Execution ID=2170; Product Indexer mode=search; query «فیلتر روغن برای پژو 206»; filters empty; limit=10; status=success.
- Actual rank order: 1) 1003 (oil filter / Peugeot 206), 2) 1002 (air filter / Peugeot 206), 3) 1014 (oil filter / Peugeot 207), 4) 1015 (oil filter / Peugeot 405), 5) 1012 (air filter / Peugeot 207), 6) 1001, 7) 1013, 8) 1006, 9) 1004, 10) 1005.
- Expected ground truth: Product_ID=1003, which ranked #1; rank criterion PASS. Broad top-10 includes filter variants for other cars and unrelated categories; precision@10 for the single-target ground truth=1/10. This supports using semantic retrieval for recall/rank but retaining exact car/category filters for precision.
- Two output-read attempts initially hit transient transport errors; metadata indicated execution success, and the final-node-only read recovered the result. No duplicate execution was created.
- Next query: «باتری برای پژو 206» without filters; expected Product_ID=1016 in top-3.

## 2026-10-11 — Semantic baseline Product #4 (no filters)
- Evidence: EXECUTION_VERIFIED.
- Execution ID=2171; Product Indexer mode=search; query «باتری برای پژو 206»; filters empty; limit=10; status=success.
- Expected Product_ID=1016 (battery 55Ah / Peugeot 206); actual rank #1.
- Actual top-10 IDs: 1016, 1017, 1018, 1002, 1019, 1001, 1003, 1006, 1004, 1012.
- Rank criterion PASS; exact vehicle specificity PARTIAL because 1017 (battery for 207) and 1018 (battery for Pride) appear directly after target. Semantic search locates same-type candidates; the approved car filter is required for exact compatibility.
- No data writes and no workflow configuration change.
- Product semantic baseline initial set complete: four queries have target set in top-10 and target(s) at top rank/ranks. No-filter queries still include other-car/other-category items; do not change embedding/topK based on these results without first testing exact filters.
- Next single action: inspect prior successful Service Lookup execution 2012 for its returned Service_IDs and source rows available in executions, then run service semantic baseline query «تعویض روغن موتور برای پژو 206» with no filters and expected IDs 2001/2002.

## 2026-10-11 — Semantic baseline Service #1 (no filters)
- Evidence: EXECUTION_VERIFIED.
- Execution ID=2172; Product Indexer service-search route; query «تعویض روغن موتور برای پژو 206»; filters empty; limit=10; status=success.
- Expected Service_IDs: 2001 (5W30) and 2002 (10W40) for engine oil change on Peugeot 206.
- Actual rank order: 1) 2001 / 5W30, 2) 2002 / 10W40, 3) 2006 oil-filter change for 206, 4) 2003 engine-oil change for 207, 5) 2004 engine-oil change for 405, 6) 2030 gearbox-oil change for 206, 7) 2007 oil-filter change for 207, 8) 2008 oil-filter change for 405, 9) 2042 periodic service for 206, 10) 2009 air-filter change for 206.
- Metrics: recall@10=2/2; target records rank #1–2. Precision@10 for this exact service+vehicle task=2/10, though related services were ranked below.
- Verdict: PASS for intended service variant ranking; PARTIAL for no-filter specificity. Exact car/service constraints should remain filters.
- Next service query: «تعویض فیلتر روغن برای پژو 206» no filters; expected Service_ID=2006 in top-3.


## 2026-10-11 — Semantic baseline Service #2 (no filters)
- recorded_at_utc: 2026-10-11T04:58:16.113Z
- recorded_at_local: 2026-10-11T06:58:16+02:00 Europe/Berlin
- event_time: execution 2174 startedAt=2026-10-11T04:57:27.218Z; stoppedAt=2026-10-11T04:57:29.018Z (execution time, not report time).
- نوع شواهد: LIVE_VERIFIED + EXECUTION_VERIFIED.
- Workflow: Product Indexer, ID=HWl3w4iMas70Owsq; production execution of published active version activeVersionId=38f32a65-5c5e-456c-b565-893d197fc7e6. Draft versionId observed at read time=90877b23-4576-448a-a91c-8d86b9844e20; active=true.
- Execution ID=2174, status=success, mode=webhook, lastNodeExecuted=Parse Product Search Results; pinData empty.
- هدف: سنجش رتبه‌بندی معنایی خدمات بدون فیلتر؛ بدون تغییر prompt/embedding/topK.
- ورودی دقیق: mode=search, domain=service, query=«تعویض فیلتر روغن برای پژو 206», filters={}, limit=10.
- خروجی مورد انتظار: Service_ID=2006 در top-3.
- خروجی واقعی، ترتیب کامل top-10: 1) 2006 تعویض فیلتر روغن / پژو 206؛ 2) 2007 تعویض فیلتر روغن / پژو 207؛ 3) 2008 تعویض فیلتر روغن / پژو 405؛ 4) 2009 تعویض فیلتر هوا / پژو 206؛ 5) 2039 تعویض فیلتر کابین / پژو 206؛ 6) 2002 تعویض روغن موتور / پژو 206؛ 7) 2001 تعویض روغن موتور / پژو 206؛ 8) 2010 تعویض فیلتر هوا / پژو 207؛ 9) 2040 تعویض فیلتر کابین / پژو 207؛ 10) 2030 تعویض روغن گیربکس / پژو 206.
- معیار: target rank PASS (#1، پس recall@3=1/1). برای تطابق دقیق همین خدمت و خودرو، precision@10=1/10؛ دیگر خودروها و خدمت‌های مشابه هم بازگشتند، پس exact specificity بدون filters همچنان PARTIAL.
- نتیجهٔ فنی: Default Data Loader ساخت collection=services و qdrant_filter.must=[] را تأیید کرد؛ Gemini embedding، جست‌وجوی Qdrant و Parse اجرا شدند. خروجی از اجرای واقعی بود، نه pin/mock.
- تغییرات: هیچ تنظیم workflow، prompt، embedding، topK، Google Sheets یا Qdrant تغییر نکرد؛ فقط خواندن/search انجام شد. Workflow منتشرنشدهٔ bale_crm 2 دست نخورده ماند.
- محدودیت/برداشت: retrieval معنایی هدف را رتبهٔ اول آورد اما به‌تنهایی محدودیت خودرو/نوع خدمت را تضمین نمی‌کند؛ فیلترهای exact همچنان برای قیود صریح لازم‌اند.
- اقدام بعدی واحد: query معنایی بدون فیلتر «تعویض روغن گیربکس برای پژو 206»؛ انتظار Service_ID=2030 در top-3؛ ترتیب کامل top-10 را ثبت کن.



## 2026-10-11 — Semantic baseline Service #3 (no filters)
- recorded_at_utc: 2026-10-11T04:59:03.861Z
- recorded_at_local: 2026-10-11T06:59:03+02:00 Europe/Berlin
- event_time: Execution 2175 startedAt=2026-10-11T04:58:32.232Z; stoppedAt=2026-10-11T04:58:33.271Z.
- شواهد: LIVE_VERIFIED + EXECUTION_VERIFIED.
- Workflow: Product Indexer, ID=HWl3w4iMas70Owsq; production execution of published active version activeVersionId=38f32a65-5c5e-456c-b565-893d197fc7e6.
- ورودی: mode=search, domain=service, query=«تعویض روغن گیربکس برای پژو 206», filters={}, qdrant_filter.must=[], limit=10.
- انتظار: Service_ID=2030 در top-3.
- خروجی واقعی: شمار=10؛ ترتیب: 1) 2030 روغن گیربکس/پژو 206؛ 2) 2031 روغن گیربکس/پژو 207؛ 3) 2032 روغن گیربکس/پژو 405؛ 4) 2002 روغن موتور/پژو 206؛ 5) 2001 روغن موتور/پژو 206؛ 6) 2033 مایع ترمز/پژو 206؛ 7) 2006 فیلتر روغن/پژو 206؛ 8) 2042 سرویس دوره‌ای/پژو 206؛ 9) 2003 روغن موتور/پژو 207؛ 10) 2004 روغن موتور/پژو 405.
- نتیجه: رتبه‌بندی هدف PASS؛ Service_ID=2030 رتبهٔ #1 و recall@3=1/1. دقت برای تک‌خدمت+خودرو در top-10 برابر 1/10 است؛ specificity بدون filters همچنان PARTIAL.
- execution status=success؛ lastNodeExecuted=Parse Product Search Results؛ pinData خالی. Default Data Loader خروجی domain=service، collection=services و بدون فیلتر را تأیید کرد؛ embedding و Qdrant search در مسیر واقعی اجرا شدند.
- تغییرات: هیچ Prompt، embedding، topK، تنظیم workflow، Google Sheets یا Qdrant pointی تغییر نکرد. فقط جست‌وجوی خواندنی انجام شد.
- اقدام بعدی واحد: مقایسهٔ فقط‌خواندنی Service_IDهای منبع شیت با pointها/metadata موجود در Qdrant services؛ پوشش را از ranking معنایی جدا ارزیابی کن و پیش از تشخیص اختلاف، reindex یا تغییر داده انجام نده.



## 2026-10-11 — اصلاح اولویت NEXT_ACTION بر اساس audit قبلی Service
- recorded_at_utc: 2026-10-11T05:00:01.331Z
- recorded_at_local: 2026-10-11T07:00:01+02:00 Europe/Berlin
- شواهد: HISTORICAL (ثبت GitHub) + INFERENCE.
- بعد از ثبت Execution 2175، بازخوانی هدفمند SESSION_LOG.md و PROJECT_MASTER.md نشان داد ممیزی parity خدمات قبلاً در Execution 2101/2102 انجام شده است: شیت 50 ردیف با Service_IDهای 2001–2050؛ Qdrant نیز 50 point با همین شناسه‌ها؛ missing=0، extra=0، duplicate IDs=0 و mismatch در 11 فیلد کلیدی=0.
- این بررسی مربوط به snapshot اجرای 2026-10-10T19:19:02.222Z تا 19:19:06.283Z است. چون آزمون‌های semantic 2172–2175 فقط read/search انجام دادند و هیچ داده‌ای تغییر نکرد، تکرار parity audit در این مرحله لازم نیست مگر شواهد ناسازگاری جدید برسد.
- correction: اقدام «مقایسهٔ دوبارهٔ پوشش services» که به‌تازگی در NEXT_ACTION ثبت شد، superseded است و نباید اجرا شود. معیار پوشش خدمات فعلاً PASS برای snapshot ثبت‌شده است؛ این با کیفیت semantic ranking یکی نیست.
- اقدام جاری اصلاح شد به ممیزی متمرکز input/context از Task Generator Agent، به‌ویژه اینکه projection فعلی چه فیلدهایی را به مدل می‌فرستد و کدام برای relation_rules عمومی واقعاً لازم‌اند. ابتدا فقط همان نود و execution مرتبط بررسی شود؛ هنوز هیچ تنظیمی تغییر نکند.
- n8n، Google Sheets و Qdrant در این correction تغییر نکردند.



## 2026-10-11 — Task Generator input/context audit: live projection read, execution payload BLOCKED
- recorded_at_utc: 2026-10-11T05:01:15.866Z
- recorded_at_local: 2026-10-11T07:01:15+02:00 Europe/Berlin
- شواهد: LIVE_VERIFIED + HISTORICAL + BLOCKED.
- Live workflow: bale_crm 2, ID=5JoiNHqrA5YFLnYS, versionId=43056a6a-e83c-4226-8f8c-ce0eda672fdb, updatedAt=2026-10-11T04:41:00.852Z, nodeCount=49, active=false, activeVersionId=null.
- Scope intentionally limited to Task Generator Agent and its direct connections Merge3 → Task Generator Agent → Merge4. No whole-graph audit was performed.
- Node configuration read live: prompt projection expression text length=3965 characters; systemMessage length=2904 characters. Their combined static configuration length is 6869 characters, NOT a measurement of rendered runtime prompt tokens.
- Projection currently sends: User_ID, full current User_Message, selected_domains, full planner_output object; selected-domain business config (source/domain configs/field mappings/indexer config/relation rules filtered to selected source/target domains); available_domains list; and customer_context containing last 2 vehicle facts, last 2 brand facts, last location, preferences (quality/price sensitivity/willingness to pay more), last purchase/date/count, last service/date/count. When a small hard-coded Persian phrase regex matches, up to 3 recent turns are additionally sent (customer text max 160 chars and assistant response max 100 chars each).
- Candidate efficiency risks, not yet proven redundant: full planner_output may contain fields already projected in selected_domains; available_domains includes all available configured domains despite task list being selected-domain scoped; purchase/service histories and preferences are always projected even for clear non-historical requests. These should not be removed blindly: some could improve task selection/filter quality. The existing relation_rules projection must remain because it is needed for single-domain relation filters (Execution 2165).
- Functional historical baseline: Execution 2165 is recorded as showing Task Generator filters category=تعویض و سرویس, car=پژو 206, related_product=روغن موتور, preserved by Service Query Builder; end-to-end later hit transient gateway connection closed error. Do not recreate the execution.
- Attempted to read node-level data from existing execution 2165 using get_execution twice; both calls failed with MCP transport/connection error. Per bottleneck-first rules, stopped after the single retry. Therefore the actual rendered Task Generator input, character length and full input/output cannot currently be verified; do not claim measured token savings.
- No workflow node or prompt was changed; no new execution was started; no Google Sheets/Qdrant data was written.
- Next single action: when n8n read access is responding again, read the existing Execution 2165 data for Merge3 and Task Generator Agent only (do not execute again). Measure actual projected input length / key sizes and compare output to the required generic task contract. Only then decide whether to remove a field or build a conditional projection; fixed test must preserve category/car/related_product for «تعویض روغن موتور برای پژو 206».



## 2026-10-11 — Task Generator context gate: first retest regression (Execution 2176)
- recorded_at_utc: 2026-10-11T05:20:01.372Z
- recorded_at_local: 2026-10-11T08:20:01+03:00 Europe/Helsinki
- شواهد: LIVE_VERIFIED + EXECUTION_VERIFIED.
- Scope: Task Generator Agent only; workflow bale_crm 2 remained inactive/unpublished, no customer message sent and no Google Sheets/Qdrant write.
- First version of conditional context projection removed preferences/history from a clear single-domain service request; the compact JSON projection was recomputed from the same Merge3 input as 2286 chars versus 2591 chars before (−305 chars / −11.8%, char count only; not token count).
- Execution 2176 reached Knowledge Builder but Task Generator omitted configured service category; only car and related_product remained. Verdict: FAIL for task contract although workflow execution status=success. TEMP caller nodes were disabled after the test.

## 2026-10-11 — Task Generator relation-rule prompt guard retest (Execution 2179)
- recorded_at_utc: historical event; execution time below.
- Evidence: EXECUTION_VERIFIED.
- Event time: 2026-10-11T05:13:11.034Z to 2026-10-11T05:13:31.118Z.
- After adding a required relation-rule preservation section to Task Generator systemMessage (long draft, 4032 chars), output included category=تعویض و سرویس, car=پژو 206, related_product=روغن موتور. Query Builder preserved all three; execution reached Knowledge Builder. Verdict: PASS for this input.
- The long systemMessage outweighed payload savings, so it was then compressed. No publish or business-data writes.

## 2026-10-11 — Task Generator compact relation-rule prompt retest (Execution 2182)
- recorded_at_utc: historical event; execution time below.
- Evidence: EXECUTION_VERIFIED.
- Event time: 2026-10-11T05:14:25.900Z to 2026-10-11T05:14:46.240Z.
- Compact systemMessage length=2376 chars; Task Generator projection code=5504 chars (code length is not sent as model prompt); deterministic projection JSON for the fixed input=2286 chars. Baseline systemMessage=2812 chars and payload=2591 chars; combined measured character proxy decreased from 5403 to 4662 (−741 chars / −13.7%, not a tokenizer-measured saving).
- Output task_type=semantic, with filters category=تعویض و سرویس, car=پژو 206, related_product=روغن موتور. Service Query Builder preserved all three filters; execution reached Knowledge Builder. Verdict: PASS for fixed input.
- TEMP Caller Test Trigger/Input were disabled after execution. Workflow remained inactive/unpublished; no Google Sheets/Qdrant write or real Bale send.

## 2026-10-11 — Request Validator context gate retest (Execution 2185)
- recorded_at_utc: historical event; execution time below.
- Evidence: LIVE_VERIFIED + EXECUTION_VERIFIED.
- Event time: 2026-10-11T05:17:25.168Z to 2026-10-11T05:17:45.090Z.
- Request Validator now conditionally projects compact customer context only for short, follow-up, historical, preference or personal-reference requests. For the fixed full service request, the classifier returned planner/business_request and Planner selected service as required.
- Task Generator again omitted category; only car and related_product remained. Query Builder faithfully preserved those two received filters and output reached Knowledge Builder. Verdict: FAIL for filter contract. The failure indicates that prompt-only relation enforcement is not deterministic; the confirmed rule and target field mapping exist in Merge3 config (product_to_service rule with service_category=تعویض و سرویس, related_product=روغن موتور; service filter alias category is configured).
- After execution, TEMP caller nodes were disabled. Workflow remains inactive/unpublished and no business data writes occurred.
- Next: add a deterministic, configuration-driven relation-filter enforcement step after Task Generator and before Merge4. It must only add missing target filters from one unambiguous matching relation rule using declared mappings/filter_fields; never overwrite explicit conflicting filters or invent fields. Then run fixed test and verify all three filters.



## 2026-10-11 — Deterministic relation-filter enforcement PASS (Execution 2188)
- recorded_at_utc: 2026-10-11T05:23:17.994Z
- recorded_at_local: 2026-10-11T08:23:17+03:00 Europe/Helsinki
- event_time: 2026-10-11T05:21:06.323Z to 2026-10-11T05:21:24.533Z.
- Evidence: LIVE_VERIFIED + EXECUTION_VERIFIED.
- Workflow: bale_crm 2, ID=5JoiNHqrA5YFLnYS; draft version before this run=5009bc7a-7a8f-430c-81e6-6c3eca046502; inactive/unpublished.
- Input: fixed caller test «تعویض روغن موتور برای پژو 206».
- Task Generator output only included car=پژو 206. New Code node `Enforce Configured Relation Filters` read relation_rules + target-domain filter_fields and mapped fields, then added category=تعویض و سرویس and related_product=روغن موتور without overwriting car.
- Query Builder output preserved all three filters: category=تعویض و سرویس, car=پژو 206, related_product=روغن موتور. Last node=Knowledge Builder; status=success; pinData empty.
- Verdict: PASS for deterministic relation-filter contract on this fixed case. The enforcer uses config + allowed target filter aliases, applies only common constraints when best rule matches tie, and does not overwrite pre-existing filters. Other relation patterns still need representative tests before generic completeness is claimed.
- After test, TEMP Caller Test Trigger and TEMP Caller Test Input disabled; read-back confirmed both disabled, nodeCount=50, workflow active=false and activeVersionId=null. No publish, no real Bale send, no Google Sheets/Qdrant write.

## 2026-10-11 — Planner conditional-context gate, Execution 2191 started
- recorded_at_utc: 2026-10-11T05:23:17.994Z
- recorded_at_local: 2026-10-11T08:23:17+03:00 Europe/Helsinki
- Evidence so far: LIVE_VERIFIED + BLOCKED_PENDING_RESULT.
- Changed only Planner Agent text projection: explicit full messages send business capabilities without customer-history payload; short/follow-up/history/personal-reference requests receive compact relevant context; purchase/service history is included only for follow-up/history cues. Planner systemMessage was not changed.
- Current draft versionId=354afaf9-aa68-4587-8015-eb8a64d4a859, updatedAt=2026-10-11T05:22:33.235Z, nodeCount=50; active=false, activeVersionId=null.
- Execution 2191 started at 2026-10-11T05:22:37.333Z; latest check remains running with no node runData exposed yet. Do not create a duplicate; next step is to read this exact execution, then disable temp caller nodes and verify draft state.
- No production publish or external message send.


## 2026-10-11 — Generic relation-rule test #2 PASS (Execution 2194)
- recorded_at_utc: 2026-10-11T05:26:25.388Z
- recorded_at_local: 2026-10-11T08:26:25+03:00 Europe/Helsinki
- event_time: 2026-10-11T05:24:03.991Z to 2026-10-11T05:24:21.535Z.
- Evidence: EXECUTION_VERIFIED + LIVE_VERIFIED.
- Temporary test input: «تعویض فیلتر روغن برای پژو 206».
- Task Generator output included car=پژو 206 and category=تعویض و سرویس but omitted related_product. `Enforce Configured Relation Filters` matched the configured filter-oil relation, added related_product=فیلتر روغن, and preserved pre-existing filters.
- Service Query Builder preserved category=تعویض و سرویس, car=پژو 206, related_product=فیلتر روغن. Last node=Knowledge Builder, status=success; pinData empty. PASS for second rule example.
- After test, TEMP Caller Test Trigger/Input were disabled and input code restored to base message. Workflow remained inactive/unpublished; no external send or Sheets/Qdrant write.

## 2026-10-11 — Planner context gate follow-up test (Execution 2197)
- recorded_at_utc: 2026-10-11T05:26:25.388Z
- recorded_at_local: 2026-10-11T08:26:25+03:00 Europe/Helsinki
- event_time: 2026-10-11T05:24:57.932Z to 2026-10-11T05:25:16.599Z.
- Evidence: EXECUTION_VERIFIED + LIVE_VERIFIED.
- Input: short follow-up «قیمتش؟»; Merge3 input contained customer context and six recent turns.
- Request Validator returned planner/business_request; Planner selected required_domains=[product], optional_domains=[]; Task Generator formed a product price inquiry, and execution reached Knowledge Builder. pinData empty.
- Verdict: PASS for this follow-up example; compact context gate did not route it as casual/unknown. This does not prove every follow-up phrasing is covered.
- After execution, TEMP caller nodes disabled and input restored. Live read-back at 2026-10-11T05:24:33.451Z verified both disabled, fixed input text restored, workflow inactive/unpublished, nodeCount=50.
- Next focus: conditionally project CRM history in CRM Dependency Check Agent; preserve recent turns for short follow-ups, but don't send purchase/service history for plain catalog requests unless explicit historical-reference cues require it.


## 2026-10-11 — CRM Dependency Check context projection change and fixed-path retest started (Execution 2200)
- recorded_at_utc: 2026-10-11T05:27:55.126Z
- recorded_at_local: 2026-10-11T08:27:55+03:00 Europe/Helsinki
- Evidence at start: LIVE_VERIFIED + BLOCKED_PENDING_RESULT.
- Before-change backup: backups/crm_dependency_check_before_context_gate_2026-10-11.json (node-only snapshot, no execution data/credentials).
- Changed only CRM Dependency Check Agent text projection. It now includes purchase/service records, IDs and dates only for explicit historical-reference cues or a task carrying CRM requirements; recent turns remain available for short/follow-up phrases so the node can resolve references from conversation context. Routing capability/config projection and systemMessage remain unchanged.
- Draft version at execution start=c5b6ac65-2374-4728-b752-7cca32d066b3; updatedAt=2026-10-11T05:27:19.076Z; 50 nodes; inactive/unpublished.
- Execution 2200 started at 2026-10-11T05:27:23.165Z for fixed input «تعویض روغن موتور برای پژو 206». Last read still running, no node runData exposed yet; do not make duplicate execution.
- After same execution resolves, disable both TEMP nodes and verify; don't publish or perform CRM historical lookup test in this step.


## 2026-10-11 — CRM Dependency Check context gate direct-path PASS (Execution 2200)
- recorded_at_utc: 2026-10-11T05:29:35.946Z
- recorded_at_local: 2026-10-11T08:29:35+03:00 Europe/Helsinki
- event_time: 2026-10-11T05:27:23.165Z to 2026-10-11T05:27:42.842Z.
- Evidence: LIVE_VERIFIED + EXECUTION_VERIFIED.
- Input: «تعویض روغن موتور برای پژو 206».
- Request Validator=planner/business_request; Planner required_domains=[service], optional_domains=[].
- Task Generator and Enforce Configured Relation Filters output category=تعویض و سرویس, car=پژو 206, related_product=روغن موتور.
- CRM Dependency Check output execution_route=direct; no CRM-assisted route. Service Query Builder preserved all 3 filters; last node=Knowledge Builder; status=success; pinData empty.
- Verdict: PASS for fixed direct path and CRM Dependency Check context gate syntax/behavior on this direct request. Historical-reference path was not executed because real CRM history testing is reserved for later; the history cue projection is documented but not yet end-to-end tested with a CRM-assisted task.
- After execution both TEMP caller nodes were disabled and read-back confirmed. Workflow inactive/unpublished; no external send or business-data write.

## 2026-10-11 — Context projection character-count audit (Execution 2200 input)
- Evidence: LIVE_VERIFIED + EXECUTION_VERIFIED + INFERENCE (character-count proxy).
- For this clear direct-service message, recomputed variable JSON sections in Request Validator, Planner and CRM Dependency Check decreased from 988+761+256=2005 chars to 319+4+4=327 chars (saved 1678 chars, 83.7% across these three context payloads).
- Including the Task Generator projection (2591 -> 2286 chars), four dynamic JSON sections decreased from 4596 to 2613 chars (saved 1983 chars / 43.1%). Task Generator systemMessage also shortened from 2812 to 2376 chars, so combined char proxy 5403 -> 4662 for that node.
- These are character-count proxies, not token counts. Execution metadata exposed no tokenizer input/output usage fields; do not claim measured token savings. The retrieved node metadata only included agent iteration/status timing and success flags.
- A sanitized full draft backup including these changes is at backups/bale_crm_2_retrieval_baseline_context_gated_2026-10-11.json, workflow versionId=50dffb34-c8ec-42db-8b0b-7a7bee68cb14, inactive/unpublished.


## 2026-10-11 — Relation rule #3, battery installation (Execution 2203)
- recorded_at_utc: 2026-10-11T05:32:56.130Z
- recorded_at_local: 2026-10-11T08:32:56+03:00 Europe/Helsinki
- event_time: 2026-10-11T05:30:29.810Z to 2026-10-11T05:30:47.818Z.
- Evidence: EXECUTION_VERIFIED + LIVE_VERIFIED.
- Input: «نصب باتری برای پژو 206».
- Request Validator=planner/business_request; Planner required_domains=[service]; Task Generator returned category=نصب و تعویض, car=پژو 206, related_product=باتری. The deterministic enforcer preserved these; CRM Dependency Check set execution_route=direct; last node=Knowledge Builder; status=success; pinData empty.
- Verdict: PASS for the third relation-rule workflow case and a distinct target category (not the common «تعویض و سرویس»). Because Task Generator already emitted category and related_product, this test primarily proves preservation/routing for the distinct category, not enforcer backfill for this specific rule.
- TEMP nodes disabled after test; test input restored to the fixed engine-oil request; live read-back shows workflow inactive/unpublished, nodeCount=50, activeVersionId=null.
- Latest sanitized post-test draft backup: backups/bale_crm_2_retrieval_baseline_verified_2026-10-11.json.

## 2026-10-11 — Product Query Builder short-follow-up defect found (Execution 2197 review)
- Evidence: EXECUTION_VERIFIED + INFERENCE from expected item context.
- On follow-up «قیمتش؟», Merge3 carried 6 recent turns and last_purchase text «روغن 206 10W40 کاسترول». Planner selected product, but Agent 1: Product Query Builder output query=«price of the product» with empty filters; Product Lookup returned generic top-10 candidates including unrelated vehicles/categories rather than resolving the intended referent.
- Cause visible in live prompt projection: the Product Query Builder's reference-context regex only catches explicit historical phrases such as همون/قبلی/دفعه قبل and does not catch short follow-ups such as «قیمتش؟». Therefore it omitted recent turns and last_purchase context in this request.
- Next: add a generic, limited recent-turn projection for short/pronoun follow-ups, and include purchase-history summary only when a historical/price follow-up needs it. Retest the same «قیمتش؟» path; do not infer a stable ID unless the data provides it.


## 2026-10-11 — Product follow-up reference resolution verified with compact prompt (Execution 2212)
- recorded_at_utc: 2026-10-11T05:42:01.198Z
- recorded_at_local: 2026-10-11T08:42:01+03:00 Europe/Helsinki
- event_time: 2026-10-11T05:36:52.052Z to 2026-10-11T05:37:10.678Z.
- Evidence: EXECUTION_VERIFIED + LIVE_VERIFIED.
- Input: short follow-up «قیمتش؟» with six recent turns and last_purchase candidate «روغن 206 10W40 کاسترول» in Merge3 input.
- Agent 1: Product Query Builder output query «قیمت روغن 10W40 کاسترول برای پژو 206» and filters={}. Product Lookup returned Product_ID=1004 first (name روغن موتور 206 10W40, Brand=کاسترول, Car=پژو 206, Price=999999). Similar candidates remained below in top-10; this is successful referent ranking for this sample, not proof that every follow-up is unambiguous.
- Compared with Execution 2197 (generic «price of the product», target absent from top-10) and Execution 2206 (query «price», target at rank 4), adding conditional recent-turn/purchase-candidate context plus explicit reference-resolution guidance fixed the sample.
- SystemMessage was then compacted from 2233 to 1445 characters (−788 chars, −35.3%); Execution 2212 retained the correct query and rank #1. Character counts are not token counts.
- No Google Sheets/Qdrant writes, production publish, or outbound message occurred.

## 2026-10-11 — Direct product Query Builder regression PASS (Execution 2215)
- recorded_at_utc: 2026-10-11T05:42:01.198Z
- recorded_at_local: 2026-10-11T08:42:01+03:00 Europe/Helsinki
- event_time: 2026-10-11T05:38:24.036Z to 2026-10-11T05:38:41.838Z.
- Evidence: EXECUTION_VERIFIED.
- Input: «روغن موتور کاسترول 10W40 برای پژو 206 می‌خوام».
- Planner selected required product. Task Generator generated filters category=روغن موتور, brand=کاسترول, car=پژو 206.
- Product Query Builder produced query «روغن موتور 10W40 کاسترول پژو 206» and preserved all three filters.
- Product Lookup count=2: rank 1 Product_ID=1004 (روغن موتور 206 10W40, Castrol, Peugeot 206, Price=999999, Inventory=8); rank 2 Product_ID=1005 (Castrol 5W40 for Peugeot 206). Knowledge Builder succeeded; pinData empty.
- Verdict: PASS for normal direct product request after follow-up prompt changes. Product domain currently does not declare specification as a filter field, so 10W40 is represented in query/ranking, not made into an invented structured filter.
- No Sheet/Qdrant write, external send, or publish.

## 2026-10-11 — Retrieval baseline closure snapshot / safe cleanup
- recorded_at_utc: 2026-10-11T05:42:01.198Z
- recorded_at_local: 2026-10-11T08:42:01+03:00 Europe/Helsinki
- Evidence: LIVE_VERIFIED.
- Final live read-back: bale_crm 2 versionId=efec4d69-f164-47b9-a9f1-b6f878bbd367, updatedAt=2026-10-11T05:38:51.559Z, nodeCount=50, active=false, activeVersionId=null.
- TEMP Caller Test Trigger and TEMP Caller Test Input both disabled. TEMP input restored to «تعویض روغن موتور برای پژو 206».
- Final sanitized full-workflow backup: backups/bale_crm_2_retrieval_baseline_final_2026-10-11.json (commit e2b87e9e01aae6a3d775c59c11eabeb962fc3097). Backup omits executions/credentials and is not guaranteed one-click import.
- No production publication, no real Bale message, and no Google Sheets/Qdrant writes occurred during this latest set of tests.
- Readiness judgement: READY_FOR_NEXT_PHASE_PLANNING_WITH_LIMITATIONS, not a claim of universal/production-perfect retrieval. See RETRIEVAL_BASELINE.md acceptance matrix.


## 2026-10-11 — Cross-chat checkpoint/index protocol installed
- Recorded at UTC 2026-10-11T05:57:47.717Z; local 2026-10-11T08:57:47+03:00 Europe/Helsinki.
- No n8n workflow change was made for this documentation task.
- Added TEST_INDEX.md with 81 navigation entries: 79 execution IDs explicitly referenced in SESSION_LOG plus 2168/2169 from the previously documented 2168–2171 range. The retrospective sequence ends at T-081 → Execution 2215; next new logical test is T-082.
- This is not represented as the historical/original test numbering, because the previous logs did not consistently store a logical Test ID. From this point, a new test receives the next T-number, while retries of the same logical test keep that number and list all execution IDs.
- README, SESSION_COORDINATION, AI_RULES, RECORDING_PROTOCOL, CURRENT_STATE and NEXT_ACTION were aligned around one sequential checkpoint model without a manager. Full history remains readable whenever needed; the index is only a navigation aid.


## Deterministic retrieval aggregation contract v1.0.0 — 2026-10-11

- User request: finish a predictable output aggregation boundary before discussing/building the Answer System.
- Pre-change sanitized snapshot saved and read back: `backups/bale_crm_2_pre_aggregation_2026-10-11.json` (GitHub commit `e925d3dd0c7c6e143704e046832647de59bf9198`).
- Reworked `Knowledge Builder` in workflow `5JoiNHqrA5YFLnYS` to emit one versioned envelope: `request`, `business`, `customer`, `retrieval`, `knowledge`.
- `knowledge.<domain>` is the canonical record array; `retrieval.domains.<domain>` contains only metadata/status/tasks/search attempts/counts/errors. This removes duplicate record payloads from status structures and preserves the existing customer context under one stable object.
- Added explicit domain statuses: `not_requested`, `success`, `empty`, `error`, `missing_result`, `partial`, `unexpected_result`. Overall `retrieval.status`: `complete`, `partial`, `failed`, or `not_requested`; `required_retrieval_complete` is separate.
- Six Execute Workflow call nodes were set to continue on regular output after an error and emit a data item if the child returns none. The primary product error path was deliberately tested. The exact pre-change Product Lookup workflow ID was restored immediately after test.
- Initial combined test T-082 / Execution 2218 had correct domain arrays/status but exposed a diagnostics defect: same records were counted once from direct child output and again when mirrored via Merge. The signature logic was corrected so mirrored attempts/rows are not counted twice; Execution 2223 is the accepted rerun.
- T-082 / Execution 2223 PASS: query `برای پژو 206 روغن موتور کاسترول 10W40 می‌خوام و هزینه تعویض روغن رو هم بگو`; Planner required product + service. Product_ID 1004/1005, Service_ID 2001/2002. Both domains `success`; product/service `raw_result_count=2`; overall `retrieval.status=complete`; `required_retrieval_complete=true`; relation filter applied and did not erase service rows.
- T-083 / Execution 2228 PASS: request used `TEST-BRAND-987` and exact filters returned no product rows. Aggregator marked product `empty`, `result_count=0`, no issues, overall `complete`. This proves a valid empty lookup is distinct from error/missing.
- T-084 / Execution 2231 PASS: temporarily replaced Product Lookup child ID with a nonexistent UUID to induce a controlled node error. Call node emitted `error="Workflow does not exist."`; aggregator marked product `error`, overall `failed`, `required_retrieval_complete=false` and added `lookup_error`. Parent workflow execution itself ended `success` so diagnostics were readable. Original Product Lookup ID `=Sos2bwKzNFh1Bnoq` was restored.
- Cleanup read-back verified the current workflow is inactive/unpublished, 50 nodes, versionId `3283a019-01b6-4264-b67a-12f5823058ed`; TEMP Caller Test Trigger/Input both `disabled=true`; TEMP input restored to `تعویض روغن موتور برای پژو 206`; no execution remains running.
- Final sanitized snapshot saved and read back: `backups/bale_crm_2_retrieval_aggregation_v1_2026-10-11.json` (commit `69ef75196a57034b00c0198bb649a6130673884e`). Output contract documentation added at `RETRIEVAL_OUTPUT_CONTRACT.md` (commit `141d61d12e81fdfca0f64d0783d3c1dcbfff2039`).
- No Answer Agent, response-text aggregation, Bale send path, production publish, or writes to Google Sheets/Qdrant were performed. Existing non-blocking `Edit Fields` disconnected-node warning remains unchanged.
- Next step: discuss Answer System design with the user before adding any downstream response nodes.


## 2026-10-11 — Answer System design draft v0.1 and token/input boundaries
- recorded_at_utc: 2026-10-11T06:39:21.249Z
- recorded_at_local: 2026-10-11T09:39:21.249+03:00 Europe/Helsinki
- هدف: بر اساس گفتگوهای قبلی و خواستهٔ تازهٔ کاربر، اهداف محدود و قابل‌آزمون برای سیستم پاسخ‌گوی چندعامله تعیین شود و نقطهٔ ادامه در GitHub بماند.
- نوع شواهد: USER_PROVIDED + HISTORICAL + ACTION_TAKEN + INFERENCE.
- ورودی‌های مرجع: `RETRIEVAL_OUTPUT_CONTRACT.md` v1.0.0، `RETRIEVAL_BASELINE.md`، `CURRENT_STATE.md` و گفتگوهای تاریخی دربارهٔ generic بودن، context projection و رفتار پاسخ‌گو.
- اقدام: `ANSWER_SYSTEM_DESIGN.md` ساخته شد (draft v0.1). اهداف شامل پوشش تمام زیرسؤال‌ها، grounding در دادهٔ معتبر، تفکیک success/empty/error/missing/partial، احترام به تنظیمات کسب‌وکار، generic بودن، پاسخ طبیعی و ردگیری داخلی evidence، و جلوگیری از ادعاهای بی‌پشتوانه است.
- معماری پیشنهادی: context projection قطعی؛ Domain Answer Agent مشترک و مشروط بر دامنه‌های موردنیاز؛ Response Composer فقط برای پیام‌های چندبخشی/چنددامنه‌ای یا partial؛ validation قطعی با بازبینی LLM فقط در موارد پرریسک. از تکرار Planner و تجمیع مجدد دادهٔ خام پرهیز شود.
- Token/context history: Task Generator در سناریوی ثابت از 5403 به 4662 نویسه (−13.7% proxy) رسید؛ Product Query Builder prompt از 2233 به 1445 نویسه (−35.3% proxy) کوچک شد و Execution 2212 محصول هدف را رتبهٔ اول آورد. این‌ها token count واقعی نیستند. در پاسخ‌گو context مؤثر مانند recent turns برای «قیمتش؟» باید شرطی حفظ شود؛ full Customer Context نباید به‌طور پیش‌فرض به هر Agent داده شود.
- دامنهٔ deferشده: CRM واقعی تا آماده‌شدن دادهٔ واقعی؛ `technical_specs` برای آینده؛ SQL برای قابلیت‌های ساختاریافته در آینده. Qdrant semantic-only محدودیت‌های شناخته‌شده دارد که با exact filters مدیریت می‌شوند.
- تغییرات runtime: هیچ تغییر در n8n، Google Sheets، Qdrant، CRM، publish یا outbound انجام نشد. فایل مستندات و checkpointها به‌روز شدند.
- وضعیت: طراحی v0.1 آمادهٔ کار است؛ هنوز در n8n پیاده‌سازی نشده.
- قدم بعدی یگانه: live read-back و backup sanitized از workflow هدف؛ بعد فقط نود قطعی Build Answer Context در draft ساخته و با T-085 تست شود. قبل از موفقیت این گام Answer Agent/Composer اضافه نشود.


## 2026-10-11 — Answer System preflight read-back complete (before T-085)
- recorded_at_utc: 2026-10-11T06:41:18.869Z
- recorded_at_local: 2026-10-11T09:41:18.869+03:00 Europe/Helsinki
- نوع شواهد: LIVE_VERIFIED + HISTORICAL + ACTION_TAKEN.
- هدف: پیش از نخستین write پاسخ‌گو، نسخهٔ هدف و backup مرحلهٔ retrieval را تطبیق بده.
- LIVE_VERIFIED: `bale_crm 2`, workflow ID `5JoiNHqrA5YFLnYS`, live versionId `3283a019-01b6-4264-b67a-12f5823058ed`, updatedAt `2026-10-11T06:14:36.275Z`, nodeCount=50, active=false, activeVersionId=null.
- LIVE_VERIFIED: `Knowledge Builder` از نوع `n8n-nodes-base.code`, typeVersion=2 است و قرارداد `retrieval-aggregation/1.0.0` را تولید می‌کند؛ در نسخهٔ فعلی بعد از آن نود پاسخ‌گو وصل نیست.
- BACKUP_VERIFIED: `backups/bale_crm_2_retrieval_aggregation_v1_2026-10-11.json` از GitHub خوانده شد؛ metadata آن versionId همان نسخهٔ زنده و node_count=50 را نشان می‌دهد؛ blob SHA `369ac2ba484cfd5e69236b2c12af87d61311b4eb`. این بکاپ به‌عنوان pre-answer rollback point مناسب است؛ بعد از تغییر باید بکاپ جدید هم ساخته شود.
- No workflow, node, connection, Google Sheet, Qdrant point, CRM data, publish state or outbound channel was changed.
- وضعیت تست: T-085 هنوز اجرا نشده؛ هیچ execution جدیدی ساخته نشد.
- قدم بعدی: فقط نود Code قطعی `Build Answer Context` بعد از Knowledge Builder اضافه شود. ورودی آن یک envelope v1.0.0 است؛ خروجی compact، بدون تولید متن مشتری، statusهای retrieval را حفظ کند و knowledge را به دامنه‌های درخواست‌شده محدود کند. پیش از این آزمون Agent/Composer نساز.


## 2026-10-11 — CRM-aware Answer Multi-Agent scaffold added
User clarified that the answer system must personalize responses using CRM/customer state, adapt tone and length, track only important unresolved CRM questions, reuse answers already present in the current chat or memory, and keep surveys and proactive lifecycle follow-ups for another phase. User requested named Groq-connected Agent nodes first, then pause until dedicated credentials/tokens are ready.

Changed inactive `bale_crm 2` workflow:
- Live preflight version was `3283a019-01b6-4264-b67a-12f5823058ed`, 50 nodes, inactive/unpublished.
- Added `Build Answer Context`; parallel `Customer State & Style Analyst`, `CRM Question Prioritizer`, conditional `Product Evidence Analyst` and `Service Evidence Analyst`; `Merge Answer Analyses`; `Build Response Planning Context`; `Response Strategy Agent`; `Build Response Writer Context`; single `Response Writer Agent`; deterministic `Response Guard`.
- Added six named Groq Chat Model nodes using GPT-OSS-20B, Qwen 3.8 27B and GPT-OSS-120B model IDs. Model nodes are connected to their Agent's `ai_languageModel` port. No credentials assigned.
- All new node configurations passed `validate_node_config`; the workflow read-back shows versionId `40169ac5-1944-4d4c-8f02-ddc4f1e9da02`, 71 nodes, inactive, no active version and zero production triggers.
- No runtime execution, no workflow activation/publication, no outbound message, and no writes to customer Sheets/Qdrant/CRM.
- Product/Service evidence calls are conditional on their domain being requested. The guard validates schema/status/evidence IDs only; it is not an independent semantic fact checker.
- Snapshot: `backups/bale_crm_2_answer_agents_scaffold_2026-10-11.json`. This snapshot is sanitized and not guaranteed importable.
- Note: separate Groq API keys in the same org do not multiply the organization's TPM quota; this was checked against the current official Groq rate-limit/project docs. User was informed. Credentials are intentionally pending.
- Next: user configures credentials in n8n; then verify credentials/model access and run controlled tests. Survey and proactive follow-up remain a separate later phase.


## 2026-10-11 — recover main workflow and audit Indexer/Qdrant
User reported that the expected Answer System agents were not visible in `bale_crm 2`, and that Product Indexer triggers/connections needed review. Live read-back confirmed a genuine mismatch: the main workflow was version `21d4fad5-cafc-4f6d-81fc-8bc6dafe0634`, 49 nodes, no Answer Agents, old Knowledge Builder code (5,923 chars, no retrieval contract v1.0.0), and both TEMP caller nodes enabled. A sanitized pre-recovery snapshot was created at `backups/bale_crm_2_live_pre_recovery_49nodes_2026-10-11.json` (commit `ad4b66cd572971b054ebf3ea20c60f3e8b79fd96`).
The main draft was restored from the prior verified 71-node snapshot, including retrieval aggregation, the relation-filter enforcement node, six Agent nodes, six model nodes and answer-context/strategy/writer/guard nodes. Both TEMP test nodes are now disabled. Final read-back: version `c1b1416a-b68c-4009-bdf0-1848a0bf1102`, 71 nodes, inactive/unpublished, no send connection, 87 graph edges. All 21 new answer/model/guard node configurations passed validation. No execution; T-085 not run; no writes to business data.
Product Indexer review:
- Live reports active=true, draft version `03fdb420-b7e7-425f-a3ea-3256cfdb0a4c`, active version `38f32a65-5c5e-456c-b565-893d197fc7e6`, three webhook triggers. Four parameters differ between active and draft: Default Data Loader1, HTTP Qdrant1, Product Search Webhook, Service Search Webhook.
- Product Lookup subworkflow references `/webhook/product-search`; Service Lookup references `/webhook/service-search`. Both routes are therefore genuine dependencies, not test-only nodes. The legacy UUID webhook is not referenced by any accessible workflow, but may be an external ingestion endpoint, so it was not disabled.
- Added two Code validator nodes in the inactive Product Indexer draft to require `mode=search` on the product/service search endpoints and prevent those routes from taking the index path. Schema validation passed; no runtime test and no publish. The active Product Indexer version remains unchanged.
- Recorded production webhook execution includes a `tailscale-funnel-request` marker and webhook authentication is unset. Default Data Loader computes `mode = p.mode || p.operation || "index"`; therefore the unauthenticated search endpoints can be abused to reach the Qdrant upsert route unless protected. Draft guards help only after their version is explicitly published. Need add webhook authentication / suitable private routing and review external use of UUID ingest endpoint.
- The `HTTP Gemini` node has a hard-coded inline `x-goog-api-key` in live workflow config. User must revoke/rotate it; no key was reproduced in this log or snapshot. Configure a credential-based replacement.
- Qdrant calls use HTTP REST to `host.docker.internal:6333` with no API key header; this can work inside a trusted local network but network binding/firewall/auth/TLS need verification. Official refs: https://qdrant.tech/documentation/security/ ; https://ai.google.dev/gemini-api/docs/api-key
- Sanitized current Indexer snapshot saved to `backups/product_indexer_draft_search_guards_2026-10-11.json`.


## 2026-10-11 — T-085 Groq model selection and dedicated credential smoke tests
- recorded_at_utc: 2026-10-11T12:50:30Z.
- Evidence type: LIVE_VERIFIED + EXECUTION_VERIFIED + MODEL_COMPARISON_WITH_LIMITATIONS + USER_SCOPE.
- User said six dedicated Groq credential entries had been added, preferred GPT-OSS-120B and preferred not to use Qwen; user requested empirical testing and model selection. User also explicitly instructed not to change the Product Indexer's inline Gemini key and said Qdrant auth/network/TLS settings should not be changed. Those settings were left untouched.
- Main workflow read-back before updates: `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`, 71 nodes, inactive/unpublished. Six `setNodeCredential` operations succeeded, mapping the six dedicated credentials to the six matching model nodes. The two Qwen model nodes were changed to `openai/gpt-oss-120b` and renamed `Groq - CRM Questions [GPT-OSS-120B]` and `Groq - Response Strategy [GPT-OSS-120B]`.
- Final main-workflow read-back: versionId `990155a5-a9bd-495a-9122-b4c09ba9ab77`, 71 nodes, `active=false`, `activeVersionId=null`, `triggerCount=0`. Model-to-agent edges remained intact:
  - Customer State & Style Analyst → GPT-OSS-20B
  - CRM Question Prioritizer → GPT-OSS-120B
  - Product Evidence Analyst → GPT-OSS-120B
  - Service Evidence Analyst → GPT-OSS-20B
  - Response Strategy Agent → GPT-OSS-120B
  - Response Writer Agent → GPT-OSS-120B
- Created and schema-validated inactive/manual-only benchmark workflow `TEMP - Groq Model Benchmark (inactive)`, ID `vmGkabR135pTgfPi`. It uses synthetic Persian prompts for CRM prioritization, product evidence with null price/stock, and customer reply composition.
- Execution 2232: both GPT-OSS-20B and GPT-OSS-120B completed all three prompts. 20B produced useful CRM and customer-facing replies but wrapped the product-evidence JSON in Markdown fences. 120B returned clean structured product evidence but the final-response wording still risked implying stock availability from a catalog record. Qwen returned one CRM result, then failed on the second case with Groq 429: OTPM limit=1000, used=56, requested=1000 because the chain set maxTokensToSample=1000.
- Execution 2233 retried the benchmark after lowering maxTokensToSample to 250 for all models. Execution completed; Qwen returned all three cases and correctly marked price/stock unknown, but GPT-OSS outputs were truncated under that output ceiling. Hence the speed/quality results across 2232 and 2233 are not apples-to-apples and do not support a statistically robust ranking.
- Created and schema-validated inactive/manual-only credential test `TEMP - Groq Credential Smoke Test (inactive)`, ID `lTrzpy8mTuNLvcxP`. Applied six exact `setNodeCredential` operations using dedicated credential IDs. Execution 2234 completed successfully: all six credentials returned exactly `OK` using their associated models; no auth/API errors:
  - Customer State / GPT-OSS-20B — 2405 ms
  - Groq - CRM Questions / GPT-OSS-120B — 786 ms
  - Groq - Product Evidence / GPT-OSS-120B — 755 ms
  - Groq - Service Evidence / GPT-OSS-20B — 435 ms
  - Groq - Response Strategy / GPT-OSS-120B — 464 ms
  - Groq - Response Writer / GPT-OSS-120B — 679 ms
  These are single short smoke-test calls, not comparative model performance measures. Credentials remain secrets; no secret values logged.
- Decision adopted in inactive main draft: GPT-OSS-120B for CRM question prioritization, product evidence, response strategy and writing; GPT-OSS-20B for customer-state/style and service evidence. Rationale: user preference, reasoning role complexity, small qualitative smoke-test results and current official Groq catalog/pricing. Official catalog currently lists 20B around 1000 t/s at $0.075 input/$0.30 output per million tokens and 120B around 500 t/s at $0.15/$0.60; Qwen 3.8 27B is listed under Preview Models at $0.80/$4.00. Source checked 2026-10-11: https://console.groq.com/docs/models. This does not prove 120B is universally superior; the sample was too small and GPT-OSS output truncation affected execution 2233.
- Important T-086 acceptance point: ensure the final Answer Writer does not present a product catalog match as confirmed inventory when stock is unknown. The production writer prompt already includes a rule not to invent stock, but integrated behavior has not been tested.
- T-085 verdict: PASS WITH LIMITATIONS — dedicated credential connectivity verified; qualitative model smoke test recorded with rate-limit/output-ceiling limitations. Next new logical test is T-086, controlled draft-only integrated Answer System run with synthetic/mock data.
- Guardrails: main workflow remains inactive/unpublished; no outbound send path was connected, no real Bale message was sent and no Google Sheets/Qdrant/CRM writes occurred. Both temporary workflows remain inactive/manual-only. User-requested no-change scope for Gemini key and Qdrant security/configuration was respected.
- Sanitized checkpoint: `backups/bale_crm_2_groq_model_selection_2026-10-11.json` (created in the same session; no API key values).


## 2026-10-11 — T-085 expanded role-by-role GPT-OSS comparison (Execution 2248)
- recorded_at_utc: 2026-10-11T13:16:00Z.
- Evidence type: LIVE_VERIFIED + EXECUTION_VERIFIED + QUALITATIVE_MODEL_COMPARISON + USER_SCOPE.
- User provided six dedicated Groq credentials and asked to compare models, expressed preference for GPT-OSS-120B, and explicitly requested not to use Qwen. User instructed to leave Product Indexer's inline Gemini key unchanged and said Qdrant auth/network/TLS changes are not important to them; both areas left untouched.
- Main draft preflight: `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`, 71 nodes, inactive/unpublished, no active version, zero production triggers. Six role-specific credentials were assigned to the six corresponding model nodes.
- Created temporary manual-only workflow `TEMP Groq Model Benchmark 20B vs 120B`, ID `PKInWdGnIROlKiA9`, with six synthetic role tasks and both GPT-OSS-20B/120B per task. Each pair used identical task prompts and the dedicated credential corresponding to that role. No CRM, Sheet, Qdrant, or messaging node was included.
- Execution 2248 completed successfully: 12/12 Agent calls succeeded (six roles × two models). Outputs were machine-parseable JSON after stripping optional Markdown fences. Approximate Agent-node execution times (ms), for diagnostic only: 20B = Customer State 2609, CRM Question 1418, Product Evidence 1159, Service Evidence 1037, Strategy 1218, Writer 835; 120B = 1205, 1344, 1268, 1636, 1297, 1262 respectively. A single run does not establish a reliable latency winner.
- Qualitative observations:
  - Customer State: both correctly identified a price inquiry and left product identity unknown; 20B wrapped JSON in Markdown fences, 120B did not.
  - CRM Question Prioritizer: both proposed one relevant clarification.
  - Product Evidence: both returned empty candidates and null price/stock. 20B set limitations=null; 120B added a grounded limitation string.
  - Service Evidence: both retained the supplied complete-success status with zero candidates and correct zero coverage.
  - Response Strategy: both returned `unable_to_verify`; 120B explicitly retained both unresolved parts (price and stock), while 20B left unresolved_requests empty.
  - Response Writer: neither invented price or stock. 20B proposed external-shop/representative lookup, an extra offer not required by the strategy; 120B gave a narrower clarification about vehicle model/year.
- Decision: choose `openai/gpt-oss-120b` for all six Answer System roles based on this sample's structured-output consistency and task completeness; retain the caveat that one test run is qualitative, not a statistical benchmark. Updated Customer State model from 20B to 120B and renamed node to `Groq - Customer State [GPT-OSS-120B]`.
- Final main draft read-back: versionId `fe43a3e3-084c-4649-b9e1-ed3ac899e899`, 71 nodes, all six Answer System model nodes use 120B; workflow remains inactive/unpublished, no active version and no production triggers. Existing disconnected `Edit Fields` warning remains.
- The temporary benchmark workflow was archived after execution. The 6 named credentials worked on the role-specific benchmark calls; secrets are not included in the log. No workflow publish/activation, outbound message, or write to Sheets/Qdrant/CRM occurred.
- Sanitized report: `backups/groq_model_comparison_2026-10-11_execution-2248.json`. Next new logical test: T-086, controlled integrated Answer System test using synthetic/pinned external data. User's Gemini/Qdrant no-change preference remains in force.


## 2026-10-11 — T-086: Answer System integration test, model routing and grounding safeguards
- recorded_at_utc: 2026-10-11T13:20:30Z.
- Evidence type: LIVE_VERIFIED + EXECUTION_VERIFIED + USER_SCOPE.
- Main workflow live at end: `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`, versionId `0a629870-85a9-4a0c-931b-6a2e44b8c975`, 71 nodes, inactive/unpublished, activeVersionId=null, triggerCount=0.
- Current live read-back shows all six main Answer System model nodes using `openai/gpt-oss-120b`:
  - Customer State & Style Analyst
  - CRM Question Prioritizer
  - Product Evidence Analyst
  - Service Evidence Analyst
  - Response Strategy Agent
  - Response Writer Agent
  All six are still wired to their matching agents; Qwen is not used in the main draft.
- Prior supporting evidence retained from T-085:
  - Execution 2234 of temporary credential smoke workflow `lTrzpy8mTuNLvcxP`: each of the six dedicated credentials returned exactly `OK`; no API/auth error.
  - Execution 2248 on temporary role-by-role benchmark: all 12 calls (six roles × 20B/120B) succeeded; the tested 120B outputs were cleaner in state/strategy/final reply. This remains a qualitative one-pass comparison, not statistical evidence of universal superiority.
- T-086 controlled runtime runs (manual/draft-only with synthetic/test user ID 100001):
  - Execution 2235, service-only, final node `Response Guard`, success, 2026-10-11T12:54:43Z–12:55:34Z. Source retrieval returned two Peugeot 206 oil-change service records (5W30 and 10W40; price 250000 each; duration 30 minutes; source Availability=موجود). Writer added unsupported claims that both had high quality and 5W30 was generally recommended. This was a real failure in grounding, so the draft prompts/guard were tightened.
  - Execution 2238, mixed product+service, final node `Response Guard`, success, 2026-10-11T13:01:50Z–13:02:45Z. Product Lookup returned Product_ID=1016 (battery 55Ah, price 3200000, Inventory=5) and Service Lookup returned records 2001/2002. All answer agents ran. Writer invented `ریال` as price unit, and a deferred question was presented as current. Service Evidence also marked a complete 2/2 retrieval as `partial` incorrectly.
  - Fixes then applied: Service Evidence prompt mirrors upstream status/coverage and cannot downgrade complete, included rows to partial; Response Strategy may ask only the CRM analyzer's exact `ask_now` question and not a deferred candidate; writer context is deterministic about which question is passed and suppresses sales intensity when a complaint is open; Response Writer prompt forbids currency guesses, unsupported quality comparisons/grade recommendations, and questions not explicitly authorized by `ask_now`; deterministic Response Guard strips/flags unsupported quality/question/currency wording and validates evidence IDs.
  - Execution 2249, service-only after prompt/context fixes, final node `Response Guard`, success, 2026-10-11T13:15:51Z–13:16:52Z. Service Evidence returned `success`, count 2/included 2/truncated false. Writer omitted the unsupported grade recommendation and did not invent a currency; it used the exact active ask-now question about the earlier oil dissatisfaction.
  - Execution 2252, mixed product+service after final changes, final node `Response Guard`, success, 2026-10-11T13:18:14Z–13:19:06Z. Both required retrieval domains were complete. Product evidence contained record 1016 with Price=3200000, Inventory=5, Brand=سپاهان, Car=پژو 206; service evidence included records 2001/2002 with Price=250000, Duration=30 دقیقه, Availability=موجود, specifications 5W30/10W40. All active Answer Agents ran. Writer covered price/inventory and service costs, kept the unit unspecified, and asked the currently approved question. Guard marked `answer_status=partial`, `guard.status=review_required`, diagnostic `currency_unit_unspecified_in_source`. That is intentional: the source/config has a numeric price but no currency unit, so neither تومان nor ریال can be inferred.
- Node-config validation after changes: `Service Evidence Analyst`, `Response Strategy Agent`, `Build Response Writer Context`, `Response Writer Agent`, and `Response Guard` all passed schema validation. The final runtime execution 2252 further verifies the main changed path executes.
- Cleanup read-back: `TEMP Caller Test Trigger` and `TEMP Caller Test Input` both `disabled=true`; the test input code is restored to `تعویض روغن موتور برای پژو 206`; current workflow remains inactive/unpublished with no production trigger. `Response Guard` has no outgoing main connection. Existing warning: disconnected `Edit Fields`.
- Data/operations: no Sheet/Qdrant/CRM writes, no outbound message, no workflow publish/activation. The workflow read and queried the `Bale_CRM_Test` source and read-only Product/Service Lookup paths only. User instructed that the inline Gemini key and Qdrant security settings not be changed; both were left untouched.
- Sanitized snapshots:
  - `backups/bale_crm_2_groq_routing_pre_T086_2026-10-11.json` — pre-integration.
  - `backups/bale_crm_2_t086_pre_fixes_2026-10-11.json` — first pre-fix draft.
  - `backups/bale_crm_2_t086_after_evidence_fix_2026-10-11.json` — intermediate fix state.
  - `backups/bale_crm_2_t086_final_2026-10-11.json` — final sanitized snapshot, versionId `0a629870-85a9-4a0c-931b-6a2e44b8c975`.
  - `backups/bale_crm_2_groq_model_selection_2026-10-11.json` — benchmark and integration summary.
- Verdict: **T-086 PASS WITH LIMITATIONS**. The main multi-agent answer path executes, both domains are covered and evidence is attached. Price-bearing replies remain partial/review-required until a canonical currency unit is provided by the business owner and reflected in source/config. Next test T-087 should resolve that setting and cover `ask_now=null`, absent stock, and empty/error/partial retrieval.


## 2026-10-11 — T-087 Answer System edge-case validation and cleanup
- recorded_at_utc: 2026-10-11T14:07:30Z.
- Evidence type: LIVE_VERIFIED + EXECUTION_VERIFIED + SYNTHETIC_TESTS + USER_SCOPE.
- The latest saved starting point was T-086 complete, with canonical currency unit unresolved. Main target `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`, was read live inactive/unpublished, 71 nodes before temporary test wiring, no production triggers.
- Saved pre-T-087 sanitized live backup: `backups/bale_crm_2_pre_T087_live_2026-10-11.json`. During T-087, test-only `T087 Synthetic Trigger` and `T087 Synthetic Envelope` fed synthetic `retrieval-aggregation/1.0.0` payloads into `Build Answer Context` downstream. Preflight graph traversal found no Google Sheets, Qdrant, HTTP, Execute Workflow, CRM or send nodes reachable from the temporary trigger. `Response Guard` remained disconnected.
- Early executions:
  - 2266 — product-only with numeric prices, Inventory null/absent, no source quality information. It correctly did not invent stock or quality; currency remained unknown.
  - 2268 — partial service retrieval with missing Price/Availability. It exposed unsupported “service is available” wording.
  - 2269 — same service case during intermediate question normalization/availability guard fixes.
  - 2270 — empty product result before explicit empty status disclosure.
  - 2272 — product error before CRM question policy fix, where the CRM agent unnecessarily asked about store/location.
- Accepted/finalized runs after fixes:
  - 2275 — product lookup error. CRM returned `ask_now=null` and deferred a store question. Writer did not ask it; Guard added explicit error disclosure and marked the output `review_required`.
  - 2276 — two products with source Price values, Inventory null/absent, quality evidence missing and a deferred CRM question. Both price values were displayed without inventing a currency unit; stock stayed unknown; no quality ranking; Guard recorded unresolved `price_currency_unit`, `inventory`, and the strategy’s `quality_comparison`; output was partial/review-required.
  - 2277 — service-only partial retrieval with no Price or Availability source fields. Writer generated positive “available” wording, which Guard removed. Guard kept Price/booking unresolved, added partial-retrieval disclosure and `review_required`. No booking logistics question remained in the final writer context.
  - 2278 — explicit source `Inventory: 0`. Writer correctly said zero/out-of-stock; Guard passed without an unsupported positive stock claim.
  - 2279 — `missing_result`. The response disclosed that no reliable result had been received; guard diagnostics identified the required retrieval as incomplete.
  - 2280 — `empty`. The response stated no matching product record was found and that this is not proof of out-of-stock; with `ask_now=null`, deferred vehicle-year question was not asked.
  - 2281 — final regression after the last Response Guard change. Successful through Response Guard. Confirmed non-duplicated diagnostics, no invented currency, missing/null stock retained unresolved, unsupported quality comparison not asserted, no question asked when `ask_now=null`.
- Code changes in inactive draft:
  - `Build Response Planning Context` normalizes legacy CRM string `ask_now` to the canonical object shape.
  - `Build Response Writer Context` suppresses booking date/time questions unless source service evidence contains an explicit positive Availability field.
  - CRM Question Prioritizer prompt now strictly permits `ask_now=null` or an object with `field_key` and `question_text`; lookup failure alone cannot trigger a store/location question.
  - Response Guard now removes unsupported affirmative service availability claims, records missing requested Price/Inventory/Availability as unresolved, marks numeric price values without source currency for review, makes no affirmative stock claim without positive source quantity, distinguishes `empty`/`error`/`partial`/`missing_result`, and deduplicates diagnostics. Final code validated; final runtime execution 2281 passed.
- Cleanup: removed both T-087 synthetic nodes and both connections. Final live read-back: versionId `40a6c881-8b3f-4cf2-9603-48fe1de6950e`, 71 nodes, `active=false`, `activeVersionId=null`, `triggerCount=0`, no `T087 Synthetic` nodes, TEMP caller nodes disabled, no Response Guard outgoing connection, six Answer System model nodes all on GPT-OSS-120B. Existing disconnected `Edit Fields` warning remains.
- No workflow publish/activation, outbound Bale message, or Google Sheets/Qdrant/CRM write occurred. Product Indexer inline Gemini key and Qdrant auth/network/TLS settings were not changed.
- Sanitized pre-cleanup after-fix backup: `backups/bale_crm_2_t087_after_fixes_pre_cleanup_2026-10-11.json`. Final live draft backup refreshed at `backups/bale_crm_2_t087_final_2026-10-11.json`. Complete structured scenario record: `backups/bale_crm_2_t087_edge_cases_2026-10-11.json`.
- T-087 verdict: **PASS WITH LIMITATIONS — edge-case behavior verified in synthetic tests; canonical currency remains a user/business-owner decision.** Do not infer Toman/Rial. Next action is to ask the user which currency unit applies to product and service prices. Once confirmed, inspect the source configuration, choose business-level vs per-record currency metadata and do not write a Sheet until the exact target is clear.


## 2026-10-11 — T-088: currency propagation for the A001 pilot business
- recorded_at_utc: 2026-10-11T15:42:38.699Z.
- Scope: user confirmed “فعلاً واحد را تومان در نظر بگیر.” The change was implemented in the inactive main workflow only; the Google Sheet was not edited because the exact target column/row write was not separately authorized.
- Pre-change sanitized snapshot: `backups/bale_crm_2_pre_t088_currency_2026-10-11.json`.
- Main workflow before changes: `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`, 71 nodes, inactive/unpublished, no production triggers. Workflow remained inactive during the work.
- Configuration strategy: `Build Business Profile` prefers a future/explicit `row.price_currency_unit` value. As a temporary pilot override, only business_id `A001` defaults to `تومان`; other business IDs remain unconfigured rather than inheriting an unsafe global default.
- Implemented deterministic propagation: `Build Business Profile` → `Knowledge Builder` (stable retrieval envelope retains the business setting) → `Build Answer Context` → `Build Response Planning Context` → `Build Response Writer Context` → `Response Guard`. The writer prompt now treats configured currency as authoritative, and Guard normalizes exact source Price values to the configured unit without changing numeric amounts.
- Initial end-to-end test Execution 2282 ran the mixed product + service case and returned n8n status success, but acceptance **failed**: currency was missing from Response Writer Context and a separate Guard check still marked the unit unresolved. This was recorded as a defect, not a pass.
- Added the missing `price_currency_unit` projection in Build Response Planning Context and updated the second Response Guard currency source check. Code-node syntax compilation and node-schema validation passed for all modified Code nodes. Workflow update produced only the pre-existing disconnected `Edit Fields` warnings.
- Retest Execution 2287: live profile and live product/service lookup path; user message was “برای پژو 206 باتری می‌خوام؛ قیمت و موجودی مدل P-206-55 رو بگو و هزینه تعویض روغن موتور رو هم بگو”. Source data returned Product_ID 1016, “باتری 55 آمپر”, Price=3200000, Inventory=5; Service_IDs 2001/2002, Price=250000, Specification 5W30/10W40, Duration 30 minutes, and Availability=موجود.
- Execution 2287 passed currency assertions: `price_currency_unit=تومان` was present in Business Profile, Knowledge Builder, Answer Context, Response Planning Context and Response Writer Context. Final prices were `3,200,000 تومان` and `250,000 تومان`; no currency-unresolved diagnostic or currency-related unresolved request remained; Response Guard status `passed`.
- Final answer status was `clarification_required` because CRM Question Prioritizer approved a single question about a previous oil-quality complaint. The output did not promote deferred battery preference/budget questions.
- Separate catalog limitation: source record 1016 did not contain the exact code `P-206-55`; the response supplied the matching 55Ah catalog record but clearly disclosed that the exact model code was not verified. Currency formatting success must not be mistaken for exact product-model coverage.
- Cleanup: temporary caller test trigger/input were disabled and the input restored. Final live read-back: versionId `c68f8bff-dcc9-42b4-a5cf-957eab3939ec`, 71 nodes, inactive/unpublished, no production triggers, Response Guard disconnected.
- Operations: no Google Sheets, Qdrant or CRM writes; no outbound message; no workflow publication or activation. Product Indexer's inline Gemini key and Qdrant auth/network/TLS settings unchanged.
- Final sanitized snapshot: `backups/bale_crm_2_t088_currency_final_2026-10-11.json`. Structured report: `backups/bale_crm_2_t088_currency_test_2026-10-11.json`.
- Verdict: **T-088 PASS WITH LIMITATIONS for the currency path**. Next: T-089 live single-domain product-only and service-only acceptance tests.


## 2026-10-11 — T-089/T-090: single-domain acceptance and generic filter-key normalization
- recorded_at_utc: 2026-10-11T15:56:38.622Z.
- Live target: bale_crm 2, ID 5JoiNHqrA5YFLnYS. Final read-back after cleanup: versionId 01b2ab6a-0967-45e1-a712-7fa63cdce5f6, 71 nodes, inactive/unpublished, no production triggers. TEMP caller nodes disabled, input restored, Response Guard disconnected.
- T-089 product-only Execution 2292: source result Product_ID 1016, name “باتری 55 آمپر”, Car=پژو 206, Price=3200000, Inventory=5. Final answer: 3,200,000 تومان, stock 5. Answer status complete; Response Guard passed.
- T-089 service-only Execution 2295: answer was correct on the customer-facing surface (250,000 تومان / 30 minutes) and Guard passed, but raw Service Lookup returned five records across Peugeot 206, 207, 405 and Samand. This was not counted as an exact-filter pass.
- Execution 2298 repeated the service case after fixing the evidence ledger to include source Availability when availability wording is grounded. Availability was included in the evidence fields, but raw service lookup still returned the same five cross-vehicle records; the filter-loss issue remained.
- Root cause evidence from Execution 2298:
  - Task Generator Agent returned Category, Car, Related_Product (mixed/title case), values otherwise correct.
  - Enforce Configured Relation Filters added lowercase relation-derived aliases but did not canonicalize existing keys.
  - Build Final Tasks checks keys against configured aliases case-sensitively and removed the title-case keys, including Car.
  - Agent 2: Service Query Builder copies approved filters and does not infer filters on its own; with Car dropped upstream, Service Lookup returned IDs 2001–2005.
- T-090 fix: added config-driven, case-insensitive filter-key normalization to the existing Enforce Configured Relation Filters Code node. It maps key casing to exact configured aliases and throws if alias-equivalent keys conflict in value. The change is not hard-coded to auto services or a particular vehicle.
- T-090 Execution 2301 passed after this change. Service task filters after normalization were category=تعویض و سرویس, car=پژو 206, and related_product=روغن موتور. Call Service Lookup returned count=2, IDs 2001/2002, both Car=پژو 206. Final answer was 250000 تومان, duration 30 minutes and types 5W30/10W40 available. Guard=passed; evidence fields include Availability.
- Currency setting on the business envelope remained price_currency_unit=تومان through Profile, Knowledge Builder, Answer Context, Planning Context, Writer Context and Guard; no currency-unresolved diagnostics on passed cases.
- Separate catalog evidence issue remains: Product_ID 1016 is a 55Ah battery record and does not include exact code P-206-55. The mixed test's answer disclosed that the exact code was not verified. Do not infer a mapping.
- Backups: backups/bale_crm_2_pre_t090_filter_normalization_2026-10-11.json and backups/bale_crm_2_t090_filter_normalization_final_2026-10-11.json. Structured report: backups/bale_crm_2_t089_t090_acceptance_2026-10-11.json.
- No Google Sheets/Qdrant/CRM write, outbound message, workflow publication or activation occurred. Product Indexer inline Gemini key and Qdrant auth/network/TLS settings unchanged.
- Verdict: T-089 product-only PASS; T-089 service-only PASS WITH LIMITATIONS; T-090 configured filter alias normalization PASS on the live Peugeot 206 service case. Next: T-091 trace the exact product code P-206-55 through the read-only source, indexer metadata and lookup output.


## 2026-10-11 — T-091 through T-094: live product-source audit, exact identifier Guard and mixed regression
- recorded_at_utc: 2026-10-11T16:29:00.090Z.
- T-091 live source read: temporary manual-only helper workflow TEMP T-091 Product Source Read (read-only), ID H8v6hoN8eLB46Z27, ran as execution 2304 and was archived after the read. It returned 20 rows from spreadsheet Bale_CRM_Test, tab product. Header keys: Product_ID, Name, Category, Price, Inventory, Brand, Car, Description. Row 1016: name “باتری 55 آمپر”, Price=3200000, Inventory=5, Brand=سپاهان, Car=پژو 206, Description=“باتری 55 آمپر مناسب پژو 206”.
- Source schema conclusion: no SKU/Product_Code/Model_Code field exists in the current Product sheet. Active Product Indexer workflow ID HWl3w4iMas70Owsq, active version 38f32a65-5c5e-456c-b565-893d197fc7e6, explicitly maps Product_ID, Name, Category, Price, Inventory, Description, Brand, Car. The exact code P-206-55 was preserved in query execution 2287; retrieval returned ID 1016 semantically, not by exact identifier.
- T-091 probes cleaned up: helper workflow archived; TEMP Read Product 1016 and TEMP T091 Source Read Trigger nodes removed from main draft; caller test nodes disabled/restored.
- T-092 Response Guard now detects code-like IDs after explicit code/model/SKU cues. If absent from retrieved source, it sets answer_status=partial, adds unresolved product_identifier, sets clarification_required and guard review_required, rewrites unsupported exact-match phrasing to source-grounded record facts, adds clear disclosure and downgrades matching CRM memory candidate from confirmed to mentioned.
- T-092 retest history: execution 2305 failed to detect three-part P-206-55; 2308 detected missing ID but still left a contradictory positive claim; 2311 fixed duplicate disclosure/memory status but still retained the positive claim; execution 2314 passed after replacing the unsupported exact-match clause with source-grounded details.
- T-093 Execution 2317 PASS: standard no-code product query returned Product_ID 1016, price 3,200,000 Toman and inventory 5, complete answer, no unresolved request, Guard passed.
- T-094 Execution 2321 PASS: mixed product+service request returned product 1016 for Peugeot 206 and services 2002/2001 only for Peugeot 206. Output used prices 3,200,000 Toman and 250,000 Toman, duration 30 minutes and source-backed availability/specifications 10W40/5W30. Answer complete; Guard passed; both domain evidence entries were present.
- Generic currency and filter fixes remain: A001 temporarily defaults to Toman unless explicit row.price_currency_unit is available; configured alias normalization preserves car=پژو 206 despite key casing variations.
- Final live workflow after cleanup: versionId ae943831-65da-4f32-b73a-312554b8c61c, 71 nodes, inactive/unpublished, activeVersionId=null, zero production triggers; caller test nodes disabled/input restored; temporary source probe nodes removed/archived; Response Guard has no outgoing connection. No workflow publication, messages, Sheets/Qdrant/CRM writes. Product Indexer inline Gemini key and Qdrant auth/network/TLS unchanged.
- Snapshot: backups/bale_crm_2_t093_identifier_guard_final_2026-10-11.json. Structured report: backups/bale_crm_2_t091_t094_source_and_guard_acceptance_2026-10-11.json.
- Verdict: T-091 source/schema gap confirmed; T-092 safe exact-code disclosure PASS WITH LIMITATIONS; T-093 PASS; T-094 PASS.
- Next: T-095 audit role-specific Answer System input projections and character counts using execution 2321. Character count is a proxy, not exact token usage.


## 2026-10-11 — T-091 exact-code guard regression (Execution 2326)
- recorded_at_utc: 2026-10-11T16:31:38.474Z.
- recorded_at_local: 2026-10-11T19:31:38.474+03:00 Europe/Helsinki.
- Goal: verify that an exact requested product code is not attributed to a semantically similar result without source evidence.
- Evidence type: LIVE_VERIFIED + EXECUTION_VERIFIED + INFERENCE + NOT_TESTED.
- Workflow: `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`; pre-change versionId `b21bdd75-f000-40ba-b47b-4cdbfdfee302`, 71 nodes, inactive/unpublished, no production triggers. Snapshot: `backups/bale_crm_2_t091_pre_guard_dedup_2026-10-11.json`.
- Test ID: T-091. Execution: 2326; event_time `2026-10-11T16:28:20.177Z` to `2026-10-11T16:29:04.729Z`.
- Input: `برای پژو 206 باتری می‌خوام؛ قیمت و موجودی مدل P-206-55 رو بگو`.
- Expected: If exact code is absent from retrieved evidence, do not claim P-206-55 is confirmed for the returned record; show a separate catalog candidate and mark partial/review_required.
- Actual: Product Query Builder used `battery model P-206-55 for Peugeot 206 price and inventory`; Product Lookup returned exactly one item, Product_ID=1016: Name=`باتری 55 آمپر`, Category=`باتری`, Price=3200000, Inventory=5, Brand=`سپاهان`, Car=`پژو 206`, Description=`باتری 55 آمپر مناسب پژو 206`. No P-206-55 field was present.
- Guard output: replaced the claim-bearing clause with a grounded catalog-candidate sentence; appended that exact code P-206-55 was not found; `answer_status=partial`, `guard.status=review_required`, diagnostic `requested_product_identifier_not_found`. It did not assert that record 1016 was confirmed as code P-206-55.
- Result: **PARTIAL PASS** — the core grounding safeguard worked on this run, but it duplicated the price and inventory because the candidate sentence and remaining answer repeated the same facts. Targeted dedup correction is the next action.
- Source-row limitation: Product Indexer active version `38f32a65-5c5e-456c-b565-893d197fc7e6`, draft version `03fdb420-b7e7-425f-a3ea-3256cfdb0a4c`; the source Google Sheets read node is disabled. Default Data Loader explicitly constructs output only from Product_ID/Name/Category/Price/Inventory/Brand/Car/Description, so a code column may be dropped if present. Direct source row 1016 was not successfully read in this session; absence at source is **not proven**.
- Other evidence: Execution 2310 real product-search response confirmed Qdrant returned point 1016 without any exact code field. Execution 2311 was the earlier failing wording (unsupported attribution plus disclaimer). Execution 2321 passed a separate normal battery + oil-change case (Price=3,200,000 تومان, Inventory=5; service IDs 2001/2002 at 250,000 تومان, 30 minutes); it does not prove exact-code matching.
- Changes in this substep: no production publish/activation, no message send, no Google Sheets/Qdrant/CRM data write. Response Guard remained disconnected from sending.
- Next: adjust only the Response Guard candidate detail composition; retest exact code with same input; then perform a safely isolated read-only source-row audit and map a code only if the source proves it exists.


## 2026-10-11 — T-092 final exact-code output regression and Guard cleanup
- recorded_at_utc: 2026-10-11T16:52:05.585Z.
- recorded_at_local: 2026-10-11T19:52:05.585+03:00 Europe/Helsinki.
- Objective: ensure a semantic match is not represented as an exact product-code match, and ensure price/stock facts are shown once without losing the greeting.
- Evidence type: LIVE_VERIFIED + EXECUTION_VERIFIED + USER_SCOPE.
- Current final workflow: `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`, versionId `629926f7-2822-44bf-8270-9d2f4c8b0730`, 71 nodes, inactive/unpublished, activeVersionId=null, triggerCount=0.
- Source audit from actual read-only Execution 2304 (helper workflow H8v6hoN8eLB46Z27, later archived): 20 product rows and fields Product_ID, Name, Category, Price, Inventory, Brand, Car, Description. Row 1016 is “باتری 55 آمپر”, Category=باتری, Price=3200000, Inventory=5, Brand=سپاهان, Car=پژو 206, Description=“باتری 55 آمپر مناسب پژو 206”. The source schema has no SKU/Product_Code/Model_Code field.
- T-092 iterations retained for audit: Execution 2326 exposed duplicate price/stock; 2329 removed duplication but had adjacent greeting spacing; 2343 separated the text but dropped the greeting; **Execution 2346 is the accepted final retest** after both fixes. Actual final behavior: greeting is preserved; Product_ID 1016 is clearly labeled as a similar catalog record; price 3,200,000 تومان and inventory 5 appear once; final sentence says exact code P-206-55 was not found in retrieved product records and the information cannot be confirmed for that exact code. Status `partial`, unresolved `product_identifier`, diagnostic `requested_product_identifier_not_found`, Guard `review_required`. No unsupported exact mapping and no duplicate price/stock.
- Mixed regression executions 2330 and 2337: normal product+service request passed; Product_ID 1016 and Service_IDs 2001/2002 were all for Peugeot 206; product price=3,200,000 تومان, inventory=5, service price=250,000 تومان, duration=30 minutes, source-backed service availability/specifications. Guard=passed.
- Final cleanup after Execution 2346: TEMP Caller Test Input restored to `تعویض روغن موتور برای پژو 206`; TEMP Caller Test Trigger/Input both disabled; source probe nodes removed; helper source-reader archived; Response Guard outgoing connection remains absent. Read-back versionId `629926f7-2822-44bf-8270-9d2f4c8b0730`, 71 nodes, inactive/unpublished, zero production triggers; no executions running.
- Backups: `backups/bale_crm_2_t091_t094_source_and_guard_acceptance_2026-10-11.json`, `backups/bale_crm_2_t091_pre_guard_dedup_2026-10-11.json`, `backups/bale_crm_2_t091_pre_guard_greeting_2026-10-11.json`, `backups/bale_crm_2_t091_pre_final_identifier_retest_2026-10-11.json`, `backups/bale_crm_2_t091_final_pre_cleanup_2026-10-11.json`.
- Operational safety: no workflow publication/activation, no outbound messages, no Google Sheets/Qdrant/CRM writes, and no changes to Product Indexer's inline Gemini key or Qdrant auth/network/TLS.
- Conclusion: exact identifier must remain unresolved because source has no authoritative mapping. End-to-end exact-code filtering requires an owner-approved real code field in source and index payload; do not infer a mapping. Next task: T-095 audit six Answer System agent inputs and character-count proxies from Execution 2321.


## 2026-10-11 — T-095 role-specific Answer System input-projection audit (in progress)
- recorded_at_utc: 2026-10-11T17:27:17.195Z.
- recorded_at_local: 2026-10-11T20:27:17.195+03:00 Europe/Helsinki.
- Evidence type: LIVE_VERIFIED + EXECUTION_VERIFIED + INFERENCE + BLOCKED.
- Baseline workflow read-back before the uncertain single-field write: `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`, versionId `629926f7-2822-44bf-8270-9d2f4c8b0730`, 71 nodes, inactive/unpublished, activeVersionId=null, triggerCount=0. TEMP Caller Test Trigger/Input disabled, input restored; Response Guard disconnected.
- Baseline execution 2321: success, started 2026-10-11T16:23:21.353Z, stopped 2026-10-11T16:25:09.089Z. All six role agents and Response Guard succeeded. This is pre-existing T-094 evidence reused as baseline, not a new T-095 test.
- Read-only measurement: `Build Answer Context`=7,282 characters; `Build Response Planning Context`=5,848; `Build Response Writer Context`=6,511. Agent user-input/system-prompt character-count proxies: Customer State 3,860/1,282 (combined 5,142); CRM Questions 4,139/1,957 (combined 6,096); Product Evidence 2,051/2,497 (combined 4,548); Service Evidence 1,965/2,863 (combined 4,828); Response Strategy 5,949/2,175 (combined 8,124); Response Writer 6,632/4,327 (combined 10,959). These are character-count proxies, not actual model token usage.
- Finding: Product Evidence Analyst and Service Evidence Analyst serialize the full request object. On mixed requests, each agent therefore receives the other domain's task detail in addition to the original customer message. Other inspected projections were purpose-built; no safe second change was evidenced in this audit. Preserve retrieval status/coverage, evidence IDs/fields, business A001 `price_currency_unit=تومان`, active-case/open-question context and approved CRM `ask_now`.
- Proposed one-variable change: narrow only `Product Evidence Analyst.parameters.text` CURRENT REQUEST projection to request message, requested_domains and product-domain tasks (domain, task_role, task_type, mission, filters), while leaving product status, records, customer priorities/facts and system prompt unchanged.
- Pre-change sanitized snapshot committed at `backups/bale_crm_2_t095_pre_product_evidence_projection_2026-10-11.json`, commit `6e0c69d693a710f6bb7849ce26e12b62ec8658da`; audit report at `backups/bale_crm_2_t095_projection_audit_2026-10-11.json`, commit `7c66934c5173a82d824daf84adb74b82f5c14e9f`.
- Attempted n8n operation: one `updateNodeParameters` call on Product Evidence Analyst was submitted, but the Code Mode call timed out before returning config validation, update acknowledgment or read-back. Subsequent n8n reads (`get_workflow_details`, `search_workflows`) returned connection errors. Therefore the write outcome and post-attempt versionId are **unconfirmed**. No post-attempt execution/test was started, no workflow publication/activation occurred, no messages or business-data writes occurred.
- Current classification: **T-095 IN PROGRESS / BLOCKED_PENDING_LIVE_READBACK**. Do not declare the prompt changed or unchanged based on the timeout. Immediate step is a fresh read of current live version and Product Evidence Analyst prompt. Compare with snapshot; only if unchanged, validate and apply the single update; if already changed, verify it before continuing. Then run one mixed-domain regression and check retrieval coverage/status, evidence IDs, Toman currency, CRM question/deferred-question semantics and Guard behavior.
- Product code issue remains closed within its source limit: source sheet lacks a code column; never infer P-206-55 -> Product_ID 1016. Keep the main workflow inactive/unpublished, Response Guard disconnected, and do not alter Product Indexer's inline Gemini key or Qdrant auth/network/TLS.

## 2026-10-11 — T-095 projection saved; controlled execution remains unresolved

### Workflow change
- Live read-back first confirmed the pre-change version 629926f7-2822-44bf-8270-9d2f4c8b0730 still had the original full-request projection in Product Evidence Analyst; the earlier timed-out write had not committed.
- The proposed product-only CURRENT REQUEST projection passed validate_node_config after the existing Groq model subnode was supplied.
- Applied one updateNodeParameters operation to Product Evidence Analyst. Read-back verified new workflow version 21cfd1c6-860d-4ac0-96d6-b5cf755b294d, with only the Product Evidence Analyst text projection changed. Workflow remained inactive/unpublished; Response Guard remained disconnected.

### Controlled mixed-domain regression setup and current blocker
- Temporarily enabled TEMP Caller Test Trigger and TEMP Caller Test Input; configured User_ID=100001, User_Profile=gholi, and request: “برای پژو 206 باتری 55 آمپر می‌خوام؛ قیمت و موجودیش رو بگو و هزینه تعویض روغن موتور برای همین خودرو چقدره؟”
- Read-back verified temporary setup in workflow version 0d5742f3-e18f-424d-9607-ba18913ae45c. Workflow active=false and activeVersionId=null.
- Started manual execution 2349 at 2026-10-11T17:42:36.316Z.
- Repeated get_execution calls for execution 2349, get_workflow_details, and an attempted restore update all failed with n8n MCP connection errors. Therefore execution status and current live workflow state after setup are unknown; no test pass/fail verdict is assigned.
- Do not launch a duplicate. Immediate priority is reconnect, read execution 2349 and the live workflow, restore TEMP Caller Test Trigger and TEMP Caller Test Input to disabled=true, restore original TEMP input code for the service-only test message, and read back the restoration. Do not publish/activate or perform CRM/Google Sheets/Qdrant writes.

### GitHub checkpoint updates
- Updated SESSION_COORDINATION.md, NEXT_ACTION.md, CURRENT_STATE.md, and TEST_INDEX.md with the unresolved status so the next session starts with restoration and execution read-back.
- Checkpoint update time: 2026-10-11T17:44:34.639Z UTC.


## 2026-10-11 — T-095 regression blocked by upstream connection failures

- recorded_at_utc: 2026-10-11T18:38:02.892Z
- recorded_at_local: 2026-10-11T20:38:02.892+02:00 Europe/Berlin
- هدف: اجرای یک رگرسیون کنترل‌شده برای تغییر projection ورودی Product Evidence Analyst در درخواست ترکیبی محصول + خدمت.
- نوع شواهد: LIVE_VERIFIED / EXECUTION_VERIFIED / BLOCKED
- Workflow name / ID: `bale_crm 2` / `5JoiNHqrA5YFLnYS`
- workflow versionId و updatedAt (اگر مرتبط است): latest live version after restore `9e1a96dd-7c17-4ccf-8f6b-9ebfa791ff09`; workflow inactive/unpublished, `activeVersionId=null`, `triggerCount=0`.
- Test ID در TEST_INDEX.md: T-095 (both attempts are the same logical test; no new Test ID).
- execution ID و event_time (اگر وجود دارد؛ امکان چند execution برای یک Test ID):
  - Execution 2349: `2026-10-11T17:42:36.316Z`–`2026-10-11T17:43:58.834Z`, status `error`.
  - Execution 2354: `2026-10-11T18:36:00.819Z`–`2026-10-11T18:36:28.842Z`, status `error`.
- ورودی دقیق: `User_ID=100001`, `User_Profile=gholi`, `User_Message=برای پژو 206 باتری 55 آمپر می‌خوام؛ قیمت و موجودیش رو بگو و هزینه تعویض روغن موتور برای همین خودرو چقدره؟`
- خروجی مورد انتظار: اجرای Product Evidence Analyst روی ورودی‌ای که CURRENT REQUEST آن شامل message + requested_domains + فقط taskهای domain=product باشد؛ Service Evidence و retrieval status/coverage و evidence IDs ثابت بمانند؛ قیمت به تومان، CRM `ask_now`/deferred semantics و Guard معیارهای قبولی را حفظ کنند.
- خروجی واقعی:
  - Execution 2349 به `Build Answer Context` رسید، سپس `Groq - Customer State [GPT-OSS-120B]` / `Customer State & Style Analyst` با `Connection error.` شکست خورد. Product Evidence Analyst و Response Guard اجرا نشدند.
  - Execution 2354 به `Load Business Profile` رسید و همان‌جا با خطای `The connection to the server was closed unexpectedly, perhaps it is offline. You can retry the request immediately or wait and retry later.` شکست خورد. Product Evidence Analyst و Response Guard اجرا نشدند.
  - هیچ‌کدام از دو execution دربارهٔ projection جدید verdict نمی‌دهد.
- نتیجه: BLOCKED / INCONCLUSIVE (not PASS/FAIL).
- تغییرات انجام‌شده: projection محصول همچنان اعمال‌شده و read-back شده؛ پس از هر اجرای موقت، TEMP Caller Test Trigger و TEMP Caller Test Input غیرفعال شدند و TEMP input به متن اصلی سرویس‌محور `تعویض روغن موتور برای پژو 206` برگشت.
- rollback و تأیید وضعیت پس از rollback: LIVE_VERIFIED در workflow version `9e1a96dd-7c17-4ccf-8f6b-9ebfa791ff09`: `active=false`, `activeVersionId=null`, `triggerCount=0`; هر دو TEMP node `disabled=true`; Response Guard اتصال خروجی ندارد. Projection جدید باقی است.
- محدودیت‌ها و مسائل باز: اتصال دو وابستگی upstream ناپایدار است؛ اجرای سوم مجاز نیست تا قبل از بررسی مستقل وضعیت/پیکربندی Groq Customer State و Load Business Profile. هیچ پاسخ نهایی از مسیر Answer System تولید نشده است.
- قدم بعدی: فقط پیکربندی/وضعیت اتصال این دو وابستگی را بدون اجرای workflow یا نوشتن داده بررسی کن؛ پس از تأیید ثبات اتصال، همان T-095 را یک بار تست کن.


## 2026-10-11 — T-095 offline projection structure and upstream credential diagnosis

- recorded_at_utc: 2026-10-11T18:39:54.117Z
- recorded_at_local: 2026-10-11T20:39:54.117+02:00 Europe/Berlin
- هدف: بررسی ساختار expression محصول از روی payload ذخیره‌شده و تشخیص حدود دسترسی برای بررسی دو خطای اتصال.
- نوع شواهد: EXECUTION_VERIFIED / LIVE_VERIFIED / INFERENCE / BLOCKED
- Workflow name / ID: `bale_crm 2` / `5JoiNHqrA5YFLnYS`
- workflow versionId و updatedAt (اگر مرتبط است): `9e1a96dd-7c17-4ccf-8f6b-9ebfa791ff09`; inactive/unpublished.
- Test ID در TEST_INDEX.md: T-095; this is an offline structural check and not a new logical test.
- execution ID و event_time: uses existing saved Build Answer Context payload from Execution 2349; no new workflow execution.
- ورودی دقیق: `request.requested_domains=["product","service"]`; `request.tasks` contains one product and one service task.
- خروجی مورد انتظار: new Product Evidence CURRENT REQUEST contains only message, requested_domains and product-domain task(s) mapped to domain/task_role/task_type/mission/filters.
- خروجی واقعی: applying the exact expression logic offline to the stored payload produced `requested_domains=["product","service"]`, exactly one product task (with mission and filters preserved), and no service task. Serialized request chars: 798 before -> 386 after. This confirms expression behavior on the stored payload only; Product Evidence Analyst did not run in either failed execution.
- نتیجه: structural check supportive; end-to-end regression remains BLOCKED/INCONCLUSIVE.
- تغییرات انجام‌شده: no workflow changes; read-only credential inventory found Google Sheets and Groq credential records. Sanitized workflow details omit dependable node-to-credential mapping, and no available tool confirmed authentication/connectivity. No credential was modified.
- rollback و تأیید وضعیت پس از rollback: live workflow remains version `9e1a96dd-7c17-4ccf-8f6b-9ebfa791ff09`, inactive/unpublished, TEMP caller nodes disabled, input service-only, Response Guard disconnected, projection change still applied.
- محدودیت‌ها و مسائل باز: Execution 2349 failed at Customer State Groq `Connection error.`; Execution 2354 failed at Load Business Profile with connection closed unexpectedly. Neither reached Product Evidence Analyst or Guard.
- قدم بعدی: n8n UI read-only/configuration check of the exact Google Sheets and Groq connections, without credential edits or another full workflow run. After both connections are confirmed healthy, repeat the same T-095 regression once.


## T-095 continuation — Groq precheck success; mocked answer-path run pending
- recorded_at_utc: 2026-10-11T20:10:13.906Z.
- User instruction: leave Google Sheets untouched until the answer path is complete and the message-send path is tested, to avoid affecting response latency. This phase must not invoke the live Sheets connection.
- Execution 2355: manually executed `TEMP - Groq Credential Smoke Test (inactive)` (workflow `lTrzpy8mTuNLvcxP`). Runtime 2026-10-11T20:04:15.482Z–2026-10-11T20:04:21.619Z. All six synthetic branches returned `OK`; no Sheets access, data writes, or outbound messages.
- Execution 2349: detailed Groq error was `Client network socket disconnected before secure TLS connection was established` for `https://api.groq.com/openai/v1/chat/completions`. This indicates a transport/TLS interruption before request authentication; it does not establish that a credential key is invalid. No credential was modified. Limitation: the smoke workflow's Customer State branch uses `openai/gpt-oss-20b`, while the main Customer State model uses `openai/gpt-oss-120b`; that exact model/credential combination remains unverified.
- Next T-095 action: run a mixed product+service answer-path regression using the saved `Build Answer Context` output from Execution 2349 as mocked input, bypassing `Identify Business`, `Load Business Profile` and all live Sheets calls. Run the real downstream Groq agents, inspect projection/evidence/status/currency/CRM question/Guard, then restore/disable TEMP route and read back.
- Attempts to retrieve full data for Execution 2349 during this continuation twice returned n8n MCP connection errors. No new main-workflow execution or mutation was made after the Groq smoke precheck; T-095 remains BLOCKED/INCONCLUSIVE (not PASS/FAIL).
- Main workflow last live-read in this continuation: `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`, version `9e1a96dd-7c17-4ccf-8f6b-9ebfa791ff09`, 71 nodes, inactive/unpublished, TEMP Caller nodes disabled, Response Guard disconnected from any send path.


## T-095 final retest — Execution 2357 — PASS WITH LIMITATIONS
- recorded_at_utc: 2026-10-11T20:15:16.738Z.
- Execution 2355 Groq synthetic smoke precheck passed 6/6 branches. Main Execution 2349's failure reason was `Client network socket disconnected before secure TLS connection was established`; this is transport/TLS, not an explicit invalid-key response. Customer State's smoke branch used 20B whereas the main Customer State node is configured for 120B.
- Execution 2356 was a rejected harness iteration: the test input was injected after `Build Answer Context`, and `Build Response Planning Context` errored because `Build Answer Context` had not executed. This was not an application bug; route was restored.
- Execution 2357 succeeded manually using the saved `retrieval-aggregation/1.0.0` output from successful baseline Execution 2321, fed into `Build Answer Context`. Thus the test did not requery live Google Sheets, CRM or Qdrant. Real Groq agents executed: Customer State, CRM Questions, Product Evidence, Service Evidence, Response Strategy, Response Writer; Response Guard also completed, and `lastNodeExecuted=Response Guard`.
- Product Evidence result: `retrieval_status=success`, result_count=1, included_count=1, truncated=false, Product_ID 1016 retained with source-backed price/inventory/brand/car/category/description. Service Evidence: result_count=2, included_count=2, truncated=false, Service_IDs 2002 and 2001 retained with specification, price, duration and availability. Product/service prices rendered as 3,200,000 تومان / 250,000 تومان; duration 30 minutes; final answer_status=complete, unresolved_requests=[], `ask_now=null`; a battery-brand preference question remained in deferred_question_candidates and was not asked immediately. Response Guard `status=passed`, checking non-empty answer, configured currency, retrieval status and evidence IDs.
- Product prompt projection retained `message`, `requested_domains=["product","service"]`, and only the product-domain task (domain/task_role/task_type/mission/filters). On this baseline, JSON-serialized original request was 865 characters; projected request was 442 (48.9% fewer characters for that portion; not actual model tokens). Service evidence and response synthesis were preserved.
- Temporary route restoration LIVE-VERIFIED after execution: main workflow current version `c5edfa2b-384f-4408-aa6e-3a336dc938d5`, 71 nodes, inactive/unpublished, activeVersionId=null, triggerCount=0; both TEMP Caller Test nodes disabled; TEMP input code restored to its original service-only request and connection restored to Identify Business; Response Guard has no outgoing/send connection. No Sheet or business-data writes and no outbound messages.
- Limitations: saved retrieval aggregation was used; live retrieval and message-send path were not tested. This closes T-095 projection/answer-path acceptance as **PASS WITH LIMITATIONS**, not a full live end-to-end or send-path pass.
- User direction: leave Google Sheets untouched until response and message-send paths are tested. Next task is read-only inspect and controlled test of the outbound Bale send path via mock/test destination; do not publish or send to a real customer without explicit approval.


## Outbound message-path inspection — blocked by MCP visibility, no sending performed
- recorded_at_utc: 2026-10-11T20:17:22.430Z.
- Read-only inspection of main workflow `bale_crm 2` after T-095 cleanup confirmed version `c5edfa2b-384f-4408-aa6e-3a336dc938d5`, inactive/unpublished, 71 nodes, no send-related node detected, and `Response Guard` has no outgoing connection.
- Workflow search found an older `bale_crm` workflow ID `AmF6qbmcUcx46BqE`, inactive with one trigger but `availableInMCP=false`. `get_workflow_details` returned: “Workflow is not available in MCP. Enable MCP access from the workflow card in the workflows list, or from the workflow settings.”
- Node search returned no dedicated Bale send node. Generic HTTP Request exists, but without the inaccessible workflow graph no endpoint/credential/path can be confirmed. No endpoint guessed, no node added, no workflow published/activated, no outbound message sent.
- Next: user enables MCP access on the existing `bale_crm` workflow card/settings (do not activate/publish). Then inspect its actual sender read-only and run a controlled test with a mock/test destination. Keep Google Sheets deferred until answer + send paths are tested.


## Groq exact main-model smoke confirmation — Execution 2358
- recorded_at_utc: 2026-10-11T20:19:34.445Z.
- Follow-up to Execution 2355: temporarily changed only the `Credential Model Customer State` in the isolated inactive smoke workflow `lTrzpy8mTuNLvcxP` from `openai/gpt-oss-20b` to `openai/gpt-oss-120b`, the same model configured on the main workflow's Customer State node. Validation passed; read-back confirmed workflow stayed inactive/unpublished. Execution 2358 completed successfully in 3.8 seconds; all six synthetic branches returned exactly `OK`.
- Restored the smoke workflow model to its original `openai/gpt-oss-20b` and verified read-back: current version `bf7968d0-57a0-4da9-82f3-afa3cfe9db43`, inactive/unpublished, activeVersionId=null, triggerCount=0, 14 nodes. No credential changes, Sheets, CRM/Qdrant calls, or outbound messages.
- This confirms the exact 120B test branch and attached credential can pass a synthetic prompt. Execution 2349's previous TLS/network failure remains best classified as a transient transport failure unless reproduced; this smoke does not prove end-to-end production connectivity under all conditions.
- Next blocker is inspecting sender: old `bale_crm` workflow `AmF6qbmcUcx46BqE` has `availableInMCP=false`. User must enable MCP access from the workflow card/settings without activating/publishing, then the actual send path can be inspected and safely tested using mock/test destination. Keep Sheets deferred until response + send path complete.


## User direction change and answer-path handoff — 2026-10-11T20:36:49.011Z UTC

- User explicitly deferred the message-send path: first finish the answer system, then handle other planned tasks, and only later return to message sending. Older checkpoint notes naming the sender as the immediate next action are superseded by this instruction.
- User explicitly directed that Google Sheets remain untouched for now; defer all Sheet work until the user reopens that phase later.
- Live read confirmed `bale_crm 2` version `c5edfa2b-384f-4408-aa6e-3a336dc938d5`, 71 nodes, inactive/unpublished, TEMP caller nodes disabled, Response Guard disconnected.
- Execution 2357: synthetic/mock mixed-domain response path passed with limitations, reaching Response Guard; no live Sheets/CRM/Qdrant retrieval or outbound messages. Execution 2356 was a test-harness error due to bypassing Build Answer Context, not a Groq failure.
- The repository checkpoint also records Execution 2358 as a successful isolated synthetic smoke with exact model `openai/gpt-oss-120b`, all six branches returning `OK`. Treat Groq as currently working on synthetic tests; no credential/model changes are warranted based on the older transient transport error alone.
- Next chat should read CURRENT_STATE.md, TEST_INDEX.md, NEXT_ACTION.md, SESSION_COORDINATION.md and relevant SESSION_LOG.md entries, then continue with an uncovered Answer System acceptance criterion only. Do not inspect/test the sender workflow, do not touch Sheets, do not activate/publish, and do not send messages.


## T-096 — Mixed-domain success/error disclosure — Execution 2359 — PASS WITH LIMITATIONS
- recorded_at_utc: 2026-10-11T20:50:47.985Z–2026-10-11T20:51:05.840Z
- recorded_at_local: 2026-10-11T14:50:47.985-06:00–2026-10-11T14:51:05.840-06:00 America/Denver
- Evidence type: LIVE_VERIFIED + EXECUTION_VERIFIED + SYNTHETIC_TEST.
- Objective: cover Answer System Design v0.5 acceptance matrix item 6 — one requested domain succeeds while another required domain has a retrieval error — without repeating T-095's successful mixed-domain baseline.
- Workflow: `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`. Pre-test version `c5edfa2b-384f-4408-aa6e-3a336dc938d5`; temporary harness version `77bb4100-8a42-4fee-aece-469263b6c08e`; post-cleanup verified version `2721a81f-863c-4688-aeb2-b7fa6e560b05`. It remained inactive/unpublished throughout; activeVersionId=null, triggerCount=0, 71 nodes.
- Input: a static synthetic `retrieval-aggregation/1.0.0` envelope with a product+service request. Product domain: `success`, coverage complete, one source-shaped record Product_ID=1016 with Price=3200000, Inventory=5, Brand=سپاهان and Car=پژو 206. Service domain: `error`, required=true, coverage incomplete, result_count=0, issue `lookup_error` and synthetic error label `SYNTHETIC_TEST_LOOKUP_ERROR`. Business-level currency remained `تومان`. The envelope entered directly at `Build Answer Context`; no upstream retrieval ran.
- Execution 2359: status success; lastNodeExecuted=`Response Guard`. All nine relevant main nodes ran successfully: TEMP Caller Test Input, Build Answer Context, Customer State & Style Analyst, CRM Question Prioritizer, Product Evidence Analyst, Service Evidence Analyst, Response Strategy Agent, Response Writer Agent, Response Guard.
- Actual acceptance observations:
  - Product Evidence preserved Product_ID 1016 and the price/stock/vehicle/brand facts; product retrieval status=success, coverage 1/1, truncated=false.
  - Service Evidence returned retrieval_status=error, zero candidates and the synthetic error code; it did not convert the error to empty or fabricate a service.
  - Strategy selected product 1016, selected no service IDs, status=partial, preserved the unresolved service-cost request with reason `service lookup error`, and approved no current question.
  - Writer returned a Persian partial reply: `سلام، باتری 55 آمپر برای پژو 206 موجود است؛ قیمت 3,200,000 تومان و موجودی 5 عدد. اطلاعات هزینه تعویض روغن موتور برای پژو 206 در دسترس نیست.`
  - Response Guard appended an explicit service retrieval-error disclosure, preserved partial/unresolved status, retained only source-backed product evidence ID 1016, and set guard.status=`review_required` with diagnostics for incomplete required service retrieval and status disclosure. No fabricated price, stock or service ID appeared.
- Verdict: **PASS WITH LIMITATIONS** for the synthetic mixed-domain error-disclosure criterion. This does not validate live Sheets/CRM/Qdrant retrieval or generalize to every error pattern. Minor wording observation: Guard's standard disclosure also mentions reservation/availability although this request asked for service cost; it is cautious rather than a fabricated capability, but could be narrowed in a separate targeted test/change if material.
- Limited pre-test backup: `backups/bale_crm_2_t096_preflight_2026-10-11.json` (limited target-node/connection snapshot, not a full importable workflow export).
- Mandatory cleanup completed and LIVE-VERIFIED: version `2721a81f-863c-4688-aeb2-b7fa6e560b05`, updatedAt `2026-10-11T20:51:39.538Z`; active=false, activeVersionId=null, triggerCount=0, 71 nodes. Both TEMP Caller Test nodes are disabled. TEMP input code restored exactly to the original service-only test input `تعویض روغن موتور برای پژو 206`; TEMP Caller Test Input -> Identify Business restored. Response Guard has no outgoing connection. Existing Edit Fields disconnected-node warning remains unchanged. No workflow publish/activation, no real message, and no Google Sheets/CRM/Qdrant I/O or writes.
- Next uncovered candidate: T-097 — answer-layer follow-up such as «قیمتش؟» with a clearly specified prior turn/reference in a synthetic recent-turn context. The earlier T-080 evidence validates query-builder follow-up resolution, not this CRM-aware answer path. Do not run T-097 until the next test turn; test one scenario only.


## 2026-10-12 — Answer-system continuation blocked by n8n MCP read outage; no mutation attempted
- Recorded at UTC: 2026-10-12 (exact timestamp not supplied by the connector).
- User request: continue testing until the Answer System has been validated across its acceptance criteria; notify only when the expected behavior is demonstrated and this phase is complete.
- Before continuing, read CURRENT_STATE.md, TEST_INDEX.md, NEXT_ACTION.md, SESSION_COORDINATION.md, ANSWER_SYSTEM_DESIGN.md and relevant T-087/T-095/T-096 SESSION_LOG entries from this repository.
- GitHub remains readable. Latest project checkpoint and last successful n8n read-back remain: workflow `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`, version `2721a81f-863c-4688-aeb2-b7fa6e560b05`, 71 nodes, inactive/unpublished, activeVersionId=null, triggerCount=0; TEMP Caller nodes disabled/restored; Response Guard disconnected. This is the **last previously verified state**, not a new live confirmation for 2026-10-12.
- This continuation attempted read-only `get_workflow_details`, `search_workflows`, `get_execution(2359)`/search-style reads via n8n MCP; tools returned internal/MCP connection errors. No workflow execution, workflow mutation, publish/activation, sender access, Google Sheets access or business-data I/O was performed after the last verified read-back.
- T-097 (answer-layer short follow-up `قیمتش؟`) has **NOT STARTED**. Do not enable nodes, update prompts, execute, or assume the version is unchanged until a fresh live read succeeds.
- Known remaining acceptance gaps from Answer System Design v0.5: (a) answer-layer follow-up reference resolution with recent-turn context; (b) genuinely ambiguous follow-up with two plausible references and correct clarification; (c) greeting-only/non-commercial message returning naturally without retrieval/LLM answer-path being falsely assumed; (d) representative longer multi-part request coverage/repetition; (e) phrasing/language variation and business-generic behavior. Existing tests cover simple product/service within their documented bounds, mixed successful request (T-094/T-095), status/attribute edge cases (T-087), currency (T-088), filter normalization (T-090), exact product identifier handling (T-092), context projection (T-095), and mixed domain success/error (T-096). These do not establish complete matrix coverage.
- Next action: restore read-only n8n access. Confirm current version, inactive/unpublished state, TEMP node states/route, Response Guard disconnection and last executions. Only after read-back succeeds, continue at T-097 with one static synthetic envelope per run; take a targeted backup, execute once, inspect exact outputs, restore temporary routing/disable nodes, re-read n8n and commit the result. Keep Sheets and sender paths untouched and never publish or send.
- Status: **ANSWER SYSTEM NOT YET DECLARED COMPLETE**; no new failure was demonstrated, but testing is blocked pending live read access.


## 2026-10-12 — T-097 Answer System short follow-up — Execution 2361 PASS (clear-reference synthetic case)

- User direction: continue answer-system acceptance testing; do not inspect Product Indexer, sender path, or Google Sheets during this phase.
- Workflow: `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`. Initial preflight read confirmed version `2721a81f-863c-4688-aeb2-b7fa6e560b05`, inactive/unpublished, 71 nodes, zero production triggers, TEMP caller nodes disabled, and Response Guard disconnected. Pre-test target-node snapshots: `backups/bale_crm_2_t097_pre_followup_2026-10-12.json` and `backups/bale_crm_2_t097_pre_followup_rerun_2026-10-12.json` (targeted node/connection snapshots, not full workflow exports).
- **Execution 2360 — invalid harness, not an acceptance result.** Input set `knowledge.product` to an object `{records:[...]}` copied from the downstream Build Answer Context output. The actual input contract requires each domain's record list as an array. Build Answer Context therefore correctly normalized product records to an empty list in that malformed test. Do not interpret the resulting “price unavailable” reply as a defect in the Agent path and do not count this run as PASS or FAIL.
- **Execution 2361 — PASS for the clear-reference synthetic case.** The envelope was corrected to `knowledge.product: [{Product_ID:1016, Name:"باتری 55 آمپر", Category:"باتری", Price:3200000, Inventory:5, Brand:"سپاهان", Car:"پژو 206", Description:"باتری 55 آمپر مناسب پژو 206"}]`. Request message `قیمتش؟`; one prior synthetic turn explicitly identified a 55Ah battery for Peugeot 206; configured price unit was تومان. No live upstream retrieval was invoked.
- Actual outputs:
  - Customer State & Style Analyst identified `current_intent=price_inquiry`, `length=very_short`, and extracted battery category, Peugeot 206, and 55Ah capacity from recent conversation.
  - Product Evidence Analyst returned `retrieval_status=success`, `coverage result_count=1 / included_count=1 / truncated=false`, candidate Product_ID 1016 with Price=3200000.
  - Response Strategy selected product ID `1016`, requested only the `price` section, `answer_status=complete`, no unresolved requests, no clarification question.
  - Response Writer: `سلام، قیمت باتری 55 آمپر برای پژو 206 برابر است با 3,200,000 تومان.`
  - Response Guard preserved the answer, `answer_status=complete`, `unresolved_requests=[]`, evidence `product / record_id 1016 / field Price`, `guard.status=passed`, checks included configured currency and evidence IDs.
- **Cleanup LIVE-VERIFIED:** final version `997d8cff-439c-4b1e-b649-9fe47eb152b5`, updatedAt `2026-10-12T05:24:22.356Z`, 71 nodes, inactive/unpublished, `activeVersionId=null`, `triggerCount=0`. Both TEMP Caller nodes disabled, TEMP input code restored exactly to the original service-only payload and its original connection to `Identify Business` restored. `Response Guard` has no outgoing connection. Only the pre-existing disconnected `Edit Fields` validation warning remains. No publish/activation, real message, sender access, Sheets/CRM/Qdrant I/O or writes.
- Verdict: **PASS for one unambiguous synthetic follow-up case, not for all follow-ups.** Real CRM-history behavior remains deferred. Next: T-098, genuinely ambiguous reference(s) where the system must ask which item the user means rather than choose one. Then greeting-only/no-retrieval, richer multipart coverage, and language/wording variation remain.


## 2026-10-12 — T-098, T-099, T-100; Response Guard attribute-scope correction

- User direction reaffirmed: complete Answer System acceptance first; defer the reported Product Indexer issue until this phase is done. No sender workflow, Sheets or live customer data was touched.
- **T-098 / Execution 2362 — PASS WITH LIMITATIONS.** Synthetic ambiguous follow-up “قیمتش؟” with two recent references: battery 55Ah (Product_ID 1016, 3,200,000 تومان) and Castrol 10W40 oil (Product_ID 1004, 999,999 تومان). CRM Question Prioritizer and Strategy explicitly asked which product the user meant; selected product ID list remained empty; Guard passed with clarification_required and evidence IDs 1016/1004. Writer also disclosed both source-backed prices before asking; no unsupported guess was made, but asking first would be more conservative. Cleanup live-readback version: 999f11a5-d5ae-463e-83a8-b395ecd4cf4f; workflow inactive/unpublished, 71 nodes, TEMP callers disabled/restored, Response Guard disconnected.
- **T-099 / Execution 2363 — PASS WITH LIMITATIONS.** Synthetic message “سلام”, requested_domains empty and all retrieval-domain statuses not_requested. Customer State recognized greeting; CRM Question Prioritizer returned ask_now=null; product/service Evidence branches skipped; Writer returned “سلام، در خدمتم.”; Guard passed, answer_status complete, unresolved_requests empty. This is only the downstream answer-path test starting at Build Answer Context and did not validate the upstream retrieval planner. Cleanup live-readback version: a2dfff9f-75da-486e-b63a-33d69ebd47e9; inactive/unpublished, 71 nodes, TEMP nodes disabled, input/route restored, Guard disconnected.
- **T-100 / Execution 2364 diagnostic:** Writer covered three explicit parts but old Guard incorrectly marked partial because it required Inventory on the Castrol product, where inventory was not requested. Unresolved reason was “Inventory is absent or null in one or more supplied product records.”
- **Guard patch audit:** Took exact pre-change Guard backup at backups/bale_crm_2_t100_pre_inventory_scope_guard_2026-10-12.json (commit d8dc1879efc23e64c2d0ee1afe33a2f8f3dba190). A first scope-aware version missed the Persian semicolon “؛”, and Execution 2365 reproduced the false positive. That code was not accepted; the exact original Guard from the backup was restored and read back before the next targeted patch. Final correction scopes missing-price/inventory/booking checks to matching request clauses or selected/evidenced records and adds Persian semicolon handling. n8n node-config validation returned valid=true; the changed Guard runtime was then tested.
- **T-100 / Execution 2366 — PASS (accepted rerun).** With the final Guard code and same static input, Writer replied: “سلام، [battery 55Ah] price 3,200,000 تومان, stock 5; [Castrol 10W40] price 999,999 تومان; [5W30 oil-change service] 250,000 تومان, 30 minutes.” All three sections and records 1016, 1004, 2001 were present. Guard status passed, answer_status complete, unresolved_requests empty; execution ended at Response Guard. The input was injected directly before Build Answer Context; no live Sheet/CRM/Qdrant retrieval was invoked.
- **T-100 cleanup LIVE-VERIFIED:** version 42b28b78-da4c-4913-9076-95da4cc1fef0, updatedAt 2026-10-12T05:47:51.770Z, 71 nodes, active=false, activeVersionId=null, triggerCount=0. Both TEMP Caller nodes disabled; original temporary input code restored and original connection to Identify Business restored; Response Guard has no outgoing connection. No activation/publication, sender access, real message, Sheets/CRM/Qdrant I/O or writes. The pre-existing disconnected Edit Fields warning remains unchanged.
- Backups added during these tests: backups/bale_crm_2_t098_pre_ambiguity_2026-10-12.json; backups/bale_crm_2_t099_pre_greeting_2026-10-12.json; backups/bale_crm_2_t100_multipart_preflight_2026-10-12.json; backups/bale_crm_2_t100_pre_inventory_scope_guard_2026-10-12.json; backups/bale_crm_2_t100_guard_scope_rerun_preflight_2026-10-12.json; backups/bale_crm_2_t100_persian_clause_fix_rerun_2026-10-12.json. Snapshots are targeted, not full workflow exports.
- Verdict: T-098 and T-099 pass with limitations; T-100 passes for the tested multipart scope. The Answer System remains incomplete. Next is T-101: representative English-language request against synthetic product evidence, checking response language and grounded behavior; then broaden clause separator/attribute scoping and any still-uncovered matrix criteria.


## 2026-10-12 — T-101 English answer path and comma-aware Guard regression

- T-101 / Execution 2367 was diagnostic, not accepted: writer correctly answered in English, but Guard marked partial because clause splitting omitted ASCII comma, causing battery stock requirement to spill over to the Castrol oil record.
- Added ASCII and Persian commas to Response Guard request-clause splitting. Node-config validation passed and live readback confirmed the exact pattern. Targeted rerun snapshot is backups/bale_crm_2_t101_comma_scope_rerun_2026-10-12.json.
- T-101 / Execution 2368 PASS for this synthetic English case. Product Evidence retained Product_IDs 3021 (55Ah battery: Price 3200000, Inventory 5) and 3022 (Castrol 10W40 oil: Price 999999, Inventory absent). Strategy tied stock to battery only. Writer: “55Ah Battery (Peugeot 206): Price 3200000 Toman, Stock 5 units. Castrol 10W40 Engine Oil (Peugeot 206): Price 999999 Toman.” Guard returned answer_status=complete, status=passed, unresolved_requests empty, evidence IDs 3021/3022.
- Cleanup live verified: workflow bale_crm 2 / 5JoiNHqrA5YFLnYS, version 64d569f1-c657-4b15-9ab8-0ab8356a5779, updatedAt 2026-10-12T05:54:11.470Z, 71 nodes, inactive/unpublished, activeVersionId=null, triggerCount=0. TEMP callers disabled, original input code restored, original route to Identify Business restored, Response Guard disconnected. No publish/activation, sender, real messages, Sheets/CRM/Qdrant I/O or writes.
- Next T-102: same-clause multiple product mentions without punctuation, inventory requested for one product only. Answer System remains incomplete.

## 2026-10-12 — T-102 to T-105 continuation and source-fact/Guard correction

- **T-102 / Execution 2369 — FAIL.** Persian request had no punctuation between “battery price and stock” and “oil price”. Response Writer covered both facts, but CRM Question Prioritizer asked for store location, and Guard added unresolved inventory for Castrol oil. The failure exposed that CRM Question Prioritizer lacked a direct source-facts projection and Guard could not split the conjunction.
- **T-103 / Execution 2370 — diagnostic FAIL.** Initial CRM prompt update still asked which battery brand the user preferred, although only price and stock were requested. Do not count as PASS.
- Added `AVAILABLE SOURCE FACTS` to CRM Question Prioritizer input with product/service Name, IDs, Category, Price, Inventory/Stock, Brand, Car, service Duration/Availability, and location/store fields. Added strict system rule not to ask for location if source-backed fields already answer the request and not to let a second record's missing inventory trigger a question. Guard clause splitter now recognizes conjunctions (`و`/`and`) before following price/cost phrases. Both node configurations validated and exact code was read back.
- **T-104 / Execution 2371 — PASS for the tested synthetic Persian request.** Same no-punctuation question; CRM `ask_now=null`; Product Evidence records 4011 (battery, price 3,200,000, stock 5) and 4012 (Castrol oil, price 999,999 without inventory); Strategy covered `battery_price_stock` and `oil_price`; Writer answered both, asked no extra question; Guard `answer_status=complete`, `status=passed`, unresolved_requests empty. No actual live retrieval was used; test payload entered at Build Answer Context.
- **T-105 / Execution 2372 — PASS WITH LIMITATION.** Synthetic greeting `سلام` entered Request Validator. Output was `{"action":"direct_reply","reason":"casual_message"}`; execution ended at Request Validator, whose main output is disconnected. No planner, product/service lookup, answer writer, or sender executed. This validates classification only, not eventual direct-reply delivery.
- T-105 targeted snapshot: `backups/bale_crm_2_t105_greeting_classifier_preflight_2026-10-12.json`, commit `56634ea3d9156ad665cb93d62401475d74353f05`.
- **Final cleanup LIVE-VERIFIED:** workflow `bale_crm 2`, `5JoiNHqrA5YFLnYS`, version `04239d2f-1a74-4d13-aac2-2a23d891f52d`, updatedAt `2026-10-12T06:21:53.838Z`, 71 nodes, inactive/unpublished, activeVersionId=null, triggerCount=0. Both TEMP Caller nodes disabled; original input code and route to Identify Business restored; Response Guard disconnected. Validation warnings now also mention disconnected `Parse Validator Output`, which had no route from Request Validator in the preflight; this was left untouched. No Sheet/CRM/Qdrant I/O/writes, sender workflow, publication, or real message.
- Next T-106: alternate wording and business-generic synthetic request, verifying request-attribute association, no unnecessary brand/location question, and Guard completeness. Answer System remains incomplete.

## 2026-10-12 — T-106 alternate Persian wording and factual-query policy rerun

- **T-106 / Execution 2373 — diagnostic FAIL.** Synthetic Persian-digit request: “برای پژو ۲۰۶ موجودی باتری ۵۵ آمپر چندتاست و قیمت روغن کاسترول 10W40 چنده؟” Records 5011 (battery, Inventory=6, Price=3200000) and 5012 (Castrol oil, Price=999999, inventory absent). Writer returned the facts but CRM Question Prioritizer asked which battery brand/model and whether the oil price was per litre/package. These questions were unnecessary for the source-backed attributes requested.
- Saved current prompt/harness snapshot at backups/bale_crm_2_t106_factual_query_rule_rerun_2026-10-12.json (GitHub commit dde8f40eccfe23ccd01b2d004797ab3c7be3dd07). Preflight confirmed workflow inactive, TEMP nodes disabled, and source-facts/Factual-Query rules in the live prompt.
- **T-106 / Execution 2374 — PASS (accepted rerun).** CRM Question Prioritizer returned ask_now=null. Product Evidence preserved Inventory=6 for Product_ID 5011 and Price=999999 for Product_ID 5012. Strategy selected both IDs, covered battery_stock and oil_price, and had no unresolved requests. Writer: “باتری 55 آمپر برای پژو 206 موجودی 6 عدد است. قیمت روغن کاسترول 10W40 برابر 999,999 تومان می‌باشد.” Guard passed; answer_status=complete; unresolved_requests=[].
- **Cleanup LIVE-VERIFIED:** workflow bale_crm 2 / 5JoiNHqrA5YFLnYS, final version aecb21c5-a6c5-4dbd-8249-78d56a5fd9c0, updatedAt 2026-10-12T06:28:52.254Z, 71 nodes, inactive/unpublished, activeVersionId=null, triggerCount=0. TEMP Caller nodes disabled, original input code/route restored, Response Guard disconnected. No Sheets/CRM/Qdrant I/O/writes, sender path, real messages, activation or publication.
- Next T-107 should cover service-only alternate wording and attribute scoping; Answer System remains incomplete.

## 2026-10-12 — T-107 service-only and T-108 missing-duration Guard validation

- **T-107 / Execution 2375 — PASS.** Synthetic service request asked the cost and duration of 5W30 oil-change service for Peugeot 206. Service Evidence returned relevant Service_ID 6101 (Price=270000, Duration=25 minutes, Availability=موجود) and unrelated Service_ID 6102 (air-filter replacement, no Duration). Strategy selected only 6101; CRM ask_now=null; Writer replied with 270,000 تومان and approximately 25 minutes; no booking question; Guard complete/passed, unresolved_requests empty.
- **T-108 / Execution 2376 — baseline diagnostic failure.** Relevant service record 6201 had Price=270000 and Availability=موجود but no Duration field. Writer correctly said duration was not specified, but Guard incorrectly left answer_status complete, guard passed and unresolved empty.
- Snapshot before duration patch: backups/bale_crm_2_t108_pre_duration_guard_fix_2026-10-12.json (commit 5b8f228b7bb831e9b77e87ada75b3ff974cd28ee). Added scoped requested-duration detection to Response Guard. The clause splitter now includes duration/time expressions after Persian conjunctions; for requested service duration, Guard checks only relevant/selected/evidenced service records and marks missing duration partial/review_required.
- Node configuration validation passed; the exact code was read back. Snapshot before regression rerun: backups/bale_crm_2_t108_duration_guard_rerun_2026-10-12.json (commit 77cbc16f8b4bf5b1882a007b1257e293fecb35ed).
- **T-108 / Execution 2377 — PASS for missing-duration status handling.** Service Evidence again identified missing Duration for Service_ID 6201. Writer: “هزینه سرویس تعویض روغن موتور با روغن 5W30 برای پژو 206 برابر 270000 تومان است. مدت زمان سرویس در اطلاعات موجود ذکر نشده است.” Guard now returns answer_status=partial; unresolved_requests includes service_duration; guard.status=review_required; diagnostic requested_service_duration_missing_from_source. No duration invented.
- **Cleanup LIVE-VERIFIED:** workflow bale_crm 2 / 5JoiNHqrA5YFLnYS, final version 4ed45ab9-7015-4f1c-8be4-77880c9623c9, updatedAt 2026-10-12T06:37:56.491Z, 71 nodes, inactive/unpublished, activeVersionId=null, triggerCount=0. TEMP caller nodes disabled, original input/route restored, Response Guard disconnected. No Sheets/CRM/Qdrant I/O/writes, sender path, real messages, activation or publication.
- Next T-109: service-availability fact question without booking intent, ensure no unnecessary date/time follow-up. Answer System remains incomplete.

## 2026-10-12 — T-109 to T-111 selected-service availability and uncertainty Guard

- T-109 / Execution 2378 PASS: availability-only question for a service whose own record explicitly had Availability=موجود. Answer was concise; no date/time or booking question; Guard complete/passed.
- T-110 / Execution 2380 was a diagnostic Guard error. T-110 / Execution 2381 was a diagnostic false-positive fallback: Guard replaced an honest missing-availability disclosure with “سلام، در خدمتم.” T-110 / Execution 2382 then retained a contradictory positive lead-in next to the uncertainty. These three attempts are not accepted passes.
- Exact pre-refinement Guard backup: backups/bale_crm_2_t110_uncertainty_claim_guard_prepatch_2026-10-12.json (commit 17b7187d09bd1de0776576510bd6102ca65f334a). Further snapshots: backups/bale_crm_2_t110_no_contradictory_availability_claim_prepatch_2026-10-12.json (commit 6317adb0466693497e57ab860a29effe2c8964fd); backups/bale_crm_2_t110_final_uncertainty_rerun_preflight_2026-10-12.json (commit 969439d5c8863de48c0edf9a9d1f0437f93c5983).
- T-110 / Execution 2383 PASS for the tested negative case: requested Service_ID 6401 had no Availability; unrelated Service_ID 6402 had Availability=موجود. Guard removed the contradictory affirmative lead-in and preserved: “فیلد Availability برای این سرویس در داده‌های موجود نیست، بنابراین نمی‌توانیم تأیید کنیم که در حال حاضر موجود است یا خیر.” answer_status=unable_to_verify, unresolved service_availability, guard review_required. No greeting fallback and no inferred availability.
- T-111 / Execution 2384 PASS positive control: cited Service_ID 6501 had Availability=موجود, unrelated Service_ID 6502 lacked Availability. Writer stated availability; Guard preserved it as complete/passed with no unresolved requests and no booking-time question.
- T-111 preflight snapshot: backups/bale_crm_2_t111_positive_availability_control_preflight_2026-10-12.json (commit 57c34b93a11d5daf0d2797bea667c654166d6b0e).
- Cleanup live verified: workflow bale_crm 2 / 5JoiNHqrA5YFLnYS, version 9d40af33-aa4f-4835-a1ad-456bf15b98c8, updatedAt 2026-10-12T07:10:48.399Z, 71 nodes, inactive/unpublished, activeVersionId=null, triggerCount=0. TEMP nodes disabled; original test input/Identify Business route restored; Response Guard disconnected. A combined cleanup action was rejected once; cleanup was safely completed as smaller actions and verified by live read-back. No Sheet/CRM/Qdrant I/O/writes, sender path, real messages, activation or publication.
- Next T-112: adversarial Writer output states availability positively while the cited service has no Availability. Check Guard removes claim, preserves useful uncertainty and sets review_required without greeting fallback. Answer System remains incomplete.
## 2026-10-12 — T-110 to T-112 selected-service availability Guard hardening

- T-110 / Execution 2380 was a diagnostic Guard error. T-110 / 2381 replaced a correct uncertainty disclosure with a greeting fallback. T-110 / 2382 retained contradictory positive wording. None of these are accepted passes.
- T-110 / Execution 2383 passed the negative attribution case after the Guard was patched: the requested service record 6401 lacked Availability, while unrelated 6402 was available. Guard removed the contradictory affirmative lead-in and returned the useful limitation that Availability is missing and cannot be confirmed; status unable_to_verify, unresolved service_availability, guard review_required.
- T-111 / Execution 2384 passed the positive control: cited service 6501 itself had Availability=موجود, unrelated 6502 lacked Availability, and Guard kept the answer complete/passed.
- Added fallback logic so when Guard removes a wholly unsupported positive availability sentence and no answer text remains, it creates a factual missing-Availability disclosure from the cited service record instead of a generic greeting. Config validation passed and live read-back confirmed the Guard code.
- T-112 preflight snapshot: backups/bale_crm_2_t112_adversarial_writer_and_guard_preflight_2026-10-12.json (commit 00edca5367f75c1fd4597a0a719247f1b3769dca). Guard fallback pre-patch snapshot: backups/bale_crm_2_t112_availability_empty_answer_fallback_prepatch_2026-10-12.json (commit cf1e97133eabf44b33ca63c832c0c2fb078279fb).
- T-112 / Execution 2385 passed an adversarial synthetic writer-output case. The Response Writer Agent system message was temporarily overridden to emit only an unsupported positive availability sentence for synthetic request id synthetic-t112, although cited Service_ID 6601 had no Availability. Guard removed that sentence and produced: “اطلاعات موجود برای تعویض روغن موتور با روغن 5W30 فیلد Availability را ندارد؛ بنابراین نمی‌توانم موجودبودن آن را تأیید کنم.” Final answer_status=partial, unresolved service_availability, guard.status=review_required. Diagnostic confirmed availability_uncertainty_disclosure_restored_after_claim_removed; no greeting fallback.
- The original Response Writer Agent parameters were restored exactly from backups/bale_crm_2_t112_adversarial_writer_and_guard_preflight_2026-10-12.json. Cleanup used separate changes after a combined call was blocked: restore Writer Agent parameters, restore TEMP input code, restore TEMP Input -> Identify Business route, disable both TEMP Caller nodes. Final live readback confirms exact restore.
- Final workflow after cleanup: bale_crm 2 / 5JoiNHqrA5YFLnYS, version 1a5c7324-aca1-4b03-b30b-990f903d4c61, updatedAt 2026-10-12T07:24:31.378Z, 71 nodes, inactive/unpublished, activeVersionId=null, triggerCount=0. TEMP nodes disabled, original input/route restored, Response Guard disconnected. No Sheet/CRM/Qdrant I/O/writes, sender path, real messages, activation or publication.
- Next T-113: test ambiguous short follow-up economy — the system should ask which of two prior product references is intended before revealing either candidate price. Answer System remains incomplete.
## 2026-10-12 — T-113 ambiguous follow-up response-economy retest and cleanup

- Preflight snapshot before testing/cleanup: `backups/bale_crm_2_t113_ambiguous_followup_economy_preflight_2026-10-12.json` (commit `64bace9dcad79d8153916366922bae48d081fd8c`). After an ambiguity-rule adjustment, a live snapshot before final cleanup was saved as `backups/bale_crm_2_t113_live_after_ambiguity_patch_precleanup_2026-10-12.json` (commit `786501a016e1c0ee209783c767a30c1b47a90651`).
- T-113 used synthetic customer context with two equally plausible recent product references: Product_ID 7011 (battery 55Ah, price 3,200,000 تومان) and Product_ID 7012 (Castrol 10W40, price 999,999 تومان); current message was «قیمتش چنده؟». No live Sheet, CRM, Qdrant or sender I/O occurred.
- Execution 2386 — FAIL. CRM/Strategy detected ambiguity and asked which item, but Writer disclosed both candidate prices before the clarification; Guard marked passed. Do not accept this run.
- Execution 2387 — diagnostic FAIL. Writer output only a clarification, but Guard rewrote the final answer into a dangling candidate fragment plus a duplicated clarification and marked review_required. Do not accept this run.
- Execution 2388 — PASS for the tested scenario. The final answer was exactly «آیا می‌خواهید قیمت باتری 55 آمپر یا روغن موتور کاسترول 10W40 را بدانید؟»; neither candidate price appeared, status clarification_required, unresolved price target maintained in Strategy, Guard status passed. This is a narrow synthetic acceptance test, not exhaustive ambiguity coverage.
- Cleanup live-verified after the tests: workflow `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `aeedb4fe-6389-4499-9f1a-cd62a35bbe27`, updatedAt `2026-10-12T07:54:25.445Z`, 71 nodes, inactive/unpublished, activeVersionId=null, triggerCount=0. TEMP Caller Trigger/Input disabled, input code restored to original, route restored to Identify Business, Response Guard disconnected. No Writer override existed. No real messages, live data read/write, activation or publication.
- T-113 checkpoint updates: CURRENT_STATE.md commit `f3987871d9085ff4a27f20c4081cc64b98d7356c`; NEXT_ACTION.md commit `dc139b6cd973d3c9af323f2ebda1416a1ff6f3f1`; TEST_INDEX.md commit `94e8ec7672aed2cdcc8b1c3323238f29f473ec25`; SESSION_COORDINATION.md commit `14b9319598e3dd4767bc78f040537656ff4dea59`; ANSWER_SYSTEM_DESIGN.md commit `e74f4e7d6b34b5652ef224787aca435f229d8ace`.
- Next: T-114 generic-business wording using a synthetic non-automotive catalog/service. Answer System remains incomplete; keep Product Indexer, Google Sheets and sender workflows out of scope.
## 2026-10-12 — T-114 generic-business wording outside automotive

- Preflight snapshot: `backups/bale_crm_2_t114_generic_catalog_preflight_2026-10-12.json` (commit `9805718310ad7a7be08b1a10285d4869989b5bcb`). Harness was initially disabled; workflow was inactive/unpublished and Response Guard disconnected.
- Synthetic business: `SYNTH-T114`, type=retail, category=لوازم‌التحریر, currency unit=تومان. Asked: «دفتر طراحی A4 قیمتش چنده و چند عدد موجود دارید؟» Products: Product_ID 8101 دفتر طراحی A4 (Price=85000, Inventory=12, Size=A4) and unrelated Product_ID 8102 خودکار آبی (Inventory=0).
- T-114 / Execution 2389 — PASS. Answer: «قیمت دفتر طراحی A4 برابر 85000 تومان است و موجودی آن 12 عدد می‌باشد.» Strategy selected only Product_ID 8101 and evidence fields Price/Inventory. answer_status=complete, covered_requests=[price_and_inventory], unresolved_requests=[], Guard passed. No vehicle/automotive assumptions entered the answer.
- Synthetic envelope entered before Build Answer Context; no live Sheet/CRM/Qdrant calls or writes, no sender path, no actual customer message.
- **Cleanup LIVE-VERIFIED:** workflow `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `543f1453-0640-4205-b908-b45a8c01f422`, updatedAt `2026-10-12T08:00:02.823Z`, 71 nodes, inactive/unpublished, activeVersionId=null, triggerCount=0. TEMP Caller Trigger/Input disabled, input code restored, route to Identify Business restored, Response Guard disconnected.
- T-114 checkpoint commits: CURRENT_STATE `a258ba9acc1b3043b80a1cc238f4c486f71f9cac`; NEXT_ACTION `81cc3769690fb45dc4dd9445ce2b450e7fdb56a1`; TEST_INDEX `740f24233eeb8cae60e337cd3b5c3196a2bfb184`; SESSION_COORDINATION `344db2f01ef8611b44bf19d9b1d99671256360c1`; ANSWER_SYSTEM_DESIGN `1c6b7ea6de98015b430446ee3b40858c15c15bb7`.
- Next T-115: explicit empty product lookup result, verify no-match does not become an out-of-stock claim. Answer System remains incomplete.

## 2026-10-12 — T-115 empty product result, runtime success but answer-quality issue

- Execution 2390: workflow status `success`, last node `Response Guard`, no node error. It ran the synthetic request “دفتر طراحی A3 موجود دارید؟” with retrieval status `empty`, zero product results, and no inventory/availability fact. Product Evidence correctly returned `retrieval_status=empty`, `result_count=0`, no candidates.
- CRM Question Prioritizer returned `ask_now.brand_preference` (“آیا برند خاصی برای دفتر طراحی A3 مد نظر دارید؟”) despite an availability/no-match question that did not need brand disambiguation. Response Strategy selected no product IDs but treated the question as complete.
- Writer incorrectly wrote: “متأسفانه در حال حاضر دفتر طراحی سایز A3 در داده‌های ما موجود نیست.” This overstates an empty lookup as product unavailable. It then asked the unnecessary brand question. Guard appended the correct caveat: “در نتایج فعلی کالایی با این مشخصات پیدا نشد؛ این نتیجه به‌تنهایی به معنی ناموجود بودن کالا در انبار نیست.” Final status became clarification_required, guard review_required. This is not an n8n runtime failure; it is an answer-system logic/wording issue.
- Cleanup confirmed live: version `2ec7952b-b7c2-4e1e-9c15-4799cdfb9cd0`, updatedAt `2026-10-12T08:36:13.591Z`, 71 nodes, inactive/unpublished, activeVersionId=null, triggerCount=0. Both TEMP Caller nodes disabled; original test input restored; `TEMP Caller Test Input -> Identify Business` restored; Response Guard disconnected; no Writer override.
- T-115 pre-cleanup snapshot: `backups/bale_crm_2_t115_synthetic_catalog_case_pre_cleanup_2026-10-12.json`, commit `b95aef800d47a69ae403bb7d0a58baeea0afae0b`.
- Next T-116: use a synthetic empty product retrieval and ensure Writer says no matching record was found in current data, not out-of-stock/unavailable; stop asking brand unless needed to disambiguate.
## 2026-10-12 — T-116 resumed; n8n MCP read-only connection failure

- User requested to continue the Answer System after T-114/T-115. Latest valid next case is T-116: empty product retrieval must not be phrased as unavailable/out-of-stock, and must not provoke a brand clarification unless genuine disambiguation is needed.
- During this resumed attempt, the following read-only n8n calls independently failed with `UNAVAILABLE / McpServerError: Connection failed`: `get_workflow_details` for main workflow `5JoiNHqrA5YFLnYS`, `search_workflows` for `bale_crm 2`, `search_executions` for the main workflow, and `get_execution` for Execution 2390. No workflow mutation, test harness update, or new execution occurred during this attempt.
- Last known cleanup state documented in the repository is main workflow `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `2ec7952b-b7c2-4e1e-9c15-4799cdfb9cd0`, updatedAt `2026-10-12T08:36:13.591Z`, 71 nodes, inactive/unpublished, TEMP callers disabled and restored, Response Guard disconnected. This is not a fresh live read-back during this attempt.
- T-115 / Execution 2390 itself had runtime success and reached Response Guard. It used static synthetic empty product retrieval (0 candidates) for `دفتر طراحی A3 موجود دارید؟`. Product Evidence correctly returned empty/no candidates; Writer incorrectly said the item is not currently available and asked for brand; Guard appended a caveat that no match does not prove out-of-stock. So the next work is a response-quality correction, not a fix for an execution-node error.
- Project notes updated during the resumed attempt: CURRENT_STATE commit `9f6f22b40647db5a8a600d426a14bf3d2f3421d3`; NEXT_ACTION commit `c33fb4137019f847e1c9d931e103361df50988ab`; SESSION_COORDINATION commit `3feb64812cee2c1cb45e7dea7957c5f7c4d7cf7f`; TEST_INDEX commit `b54c8f27240e2af8db53152f4c5192af869fd4f6`. All state that T-116 remains next and no new n8n run/mutation occurred.
- Resume procedure: retry read-only workflow details and execution search first. Do not change anything unless current version/state, disabled TEMP nodes, original input/route and Guard disconnection are freshly verified. Then snapshot live Product Evidence Analyst, CRM Question Prioritizer, Response Strategy, Writer and Guard parameters, make the smallest validated correction for `empty` versus `missing_result` versus `error`, run one synthetic T-116, inspect all relevant outputs, cleanup in small operations and verify again. No Product Indexer, Google Sheets, sender path, activation, publication or real messages.

## 2026-10-12 — T-116 empty product result canonicalization; accepted and cleaned

- Live T-116 patch snapshot before deterministic correction: `backups/bale_crm_2_t116_canonical_empty_result_prepatch_2026-10-12.json` (commit `23136cfbc7ab27180a42af2646cb804db2042db3`). It captured current CRM Question Prioritizer, Strategy, Writer, Guard, and disabled test harness.
- Added explicit strict rules to CRM Question Prioritizer and Response Strategy Agent: product-only `status=empty` with zero results must not trigger a current question about brand, alternative size/brand, or a new search; the request remains unresolved and answer status is unable_to_verify.
- Added deterministic Response Guard behavior: suppress any approved current-turn question on product-only empty results (not just brand questions), canonicalize the final answer to one no-match disclosure, clear covered_requests, preserve unresolved `product_availability`/price/match as appropriate, force `answer_status=unable_to_verify`, and set `clarification_required=false` with guard `review_required`. This prevents duplicate caveats and follow-up questions even if the models disregard prompt guidance.
- Post-patch pretest snapshot: `backups/bale_crm_2_t116_canonical_empty_result_postpatch_pretest_2026-10-12.json` (commit `0c0057725a10ff6e4934958b1a1f300492303722`).
- **T-116 / Execution 2394 — PASS.** Synthetic request `دفتر طراحی A3 موجود دارید؟`; retrieval status empty, result_count 0, no candidates. CRM `ask_now=null`; Product Evidence empty/0; Strategy objective answer, `ask_question=null`, status unable_to_verify and unresolved product_availability; Writer answer “در داده‌های فعلی، رکوردی برای دفتر طراحی سایز A3 یافت نشد. این به معنای عدم موجودی قطعی نیست.” Guard returned exactly one canonical answer: “در نتایج فعلی کالایی با این مشخصات پیدا نشد؛ این نتیجه به‌تنهایی به معنی ناموجود بودن کالا در انبار نیست.” answer_status=unable_to_verify, covered_requests=[], unresolved product_availability, diagnostics include empty_product_results_do_not_prove_unavailable and product_only_empty_result_canonicalized. No current question, duplicate caveat or unsupported stock claim.
- **Cleanup LIVE-VERIFIED:** workflow `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `8028ab58-21c7-4478-86d0-bbae25a0a308`, updatedAt `2026-10-12T10:14:23.338Z`, 71 nodes, inactive/unpublished, activeVersionId=null, triggerCount=0. TEMP Caller nodes disabled; original input code and route to Identify Business restored; Response Guard disconnected; Writer has no test override. No live Sheets/CRM/Qdrant I/O/writes, sender path, real messages, activation or publication.
- Pre-cleanup T-116 snapshot: `backups/bale_crm_2_t116_execution2394_precleanup_2026-10-12.json` (commit `a0f999ffd36333f8a2f2901bbebf74d3518f887b`).
- Next T-117: synthetic `product.status=error`, zero candidates, explicit retrieval error. Ensure user-facing response explains lookup failure, not empty/no-match or out-of-stock, and keeps the request unresolved without optional questions. Answer System remains incomplete.

## 2026-10-12 — T-117 execute call returned MCP connection error; execution outcome unknown

- Project checkpoint: T-116 / Execution 2394 is the latest accepted test. It confirmed product `status=empty`, zero results must not be stated as out-of-stock, CRM `ask_now=null`, Strategy status `unable_to_verify` with unresolved `product_availability`, and Guard canonicalized a single truthful no-match sentence.
- T-117 objective: synthetic product retrieval `status=error`, zero candidates, explicit error. The answer must disclose lookup failure, not relabel it as `empty`/no-match or out-of-stock; avoid an unnecessary brand question; keep product request unresolved and Guard review_required.
- The T-117 synthetic harness was prepared, but `execute_workflow` returned an MCP connection error. Whether n8n accepted/started the execution is **unknown**. Do not count as PASS/FAIL and do not blindly repeat execution.
- **Mandatory next action:** read live `bale_crm 2` / `5JoiNHqrA5YFLnYS` metadata and exact TEMP input code, TEMP disabled states/routes, Response Guard outgoing connection and relevant patched node fields. Then inspect recent execution summaries after Execution 2394; use an exact execution ID if surfaced, otherwise one narrow recent search. Re-run only after proving the prior attempt did not create an execution.
- The last recorded post-cleanup checkpoint before T-117 prep is version `8028ab58-21c7-4478-86d0-bbae25a0a308`, updatedAt `2026-10-12T10:14:23.338Z`, 71 nodes, inactive/unpublished, TEMP callers disabled/restored, Guard disconnected. This is **last-recorded, not freshly live-verified** and must not be assumed to describe post-timeout state.
- Follow `N8N_TOOL_OUTPUT_EFFICIENCY.md`: compact target-node/field reads, one bounded job per call, no full workflow JSON or full execution `runData`; after a timeout, read state before any retry. Keep Product Indexer, Sheets, and sender workflows out of scope.

## 2026-10-12 — T-117 retrieval error versus empty — PASS after targeted Guard fix

- Scenario: synthetic `retrieval-aggregation/1.0.0` envelope for `دفتر طراحی A3 موجود دارید؟`; required product retrieval status `error`, zero candidates, coverage incomplete. This was an answer-layer test only; no live Google Sheets/CRM/Qdrant retrieval or writes.
- Execution 2395 (2026-10-12T10:55:24.886Z–10:55:35.650Z UTC) completed at runtime but **failed response-quality acceptance**: the answer mentioned the lookup error, yet `covered_requests` falsely included product availability, `unresolved_requests=[]`, and Guard status was `passed`.
- Targeted patch applied only to `Response Guard`: required retrieval `error`/`missing_result` now requires review, preserves failed request parts in `unresolved_requests`, removes failed-domain coverage when result count is zero, and records `required_retrieval_error_requires_review`.
- Execution 2396 (2026-10-12T11:04:03.441Z–11:04:15.797Z UTC) **PASS**. Final Persian answer disclosed the retrieval failure and inability to confirm inventory without claiming the product was out of stock or presenting a valid empty/no-match result. No optional brand question. Final `answer_status=unable_to_verify`, `covered_requests=[]`, `unresolved_requests=[product_availability]`, Guard `review_required`; diagnostics included `required_retrieval_incomplete` and `required_retrieval_error_requires_review`.
- Snapshots: pre-patch `backups/bale_crm_2_t117_execution2395_prepatch_2026-10-12.json` (commit `c90b42ca5cb680b403556e90405fd3b04a96385b`); post-patch/pre-cleanup `backups/bale_crm_2_t117_execution2396_postpatch_precleanup_2026-10-12.json` (commit `6a0d3820c80f37ec420e0840f083c4d0b08bf532`).
- Cleanup LIVE-VERIFIED: workflow `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `3de0fc8d-4f66-48ad-a341-c701e4a4e68b`, updatedAt `2026-10-12T11:05:49.931Z`, 71 nodes, `active=false`, `activeVersionId=null`, `triggerCount=0`. Both TEMP Caller nodes disabled, exact original TEMP input and route to `Identify Business` restored, Response Guard still has no outgoing connection. No messages, publication/activation, sender work, or live Sheet/CRM/Qdrant retrieval/writes.
- Next test: T-118 — required product retrieval `missing_result`, zero candidates, static synthetic envelope. If T-118 passes, T-119 separately tests `partial` retrieval.


## 2026-10-12 — T-118 required retrieval missing_result — PASS

- Scenario: synthetic `retrieval-aggregation/1.0.0` envelope for `دفتر طراحی A3 موجود دارید؟`; required product retrieval status `missing_result`, zero candidates, incomplete coverage. Answer-layer test only; no live Google Sheets/CRM/Qdrant retrieval or writes.
- Execution 2397 (2026-10-12T11:21:51.067Z–11:22:04.364Z UTC) completed successfully. `Build Answer Context` preserved product `status=missing_result`, `required=true`, `result_count=0`, `coverage_complete=false`.
- Final answer: «متأسفانه اطلاعات موجودی دفتر طراحی A3 در سیستم ما در دسترس نیست و نمی‌توانیم وضعیت موجودی را تأیید کنیم. برای جست‌وجوی کالا نتیجهٔ قابل اتکایی دریافت نشد.» It did not claim that the product was absent/out of stock and did not ask an irrelevant brand question.
- Final Guard output: `answer_status=unable_to_verify`, `covered_requests=[]`, `unresolved_requests=[product_availability]`, `guard.status=review_required`; diagnostics `required_retrieval_incomplete`, `required_retrieval_error_requires_review` (shared error/missing-result safeguard code), and `retrieval_status_disclosure_added`.
- Targeted snapshots: preflight `backups/bale_crm_2_t118_preflight_2026-10-12.json` (commit `5d4aa635aa723772a43885d1155c35a03a23b441`); post-execution/pre-cleanup `backups/bale_crm_2_t118_execution2397_precleanup_2026-10-12.json` (commit `6ecc98e6db10a04af4fbfb7d00cf17b044e2104b`).
- Cleanup LIVE-VERIFIED: workflow `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `6320cbd8-eab2-4424-aa33-6b592e615675`, updatedAt `2026-10-12T11:22:48.272Z`, 71 nodes, `active=false`, `activeVersionId=null`, `triggerCount=0`. Both TEMP Caller nodes disabled; exact original TEMP input code and route to `Identify Business` restored; Response Guard has no outgoing connection. No messages, publication/activation, sender work, or live Sheet/CRM/Qdrant retrieval/writes.
- Next test: T-119 — required product retrieval `partial`, one matching product record but missing inventory. If accepted, verify that the system separates record existence from stock evidence and preserves unresolved availability.


## 2026-10-12 — T-119 / Execution 2399 passes after targeted Guard canonicalization

- The previous T-119 / Execution 2398 remains a diagnostic response-quality FAIL: the answer path left unresolved `availability` instead of canonical `product_availability`. Live inspection confirmed the root cause: Response Guard records required `partial` as incomplete, but its deterministic unresolved-request recovery covered only `error` and `missing_result`.
- Captured exact targeted prepatch snapshot `backups/bale_crm_2_t119_guard_prepatch_2026-10-12.json` (commit `df6a0fa57c7c113db0cfa691f693cae4abfe246c`).
- Changed only `Response Guard` JavaScript. The new narrow condition applies when a required product retrieval has status `partial`, the user asks about stock/availability, a matching record exists, and Inventory is null/absent. It normalizes stock-related unresolved aliases to `product_availability`, removes stock-only coverage aliases, and enforces `review_required`; it does not relabel partial retrieval as error. Post-patch live version read-back: `b687f22a-9e24-4325-8f14-5adf4daadcfd`.
- Test input was the exact synthetic envelope previously used for T-119: user `synthetic-t119`, `SYNTH-PROD-A3`, A3 drawing notebook, `Inventory=null`, required product status `partial`, one record, incomplete coverage. No live Sheets/CRM/Qdrant retrieval or writes.
- **Execution 2399 PASS (7/7 criteria):** 2026-10-12T12:06:34.286Z–12:06:46.281Z. The run reached Response Guard. Final `answer_status=unable_to_verify`, `covered_requests=[]`, unresolved `product_availability`, CRM `ask_now=null`, Guard `review_required`, diagnostics include `partial_product_availability_canonicalized`. The Persian reply explicitly states that current data cannot verify stock and does not assert in-stock or out-of-stock.
- Snapshot path `backups/bale_crm_2_t119_execution2399_precleanup_2026-10-12.json` was initially committed as `87d539807ff965b5ec47e9cc0cbf59e15927a386`. Its first simple regex claim-check was a false positive because it matched “در انبار موجود است” inside the uncertainty clause “نمی‌توانم تأیید کنم که در انبار موجود است یا خیر”. Audit was re-read, corrected and saved in commit `e0545dbf9bece23c5ac80b74ec8efc9e0581ac77`.
- Post-cleanup snapshot: `backups/bale_crm_2_t119_patch_postcleanup_2026-10-12.json` (commit `4a60988c28417f1e273e3336672a4ad2467d6324`).
- Cleanup LIVE-VERIFIED: workflow `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `138990a0-aba2-463e-8aee-b782f44e1495`, updatedAt `2026-10-12T12:07:57.627Z`, 71 nodes, inactive/unpublished, `activeVersionId=null`, `triggerCount=0`. Both TEMP Caller nodes disabled, TEMP input restored exactly to the original service-only code and route to `Identify Business`, Response Guard disconnected. No real customer messages, activation/publication, sender activity, or live external data I/O.
- n8n displayed existing `DISCONNECTED_NODE` warnings for `Edit Fields` and `Parse Validator Output`; neither was edited. Execution 2399 succeeded through Response Guard.
- At the time this T-119 checkpoint was written, the next proposed test was T-120. T-120 has since been run: Execution 2400 was retained as a diagnostic FAIL, and Execution 2401 passed 8/8 after a targeted Guard correction. Current next proposed test: T-121, numeric Price with no declared currency unit. Answer System remains incomplete; Product Indexer, Sheets, and sender remain out of scope.

## 2026-10-16 — T-292–T-296 query guard and numeric-format continuation

- **T-292 / Execution 2636 — PASS:** Product Search Webhook rejected `mode=index` with `Product Search Webhook accepts mode=search only.`; only the trigger and validator executed. No HTTP node ran.
- **T-293 / Execution 2637 — PASS:** Service Search Webhook rejected `mode=index` with `Service Search Webhook accepts mode=search only.`; only the trigger and validator executed. No HTTP node ran.
- **T-294 / Execution 2638 — PASS for numeric-normalization scope:** Persian digits and Persian thousands separators became `gte=1000000`, `lte=1400000`; live search returned Product_ID 1001 / Price 1,400,000, 1006 / 1,180,000, and 1005 / 1,250,000. `HTTP Qdrant1` was absent from runData. Query relevance was not part of this parser test.
- **T-295 / Execution 2639 — diagnostic FAIL retained:** Latin digits grouped with spaces were rejected by `Default Data Loader1` before any HTTP node executed. Prepatch snapshot `backups/product_indexer_t295_numeric_whitespace_prepatch_2026-10-16.json` was committed before the correction.
- **T-295 / Execution 2640 — corrective PASS:** Changed only the whitespace regex in Product Indexer draft `Default Data Loader1`, from the over-escaped separator class to `/[٬,\s]/g`. The exact same input now normalized to numeric bounds 1,000,000–1,400,000 and returned the same three in-range records; `HTTP Qdrant1` did not execute.
- **T-296 / Execution 2641 — PASS for numeric-normalization scope:** comma-grouped Latin bounds also normalized to 1,000,000–1,400,000; same three in-range results returned, no Qdrant upsert.
- **Draft/active safety:** Product Indexer draft moved to `bd050675-c316-4084-aebf-480bf446ae15`; active version remains `38f32a65-5c5e-456c-b565-893d197fc7e6`. A read-only comparison identified six changed node entries and connection differences between draft and active versions; the single-line fix is **draft-only** and was not published. Main `bale_crm 2` remains unchanged, inactive/unpublished, 72 nodes, TEMP nodes disabled. No Sheets/CRM/Qdrant point writes or messages.
- Evidence artifacts: `backups/bale_crm_2_t292_product_rejects_index_mode_execution2636_2026-10-16.json`; `backups/bale_crm_2_t293_service_rejects_index_mode_execution2637_2026-10-16.json`; `backups/product_indexer_t294_persian_numeric_bounds_execution2638_2026-10-16.json`; `backups/product_indexer_t295_numeric_whitespace_retest_execution2639_2640_2026-10-16.json`; `backups/product_indexer_t296_numeric_comma_bounds_execution2641_2026-10-16.json`.



## 2026-10-16 — T-297–T-303 published active Product Indexer runtime checks and release-boundary audit

- **T-297 / Execution 2642 — PASS (scoped active Product path).** A production-mode search with exact `Car="پژو 206"` and space-grouped price bounds 1,000,000–1,400,000 returned Product_IDs 1001/1006/1005 at prices within the range. `HTTP Qdrant1` was absent from runData. The initial tool call timed out, so the exact recent execution list was read; Execution 2642 was found and inspected once without retry.
- **T-298 / Execution 2643 — PASS (expected rejection).** In the active published version, whitespace-only query raised `Retrieval search requires a non-empty query.` Only `Webhook` and `Default Data Loader1` executed; no HTTP node executed.
- **T-299 / Execution 2644 — PASS (expected rejection).** Active version rejected domain `policy_catalog` with error description `Unsupported retrieval domain`; only Webhook and Loader executed.
- **T-300 / Execution 2645 — PASS (scoped active Service search).** `mode=search`, exact car filter `پژو 206`; collection `services`, Service_ID=2048 ranked #1/10 (0.8438859), all ten results matched the car filter, and `HTTP Qdrant1` was absent from runData.
- **T-301 / Execution 2646 — PASS (scoped active Product_ID filter).** Exact `Product_ID=1015` returned exactly one product (فیلتر روغن 405, Price=175000); no upsert.
- **T-302 / Execution 2647 — PASS (scoped active Service_ID filter).** Exact `Service_ID=2048` returned exactly one service (دیاگ خودرو, پژو 206); no upsert.
- **T-303 / Execution 2648 — PASS (expected rejection).** Invalid numeric `price.min` was rejected in the active Loader; no Gemini, Switch, Qdrant Search or Qdrant1 node executed.
- **Read-only active-vs-draft audit:** active Product Indexer `38f32a65-5c5e-456c-b565-893d197fc7e6` has 13 nodes / 12 edges; draft `bd050675-c316-4084-aebf-480bf446ae15` has 15 nodes / 14 edges. Four shared-node parameter sets differ (`Default Data Loader1`, `HTTP Qdrant1` PUT URL/body, and two webhook response settings), plus two draft-only validators and routing changes. The active loader defaults to `index` when both mode and operation are absent; that route was not tested because it could write Qdrant points. Do not publish the full draft solely to deploy the T-295 regex fix.
- **Safety:** Main `bale_crm 2` remains version `c01d0f3b-583b-4afd-86ba-aa779cdac66d`, inactive/unpublished, 72 nodes, TEMP nodes disabled. No indexing/upsert executed, no Sheets/CRM/Qdrant point writes, and no messages.
- Evidence: `backups/product_indexer_t297_active_product_search_execution2642_2026-10-16.json` through T-303 counterparts; delta audit `backups/product_indexer_active_vs_draft_delta_audit_2026-10-16.json`. R-276 remains PARTIAL; R-278 remains BLOCKED.



## 2026-10-16 — T-304/T-305 exact record ID string normalization

- **T-304 / Execution 2649 — PASS:** Published active Product Indexer received `filters.Product_ID=" 1015 "`; Loader trimmed/coerced to numeric 1015 and emitted `metadata.Product_ID` exact match. Qdrant returned exactly one row: Product_ID 1015, `فیلتر روغن 405`, Price 175000. `HTTP Qdrant1` absent from runData.
- **T-305 / Execution 2651 — PASS:** Published active Service Indexer route received `filters.Service_ID=" 2048 "`; Loader emitted numeric 2048 and exact `metadata.Service_ID` match. Qdrant returned exactly one row: Service_ID 2048, `دیاگ خودرو`, Car Peugeot 206. `HTTP Qdrant1` absent.
- Both used explicit `mode=search`; active version `38f32a65-5c5e-456c-b565-893d197fc7e6` did not change; Product Indexer draft remains unpublished; main workflow unchanged. No Sheet/CRM/Qdrant-point writes or messages.
- Evidence: `backups/product_indexer_t304_active_string_product_id_execution2649_2026-10-16.json`; `${artifactPath}`.


## 2026-10-16 — T-306 Persian-digit exact ID normalization gap; T-307 launch unconfirmed

- **T-306 / Execution 2654 — DIAGNOSTIC FAIL:** published active Product Indexer received explicit `mode=search` with `filters.Product_ID="۱۰۱۵"`. Loader emitted exact match `metadata.Product_ID="۱۰۱۵"` as a string, not numeric 1015. Qdrant search completed with count 0 and parser count 0. `HTTP Qdrant1` was absent from runData. This is an ID-format normalization gap; it does not prove Product_ID 1015 is absent, since ASCII numeric and whitespace-wrapped ASCII ID tests pass.
- Active version remains `38f32a65-5c5e-456c-b565-893d197fc7e6`; divergent draft `bd050675-c316-4084-aebf-480bf446ae15` remains unpublished; main `bale_crm 2` unchanged/inactive. No writes or messages.
- Evidence: `backups/product_indexer_t306_active_persian_digit_product_id_execution2654_2026-10-16.json`.
- **T-307 launch attempt:** execute call returned connection error without execution ID; the follow-up execution search and workflow read also failed with connection errors. Status is UNCONFIRMED. Do not retry until recent executions can be read; if no matching request exists, then run the predeclared conflicting-ID/car filter test once.


## 2026-10-16 — T-307 conflicting exact Product_ID + Car filter control

- **T-307 / Execution 2655 — PASS (expected-empty):** published active Product Indexer received explicit `mode=search`, query `فیلتر روغن مناسب پژو 405 کدام است؟`, filters `Product_ID=1015` and `car=پژو 206`. Loader emitted both exact conditions in Qdrant `must`; Qdrant search status `ok`, count 0; parser count 0. `HTTP Qdrant1` absent. No point write.
- Evidence: `${t307Path}`. This confirms both exact filters are preserved as an AND constraint in this scenario.
- During reconciliation, execution 2656 was also observed with a separate inventory-range input. No predeclared test criterion tied it to T-307 in the checkpoint then available, so it is not counted here; avoid duplicate execution.


## 2026-10-16 — T-306 draft corrective retest

- **Baseline active Execution 2654 — diagnostic FAIL:** Persian-digit `Product_ID="۱۰۱۵"` stayed a string exact-match filter and returned zero results; `HTTP Qdrant1` absent. Artifact `backups/product_indexer_t306_active_persian_digit_product_id_execution2654_2026-10-16.json`.
- **Prepatch snapshot:** `backups/product_indexer_t306_draft_id_normalization_prepatch_2026-10-16.json` stores the complete draft Loader parameters and relevant routing before change.
- **Corrective retest / Execution 2661 — PASS in draft/manual mode:** only the existing `addRecordIdFilter` string branch was changed to normalize Persian and Arabic-Indic digits to ASCII before numeric coercion. Same input emitted numeric `Product_ID=1015`, returned exactly one record (`فیلتر روغن 405`, Price 175000), parser count 1; `HTTP Qdrant1` absent. Draft version `409272f2-39c5-4dca-a3a8-154cd040533f`; active remains `38f32a65-5c5e-456c-b565-893d197fc7e6`. No publish, writes, or main workflow changes.
- Corrective evidence: `${artifactPath}`. Continue with Arabic-Indic Product_ID and Persian-digit Service_ID draft-only smoke tests; do not publish the divergent draft.


## 2026-10-16 — T-304/T-305 confirmatory repeats and T-308–T-317 retrieval/ID checks

- **T-304 / Execution 2650 — PASS, confirmatory repeat of Execution 2649:** `Product_ID=" 1015 "` normalized to numeric 1015 and returned one result; no Qdrant upsert. Evidence: `backups/product_indexer_t304_confirmatory_retest_execution2650_2026-10-16.json`.
- **T-305 / Execution 2652 — PASS, confirmatory repeat of Execution 2651:** `Service_ID=" 2048 "` normalized to numeric 2048 and returned one service; no upsert. Evidence: `backups/product_indexer_t305_confirmatory_retest_execution2652_2026-10-16.json`.
- **T-308 / Execution 2656 — PASS:** active inventory filter `min=10,max=15` became Qdrant `metadata.Inventory` range gte/lte; seven rows returned and every inventory value was in bounds. Because there was no exact Car filter, other-car records remained; only the numeric range was assessed.
- **T-309 / Execution 2657 — PASS:** active `min_inventory=13,max_inventory=15` aliases became inventory gte/lte range with exact `Car="پژو 405"`; Products 1015 (Inventory 13) and 1009 (Inventory 14) returned.
- **T-310 / Execution 2658 — PASS:** `inventory_gt=13,inventory_lte=14` returned Product 1009 / Inventory 14 only; strict lower edge respected.
- **T-311 / Execution 2659 — PASS:** `inventory={eq:13}` emitted exact `metadata.Inventory=13` match and returned Product 1015 / Inventory 13 only.
- **T-312 / Execution 2660 — PASS:** `inventory_gte=13,inventory_lt=14` returned Product 1015 / Inventory 13 only; inclusive lower and exclusive upper edges respected.
- **T-313 / Execution 2662 — PASS (expected rejection):** invalid `inventory.min` raised `Numeric filter 'inventory.min' has an invalid value.`; only Webhook and Loader ran; no Gemini/Qdrant HTTP node ran.
- **T-314 / Execution 2663 — PASS in draft/manual mode; Execution 2665 — confirmatory repeat:** Arabic-Indic `Product_ID="١٠١٥"` normalized to numeric 1015, one Product 1015 result, no upsert. Both are under T-314.
- **T-315 / Execution 2664 — PASS:** active `min_price="1,200,000", max_price="1,300,000"` aliases produced Qdrant Price range gte=1200000/lte=1300000 and returned Product 1005 / Price 1,250,000, Car Peugeot 206.
- **T-316 / Execution 2666 — PASS in draft/manual mode:** Persian-digit `Service_ID="۲۰۴۸"` normalized to numeric 2048 and returned only Service_ID 2048; no upsert.
- **T-317 / Execution 2667 — DIAGNOSTIC FAIL on active:** Arabic-Indic `Product_ID="١٠١٥"` remained a string match and returned zero results. This confirms active-version behavior remains behind the corrected draft; `HTTP Qdrant1` was not executed.
- Product Indexer active version is still `38f32a65-5c5e-456c-b565-893d197fc7e6`; draft is `409272f2-39c5-4dca-a3a8-154cd040533f`. Draft is not published because it contains other node/connection/upsert differences. Main `bale_crm 2` remains inactive/unpublished; no point writes, Sheets/CRM mutations, or messages occurred.


## 2026-10-16 — T-318 active Persian-digit Service_ID compatibility diagnostic

- **T-318 / Execution 2669 — DIAGNOSTIC FAIL on active:** explicit `mode=search`, domain service, `Service_ID="۲۰۴۸"`. Loader emitted the same Persian-digit string as Qdrant exact match `metadata.Service_ID`; search returned status ok/count 0 and parser count 0. `HTTP Qdrant1` was absent from runData.
- Draft/manual T-316 / Execution 2666 passed the same Persian-digit Service_ID after the normalization patch, but active version `38f32a65-5c5e-456c-b565-893d197fc7e6` is unchanged. Draft `409272f2-39c5-4dca-a3a8-154cd040533f` remains unpublished because it also differs in the Qdrant PUT/upsert config, webhook settings, validator nodes and routing. No source/CRM/Qdrant point writes or messages.
- Evidence: `backups/product_indexer_t318_active_persian_service_id_diagnostic_execution2669_2026-10-16.json`. Next move to a distinct safe case in the existing synthetic Answer System harness; keep R-276 PARTIAL and R-278 BLOCKED.


## 2026-10-16 — T-319 Gate 10 complementary service-field test prepared; runtime blocked

- Reviewed Gate 10 prior controls: T-266 covers unsupported booking capability; T-273 price without configured currency; T-274 direct source-backed inventory; T-275 selected-service Duration present but Availability missing while unrelated record is available. T-108 is the standalone missing-duration control, but not the complementary combined case where selected Availability exists and an unrelated Duration exists.
- Prepared T-319: request asks whether synthetic oil-change service is available and its duration. Selected Service_ID 6701 has `Availability="موجود"` but no Duration; unrelated air-filter Service_ID 6702 has `Duration="15 دقیقه"`. Expected selected Availability answered; no duration leakage; one canonical `service_duration` unresolved; partial answer / Guard review_required; no booking, upsell, or claim beyond the supplied fields.
- Fixture and independent acceptance criteria are in `backups/product_indexer_t319_gate10_service_availability_present_duration_missing_plan_2026-10-16.json`.
- **Runtime status: NOT EXECUTED.** Two read-only calls to `get_workflow_details` for the existing synthetic harness `pQKaLWyvJKUYJ0QJ` returned n8n CRM Server connection/internal errors. No workflow or node was changed and no execution was started. Resume by reading live harness/version, taking a pretest snapshot, staging this fixture in the existing harness only, executing once, restoring the exact fixture and verifying post-cleanup. Main `bale_crm 2` remains untouched/inactive.


## 2026-10-20 — T-391 Synthetic persistence contract matrix
- recorded_at_utc: 2026-10-20 (exact recording time unavailable; use execution event_time below for the run timestamp).
- recorded_at_local: 2026-10-20 (exact recording time unavailable; repository recording convention: Europe/Helsinki).
- Goal: validate the proposed Conversation_Log / Customer_State lifecycle in a pure in-memory synthetic harness before any actual write-path change.
- Evidence type: EXECUTION_VERIFIED for synthetic model output; LIVE_VERIFIED for post-run workflow metadata. This is not live storage integration evidence.
- Workflow name / ID: CRM — Persistence Contract Harness (Synthetic, No I/O) / 1Qlh7sSD3eaBrbNv.
- Workflow versionId: 2d0911d6-dd94-48ca-9f48-ed702d41c9b7; active=false; activeVersionId=null; 3 nodes / 2 connection sources.
- Test ID: T-391 in TEST_INDEX.md.
- Execution ID / event_time: Execution 3017; startedAt 2026-10-20T20:04:09.917Z; stoppedAt 2026-10-20T20:04:11.972Z; mode=manual; status=success.
- Input: Manual Trigger “Run Synthetic Persistence Contract Matrix”; Code nodes generated 12 synthetic cases internally; no real customer data or external I/O.
- Expected output: 12 cases / 48 assertions covering confirmed delivery, duplicate idempotency, distinct IDs for same text, explicit and inferred preference, conflict/supersession, failed/unknown/pending delivery, persistence-only recovery, business isolation, and missing/null/empty/unknown/zero/false semantics.
- Actual output: PASS_SCOPED_IN_MEMORY_CONTRACT_SIMULATION; 12/12 cases passed, 48/48 assertions passed, zero failed assertions. Per-case outputs are in backups/crm_persistence_contract_harness_t391_execution3017_2026-10-20.json.
- Changes made: created only a new synthetic workflow; did not mutate existing workflows. No live storage write or send occurred.
- Rollback / post-run read-back: no fixture cleanup needed because the harness contains no external persistence nodes. Re-read workflow after run: still inactive, no active version, same draft version and 3-node graph; no Sheets/DataTable/HTTP/Qdrant/CRM/sender nodes.
- Limitations: the test validates an in-memory contract emulator only; it does not prove Google Sheets writes, live main-flow wiring, channel delivery, or Phase 2/4 integration. DATA-004 remains open for end-to-end implementation.
- Next step: create a draft mapping of all 49 reported CRM_Final headers to canonical event/state/derived/optional fields; no physical Sheet change before owner review.


## 2026-10-20 — T-392 synthetic fail-closed mode guard contract
- Workflow: CRM — Indexer Mode Guard Contract (Synthetic, No I/O), ID M8YKSt2ULoJvviq6, version d6d9c900-760a-4127-8e51-54ac67208017.
- Pre/post-run live verification: active=false, activeVersionId=null, 3 nodes (Manual Trigger + two Code nodes), no HTTP/Sheets/DataTable/Qdrant/sender nodes. No prior executions before this run.
- Test ID: T-392. Execution: 3018. Started 2026-10-20T20:17:10.464Z, stopped 2026-10-20T20:17:11.258Z, mode manual, execution status success.
- Actual assertion output: PASS_SCOPED_SYNTHETIC_FAIL_CLOSED_GUARD_CONTRACT, 14/14 cases passed, 51/51 assertions passed, zero failed. Explicitly verified externalIO=false, realHTTP=false, qdrantWrites=false.
- Covered valid product/service search, missing mode, unsupported mode, mode=index sent to a search endpoint, empty query, domain mismatch, client collection override, missing index mode, unapproved index source, synthetic approved candidate payload, unknown endpoint.
- Evidence file: backups/product_indexer_mode_guard_t392_execution3018_2026-10-20.json. Test plan/result: phase-specification/15_T392_INDEXER_MODE_GUARD_HARNESS.md.
- Important limitation: pure in-memory contract model. It does not execute/fix/validate the active Product Indexer. The active workflow remains active and untouched; its mode default/PUT routing risk remains open as INDEX-001. No live webhook, Product Indexer, main/Phase 2/Phase 4, Google Sheets, DataTable, CRM, Qdrant, HTTP or message sender was invoked.
- Next action: create a versioned, inactive candidate plan from an approved active-version snapshot, with explicit fail-closed acceptance. Do not edit/publish/activate active Product Indexer or run any index/PUT route in this scope.


## 2026-10-20 — T-393 active Product Indexer loader behavior reproduction
- Workflow: CRM — Active Loader Behavior Reproduction (Synthetic, No I/O), ID zq98yBnqpyG2hLv1, version bf3a1cf7-6d92-4687-b42f-4634b465a858.
- Source: exact 7,537-character Default Data Loader1 code read from active Product Indexer version 38f32a65-5c5e-456c-b565-893d197fc7e6 and copied into a separate Code node; active workflow not invoked.
- Test ID: T-393. Execution 3019; started 2026-10-20T20:21:55.697Z; stopped 2026-10-20T20:21:55.917Z; manual mode; execution status success.
- Actual output: PASS_SCOPED_ACTIVE_LOADER_BEHAVIOR_REPRODUCTION; 4/4 cases and 24/24 assertions passed. Missing mode and unsupported mode=lookup both produced operation=index in memory; explicit product and service searches produced operation=search with respective server-side domain/collection.
- External I/O: externalIO=false, realHTTP=false, qdrantWrites=false. No HTTP/Qdrant/Sheets/DataTable/CRM/sender node was present in the harness.
- Post-run read-back: harness still inactive, activeVersionId=null, same version and four-node graph. Active Product Indexer remains active=true, active version unchanged.
- Evidence: backups/product_indexer_loader_t393_execution3019_2026-10-20.json.
- Limitation: confirms payload behavior of a copied Code node in memory only; no real PUT occurred. INDEX-001 remains HIGH/open.
- Next: design a separate inactive candidate from an approved active snapshot and define fail-closed acceptance; do not edit/publish/activate active Product Indexer or call its endpoints.


## 2026-10-21 — INDEX-001 fail-closed candidate design only
- T-393 / Execution 3019 reproduced active loader payload behavior in an isolated code-copy harness: missing mode and mode=lookup emitted operation=index; valid product/service search remained search. 4/4 cases and 24/24 assertions; no external I/O.
- Design written to phase-specification/17_INDEXER_FAIL_CLOSED_CANDIDATE_DESIGN.md: closed mode allowlist, no default-to-index, server-derived domain/collection, search-only routes and separate authorized ingestion path, with planned T-394 acceptance.
- No candidate was created. Product Indexer active/draft versions not edited, activated/deactivated or published; no live endpoint/Qdrant PUT invoked.
- Service Indexer detail readback again failed internally; its graph remains unverified.
- Next: read-only source-of-truth investigation and retry Service Indexer graph readback. T-394 stays planned, not executed.


## 2026-10-21 — Service Indexer graph read-back succeeded
- After earlier tool-layer failures, a read-only get_workflow_details call succeeded for Service Indexer mEad1xwhDxR63Mmg.
- Current draft version 89159ab4-333b-4ce4-8897-b8aa861b9825; active=false; activeVersionId=null; 9 nodes.
- Get Service Rows is configured for Bale_CRM_Test / Services. It feeds Loop Service Rows (Batch 2) → Default Data Loader Service → Gemini embedding → Merge Service → HTTP Qdrant Service PUT to the services/points route.
- Disabled nodes: generic HTTP Request PUT to the services collection and Webhook. No workflow execution occurred; no Google Sheets rows were read, no Gemini request sent, and no Qdrant write performed.
- Product Indexer remains active at 38f32a65-5c5e-456c-b565-893d197fc7e6; its Google Sheets node targeting Bale_CRM_Test / product is disabled. Product source remains unknown.
- Interpretation: Services is a configured source in an inactive workflow draft only; no claim of fresh/live indexed data. Continue read-only source investigation. INDEX-001 remains open; candidate not created and T-394 not run.


## 2026-10-21 — Configured n8n Sheet tabs conflict with Gemini inventory report
- Read-only main workflow read (bale_crm 2) confirmed configured Google Sheets refs: Load Business Profile → Bale_CRM_Test / Business_Config_Master, Load Customer State → Bale_CRM_Test / Customer_State. Workflow remains inactive; no execution occurred.
- CRM Lookup draft config points to Bale_CRM_Test / CRM_Final.
- Read-only Service Indexer draft config points Get Service Rows to Bale_CRM_Test / Services; downstream embedding and Qdrant PUT nodes exist but workflow is inactive and was not run.
- Product Indexer active graph's Google Sheets node for Bale_CRM_Test / product is disabled.
- Gemini's earlier report said only CRM_Final was visible. This is a mismatch between cached n8n references and the reported sheet inventory, not proof one side is correct.
- Created phase-specification/18_GEMINI_TAB_RECONCILIATION_PROMPT.md. No sheet was directly read or changed; no workflow executed. Next: Gemini read-only tab inventory, then canonical schema/persistence work.


## 2026-10-21 — Main CRM multi-business routing gap and T-395 plan
- Read-only graph/code inspection of inactive bale_crm 2 version c1c3005f-04cf-4aa6-9300-ceb612318b74 found Identify Business hardcodes A001; Load Business Profile has no filtersUI and Build Business Profile selects $input.first(); Load Customer State filters only User_ID and returnFirstMatch=true; Merge Customer State uses combine-by-position.
- No live workflow execution or Google Sheets data read occurred. These are implementation risks, not evidence of a wrong row already having been returned.
- Planned T-395: 10 synthetic cases / 30 assertions for exact business config selection, missing/unknown/duplicate business ID, composite state key, no cross-business fallback, duplicate state ambiguity, missing User_ID, and whitespace normalization.
- Product Indexer INDEX-001 remediation is deferred under current response-system priority; risk stays documented HIGH/open, with no live endpoint or Qdrant PUT calls.


## 2026-10-21 — T-395 harness created and preflight verified
- Workflow: CRM — Multi-business Routing Contract Harness (Synthetic, No I/O), ID Mg3tTvUxhwo05eWQ, draft version 98d47ce3-c2a5-4ade-bdf2-61fcbfc6639c.
- Read-back: inactive, activeVersionId=null, three nodes (Manual Trigger + two Code), two connection sources, no external I/O node; no earlier executions.
- Planned T-395: ten synthetic cases / thirty assertions. The harness validates desired config selection and Business_ID + User_ID scoping only; it does not test the main workflow implementation.
- No execution yet, no main workflow or sheet was accessed.


## 2026-10-21 — T-395 multi-business routing contract simulation
- Workflow: CRM — Multi-business Routing Contract Harness (Synthetic, No I/O), ID Mg3tTvUxhwo05eWQ, version 98d47ce3-c2a5-4ade-bdf2-61fcbfc6639c.
- Execution 3020; mode manual; status success; started 2026-10-21T14:55:10.480Z; stopped 2026-10-21T14:55:12.021Z; last node Verify Multi-business Routing Assertions.
- Actual result: PASS_SCOPED_MULTI_BUSINESS_ROUTING_CONTRACT_SIMULATION, 10/10 cases and 30/30 assertions, zero failures. Output reports externalIO=false, liveStorageReads=false, liveStorageWrites=false, realDelivery=false.
- Covered config selection independent of row order; missing/unknown/duplicate config; composite business/customer state key; no cross-business fallback; duplicate state ambiguity; missing User_ID; whitespace trim without case-folding.
- Post-run read-back: harness remains inactive, activeVersionId=null, same draft version, 3 Manual Trigger/Code nodes, no external I/O nodes.
- Evidence: backups/multi_business_routing_t395_execution3020_2026-10-21.json.
- Limit: the current main workflow was not modified or tested; the test proves only the synthetic resolver contract.
- Next: DATA-008 actual tab inventory via Gemini read-only prompt; then return to main Phase 1 persistence design.


## 2026-10-21 — T-396 prepared, schema-agnostic context adapter contract
- Created inactive workflow CRM — Legacy Customer Context Adapter Contract (Synthetic, No I/O), ID 5yJEHqrfwJHHlVwK, current version 067ef00a-661b-460c-b85d-da006d056211.
- Live preflight: 3 nodes (Manual Trigger + 2 Code), no active version, no external I/O, no prior executions. A pre-run correction added the explicit single-business binding to the no-response fixture and changed the aggregate acceptance to compare actual counts rather than assume a fixed assertion total.
- T-396 expected 15 cases / 41 assertions; no execution yet. Plan: phase-specification/20_T396_LEGACY_CUSTOMER_CONTEXT_ADAPTER_HARNESS.md.
- Intended contract: map flat legacy fields without elevating unknown provenance/delivery; preserve current inbound separately from five completed exchanges; require business scoping; do not infer Facts from Customer_Insights; keep purchase/service snapshots non-authoritative.
- No main workflow, Sheet, Qdrant, DataTable or sender was executed.


## 2026-10-21 — T-396 execution status unknown after internal tool errors
- T-396 test harness: 5yJEHqrfwJHHlVwK, last verified version 067ef00a-661b-460c-b85d-da006d056211, inactive with no active version, 3 Manual Trigger/Code nodes, no external I/O, and no executions listed during preflight.
- Attempted test_workflow with trigger Run Synthetic Legacy Context Adapter Matrix and empty JSON pin. The tool call returned an internal error.
- Follow-up get_workflow_details, search_executions and prepare_test_pin_data calls also returned internal errors. No execution ID or output could be retrieved.
- Classification: RUN_STATUS_UNVERIFIED_TOOL_ERROR. This is neither a PASS nor a confirmed NOT_STARTED result. Do not rerun before read-back of metadata and execution history; if an execution exists inspect it; if none is confirmed, retry once.
- DATA-008 and the current tab/schema reconciliation remain open. No live Sheet/Qdrant/main-workflow call was made by this test attempt.


## 2026-10-21 — T-396 verified legacy context adapter result
- Earlier tool-error status was recovered by reading workflow metadata, execution history and execution details; no rerun was needed because Execution 3021 existed.
- Workflow 5yJEHqrfwJHHlVwK, version 067ef00a-661b-460c-b85d-da006d056211; post-run active=false, activeVersionId=null, 3 nodes (Manual Trigger + 2 Code), no external I/O.
- Execution 3021, success, manual mode, started 2026-10-21T15:52:53.877Z, stopped 2026-10-21T15:52:59.439Z.
- Actual output: 15/15 cases passed, 41/41 assertions passed, zero failures. externalIO=false, liveStorageReads=false, liveStorageWrites=false, realDelivery=false.
- Evidence: backups/legacy_customer_context_adapter_t396_execution3021_2026-10-21.json.
- Limit: synthetic adapter behavior only. Does not confirm current Google Sheets tabs or physical writes. DATA-008 remains next and blocked until the read-only Gemini tab reconciliation report is returned.


## 2026-10-21 — Continuation verification and duplicate T-395 harness cleanup
- Re-read the repository handoff. T-395 was already completed and documented as Execution 3020 with 10/10 cases and 30/30 assertions; it was not rerun.
- Recovered T-396 after the earlier tool error: Execution 3021 exists and passed 15/15 cases and 41/41 assertions. The stored artifact is backups/legacy_customer_context_adapter_t396_execution3021_2026-10-21.json; T-396 remains a synthetic adapter contract only.
- This continuation created a duplicate inactive Code-only T-395 harness (jMLraL5heJZ2xuCo) before noticing the canonical earlier harness. A subsequent execution-history read showed zero executions; the duplicate was archived. No test ran on the duplicate. Canonical T-395 harness Mg3tTvUxhwo05eWQ and T-396 harness remain inactive.
- No main workflow, Google Sheets, DataTable, CRM, Qdrant, Product Indexer, sender, or real customer data was executed or changed during this continuation.
- Current next action remains DATA-008: run phase-specification/18_GEMINI_TAB_RECONCILIATION_PROMPT.md in the user's Gemini session, using its Google Sheets read-only access, then paste the report back. This assistant session has no direct Google Sheets/Gemini tool binding, so it cannot produce a fresh live tab inventory itself. Do not infer actual tab presence from cached n8n references.


## Continuation recovery — T-405 checkpoint reconciliation (2026-10-26)

- Recovered the current repository checkpoint from `TEST_INDEX.md`: T-405 / Execution 3276 is the accepted result (**12/12 cases PASS, 42/42 assertions PASS**); Execution 3275 is excluded because a draft assertion confused the `requiredReadiness` enum with the separate `required_retrieval_complete` boolean.
- Evidence: `phase-specification/56_RETRIEVAL_STATUS_CONSUMER_CROSSWALK_2026-10-26.md`, `phase-specification/57_T405_RETRIEVAL_STATUS_CONSUMER_PROJECTION_2026-10-26.md`, `tests/t405_retrieval_status_consumer_projection_node.js`, and `backups/t405_retrieval_status_consumer_projection_execution3276_2026-10-26.json`.
- T-405 is a synthetic projection-contract model, not execution of main Builder/Strategy/Writer/Guard, actual Planner output, or an LLM. It confirms that request-part answerability must be distinguished from global retrieval status and required retrieval execution/coverage; optional task role alone does not establish that a user-requested part is optional.
- Reconciled the operational checkpoint at the top of `CURRENT_STATE.md` and the active next step in `NEXT_ACTION.md`. No main workflow, caller, child, source data, gateway, or send path was changed/executed.
- Next: inspect the saved `bale_crm 2` Planner's actual task-generation contract read-only, then derive stable request-part mapping rules from real-shaped outputs before proposing another isolated candidate. A read-only n8n MCP workflow-detail call returned an internal tool error in this session; no live workflow information could be re-read, so the next step remains blocked pending a successful read-only fetch. Do not infer production field names or edit the main graph.


## Continuation session — T-406 Planner request-part data-flow audit (2026-10-27)

- Inspected the archived saved-configuration snapshot `backups/bale_crm_2_t233_pretest_live_snapshot_2026-10-14.json`, version `260f1654-e0d5-409b-af9c-0e773f595a96`, 72 nodes, inactive/unpublished. This is not the latest recorded main draft.
- Static source finding: Planner prompt requires `request_assignments` with `request_text/owner_domain/request_kind/assignment_status`, but not stable request-part IDs or requested fact keys. Task Generator outputs `tasks/optional_domains` with one task per selected domain, and the inspected Build Final Tasks/Kknowledge Builder/Build Response Planning Context projections do not carry a stable field-level request-part ledger. Response Strategy's `sections_to_cover[].request_part` is a string, not a stable linked ID.
- T-405's 12/12 case / 42/42 assertion result remains valid for its synthetic contract model only; it did not execute the main Builder/Strategy/Writer/Guard or prove that current Planner output supplies `answer_parts`.
- A fresh read-only n8n `search_workflows` and `get_workflow_details` attempt both failed internally. Current-draft parity is therefore blocked; no n8n execution, mutation, publication, external I/O or sending took place.
- Spec 58 records the findings, limits, and candidate additive contract. Updated `CURRENT_STATE.md`, `TEST_INDEX.md`, and `NEXT_ACTION.md` to register T-406 as a partial static finding, not a runtime PASS.
- Next: retry read-only inspection of only the relevant nodes in the currently recorded draft; if the gap persists, test the additive answer-part ledger in an isolated no-I/O candidate before proposing a main-graph change.


## Continuation session — T-407 committed-source contract execution (2026-10-27)

- Re-checked latest live n8n access: `search_workflows` and `get_workflow_details` for `bale_crm 2` still returned internal tool errors. No live workflow execution/mutation was attempted.
- Completed T-406's static data-flow audit from archived snapshot `backups/bale_crm_2_t233_pretest_live_snapshot_2026-10-14.json`. A likely gap is Planner `request_assignments` → Task Generator `tasks` handoff without stable field-level answer-part lineage; this remains a historical-snapshot finding until current-draft parity is read.
- Added `tests/t407_request_part_lineage_contract.js` and evaluated the exact committed source in an isolated JavaScript contract model: **16/16 cases PASS, 0 failures**. It checks assignment/part/task IDs, owner/domain consistency, projection preservation, fail-closed behavior, optional-but-requested intent, and explicit multi-assignment links.
- Evidence: `phase-specification/59_T407_REQUEST_PART_LINEAGE_CONTRACT_CANDIDATE_2026-10-27.md`, `backups/t407_local_request_part_lineage_contract_2026-10-27.json`, `tests/t407_request_part_lineage_contract.js`.
- Updated `TEST_INDEX.md`, `CURRENT_STATE.md`, `NEXT_ACTION.md`, and this log. Result is a local contract PASS only—not an n8n execution, LLM semantic acceptance, or production integration.
- Next gate: regain read-only current-draft access; if T-406 persists, port T-407 into a separate inactive/unpublished no-I/O n8n harness and test actual-shaped Planner fixtures. No main workflow or external data path was changed/executed.


## Continuation session — T-408 mapper, T-409 chain, and optional-enrichment reconciliation (2026-10-27)

- n8n MCP read-only calls for `bale_crm 2` (`get_workflow_details`, `search_executions`) still returned internal errors. No live execution/mutation was attempted.
- T-408 candidate was added and evaluated: **18/18 cases PASS**. It maps proposed request-part records to configured domains and explicit task links; missing/unsupported owner/fact keys, unresolved assignments, duplicate IDs, role mismatch and ambiguous tasks fail closed.
- T-409 was added and evaluated by composing the committed T-408 mapper and T-407 validator in the isolated JavaScript environment: **9/9 chain cases PASS**. This verifies synthetic source-to-source compatibility, not current main workflow behavior.
- Found and resolved a candidate-contract mismatch: T-407 previously rejected all tasks with no assignment links, including an explicitly unrequested optional enrichment. It now permits an empty link list only when `task_role=optional`, `request_link_status=unrequested_enrichment`, and `user_requested=false`; unmarked empty links still block. A mapped optional task remains user-requested.
- Refreshed T-407/T-408 reports/specs and created T-409 source/report/spec. No main workflow, node, Agent prompt, caller/child, Sheet, CRM, Qdrant, gateway, Product Indexer, or sender was changed or run.
- Next gate: current-draft read-only verification; if the archived T-406 gap is still present, port the T-407/T-408/T-409 suite into a separate inactive/unpublished no-I/O n8n harness. Current-draft parity remains blocked.



## Continuation session — system completion roadmap and T-380 priority reconciliation (2026-10-27)

- Reviewed the official Base-Phase ledger and the T-379/T-380 checkpoint alongside the newer T-405–T-409 contract work.
- Identified an additional still-open gate: T-380 post-T-379 Response Guard regression remains NOT STARTED; Gate 10 is still PARTIAL in the last official acceptance ledger. T-407–T-409 contract tests must not eclipse this older Guard regression.
- Created `SYSTEM_COMPLETION_ROADMAP_2026-10-27.md` with ordered gates for read-only state recovery, T-380, isolated n8n request-part harness, current Planner contract, retrieval-answerability, Gate 10/12 and R-278, R-276, DATA-008/ID-001/customer memory, Product Indexer, end-to-end answer path, sender, persistence, numeric latency/token/cost targets, and final release authorization.
- Updated `NEXT_ACTION.md` to prioritize fresh read-only verification then T-380 first, followed by the T-407/T-408/T-409 n8n harness. Updated `CURRENT_STATE.md` with the roadmap pointer and historical acceptance boundaries.
- n8n `get_workflow_details`, `search_workflows`, and `search_executions` returned internal tool errors during this session. No main workflow/caller/child/gateway, data source, indexer, or sender was executed or changed.
- Current next step is operationally blocked until read-only n8n access returns; do not attempt an unsafe substitute. Local synthetic contracts remain separate from n8n runtime evidence.



## Status correction — canonical project roadmap and current next action (2026-10-27)

- Verified `phase-specification/36_GOAL_TASK_COMPLETENESS_AUDIT_2026-10-22.md` is the canonical whole-project planning baseline: **19 goals and 62 unique task IDs**. This exists separately from the older `PROJECT_TASK_ROADMAP.md`, which is the narrower R-274–R-283 Base-Phase closure list.
- Corrected `SYSTEM_COMPLETION_ROADMAP_2026-10-27.md` to reflect evidence later than the Oct 16 closeout: T-380 / Execution 2773 PASS_SCOPED 14/14 and T-381–T-386 scoped passes; Gate 10 remains PARTIAL broadly.
- Corrected `NEXT_ACTION.md` and `TEST_INDEX.md`: T-380 is not the next test. First regain safe read-only access and reconcile current versions; then run the T-407/T-408/T-409 candidates in a separate no-I/O n8n harness if no newer accepted runtime evidence exists.
- Remaining full-project blockers/status are summarized in the completion roadmap: DATA-008 / DATA-002/006/007 / DATA-010 / ID-001 / SCOPE-001, R-276 partial, R-278 blocked, Product Indexer active/draft safety, complete Writer/Guard acceptance, sender/delivery receipt, persistence/memory write-back, and numeric token/latency/cost budgets.
- This entry corrects the initial stale status note in this session. No workflow, Sheet, data source, Qdrant, Indexer, caller, or sender was changed or executed.



## Continuation session — T-410 V2 synthetic fixture pack audit (2026-10-27)

- Materialized and inspected the Library workbook `CRM_Test_Data_Pack_V2.xlsx` version 1 with `artifact_tool`; SHA-256 `316fc979aaa30bded22ea6f4b6bec0e13c5ad0afea898f9cec4b3d60f6303fa3`. The workbook itself was not modified.
- Created T-410 specification 62 and structured report `backups/t410_v2_fixture_pack_audit_2026-10-27.json`.
- Result: **96/96 fixture-contract checks PASS** across 18 adapter fixtures and **131/131 structural/data-integrity checks PASS** across the 13 V2 tabs. All reviewed fixture JSON and expected status/context/current-inbound/recent-turn constraints were consistent under the tested rules.
- Lifecycle reconciliation: 32 rows (24 conversation-log + 8 customer-state) combine `Response_Status=prepared` with `Delivery_Status=confirmed`. The DATA-010 draft distinguishes preparation/finalization from delivery, and every confirmed conversation has a receipt ID; all eight aggregate customer states trace to such records. This combination is retained as a regression case, not labelled a defect. DATA-010 remains unapproved for physical integration.
- Open identity constraint: the legacy 49-column fixture has no Business_ID and repeats `User_ID=777001` across A001/B002; without external trusted scope binding, a legacy flat row cannot identify a tenant and must fail closed.
- Re-tried n8n read-only calls for current workflow details, workflow search, and execution history; they failed internally. No main/harness workflow was changed or executed, and no sheet, CRM, Qdrant/Indexer, gateway, caller, sender or send path was touched.
- Next: regain read-only n8n observability, reconcile current versions before any workflow change, then test T-407/T-408/T-409 in a separate inactive/unpublished no-I/O harness only if current accepted evidence is absent. Resolve lifecycle semantics and DATA-008/ID-001/source mapping before advancing customer context integration.



## Continuation session — T-411 identity bridge fail-closed contract candidate (2026-10-27)

- Used synthetic V2_Identity_Map and V2_Customers rows from the existing Library test pack to create an isolated JavaScript candidate resolver, with no I/O.
- Final accepted result: **21/21 cases PASS; 42/42 assertions PASS**. Cases cover full composite-key binding, shared platform ID across two tenants, missing/untrusted scope, wrong channel/account/business, unknown/inactive mapping, duplicate active binding, absent/duplicate customer row, cross-business identity corruption, numeric ID non-coercion and legacy User_ID-only input.
- One early test expectation for a numeric Platform_User_ID was corrected to match the contract: malformed/non-string IDs are rejected as REJECTED_MISSING_PLATFORM_ID. Final source was rerun after correction and all tests passed.
- Added spec 63, executable candidate source and JSON result report. Updated CURRENT_STATE, NEXT_ACTION, TEST_INDEX, SESSION_LOG and the system completion roadmap.
- n8n read-only access still returns internal errors; T-411 is not n8n runtime evidence. No workflow, Sheet, CRM, Qdrant/Indexer, gateway, caller, sender or send path was executed or changed. ID-001 physical source remains unapproved.
- Next: regain read-only n8n access; inspect the current saved draft/harness/Indexer before edits; if no newer accepted runtime proof exists, run T-407/T-408/T-409 in a separate inactive/unpublished no-I/O harness. Continue physical identity/header/source and release gates.



## Continuation session — T-412 request-part n8n harness, current-draft confirmation, and T-413 Indexer safety audit (2026-10-27)

- Fresh read-only n8n access recovered. Main `bale_crm 2` read-back: ID `5JoiNHqrA5YFLnYS`, version `2876a51e-a8f6-4a2e-ac2a-15fab14e4f51`, updated 2026-10-23T11:54:52.041Z, 72 nodes, inactive/unpublished.
- Confirmed T-406 gap against the actual current draft: Planner still emits assignment-level `request_assignments`; Task Generator output contract is `tasks/optional_domains`; Build Final Tasks does not preserve the assignment map; Knowledge Builder's task summary drops it and does not create stable request-part IDs/fact keys. Updated spec 58 status accordingly.
- T-412 harness `2djHdiCAgo2X2xhc`, two Code-only nodes, inactive/unpublished, no credentials/I/O. Execution 3277 is excluded due to a too-specific diagnostic assertion. Corrected and reran **Execution 3278 PASS**: T-407 18/18, T-408 18/18, T-409 9/9, 45/45 candidate cases total and 4/4 additional integration checks. Post-run state re-read confirmed cleanup/inactive state.
- T-413 executed the exact saved active and draft `Default Data Loader1` JS bodies as pure transformations against synthetic data: 8/8 cases, 16/16 assertions PASS. This is not an n8n workflow execution and used no external I/O.
- Fresh Product Indexer read-back: active version `38f32a65-5c5e-456c-b565-893d197fc7e6`, 13 nodes; draft `72c9deb5-fc0b-44de-b9d5-60c51aa0511d`, 15 nodes and two draft-only query validators. Active code defaults missing mode to `index`, lets unsupported mode values fall into the index branch, and does not normalize Persian/Arabic-Indic record-ID filters. The draft rejects these unsafe modes and normalizes the digits; do not publish the divergent draft wholesale.
- Historical Indexer Execution 3267 (2026-10-25) was inspected read-only: operation=index, product record ID 987654, Product Operation Switch then HTTP Qdrant1 PUT `/collections/products/points`; HTTP node status success. The returned runData does not provide an independent remote Qdrant read-after-write receipt. No new Indexer call or Qdrant operation was performed in this session.
- Added T-412/T-413 specs and reports; T-406 spec updated to current-draft confirmed. Updated the roadmap/checkpoints without editing the main workflow or publishing the Indexer draft.
- Remaining gates: active-based safe Indexer candidate + exact locale-ID tests; additive request-part ledger candidate integration review; DATA-008/identity/source mappings; broad Gate 10/12, R-276/R-278, response E2E, sender/receipt, persistence/memory, numeric budgets and release approval.



## Continuation session — T-414 Indexer route-policy candidate (2026-10-27)

- Built separate workflow hzJcfkC3iYp7UgbM with exactly two nodes (Manual Trigger + Code), no credentials or I/O nodes; validated through the n8n Workflow SDK and read it back inactive/unpublished.
- Accepted Execution 3284 SUCCESS: 18/18 synthetic cases and 36/36 assertions PASS. Missing/unsupported/conflicting search mode, index mode on search routes, domain/collection override, empty query, malformed filter shape and invalid numeric filters fail closed; Persian/Arabic-Indic IDs normalize to numeric IDs; service/product search collections remain server-derived. An authorized-ingestion candidate returns an in-memory index envelope only; no write is performed.
- Recorded spec 66 and structured JSON report. This candidate is not connected to Product Indexer or Qdrant and does not modify the active Indexer.
- Current active Indexer remains 13 nodes version 38f32a65-5c5e-456c-b565-893d197fc7e6; divergent 15-node draft version 72c9deb5-fc0b-44de-b9d5-60c51aa0511d. Do not publish the draft. Active missing/unsupported mode fallback and Persian/Arabic-Indic exact-ID mismatch remain release blockers pending an active-based candidate and no-I/O webhook-route proof.
- Main bale_crm 2 remains unchanged, inactive/unpublished. No workflow sender, live Product/Service gateway, Google Sheet/CRM write, Qdrant operation or production send occurred in this session.



## Continuation session — DATA-008 header inventory access attempt blocked (2026-10-27)

- Searched the user's Library for completed exact-header audit output. Found the Gemini one-pass audit prompt and follow-up consistency prompt, but not their completed report.
- Tried read-only tab metadata enumeration for Bale_CRM_Test using the two listed Google Sheets OAuth credentials. The first returned “needs to be reconnected”; the second returned “Unable to sign without access token”. No sheet tab metadata, row values or header values were returned. No sheet edit or write was performed.
- DATA-008 and physical source crosswalk remain blocked; do not infer repeated-header position or choose a duplicate by name.
- Next: reconnect an authorized read-only Google Sheets credential or have the existing Gemini header-inventory prompt return an exact header-only report. Keep customer row values out of the report. All current release gates remain open until source/identity and response/send/persistence gates are proven.



## Continuation session — T-415 route/caller topology and Product Search domain binding (2026-10-27)

- Read-only inspection of Product Indexer active and draft graphs confirmed: active Webhook, Product Search Webhook and Service Search Webhook all connect directly to Default Data Loader1. Active loader defaults absent mode/operation to index; the Switch routes operation=index to HTTP Qdrant1 PUT for products and search to HTTP Qdrant Product Search. Draft adds product/service validators but leaves generic Webhook direct to loader and changes upsert URL/body as well.
- Read-only inspection of main workflow Execute Workflow nodes and child workflow callers confirmed Product Lookup posts `mode=search`, query, filters, user_id and inherited lookup_type to `/webhook/product-search`, but does not set domain; active loader may infer service domain from lookup_type. Service Lookup sends `mode=search`, `domain=service`, query, filters, user_id, fixed service lookup_type to `/webhook/service-search`.
- The inactive Service Indexer is configured with the same generic UUID webhook path as the active Product Indexer. Do not activate it without path conflict resolution. Actual network ACLs and the generic ingestion webhook's full caller/auth contract remain unverified.
- Created T-415 read-only audit and JSON report. Attempts to create an additional n8n route harness failed validation before creation; no workflow was created/modified by these attempts. Existing T-414 remains the latest accepted route-policy candidate (Execution 3284).
- No parent or child workflow was executed, and no webhook, Google Sheets, HTTP, Qdrant, sender or CRM write was performed in this session.


## Continuation session — T-416 caller-shape route-binding candidate (2026-10-27)

- Built a small route-policy candidate based on the verified Product Lookup and Service Lookup caller body shapes; executed it locally as pure JavaScript with 19 synthetic cases and 38 assertions; all passed.
- The product route is fixed to product/products even when the body sets `lookup_type=service_search`; service route is fixed to service/services; mode conflicts, missing mode/query, cross-domain/collection overrides and index-on-search are blocked. Generic ingestion requires separately supplied trusted server auth and an allowlisted synthetic source; body fields cannot self-authorize.
- Saved source and report to GitHub and wrote spec 68. Attempting to wrap this source in an additional n8n workflow failed SDK parsing before any workflow was created. This is not an n8n runtime pass; T-414 Execution 3284 remains the latest accepted route-policy runtime evidence.
- Active/draft Product Indexer and main workflow remain unchanged; no external I/O, webhook call, Qdrant operation, Sheets/CRM write or send occurred.



## Continuation session — T-416N caller route-binding n8n PASS (2026-10-27)

- Built workflow `msByZYHUYfajv6HI` using the Workflow SDK: two nodes (Manual Trigger + Code), no credentials or I/O nodes, version `9db2f22b-b16a-4e05-9e97-edcc5ed75655`, inactive/unpublished.
- Execution **3329 SUCCESS**: 14/14 cases, 28/28 assertions PASS. Post-run read-back reconfirmed inactive/unpublished and no credentials/I/O nodes.
- Cases bind Product Search to products even when input includes `lookup_type=service_search`; keep Service Search on services; block mode/domain/collection conflicts and index on query routes; normalize Persian/Arabic-Indic numeric record IDs; require separate trusted server authorization for the synthetic ingestion envelope.
- Stored source/report/spec 69. This is scoped contract runtime only, not live webhook testing. No Product Indexer, main workflow, webhook, HTTP gateway, Qdrant, Google Sheets, CRM or sender was executed or changed.
- Next: build an active-based graph candidate to wire the tested server-side route policy to each live route without I/O, resolve generic ingestion caller/auth + duplicate webhook path, keep draft unpublished, then continue physical schema/identity gates.



## Continuation session — T-418 route filter hardening and T-419 Switch branch isolation (2026-10-27)

- T-417 candidate workflow `7AhfVC7Cow8n818j` was re-read at version `45eff5e3-870a-4bfd-aa4d-a9c9ff00234d`, inactive/unpublished, 4 nodes. Initial routes: Exec 3342 product 8/8, Exec 3344 service 7/7.
- Patched only the inactive T-417 candidate Code nodes after read-back; added Persian/Arabic-Indic ID normalization, conflicting ID-alias rejection, unknown field/object exact filter rejection, numeric and range value validation. Read-back version `e573275d-b4bb-4ef0-bb75-df5cdd294fca`, still 4 nodes/inactive/unpublished/no credentials/I/O.
- Accepted T-418 Exec 3363: 18/18 product cases PASS; Exec 3364: 15/15 service cases PASS; total 33/33. No live webhook, active Indexer, HTTP, embeddings or Qdrant.
- Created T-419 workflow `8WR2MqkOp6LEfZ1j`, version `2faa38bb-649c-419d-aad3-0738f3d7e0e2`, nine nodes; added real n8n Switch and two Code-only sentinels, explicit synthetic index probe; read-back confirmed connections complete, inactive/unpublished, zero credentials, zero I/O nodes.
- Accepted T-419 Exec 3370 (product valid search + attempted index + wrong domain): only valid product reached Search Path Sentinel; blocked cases stopped before Switch; Index Block Sentinel did not execute. Exec 3371 did same for service. Exec 3372 explicit synthetic index probe reached only Index Block Sentinel with `indexWriteExecuted=false`, `qdrantWrite=false`, `externalIO=false`. All 3 executions succeeded, 7/7 scenario checks PASS.
- Added T-419 spec 72, structured report and exact source snapshot; added T-418 spec 71/report and linked the T-417 topology baseline spec 70 to follow-on hardening.
- Main `bale_crm 2`, active Product Indexer and Qdrant were not run or changed. Release still blocked by unauthenticated candidate webhook contract, live Indexer active/draft divergence, DATA-008/ID-001 physical sheet mapping, request-part integration, broad answer gates, sender/receipt, memory/persistence and numeric performance/cost approval.



## Continuation session — T-420 authenticated search-route graph (2026-10-28)

- Re-read live active/draft Product Indexer and main workflow. Main `bale_crm 2` remained inactive/unpublished version `2876a51e-a8f6-4a2e-ac2a-15fab14e4f51`; active Product Indexer and divergent draft were not modified.
- Created isolated candidate `43exUcsOdxr8DDYT`; initial SDK validation succeeded but read-back exposed the wrong branch connection (search sentinel connected to index block). Corrected the candidate by removing that connection and wiring Switch output 1 directly to Index Block Sentinel; read-back verified proper two-output isolation. Candidate stayed inactive.
- Configured the two candidate search Webhook nodes with `authentication=headerAuth` and unique candidate-only paths. SDK credential placeholders did not appear in read-back; no actual credential was created or attached. Thus the workflow is not authentication-ready.
- Five manual/pinned-data executions: 3394 product valid search + index attempt; 3395 service valid search + index attempt; 3396 product wrong domain; 3397 service wrong domain; 3393 explicit synthetic index probe. All succeeded, **7/7 scenario checks PASS**. Valid requests reached only search sentinel; wrong-domain/index attempts were blocked before Switch; explicit index probe reached index-block sentinel only.
- Saved T-420 spec 73, JSON report and sanitized graph snapshot in GitHub. No real HTTP request, Qdrant/embedding, webhook activation, Google Sheets/CRM write, main workflow execution, or production send occurred.
- Remaining: actual authorized Header Auth credential binding and HTTP endpoint rejection/acceptance test; generic UUID ingestion caller/source/path resolution; additive request-part projection to Guard; DATA-008/ID-001 physical header/identity mapping; broad Gate 10/12, R-276/R-278, E2E response/sender/persistence and performance/release gates.



## Continuation session — T-421/T-422 request-part projection and Planner/Task schema candidates (2026-10-28)

- T-421 isolated no-I/O workflow `zxA9l9QWg9uCB2af`, accepted Execution 3405: **22/22 cases; 80/80 assertions PASS**. First run 3400 had one diagnostic-label expectation mismatch, not a lineage logic failure; patched only B10's expected reason, re-read inactive candidate and reran 3405. Source bundle: `tests/t421_request_part_projection_candidate_sources.json`.
- T-422 isolated no-I/O workflow `c1n0Ahv3DuLQWsl6`, version `fef4d5f2-df63-41c1-9d94-91c3e6f1671e`, 11 nodes, inactive/unpublished, no credentials/I/O. Execution 3417 SUCCESS: **27/27 cases and 124/124 assertions PASS**.
- T-422 tests Planner-shaped assignment/part output through Task Generator and CRM Dependency projections, final tasks, Knowledge Builder, Response Planning, Writer and Guard. Unknown/missing fact-key or unresolved owner stays a part with null key and a bounded unresolved reason, allowing other supported parts to be answered and final outcome to remain partial. Duplicate IDs, lost task links, dropped ledgers, free-form writer part and reorder fail closed. Unrequested enrichment error remains diagnostic-only.
- Added T-422 spec 75 and JSON report; source bundle `tests/t422_planner_task_candidate_contract_sources.json` stored in GitHub. Updated T-421/T-422 checkpoint sections; no main graph or external sources were touched.
- Next: design and document an additive prompt/output contract for actual Planner, Task Generator and CRM Dependency Check based on current saved prompt schemas; provide the Planner a bounded source field dictionary so it can assign requested_fact_key only when supported. Then prepare synthetic golden-output examples and only later test real LLM semantic extraction if provider/cost test is approved. Current prompt schema has not been changed.
- Release blockers remain: T-420 header-auth credential binding and endpoint auth test, DATA-008/ID-001 physical schema/identity source, active Indexer fallback-to-index risk, current main prompt/request-part gap, broad response gates, sender/receipt, persistence/memory and numeric provider budgets.



## Continuation session — T-415/T-416 route and Loader candidate validation (2026-10-28)

- Read-only history for Indexer webhook calls: Execution 2999 (generic Webhook) produced product search; Executions 2668/2669 produced service search; 2667 produced product search. No endpoint was called during the continuation.
- Created T-415 `KRi8dYyUGYMwNSEi`, a two-node inactive/unpublished no-I/O harness. Execution 3426 PASS: 22/22 route boundary cases, 44/44 assertions. Candidate treats all three public webhook entrypoints as search-only and derives fixed product/service route behavior from server route identity.
- Created T-416 `1G2RUn7hXUiZcq3H`, a two-node inactive/unpublished no-I/O harness embedding the exact active Loader code body behind a simulated server route guard. First execution 3427 was excluded because an assertion compared case IDs with record-ID filters. Corrected the assertion narrowly; accepted Execution 3428 PASS: 18/18 cases, 36/36 assertions. Valid routes passed through the exact active Loader body; rejected inputs did not invoke it; locale-digit numeric ID filters were normalized.
- Stored test source/report/spec for T-415 and T-416. No Product Indexer workflow change/publish/execution, no webhook call, no HTTP/Gemini/Qdrant/Sheets/CRM write was performed.
- Next: prepare and review the exact active-based connection candidate, verify no webhook path can bypass route guard, then request-part candidate integration; physical DATA-008 remains blocked on the two unusable Google Sheets OAuth credentials. Main `bale_crm 2` remains inactive/unpublished.


## Continuation session — T-417 graph candidate / T-418 request-part v2 (2026-10-28)

- T-417: created Workflow SDK candidate SKpifO3CrybYwciz, version 4343bc28-ee76-4c93-9a1e-612fb1849cb2, 13 nodes. Last pre-test read-back was inactive/unpublished, no credentials and no I/O nodes. A pinned test batch returned MCP UNAVAILABLE/Connection failed before any execution ID; subsequent read-only workflow and execution history calls failed similarly. No accepted result is claimed; next session must read executions before retrying.
- T-418: designed and ran a local pure-JavaScript contract to improve request-part mapping. Final run 30/30 cases, 60/60 assertions PASS. Added tests/t418_request_part_v2_contract.js, JSON report and spec 69. It tests per-assignment tasks for same-domain multiple entities, unsupported/missing facts retained as unresolved rather than guessed, exact task-part links, explicit unrequested enrichment, projection preservation, valid-empty semantics, typed retrieval errors and evidence requirements.
- T-417/T-418 specs and structured reports stored in GitHub. No production workflow was edited/published; no public webhook call, external I/O, Qdrant/Sheet/CRM write, or send occurred.
- Release remains NOT READY: T-417 runtime/post-run state must be reconciled; T-418 still needs n8n runtime and actual-shaped LLM/prompt fixtures; physical DATA-008/ID-001 remain blocked by unusable Google Sheets credentials; all broader response/send/persistence/performance gates remain open.

## Continuation session — T-419/T-420 and repeated n8n MCP outage (2026-10-28)

- Saved T-419 additive request-part integration contract and 14 Persian synthetic prompt/output fixtures; they remain planned/unexecuted.
- Ran T-420 fixture-matrix integrity checks: **15/15 PASS** across the 14 cases. This checks matrix consistency only; no LLM/n8n response was tested.
- Re-attempted read-only n8n readback for T-417, T-417 executions and main `bale_crm 2`; all three calls returned `UNAVAILABLE / Connection failed`. No accepted T-417 execution ID was available, so its post-attempt state remains unverified and must be inspected before retrying.
- Main workflow was not deliberately mutated/published. No live webhook, Qdrant, Sheet/CRM write or production send occurred in this continuation.
- Next: restore read-only n8n observability, inspect T-417 history first, then verify the candidate's post-attempt state before any test retry; port T-418 into isolated n8n and execute T-419 fixtures only under no-I/O/provider-approved conditions.


## Continuation session — user requested structure-only release preparation (2026-10-28)

- User explicitly said not to test the system now; they want node connections and workflows organized first, then a report of remaining issues so they can decide whether to publish.
- Stopped workflow execution/testing plans. No workflows were run or published after this instruction.
- Created `WORKFLOW_STRUCTURE_RELEASE_PREP_2026-10-28.md` with scope, completion criteria and graph-audit sequence.
- Last successful Product Indexer graph inspection found the manual path `Manual Trigger → HTTP Request (create products collection) → Get row(s) in sheet` disconnected from the embedding/loader/upsert path. A direct edge is not safe: the current draft requires explicit mode and the shared loader also accepts webhook input. Plan a separate trusted ingestion-preparation route and keep search routes unable to reach upsert.
- Repeated read-only n8n details/search calls now fail internally. No workflow was mutated using stale snapshots. Main `bale_crm 2` remains at last known inactive/unpublished version; Product Indexer active/draft divergence remains unresolved.
- Next: restore fresh read-only graph access; inventory all in-scope workflows; static-audit every node/edge/call reference; make only unambiguous draft structural corrections; read back and diff; then report blockers, without further tests, activation or publication.


## Structure-only graph audit continuation (2026-10-28)

- User explicitly paused testing and wants workflow node connections/layout organized first, followed by a list of problems so they can decide whether to publish. No workflow was executed after this instruction.
- n8n current read-only calls `get_workflow_details` and `search_workflows` repeatedly failed internally. No workflow mutation was attempted with stale graph state.
- Performed static connection audits against saved artifacts only and created [WORKFLOW_GRAPH_AUDIT_2026-10-28.md](WORKFLOW_GRAPH_AUDIT_2026-10-28.md). Main snapshot (2026-10-19) has 72 nodes, 91 edges, no dangling targets, and one possible orphan/alternate input `Edit Fields` not reachable from the temporary manual trigger. AI model nodes were excluded from ordinary flow-orphan classification.
- Product Indexer snapshot confirms active=13 nodes/12 edges and draft=15 nodes/14 edges, with a second component `Manual Trigger → HTTP Request (create collection) → Get row(s) in sheet` that ends before embedding/upsert. The direct wire fix would be unsafe because the Loader is shared with query webhooks and requires explicit mode; propose a separate trusted ingestion-preparation route. Do not publish the divergent draft.
- Known inventory includes main `bale_crm 2`, Product Indexer, inactive Service Indexer with a duplicate generic UUID path, Product Lookup, Service Lookup, T-417 candidate with unknown post-attempt state, T-420 connected candidate without a bound Header Auth credential, and inactive T-412/T-414 evidence harnesses. Instance-wide list remains incomplete due tool failure.
- Updated the structure-preparation instructions and added an override to NEXT_ACTION.md: historical T-417–T-422 test-oriented actions are superseded by the user's no-test instruction. Only read-only graph inspection and reviewed draft-only structural corrections may continue after fresh read-back.


## Product Indexer target graph map (structure-only; 2026-10-28)

- Created `PRODUCT_INDEXER_TARGET_GRAPH_PLAN_2026-10-28.md` documenting proposed route wiring for the current saved Product Indexer topology without running or changing workflows.
- Product Search path: Webhook → fixed Product Search validator → Loader/embedding/Merge → Switch search output → Qdrant search HTTP → parse response. Service route mirrors this with fixed Service scope/collection.
- Manual product ingestion path: Manual Trigger → collection setup → product Sheet read → a new trusted explicit ingestion-preparation node → Loader/embedding/Merge → Switch index output → upsert. This is a plan only, not implemented.
- The generic UUID Webhook must not remain a direct Loader bypass while its owner/source/auth contract is unknown and it overlaps the inactive Service Indexer path. Keep it blocked/isolated until the owner and unique route are confirmed.
- n8n `get_workflow_details` still fails internally; no node was connected, renamed, removed or moved. The user has paused tests, so no test or workflow execution was performed. See [static graph audit](WORKFLOW_GRAPH_AUDIT_2026-10-28.md).


## 2026-10-29 — Owner priorities reordered for request parts, acceptance gates and customer memory

- Recorded date: 2026-10-29 (exact logging hour not independently checked).
- Evidence types: USER_PROVIDED for scope decisions; LIVE_VERIFIED for current workflow read-back; EXECUTION_VERIFIED for Product Indexer execution 3437.
- Owner decision: current order is P1 multi-part/request-part lineage integration; P2 remaining unique Gate 10/Gate 12 acceptance checks; P3 customer memory and state rollover. After P1–P3, the owner will handle physical Sheet/source-schema and identity reconciliation with Gemini.
- Explicitly deferred by owner for the current queue: Indexer/Webhook security hardening, general CRM graph completion and message receive/send implementation. These are deferred, not resolved.
- Token policy: no broad token-cost/latency optimization project now. Keep per-agent prompt/context/output within configured limits, use the accepted 5-completed-exchange baseline, avoid globally increasing every agent to 10 turns, and react only to reproduced caps/quota or evidence-backed projection problems.
- Existing evidence reused, not re-run: T-419 contract plus 14 Persian fixtures (planned/unexecuted); T-421 PASS 22/22 and 80/80; T-422 PASS 27/27 and 124/124; T-388 structural 5/10-window evidence; T-389 partial LLM context finding; T-390 scoped actual-LLM recent-reference case.
- Created `OWNER_PRIORITY_AND_REMAINING_WORK_2026-10-29.md` with P1–P5 queue, dependent task IDs, completion criteria, token boundaries and deferrals. Added links/override notes to CURRENT_STATE.md, NEXT_ACTION.md, CURRENT_WORK_CHECKPOINT.md, SESSION_COORDINATION.md, README.md, ANSWER_SYSTEM_COMPLETION_ROADMAP.md, PROJECT_TASK_ROADMAP.md and PROJECT_TASK_TRACKER.md.
- Product Indexer baseline retained: active/published version `9c2e7a59-cdc4-4436-a174-5b5c33d69055`; execution 3437 succeeded through Qdrant acknowledgement operation_id 53; backup `backups/product_indexer_published_2026-10-29_9c2e7a59.json`. Owner says the Sheet row mismatch is corrected.
- Main `bale_crm 2` was last read on 2026-10-29 as 72 nodes, inactive/unpublished, activeVersionId=null; Response Guard has no outgoing connection. Owner handles general CRM graph completion.
- No workflow execution, new test, live message, or business-data write occurred during this planning/documentation update.
- Next bounded task: P1 only — inspect the current answer-node contracts on a fresh read and prepare the request-part/Planner→Writer→Guard integration as an isolated synthetic no-I/O candidate. Do not alter unrelated paths or repeat accepted PASS tests.

## T-423 — Raw Planner normalization / request-part lineage candidate (2026-10-29)

- Created isolated no-I/O candidate CcbkJxqFMavCLYTB, 12 Code/Manual Trigger nodes, version 384d74ca-2a0e-426b-b472-07f118c5c98a, inactive/unpublished, in the personal n8n project returned as Eren work.
- SDK validation passed; fresh post-create read-back confirmed inactive/unpublished and no credential/I/O nodes.
- Execution 3439 SUCCESS; Guard summary: 14/14 cases and 280/280 assertions PASS over the existing T-419 Persian fixture scenarios. Evidence is in phase-specification/76_T423_RAW_PLANNER_REQUEST_PART_NORMALIZATION_N8N_2026-10-29.md, backups/t423_raw_planner_normalization_execution3439_2026-10-29.json, and backups/t423_raw_planner_normalization_candidate_graph_2026-10-29.json.
- Limitations: deterministic synthetic Planner-shaped inputs/results; no actual LLM, main workflow execution/edit, live business child, sender, Sheets, CRM or Qdrant. Candidate evidence only; not main integration or production readiness.
- Live prompt blockers: Planner does not mandate fact-level requested_parts[]; Task Generator asks for exactly one task per domain, contrary to separate tasks for independent same-domain entities; Build Final Tasks does not preserve the complete request-part ledger. Main bale_crm 2 remains inactive/unpublished and unchanged.
- Next action: P2 Gate 10/Gate 12 exact assertion-to-evidence mapping; deduplicate accepted T-384–T-386/T-421/T-422 and run only uncovered synthetic no-I/O cases. Keep R-278 blocked until owner-run Gemini source/schema mapping.

## T-424 / T-425 — Gate 10/12 residual acceptance evidence (2026-10-29)

- T-424 candidate `2dGgZEQ6xxV05s5k`, inactive/unpublished, 8 Manual Trigger/Code nodes, copied exact current draft Response Guard code (87,261 characters) without editing main. Executions 3440 and 3441: 2/2 cases, 13/13 assertions PASS. Negative capability=false booking-success claim replaced with source-limited capacity statement + explicit no-booking disclosure, `booking_request` unresolved, `partial / review_required`; availability-only positive control retained with `complete / passed`.
- T-425 candidate `WHLi4aZI5QEXSdSx`, inactive/unpublished, 4 Manual Trigger/Code nodes, no credentials/I/O. Execution 3442: 6/6 cases and 38/38 assertions PASS. Unknown filter alias rejects without decoy record/broadening; configured alias maps exactly; partial requested fields are not fabricated and only missing Owner is unresolved; complete control remains success; missing/invalid mode rejects before records.
- Artifacts: `phase-specification/77_T424_GATE10_BOOKING_CLAIM_GUARD_2026-10-29.md`, `backups/t424_gate10_booking_claim_results_2026-10-29.json`, `backups/t424_gate10_booking_candidate_graph_2026-10-29.json`; `phase-specification/78_T425_GATE12_RESIDUAL_ADAPTER_CONTRACT_2026-10-29.md`, `backups/t425_gate12_residual_contract_execution3442_2026-10-29.json`, `backups/t425_gate12_residual_candidate_graph_2026-10-29.json`.
- Crosswalk 79 maps these against accepted evidence. Gate 10 is still PARTIAL: A4 lacks an approved/configured real booking action and A5 remains partial. Gate 12 B3/B8/B10 now have scoped contract passes; B1/B4/B5 real source cases blocked, B9 open. R-278 stays BLOCKED.
- Main `bale_crm 2` was not modified or executed; no real LLM, booking, external source, sender, Sheets/CRM/Qdrant, or Product Indexer operation. Next task: P3 memory/state rollover audit; reuse T-388/T-390/T-391 rather than replaying.

## T-426 — Memory State Rollover and History Distinction Contract (2026-10-29)

- Candidate `cMPJFL6dRGWSrtmq`, accepted version `ebc6004e-662f-4f81-891a-fb3919c6e50b`, inactive/unpublished, four Manual Trigger/Code nodes, no credentials or I/O.
- Initial draft execution 3443 failed six assertions because it had no explicit contract-transition branch for failed delivery. The branch was added; version read back; accepted execution **3444: 9/9 cases, 49/49 assertions PASS**. Execution 3443 is excluded and recorded, not overwritten as a success.
- New scoped coverage: history source missing vs valid-empty vs error; current explicit intent replacing stale service-thread state; opt-out suppressing proactive follow-up without suppressing current inbound answer; successful summary/paired-turn rollover; failed delivery no rollover; durable sourced preference and ambiguous budget surviving recent-turn clipping; stale preference supersession retaining provenance.
- Reused T-388, T-390, T-391 without rerunning unchanged cases. Artifacts: `phase-specification/80_T426_MEMORY_STATE_ROLLOVER_CONTRACT_2026-10-29.md`, `backups/t426_memory_state_rollover_execution3444_2026-10-29.json`, `backups/t426_memory_state_rollover_candidate_graph_2026-10-29.json`; evidence map `phase-specification/81_GROUP_C_MEMORY_STATE_EVIDENCE_CROSSWALK_2026-10-29.md`.
- P3 has scoped coverage for Group C C1–C12 but is not end-to-end or physical-persistence complete. Current next dependency is owner-run P4 Gemini source/schema/identity reconciliation; no main workflow, storage, sender or Product Indexer path was touched.

## Gemini / spreadsheet cleanup safety reset (2026-10-29)

- Owner reports prior Gemini work created many extra tabs/sheets without resolving the schema; owner is unsure whether to delete them. No sheet/tab/cell was modified or deleted in this session.
- Checked plugin availability: Google Drive connector (the Sheets/Drive entrypoint) returns `DISABLED_BY_ADMIN` / `NOT_AVAILABLE`, not installed. No direct Gemini-session connector is exposed. Therefore a live sync cannot honestly be claimed here.
- Historical inventories disagree: older 15-tab snapshot; first 2026-10-23 audit 33 tabs; later correction 35 tabs (6 original + 13 V2 + 9 scenario TEST + 5 Adapter V1 + 2 report tabs). Current inventory needs a fresh one-pass Gemini read-only report.
- Created `GEMINI_READ_ONLY_SHEET_INVENTORY_AUDIT_2026-10-29.md` containing strict no-create/no-edit/no-delete instructions, protected original tabs, required dimensions/header/duplicate report, and candidate classifications. Use it in the user's existing Gemini session and return the report in chat; do not write audit results into a new Sheet.
- Until that result and n8n reference cross-check are available, protect `CRM_Final`, `Customer_State`, `product`, `Services`, `Business_Config_Master`, `Business Profile`; keep all V2/TEST/Adapter/report tabs unmodified. Candidate/archive/delete classification is a later owner decision.


## Continuation session — T-472 synthetic fail-closed routing PASS_SCOPED (2026-11-01)

- On isolated candidate JLpDY9SJyhTOibIa, staged a deterministic error in Verify F1 F4 Assertions with retryOnFail=true, maxTries=3, waitBetweenTries=5000 and onError=stopWorkflow; connected a synthetic downstream sentinel.
- Execution 3567 ended in error after 10,020 ms. 3/3 assertions passed: the intentional verifier error surfaced, lastNodeExecuted was the verifier, and the downstream sentinel did not execute. Single final runData means exact retry attempt count remains unproven; this does not prove LangChain Agent/Groq retry behavior.
- Cleanup restored exact T-464 verifier JavaScript and pre-test settings, removed sentinel and edge, and read back candidate version 3a78ac97-5676-414c-b9c2-d3ec506372d1: inactive/unpublished, 10 Code-only nodes.
- Main bale_crm 2 remains 324105a6-55fb-40f4-a1ae-913474dedbbb, inactive/unpublished, 70 nodes; six bounded Agent retry settings verified; Response Guard terminal. No main/live provider/external I/O.
- Accepted deterministic suite now 22 groups / 160 assertions PASS_SCOPED. T-471 remains PARTIAL and excluded. D7 remains PARTIAL; next bounded work is synthetic D6 context-size guard/degrade testing. No extraction, CRM persistence, Product Indexer or Phase 2.


## 2026-11-02 — T-499/T-500 completion and final freeze

- T-499 Guard parity complete: backed up main, integrated exact isolated-candidate Response Guard parameters to main. Only Response Guard changed relative to pre-T499 snapshot. Final main version 65ad1952-07cc-4bc5-8c46-d093f8be3237, 70 nodes, inactive/unpublished; Guard has no outgoing connection. The three fixed-point Context nodes and Guard now exactly match the clean candidate.
- T-500 final synthetic execution 3802: 39/39 PASS on mixed Product + Service + purchase-history; Answer/Planning/Writer actual serialized sizes 6,703 / 9,820 / 9,721, exact telemetry. No live provider or external I/O.
- Post-Guard parity supplementary checks: 3805 partial required Service 18/18 PASS; 3806 retrieval error vs no-match 17/17 PASS. Service unretained-row facts stay unresolved; retrieval error is not reframed as no-match/out-of-stock and historic purchase quantity is not current inventory.
- Candidate cleanup restored Fixture/Mock/Strategy/Writer/verifier exactly from T-494 clean baseline. Final candidate a2b7cd37-f0b7-4fc0-8a80-f7da00413ad1, 10 nodes, inactive/unpublished. Final snapshots: backups/bale_crm_2_t500_final_clean_candidate_2026-11-02.json and backups/bale_crm_2_t500_final_main_2026-11-02.json.
- Final deterministic Response Builder scope is COMPLETE/FROZEN; accepted suite stays 44 groups / 542 assertions through T-494 because T-495/T-498/T-500 are regression/final reruns. Production release not approved pending live/provider, semantic, caller/transport, tenant/persistence and R-278 gates.
- No main execution, activation, publication, sender/receiver connection, booking/action, CRM persistence, extraction/data-collection or Phase 2 work. Next action: await the owner's explicit scope for the separate data-extraction/customer-state component.


## 2026-11-02 — Owner clarified Phase 1 extraction boundary

- Owner clarified that the next work after the T-500 Response Builder is still within **Phase 1**: build a lightweight Essential State Extractor that uses the current inbound, final Guard-approved response and prior state to capture only the information needed for the next answer, then update the customer's current CRM state quickly.
- Full-history extraction/deep analysis/enrichment is Phase 2 and explicitly out of scope now. Phase 4 is a separate track; no review or changes were made there.
- Owner provided Business_Config_Master audit: 20 unique headers A:T, no blank/duplicate headers, one data row. business_id exists; config_status semantics remain undefined in the physical sample because no cell values were included. Synthetic T-430 establishes the logical exact-one resolver's accepted literal status as active; it does not verify the live row value.
- Fresh main static read-back: Identify Business hardcodes A001; Load Customer State filters by User_ID only and returns first match. Main remains 70 nodes, version 65ad1952-07cc-4bc5-8c46-d093f8be3237, inactive/unpublished; Response Guard is terminal with no outgoing connection. No main execution or Sheet/CRM writes occurred.
- Added draft logical contract: phase-specification/107_PHASE1_FAST_CUSTOMER_STATE_EXTRACTION_CONTRACT_2026-11-02.md (commit b8fc2705b1436e1c0fd810917ecc83a2a51d15ca).
- Work is now bounded: freeze logical fields/types → map existing Customer_State/CRM_Final columns → resolve duplicate precedence and trusted identity/config → synthetic extractor/merge/idempotency harness → isolated no-I/O candidate → separate approval for physical writes.
- No new extraction tests are claimed as passing. Existing T-391/T-426 persistence/rollover harness results are reused as prior scoped contract evidence, not live write evidence.


## 2026-11-02 — V2 schema and fixture reuse for Phase 1

- Located and read Library workbook CRM_Test_Data_Pack_V2.xlsx (uploaded 2026-10-22). It contains 13 synthetic tabs, including V2_Customers, V2_Identity_Map, V2_Customer_State, V2_Conversation_Log, V2_Purchase_History and V2_Field_Crosswalk.
- V2 schema reinforces the desired separation: Identity_Map resolves Business_ID + Channel + Channel_Account_ID + Platform_User_ID to Customer_ID; Conversation_Log records each message/response lifecycle; Customer_State is a compact customer snapshot with Recent_Turns(max_turns=5), Conversation_Summary and Memory_Summary.
- The workbook also includes 18 synthetic V2_Adapter_Fixture_Pack cases, including cross-tenant same-platform-ID, incomplete exchange, five-turn history, Opt_Out, legacy sent without delivery receipt, duplicate-header fail-closed and missing-provenance cases. These are reusable fixture material, not accepted implementation passes.
- Canonical reconciliation spec 109 created (64fbf6bc75e54eba229456e068028a3337c5b582); specs 107/108 linked/reconciled. No V2 workbook data was modified or copied to the live Google Sheet.
- Current proposal trims Phase 1 state by moving Customer_Insights/Priority/Buying/Risk analytics to Phase 2 and using generic Domain_Interactions/Cases rather than automotive-specific columns. No physical columns or main workflow were changed.


## 2026-11-02 — Physical mapping prompt prepared

- Confirmed original Customer_State/CRM_Final CSV exports are not in the current Library; the available CRM_Test_Data_Pack_V2.xlsx is a synthetic schema/fixture pack only.
- Created phase-specification/110_GEMINI_READONLY_CUSTOMER_STATE_CRM_FINAL_PROFILE_PROMPT_2026-11-02.md. It requests one aggregate-only, no-change pass on Customer_State, CRM_Final and Business_Config_Master: duplicate-column equality/fill counts, JSON-shape/parseability counts, Recent_Turns completeness, event ID/status/timestamp distributions and config_status active-row count. It forbids printing customer identifiers or message text.
- No live Sheet or workflow was modified. Physical column mapping remains pending this aggregate report.


## 2026-11-02 — Phase 1 synthetic fast-state harness v0.2

- Created isolated n8n workflow Phase 1 — Essential State Extractor / Merge — Synthetic No-I/O Harness; workflow ID bYak3Vn29dUg1oUA; two nodes, inactive, no credentials, no Sheets/API/provider calls, no connection to main.
- Initial run 3829 (19 cases / 50 assertions) was superseded after review found the preliminary model embedded Conversation_Log inside Customer_State and did not retain event independently through state conflict.
- Corrected candidate separates event_store turns/delivery_events from Customer_State, preserves inbound on state conflict, and supports asynchronous delivery confirmation with its own idempotency key and replay.
- Execution 3830: 23/23 cases and 64/64 assertions PASS_CANDIDATE. Covers provenance, scoped idempotency, state conflicts, no-op semantics, source_verified/customer_reported, case resolution, delivery lifecycle, async receipt retry, and five-turn clipping.
- This does not test LLM extraction, original Sheet mapping, delivery-provider capabilities or atomic concurrency; candidate assertions are not added to the accepted Response Builder suite (44 groups / 542 assertions through T-494).
- Spec 112 created. No main workflow, original Sheet, provider or production configuration was changed.



## 2026-11-02 — Supplemental audit contradictions, Bale event scope, harness v0.3

- Reconciled the owner's supplemental Gemini report against its printed code/output; Spec 113 records the contradictions and conservative decisions.
- Recent_Turns visible output lists four item keys (assistant_response, created_at, customer_message, turn_id), inbound_message_id count 0, and no delivery evidence. The final prose claim of six inbound IDs and five exact fixed-slot matches contradicts the printed output (0 full matches for items[0:5], 0 for items[1:6]); keep six legacy pairs unconfirmed.
- Opt-out code output says X.opt_out Boolean false / X.contact_preference null; the report prose reverses them. BE equals Customer_State AW Last_Response_At, so BE is excluded from Opt_Out. BD/contact semantics remain ambiguous. CRM_Final AW is Boolean false in six snapshots but consent policy is not proven.
- Business_Profile printed code output reports 10 keys and 10 header matches with no BP-only keys; prose says 7 and lists different keys. Value-level parity remains to be checked. Business_Config_Master remains canonical config candidate.
- CSV row-width validation passes, but csv.reader strict=True was not used and parse_errors/dropped_rows were hardcoded; strict syntax validation remains open.
- Reviewed official Bale Bot API docs: Chat.id is conversation scope; Message.message_id is unique within chat; sendMessage success returns sent Message. Reviewed public Bot API surface does not document outbound delivery/read receipts. Treat API success as provider acknowledgement, not recipient delivery/read. Cite source URLs in Spec 113.
- Updated synthetic candidate event idempotency to Business_ID + Channel + Channel_Account_ID + Conversation_ID + Inbound_Message_ID; Platform_User_ID remains separate identity-map key.
- Candidate workflow bYak3Vn29dUg1oUA remains inactive/unpublished, two nodes, no credentials or external I/O. Execution 3834: 26/26 cases, 67/67 assertions PASS_CANDIDATE. Recent_Turns requires inbound identity + delivery receipt/time/source. No main, Sheet or provider changes.
- Specs 107/109/112/113, TEST_INDEX, NEXT_ACTION and this SESSION_LOG were updated. Accepted Response Builder count remains 44 groups / 542 assertions through T-494; candidate count not merged.



## 2026-11-02 — Phase 1 extractor envelope validator v0.4

- Extended isolated no-I/O harness bYak3Vn29dUg1oUA with deterministic extractor-envelope validation against Spec 107 logical contract.
- Validator checks JSON/root type, schema version, trusted Business/Customer/Turn/Inbound IDs, expected state version, allowlisted delta fields, item shapes/enums, provenance, inferred/explicit constraints, case resolution evidence, request-part lifecycle ownership, duplicate entity keys and no-op status.
- Model cannot supply trusted identity/version or mark request parts answered_delivered. Unknown fields and unvalidated partial items fail closed. NO_CHANGE does not merge; FAILED/REVIEW_REQUIRED never authorize merge.
- Execution 3835: **42/42 cases / 87/87 assertions PASS_CANDIDATE**. The harness generated synthetic raw JSON strings locally; no model call or provider/Sheet I/O occurred.
- Spec 114 created; Spec 112, TEST_INDEX and NEXT_ACTION updated. Accepted Answer Builder suite remains 44 groups / 542 assertions through T-494; candidate assertions are separate.
- Remaining blocker before real extraction: resolve contradictory Gemini aggregates, freeze schema/lifecycle, design actual Persian prompt, prove delivery acknowledgement semantics, and choose concurrency-safe persistence. No main workflow/Sheet changes, no activation/publication, Phase 2/4 untouched.



## 2026-11-02 — Latest Gemini audit and provider-accepted Recent_Turns design

- Latest report confirms Recent_Turns has six text-complete legacy items but no inbound_message_id or send/delivery proof. Fixed slots have zero complete pair matches in all tested alignments; items[0:5] forward has five customer-only matches and zero assistant-response matches. Legacy items are not imported into canonical Recent_Turns.
- BE equals Last_Response_At and is not Opt_Out. BD/X.contact_preference and X.opt_out semantics remain unresolved; no consent policy is inferred. Business_Profile keys overlap 10/10, but value parity remains untested. Strict CSV parser reports zero csv.Error and width mismatches; live Sheet metadata unavailable.
- Reviewed official Bale Bot API: successful sendMessage returns the sent Message; Chat.id is unique conversation scope; Message.message_id unique within chat. API acceptance is not recipient delivery/read. For conversational memory, recommend Recent_Turns eligibility on send_status=accepted + returned provider_message_id + accepted timestamp/source, while recipient_delivery_status and recipient_read_status remain unknown unless authoritative receipts exist.
- Canonical accepted/delivered timestamps are separate; legacy Last_Response_At remains read-only. Candidate v0.4 execution 3835 (42 cases / 87 assertions PASS_CANDIDATE) does not test this revised rule; v0.5 is required before any physical write proposal.
- No Sheet changes, main workflow execution, real sends, activation/publication, Phase 2 or Phase 4.


## 2026-11-02 — Candidate v0.5 handoff blocked by n8n availability

- Latest Gemini supplemental audit has been reconciled in CURRENT_STATE.md, NEXT_ACTION.md and TEST_INDEX.md.
- Proposed policy change: Successful provider send acceptance (successful API response + returned provider message ID) qualifies the pair for conversational Recent_Turns; recipient-delivery/read remain separate unknown statuses unless explicit receipt exists. Canonical accepted/delivered timestamps must remain distinct; legacy Last_Response_At stays read-only.
- The n8n MCP connection returned UNAVAILABLE during attempts to read/patch the synthetic harness. No update was applied to workflow bYak3Vn29dUg1oUA; its last verified code remains candidate-0.4 / execution 3835 (42 cases / 87 assertions PASS_CANDIDATE) for the old delivered-only rule.
- Required next n8n step when connection is available: update candidate to provider-accepted Recent_Turns eligibility, preserve independent recipient delivery/read fields, add failed/unknown send and ambiguous-timeout no-blind-retry cases, then execute and inspect output. Do not count old 42/87 assertions as evidence for the revised policy.
- Remaining Gemini check is limited to typed value parity for the ten Business_Profile fields overlapping Business_Config_Master. No sheet or main workflow changes; Phase 2/4 out of scope.


## 2026-11-02 — Candidate v0.5 provider-accepted Recent_Turns PASS

- Updated only isolated synthetic workflow bYak3Vn29dUg1oUA. Recent_Turns now qualifies a pair on successful provider acceptance plus provider_message_id, send_accepted_at and source reference; recipient delivery/read remain independent and unknown by default.
- Request parts move to response_sent on provider acceptance. Failed/unknown send is excluded; ambiguous outcome is not blindly retried. Later recipient-delivery evidence enriches the existing pair rather than creating a second one.
- Initial run 3836 found one stale assertion in multi-part request test (expected response_prepared after send acceptance). Updated the test contract and reran as execution **3837**: **46/46 cases / 102/102 assertions PASS_CANDIDATE**, zero failures.
- Verified no external I/O, no live provider, no Sheets read/write, no main workflow touched, no activation/publication. Workflow remains inactive and two nodes with no credentials.
- Updated Specs 107/109/114, TEST_INDEX, NEXT_ACTION and CURRENT_STATE. Accepted Response Builder remains 44 groups / 542 assertions through T-494; candidate assertions are not combined.
- Remaining: typed Business_Profile value parity (Gemini), model-owned delta output envelope with trusted metadata injected outside LLM, source-ref allowlist/provenance enforcement, synthetic Persian extraction quality tests, and persistence concurrency design. No Phase 2/4 or physical Sheet writes.


## 2026-11-02 — Candidate v0.6 and Groq synthetic prompt probe

- Extended no-I/O harness bYak3Vn29dUg1oUA with model-owned delta boundary and trusted metadata/provenance injection. Execution 3838: **53/53 cases / 113/113 assertions PASS_CANDIDATE**.
- Created separate inactive manual workflow z2N88ZLolDp9z5N9 for eight synthetic Persian extractor cases; six nodes; Groq GPT-OSS-120B, structured parser, aggregate-only evaluator. No Sheets/CRM/Qdrant/provider connections.
- Execution 3839 with dedicated Groq - CRM Questions credential failed before model output with HTTP 403 "Access denied. Please check your network settings." Execution 3841 with Groq account credential returned the same 403. Existing temporary credential smoke test execution 3840 using Customer State credential returned the same 403 at its first model call. No prompt-quality result is claimed.
- Restored the Persian prompt workflow to dedicated Groq - CRM Questions credential. It remains inactive. No actual customer data was sent.
- Groq official docs indicate 403 is Forbidden/permission restriction; org/project model permissions may block models. The generic error does not distinguish network/egress from org/project restrictions. NEXT_ACTION records local GET /openai/v1/models diagnostic; key must not be shared in chat.
- Spec 114, TEST_INDEX, NEXT_ACTION and CURRENT_STATE updated. Phase 1 only; no physical writes, main workflow changes, activation, Phase 2 or Phase 4.

## Continuation session — Phase 1 config value parity reconciled (2026-11-02)

- Received the owner-provided Python/Gemini typed comparison for the ten shared Business_Profile / Business_Config_Master keys.
- Raw detector output: 8 exact/type-compatible; 2 raw type mismatches; 0 blanks and 0 other differences.
- Reconciled both mismatches field-specifically: `business_areas` uses Persian-comma-delimited legacy text versus a JSON array; `supported_domains` uses comma-delimited legacy text versus a JSON array. Ordered list members match in both cases.
- Logical value parity is therefore 10/10, with two storage-representation/schema differences, not content differences. Business_Config_Master remains the canonical structured-config candidate; Business_Profile remains read-only.
- Recorded full comparison contract and limitations in Spec 115. No Sheet edits, workflow changes, main execution, provider calls, activation/publication, or live messages occurred.
- Next: obtain the local `/openai/v1/models` GET result to diagnose Groq 403 before retrying Persian prompt quality tests.

## Groq reachability retest — execution 3842 (2026-11-02)

- Re-ran the inactive synthetic Persian probe workflow `z2N88ZLolDp9z5N9` using its existing dedicated `Groq - CRM Questions` credential and `openai/gpt-oss-120b` model. Manual execution **3842** failed in the Agent/Groq model node with HTTP **403**: `Access denied. Please check your network settings.`
- No model response was produced; this is not a prompt-quality result. No Google Sheets, CRM, Qdrant, provider messaging, main workflow execution, activation or publication occurred. Probe remains inactive.
- Public status checks on 2026-11-02 report Groq API and `openai/gpt-oss-120b` operational. This argues against a broad provider outage, but does not prove the exact cause of this n8n request's 403.
- The response is consistent with access/network-policy or project/organization permission restrictions rather than a demonstrated rate-limit/token-quota event. Groq documents 403 as permission restriction; rate limiting is 429. Continue to compare local authenticated `GET /openai/v1/models` against the same call from n8n before changing keys or permissions.

---


## Repeat Groq connectivity check — execution 3843 (2026-11-02)

- User asked to continue checking from n8n while treating the issue as a potentially temporary VPN/network interruption.
- Confirmed the Persian synthetic probe workflow `z2N88ZLolDp9z5N9` remained inactive (`active=false`, `activeVersionId=null`), then manually ran the existing synthetic-only test.
- Execution **3843** failed at the Groq Agent/model node with the same HTTP **403**: `Access denied. Please check your network settings.` No inference output was generated.
- No credential/settings changes, Sheets/CRM/Qdrant access, provider send/receive, main workflow execution, activation or publication occurred.
- Keep the issue classified as a temporary network/VPN-path suspicion pending recovery; do not rotate keys or modify Groq permissions based only on this test. Retry the same small synthetic probe when connectivity may have changed.

---



## Continuation session — Persian extraction prompt + runtime ID hardening (2026-11-03)

- Re-tested isolated Persian prompt workflow z2N88ZLolDp9z5N9 after apparent network recovery. Dedicated Groq - CRM Questions credential returned 400 `organization_restricted` in 3845; Customer State credential did the same in 3846. Separate Groq account reached the Groq model node but Agent hit 429 at 8,000 TPM (6,627 used + 1,603 requested) in 3847. P01 inference later succeeded in 3849; 403s recurred intermittently (3850, 3856, 3859).
- P01–P08 synthetic behavior passed after clarifying that an explicit customer-reported purchase must be a separate `domain_interactions` event from an open delivery issue. P02 initial behavioral miss 3851; prompt clarified and P02 passed 3860; regression batches 3861 (P01–P04) and 3862 (P05–P08) passed 8/8 total.
- Added prompt spot-check instructions: preserve customer language in human-readable values, omit model-authored record IDs, and allow `supersedes_fact_id` only when copied from current state. P08 3863, P02 3864 and P07 3865 passed; full eight-case regression under this final prompt revision remains open.
- Candidate no-I/O harness bYak3Vn29dUg1oUA advanced to v0.7. Deterministic runtime IDs, trusted current-state ID preservation, replay stability, and forged supersedes rejection added. Execution 3866 passed **56/56 cases / 131/131 assertions PASS_CANDIDATE**.
- Persian probe was restored to its original baseline: original 8 synthetic cases, dedicated credential, GPT-OSS-120B/1,800 output cap, inactive. Verified main bale_crm 2 unchanged at version 65ad1952-07cc-4bc5-8c46-d093f8be3237, 70 nodes, inactive/unpublished. No Sheets/CRM/Qdrant/provider I/O, no main execution or publish/activate.
- Full details: Spec 116. Next: resolve dedicated Groq organization restriction or obtain explicit approval for alternate test credential; rerun final prompt under all eight cases; then continue isolated adapter/persistence design.


## Continuation session — final Persian prompt regression 8/8 (2026-11-03)

- Reapplied the final strict Persian prompt to inactive synthetic workflow z2N88ZLolDp9z5N9 using temporary separate `Groq account` credential: explicit customer-reported purchase event is separate from open delivery case; same-language human-readable values; no model-authored record IDs; only exact trusted supersedes_fact_id on correction.
- Execution **3867** passed P01–P04 (4/4); Execution **3868** passed P05–P08 (4/4). All eight met contract and expected behavior; Persian questions/summaries remained Persian; generated IDs were omitted.
- Restored the test workflow to original baseline: version **2ef6ceed-4837-44f4-820e-2f129e7c0609**, 6 nodes, 8 original synthetic test cases, dedicated `Groq - CRM Questions` credential, GPT-OSS-120B, maxTokens 1800, inactive/activeVersionId null.
- No-I/O candidate v0.7 / Execution **3866** remains 56/56 cases / 131/131 assertions PASS_CANDIDATE. Main `bale_crm 2` remains unchanged version **65ad1952-07cc-4bc5-8c46-d093f8be3237**, 70 nodes, inactive/unpublished.
- No Sheet, CRM, Qdrant, provider send/receive or main workflow execution; no activation/publication. Spec 116 extended with final result. Next: resolve/approve credential path and build only an isolated production-shaped adapter with v0.7 ID injection.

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



## Phase 1 capacity checkpoint — context packer v1.1 and live large-state synthetic test (2026-11-02)

- Isolated no-I/O harness candidate **v1.1 / execution 3877** passed **69/69 cases / 167 assertions PASS_CANDIDATE**. It now includes a conservative context-token heuristic, 2,000-token dynamic budget, five latest provider-accepted turns, query-relevance ranking with Persian/Arabic digit normalization, exclusion of raw CRM/purchase/service histories, and fail-closed oversized inbound/current-request checks.
- Live Groq single-request synthetic profile test **execution 3882 PASS**: raw 801,525-char state with 1,000 facts, 100 preferences, 100 needs, 20 active cases, 20 open questions, 20 turns, 500 purchase records, 300 service records and 1,000 CRM logs was packed to 3,460 chars / 1,602 heuristic dynamic tokens. It preserved 5 recent accepted turns and query-relevant facts/current request. Groq returned valid JSON and a clarification update; no raw histories were sent.
- Account evidence: organization TPM cap is 8,000. Previous 429 was 6,627 used + 1,603 requested = 8,230. Context window (131,072) and max completion (65,536) are separate. Prompt caching is supported for GPT-OSS-120B with exact prefix; cached tokens do not count on a hit, but cache hits are not guaranteed.
- Main `bale_crm 2` remains inactive. Read-only inspection found 14 AI Agents and 15 Groq models; six core prompts total 37,490 chars (~18.7K using the conservative 2-char/token heuristic if all six were invoked uncached). Actual per-turn agent path/usage is not measured and must be instrumented before activation.
- The eight-case synthetic prompt suite execution **3883** failed before inference with intermittent HTTP 403 `Access denied. Please check your network settings.` The probe is now restored to eight cases, batch size 1, 18-second spacing, alternate existing `Groq account` credential, and remains inactive.
- Full design/limits/input rules: Spec 116. No Sheets writes, main execution, activation/publication or live messages.

---


## Correction — eight-case prompt regression execution 3883 (2026-11-02)

- The throttled eight-case Persian prompt test execution **3883** has now completed with **ERROR before inference**. The first Groq Agent/model request returned HTTP 403 `Access denied. Please check your network settings.`; no case output or prompt-quality assertions were generated. This is an access/network failure, not an LLM behavior failure and not a 429 token-limit event.
- The probe workflow `z2N88ZLolDp9z5N9` remains restored to eight synthetic cases, batch size 1, 18-second spacing, existing alternate `Groq account` credential, and remains inactive.
- Keep the single-request large-state Groq success (execution 3882) separate: that test passed and validated the packer/model on one synthetic high-volume customer profile. Do not mark the full eight-case prompt suite PASS.
- Main workflow remains inactive and unmodified. No Sheets writes, provider messaging, activation/publication or live customer data.

---



## Capacity continuation — measured Groq usage and admission candidate v1.2 (2026-11-03)

- Read execution 3882 in detail: Groq node usage was exact at **2,248 prompt tokens, 780 completion tokens, 3,028 total**; cached-token details were not exposed. The preflight estimate was 1,810, undercounting prompt by 438.
- Read n8n state: context/merge harness bYak3Vn29dUg1oUA was inactive; Persian prompt probe z2N88ZLolDp9z5N9 was inactive; main bale_crm 2 was inactive and had 70 nodes. No main execution was run.
- Read-only verified execution 3883 was blocked before model inference by 403; do not count it as quality pass/fail.
- Updated only the isolated no-I/O harness to candidate v1.2. Added deterministic rolling 60-second org TPM budget reservation/reconciliation helper. Manual execution **3884** passed **74/74 cases / 177/177 assertions PASS_CANDIDATE**.
- Reservation policy: 6,000 TPM target under observed 8,000 TPM ceiling; 1.25 safety multiplier for estimated prompt input; reserve configured maximum completion; count in-flight reservations; reconcile using provider usage; keep reservation when usage is missing.
- Remaining: integrate usage capture on all six core agents, build persistent atomic shared limiter with lease recovery and provider retry-after/header handling, measure real per-turn call path, rerun Persian 8-case suite after network stabilizes. No Google Sheets changes, live send/receive, activation/publication, Phase 2/4.


## Reservation lifecycle hardening — candidate v1.3 (2026-11-03)

- Reviewed v1.2 reservation semantics and identified a potential undercount if a long-running/incomplete provider call remained in flight beyond 60 seconds. Updated the no-I/O helper so pending reservations do not expire automatically; after 120 seconds unresolved, they become stale and hold the budget until explicit recovery.
- First execution 3885 failed because the test fixture's reservation plus new request did not exceed the 6K target. Corrected the fixture only; final execution **3886 passed 76/76 cases / 181 assertions**.
- No provider request, Sheets access/write, main workflow execution, activation/publication or live messaging.


## Continuation — Phase 1 context, durable memory and model-capacity architecture (2026-11-03)

- Read-only inspection of main `bale_crm 2`: 70 nodes, inactive/unpublished, unchanged. Confirmed six core response Agents with conditional Product/Service Evidence branches.
- Inspected current Context Builder and Agent templates. Main already carries structured durable-memory fields and role-specific projections; recent context is capped at five in downstream context, further reduced to 2 turns for Customer State and 3 for CRM prioritization. Character budgets (17K/12K/12K) are not token budgets.
- Executions: T-444 3531 (22/22), T-440 3520 (3/3), T-426 3444 (49/49). T-444/T-440 use stale copies of main Context Builder. T-426 uses old delivery-ack turn qualification and must be reconciled to provider-acceptance semantics.
- Scanned 87/93 workflow definitions; six were inaccessible to MCP. `grok n1` is used in Phase 2; `grok n2`–`grok n14` were not seen in accessible workflows, but cannot yet be declared unused across all workflows.
- Corrected capacity assumption against current Groq docs: TPM is organization-level; separate accounts/organizations have separate buckets, same-org keys share. Do not impose one global 8K budget. Capture per-org limits and response headers.
- Created architecture specification `phase-specification/117_PHASE1_RESPONSE_CONTEXT_MEMORY_AND_AGENT_CAPACITY_ARCHITECTURE_2026-11-03.md`; no workflow/model/credential changes, no Google Sheets changes, no live I/O, no main workflow execution, no activation/publication.



## Current-source Context Builder and provider-acceptance regression — 2026-11-03

- T-444 test workflow updated to use the exact current `Build Answer Context` source from inactive main `bale_crm 2`. The node expects one inbound item per execution, so five synthetic cases were run individually. Final aggregate: executions 3888–3893, 5 cases / 22/22 assertions PASS. F4 assertion was corrected to treat an absent non-requested domain as correctly excluded; main code was not defective.
- T-426 memory rollover contract updated: successful provider acceptance (provider message ID, accepted timestamp, trusted source reference) qualifies a Recent_Turns pair; recipient delivery/read remain separate metadata. Failed acceptance does not commit. Execution 3895: 9 cases / 51/51 assertions PASS.
- Main remains 70 nodes, inactive/unpublished and unchanged. Test harnesses remain inactive; no Sheets/CRM/Qdrant/provider I/O, no real messaging, no activation/publication.
- Remaining: strict provider-accepted recent-pair adapter, dynamic 5/10/15 window policy, selective older CRM retrieval, current-path model telemetry/benchmark, and physical persistence/concurrency gates. Full architecture: `phase-specification/117_PHASE1_RESPONSE_CONTEXT_MEMORY_AND_AGENT_CAPACITY_ARCHITECTURE_2026-11-03.md`.



## Long-message context budget design refinement — 2026-11-03

- Read-only review of exact current main Context Builder found historical pair excerpts bounded to 160 customer / 120 assistant characters, without visible per-side truncation flags/original length.
- Added a design gate to Spec 117: token-weighted pair budgeting, provenance references, explicit clipping indicators, selective full-message retrieval, and no silent clipping of the current inbound message. No main changes.



## Continued Phase 1 — all-workflow credential scan, T-446 adapter and Groq Cloudflare diagnosis (2026-11-03)

- Re-read the six previously MCP-inaccessible workflows after the user enabled access. All 93 original workflow definitions are now readable. n2–n14 were absent from all 93; n1 is used in Phase 2. The T-446 test harness contains no credentials, so 13 unused credential candidates remain unassigned. This is workflow-level availability only; API validity and Groq org/project mapping are not proven.
- Created T-446 workflow PYtUi2PulK0rvb0P in the user's personal Eren work project, manual-only, inactive, three code/manual nodes, no credentials. Execution 3896 passed 18 cases / 65 assertions PASS_CANDIDATE for provider-accepted Recent_Turns qualification, scope isolation, replay dedup/conflict, dynamic 5/10/15 policy, long-message budget/truncation metadata/full-text refs, and current inbound fail-closed.
- Tested n2/n3/n4 and previously working Groq account one at a time in the synthetic smoke workflow; executions 3897–3900 all failed with the same 403 before model inference.
- Added a temporary unauthenticated GET to https://api.groq.com/openai/v1/models; execution 3902 returned Cloudflare HTTP 403, server: cloudflare, LAX, CF-Ray a54d0af388443050-LAX. No API key was sent. This proves an edge/egress deny before authentication, not TPM. Public status aggregators reported Groq operational on 2026-11-03; this appears narrower than a provider-wide outage.
- Restored the temporary smoke workflow to its original 14 nodes, original six credentials, all six branches enabled, inactive; removed the temporary HTTP node; n2/n3/n4 no longer assigned.
- Main bale_crm 2 remains unchanged, 70 nodes, inactive/unpublished. No Sheets/CRM/Qdrant I/O, real messaging, activation or publication.



## T-447 current-source Context Builder candidate complete — 2026-11-03

- Created inactive 4-node synthetic workflow b9texs6ol4FFbeMb, copied exact current main Build Answer Context source. Candidate policy: 5 default, 10 for unresolved reference, 15 for multi-hop chain, other requests fallback5 and warn. Both initial slice and recursive context-budget array limit use the same value.
- Candidate carries provider-accepted turn identity, original customer/assistant lengths, per-speaker truncation flags, trusted source refs and requires_full_text_retrieval; does not re-clip the received excerpt to 160/120.
- A missing window_policy initially raised TypeError in execution 3906; fixed with safe empty-object normalization, then default case passed 3907.
- W01/W02/W03/W04/W05 results: executions 3903/3904/3905/3907/3908; 5 scenarios / 16 assertions PASS_CANDIDATE.
- Candidate fixture runner restored to default index0; candidate remains inactive/unpublished. Main bale_crm 2 unchanged (70 nodes, version 65ad1952-07cc-4bc5-8c46-d093f8be3237, inactive/unpublished). No Sheet/API/Qdrant/provider I/O or real messaging.
- Next: synthetic join test T-446 strict pair adapter output -> T-447 Context Builder input, before any main workflow integration.


## T-449 durable-memory projection complete; T-450 downstream context cap discovered — 2026-11-03

- Ran T-449 durable memory fixtures through T-447 current-source Context Builder: 5, 10 and 15 recent-pair windows retain customer-reported vehicle, repeated-service aggregate, 4 explicit preferences, purchase/service aggregates with provenance, active case and current request. Current explicit vehicle-change message remains distinct from old fact; missing optional Phase 2 insight does not block. Five cases, 25/25 PASS_CANDIDATE (3923, 3925/3987, 3926, 3927, 3928).
- Read-only inspection of live main established that Build Response Planning Context and Build Response Writer Context both have another hard-coded 5-item recent_turns cap in their context-budget compactor. This means dynamic 10/15 from T-447 currently gets reduced downstream; T-450 is required.
- Tried n8n MCP reads before T-450; MCP repeatedly returned UNAVAILABLE. No T-450 created, no downstream workflow modified, no main edits/execution, no Sheets/CRM/provider I/O.
- Main remains inactive/unpublished, unchanged.

## Canonical customer memory schema cross-check — T-451 follow-up (2026-11-03)

- Read user Library workbook CRM_Customer_Context_Test_Fixture.xlsx (six-tab synthetic fixture). Canonical nested JSON keys: Purchase_History.purchase_count and Service_History.service_count; plus last_purchase_date/last_purchase/favorite_products/favorite_categories and last_service_date/last_service/frequent_services.
- Main Customer State & Style Analyst and CRM Question Prioritizer explicitly project purchase_count/service_count, so T-449's total_count fixture did not prove those exact fields reach Agents. The T-449 25/25 evidence is only a Context Builder pass-through test.
- Fixture Field_Mapping says the earlier flat field schema requires nested mapping for purchase/service fields; Build Customer Context consumes nested Purchase_History/Service_History JSON, with no evidence of flat-field auto-merge. The Nov 2 CSV audit confirms 58 Customer_State columns / 1 row but does not print the full header map.
- T-451 added as a required gate: canonical count-key test plus actual physical Customer_State header mapping; no Sheet changes or main edits until proven.


## 2026-11-03 — T-452 source-shape and Strategy/Writer join

- Received the Gemini/owner audit reconstruction for Customer_State and CRM_Final ordered headers. It confirms 58 Customer_State columns A:BF and 49 CRM_Final columns A:AW, with nine duplicate Customer_State header groups. Raw CSV search in the supplied workspace returned no files, so the ordered list and value claims remain owner-reported/reconstructed rather than independently byte-verified.
- Recomputed duplicate positions from the supplied header arrays: Updated_At E/BF; Conversation_Summary Q/AG; Memory_Summary R/AH; Customer_Insights S/AI; Last_Message_At Y/AV; Last_Response_At Z/AW; Processing_Status AA/AY; Response_Status AB/AZ; Memory_Version AC/AD/AX. The report says AD contains “تعویض روغن”; AC versus AX remains unresolved.
- Cross-checked the header arrays: Customer_State has no Purchase_Count or Service_Count columns; CRM_Final has Purchase_Count AA and Service_Count AF. Therefore canonical Customer_State counts must come from nested JSON columns M/N unless a scoped join to CRM_Final is separately verified. The Gemini narrative claiming flat counts in Customer_State conflicts with its own ordered header list.
- Recent_Turns reported as 6 items with only turn_id, customer_message, assistant_response, created_at; no provider/inbound IDs, send-acceptance timestamp/provenance, or delivery receipts. Response_Status=sent is not proof of provider acceptance or client delivery. Fixed-slot exact-match narrative rejected due contradictory code output.
- Read-only main inspection confirmed Build Customer Context and Build Answer Context have no provider-acceptance qualification filter. The latter currently projects only four recent-turn text/ID fields. Main remains untouched and inactive.
- T-452 workflow grZVbshtRVbwmz89 was extended as a synthetic-only adapter→Planning→Strategy→Writer regression. First verifier RED baseline Execution 4064: 7/10, with 3 expected failures (both canonical count keys and unverified-pair exclusion). After mapping canonical nested JSON and requiring explicit scoped provider-acceptance metadata, Execution 4070 R01 source-shaped negative case: 10/10 PASS_CANDIDATE; canonical purchase/service count and durable memory reach Writer, while all 6 text-only turns are excluded (eligible 0, unverified 6). Execution 4068 R04 positive case: 6/6 PASS_CANDIDATE; a fully scoped provider-accepted pair reaches Writer, but recipient delivery/read remain unknown.
- T-452 candidate remains inactive and no-I/O. Main bale_crm 2 read-back remains version 65ad1952-07cc-4bc5-8c46-d093f8be3237, 70 nodes, inactive/unpublished, 0 triggers. No Sheet/CRM/Qdrant writes, no main execution, no live messages, no Groq calls.
- Next: resolve duplicate-column live values and Google Sheets object return behavior; verify/implement Opt_Out timestamp hard control; wire T-446 scoped provider-acceptance/dedup gate before main Build Answer Context; then extend T-452 edge cases before proposing any main patch.


## 2026-11-03 — T-453 Opt_Out timestamp hard-control regression

- Inspected every main workflow node's parameters for Opt_Out/opt_out. The main Build Customer Context parses Automation_State but does not read the separate Opt_Out column. The only opt_out reference in main node parameters is a projection into CRM Question Prioritizer; no Response Guard or send-path hard suppression condition was found. The main Build Customer Context and Build Answer Context also have no provider-acceptance gate.
- Gemini/owner report says Customer_State BE Opt_Out is an ISO timestamp, not a boolean; user/project context defines Opt_Out as a hard control. Added R05 to the inactive synthetic joined candidate with explicit timestamp 2026-10-30T09:15:00-05:00 and stale Automation_State.opt_out=false.
- RED Execution 4075: verifier FAIL 0/4; timestamp lost, Writer automation state absent, Strategy still offer_help=true / sales_intensity=high / answer_status=complete.
- Implemented only in inactive candidate: non-empty Opt_Out timestamp overrides stale JSON false, adds opt_out_at/source, Planning Context and Writer Context retain automation_state, and deterministic Strategy emits suppress_response=true, response_allowed=false, answer_status=suppressed, offer_help=false and sales_intensity=none.
- GREEN Execution 4076: **4/4 PASS_CANDIDATE**.
- Re-ran other cases under T-453: Execution 4077 source-shaped no-acceptance case = 10/10; Execution 4078 positive scoped accepted pair = 6/6; Execution 4079 final default selection = 10/10. No external I/O, no live provider, no main execution, no Sheet/CRM/Qdrant writes, no outbound messages.
- Final candidate read-back: grZVbshtRVbwmz89, name CRM T-452/T-453 Customer_State to Strategy and Writer — Synthetic No I/O, version 6cf3bbfd-23e0-46cd-a5cd-6f3edf486458, 8 nodes, inactive. Default selection restored to R01 unverified text-only source shape.
- Main read-back remains bale_crm 2 version 65ad1952-07cc-4bc5-8c46-d093f8be3237, 70 nodes, inactive/unpublished, triggerCount=0. No main changes.
- Next: reproduce the opt-out mapping and hard suppression in an isolated copy of the actual main path including final Guard/sender routing; integrate provider acceptance gate; resolve duplicate source columns and verify live read shape before any main patch.



## 2026-11-03 — T-454 deterministic IF branch test

- Read-only main graph inspection confirmed the actual response path: Build Response Writer Context → Response Writer Agent → Response Guard. The current main writer-context projection omits automation_state, and Response Guard source has no Opt_Out/opt_out/contact-preference enforcement. Main Build Customer Context still does not map explicit Opt_Out/Contact_Preference.
- Extended inactive synthetic candidate grZVbshtRVbwmz89 with T-453 deterministic response gate and T-454 IF. True output routes to a no-I/O Writer Invocation Probe; false output bypasses the probe and routes to verifier. This is not the actual Writer Agent/Guard/sender.
- Execution 4080 was expected RED (R05 4/5, missing branch gate result). After gate insertion, 4081 verified strategy gate 5/5. Explicit IF branch runs: 4085 R01 allowed branch 12/12, probe executed; 4086 R05 opt-out branch 6/6, probe node absent from runData; 4087 R04 accepted-pair branch 8/8, probe executed; 4088 final default R01 12/12. All synthetic no-I/O, no live provider.
- Candidate final observed version 56325228-7944-4592-8d63-16cbfb5f4f83, 11 nodes, inactive; default selector restored to R01 (text-only unverified Recent_Turns). Main remained version 65ad1952-07cc-4bc5-8c46-d093f8be3237, 70 nodes, inactive/unpublished, 0 triggers.
- No main edit/execution, no Sheet/CRM/Qdrant writes, no live send/receive. Next step is an isolated exact-main Writer Context + Response Guard harness with deterministic mock Writer and no sender I/O, then merge T-446 acceptance/dedup logic and test negative/positive cases.


## 2026-11-03 — T-455 copied main Guard and T-456 source-independent gate

- Copied the exact current main Response Guard code from bale_crm 2 into inactive candidate grZVbshtRVbwmz89 (T-455 Copied Main Response Guard). Read-back byte equality with main Guard was true; code size 103,600 chars. Its referenced nodes Build Answer Context, Build Response Planning Context, Response Strategy Agent and Build Response Writer Context exist in candidate. A synthetic Writer Probe emits a neutral acknowledgement only; no live LLM/Writer/sender.
- Initial T-455 R01 RED Execution 4089 = 12/13 because Guard had not yet been included. First exact Guard run output passed but the outcome probe had a regex parsing error (4090) and then omitted previous context (4091). After fixing the parser and restoring Writer Context into the probe, Execution 4092 R01 = 13/13. Execution 4093 R05 = 7/7 with Opt_Out path bypassing both Writer and copied Guard. Execution 4094 R04 = 9/9 with valid accepted pair reaching copied Guard and Guard status passed.
- Inspected exact main context propagation: Build Answer Context passes customer.context.automation_state; Build Response Planning Context drops it; Build Response Writer Context also drops it. The main path remains Build Response Writer Context → Response Writer Agent → Response Guard.
- Added T-456 test assertion that Opt_Out must remain a hard block even if Strategy/Writer never sees the field. RED Execution 4096 R05 = 5/7 while candidate still passed Opt_Out state to Planning/Strategy, proving test differentiated this dependency. Removed automation_state from Planning and Writer projections (matching main) and changed gate to read directly from Build Answer Context. GREEN Execution 4097 R05 = 7/7: source Builder has opt_out=true/timestamp, Strategy is unaware (normal response_allowed=true, offer_help=true, sales_intensity=high), but Gate blocks with customer_opt_out; Writer Probe and copied Guard absent from runData. Execution 4098 R01 = 13/13 normal gate + copied Guard passed. Execution 4099 R04 = 9/9 accepted pair and copied Guard passed. Execution 4100 final default R01 = 13/13.
- Candidate renamed CRM T-452–T-456 Response Gate and Main Guard — Synthetic No I/O; current observed version a2975634-912a-4399-b8b1-bb3d15b8b5d6, 13 nodes, inactive, default R01. No main edit/execution, no Sheet/CRM/Qdrant write, no real message send/receive, no live provider.
- Main read-back remains 5JoiNHqrA5YFLnYS version 65ad1952-07cc-4bc5-8c46-d093f8be3237, 70 nodes, inactive/unpublished, 0 triggers.
- Next: test explicit input.Opt_Out mapping with exact main Build Customer Context code in isolation; then the small hard gate/IF branch splice before the real Writer Agent in main can be prepared only after isolated confirmation.



## 2026-11-03 — T-456/T-457 exact-main path and raw-pair gate

- Restored T-457 Exact Main Build Customer Context byte-for-byte from live main; confirmed exact code match. Also confirmed exact byte matches for Build Response Planning Context, Build Response Writer Context and Response Guard (copied sizes: 5,104 / 17,079 / 23,119 / 103,600 chars respectively).
- Main Build Customer Context maps Recent_Turns to only turn_id, customer_message, assistant_response, created_at and does not read physical Opt_Out. Candidate Build Answer Context now reads the raw physical-row Recent_Turns and Opt_Out, validates exact scoped provider acceptance, counts rejections, deduplicates identical replay, rejects both sides of conflicting replay IDs, and keeps delivery/read separate.
- T-456 R06 Execution 4108 after exact-main Builder restore: **11/11 PASS_CANDIDATE**. 10 source rows → 5 valid before dedup, 1 exact duplicate collapsed, 2 conflicting records removed together, 5 invalid rows rejected (business/customer scope mismatch, missing inbound/provider IDs, failed provider send), final 2 pairs. One remaining pair has send_status=accepted and recipient_delivery_status=failed, read=unknown; it remains history as acceptance is distinct from delivery.
- T-457 R05 Opt_Out Execution 4107: **9/9 PASS_CANDIDATE**. Main Builder sees automation opt_out=false and no opt_out_at; physical-row Adapter maps timestamp 2026-10-30T09:15:00-05:00 as opt_out=true. Pre-writer Gate blocks; IF false route bypasses Writer Probe and copied Guard.
- R01 normal source-shape Execution 4109: **14/14 PASS_CANDIDATE**. Six text-only turns excluded; count keys/memory/preferences survive; normal route enters synthetic Writer Probe and copied Guard passes.
- Candidate current version observed 16ffe64e-71dd-4528-8e28-404b0a27624e, 15 nodes, inactive; default R01. Main still 5JoiNHqrA5YFLnYS version 65ad1952-07cc-4bc5-8c46-d093f8be3237, 70 nodes, inactive/unpublished, no triggers. No main edit/execution, no live LLM/provider/sender, no Sheets/CRM/Qdrant writes, no real messages.
- Next: prove actual duplicate physical header values and Google Sheets return semantics, confirm real Opt_Out/Contact_Preference values, then consider isolated release candidate for integrating the adapter/gate; Groq egress 403 remains live-LLM blocker.



## 2026-11-03 — T-458 source-preserving adapter and complete isolated response path

- Re-read n8n preferences (none configured), candidate and main details. Candidate grZVbshtRVbwmz89 was inactive throughout. Main bale_crm 2 remained version 65ad1952-07cc-4bc5-8c46-d093f8be3237, 70 nodes, active=false, activeVersionId=null, triggerCount=0.
- T-457 isolated exact copy of main Build Customer Context was patched: it retains raw parsed Recent_Turns in private recent_turns_source while keeping a compact 4-field recent_turns projection; it maps a valid non-empty physical Opt_Out timestamp into automation_state.opt_out, opt_out_at and source at the source boundary. Node renamed T-457 Patched Main Build Customer Context.
- Build Answer Context no longer reads T-457 Build Physical Customer_State Row as a side channel. It reads only mainState.recent_turns_source and mainState.automation_state. Tests R06 show ten raw metadata-bearing items make it through the Builder; adapter correctly filters/deduplicates from that source.
- Planning Context initially omitted automation_state; this made Response Strategy unaware despite source adapter mapping. Fixed Planning and Writer projections to include automation_state and removed it from optional context-budget drop lists. Response Strategy now sees opt-out and outputs suppressed/response_allowed=false/offer_help=false/sales_intensity=none. R05 Execution 4115 = 9/9.
- R08 context pressure case: a 20,000-character optional profile triggered Planning compaction (profile/metadata omitted); automation_state opt_out and timestamp still survived Writer; Strategy stayed suppressed and gate bypassed Writer/Guard. Execution 4117 = 6/6.
- R06 source-preservation rerun Execution 4113 = 11/11; later final same-pipeline rerun Execution 4122 = 11/11. Confirms scope, exact replay, same-key conflicts, missing IDs, failed sends and accepted-but-undelivered status; raw provider metadata survives Builder without side channel.
- Added R07 cross-key uniqueness checks across scoped provider_message_id, inbound_message_id and turn_id. First R07 run 4111 had one test-fixture assertion mismatch because turn-id fixture also inadvertently reused a provider ID; fixture was isolated with independent provider IDs and final Execution 4118 = 8/8; all six records involved in cross-key collisions removed, safe pair retained.
- Re-ran normal and prior behavior under final context changes: R01 Execution 4121 and final-default Execution 4125 = 14/14; R02 open complaint 4123 = 5/5; R03 current vehicle correction 4124 = 3/3; R04 scoped accepted pair 4120 = 9/9; R05 Opt_Out 4115 = 9/9; R06 4122 = 11/11; R07 4118 = 8/8; R08 4117 = 6/6. Final total = 65/65 PASS_CANDIDATE.
- Candidate now has 15 nodes, latest read-back version 5ea8daaa-8b51-4b7f-b2e7-c3d2e97291f2, inactive; default fixture set back to R01. Copied Main Response Guard code was compared byte-for-byte to current main and matched. No sender/HTTP/provider node exists; Writer Probe is synthetic no-I/O only.
- Unresolved: raw CSV/actual live Sheets duplicate-header read shape still not verified; actual main remains unchanged. Accepted-but-undelivered content is retained with delivery=failed/read=unknown, but production Writer visibility rule for assistant_response needs explicit treatment so it cannot be described as customer-seen.


## 2026-11-03 — T-460 Writer history-visibility contract and final regressions

- Added root response_history_policy to candidate Build Response Writer Context. It specifies the assistant_response_visibility_field, requires visibility exactly true before claiming prior assistant text was customer-visible, prohibits claims that unconfirmed/not_delivered responses were received/saw/read/told, and states Provider acceptance is not delivery proof. Added response_history_policy to the context-budget hardPath to protect it from compaction. Main Writer Agent systemMessage was not modified.
- R04 Execution 4144 = 11/11 PASS_CANDIDATE: accepted pair with delivery/read unknown is unconfirmed/customer_visible=false; explicit Writer policy appears in Writer Context.
- R06 Execution 4145 = 12/12 PASS_CANDIDATE: raw Recent_Turns source survives Builder; exact duplicate deduped; conflicting and cross-scope/missing-ID/failed-send rows rejected; accepted-but-delivery-failed record is not_delivered/customer_visible=false; unknown delivery record is unconfirmed/false; Writer policy is present.
- R09 Execution 4146 = 9/9 PASS_CANDIDATE: accepted status with surrounding whitespace/case variation normalized; missing acceptance source ref/time and failed send rejected; delivered receipt produces confirmed_delivered/customer_visible=true; policy present.
- R05 Execution 4139 = 9/9 valid ISO Opt_Out; R10 Execution 4133 = 5/5 malformed non-empty Opt_Out fails closed; R11 Execution 4135 = 5/5 physical FALSE does not clear pre-existing hard opt-out.
- Final R01 Execution 4147 = 14/14 PASS_CANDIDATE with Writer visibility policy present and exact copied main Guard passing.
- Existing R02=5/5 (4123), R03=3/3 (4124), R07=8/8 (4118), R08=6/6 (4117). Final combined T-460 suite = 87/87 PASS_CANDIDATE assertions.
- Candidate final version ed061f90-5ec5-4734-95e9-362f903a7d7e, 15 nodes, inactive; selector reset to R01. No send/HTTP/provider node. Copied Guard remains exact-match with current main Guard.
- Main bale_crm 2 unchanged at version 65ad1952-07cc-4bc5-8c46-d093f8be3237, 70 nodes, inactive, 0 triggers. No main edit/execute/publish/activate; no live Sheet/CRM/Qdrant writes, actual LLM or sender.
- Remaining main integration gate: add the explicit visibility rule to the actual main Response Writer Agent systemMessage during a reviewed main patch and test the no-send path; verify raw CSV/Sheet duplicate-header behavior first. Accepted-but-undelivered assistant text currently retained but visibility=false; the live Writer must obey the policy or production should omit that text.



## 2026-11-03 — T-461 Writer-stage context budget and visibility contract regression

- Added R12_WRITER_POLICY_SURVIVES_WRITER_COMPACTION. Initial attempt with writer max 6,000 failed closed at 7,032>6,000; this was the intended fail-closed budget protection and not treated as pass. Restored normal max to 12,000 and changed R12 fixture to a 6,000-char optional customer profile.
- Final R12 Execution 4153: Planning serialized_chars 11,334/12,000 without compaction; Writer-stage compaction triggered and removed customer.context.metadata, customer.metadata and customer.context.profile; Writer output 6,929/12,000, root response_history_policy and visibility path remained; normal Gate allowed and copied Guard passed; **6/6 PASS_CANDIDATE**.
- Restored R01 default and 12,000 writer budget. Final R01 Execution 4154: **14/14 PASS_CANDIDATE**, writer output 6,920/12,000, policy present, gate allowed, copied main Guard passed.
- Final T-461 R01–R12 matrix: **93/93 PASS_CANDIDATE**. R01 4154 14/14; R02 4123 5/5; R03 4124 3/3; R04 4144 11/11; R05 4139 9/9; R06 4145 12/12; R07 4118 8/8; R08 4117 6/6; R09 4146 9/9; R10 4133 5/5; R11 4135 5/5; R12 4153 6/6.
- Final candidate read-back version a058a1ce-b14f-4a5b-9ff7-5cfb0e813df9, 15 nodes, inactive, R01 default, writer budget 12,000, no send/HTTP/provider nodes. Exact copied current Response Guard still matches main.
- Main bale_crm 2 remains unchanged version 65ad1952-07cc-4bc5-8c46-d093f8be3237, 70 nodes, inactive/unpublished, zero triggers. No main edit/execution, no live Sheet/CRM/Qdrant I/O, no LLM or sender calls, no test messages.
- Remaining next gate: raw live Sheet read-shape/duplicate-column proof, then reviewed main patch of Builder/Adapter/Planning/Writer/Strategy/gate and the actual main Writer Agent systemMessage visibility rule. Keep main inactive; no Phase 2.



## 2026-11-03 — T-462 read-only Load Customer State config audit

- Read main node Load Customer State configuration only (no workflow execution or row retrieval). It is n8n-nodes-base.googleSheets v4.7, sheet Customer_State, filtersUI.values[0].lookupColumn=User_ID, lookupValue={{$json.User_ID}}, options.returnFirstMatch=true.
- This confirms first matching row semantics, not duplicate header behavior. No physical row data was read. Duplicate-column object return semantics remain unverified; next proof is Gemini direct read-only lookup of synthetic User_ID CUS-R451 with exact physical column letters/cell values.
- Main bale_crm 2 remains unchanged version 65ad1952-07cc-4bc5-8c46-d093f8be3237, 70 nodes, inactive/unpublished, 0 triggers. T-461 candidate remains inactive, version a058a1ce-b14f-4a5b-9ff7-5cfb0e813df9, 15 nodes, default R01, Writer limit 12,000; final suite R01-R12 = 93/93 PASS_CANDIDATE.



## 2026-11-03 — T-463 correct the local-file vs live-Sheet evidence boundary

- User shared Gemini local scan: no Bale_CRM_Test_*.csv; local workspace lists only Phase4_Universal_Data_Contract_Draft_v0.1.xlsx and v0.3.xlsx. Script uses local glob/pandas only and did not call the connected Google Sheets API, so its conclusion cannot establish whether CUS-R451 exists in live Customer_State/CRM_Final.
- CUS-R451 was generated as a synthetic candidate fixture ID, not a proven Sheet row. Do not use it as the only query key.
- These XLSX workbooks are not attached to this ChatGPT conversation or Library, so their contents were not analyzed here. Google Drive connector search reports DISABLED_BY_ADMIN; no direct Google Sheets access available to this assistant environment.
- Next: Gemini must query connected Bale_CRM_Test Google Sheets directly, list actual tab names and common synthetic User_IDs in Customer_State/CRM_Final, then read rows as ordered 2D arrays to preserve physical duplicate headers and column letters. Main remains inactive.



## 2026-11-04 — T-464–T-477 capacity and finalization roadmap

- User requested identification of system bottlenecks and a numbered task list that defines completion of the full Phase 1 response system.
- User confirmed that the existing Groq credential pool maps to separate organizations and has already been tested; continue system design using this multi-account arrangement and account-specific capacity mapping.
- Public documentation lists RPM, RPD, TPM, TPD, and optionally ITPM/OTPM; whichever applicable limit is reached first blocks additional requests. Account Limits page and actual response headers are authoritative for the selected organization. GPT-OSS 120B model card lists 131,072 context tokens; this does not change the workflow's smaller 12K character payload cap.
- Created TASK_ROADMAP_RESPONSE_CAPACITY_FINALIZATION.md, commit 5d8c8a92cd4f97fbcfc0168f11e8d467a2338d62. Tasks T-464 through T-477 include live credential inventory, provider capacity policy, per-node usage instrumentation, bottleneck baseline, canonical context budget, product/service pipeline optimization, conditional 8–10 specialist architecture, compliant rate scheduler, retries/fault handling, Writer visibility/Guard integration, observability, load tests, and reviewed main integration/release gate.
- Recommended preserve six existing logical agent roles, add History Resolver and Cross-domain Evidence Composer conditionally first; other price/stock and service verifiers only if measured gaps justify them. Do not add calls just to use spare keys. The normal request should invoke only relevant specialists.
- Attempted to read n8n preferences and list credential inventory, but n8n MCP returned Code Mode timeout then UNAVAILABLE/connection failed. Thus the count of unused Groq credentials and their actual organization ownership is not verified. T-464 is blocked pending MCP reconnect.
- No n8n workflow edits were made. Main bale_crm 2 stays inactive/unpublished; candidate remains synthetic/no-I/O. No live LLM calls, message sends or external data writes.



## 2026-11-05 — T-464 live inventory continuation

- n8n MCP access restored. `get_user_preferences` returned `hasPreferences=false`; no n8n modifications were made.
- `search_workflows` returned 105 accessible workflow definitions. `list_credentials` returned 39 accessible credentials, including 28 `groqApi` credentials.
- Main `bale_crm 2` remains inactive: 70 nodes, 15 Groq model nodes, 13 distinct credential IDs, all set to `openai/gpt-oss-120b`. Candidate T-461 remains inactive with no Groq model nodes.
- First-pass details reviewed 22 key workflows. 35 Groq model nodes appeared in ten reviewed workflows, using 14 distinct Groq credential IDs. The remaining workflow definitions still need review; no global unused-credential claim is made yet.
- Active `aliagha` has three Groq model nodes and two Gemini model nodes; all three Groq nodes use the same `Groq account` credential ID also assigned to two nodes in `bale_crm 2`. Active `Product Indexer` has 13 nodes and no Groq model node. CRM/Product/Service Lookup and Service Indexer checked so far have no Groq model nodes.
- `n8n crm phase 2` uses `grok n1`; Phase 3 and Phase 4 use the shared `Groq account` credential. These workflows are inactive and are included for capacity visibility only; no Phase 2 extraction has started.
- Temporary Groq credential smoke and model benchmark workflows plus two synthetic LLM comparison probes also reference existing credentials. The subsequent smoke executions 4165–4167 performed minimal real LLM connectivity calls; all failed before inference with HTTP 403.


## 2026-11-05 — T-464 credential smoke tests and access failure

- Inspected inactive `TEMP - Groq Credential Smoke Test` (`lTrzpy8mTuNLvcxP`): Manual Trigger, Code node with the tiny prompt “Reply exactly OK and nothing else,” and six independent Chain LLM branches. No Sheet, CRM, Qdrant, message provider, HTTP Request, or sender node is present.
- Execution 4165 stopped at first role (Customer State) on HTTP 403 `Access denied. Please check your network settings.`
- Temporarily enabled continue-on-error on the six chain nodes, then execution 4166 showed all six dedicated response-role credentials failed with the same 403.
- Temporarily reassigned the six test branches to six additional CRM-family credentials (Groq account, task generator, product, CRM, service, and resolution), fixed model to GPT-OSS-120B, and ran execution 4167. All six failed with the same 403. Total: 12 distinct credentials tested across GPT-OSS-20B/120B; 12/12 returned 403.
- The response is not a 429 limit response. The cause is not yet established; compare authenticated `GET /openai/v1/models` from local and n8n, then inspect account/project model permissions and network access.
- Restored TEMP workflow first to baseline version `03f320ae-a6b5-44ff-ab13-e567be3a2ca6`, then restored baseline settings/credentials with final version `2cb36cf3-5c3c-4de8-9b8e-9cd841a453a9`. Final read-back: inactive, 14 nodes, original six credentials and original model settings. Main `bale_crm 2` and T-461 candidate remained unchanged and inactive. No production LLM flow, Sheets/CRM/Qdrant write, real message send/receive, or Phase 2 work occurred.


## 2026-11-05 — T-464 unauthenticated egress probe

- To distinguish shared egress failure from key-specific authentication, added one temporary HTTP Request node to the isolated inactive TEMP smoke workflow, using HTTP GET `https://api.groq.com/openai/v1/models`, authentication=None, neverError=true, full response enabled, timeout 15 seconds.
- First run 4168 did not reach the HTTP branch because the existing model branch failed first. Then all six Chain LLM nodes were temporarily disabled and execution 4169 ran the HTTP probe without any model call.
- Execution 4169 returned HTTP 403 from Cloudflare; response body: `{"error":{"message":"Access denied. Please check your network settings."}}`; `server=cloudflare`; `cf-ray=a5598a889f5d6051-ARN`. This request had no API key, so the shared n8n egress/Cloudflare path is the primary blocker to investigate.
- Restored the TEMP workflow by restoring its 14-node baseline version `2cb36cf3-5c3c-4de8-9b8e-9cd841a453a9`; final version `621c425d-4a92-46ae-a505-b1dd3ee73e88`, inactive, 14 nodes, no HTTP probe, original six model credentials and models, chains enabled.
- Main `bale_crm 2` remained version `65ad1952-07cc-4bc5-8c46-d093f8be3237`, inactive 70 nodes. T-461 candidate remained version `a058a1ce-b14f-4a5b-9ff7-5cfb0e813df9`, inactive 15 nodes. No production workflow, Sheets/CRM/Qdrant, sender or real customer message was touched.
- Next diagnostic: compare the no-auth models URL from the user's local browser/network. If local returns 401 while n8n returns Cloudflare 403, investigate n8n's outbound/egress route.


## 2026-11-05 — T-464 completed 105-workflow model-node scan

- Re-read all 105 accessible workflow definitions in bounded batches. All 83 definitions outside the initial 22 key workflows were successfully read; no remaining workflow detail read failed.
- Full estate total: 41 Groq model nodes across 11 workflows, using 14 distinct Groq credential IDs.
- The 11 workflows with Groq model nodes are: `bale_crm 2` (15 nodes / 13 credential IDs), `n8n crm phase 2` (1), `n8n crm phase 3` (1), `n8n crm phase 4` (3), `aliagha` (3 Groq nodes plus 2 Google Gemini nodes), `Phase 1 Persian Essential Extractor` (1), `TEMP - Groq Credential Smoke Test` (6), `TEMP - Groq Model Benchmark` (3), `CRM — Customer Context LLM Comparison` (1), `CRM — Recent Reference Stability 5 vs 10` (1), and `TEMP T-086 Answer System Integration` (6).
- 14 of the 28 stored Groq credentials are not attached to any model node in the 105 scanned workflow definitions: `grok n2`–`grok n14` and `filter builder`. They are unassigned in the scanned n8n workflow estate; no credential secret was read or exposed.
- Active model-bearing workflows: `aliagha` only among those 11; Product Indexer is also active but has no Groq model node. Phase 2/3/4 and all candidate/test workflows with model nodes are inactive.
- This completes the workflow-definition/model-node portion of T-464 (PARTIAL PASS). Per-account organization/project identity, exact Limits-page values, live usage and overlapping execution loads remain under T-465–T-467.


## 2026-11-05 — T-465 post-network-fix Groq credential tests

- User confirmed the local network/VPN issue had been corrected. Re-read n8n preferences (none saved), TEMP smoke workflow and main `bale_crm 2`.
- Main remains unchanged: 70 nodes, 15 Groq model nodes using 13 credential IDs, all configured for GPT-OSS-120B, inactive/unpublished.
- Execution 4203: Customer State initial smoke reached Groq and returned HTTP 400 `organization_restricted`, replacing the previous network 403.
- Execution 4204: all six dedicated response-role credentials tested independently; Customer State and Service Evidence used the original TEMP 20B branch and four other roles used 120B; 6/6 returned `organization_restricted`.
- Execution 4205: seven other distinct credentials used by model nodes in `bale_crm 2` tested on GPT-OSS-120B; all seven returned `OK`: Groq account, task generator, qrok product api, qrok crm api, qrok service api, Groq CRM Dependency Check, Groq Resolution Agent.
- Execution 4206: all 15 credentials not assigned to model nodes in `bale_crm 2` tested on GPT-OSS-120B. `filter builder` returned `OK`; `grok n1`–`grok n14` each returned `organization_restricted`.
- Execution 4208: repeated Customer State and Service Evidence with the exact GPT-OSS-120B model configured in main; both returned `organization_restricted`. Execution 4207 is excluded because the first original branch stopped before the exact-model branches ran.
- Total: all 28 distinct Groq credentials smoke-tested; 8 successful and 20 organization-restricted. No post-correction network 403 or HTTP 429. Error is provider-level organization status/access, not a rate-limit observation.
- Created `GROQ_CREDENTIAL_SMOKE_TEST_2026-11-05.md`, commit `8f699ed828b16005fe968340fb8e30e71857674b`.
- Restored TEMP smoke workflow from the 14-node baseline; final draft version `ffa3d0b8-d6d5-4d4e-acbe-3a5ae93f70e2`, 14 nodes, inactive. Main and T-461 candidate were not changed. No Sheet/CRM/Qdrant writes, no live messages, and no Phase 2 work.
- T-464 inventory is PASS for the 105-workflow/model-node mapping. T-465 remains IN PROGRESS: verify exact account/organization identities and per-account Limits-page details, resolve the 20 restricted credentials, then proceed to T-466 instrumentation and T-467 full-estate load profiling.



## 2026-11-06 — Conversation coordinator architecture and concurrency probes (T-478–T-499)

- User asked for a clear numbered list of all tests to the explicit finish line, and raised a possible same-business multi-copy architecture, shared Sheets/Qdrant risks, and the need to serialize bursts of messages from one conversation.
- Re-read n8n preferences (none saved), main `bale_crm 2`, Product Lookup, Service Lookup, CRM Lookup, Product Indexer, active model-bearing `aliagha`, Groq credentials and project Data Tables.
- Main `bale_crm 2`: 70 nodes, 15 Groq model nodes, eight verified Groq credentials after last allocation, inactive/unpublished. Product/Service/CRM child workflows remain shared. Product Indexer is active and exposes product search, service search and index routes through one dispatcher. No inbound phase-1 queue/inbox table was found; visible Data Tables are Phase4-oriented or Phase2 analysis.
- Current graph: main reads Business_Config_Master and Customer_State. CRM Lookup reads CRM_Final. Product Lookup and Service Lookup reach the same active Product Indexer, which calls Gemini embeddings and Qdrant. Product/Service search is read-only; Index route upserts Qdrant.
- Test harness `TEMP - Parallel Product Service CRM Read Test (Synthetic No Write)` created: ID `OusnOnsv7jSUN4Oq`, 7 nodes, manual only, inactive. Three branches use unique synthetic/nonexistent Customer_IDs per execution; no sends, Sheets/CRM writes or Qdrant upserts.
- Execution 4252: one manual parent execution called Product Lookup, Service Lookup and CRM Lookup successfully. Child timestamps: Product Lookup 4253 (05:10:08.816–05:10:14.156), Service Lookup 4255 (05:10:14.206–05:10:16.367), CRM Lookup 4257 (05:10:16.412–05:10:24.259). This proves all three read services work in sequence, not in parallel within one parent execution.
- Execution 4252 product result returned Product_ID 1005 Castrol 5W40 and Product_ID 1004 Castrol 10W40 for a synthetic Castrol 5W30 query. This is an exact-spec precision failure (T-492). Do not treat the results as a 5W30 match.
- Execution 4252 service result: Service_ID 2001 oil change, 5W30, availability موجود, duration 30 minutes, price 250,000. CRM synthetic nonexistent ID returned 0 rows.
- Updated the temp harness to create a unique synthetic User_ID per execution, then started three independent manual executions:
  - 4258: 05:12:47.966Z–05:12:54.856Z — success
  - 4264: 05:12:53.739Z–05:13:00.192Z — success
  - 4270: 05:12:57.994Z–05:13:04.694Z — success
- Their child Product executions 4259/4265/4271, Service 4261/4267/4273 and CRM 4263/4269/4275 all succeeded. Child timestamps prove that lookup calls overlap across separate parent executions. Product Indexer webhook requests 4260/4262/4266/4268/4272/4274 also succeeded.
- This is preliminary overlapping manual-run evidence at three conversations only. It does not establish n8n Production webhook concurrency or maximum safe capacity. Actual n8n hosting mode, plan, DB/Redis, worker count, production concurrency setting, host resources and connection pool remain unknown in MCP. T-478 must inspect the actual n8n runtime/UI before implementing a queue/workers topology.
- Key architectural conclusion: use one inbound gateway + durable event inbox/idempotency + a Conversation Coordinator + atomic per-conversation lease/fencing token + multiple independent worker executions. Different conversations run concurrently; messages in the same conversation stay ordered and serialized into bounded batches. Do not duplicate the full workflow first. Shared Product/Service/CRM lookup services and Product Indexer should remain shared for same-business worker copies. Full workflow clones only if T-496 proves a measured advantage.
- Qdrant multi-business risk identified: current Product Indexer uses raw Product_ID/Service_ID as point IDs and does not write/filter Business_ID in metadata. Same-business shared reads can continue; different businesses must not share those collections until Business_ID scope or tenant namespace is implemented and regression-tested.
- Google Sheets risk: business-config and customer reads are repeated on each main execution; Business_Config_Master is read without a Sheets-node row filter then filtered in Code. Use a versioned business config cache; Customer_State should be read once per conversation batch; CRM Lookup only when required. Sheets is not the durable queue/lock.
- Created `CONVERSATION_COORDINATOR_SCALING_DESIGN_2026-11-06.md`, commit `5d8d40055f2afc26b783950f7d845b8be4b691ac`.
- Created fixed endpoint test plan `CONVERSATION_COORDINATOR_TEST_PLAN_T478_T499_2026-11-06.md`, commit `235b991c4530991f1c6b43f50c562e4d63be2f12`. Test numbers T-478 through T-499 (22 tests); final test is T-499; no new numbers except a narrowly scoped regression for a newly observed defect.
- Updated `TASK_ROADMAP_RESPONSE_CAPACITY_FINALIZATION.md` with test evidence, statuses and T-499 completion gate; updated `NEXT_ACTION.md` to T-478 runtime discovery and `TEST_INDEX.md` with 4252/4258/4264/4270 evidence.
- Status summary: T-478 BLOCKED/UNKNOWN; T-479 PASS for design only; T-480–T-487 OPEN; T-488 PARTIAL (3 overlapping manual executions); T-489 PARTIAL (shared lookup concurrency across separate parent runs; sequential within one parent); T-490 PARTIAL; T-491 OPEN; T-492 FAIL (spec match); T-493 PARTIAL; T-494–T-499 OPEN.
- Main workflow remains inactive/unpublished. No real message, sender, Sheet write, CRM write, Qdrant upsert or Phase 2 work occurred.



## 2026-11-06 — repeated three-parent and two-parent shared lookup concurrency probes

- Re-read n8n preferences (none saved), main workflow and the inactive 7-node read-only harness `OusnOnsv7jSUN4Oq`.
- Main `bale_crm 2` readback: 70 nodes, version `1d12204a-7cb0-4a86-8ef3-930f0eda24bc`, inactive/unpublished. No main workflow edits or activation in this session.
- Executions 4276, 4281 and 4287 were separate manual runs with unique synthetic customer IDs. Product lookup succeeded 3/3; Service lookup succeeded 3/3. CRM lookup succeeded 1/3 and failed 2/3 with `The DNS server returned an error, perhaps the server is offline` in the Google Sheets Load CRM Records node. The three CRM child executions overlapped.
- Execution 4294 was run sequentially after the burst; Product/Service/CRM all succeeded; CRM completed in 3.376 seconds and returned zero rows for the synthetic ID.
- Executions 4300 and 4305 were launched as two overlapping manual parent runs; both completed successfully. Product/Service/CRM child executions overlapped across parents. CRM reads took ~10.1 seconds and ~17.7 seconds; one Service child took ~19.6 seconds while the other completed in ~1.9 seconds.
- No Google Sheets 429 or 503 was observed in this sample; the failed response was DNS-level. Do not claim this proves a Google API quota issue. Needs isolation of DNS/network and separate quota telemetry.
- Confirmed the parent workflow's `executionOrder: v1` means Product → Service → CRM branches are sequential within a single parent execution; separate parent executions can overlap.
- Qdrant Product/Service search requests were read-only; no upsert or source mutation. Exact product specification issue persisted: 5W30 search returned 5W40 and 10W40 products. T-492 remains FAIL.
- No live customer data, writes, messages or sender operations. Harness remains inactive at 7 nodes, version `55b89cc7-d101-4356-97d8-50438060163d`.
- Created `CONVERSATION_CONCURRENCY_PROBE_2026-11-06.md`; updated architecture design, T-478–T-499 test plan, master roadmap, NEXT_ACTION and TEST_INDEX.
- Next: T-478 still requires actual n8n hosting/runtime discovery. T-490 must isolate CRM DNS failures and measure Business_Config_Master/Customer_State/CRM_Final read behavior. T-492 must fix exact product-spec retrieval before burst acceptance. Keep full cloning and production activation deferred.


## 2026-11-06 — Docker hosting confirmed

- User confirmed n8n runs self-hosted on Docker. T-478 is now PARTIAL: hosting mode is known; exact Compose/Run layout and runtime settings still need inspection.
- Current n8n connector can inspect workflows/executions and credential metadata, but cannot inspect the user's Docker host or environment variables.
- Reviewed current official n8n Queue Mode requirements: one main instance, Redis execution broker, shared database, worker processes; distributed queue setup should use PostgreSQL rather than SQLite. Main/workers must use same n8n version and shared encryption key. Worker concurrency defaults to 10 and must be tuned after checking DB connection pool, host resources and provider capacity.
- Queue Mode handles global n8n execution scheduling; a separate application inbox/idempotency/lease remains necessary for one active worker per conversation and correct message order.
- Recommended discovery is read-only: inspect service names, image tags, commands, mounts, database/Redis presence, execution mode, worker count/concurrency, production concurrency limit, binary storage and CPU/RAM. Do not disclose credentials, passwords, tokens or encryption-key values.
- Updated T-478 in CONVERSATION_COORDINATOR_TEST_PLAN_T478_T499_2026-11-06.md, the Docker architecture section in CONVERSATION_COORDINATOR_SCALING_DESIGN_2026-11-06.md, and NEXT_ACTION/TEST_INDEX. No Docker or n8n production configuration was changed.


## 2026-11-06 continuation — PostgreSQL contract and crash/reclaim design

- Added design-only PostgreSQL app schema and atomic transition contract file: CONVERSATION_COORDINATOR_POSTGRES_CONTRACT_V1_2026-11-06.md (commit 7839c01b7d355c60fa7c67830e0c7c86b5ca093e).
- Simulated worker crash/reclaim contract: 6/6 assertions passed. Recovery reclaims same immutable batch/watermark with a new fencing generation; stale worker cannot commit; one response result only; late event stays for next batch. Not a DB/runtime test.
- n8n detail reads for actual inbound workflow timed out; no assumption made about aliagha being the Bale gateway.
- No PostgreSQL objects, Docker services or n8n workflow changes were made.


## Continuation session — T-491/T-492 tenant-safe Product projection candidate PASS_CANDIDATE — 2026-11-07

### Live Qdrant audit and design confirmation
- Created and ran inactive manual-only GET audit workflow `mO18aOaWZ8pNAcji`, execution 4435.
- Qdrant version 1.18.2, commit `44ad62f8cd69642be5afa6441612525e24a0d063`.
- Existing `products` collection: 20 points, 3072/Cosine, green; existing `services`: 50 points, same vector configuration, green. Both have empty payload schemas and no Business_ID index.
- Main execution 4412: Identify Business resolved A001, and Build Business Profile loaded the active A001 Business_Config_Master row. Its current technical_specs config is semantic-only; no exact attribute extractor is configured. Product Indexer active loader still omits Business_ID and uses raw Product_ID/Service_ID as Qdrant point IDs.

### Combined isolated tenant + exact attribute test
- Candidate `fRahUBqNxik3zh46`, 15 nodes, inactive; execution 4437 SUCCESS / 12 of 12 PASS_CANDIDATE.
- Created two temporary Qdrant collections and four indexes; synthetic two-tenant Product/Service reads confirmed tenant + exact-grade filtering.
- Independent read-back workflow `AiVYApH1f6cWoURE`, execution 4438: 4/4 PASS; Business_ID indexes persisted as keyword with is_tenant=true, exact viscosity indexes as keyword.
- Cleanup workflow `0KDpLfgRJd7WCV4u`, execution 4439: both temporary collections deleted; list returned only products/services.

### Actual source-shaped Product projection
- Source sheet audit executions 4433–4434 provided the full 20-row Product census and the actual column schema. Product has no Specification/Grade column; the nine oil rows each have one grade derivable from Name/Description.
- Candidate `8aztzX0f0u0RLUNm`, 14 nodes, inactive; execution 4440 SUCCESS / **20 of 20 PASS_CANDIDATE**.
- Candidate projects all 20 real read-only Product row values (excluding Price/Inventory) with a proposed configurable technical-attribute definition, trusted A001 tenant, tenant-scoped UUIDv5 point IDs and provenance. Five synthetic same-domain edge cases plus a BIZ_B_TEST duplicate Product_ID=1001 cover explicit source precedence, Persian digits, hyphenated specification, unknown, ambiguous and cross-tenant identity.
- Live temporary Qdrant search results: A001 5W30 IDs 1001/1006/1100/1101/1102; A001 5W40 ID 1005; A001 10W40 ID 1004; BIZ_B_TEST 10W40 ID 1001; A001 0W20 empty; A001 scroll 25/25 A001 records, no B tenant point.
- Unknown 1099 and ambiguous 1098 had no exact attribute. Missing trusted tenant and query/filter conflict failed closed. An untrusted request-body tenant and attribute did not override the trusted/source values.
- Cleanup workflow `QzsC4ZO1q5RxX9ag`, execution 4441: deleted only the exact temporary Product projection collection; read-back returned only products/services.
- Read-only environment audit rerun, execution 4442: Qdrant remained 1.18.2; existing points remained products=20 and services=50; original payload schemas remained empty.
- Workflow snapshots saved to:
  - `workflow-backups/2026-11-07/t491-t492-qdrant-candidates-and-cleanup.json`
  - `workflow-backups/2026-11-07/t491-t492-product-projection-candidate-and-cleanup.json`
- Detailed result: `T491_T492_PRODUCT_INDEX_PROJECTION_CANDIDATE_RESULTS_2026-11-07.md`.

### Final status and next action
- T-491 remains PARTIAL / RELEASE OPEN: no trusted tenant/auth path has been proven at the real standalone ingestion webhook; real Indexer integration, scoped mutation and concurrent write behavior are still open.
- T-492 remains PARTIAL CANDIDATE / RELEASE FAIL: current Product Indexer/Main remain unmodified; the 20/20 result is only an isolated projection candidate.
- Product Indexer remains active on unchanged version `9c2e7a59-cdc4-4436-a174-5b5c33d69055`; Main `bale_crm 2` remains inactive on unchanged version `1d12204a-7cb0-4a86-8ef3-930f0eda24bc`. All six diagnostic/candidate/cleanup workflows are inactive.
- Next: map trusted Business_ID origin for Product Ingestion Webhook, then build an isolated copy of the real Product Indexer graph with tenant/exact-attribute projection. Do not alter the live collections, active Indexer or Main until candidate acceptance. T-499 remains the final release test.


## Continuation session — T-491/T-492 actual Gemini/Qdrant candidate PASS_CANDIDATE; Groq organization restriction confirmed — 2026-11-08

### T-491/T-492 actual Product Indexer-compatible candidate
- Candidate workflow `CuCAeG5EzjEAeI50`, final version `39a47bab-8988-4e99-9c15-988f0eda24bc`, 23 nodes, manual-only/inactive.
- Reproduced the active Product Indexer-compatible Gemini embedContent → Qdrant upsert path using the existing `Google Gemini(PaLM) Api account` credential. 20 previously audited Product rows plus one BIZ_B_TEST duplicate Product_ID=1001 generated 21 actual 3072-dim vectors.
- First attempts 4479/4482/4483 exposed a fan-out defect: the Create Collection node received all 21 items and tried to create the same collection repeatedly. Setting `executeOnce=true` on that node corrected the issue.
- Successful execution **4491**: Collection creation/indexes succeeded; all 21 embeddings succeeded; 21 point upserts and replay completed; point count stayed 21; payload schema included Business_ID keyword/is_tenant=true and exact-grade nested keyword.
- Exact Qdrant filter matrix 5/5: A001 206 5W30 → 1001/1006; 5W40 → 1005; 10W40 → 1004; 0W20 → empty; B tenant duplicate ID=1001 → BIZ_B_TEST only.
- Tenant A scroll 20 points; tenant B scroll 1. Scoped delete of A001/1001 left BIZ_B_TEST/1001 intact. Summary **10/10 PASS_CANDIDATE**.
- Candidate deletes its temporary collection. Final list included only existing Phase 4 collections plus `products` and `services`.
- Two leftover empty temp collections from the failed create-per-item attempts were audited in execution 4492 (both zero points, empty schema, zero scroll sample) and removed in execution 4493. They were exact temporary names; Phase 4 collections were untouched.
- Post-test GET-only Qdrant audit **4502** confirms Qdrant 1.18.2, products=20, services=50, original payload schemas still empty/no Business_ID index.
- Boundary: this test used manual trigger and fixed test-only trusted A001; it did not test authenticated Apps Script webhook ingress, the active Product Indexer graph or Main. It verifies real Gemini embedding and isolated Qdrant filters/write semantics, not query semantic recall.
- Detailed evidence: `T491_T492_PRODUCT_INDEX_PROJECTION_CANDIDATE_RESULTS_2026-11-07.md`.

### T-493 Groq credential health test
- Inactive smoke workflow `lTrzpy8mTuNLvcxP` was extended to isolate all branches with continue-on-error.
- Execution 4497: six role credentials failed with `Organization has been restricted. Please reach out to support if you believe this was in error.`
- Execution 4498: spare `grok n1` and `grok n2` failed with the same message.
- All eight tested credentials failed; GPT-OSS-20B and GPT-OSS-120B both represented. No DNS, connection timeout or 429 error observed.
- Groq's model-permission documentation shows distinct codes for model blocks; this exact organization-restricted response must be reviewed via Groq Console/Support. Do not recommend VPN switching for this error. The underlying restriction reason is unknown; do not assume ToS/billing/geolocation.
- Twelve spare credentials (`grok n3`–`grok n14`) remain untested. T-493 is not complete.
- Report: `GROQ_CREDENTIAL_ORGANIZATION_RESTRICTION_SMOKE_TEST_2026-11-08.md`.

### Workflow backups and live-state checks
- Saved six inactive diagnostic workflows / 62 nodes to `workflow-backups/2026-11-08/t491-t492-gemini-qdrant-and-groq-smoke-candidates.json`.
- Live Product Indexer read-back: still active, unchanged version `9c2e7a59-cdc4-4436-a174-5b5c33d69055`.
- Main `bale_crm 2`: still inactive, unchanged version `1d12204a-7cb0-4a86-8ef3-930f0eda24bc`.
- No Google Sheet cell, existing Qdrant product/service point, CRM/customer state or real message route was modified.

### Next
1. Inspect/qualify live Apps Script auth and tenant source for Product Ingestion Webhook; archive copy has no Business_ID/auth header, but live Apps Script not inspected.
2. Build isolated authenticated copy of real Product Indexer; then same tenant-aware Service path.
3. Integrate deterministic exact spec extraction into isolated Main Product/Service Query Builder path.
4. Have Groq organization restriction reviewed, then retest the spare credential pool.
5. Final test remains T-499; no new logical numbers.


## Continuation session — T-492 actual Service Gemini/Qdrant candidate PASS_CANDIDATE; both Product and Service paths isolated — 2026-11-08

### Service source schema and actual path
- Read-only Service audit workflow `y2BkerPNokEFv51s`, Execution 4503: 50 rows from Bale_CRM_Test → Services. Headers include Service_ID, Name, Category, Car, Related_Product, Brand, Specification, Price, Duration, Availability and Description.
- Specification distribution: 5W30=2; 10W40=3; blank=6; 55Ah=2; 50Ah=1; 66Ah=1; جلو=3; عقب=2; استاندارد=30. Therefore Specification is generic heterogeneous exact service data, not a field that can globally be interpreted as viscosity.
- Candidate `UL4lYU1r5HlSncFR`, final version `264b19cc-f012-4501-893f-8a282564a740`, 24 nodes, inactive/manual-only.
- Execution 4504: 50 actual sheet rows + one BIZ_B_TEST duplicate Service_ID=2001; 51 real Gemini embedding calls, every vector 3072 dimensions.
- Temporary Qdrant collection had Business_ID keyword/is_tenant=true and metadata.Specification keyword indexes; 51 UUIDv5 points. Upsert replay left point count 51.
- Exact matrix 5/5: A001 Peugeot 206 5W30 → 2001; A001 Peugeot 207 5W30 → 2003; A001 Peugeot 206 10W40 → 2002; 0W20 → empty; B tenant duplicate ID 2001 → B only.
- Tenant A scroll 50, B scroll 1. Scoped delete A001/Service_ID 2001 left BIZ_B_TEST/2001 intact. Candidate 10/10 PASS_CANDIDATE.
- Candidate collection deleted and read-back verified. Qdrant audit 4505: original products=20 and services=50 unchanged; both payload schemas still empty/no Business_ID index; Phase 4 collections untouched.
- Full Service report: `T492_SERVICE_INDEXER_GEMINI_QDRANT_CANDIDATE_2026-11-08.md`.

### Combined phase status
- Product actual Gemini→Qdrant candidate 4491: 10/10 PASS_CANDIDATE.
- Service actual Gemini→Qdrant candidate 4504: 10/10 PASS_CANDIDATE.
- T-491 stays PARTIAL / RELEASE OPEN; actual authenticated ingress and active Indexer integration not done.
- T-492 stays PARTIAL CANDIDATE / RELEASE FAIL; Main Query Builder and active Indexer integration not done.
- T-493: eight Groq credentials tested 4497/4498, all Organization has been restricted; other 12 spares not tested.
- Product Indexer remains active/unchanged; Service Indexer and Main bale_crm 2 remain inactive/unchanged. All candidates are inactive.
- Backup: `workflow-backups/2026-11-08/t491-t492-service-gemini-qdrant-candidate.json` (2 workflows / 27 nodes).
- Next: authenticated ingress design, isolated Main exact-spec query integration, Groq support review, continue to T-499.


## Phase 4 continuation — real Gemini + exact Main normalizer + Qdrant V1/V2/delete (2026-11-08)

Live Main pZ2ToSqNSi4F1yNW remains inactive on version 43162bdd-5dd5-438f-ace7-4feb52c78d41 and currently uses Gemini Account 1 N6TCXEMwftLEQiU2. Execution 4506 returned a real finite 3072-dimensional embedding.

Credential 2 CJxqK8Kdslncck9A returned SERVICE_DISABLED for Google Cloud project 118658555246 in execution 4510; this is optional backup credential repair, not a VPN fault for the currently configured Main.

Execution 4511: 16/16 PASS_CANDIDATE for exact Business_Profile normalizer and ingress trust contract. The live webhook authentication:none/body Business_ID gap was reproduced; a target server-bound tenant guard blocks missing auth and spoof mismatch, but is not installed.

Execution 4514: 12/12 PASS_CANDIDATE for exact Main normalizer + two live Gemini embeddings + Qdrant V1/V2 replacement + exact delete. The V1/V2 point ID stayed constant while Content_Hash changed; exact delete returned zero on read-back. Only synthetic Business_ID PH4-VPN-4513 was used.

Executions 4515/4516 audited and removed the prior empty failed-attempt collection. Execution 4517 confirmed Qdrant 1.18.2, products=20, services=50 and only original collections remain.

Backup: workflow-backups/2026-11-08/phase4-gemini-qdrant-normalizer-candidates.json (6 workflows / 40 nodes). Report: PHASE4_REAL_GEMINI_QDRANT_CANDIDATE_2026-11-08.md.

Current real blockers: Business_Profile contains 0 approved rows; the live webhook has authentication:none; the source-side Google Sheets on-edit sender is unverified. Main remains inactive; do not invent business facts or activate the webhook.

Next: owner-approved Business_Profile row(s), authenticated source-to-webhook tenant binding, verified source-side sender, then a real initial load and update/delete read-back.

## Phase 4 continuation — Main webhook proof, true empty-source audit and Apps Script hardening — 2026-11-08

### Main-path synthetic webhook proof
- Verified Main `pZ2ToSqNSi4F1yNW`, version `43162bdd-5dd5-438f-ace7-4feb52c78d41`, inactive.
- Execution 4518: manually injected a synthetic Business_Profile upsert at the Main Webhook trigger. Exact normalizer, Gemini credential N6TC, 3072-dimensional embedding and Qdrant PUT all succeeded.
- Execution 4521: read-only scroll found exactly one matching synthetic point, validated ID/Business_ID/Document_ID, both metadata keyword indexes, four field allowlist, finite 3072-dimensional vector and no private-field leakage.
- Execution 4522: manually injected synthetic delete through the Main Webhook trigger; Qdrant exact point delete succeeded.
- Execution 4523: matching point absent and points_count returned to zero.
- Execution 4524: original read-only collection verifier PASS; green, 3072/Cosine, indexes present, empty.
- These executions inject data into the n8n Webhook trigger node using manual execution. They do not constitute a real HTTP request or prove Header Auth.

### Corrected source-readiness audit
- Updated read-only workflow `QH3UpAIMnbA5EB6m`: Google Sheets nodes use `alwaysOutputData` so empty tabs do not halt the chain; summarizer filters fully empty placeholder objects before counting.
- Execution 4529 confirms Business_Profile=0 actual rows and Pilot_Business_Config=0 actual rows. Customer/Purchase tabs were not read.
- Data Dictionary: Public_Business_Name and Business_Category are PUBLIC/ACTIVE; Brand_Tone and Approved_Facts_JSON INTERNAL/ACTIVE. No explicit Index_Allowed property exists. Real INTERNAL data must not be sent to Gemini until owner approves that export or the Main allowlist is narrowed.

### Apps Script source hardening
- Updated `PHASE4_BUSINESS_PROFILE_SHEETS_SYNC.gs` in the canonical GitHub repo.
- It retains the four-field allowlist, Business_ID uniqueness validation and Script Property secret source.
- Added script-wide `LockService.getScriptLock()` to serialize overlapping onEdit trigger executions; reads and sequential webhook sends stay inside the lock.
- Added bounded retry: maximum 3 attempts for transport exceptions and HTTP 408/429/5xx, 500 ms then 1,000 ms backoff; ordinary 4xx including 401/403 fail immediately.
- Static source review confirms no secret value is hardcoded. This is a GitHub source update only; it has not been installed in the live Apps Script project.

### Security and current blockers
- Main Webhook still has `authentication=none`.
- Current available Header Auth credential is only `sms.ir api sandbox`; do not reuse it.
- n8n connector has no credential-create action. Owner must create a separate Header Auth credential `Phase4 Business Profile Webhook Auth`, header `X-Phase4-Webhook-Key`, with a fresh locally generated secret, and store the same value as Script Property `PHASE4_WEBHOOK_KEY`.
- Do not run `phase4InstallEditTrigger()` until the agent binds this credential and verifies external missing/wrong/correct key behavior.
- No real Business_Profile rows exist; initial load remains blocked. Main stays inactive.
- Backup: `workflow-backups/2026-11-08/phase4-main-source-auth-and-readiness-backup.json` (5 workflows/42 nodes).



## Phase 4 Schema_Crosswalk permission audit — 2026-11-08

- Execution 4530 read-only Data_Dictionary + Schema_Crosswalk audit: 276 dictionary rows, 148 crosswalk rows.
- All 148 crosswalk mappings have Read_Allowed=False and Write_Allowed=False: 110 OPEN, 38 MAPPED.
- Nine mappings target Business_Profile; all nine Read_Allowed=False, including high-confidence mappings from Business_Config_Master (business_name, business_category, business_summary, business_areas, response_tone).
- Do not treat MAPPED as permission and do not substitute Business_Config_Master or Business Profile Key/Value without explicit read authorization.
- Data Dictionary privacy classifications confirmed: Public_Business_Name and Business_Category PUBLIC; Brand_Tone and Approved_Facts_JSON INTERNAL; Index_Allowed field is absent.
- No source data, Sheet cell, Qdrant point or workflow was modified by execution 4530.
- Detailed evidence: PHASE4_SCHEMA_CROSSWALK_READ_PERMISSION_AUDIT_2026-11-08.md.


## Bale adapters connected to main workflow draft — 2026-11-08

### Scope and live changes
- Read current n8n preferences first: `hasPreferences=false`.
- Read-only checked main `bale_crm 2` (ID `5JoiNHqrA5YFLnYS`), legacy `bale_crm` (ID `AmF6qbmcUcx46BqE`), and active `aliagha` (ID `M9OTPQfN80rooJ3j`). The legacy flow held the existing bot token in a `getUpdates` URL; this same bot token was reused in the main workflow's Bale `sendMessage` node. The active `aliagha` credentials were not the same and that workflow was not touched.
- **N8N draft update:** main workflow now has 79 nodes, current versionId `29891f5a-6702-43e5-a485-e6567da7a465`, inactive/unpublished. Added `Bale Inbound Webhook`, `Normalize Bale Ingress`, `Hash Bale Payload`, `Finalize Bale Ingress`, `Prepare Bale Outbound`, `Bale Outbound Eligible`, `Bale Send Message`, `Bale Send Skipped`, and `Finalize Bale Send Result`.
- Connected ingress to existing `Identify Business` and the Phase 1 core. Private text only; bot-originated, group, and non-text updates are ignored. The adapter normalizes provider/update/message/conversation/user identifiers, timestamps, idempotency key and payload hash; raw serialized update is removed before continuing.
- Connected `Response Guard` to a channel-aware outbound gate. Only a non-empty, non-blocked answer from a Bale inbound event reaches `sendMessage`; other invocations preserve the core Guard response. Sender result labels `accepted` only when Bale returns `ok=true`; no delivery/read receipt is inferred.
- Second small draft update omitted `reply_to_message_id` entirely when the inbound message was not itself a reply.
- Structural live read-back verified 79 nodes, expected connections, same bot token reuse (boolean check only; secret not logged), and `active=false` / `activeVersionId=null`.
- n8n emitted only the top-level canvas grouping recommendation. No workflow runtime test was run and no test IDs/statuses were changed.
- **Not done:** provider `setWebhook` was not called, workflow was not published/activated, and no real messages were received/sent. No Sheets, PostgreSQL, CRM, or Qdrant writes/DDL occurred.
- **Readiness blocker:** production webhook URL host currently appears to be Tailscale-based and has not been proven reachable from Bale. Also, immediate webhook acknowledgement is configured but durable PostgreSQL inbox/idempotency is not yet implemented. Before live activation, confirm public HTTPS reachability, implement durable inbox/duplicate-conflict logic, inspect `getWebhookInfo`, and run owner-only inbound/outbound acceptance.


## Bale durable inbox/outbox design checkpoint — 2026-11-09

### Work completed
- Re-read the current main workflow draft and confirmed 79 nodes, versionId `29891f5a-6702-43e5-a485-e6567da7a465`, inactive/unpublished. Verified the existing inbound chain and outbound eligibility/sender connections.
- Confirmed the generated production webhook hostname is `desktop-60tp8ff.tail10f800.ts.net`. It has not been proven publicly reachable from Bale and is treated as private/unverified.
- Confirmed the main webhook is configured for immediate `onReceived` acknowledgement. This does not meet the durable commit-before-ack requirement.
- Read current n8n documentation: reverse-proxy configuration uses `N8N_WEBHOOK_URL` (replacing deprecated `WEBHOOK_URL` starting in n8n 2.35), plus `N8N_PROXY_HOPS` and forwarded headers; production webhook execution requires publication. Do not publish main just to test the endpoint.
- Retrieved n8n Postgres node definitions and official docs: executeQuery supports prepared/query parameters and transaction batching. Use one atomic database operation per acceptance/claim boundary, not a race-prone check-then-insert series.
- Created `PHASE1_BALE_DURABLE_INBOX_OUTBOX_DESIGN_2026-11-09.md` (design only) and corrected the multi-channel architecture document so it matches the actual main-workflow integration and records its limitations.
- The current MCP lookup of prior Postgres smoke workflow details returned a permissions/not-found error despite search showing its entry. Do not treat this as evidence the DB is down; prior read-only executions 4664/4665 remain the last verified connectivity evidence.

### Not performed
- No n8n workflow or Docker Compose change in this checkpoint.
- No PostgreSQL DDL, role, schema, table, row, grant, or transaction test.
- No Bale `setWebhook` or `getWebhookInfo`, no inbound test event, no outbound send.
- No workflow activation/publication, Sheets write, Qdrant write, or test execution. The fixed 45-scenario register was reconciled to 32 PASS_CANDIDATE / 11 BLOCKED / 2 NOT RUN; F01 and F03 were marked BLOCKED by the direct-main scope/baseline conflict. No test ID was added.

### Next dependency order
1. Inspect existing public DNS/reverse proxy/tunnel arrangement and verify external reachability.
2. Verify Bale bot identity and webhook verification semantics.
3. Approve trusted identity mapping and Customer_State physical write semantics.
4. Approve isolated synthetic DDL/write boundary and a least-privilege runtime role.
5. Implement inbox acceptance and outbox state machine; only acknowledge after inbox commit.
6. Run only currently registered dependent cases and then owner-controlled provider smoke tests.



## Phase 4 SMS.ir continuation — Template Resolver, Sandbox report hard lock and Poller regression (2026-11-11)

### Work performed

- Read and extended the canonical Phase 4 Gate 2 audit: `PHASE4_SMSIR_REGISTRY_SOURCE_CROSSWALK_AUDIT_2026-11-10.md`. It is the current expanded reference; the earlier first-pass `PHASE4_GATE2_REGISTRY_AND_PROVIDER_APPROVAL_AUDIT_2026-11-10.md` is marked superseded.
- Created inactive synthetic-only candidate `Phase 4 — Due Worker → Template Resolver → Attempt Contract (Synthetic No I/O)` (`2ZGRIdpeutlr7k4K`). Execution **5025** passed 1/1. Resolver returned exactly one verified template; Attempt provider template ID/sender identity came only from `selected_template`; a deliberately stale unverified Config_JSON copy was ignored; Attempt/template fixtures were deleted/read back absent. No Provider call or real send.
- Added operational Sandbox report hard-lock condition in Poller `2rlMlzo1YZHG0Swq`: non-synthetic Sandbox Attempts fail closed with `smsir_sandbox_delivery_reports_not_stored`. Production/Sandbox GET nodes were not enabled.
- Created inactive manual acceptance harness `Phase 4 — SMS.ir Sandbox Report Poll Hard Lock Acceptance` (`6hIu91LvVbcWpP1J`). Execution **5032** passed 1/1 and deleted its fake Attempt. The first attempt (5027) failed due the restricted caller allow-list; its exact residual Attempt was later removed/read back absent. Execution 5029 was a retained failed harness attempt; execution 5031 performed only the one-time cleanup.
- Poller caller policy remained `workflowsFromAList`; the test harness ID was temporarily added along with the Sender Adapter. It must be removed from callerIds after live readback; do not change to `any`.
- Poller graph was corrected so operational blocked/reconciled/unreconciled outputs no longer flow into synthetic cleanup nodes; those cleanup branches now require `synthetic_test=true`.
- Obsolete disconnected historical Sandbox report GET node in `SMS.ir — Sandbox API Diagnostics` (`XHP7v96Yap1klDGw`) was disabled.
- Poller → Reconciler synthetic integration was rerun after the graph routing changes: execution **5034**, **10/10 PASS**, including exact Attempt/Message_ID correlation, status 1 → delivered, Receipt persistence, Queue/Attempt readback and zero test-fixture leftovers. Provider was not called, no real send occurred, no raw PII exposed, callback signature remains false for authenticated GET. Execution 5034 reused the existing acceptance Test_Run_ID, so duplicate evidence-row readback is pending.
- A limitation remains in execution 5032: the blocked Poller result preserved the Sandbox block reason but returned `attempt_id=null` / `test_scenario=missing_attempt`. Exact blocked Attempt ID propagation and the caller input mapping still need correction and a dedicated assertion.

### Provider documentation check

- The IPeCompany SMS.ir TypeScript SDK repository describes itself as the official SDK and includes `reportMessage(messageId)` and `getLineNumbers()`: https://github.com/IPeCompany/SmsPanelV2.TypeScript
- The separate `marsxx2/sms-ir-api` guide identifies itself as independent and unofficial. It says Sandbox is simulated, does not send a real SMS or deduct credit, does not store reports, and provides only default Verify template ID `123456` with named parameter `Code`: https://github.com/marsxx2/sms-ir-api/blob/main/docs/smsir-full.md
- These are not substitutes for direct account/panel or support confirmation of the user's report entitlement, service-line status, plan, template approval or Production message class.

### Limits / current service outage

- The final n8n MCP table/workflow readback attempts timed out / returned internal errors after execution 5034. The workflow node execution outputs are available, but latest global table counts, duplicate acceptance-row count, active flags and caller allow-list cleanup have not been re-read after those executions.
- No Production POST or GET was enabled. No workflow was activated or published. No live SMS.ir request was made in this continuation.
- The finite Phase 1 TEST_INDEX register was not changed; no global T-number was added for these separate Phase 4 acceptance runs.

### Next steps on Phase 4

1. Reconnect to n8n; reconcile duplicate `Test_Run_ID` evidence rows from execution 5034 by exact Data Table row ID.
2. Correct Sandbox blocked-result Attempt_ID propagation and assert exact request/Attempt correlation.
3. Remove the temporary Sandbox test harness ID from the Poller's caller allow-list; keep Sender Adapter only.
4. Read back zero leftovers from Attempts, Queue, Receipts, Outbound Line Registry and Template Registry, and verify inactive workflows plus disabled GET/POST nodes.
5. Complete the actual lifecycle Due Worker → Message Template Resolver mapping only after agreeing how planner `Template_ID` / `Message_Purpose` map to provider `Message_Class` / `Trigger_Event_Type`; do not equate them by label.
6. Gate 2 remains blocked by the absence of authorized Business source rows and provider-owned account/line/plan/message/report approvals. Do not populate operational registries from synthetic fixtures.


---

## Phase 4 continuation — 2026-11-11 (Attempt correlation / caller allow-list / parent gap)

- Read n8n user preferences successfully (none saved) and restored live workflow/table inspection.
- Poller `2rlMlzo1YZHG0Swq`: changed blocked-result output to preserve exact persisted `Attempt_ID` independently of eligibility and to return `attempt_identity_verified`. Fail-closed return forwards this proof.
- Sandbox report hard-lock harness `6hIu91LvVbcWpP1J`: added exact correlation assertions. Execution **5036** completed successfully: 1/1 PASS; `blocked_no_provider_call`; reason `smsir_sandbox_delivery_reports_not_stored`; Attempt ID echoed exactly; persisted identity proof true; no Provider/Queue/Attempt/send side effects; fixture exact-deleted and readback zero.
- Removed temporary harness from Poller `callerIds`; retained only Sender Adapter `zYwfMU6WC4HgqDc2`, still `workflowsFromAList`.
- Verified current inactive state for parent Due Worker, Sender Adapter, Poller, Receipt Reconciler, Resolver and hard-lock harness. Sender Adapter Sandbox/Production POST and Poller Sandbox/Production GET nodes remain disabled.
- Read operational data tables: Business Config 0, Outbound Line Registry 0, Message Template Registry 0, Attempts 0, Queue 0, Receipts 0. Acceptance ledger: 8 rows; duplicate 10/10 integration Test_Run_ID appears on row IDs 4 and 7. Duplicate cleanup pending; failed 5029 test row retained as evidence.
- Structural audit of parent 501-node Due Worker: no Message Template Resolver subworkflow call exists. It consumes planner/config template references and queue `Template_ID` / `Message_Purpose`; Resolver requires a typed key with `Message_Class`, `Trigger_Event_Type`, channel, locale, provider and environment. Do not map these fields by name or assume `Template_ID` is Provider_Template_ID.
- No real SMS.ir API calls, POST/GET enablement, workflow activation, or publish operation was performed.

### Remaining Phase 4 actions

1. Remove only the duplicate acceptance row by exact identity and verify exactly one retained 10/10 record; preserve failed run 5029.
2. Obtain/approve typed field mapping for Due Worker → Template Resolver, then connect the actual 501-node parent and run synthetic regression tests.
3. Obtain actual authorized Business Config rows and SMS.ir account/line/plan/sender/opt-out/report approval evidence. Do not seed operational registries from synthetic fixtures.
4. Register approved Production template ID/version, sender binding, parameter schema and approval reference.
5. After explicit owner authorization, run one controlled Production send/report acceptance to the owner's own number. Keep all workflows inactive until then.


## Phase 4 continuation — final evidence cleanup and live readback (2026-11-11 10:25 UTC)

- Reconnected successfully to n8n after prior timeouts.
- Removed duplicate report acceptance row ID 4 using exact row ID, exact Test_Run_ID and 10/10 PASS signature. Verified exactly one canonical row remains: ID 7, execution 5034 regression, PASS 10/10. Preserved failed diagnostic row 5029.
- Poller caller policy remains `workflowsFromAList` and final caller IDs are Sender Adapter only (`zYwfMU6WC4HgqDc2`). Temporary Sandbox harness ID removed after the exact-correlation acceptance run.
- Sandbox report hard-lock acceptance execution **5042** passed 1/1. Exact Attempt_ID echo and `attempt_identity_verified=true` persisted in evidence row ID 9; block reason `smsir_sandbox_delivery_reports_not_stored`; no Provider call or send; exact fixture cleanup verified.
- Due Worker → Template Resolver → Attempt synthetic candidate execution **5044** passed 1/1. Attempt now writes runtime canonical `Provider_Name=SMS.ir` while the resolver key remains lowercase `sms.ir`; persisted Attempt readback explicitly verifies uppercase runtime value. Template ID and sender identity still come only from `selected_template`; stale config copy ignored; fixtures clean. Acceptance row ID 6.
- Evidence deduplication and the previous one-time cleanup nodes were removed from the template candidate, leaving one Manual Trigger and the 17-node synthetic integration path.
- The temporary recovery-only Sandbox fixture cleanup nodes were removed from its test harness after the orphaned 5027 attempt was verified absent. The harness now has a single Manual Trigger and 11 nodes.
- Fresh live readback: zero rows in Attempts, Queue, Receipts, Outbound Line Registry, Message Template Registry and Business Config Registry. Acceptance ledger counts: Poller report acceptance 8 rows; Template Resolver acceptance 6 rows.
- Fresh workflow readback: lifecycle parent, sender, poller, receipt reconciler and both synthetic harnesses all inactive. Sandbox/Production GET report and POST send nodes disabled.
- No Provider HTTP call, no real SMS, no workflow activation/publish.
- Remaining blocker: define and approve the typed mapping from planner `Template_ID` / `Message_Purpose` / Rule/Event into resolver `Message_Class` / `Trigger_Event_Type`, channel, locale, provider, environment, plus safe parameter values. Only then wire the Resolver into an inactive candidate of the real parent. Gate 2 also remains blocked by missing authorized source rows and provider approvals.


### 2026-11-11 — Due Worker Resolver graph correction and Planner-to-Queue evidence

Fresh readback of parent workflow `4WbjLyw6AWo229Ym` (inactive; updated 13:40 UTC) found that Message Template Resolver is now wired in the actual due-scan branch. The typed request maps queue `Provider_Message_Class` to Resolver `Message_Class`, queue `Event_Type` to `Trigger_Event_Type`, and carries Business_ID, Channel, Locale, Provider_Name, and Provider_Environment. The result is attached and verified before the preflight/claim gate. Resolver failure branches to the fail-closed block.

Execution **5051** of the main synthetic phone-purchase lifecycle path proved Planner-to-Queue propagation for three actions:
- post-purchase thank-you → `lifecycle_post_purchase_thanks`
- product-care follow-up → `lifecycle_product_care_guidance`
- post-purchase check-in → `lifecycle_post_purchase_checkin`
All three carried SMS.ir / sandbox / en metadata. Queue persistence and exact readback passed 3/3; provider-class and resolver-key error arrays were empty; all three synthetic rows were deleted and read-back count was zero.

Execution **5054** separately proved the synthetic Resolver-to-Attempt candidate 1/1: a unique verified template was selected; provider template ID and sender identity came only from the Resolver result; stale config snapshot was ignored; fixtures were cleaned; no Provider call or real send.

These are distinct proofs: 5051 predates the parent graph's 13:40 UTC Resolver wiring update, and 5054 used the separate candidate workflow. The newly wired main Due Scan → Resolver → preflight/claim path still requires an integrated synthetic run.

Current readiness check: zero queue rows with `queued_pending_scheduler`, zero Business Config Registry rows, and zero Outbound Line Registry rows. No live Due Scan was started. n8n MCP returned 404/NOT_FOUND on the next schema/detail read, so no additional fixture was inserted. Keep workflows inactive and Provider GET/POST nodes disabled until the integrated run and release gates are complete.


### 2026-11-11 — n8n MCP interruption during integrated Due Scan setup

- The current main Due Worker Resolver wiring and the Planner-to-Queue proof were documented in the SMS.ir crosswalk audit and Poller/Receipt checkpoint.
- Before an integrated due-scan test, queue readback found zero `queued_pending_scheduler` rows; Business Config Registry and Outbound Line Registry were also empty. No live due action was present.
- A synthetic test design was prepared to use exact-ID fixtures in Queue, Contact Permissions, Business Config, Outbound Line, and Message Template Registry, with the main Due Scan manually triggered and the sender deliberately not provider-ready so only the no-send finalization path could run.
- n8n MCP workflow-detail calls failed with `UNAVAILABLE`; after one five-second wait and retry, the connection still failed. No fixture rows were inserted and no workflow changes or executions were attempted during this interruption. Resume only after n8n access is restored and the expanded cleanup/read-back path is verified.


### 2026-11-11 — Independent SMS.ir SDK/Sandbox documentation cross-check

- Rechecked vendor-maintained SDK documentation independently of the n8n MCP outage. The SMS.ir vendor GitHub org's TypeScript SDK documents single-message report lookup (`reportMessage`), Verify sends and line inventory; its .NET SDK documents single-message reports and nullable delivery-state/time fields.
- Neither checked vendor SDK README confirms the behavior of Sandbox reports. A community-maintained guide says Sandbox is simulated, no actual SMS/credit is used, no reports are recorded, and the default Verify template is ID 123456 with parameter Code. This remains secondary evidence and not provider-authoritative account entitlement.
- The same community guide gives delivery-state codes 1–8; the current Phase 4 mapping is consistent with it but remains provisional until provider-owned confirmation.
- No SMS.ir API request, no key use, no n8n mutation, and no message send occurred.
- n8n MCP was unavailable on two consecutive preference checks (initial failure and one retry after five seconds). No fixture insertions or workflow executions were started.
- Next: resume integrated Due Worker synthetic fixture only after n8n access and cleanup/read-back inspection are restored; preserve Sandbox report hard-lock and keep all GET/POST nodes disabled.


### 2026-11-11 — Vendor SDK source-level report route confirmation

- Inspected vendor-maintained `IPeCompany/SmsPanelV2.TypeScript/src/report/reportMessage.ts`. Source confirms numeric `messageId: number`, HTTP `GET`, path `/v1/send/{messageId}`, and response fields including numeric delivery state and delivery timestamp.
- This is vendor-SDK confirmation of the generic single-message report endpoint shape. It does not prove Sandbox report storage or key-specific authorization. Keep Sandbox report hard-lock.
- Vendor SDK source files checked do not define delivery-state numeric meanings; codes 1–8 remain provisional pending provider-owned mapping or written confirmation.
- Phase 4 must validate a positive numeric Provider_Message_ID before any future Production report lookup. No API call was sent.


### 2026-11-11 — Integrated Due Worker main-branch acceptance contract prepared

- Prepared, but did not execute, a one-run/two-branch integration test of the main parent Due Scan → Message Template Resolver → preflight/claim path.
- Positive case: unique exact Template Registry match should resolve and pass preflight; synthetic sender line is deliberately not fully provider-ready, so it can only finish as no-send finalization, with an Attempt readback and no Provider I/O.
- Negative case: a distinct missing Template Registry key should return unverified and be blocked before claim/Attempt.
- Planned fixture set: two synthetic queue candidates, two current synthetic consent/permission rows, one valid-but-no-send Business Config row, one synthetic sender-line row with one runtime approval intentionally absent, one exact positive template row and no row for the negative resolver class. Cleanup/readback must cover Queue, Contact Permissions, Business Config Registry, Outbound Line Registry, Message Template Registry and Attempts.
- This is not yet an executable fixture because n8n MCP failed twice with UNAVAILABLE. Do not insert rows until n8n returns and the existing cleanup nodes are fully re-read. No Provider POST/GET, no SMS, no Workflow activation.


### 2026-11-11 — Main Due Worker integrated acceptance passed (execution 5064)

- Restored n8n access and verified main parent, Sender Adapter, Poller and cleanup workflows remain inactive; all SMS.ir Sandbox/Production POST and GET nodes remain disabled; Poller caller allow-list remains Sender Adapter only.
- Fixed `Verify Due Action Safety Blocks` to assert only the failed Resolver/preflight branch. Fixed operational Verify template-ID digit validation, deduplicated repeated physical Outbound Line Registry rows after fan-in, suppressed adapter-mismatch noise on Resolver misses, and corrected the no-send assertion so provider account reference metadata is not mistaken for a network request.
- Main parent synthetic Due Scan execution **5064** passed. Positive branch: exact template selected 1/1; contact permission rechecked; exact claim persisted/read back; Attempt persisted/read back then finalized `blocked_before_send`; Provider_Message_ID and request timestamps remained empty; Queue became `blocked_dispatch_dependencies_missing` / `not_sent` and its claim was released. Negative branch: Resolver returned `blocked_template_not_found` / `match_count=0`; it was blocked before claim and no Attempt was created.
- The sender-runtime gate routed the positive branch to no-send finalization because synthetic Message Policy approval was intentionally absent. The SMS.ir Sender Adapter node was not executed. No provider HTTP request, SMS, report lookup, workflow activation or publish occurred.
- Initial diagnostic execution **5056** failed on an over-strict verifier that incorrectly treated a synthetic Provider_Account_Reference as evidence of Provider I/O. No send occurred. That partial run was cleaned before the passing run.
- Dedicated cleanup workflow `ck8X79cZQWV8FbLp` was scoped to the exact synthetic run prefix; cleanup execution **5070** passed. Independent readback returned zero in Queue, Attempts, Contact Permissions, Business Config Registry, Outbound Line Registry, Message Template Registry and Receipts.
- Full acceptance evidence: [PHASE4_DUE_WORKER_INTEGRATED_ACCEPTANCE_2026-11-11.md](PHASE4_DUE_WORKER_INTEGRATED_ACCEPTANCE_2026-11-11.md).
- Remaining release blockers are unchanged: populate operational registries only from authorized business/provider evidence; obtain actual SMS.ir plan/sender/message/opt-out approval and approved template mapping; obtain provider-owned confirmation for report behavior/state mapping; keep provider I/O and workflow activation locked until explicit owner release authorization.


### 2026-11-11 — Official SMS.ir API and service-line requirements verified

- Read the official SMS.ir REST API and service-line documentation directly.
- Official Verify contract: `POST /v1/send/verify`; integer `TemplateId`; required parameter array with exact panel-template keys (without wrapping `#` markers); response contains integer `MessageId` and cost. The template is created in the panel's Programmers → Fast Send area.
- Official per-message report: `GET /v1/send/{messageId}`; response includes `DeliveryState` as nullable byte and a nullable delivery timestamp. The checked official API section does **not** define the code meanings. Keep the Phase 4 numeric delivery-state map provisional; do not promote values from the community guide or sample response to authoritative status meanings.
- Official SMS.ir service-line guidance requires an operator/provider service-ization process for the relevant blocked-recipient use case, clear audience and service-message purpose commitments, no advertising on service lines, opt-out provisions, and subscriber-list hygiene. Specific documents/guarantees differ by line class. A technical Verify capability is not blanket approval for every post-purchase/lifecycle message.
- Account-specific plan, line/service status, allowed content scope, actual panel template ID/version, and report entitlement/retention remain unverified from public documentation. Do not mark `Message_Policy_Approved` true without evidence tied to the intended audience and message classes/content.
- No account panel/API credential was used; no Provider API request, POST/GET, or real SMS was made. The browser could list the existing pricing and account-identification tabs, but the SMS.ir pricing page could not be read because the extension lacked permission for that host; no account-level status is inferred from it.
- Detailed provider requirements: [PHASE4_SMSIR_OFFICIAL_PROVIDER_REQUIREMENTS_2026-11-11.md](PHASE4_SMSIR_OFFICIAL_PROVIDER_REQUIREMENTS_2026-11-11.md).
- Due Worker integrated acceptance remains PASS at execution **5064**, cleanup **5070**, with zero residual fixture rows in all seven table scopes. Full evidence: [PHASE4_DUE_WORKER_INTEGRATED_ACCEPTANCE_2026-11-11.md](PHASE4_DUE_WORKER_INTEGRATED_ACCEPTANCE_2026-11-11.md).
- All Phase 4 workflows remain inactive; Sandbox/Production POST and GET nodes remain disabled; Poller caller policy remains Sender Adapter only.


### 2026-11-11 — SMS.ir message-policy scope enforcement added; execution 5071 awaiting cleanup readback

- Added Outbound Line Registry field `Message_Policy_Scope_JSON`.
- Main Due Worker now fails closed unless the structured policy scope is versioned/approved, its approval reference matches `Message_Policy_Approval_Reference`, audience/content-purpose are explicitly described, and the exact queue `Provider_Message_Class`, `Event_Type`, and channel are allowed.
- Static owner send release remains false. A no-send finalization can be reached only when the approved policy scope and other business/line requirements are valid; an out-of-scope item is blocked before Claim/Attempt.
- Execution **5071** of the inactive main parent completed successfully using three synthetic cases. Observed classifications: allowed class = no-send-finalization eligible; exact template but out-of-scope class = `eligible_to_claim=false` with `sms_message_class_outside_approved_provider_scope`; missing-template class = Resolver `blocked_template_not_found` / zero exact matches. Only one Claim and one Attempt were observed, for the allowed positive class.
- The execution-detail read and one retry failed with n8n MCP `UNAVAILABLE`. Do not claim final assertions/cleanup complete yet. The synthetic run used the existing exact-prefix cleanup workflow; execute it when n8n reconnects and verify zero matching rows in Queue, Attempts, Contact Permissions, Business Config, Outbound Line Registry, Message Template Registry and Receipts.
- Detailed updates are appended to [PHASE4_DUE_WORKER_INTEGRATED_ACCEPTANCE_2026-11-11.md](PHASE4_DUE_WORKER_INTEGRATED_ACCEPTANCE_2026-11-11.md) and [PHASE4_SMSIR_OFFICIAL_PROVIDER_REQUIREMENTS_2026-11-11.md](PHASE4_SMSIR_OFFICIAL_PROVIDER_REQUIREMENTS_2026-11-11.md).
- No Provider HTTP call or real SMS was performed. All workflows remain inactive, all four Provider POST/GET nodes remain disabled and Poller caller policy remains Sender Adapter only.


### 2026-11-12 — Message-policy scope isolated regression and cleanup closed (execution 5080)

- Reconnected n8n; execution **5071** was confirmed `success`. Cleanup workflow `ck8X79cZQWV8FbLp` selectors were inspected. The Attempts deletion filter was narrowed from a day-wide prefix to exact run prefix `TEST-DW-INTEGRATION-20261111-1141-A-%` and retained `Is_Synthetic_Test=true`.
- Cleanup **5079** for execution 5071 succeeded; independent readback returned zero rows in Queue, Attempts, Contact Permissions, Business Config, Outbound Line, Template Registry and Receipts.
- Re-ran a clean three-branch synthetic test as execution **5080**. Policy scope included `lifecycle_post_purchase_thanks` and `lifecycle_template_missing_test`, but excluded `lifecycle_scope_rejected_test`. Template Registry had exact templates for the positive/out-of-scope classes and no row for the in-scope missing-template class.
- **Positive:** allowed scope + exact template → one Claim, one Attempt, no-send finalization; Attempt `blocked_before_send`; Queue `blocked_dispatch_dependencies_missing` / `not_sent`, lease released; both finalization verifiers passed.
- **Out-of-scope:** exact template existed, but class absent from policy scope → `sms_message_class_outside_approved_provider_scope`, blocked before Claim/Attempt.
- **Isolated missing-template:** `message_policy_scope_verified=true`; Resolver returned `blocked_template_not_found`, `match_count=0`, and `no_exact_message_template_match`; blocked before Claim/Attempt. Final safety-block verifier passed with two blocked IDs and zero errors.
- Pre-cleanup readback confirmed exactly 3 Queue rows (all blocked/not_sent), 1 synthetic Attempt (blocked_before_send; no Provider_Message_ID/request timestamps), 0 Receipts.
- Cleanup **5088** passed. Independent post-cleanup readback: Queue 0, Attempts 0, Contact Permissions 0, Business Config 0, Outbound Line 0, Message Template Registry 0, Receipts 0.
- No Provider HTTP/GET/POST, SMS, report lookup, activation or publish. Main parent, Sender Adapter, Poller inactive; all four Provider HTTP nodes disabled; Poller caller policy still Sender Adapter only.
- Updated evidence: [PHASE4_DUE_WORKER_INTEGRATED_ACCEPTANCE_2026-11-11.md](PHASE4_DUE_WORKER_INTEGRATED_ACCEPTANCE_2026-11-11.md).


### 2026-11-12 — Message-policy scope schema v1.1 identity/evidence binding passed (execution 5089)

- Hardened `Attach Live Contact Permission Snapshot` to require policy scope schema `1.1`: exact Business_ID, SMS.ir provider, environment and Outbound Line Provider_Line_Reference; evidence source system and record ID equal the selected line Registry row; `evidence_verified=true`, status verified, evidence document reference, verifier, valid verification/approval timestamps, and non-expired expiry if supplied. Class/event/channel allow-list checks remain.
- This is metadata/provenance consistency, not cryptographic Provider-document authentication. Actual approval source documents still require authorized human/source verification.
- Execution **5089** passed with three synthetic businesses and all three exact Resolver template matches: valid scope reached only the no-send finalization path (one Claim, one Attempt, `blocked_before_send`, Queue claim released); wrong line reference blocked before Claim with `sms_message_policy_scope_line_reference_mismatch`; wrong evidence source record blocked before Claim with `sms_message_policy_scope_evidence_source_record_mismatch`. Final safety-block verifier passed with two blocked items and zero errors.
- Pre-cleanup readback: three Queue rows, one synthetic Attempt, zero Receipts. Cleanup execution **5097** succeeded.
- Independent post-cleanup readback returned zero in Queue, Attempts, Contact Permissions, Business Config Registry, Outbound Line Registry, Message Template Registry and Receipts.
- No SMS.ir API request, SMS, report lookup, workflow activation or publish. Main parent, Sender Adapter and Poller remain inactive; all four Sandbox/Production POST/GET nodes disabled; Poller caller allow-list remains Sender Adapter only.
- Latest acceptance detail: [PHASE4_DUE_WORKER_INTEGRATED_ACCEPTANCE_2026-11-11.md](PHASE4_DUE_WORKER_INTEGRATED_ACCEPTANCE_2026-11-11.md).


### 2026-11-13 — Official SMS.ir report/Sandbox recheck and real-evidence checklist

- Re-opened SMS.ir's official REST API page and found the published DeliveryState table missed in the prior 2026-11-11 review. Values: 1 delivered to handset; 2 not delivered to handset; 3 processing at telecom; 4 not reached telecom; 5 reached telecom; 6 error; 7 blacklist. Existing Phase 4 mapping (1=delivered, 3/5=pending, 2/4/6/7=failed) is supported by the official table. Null, code 8 and unlisted values remain unknown/fail-closed.
- Official REST docs explicitly state Sandbox uses simulated responses and stores no sending reports; only immediate responses are displayed. No Sandbox report GET test is warranted.
- General Verify contract specifies POST. The Sandbox example labels the request GET while showing a JSON body; keep POST canonical.
- Public pricing lists the Basic/free panel with one API key and two Fast Send templates, while REST response code 119 says an upgrade is required for personalized templates. Since these statements are not fully harmonized, verify account entitlement in the authenticated panel before upgrading or registering a custom Verify template.
- Remaining provider report blocker: account-specific Production GET entitlement, retention/latency and rate/poll limits; not the published DeliveryState map or Sandbox behavior.
- Added source-authority-first evidence intake checklist; it requires Crosswalk permission approval before any source-to-registry write and covers Business Config, Outbound Line Registry plus Message_Policy_Scope_JSON v1.1, Message Template Registry, Contact Permission and report evidence.
- Latest source audit baseline: all 148 Crosswalk rows denied read/write; Business source tabs and operational registries had no live business rows in that audit. Synthetic data must not be promoted into operational records.
- No API key usage, Provider HTTP, SMS, report lookup, n8n execution, workflow activation, HTTP-node enablement or operational registry write occurred during this documentation pass.
- Checklist: PHASE4_REAL_EVIDENCE_INTAKE_CHECKLIST_2026-11-13.md
- Updated Provider Requirements and Poller/Receipt Integration documents to supersede earlier provisional report-state and Sandbox statements.


### 2026-11-13 — Gate 0 Crosswalk forensic re-read from stored workbook

- Located Library file `Phase4_Metadata_Import(2).xlsx` (modified 2026-11-08 07:24 UTC) and inspected with artifact_tool read-only. `Schema_Crosswalk` contains 148 rows; `Data_Dictionary` contains 276 rows.
- Snapshot permissions: 110 OPEN / 38 MAPPED; **all 148 deny both Read_Allowed and Write_Allowed**. Confidence distribution: 36 MAPPED/HIGH, 2 MAPPED/MEDIUM, 110 OPEN/LOW.
- Source tabs: CRM_Final 49, Customer_State 58, product 8, Services 11, Business_Config_Master 20, Business Profile 2. No exact Business_Profile or Pilot_Business_Config source-tab rows and no Phase4 operational Registry target rows.
- Business_Config_Master: 14 MAPPED/HIGH, 6 OPEN/LOW. Seven MAPPED destinations are still OPEN in Data_Dictionary: Business_Description, Service_Area, Enabled_Domains_JSON, Domain_Configs_JSON, Field_Mappings_JSON, Relation_Rules_JSON, Data_Sources_JSON. `response_tone` points to INTERNAL Brand_Tone; business_type/business_category, goals/Notes, three style flags/JSON, and indexer_configs/domain_configs must not be silently conflated. Two legacy `Business Profile` key/value rows remain OPEN due to pivot requirement.
- Data_Dictionary business fields: Business_Profile 7 ACTIVE / 22 OPEN; Pilot_Business_Config 8 ACTIVE / 12 OPEN. Business_Profile privacy: 2 PUBLIC, 25 INTERNAL, 2 CONFIDENTIAL; Pilot_Business_Config all 20 INTERNAL. ACTIVE does not confer Crosswalk permissions or external retrieval rights.
- Live Google Sheets refresh was retried using read-only metadata summary executions **5098** and **5099**; both failed with DNS error at `Read All Data Dictionary Fields`. No source row values were emitted and no data mutated. The snapshot counts match the prior audit, but are not claimed as a fresh live read.
- Current live Phase 4 operational registry reads still show Business Config 0, Outbound Line 0, Message Template 0. Main, Sender, Poller and cleanup workflows remain inactive; all four provider POST/GET nodes remain disabled; static send release remains false.
- Gate 0 should be solved by narrow owner-approved reconstruction: designate canonical source for Business_ID/profile/config; authorize read and write separately per exact field; resolve the seven OPEN target contracts; preserve privacy/use purpose; then define separate deterministic projections into the three Phase4 Registry tables. Do not bulk-enable 148 rows or promote the legacy 14 mappings.
- No workbook/Sheet/Crosswalk write, operational Registry write, workflow activation or SMS.ir request occurred.


### 2026-11-13 — Gate 0 recommended canonical source decision prepared

- Static crosswalk workbook confirms no rows use exact source tabs `Business_Profile` or `Pilot_Business_Config`; no mappings target the three Phase 4 operational registries.
- Recommendation: make the named canonical tabs `Business_Profile` and `Pilot_Business_Config` the source of truth after owner confirmation; keep legacy `Business_Config_Master` rows denied unless owner explicitly reconfirms the legacy tab. Build a new 49-field Crosswalk slice for the 29 + 20 canonical headers, starting all OPEN/read=false/write=false; then authorize exact field/purpose pairs and separately define registry projections.
- This remains a proposal only. No Crosswalk, Data_Dictionary, source Sheet, Registry or workflow was modified.
- Live Sheets refresh failed in executions 5098/5099 (metadata summary) and 5100 (Business Source Audit) with DNS error at the first Google Sheets read; current source-row counts remain unknown until the live refresh works. The stored workbook matches the previous 148/276 snapshot counts.
- Latest live reads still show 0 rows in Business Config Registry, Outbound Line Registry and Message Template Registry; all Phase 4 workflow/Provider locks remain unchanged.


### 2026-11-13 — Owner-directed Phase 1-aligned Business source governance decision

- The owner asked us to choose the Phase 4 source policy based on Phase 1 and make the rules common to both business tabs.
- Decision: `Business_Profile` is canonical for descriptive/profile fields; `Pilot_Business_Config` is canonical for structured operational configuration and its version/lifecycle fields. Same governance envelope for both; distinct field ownership, not two independent authorities for the same field.
- Shared controls: trusted Business_ID/source binding, deny-by-default, field-level and purpose-specific permissions, separate read/write approvals, exact Data_Dictionary/type/privacy validation, provenance, field-specific transformations, version/conflict checks, no implicit cross-tab sync, and fail-closed behavior.
- Exactly one active Pilot_Business_Config per Business_ID; profile duplicates are rejected as ambiguous rather than first-match. Business_ID must come from the trusted tenant binding and match both tabs.
- `Business_Config_Master` remains legacy migration/history evidence, not a Phase 4 operational source. Its historical MAPPED labels do not grant permission.
- New 49-field Crosswalk slice (29 + 20) is only a future schema inventory and starts all OPEN/read=false/write=false. OPEN Data_Dictionary targets remain blocked; ACTIVE is not an access grant; external-AI permission is separate from source read.
- Three projections into Business Config, Outbound Line and Message Template registries remain distinct explicit contracts.
- Created [PHASE4_BUSINESS_SOURCE_GOVERNANCE_CONTRACT_V1_2026-11-13.md](PHASE4_BUSINESS_SOURCE_GOVERNANCE_CONTRACT_V1_2026-11-13.md); updated [source Crosswalk audit](PHASE4_SMSIR_REGISTRY_SOURCE_CROSSWALK_AUDIT_2026-11-10.md) and [real-evidence checklist](PHASE4_REAL_EVIDENCE_INTAKE_CHECKLIST_2026-11-13.md).
- No Google Sheet/Crosswalk permission, Data_Dictionary, Registry row, n8n workflow or Provider state was changed. DNS remains a blocker for fresh live Google Sheets reads. Main/Sender/Poller/Cleanup remain inactive; Provider HTTP nodes remain disabled; manual send remains false; no SMS.ir request occurred.


## 2026-11-13 — Phase 1 alignment correction and Registry projection design

- Re-read Phase 1 specs 109, 111 and 115. Phase 1's logical configuration source candidate is Business_Config_Master; the legacy Business_Profile Key/Value tab's authority was unresolved. The ten-key parity review treated Business_Profile as read-only legacy projection for that scoped comparison, not a fully approved 29-field source.
- Corrected Phase 4 target boundary: one common governance/permission policy for both tabs; Business_Profile is intended profile-fact domain; Pilot_Business_Config is intended normalized successor target for the Phase 1 configuration concept. No dual source, dual writer or automatic fallback; cutover remains unproven.
- Prepared 49-field metadata staging matrix from the 2026-11-08 Data_Dictionary snapshot only (29 + 20). This is not a live Crosswalk import: exact current workbook/tab/header positions and source rows remain unknown due DNS failures.
- Read-only n8n Data Table schema inspection confirmed Business Config Registry columns: Business_ID, Config_Version, Config_JSON, Enabled, Verified, Source_System, Source_Record_ID, Effective_At, Expires_At, Updated_At, Verification_Status. Actual timestamp fields are strings while Data_Dictionary uses TIMESTAMP; require explicit RFC3339 serialization.
- Fresh read-only counts: Business Config Registry 0 rows; Outbound Line Registry 0 rows; Message Template Registry 0 rows. Provider line/template evidence remains separate from business-source data.
- No n8n user preference change, workflow edit, Sheet/Crosswalk write, Registry row write, Provider HTTP call, activation, publish or SMSir request occurred. Existing Phase 4 safety locks remain as previously verified.


## 2026-11-13 — Business Config Registry projection map

- Created [PHASE4_BUSINESS_CONFIG_REGISTRY_PROJECTION_MAP_DRAFT_2026-11-13.md](PHASE4_BUSINESS_CONFIG_REGISTRY_PROJECTION_MAP_DRAFT_2026-11-13.md) from live n8n destination schema only; no target rows were written.
- Exact destination columns recorded. Config_JSON is a fixed allowlist projection; Enabled/Verified are derived from separate explicit gates; timestamps require validated RFC3339 serialization because the target columns are strings.
- Registry counts remain zero for Business Config, Outbound Line and Message Template. No provider or send action occurred.


## 2026-11-14 — Dual-environment failover architecture drafted

- Read latest `NEXT_ACTION.md`, `CURRENT_STATE.md`, Phase 4 source-governance/evidence gates, and the most recent repository commits before continuing.
- Created `N8N_DUAL_ENVIRONMENT_ZERO_DOWNTIME_DESIGN_DRAFT_2026-11-14.md` as a design-only recommendation.
- Draft separates workflow/config release, credential secrets, n8n internal instance state, and business/CRM transactional state; recommends a separate-host standby, one active ingress/scheduler/sender owner, a shared durable business inbox/outbox + Attempt/idempotency ledger, lease fencing, and fail-closed handling of ambiguous provider outcomes.
- Recorded that Queue Mode is one logical deployment, not two-database replication; Multi-main is Enterprise-only; entity export/import is a snapshot. Current production A, `crm_state`, Qdrant, Phase 4 workflows, Google Sheets and SMS.ir provider state were not modified.
- Phase 4 safety remains unchanged: all workflows inactive, all four SMS.ir POST/GET nodes disabled, manual send authorization false, no provider API request or real SMS.
- Next: owner confirms availability of a separate VPS/host; then confirm n8n plan/license and perform only the read-only `n8n_migration_test` inventory before considering any import rehearsal.


## 2026-11-14 — Owner confirmed no second host; current runtime read-back

- Owner clarified no VPS is available and the second system is inaccessible. Secondary environment/failover implementation is deferred; single-host/single-active-instance is the honest current posture.
- Owner supplied read-only PowerShell output showing n8n_core on image docker.n8n.io/n8nio/n8n:2.45.7 Up 15 hours, crm-postgres postgres:17-alpine Up 15 hours (healthy), and qdrant qdrant/qdrant Up 15 hours.
- Owner verified /home/node/.n8n/config exists and contains an encryptionKey property. The key value was not read, copied, or recorded. This does not establish backup integrity or restore success.
- No VPS, second host, second local n8n stack, Queue Mode/Redis/Worker deployment, Compose edit, container restart, SQLite migration, or production database operation was performed.
- Resume Phase 4/SMS.ir work independently of future HA.
- Next bounded test: run existing inactive manual synthetic-only workflow Ck6RX5Os7v9DNNYE once for the 18-case SMS.ir delivery-report normalizer contract after confirming its exact acceptance ID is not already recorded. No provider HTTP, real SMS, or customer data.


## 2026-11-14 — Existing report contract acceptance found; Google Sheets OAuth blocked source audit

- Read-only Data Table lookup found Test_Run_ID PH4-SMSIR-DELIVERY-REPORT-CONTRACT-2026-11-10-02 already persisted: PASS, 18/18, no failed cases, all delivery states covered, delivered only on code 1, PII excluded, no Provider call or real send. Avoided a duplicate execution.
- Ran read-only Business Knowledge Source Audit workflow QH3UpAIMnbA5EB6m once as execution 5101. It failed at the first Google Sheets node (Read Business_Profile Only) with credential-invalid and an explicit reconnect requirement for credential Google Sheets account. The run never reached Pilot_Business_Config or Data_Dictionary; no Sheet or Qdrant mutation occurred.
- Current Google Sheets blocker is credential reauthorization, not a confirmed DNS error. No repeat audit until OAuth is reconnected.
- Owner-supplied local runtime observation: n8n 2.45.7 up 15h, Postgres 17 healthy, Qdrant up, config encryptionKey property exists; secret value not read.
- No n8n runtime, workflow, credential, Sheet, Registry, Provider, Docker or database configuration was changed.
- Next: owner reauthenticates the existing Google Sheets account credential, then run a single read-only metadata/source audit. Keep Gate 0 blocked and operational registries empty until live evidence returns.


## 2026-11-14 — Phase 4 read-only state check and connector interruption

- Search found 34 Phase4 Data Tables and 95 Phase 4 workflows. Main (504 nodes), Sender Adapter (48), Delivery Report Poller (46), and Cleanup (14) are all inactive; sender POST and report GET HTTP nodes remain disabled.
- Read-only counts were 0 for Business Config Registry, Outbound Line Registry, Message Template Registry, Contact Permissions, Followup Action Queue, Message Attempts, Delivery Receipts and Manual Recovery Queue.
- Reading 11 acceptance/evidence Data Tables failed twice with n8n MCP UNAVAILABLE / Connection failed, including after the prescribed one retry. No records were changed and no further MCP calls should be made until connectivity recovers.
- Source audit execution 5101 is separately blocked by Google Sheets OAuth credential-invalid; reconnect existing Google Sheets account before the next read-only audit.
- Existing delivery report contract acceptance is already PASS 18/18; no rerun.
- No runtime, workflow, credential, Sheets, Registry, provider, Docker or DB mutation occurred.


## 2026-11-14 — Google Sheets OAuth recovery and live Gate 0 audit

- Owner said the Sheet was fixed. The existing Google Sheets credential now works: read-only Business Knowledge Source Audit (QH3UpAIMnbA5EB6m), execution 5102, finished SUCCESS. It read the Business_Profile and Pilot_Business_Config tabs plus Data_Dictionary metadata. Business_Profile and Pilot_Business_Config both returned 0 data rows. No customer sheets were read; Qdrant and Sheets were not written.
- Read-only Metadata Contract Summary (uplBvYZyrXXwZJsw), execution 5104, finished SUCCESS: Data_Dictionary 276 rows; Schema_Crosswalk 148 rows. Permission counts are 110 OPEN and 38 MAPPED, but all 148 records still have Read_Allowed=false and Write_Allowed=false.
- Live business field counts: Business_Profile 29 = 7 ACTIVE/22 OPEN (2 PUBLIC, 25 INTERNAL, 2 CONFIDENTIAL); Pilot_Business_Config 20 = 8 ACTIVE/12 OPEN (all INTERNAL). No ACTIVE status is treated as permission.
- Inspected Business Source Readiness Batch Read workflow (cgGWU0eF0EGAxGMz); it explicitly disables saving manual executions (saveManualExecutions=false). Execution request 5103 returned started but could not be found in persisted execution history; its output is unverified and was not used. No workflow setting changed and no duplicate execution launched.
- Gate 0 has shifted from OAuth connectivity to the actual source/governance prerequisites: source tabs are empty and Crosswalk read/write is denied for all fields. Preserve the Phase 1-aligned source split and common deny-by-default rules. No Crosswalk permissions, source rows, operational registry rows, workflow, provider, Qdrant, Docker or database state changed.
- Next: owner-approved actual business source rows and exact per-field read/write/purpose approvals; then build/review the new 49-field Crosswalk slice from exact live headers, initially all OPEN/false/false. Keep all three operational registries empty until independent evidence gates pass. No provider POST/GET or real SMS.

## 2026-11-14 — Persisted Phase 4 acceptance/evidence table review

- Read the previously populated acceptance/evidence tables after n8n MCP access recovered. This was read-only; no test workflow was executed.
- Pass evidence: Outbound Sender 10/10; Message Template Resolver latest pass (older 5/5 suite pass); SMS.ir delivery report normalizer 18/18; Delivery Report Poll integration 10/10 and hard-lock run 5042 1/1; inbound command 25/25; inbound processor latest 8/8; inbound sender resolver latest 15/15; inbound line routing 5/5; receive-ID precision 4/4; receipt dedup conflict pass.
- Outbound sender acceptance records Provider_Called=false and Real_Send_Performed=false. Inbound command/processor/resolver acceptances also record no real Provider/contact/send and no raw message/phone persistence.
- PostgreSQL evidence: claim lease first claim / repeat-before-expiry / reclaim-after-expiry behavior recorded; atomic idempotency table covers sequential replay, concurrent and synchronized race, cross-endpoint replay and a single-winner case. Ledger setup and final audit passed; raw message/phone columns absent; latest final ledger rows and synthetic fixtures 0. Latest cleanup verified_clean with zero remaining rows.
- Reconciled older schema-probe row: Phase4_Schema_Exists=false at 2026-11-09 12:15Z was before setup. Later setup evidence at 19:31Z and final audits passed. Not a current blocker.
- Production SMS.ir diagnostics show HTTP 200/API status 1 but no recent records; owner inbound live probe reports 0 records, owner-number field not recognized, and no raw message/phone storage. No live inbound proof/consent yet. These reads do not establish outbound line, template or report-GET entitlement.
- Inbound Line and Inbound Invitation registries are empty. Production report GET entitlement, retention/latency and rate/poll limits remain open. Do not infer report permission from another diagnostic endpoint.
- No test was repeated and no workflow, provider, operational table, Sheet, Qdrant, runtime or database was changed. Keep all workflow and Provider HTTP safety locks unchanged.

## 2026-11-14 — Live metadata schema inspected for external-AI authorization

- Read execution 5104's saved node headers only (no business/customer source values). Data_Dictionary has 17 fields; no External_AI_Allowed or equivalent explicit external-model authorization field.
- Schema_Crosswalk has 16 fields, including Source_Header_Exact, source column index/letter, Canonical_Table/Field, Mapping_Status, Consumer, Read_Allowed and Write_Allowed. It has no separate purpose/recipient or External-AI approval column.
- Decision: PUBLIC, ACTIVE, MAPPED, Consumer text and Notes never imply permission to send data to external LLMs/embeddings. Require a separately governed exact field allowlist + purpose/consumer/processor approval (tenant, destination/provider, retention/region, validity, approver and evidence reference) before external processing. Apply the same permission envelope to both canonical business tabs; retain distinct field ownership.
- Exact source physical header positions are still not accepted from the unpersisted batch execution 5103. The 49-field Crosswalk slice remains OPEN/read=false/write=false until headers and approvals are evidenced.

## 2026-11-14 — Minimum required source row fields extracted

- Live Data_Dictionary metadata shows the minimum required Business_Profile fields are Business_ID, Public_Business_Name and Business_Category.
- The minimum required Pilot_Business_Config fields are the same Business_ID, Config_Version, Status and Price_Currency_Unit.
- Business_ID must match across both tabs and be tenant-bound; exactly one active Pilot config per Business_ID. Status description mentions active/suspended/expired but there is no exact enum; no value was guessed.
- Optional confidential fields are not needed for the first valid record. These values do not grant source read/write or external-AI permission.

## 2026-11-21 — Tailscale n8n access and CRM PostgreSQL catalog checkpoint
- recorded_at_utc / source event: Execution 5618 started at `2026-11-21T05:12:33.449Z`; read-only SQL diagnostic.
- Type of evidence: USER_PROVIDED (Funnel screenshot); LIVE_VERIFIED (n8n workflow metadata/history and Credential inventory); EXECUTION_VERIFIED (Executions 5617 and 5618); HISTORICAL (Execution 4803 and prior CI reports); NOT_TESTED (contents of n8n_migration_test and n8n internal database configuration).
- Tailscale screenshot shows a foreground Funnel proxy from `127.0.0.1:5678`; n8n CRM Server access returned 224 workflows, and the Bale webhook's saved base URL uses the same Funnel hostname. No direct Windows shell/Desktop access was established.
- Live workflow readback: `bale_crm 2` = 79 nodes, version `29891f5a-6702-43e5-a485-e6567da7a465`, inactive/unpublished; Answer Core Pilot = 27 nodes, version `ca7c454f-a54a-483d-879d-0117b0e09732`, inactive/unpublished.
- Execution 5617 (manual) — SUCCESS, SELECT-only connection check. Current DB `crm_state`, PostgreSQL 17.11, role `crm_app`; role is superuser/createdb/createrole.
- Changed only the isolated inactive workflow `CRM PostgreSQL Credential Smoke Test`, workflow ID `aZzUXoe9lZBk77sQ`, node `Verify PostgreSQL Credential`, to a catalog-only SELECT. Current version `1bf8ae1f-c4e8-4f7d-be08-0bdafb2c67d1`; previous version retained in history. No main/Answer Core changes.
- Execution 5618 — SUCCESS. Same cluster lists databases `crm_state`, `n8n_migration_test`, `postgres`. Current `crm_state` contains only non-system schema `phase4_smsir` with relations `inbound_action_confirmation` and `inbound_receipt_ledger`; `crm_control`, `crm_identity`, and `crm_runtime` are absent in this database. `n8n_migration_test` existence is confirmed, but its tables/schema and migration status were not read.
- Credential inventory contains only one accessible PostgreSQL credential: `CRM PostgreSQL - Local`, pointed at `crm_state`; no separate credential for `n8n_migration_test` is available. Do not use superuser `crm_app` as the application runtime role.
- No app row, customer data, DDL, database/schema/table/role, provider, Qdrant, Google Sheet, or outbound message was written or read. The SQL inventory reads catalog metadata only.
- No new Acceptance Test ID was assigned: this was an access/catalog diagnostic and does not change the frozen acceptance register.
- Report: `CRM_TAILSCALE_N8N_POSTGRES_ACCESS_CHECKPOINT_2026-11-21_FA.md`.
- Next: obtain a dedicated read-only PostgreSQL credential for `n8n_migration_test` in the same n8n project, then inspect only schemas, relations, and migration metadata. Do not import, drop, truncate, or modify the target.


## 2026-11-21 — Direct n8n_migration_test inventory and live-runtime reconciliation
- Evidence types: EXECUTION_VERIFIED / LIVE_VERIFIED / INFERENCE. No Acceptance Test ID assigned; this is a migration/access diagnostic.
- Remote Desktop Commander still reports no connected Windows device.
- CRM PostgreSQL Credential Smoke Test was used through its existing CRM PostgreSQL - Local credential. PostgreSQL local socket rules use trust; there is no role named postgres, so crm_app was used for the local cross-database diagnostic.
- Execution 5620 confirmed dblink available on server but not installed. Execution 5622 successfully installed it temporarily in crm_state; this was only to inspect the separate n8n migration target.
- Execution 5624 — SUCCESS: direct catalog-only inventory of n8n_migration_test. It is 138 MB, PostgreSQL 17.11, has public schema and n8n internal relations including workflow_entity, credentials_entity, execution_entity, user, migrations, settings and webhook_entity.
- Execution 5626 — SUCCESS: migration ledger contains 315 rows, IDs 1–315. Latest migration: CreatePromotionRunAndReviewTables1792139680417, timestamp 2026-10-16T08:34:40.417Z.
- Execution 5627 — SUCCESS: exact row counts in target: workflow_entity 260, credentials_entity 41, execution_entity 406, user 1, migrations 315. Latest instance_version_history: n8n 2.45.7 at 2026-11-02T04:21:44.836Z; previous versions 2.28.7, 2.28.5 and 2.22.5.
- Execution 5629 — SUCCESS: exact live workflow IDs compared to target SQL. Target has bale_crm 2 ID 5JoiNHqrA5YFLnYS at version 29891f5a-6702-43e5-a485-e6567da7a465; it does not have Answer Core Pilot ID SOCV6GS0ZXJKUJTj; and target stores CRM PostgreSQL Credential Smoke Test at old version 591eeaf3-9c64-4271-b1da-e218605ab1b8 while live n8n is cb5036ef-85c1-408d-b4e1-b8bf7cb14824.
- Live n8n connector reports Answer Core Pilot at version ca7c454f-a54a-483d-879d-0117b0e09732, 27 nodes, and 224 workflows visible. Target SQL has 260 workflow_entity rows. Active/archive/visibility count reconciliation remains open.
- Strong inference: n8n_migration_test is a populated migration snapshot but is not the same current database behind the connected n8n API, or writes are not being synchronized. The missing Answer Core Pilot and stale diagnostic workflow version demonstrate the divergence.
- Cleanup: Execution 5630 — SUCCESS dropping temporary dblink from crm_state. Execution 5631 — SUCCESS verifying dblink_installed=false. No extension remains. No target table/row/schema/migration data was changed.
- Restored CRM PostgreSQL Credential Smoke Test to a simple SELECT-only query; workflow stays 2 nodes, inactive/unpublished. Latest version cb5036ef-85c1-408d-b4e1-b8bf7cb14824.
- Updated report: CRM_TAILSCALE_N8N_POSTGRES_ACCESS_CHECKPOINT_2026-11-21_FA.md, commit 69ae61b332c65d6a41c6aff2d0692978d6c40a7c.
- Next: when Desktop Commander connects, inspect the effective database type/name of the running n8n container and its Compose/volume configuration. Determine whether live n8n is still on SQLite or has switched to n8n_migration_test. Do not import, restore, drop, truncate, or modify the target before that binding is proven.


## 2026-11-21 — Live n8n_runtime sessions observed on migration target
- Execution 5632 — SUCCESS. Read-only pg_stat_activity metadata from the diagnostic PostgreSQL connection found two idle client backends on database n8n_migration_test, role n8n_runtime, client address 172.18.0.5/32. No SQL query text or application rows were inspected.
- Diagnostic DB remained crm_state / crm_app on PostgreSQL 17.11 at 172.18.0.4/32; dblink_installed=false.
- This proves an n8n_runtime-role service is currently connected to the target PostgreSQL database. It does not prove that this is the exact n8n instance behind the MCP workflow API/Funnel, because the target SQL still lacks Answer Core Pilot ID SOCV6GS0ZXJKUJTj and the SQL diagnostic workflow row is stale relative to the live API draft.
- Current interpretation: there may be multiple n8n runtimes, containers, or an API/database routing mismatch. Do not label n8n_migration_test unused or definitely the API's sole live database until Docker container IP 172.18.0.5 and the service behind localhost:5678 are mapped.
- Diagnostic workflow was restored to a simple SELECT-only query and remains 2 nodes, inactive/unpublished. Read-back version: 44a7a866-d176-4722-8591-60cc3aece592.
- Report: CRM_TAILSCALE_N8N_POSTGRES_ACCESS_CHECKPOINT_2026-11-21_FA.md (updated with execution 5632 and corrected version identifier; commits 3ca5d0837882ad2cad14def019dfb1f8a8701a6a and 6189d657c4eef8ea6c1d922bf2e84ac4ee4a9b21).
- Next decisive action: reconnect Desktop Commander and identify the Docker container owning 172.18.0.5, then inspect the effective DB config of the container behind local port 5678. No SQL import, restore, DDL or workflow activation should occur until the mapping is proven.


## 2026-11-21 — Definitive n8n API vs migration DB correlation
- Execution 5635 SUCCESS: after the live MCP API saved diagnostic workflow draft version 10ec594e-1696-4168-968c-42a88598b00d, a read-only dblink lookup of the exact workflow ID in n8n_migration_test returned old version 591eeaf3-9c64-4271-b1da-e218605ab1b8 with updated_at 2026-11-08T18:43:25.979Z. Therefore n8n_migration_test is not the current backing database of the n8n API exposed through the MCP/Funnel session.
- The two n8n_runtime sessions from 172.18.0.5 belong to another runtime/service or separate persistence path; container identity remains unproven. Do not treat migration DB as current API store.
- Cleanup: 5634 created temporary dblink in crm_state; 5635 read only one workflow metadata row from target; 5636 successfully dropped dblink; 5638 verified dblink_installed=false and simple SELECT-only connection metadata.
- Diagnostic workflow final read-back: version e60e3b28-3f30-49e2-9aba-aca4452faf49, 2 nodes, inactive/unpublished, simple SELECT restored.
- Host access: Desktop Commander still has no connected device; n8n credential search found no SSH credential; n8n node search did not expose local Execute Command (SSH node is present but no SSH credential).
- No target DB writes, application row access, workflow activation, publishing, migrations, restore, customer reads, or provider sends.
- Updated report: CRM_TAILSCALE_N8N_POSTGRES_ACCESS_CHECKPOINT_2026-11-21_FA.md.


## 2026-11-21 — Host access alternatives rechecked

- Rechecked Desktop Commander device inventory: **no connected devices**. No Windows host process, filesystem or Docker access is available through that connector in this session.
- Searched the connected n8n node catalog for `Execute Command`: no `n8n-nodes-base.executeCommand` node was returned. This connector therefore does not provide an in-container shell route for inspecting the Docker host.
- The n8n SSH node is available, but a read-only credential inventory found **zero SSH credentials**; no host address/credential was guessed or created.
- Credential inventory: 41 credentials accessible overall, **0 Crypto credentials**. The connector exposes no credential-create operation, so the required disposable Crypto v2 credential cannot be provisioned through the current API tools.
- Re-read the live PostgreSQL diagnostic workflow `aZzUXoe9lZBk77sQ`: inactive, 2 nodes, SELECT-only, version `e60e3b28-3f30-49e2-9aba-aca4452faf49`; its query confirms `dblink(text,text)` is absent. Phase 4 schema/truth-table audit `2kRpcbVnRpxO6ncD` remains inactive, 2 nodes, SELECT-only, version `69299fa8-0278-4cab-b446-27c0505be8ea`; existing PostgreSQL expression rehearsal remains 15/15.
- No workflow graph, credential, database, host file, provider setting or send path was changed. No backup/restore, HMAC runtime, migration or provider request was run.
- Next action remains: connect the Windows Desktop Commander agent (run `npx @wonderwhy-er/desktop-commander@latest remote` and complete device registration at `https://mcp.desktopcommander.app/`), then execute the existing read-only backup preflight and plan the consistent backup/isolated restore. Do not apply the HMAC migration or create the ledger before the backup/restore, Crypto runtime, key custody and retention gates pass.


## 2026-11-21 — Owner confirms parallel n8n tracks; no migration
- Owner clarified that the currently used n8n version must not be disrupted; the architecture is two parallel tracks, not a migration.
- Verified on Windows host via Desktop Commander:
  - `n8n_core` is the operational instance on SQLite, port 5678, volume `automation_project_n8n_storage`; its `.n8n/database.sqlite` file exists.
  - `n8n_pg_stage` is a separate PostgreSQL-backed stage instance on port 5679, database `n8n_migration_test`, role `n8n_runtime`, volume `n8n_pg_stage_storage`.
  - `crm-postgres` is PostgreSQL 17.11, healthy, restart policy `unless-stopped`, persistent volume `automation_project_crm_postgres_data`.
  - `crm_state` is a separate CRM state database. Local `crm_app` role has SUPERUSER privileges; temporary-table read/write smoke test was rolled back.
  - Docker Desktop autostart setting and Windows Startup entry are enabled.
- No migration/cutover, container restart, live n8n configuration change, workflow activation, persistent SQL DDL/DML, or port 5432 public exposure was performed.
- Decision and guardrails: `N8N_PARALLEL_RUNTIME_TRACKS_DECISION_2026-11-21.md`; pointer added to CURRENT_STATE.md and NEXT_ACTION.md.
- This was a docs-only project checkpoint plus read-only host diagnostics/rolled-back temporary SQL test. No persistent n8n/database state changed.
