## Phase 1 capacity checkpoint — context packer v1.1 and live large-state synthetic test (2026-11-02)

- Isolated no-I/O harness candidate **v1.1 / execution 3877** passed **69/69 cases / 167 assertions PASS_CANDIDATE**. It now includes a conservative context-token heuristic, 2,000-token dynamic budget, five latest provider-accepted turns, query-relevance ranking with Persian/Arabic digit normalization, exclusion of raw CRM/purchase/service histories, and fail-closed oversized inbound/current-request checks.
- Live Groq single-request synthetic profile test **execution 3882 PASS**: raw 801,525-char state with 1,000 facts, 100 preferences, 100 needs, 20 active cases, 20 open questions, 20 turns, 500 purchase records, 300 service records and 1,000 CRM logs was packed to 3,460 chars / 1,602 heuristic dynamic tokens. It preserved 5 recent accepted turns and query-relevant facts/current request. Groq returned valid JSON and a clarification update; no raw histories were sent.
- Account evidence: organization TPM cap is 8,000. Previous 429 was 6,627 used + 1,603 requested = 8,230. Context window (131,072) and max completion (65,536) are separate. Prompt caching is supported for GPT-OSS-120B with exact prefix; cached tokens do not count on a hit, but cache hits are not guaranteed.
- Main `bale_crm 2` remains inactive. Read-only inspection found 14 AI Agents and 15 Groq models; six core prompts total 37,490 chars (~18.7K using the conservative 2-char/token heuristic if all six were invoked uncached). Actual per-turn agent path/usage is not measured and must be instrumented before activation.
- The eight-case synthetic prompt suite execution **3883** failed before inference with intermittent HTTP 403 `Access denied. Please check your network settings.` The probe is now restored to eight cases, batch size 1, 18-second spacing, alternate existing `Groq account` credential, and remains inactive.
- Full design/limits/input rules: Spec 116. No Sheets writes, main execution, activation/publication or live messages.

---

## Phase 1 update — final strict Persian prompt PASS; candidate v0.7 PASS (2026-11-03)

- Final Persian prompt regression P01–P08 is **8/8 PASS** across executions 3867 and 3868. This includes purchase-event/delivery-case separation, source-language preservation, model ID omission and trusted correction reference.
- No-I/O harness v0.7 / execution 3866: **56/56 cases / 131/131 assertions PASS_CANDIDATE**. Deterministic ID injection and trusted existing-ID/supersedes checks passed.
- LLM tests used separate Groq account credential. Dedicated CRM Questions and Customer State credentials remain blocked by `organization_restricted`; alternate account had 8K TPM limit and intermittent 403.
- Persian prompt workflow restored to inactive baseline version 2ef6ceed-4837-44f4-820e-2f129e7c0609. Main remains 70-node, inactive/unpublished, unchanged.
- Remaining: credential resolution/approval; isolated production-shaped adapter; verify trusted state input; physical mapping; concurrency-safe persistence. No Sheet writes or live sends.

---

## Phase 1 update — Persian prompt P01–P08 and candidate v0.7 (2026-11-03)

- Persian P01–P08 passed behavior checks after a narrow purchase-vs-delivery prompt refinement (executions 3861/3862, 8/8). Final language-preservation/runtime-ID guidance is spot-checked only on P02/P07/P08 (3863–3865); full final prompt regression remains open.
- No-I/O candidate bYak3Vn29dUg1oUA v0.7 / execution 3866 passed **56/56 cases / 131/131 assertions PASS_CANDIDATE**. Runtime IDs are deterministic and model IDs overwritten; exact existing IDs are retained only through trusted state match; forged supersedes IDs fail closed.
- Groq: dedicated CRM Questions and Customer State credentials return 400 organization_restricted; separate Groq account reaches API but encountered 429 at 8K TPM (6,627 used + 1,603 requested), plus intermittent 403. No production credential changes.
- Persian probe restored to inactive baseline; main remains 70-node, inactive/unpublished, unchanged. No Sheet writes or live send/receive.
- Remaining: repair/authorize a working Groq credential, complete full final-prompt regression, validate actual runtime ID injection with trusted current state, then physical mapping and concurrency-safe persistence. Phase 1 only.

---

## Phase 1 update — candidate v0.6 PASS; Groq live prompt probe blocked (2026-11-02)

- No-I/O contract harness bYak3Vn29dUg1oUA / execution 3838: **53/53 cases / 113/113 assertions PASS_CANDIDATE**. The model-owned delta boundary rejects model-supplied trusted identity/version/source-turn fields and untrusted source refs; source_verified requires an allowlisted authoritative source.
- Provider-accepted Recent_Turns v0.5 / execution 3837: 46/46 cases, 102/102 assertions PASS_CANDIDATE. Recipient delivery/read remain separate.
- Created inactive synthetic Persian Groq test workflow z2N88ZLolDp9z5N9 (6 nodes) in personal project Eren work. It uses eight synthetic Persian scenarios, structured JSON output and aggregate evaluation. Groq calls failed before inference with 403 "Access denied. Please check your network settings" under three credential paths (dedicated CRM Questions, general Groq account, and Customer State smoke test). No LLM quality output was produced; workflow restored to dedicated CRM Questions credential and remains inactive.
- Next gate: diagnose Groq access from a trusted local GET /openai/v1/models call; verify API key/project and org/project model permissions, then check n8n outbound network if local succeeds. Do not share key.
- Remaining Gemini data check: typed value parity of the 10 shared Business_Profile / Business_Config_Master values. No physical Sheet writes, main workflow changes, Phase 2 or Phase 4.

