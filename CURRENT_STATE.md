# CURRENT STATE — n8n CRM

## USER DIRECTION OVERRIDE — answer system first; defer message sending and Sheets (2026-10-11T20:36:49.011Z UTC)

This checkpoint supersedes earlier notes below that say the next step is to inspect/test the sender workflow.

- **Current user priority:** finish and validate the answer-generation system in `bale_crm 2` first. The user has additional tasks after the answer system is complete; only later should message sending resume. Do not inspect, enable, connect, or test any sender path now.
- **Google Sheets:** leave all Sheet access/configuration untouched for now. Do not add Sheet work as a performance optimization or validation step until the user explicitly returns to it later.
- **LIVE main workflow:** bale_crm 2, ID 5JoiNHqrA5YFLnYS, latest post-cleanup live-verified version 9d40af33-aa4f-4835-a1ad-456bf15b98c8, updatedAt 2026-10-12T07:10:48.399Z, 71 nodes, active=false, activeVersionId=null, triggerCount=0. TEMP Caller nodes disabled; original test input and route to Identify Business restored; Response Guard disconnected. Guard now scopes availability to cited service IDs, preserves uncertainty without contradictory positive availability, and flags missing requested service duration as partial/review_required.
- **Latest answer-system test: T-111 / Execution 2384 — PASS for positive service-availability control.** When the cited oil-change service row itself had Availability=موجود, Writer stated it was available and Guard passed/complete. An unrelated service record missing Availability did not affect the answer. T-110 / Execution 2383 passed the negative control: with Availability missing on the requested service but present on an unrelated service, Guard removed the contradictory positive lead-in and preserved cannot-confirm-current-availability, with unable_to_verify / review_required and unresolved service_availability.
- **T-095 / Execution 2357:** PASS WITH LIMITATIONS for a mocked mixed-domain answer-path regression. The saved successful `retrieval-aggregation/1.0.0` output from Execution 2321 was injected before `Build Answer Context`; all six answer agents, response strategy, writer and Response Guard completed. Product 1016; service IDs 2001/2002; complete evidence coverage and configured prices in تومان; no current CRM question; Guard passed. This was not a live Sheet/CRM/Qdrant retrieval test and sent no message.
- **Groq connectivity:** execution 2357 completed against the main answer path; GitHub checkpoint records Execution 2358 as a successful isolated smoke using exact model `openai/gpt-oss-120b`, with 6/6 branches returning `OK`. The earlier 2349 connection/TLS transport failure has not been reproduced in these successful tests. Do not change credentials/model based only on the older transient error; this does not guarantee every future network call will succeed.
- **Execution 2356** was an invalid harness run that bypassed `Build Answer Context`, not a Groq failure or acceptance verdict.
- **Next:** continue the answer acceptance matrix with no-match/error cases and generic wording; next targeted case is an adversarial availability answer where the selected row lacks Availability and Writer emits an unqualified positive claim. Verify Guard removes the claim without replacing the answer with a greeting. T-111 proves a positive-availability control only for one synthetic case; Answer System is still not complete. Keep Product Indexer, Google Sheets, and sender workflows out of scope.



## T-096 result — Execution 2359 — PASS WITH LIMITATIONS (2026-10-11T20:51:39.538Z UTC)

- **Covered gap:** Answer System Design v0.5 acceptance matrix item 6, mixed product+service request with product retrieval success and required service retrieval error. T-095's fully successful mixed-domain baseline was reused as prior evidence, not rerun.
- **Execution 2359:** success; last node Response Guard. Static synthetic `retrieval-aggregation/1.0.0` envelope went directly to Build Answer Context. No live Sheets/CRM/Qdrant retrieval or writes.
- **Expected behavior observed:** Product_ID 1016 and source-backed price 3,200,000 تومان / inventory 5 were preserved. Service Evidence correctly remained `error` with zero candidates; Strategy and Writer marked the combined answer partial, retained unresolved service cost, and did not invent a service price or turn error into empty/unavailable. Guard disclosed service retrieval error, kept only evidence ID 1016, and set `review_required` for incomplete required retrieval.
- **Minor note:** Guard's generic disclosure also mentions booking/availability although the synthetic question asked only about service cost. No fabricated fact resulted; consider only in a separate targeted criterion if response specificity warrants it.
- **Cleanup LIVE-VERIFIED:** current version `2721a81f-863c-4688-aeb2-b7fa6e560b05`, updatedAt `2026-10-11T20:51:39.538Z`, 71 nodes, `active=false`, `activeVersionId=null`, `triggerCount=0`. Both TEMP Caller nodes disabled; input code restored to its original service-only message; TEMP input -> Identify Business restored; Response Guard remains disconnected from any send path. No publish/activation, message send, or business-data I/O/writes.
- Backup: `backups/bale_crm_2_t096_preflight_2026-10-11.json` (limited snapshot; not a full workflow export).
- Next test candidate, not yet run: **T-097**, follow-up «قیمتش؟» with explicit synthetic recent-turn reference. This is an answer-layer coverage gap distinct from T-080's query-builder test. Continue one controlled scenario per turn; never publish/send or touch Sheets in this phase.