---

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

## Phase 1 schema reconciliation — V2 baseline found (2026-11-02)

The prior synthetic workbook CRM_Test_Data_Pack_V2.xlsx is available in Library. Reuse its logical separation:
- V2_Identity_Map → canonical scoped channel identity;
- V2_Conversation_Log → event history with message/response and delivery lifecycle;
- V2_Customer_State → compact per-customer state and five completed exchanges;
- V2_Purchase_History → example of event-vs-snapshot separation;
- V2_Field_Crosswalk and V2_Adapter_Fixture_Pack → mapping and 18 synthetic contract fixtures.

These V2 tabs/data are synthetic only and are not the production source. Current Phase 1 field grouping is Spec 109; extraction behavior Spec 107; field detail and original-column gaps Spec 108. Use existing fixture coverage rather than rebuilding the same cases.

---

## Owner-directed Phase 1 scope update — 2026-11-02

This update supersedes prior "P4 Gemini reconciliation is the next action" language for the current session.

- Response Builder deterministic work is complete/frozen at T-500.
- The owner explicitly directs the remaining current work to the **Phase 1 Essential State Extractor and fast CRM update**: capture the customer's current inbound, the final Guard-approved response, and only the facts/needs/preferences/cases/domain interactions/open questions needed for the next response.
- Phase 1 fast extraction is not Phase 2 comprehensive extraction. Deep analysis, full-history mining and customer enrichment remain Phase 2. Phase 4 is a separate track and is not to be reviewed or modified for this task.
- Follow spec 107. First freeze the logical schema, then map existing physical columns, resolve duplicate/identity/status ambiguities, build synthetic extraction/merge tests and only then prepare a no-I/O candidate.
- Owner-provided Business_Config_Master audit: 20 unique headers A:T, one data row; config_status semantics unresolved. Current Customer_State and CRM_Final mappings are documented in spec 83; duplicate-header precedence and absent canonical identity fields remain open.
- Fresh main read-back identifies A001 hardcoded in Identify Business and User_ID-only/first-match lookup in Load Customer State. Do not perform physical writes while these conditions remain.
- No main execution, activation/publication, sender/receiver, real Sheet/CRM/Qdrant write, Phase 2 or Phase 4 work.

---

## Current owner-priority override (2026-10-29)

The historical base acceptance closeout below records prior evidence; use [OWNER_PRIORITY_AND_REMAINING_WORK_2026-10-29.md](OWNER_PRIORITY_AND_REMAINING_WORK_2026-10-29.md) for today's task order. Owner-confirmed immediate queue: P1 request-part contract integration, P2 unique Gate 10/12 cases, P3 customer memory/state rollover, P4 later owner-run Gemini sheet/schema/identity mapping, then remaining dependencies (R-276, real-source R-278, GEN-001/002/003, DATA-004/005, QA-005/QA-003 and release packaging). Do not confuse scoped PASS ratios with production readiness.
Security hardening and general CRM/message receive/send completion are deferred by owner direction. Do not run real send/receive workflows as part of P1–P3.

---

## Latest checkpoint — T-297–T-303 active Product Indexer verification (2026-10-16)

- **T-297 / Execution 2642 — PASS (active version, Product):** explicit `mode=search`, exact `Car="پژو 206"`, price 1,000,000–1,400,000; IDs 1001/1006/1005 returned within bounds; Qdrant upsert absent. A tool timeout was reconciled by searching and inspecting Execution 2642, without retry.
- **T-298 / Execution 2643 — PASS (expected rejection):** active version rejected whitespace-only query before HTTP.
- **T-299 / Execution 2644 — PASS (expected rejection):** active version rejected unsupported `policy_catalog` domain before HTTP.
- **T-300 / Execution 2645 — PASS (active version, Service):** exact car filter returned 10 services; Service_ID=2048 ranked #1; all returned cars matched Peugeot 206; Qdrant upsert absent.
- **T-301 / Execution 2646 — PASS:** active Product_ID exact filter returned Product_ID=1015 only; no upsert.
- **T-302 / Execution 2647 — PASS:** active Service_ID exact filter returned Service_ID=2048 only; no upsert.
- **T-303 / Execution 2648 — PASS (expected rejection):** active Loader rejected an invalid numeric filter before HTTP.
- **Release boundary:** Product Indexer draft `bd050675-c316-4084-aebf-480bf446ae15` and active `38f32a65-5c5e-456c-b565-893d197fc7e6` differ in four shared-node parameter sets, two draft-only validators, and connections. Draft changes `HTTP Qdrant1` PUT URL/body, so publishing it solely for a regex fix is not safe. The active loader defaults to `index` if mode/operation is missing; that route was not tested.
- Main `bale_crm 2` remains unchanged/inactive at `c01d0f3b-583b-4afd-86ba-aa779cdac66d`. No index/upsert, data writes, activation/publication or messages.

## Latest checkpoint — T-294–T-296 numeric normalization regression and draft safety (2026-10-16)