## Latest continuation — T-102 to T-111 Answer System acceptance (2026-10-12)

- T-102 / 2369 — diagnostic FAIL: unpunctuated Persian battery-stock + Castrol-price request led to an unnecessary store question and false oil-inventory unresolved item.
- T-103 / 2370 — diagnostic FAIL: unnecessary battery-brand clarification after initial prompt adjustment.
- T-104 / 2371 — PASS for tested unpunctuated Persian product request after source-fact/conjunction handling; no question; Guard complete/passed.
- T-105 / 2372 — PASS WITH LIMITATION: “سلام” classified as direct_reply/casual_message; run ended at Request Validator because its main output is disconnected. No planner, retrieval, writer, or sender ran.
- T-106 / 2373 — diagnostic FAIL: optional brand/package questions. T-106 / 2374 — PASS under the live Factual-Query rule; asked battery inventory and Castrol price only, no clarification, Guard complete/passed.
- T-107 / 2375 — PASS: selected service 6101 for cost and duration; ignored unrelated service 6102 with missing duration; returned 270,000 تومان and 25 minutes.
- T-108 / 2376 — diagnostic FAIL: missing requested service duration was disclosed, but Guard marked complete. T-108 / 2377 — PASS after scoped duration Guard correction; partial/review_required and unresolved service_duration.
- T-109 / 2378 — PASS: service availability question without booking intent; cited record itself had Availability=موجود; no date/time question; Guard complete/passed.
- T-110 / 2380 — diagnostic Guard error; T-110 / 2381 — diagnostic bad fallback (“سلام، در خدمتم”) despite missing-availability disclosure; T-110 / 2382 — diagnostic contradictory positive lead-in remained. These are not accepted passes.
- T-110 / 2383 — PASS for safe missing-availability handling. Requested oil-change service 6401 lacked Availability; unrelated service 6402 had Availability=موجود. Guard removed the contradictory positive lead-in and retained that the source field is missing and availability cannot be confirmed. answer_status=unable_to_verify, unresolved service_availability, guard review_required; no fallback greeting or inferred availability.
- T-111 / 2384 — PASS positive control. Cited service 6501 had Availability=موجود while unrelated service 6502 lacked Availability. Writer stated the requested service was available; Guard preserved it as complete/passed, no unresolved request and no booking-date question.
- Current Guard protections: cited-service-ID scoping for availability, uncertainty handling that removes a contradictory unsupported positive lead-in while preserving a truthful limitation, scoped duration completeness checks, and request-clause splitting for punctuation/conjunctions.
- Cleanup LIVE-VERIFIED: workflow bale_crm 2 / 5JoiNHqrA5YFLnYS, version 9d40af33-aa4f-4835-a1ad-456bf15b98c8, updatedAt 2026-10-12T07:10:48.399Z, 71 nodes, inactive/unpublished, activeVersionId=null, triggerCount=0. TEMP Caller nodes disabled; original input/route to Identify Business restored; Response Guard has no outgoing connection. No real messages, Sheets/CRM/Qdrant I/O/writes, sender workflow, publication or activation.
- Snapshots include backups/bale_crm_2_t110_selected_service_availability_guard_regression_2026-10-12.json; backups/bale_crm_2_t110_uncertainty_guard_regression_preflight_2026-10-12.json; backups/bale_crm_2_t110_no_contradictory_availability_claim_prepatch_2026-10-12.json; backups/bale_crm_2_t110_final_uncertainty_rerun_preflight_2026-10-12.json; backups/bale_crm_2_t111_positive_availability_control_preflight_2026-10-12.json. All are targeted snapshots, not full workflow exports.
- Next: adversarial availability Guard case — source row missing Availability, synthetic Writer positive claim with no uncertainty; verify unsupported claim is removed, a useful truthful limitation remains, and Guard marks review_required. Then revisit remaining empty/error/missing_result matrix. Answer System remains incomplete; Product Indexer, Google Sheets and sender paths remain out of scope.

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