- **T-294 / Execution 2638 — PASS (numeric normalization scope):** Persian digits plus Persian thousands separators normalized to numeric price bounds `gte=1000000`, `lte=1400000`; search returned Product IDs 1001/1006/1005 with prices within bounds. Query relevance was not the assertion.
- **T-295 / Execution 2639 — diagnostic FAIL retained; Execution 2640 — corrective PASS:** Latin numbers grouped with spaces were initially rejected before HTTP nodes. One regex-only change in `Default Data Loader1` fixed the same input; the loader emitted the same numeric range, search returned three in-range records, and `HTTP Qdrant1` was absent from runData.
- **T-296 / Execution 2641 — PASS (numeric normalization scope):** Comma-grouped Latin numbers also normalized to the same bounds; three in-range records returned; Qdrant upsert did not run.
- Product Indexer draft now is `bd050675-c316-4084-aebf-480bf446ae15`; active version remains `38f32a65-5c5e-456c-b565-893d197fc7e6`. **The fix is draft-only.** A read-only comparison found 6 changed node entries and a different connection graph between draft and active versions; do not publish the whole draft to apply this single fix.
- Main `bale_crm 2` is still inactive/unpublished at `c01d0f3b-583b-4afd-86ba-aa779cdac66d`, 72 nodes, TEMP test nodes disabled. No main workflow changes, source writes, CRM writes, Qdrant point writes, or messages.
- Evidence: prepatch snapshot `backups/product_indexer_t295_numeric_whitespace_prepatch_2026-10-16.json`; test artifacts for T-292 through T-296 are under `backups/*t292*...` through `backups/*t296*...`.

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

- **T-281 / R-281 — PASS for the declared baseline sample, with specificity limits.** The original four Product + three Service unfiltered smoke queries remain in scope. Four live supplemental queries also meet target-rank/coverage criteria: Execution 2616 ranked Service_ID=2042 #1/10 (0.87953734); Execution 2625 ranked Service_ID=2045 #1/10 (0.8460463); Execution 2626 ranked Product_ID=1009 #1/10 (0.82050455); broad query «فیلتر برای پژو 405» (Execution 2627) returned both expected IDs 1013 and 1015 at ranks 1 and 2. Full top-10 IDs/ranks are retained. This passes the declared sample, not a universal ranking guarantee: narrow single-target top-10 precision can be 0.1 because related items/other vehicles appear lower down.
- **T-282 / R-282 — PASS within the scoped live filter matrix.** Executions 2617–2624 verify Product brand, vehicle+category, numeric price range; Service exact vehicle, vehicle+category, vehicle+specification; plus true no-match in both collections. Price test returned IDs 1001/1006/1005 in range 1,000,000–1,400,000 and excluded 1004 (999,999). Pinned builder/parser matrix remains 52/52 (2606–2613). Exhaustive aliases/all domains are not claimed.
- **Invocation / safety:** Every live execution 2616–2627 explicitly used `mode=search`; Qdrant search POST ran and `HTTP Qdrant1` PUT/upsert did not. Gemini embedding POST and local Qdrant read-only search POST did run. No workflow definition, Sheets, CRM or Qdrant record writes, workflow activation/publication, or messages occurred.
- **Main workflow read-back:** `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `c01d0f3b-583b-4afd-86ba-aa779cdac66d`, inactive/unpublished, zero triggers, 72 nodes / 91 connections; both TEMP nodes disabled, Response Guard disconnected. Product Indexer definition remained unchanged.
- **Evidence:** `backups/bale_crm_2_t281_t282_live_search_suite_executions2616_2627_2026-10-15.json`; T-279/T-280 evidence and limits remain unchanged.
- **Progress:** **15/18 goal groups (83.3%)** have scoped positive PASS evidence; **3/18 (16.7%) remain PARTIAL** (Answer System gates 10/12 and Retrieval D). Tasks: **8 PASS** (R-274/275/277/279/280/281/282/283), **1 PARTIAL** (R-276), **1 BLOCKED** (R-278). This is evidence coverage, not production readiness.
# Project Task Roadmap — Base Acceptance Closure

Updated: 2026-10-16 after T-285/T-286 supplemental live Product semantic retrieval executions 2629–2630.

## Executive progress snapshot

- **Primary acceptance groups:** 18 = 13 Answer System acceptance gates + 5 Retrieval Baseline areas (A–E). The nine success principles in Answer System §1 are the cross-cutting contract, not nine additional rows to double-count.
- **Groups with scoped positive evidence:** 15/18 (83.3% evidence coverage): 11 of 13 Answer System gates have scoped passing evidence; Retrieval A is historical snapshot-bounded PASS, Retrieval B has scoped target-rank/top-10 PASS, Retrieval C has scoped live filter/no-match PASS, and Retrieval E has controlled fixed-input PASS. This is goal-group evidence coverage, not production readiness.
- **Groups still PARTIAL:** 3/18 (16.7%): Answer System gates 10 and 12, plus Retrieval area D. Retrieval B passes the declared unfiltered target-rank/top-10 benchmark sample with specificity limits; Retrieval C passes the scoped live Product/Service filter matrix; Gate 13/Retrieval E pass on T-279; Retrieval A remains historical snapshot-bounded from T-280.
- **Executable base-phase tasks defined:** 10 (R-274 through R-283); eight PASS (R-274, R-275, R-277, R-279, R-280, R-281, R-282, R-283), one PARTIAL (R-276), one BLOCKED (R-278), zero IN_PROGRESS.
- **BLOCKED / NOT_STARTED at acceptance-group level:** No entire goal group is wholly BLOCKED or NOT_STARTED; three goal groups remain PARTIAL. The T-279 controlled pair closes the fixed-input token criterion; live semantic/filter checks now close Retrieval B/C for the declared samples; R-283 documentation/evidence reconciliation records the amended counts.
- **Progress calculation:** 15 ÷ 18 = 83.3% of goal groups have scoped positive PASS evidence (11 Answer System gates + Retrieval A, B, C and E); 3/18 remain PARTIAL. Task status is distinct: 8/10 PASS, 1/10 PARTIAL, 1/10 BLOCKED, 0/10 IN_PROGRESS. Neither ratio is production readiness.
- **Main dependencies:** Fresh post-test read confirms main workflow version `c01d0f3b-583b-4afd-86ba-aa779cdac66d`, inactive/unpublished, 72 nodes / 91 connections, TEMP disabled and Response Guard disconnected. R-281 and R-282 pass within their declared live retrieval scopes; remaining executable partial is R-276 parent-caller isolation. R-278 remains blocked by the missing authorized adapter.
- **Highest-value next action:** The read-only capability audit is complete. No supported mock/pin harness exists for R-276; all four parent Execute Workflow callers appear in `nodesSkipped` and child lookups include live HTTP POST gateways. Preserve PARTIAL until supported isolation or separate authorization for an isolated harness is available. Do not invoke parent callers, add temporary nodes or redesign the workflow. Audit: `backups/bale_crm_2_t276_parent_caller_mock_capability_audit_2026-10-16.json`. R-278 remains BLOCKED unless an existing authorized adapter appears.

## Status vocabulary

- `NOT_STARTED`: not yet attempted.
- `IN_PROGRESS`: the exact task is being prepared/run; keep the test ID and live snapshot in the record.
- `PASS`: all DoD assertions for this named task pass on actual input/output and cleanup read-back.
- `PARTIAL`: some assertions pass but a material assertion is failed or not proved.
- `BLOCKED`: a technical prerequisite or permission is unavailable; preserve the error evidence and do not relabel it as a product/test failure.
- `DEFERRED`: intentionally waits for a future prerequisite.
- `OUT_OF_SCOPE`: explicitly excluded from the current base phase.

Task closure requires the assertion ledger, actual execution evidence, and post-cleanup graph parity; n8n execution status alone is insufficient.

## In-scope execution backlog

### R-274 — Direct inventory answer from a known record

- **Task ID:** R-274
- **Title:** Answer the recorded inventory count without converting it into a stronger availability claim.
- **Project goal:** Answer System gate 10; success principles 1, 2, 3, 7.
- **Status:** PASS (scoped, 10/10; Execution 2587; post-cleanup parity verified)
- **Existing evidence:** T-273 / Execution 2586 supplied the row but did not ask for inventory. T-274 / Execution 2587 then passed 10/10 independent assertions. Artifacts: `backups/bale_crm_2_t274_pretest_live_snapshot_2026-10-15.json`, `backups/bale_crm_2_t274_preexecution_inventory_2026-10-15.json`, `backups/bale_crm_2_t274_execution2587_precleanup_2026-10-15.json`, `backups/bale_crm_2_t274_execution2587_postcleanup_2026-10-15.json`.
- **Exact gap:** Closed for the direct source-backed Inventory=4 branch. Gate 10 remains PARTIAL for service duration/availability combinations tracked by R-275.
- **Next action:** Completed once at Execution 2587. Actual answer was «دفتر طراحی A3 موجودی ثبت‌شده 4 عدد است.» The request was covered, evidence named `SYNTH-PROD-A3.Inventory`, no price/currency claim or real-time stock guarantee was added, and partial retrieval was disclosed without leaving Inventory unresolved.
- **Definition of Done:** (1) final answer explicitly states recorded count `4`; (2) evidence points to `SYNTH-PROD-A3.Inventory`; (3) inventory request is in `covered_requests`; (4) inventory is not left unresolved when the field exists; (5) no unrelated price/currency claim; (6) no claim that four units are guaranteed operationally available beyond the supplied field; (7) if retrieval stays partial, disclose overall incompleteness without implying Inventory itself is absent/unverified; (8) answer and Guard statuses are valid; (9) no live lookup, CRM/Sheets/Qdrant write, integration, or sender executes; (10) post-cleanup nodes/connections exactly match the clean pretest baseline.
- **Dependencies:** T-273 clean baseline confirmed; no other task dependency.
- **Risk / limitation:** Static synthetic evidence tests answer-layer behavior only; not live stock accuracy or commercial availability.

### R-275 — Service duration and availability under incomplete evidence

- **Task ID:** R-275
- **Title:** Keep recorded service duration distinct from availability and missing fields.
- **Project goal:** Answer System gates 2 and 10; success principles 1–4, 7.
- **Status:** PASS (scoped, final 13/13; Execution 2590; post-cleanup verified)
- **Existing evidence:** T-107/2375 duration-present control; T-108/2377 missing-duration control; T-110/2383 and T-112/2385 missing-availability controls; T-275 Executions 2588/2589 PARTIAL exposed unresolved alias duplication; final Execution 2590 PASS 13/13 after final-stage Guard normalization. Raw and cleanup evidence are in `backups/bale_crm_2_t275_*`.
- **Exact gap:** Closed for the tested combined request: selected service duration is answered; missing Availability on that same record remains canonical unresolved; unrelated service availability does not leak. Other schema/domain combinations remain sample-bounded.
- **Next action:** Completed. Final-stage Guard canonicalization now maps `availability` to `service_availability` for service-only requests after all Guard branches and deduplicates aliases; the same fixture passed 13/13 at Execution 2590.
- **Definition of Done:** For each planned combination, assert the recorded duration exactly when present; leave missing duration unresolved; distinguish service duration, open/available status, and booking capability; never claim a booking or real-time guarantee; error never becomes a valid empty/no-match; status/disclosure/Guard and source attribution match the fixture; cleanup parity passes.
- **Dependencies:** R-274 is the immediately preceding acceptance probe for gate 10; T-266 and T-259 are existing regression controls, not tasks to repeat unchanged.
- **Risk / limitation:** Synthetic records cannot prove operational capacity or actual booking integration.

### R-276 — Error-versus-empty matrix across in-scope lookup callers

- **Task ID:** R-276
- **Title:** Expand fault-injection coverage so lookup errors cannot become no-match, fabricated results, or unavailability.
- **Project goal:** Answer System gate 5; Retrieval Baseline areas B and C; success principles 2 and 3.
- **Status:** PARTIAL — isolated subworkflow probes PASS; parent caller invocation BLOCKED by configured HTTP gateway side-effect risk
- **Existing evidence:** T-084, T-117/Execution 2396, T-257/Execution 2569, T-258/T-259 (Executions 2570/2572), and T-276 / Executions 2596–2601 (13/13 isolated Product/Service success, valid-empty and error-shaped payload assertions).
- **Exact gap:** The 2026-10-16 read-only capability audit (`backups/bale_crm_2_t276_parent_caller_mock_capability_audit_2026-10-16.json`) confirms all four parent callers are classified under `nodesSkipped`; current `test_workflow` has no per-node mock override and the Execute Sub-workflow node schema has no mock-output option. Existing synthetic harness has no callers or external-I/O nodes. Native transport/socket exceptions remain untested.
- **Next action:** No further runtime attempt is safe under current scope. Preserve the six isolated subflow cases as scoped evidence and keep R-276 PARTIAL until supported child-call pinning/mocking or separate authorization for a test harness is available.
- **Definition of Done:** A caller-by-case table records actual input/status/output. For every tested error, assert no fabricated record/price, no false empty/no-match and no unsupported unavailability claim; preserve unresolved intent and review-required state where required. Valid empty stays distinct from error. Save raw node inputs/outputs and prove cleanup parity.
- **Dependencies:** Existing T-257 and T-259 outcomes are regression controls; R-280 helps describe source-coverage boundaries but does not block caller fault injection.
- **Risk / limitation:** Do not convert CRM-history or technical_specs cases into base scope; mark them DEFERRED/OUT_OF_SCOPE.

### R-277 — Mixed-domain partial/error permutations

- **Task ID:** R-277
- **Title:** Preserve every successful sub-answer while independently exposing failed or empty domains.
- **Project goal:** Answer System gates 3 and 6; success principles 1, 3, 4, 7.
- **Status:** PASS (scoped, 35/35 across Executions 2602–2604; cleanup parity verified)
- **Existing evidence:** T-269 / Execution 2582 covers workspace success + course_session error. T-277 adds reverse ordering: Execution 2602 workspace error + course success (12/12), Execution 2603 valid-empty + course success (11/11), Execution 2604 partial/truncated + course success (12/12). Raw artifacts: `backups/bale_crm_2_t277_execution2602_precleanup_2026-10-15.json`, `...2603...`, `...2604_precleanup...`, `...2604_postcleanup...`.
- **Exact gap:** Closed for these three reverse mixed-domain permutations on the fixed workspace/course_session fixture. Broader domain-ordering/field combinations remain sample-bounded.
- **Next action:** Completed without replaying accepted tests. Independent assertions confirmed error/empty/partial distinction, successful course facts and attribution, no fabricated workspace values, appropriate partial/review-required output, and exact cleanup parity.
- **Definition of Done:** Every explicit request part is exactly covered once or explicitly unresolved; each successful field is attributed to the correct domain/record/field; failed fields remain unresolved; no cross-domain leakage or false global success/no-match; top-level status and Guard reflect the least-complete required branch; no invented values; cleanup parity passes.
- **Dependencies:** R-274/R-275 establish field-level semantics. R-276 may contribute error fixtures but is not a reason to duplicate accepted T-269/T-272 cases.
- **Risk / limitation:** Passing permutations are bounded to recorded configured domains; not all possible task combinations.

### R-278 — Additional configured-domain genericity

- **Task ID:** R-278
- **Title:** Verify field mapping, aliases, units, and relations remain driven by configuration outside product/service-specific assumptions.
- **Project goal:** Answer System gate 12; Retrieval Baseline area D; success principles 2, 4, 7.
- **Status:** BLOCKED — no existing non-Product/Service retrieval/index adapter is available; T-256 covers terminal Enforcer mapping only
- **Existing evidence:** T-256 / Execution 2568 proves `POLICY_CATALOG_NAME`→`Name=Policy Z1` in the synthetic terminal `Enforce Configured Relation Filters` path only. Read-only adapter inventory: `backups/bale_crm_2_t278_domain_adapter_inventory_2026-10-15.json`.
- **Exact gap:** `policy_catalog` and `asset_catalog` exist only in the synthetic T-256 fixture (`retrieval.mode=synthetic_search`, empty `indexer_configs`). The main graph has no additional-domain caller; the available Product Indexer accepts only Product/Service, and workflow search found no extra-domain adapter. End-to-end proof would require new adapter/architecture, outside this phase.
- **Next action:** Wait for an existing authorized adapter to become available. Do not create one or broaden Product Indexer. Continue with R-282.
- **Definition of Done:** Query-to-domain ownership correct; only configured fields/aliases and relation targets emitted; values/units/source IDs preserved; unsupported filters removed; no product/service-specific prompt keys or wording leaked; negative unsupported-domain control fails closed; cleanup parity passes.
- **Dependencies:** Use accepted Enforcer tests T-250–T-256 and answer-layer tests T-264–T-271 as controls; new fixture/schema selection must be verified before execution.
- **Risk / limitation:** Generic contracts do not automatically prove every adapter or external data source is connected.

### R-279 — Controlled context reduction with true token measurement

- **Task ID:** R-279
- **Title:** Demonstrate lower provider-reported input-token use without a response-quality regression.
- **Project goal:** Answer System gate 13; Retrieval Baseline area E; success principles 8 and 9.
- **Status:** PASS (controlled fixed-input pair; Executions 2614/2615; both quality ledgers 10/10; cleanup parity verified)
- **Existing evidence:** T-268/Execution 2581 failed its end-to-end size criterion (writer context 9540→9794 chars; reported prompt tokens 4255→4304); Task Generator and Query Builder character-proxy reductions in Retrieval Baseline; T-2191/T-2200 context gating and T-2197/T-2212 follow-up behavior.
- **Exact gap:** Closed for the fixed four-part synthetic request. Using identical pinned `Build Response Planning Context` and `Response Strategy Agent` outputs, Baseline Execution 2614 used 4,419 provider prompt tokens and Candidate D Execution 2615 used 3,830: 589 fewer (13.3288%). The Builder code was the only node definition changed between the pair. Both answer-quality ledgers passed 10/10; the one incorrect `request.tasks` assertion was corrected against raw Candidate D output without rerunning.
- **Next action:** Completed for the fixed four-part case. Evidence: `backups/bale_crm_2_t279_controlled_baseline_execution2614_precleanup_2026-10-15.json`, `backups/bale_crm_2_t279_controlled_candidateD_execution2615_precleanup_2026-10-15.json`, and `backups/bale_crm_2_t279_controlled_execution2614_2615_postcleanup_2026-10-15.json`. Future prompt shapes remain sample-bounded; Candidate A/B/C remain sub-threshold diagnostics.
- **Definition of Done:** At least 10% fewer provider-reported input tokens on a like-for-like comparison; no loss in requested-part coverage, evidence attribution, uncertainty/unresolved handling, language/style, answer status, or Guard checks; record prompt/context bytes and token usage on both sides; if token usage cannot be obtained, set BLOCKED for measurement instead of using character count as a substitute; rollback if quality fails; cleanup parity passes.
- **Dependencies:** Provider token usage must be readable; accepted fixed scenario and exact before snapshot required.
- **Risk / limitation:** Character count is not token count; upstream LLM variability can invalidate an uncontrolled one-pair comparison.

### R-280 — Full Service source/index reconciliation for a single snapshot

- **Task ID:** R-280
- **Title:** Reconcile Service source rows against indexed points and relevant key fields.
- **Project goal:** Retrieval Baseline area A; supporting Answer System gate 2.
- **Status:** PASS (scoped historical paired snapshot; Execution 2102; 11/11; artifact saved)
- **Existing evidence:** Service snapshot was reported as 50 source rows / 50 Qdrant points, `Service_ID` 2001–2050, with no mismatch across 11 key fields; Product IDs 1001–1020 have already passed their read-back.
- **Exact gap:** Closed for the paired 2026-10-10 read. Source and index each have 50 unique Service_IDs 2001–2050, zero missing/extra/duplicate IDs, point.id/payload ID parity, and zero mismatch across 550 key-field comparisons. Freshness after that historical read remains unverified.
- **Next action:** Completed using the raw source rows and Qdrant audit payloads from historical Execution 2102. The raw paired dataset and independent ledger are saved at `backups/bale_crm_2_t280_service_source_index_audit_execution2102_2026-10-15.json`. Do not run index mode or mutate source/index records.
- **Definition of Done:** Unique Service_ID sets compared; source count, point count, missing IDs, extra IDs, duplicate IDs, and mismatches for each selected key field are listed; exact equality asserted only if sets and fields agree; snapshot timestamp/boundary and read paths recorded; cleanup/no-write constraint proven.
- **Dependencies:** Read access to service source and Qdrant payloads. Reuse product ID coverage evidence; do not replay the 20 product IDs without contradictory evidence.
- **Risk / limitation:** This proves a bounded snapshot, not perpetual index freshness.

### R-281 — Broaden unfiltered semantic retrieval

- **Task ID:** R-281
- **Title:** Extend semantic ranking validation with diverse, grounded product and service requests.
- **Project goal:** Retrieval Baseline area B; supporting Answer System gate 1/2.
- **Status:** PASS (declared semantic baseline sample; specificity limits are recorded)
- **Existing evidence:** Product T-2168–T-2171; Service T-2172/T-2174/T-2175; live supplemental executions 2616/2625/2626/2627 meet target-rank/top-10 coverage. Full evidence: `backups/bale_crm_2_t281_t282_live_search_suite_executions2616_2627_2026-10-15.json`.
- **Scope limitation:** Top-10 precision is limited for narrow unfiltered requests because adjacent categories and the same service for other vehicles appear below the correct target. Universal semantic quality is not claimed.
- **Next action:** Closed for the declared baseline sample. Do not replay these cases unchanged; if the next phase requires a stricter no-filter precision target, define a separate benchmark with more ground-truth targets.
- **Definition of Done:** For each single-target query, target appears in top 3; for broad requests with at most 10 expected IDs, all expected IDs appear in top 10; record precision/recall against stated ground truth and all notable irrelevant hits; distinguish ranking defects from source/index defects; no data/config writes; snapshot parity/safety checks preserved.
- **Dependencies:** R-280 can confirm the service ground-truth snapshot; it does not justify repeating the existing accepted queries.
- **Risk / limitation:** Ranking results are measured on the chosen sample and should not be represented as exhaustive semantic truth.

### R-282 — Expand exact structured-filter matrix

- **Task ID:** R-282
- **Title:** Establish strict filter handling across Product and Service without silently softening constraints.
- **Project goal:** Retrieval Baseline area C and D; Answer System gate 12; success principles 2 and 4.
- **Status:** PASS for the scoped baseline matrix — pinned matrix 52/52 plus live Product/Service exact matching, numeric price range, and no-match controls
- **Existing evidence:** Pinned executions 2606–2613, 52/52; live executions 2617–2624 validate Product brand, car+category, car+numeric price range, Service car, car+category, car+specification, and genuine no-match in both collections. Aggregate audit: `backups/bale_crm_2_t281_t282_live_search_suite_executions2616_2627_2026-10-15.json`.
- **Exact gap:** Closed for the six required representative filter types and live no-match baseline; exhaustive aliases, field combinations and other domains are not claimed, and source/index freshness remains separate under R-280.
- **Next action:** Complete for the declared baseline matrix. Do not replay these same cases unchanged; extend only if a new alias/constraint is required by an explicit acceptance criterion.
- **Definition of Done:** Every emitted result satisfies all explicit supported filter constraints; no filter is relaxed to fetch a result; unsupported keys are removed and recorded; valid configured filters survive canonicalization; exact no-match stays empty rather than semantically broadening; expected IDs and all actual IDs are compared; no source/index writes; cleanup parity passes.
- **Dependencies:** Reuse T-250–T-256 as regression controls, not fresh proof; use source/index ground truth from R-280 where relevant.
- **Risk / limitation:** Only source-supported/configured filter fields can be asserted.

### R-283 — Evidence-based acceptance closeout

- **Task ID:** R-283
- **Title:** Reconcile all Answer System gates, Retrieval areas, task statuses and scope limits into one readiness decision.
- **Project goal:** All 9 success principles; all 13 Answer System gates; Retrieval Baseline A–E.
- **Status:** PASS (documentation/evidence scope); amended by controlled T-279 pair and T-280 snapshot revalidation
- **Existing evidence:** `ACCEPTANCE_MATRIX_STATUS.md`, this roadmap, `TEST_INDEX.md`, `SESSION_LOG.md`, all linked execution and snapshot artifacts.
- **Exact gap:** Closed for evidence reconciliation: all 18 goal groups, nine success principles, ten task states and residual limitations are recorded in `BASE_PHASE_ACCEPTANCE_CLOSEOUT.md`. Three goal groups remain PARTIAL and R-278 remains BLOCKED; these are not silently marked PASS.
- **Next action:** Evidence reconciliation and status amendment are complete across tracker, roadmap, matrix, current state, test index and next-action handoff. Fresh live workflow state and canonical graph parity were re-read successfully; R-279 passed the controlled pair.
- **Definition of Done:** Every one of the 18 goal groups has a PASS/PARTIAL/BLOCKED/DEFERRED/OUT_OF_SCOPE status and linked evidence; every partial item has a concrete residual gap or explicit accepted limitation; every in-scope test has Test ID, Execution ID, assertion results, cleanup status, and baseline parity; CRM history remains deferred until real data exists; technical_specs and prohibited external actions remain out of scope; no workflow publication or real send is implied.
- **Dependencies:** All R-274–R-282 tasks have PASS, PARTIAL or BLOCKED status with linked evidence and explicit limits.
- **Risk / limitation:** Closeout is evidence readiness for the current base phase, not authorization to publish or send messages.

## Explicitly deferred / outside the current base phase

### ROADMAP-CRM-HISTORY — Real customer history

- **Task ID:** ROADMAP-CRM-HISTORY
- **Title:** Validate CRM-dependent answers using genuine customer history.
- **Project goal:** Answer System CRM-history/follow-up principles and CRM parts of Retrieval Baseline only when approved inputs are available.
- **Status:** DEFERRED
- **Existing evidence:** Synthetic CRM context and follow-up tests only; no acceptable proof of real purchase/service history.
- **Exact gap:** Real CRM records, permissions and an authorized validation scope are not currently part of base-phase evidence.
- **Next action:** Wait for usable real CRM history and a separate authorized test scope; do not seed synthetic history as if it were genuine.
- **Definition of Done:** Approved read-only sample of real CRM history, field/identity consistency checks, redacted evidence, task-specific follow-up tests and a separately recorded approval. No fabricated commercial validation.
- **Dependencies:** Real CRM data access and explicit scope authorization.
- **Risk / limitation:** Intentionally not a base-phase completion blocker until the prerequisite is provided.

### ROADMAP-TECH-SPECS — technical_specs domain

- **Task ID:** ROADMAP-TECH-SPECS
- **Title:** Technical specifications domain expansion.
- **Project goal:** Future domain expansion; not a current base-phase acceptance goal.
- **Status:** OUT_OF_SCOPE
- **Existing evidence:** The source design explicitly places technical_specs in future scope.
- **Exact gap:** None for the current release baseline; this is an intentional scope boundary.
- **Next action:** Do not build or test in the current phase.
- **Definition of Done:** Only reopen under a separately approved future-phase scope and acceptance matrix.
- **Dependencies:** Explicit future-phase authorization and configured data source/adapter.
- **Risk / limitation:** Must not be counted as a failed current-phase criterion.

### ROADMAP-PROD-ACTIONS — Publication, delivery and unapproved writes

- **Task ID:** ROADMAP-PROD-ACTIONS
- **Title:** Production publication, real Bale delivery, booking/payment/scheduling, or unapproved external writes.
- **Project goal:** Success principle 9 is to remain reversible and inactive until separate authorization.
- **Status:** OUT_OF_SCOPE
- **Existing evidence:** Clean draft snapshots verify inactive/unpublished, zero triggers, disabled TEMP nodes and disconnected Response Guard.
- **Exact gap:** These actions intentionally have no authorization in the current base phase.
- **Next action:** Keep the workflow inactive; do not execute these operations as part of acceptance testing.
- **Definition of Done:** No in-phase execution. Any later proposal requires a separate explicit authorization and safety review; it is not implied by passing this roadmap.
- **Dependencies:** Separate authorization and a new deployment/delivery plan.
- **Risk / limitation:** Any accidental activation, real sender run, booking/payment side effect or unapproved Sheets/CRM/Qdrant write is a stop condition, not a backlog completion.

## Goal-to-task crosswalk

| Existing goal | Current evidence status | Remaining work |
|---|---|---|
| Answer System gate 1 — simple product | PASS (scoped) | Regression only if a related shared path changes |
| Gate 2 — simple service | PASS (scoped) | R-275; Retrieval A reconciliation by R-280 |
| Gate 3 — mixed-domain coverage | PASS with sampled limitations | R-277 |
| Gate 4 — exact empty/no-match | PASS (scoped) | R-282 includes an exact-filter no-match control; don't replay T-116/T-257 unchanged without cause |
| Gate 5 — error vs empty | PASS on tested paths; caller coverage partial | R-276 |
| Gate 6 — retain valid facts under mixed statuses | PASS with sampled limitations | R-277 |
| Gate 7 — clear follow-up | PASS (narrow) | Keep prior exact examples as controls |
| Gate 8 — ambiguous follow-up | PASS (narrow) | Keep prior exact examples as controls; expand only if higher-risk gaps close |
| Gate 9 — greeting without retrieval | PASS (scoped) | Regression control if routing changes; real messaging remains out of scope |
| Gate 10 — currency, inventory, duration/availability/capability | PARTIAL; T-273 currency subcase passes | R-274, R-275 |
| Gate 11 — multipart coverage | PASS on 2/4/6/8 part and truncated examples | No redundant replay without a changed variable |
| Gate 12 — varied structures, generic configuration | PARTIAL | R-278, R-282 |
| Gate 13 — context reduction with preserved quality | PASS (controlled fixed-input comparison) | T-279 / Executions 2614–2615: provider promptTokens 4,419→3,830 (−589; −13.3288%), quality 10/10 on both runs, exact post-cleanup graph parity. |
| Retrieval A — source/index coverage | PASS at a bounded historical snapshot; later freshness unverified | T-280 Execution 2102: paired Sheet/Qdrant raw values, 50 unique IDs 2001–2050, 550 field checks, zero mismatches. Artifact `backups/bale_crm_2_t280_service_source_index_audit_execution2102_2026-10-15.json`. |
| Retrieval B — semantic ranking | PASS for declared target-rank/top-10 sample; no-filter specificity remains limited | R-281 |
| Retrieval C — exact filters | PASS within the scoped live baseline matrix; exhaustive alias/domain coverage remains open | R-282 |
| Retrieval D — config-driven relations/genericity | Representative examples pass; universal claim partial | R-278, R-282 |
| Retrieval E — context/token efficiency | PASS (controlled fixed-input comparison) | T-279 / Execution 2614 baseline vs 2615 Candidate D: identical pinned upstream outputs; only Builder code differed; 4,419→3,830 provider prompt tokens (−13.3288%); 10/10 quality assertions each; cleanup parity PASS. |

## Live checkpoint handoff

Current clean main workflow: `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `c01d0f3b-583b-4afd-86ba-aa779cdac66d`, inactive/unpublished, 72 nodes / 91 connections, TEMP disabled, original routes restored and Response Guard disconnected. T-277 PASS 35/35; T-279 controlled PASS; T-280 historical snapshot PASS. T-278 BLOCKED. R-281 and R-282 PASS within declared retrieval samples; evidence: `backups/bale_crm_2_t279_t280_revalidation_2026-10-15.json` and `backups/bale_crm_2_t281_t282_live_search_suite_executions2616_2627_2026-10-15.json`.

**Next operation:** Use `BASE_PHASE_ACCEPTANCE_CLOSEOUT.md` as the bounded readiness record. Fresh live read-back after controlled T-279 cleanup is version `c01d0f3b-583b-4afd-86ba-aa779cdac66d` (inactive/unpublished, 72 nodes / 91 connections, TEMP disabled, Response Guard disconnected). R-279/R-280 are complete within scope; re-read live state before any future safe residual test.
