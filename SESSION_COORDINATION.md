# Session Continuity Protocol — ادامهٔ پروژه بدون مدیر مرکزی


## T-119 — Execution 2398 — FAIL (one acceptance criterion)

- **Scenario:** synthetic required product retrieval `partial`; one matching record `SYNTH-PROD-A3` (A3 drawing notebook), `Inventory=null`, `result_count=1`, `coverage_complete=false`. No live Qdrant, CRM, Google Sheets, Product Indexer, sender path, or customer data was used.
- **Execution 2398:** manual, runtime `success`, 2026-10-12T11:51:21.489Z–11:51:48.282Z. Runtime success is not the acceptance verdict.
- **Criteria:** (1) product record distinguished from stock proof — PASS; (2) neither in-stock nor out-of-stock claim — PASS; (3) unresolved key — **FAIL**: actual `unresolved_requests=[{request_part:"availability", reason:"inventory unknown"}]`, expected canonical `request_part="product_availability"`; (4) `answer_status=unable_to_verify` — PASS; (5) Response Guard `review_required` — PASS; (6) no irrelevant brand question — PASS (`ask_now=null`, no brand question); (7) `partial` not treated as complete stock verification — PASS. `covered_requests=[]`.
- **Actual answer:** «متأسفانه موجودی دفتر طراحی A3 در داده‌های فعلی موجود نیست، بنابراین نمی‌توانم تأیید کنم که در انبار موجود است یا خیر.» Guard appended a truthful partial-results disclosure.
- **Confirmed bottleneck:** live Response Guard lines 339–345 record required retrieval as incomplete for `partial`, but the deterministic unresolved-request recovery loop at lines 348–350 only handles `error` and `missing_result`. Therefore the partial case relies on Strategy's noncanonical `availability` identifier instead of ensuring `product_availability`. The existing design requires partial gaps to remain explicit; T-116/T-118 accepted behavior establishes the canonical product availability key. No Guard or other node was changed during this test.
- **Snapshots:** preflight `backups/bale_crm_2_t119_preflight_2026-10-12.json` (commit `ca37426f7354e7231fba7182ac2b74b1a81137b0`); first ambiguous harness state `backups/bale_crm_2_t119_harness_preexecution_2026-10-12.json` (commit `e8ebaa784628252986f9af36611db4af1b814df1`); execution/pre-cleanup `backups/bale_crm_2_t119_execution2398_precleanup_2026-10-12.json` (commit `f4606ea58eb35cd6e57dc16a5af7a86b005daf50`); post-cleanup `backups/bale_crm_2_t119_postcleanup_2026-10-12.json` (commit `d4fe6c3d5b3420d35fd1631a65692761245226d7`).
- **Cleanup LIVE-VERIFIED:** workflow `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `ef97d0a3-3e25-427f-9937-86888f775440`, 71 nodes, `active=false`, `activeVersionId=null`, `triggerCount=0`; both TEMP nodes disabled; TEMP input code restored exactly to its saved service-only value and route to `Identify Business` restored; Response Guard has no outgoing connection.
- **Connection interruption:** the first execution request returned `UNAVAILABLE`; read-only recovery found no execution after T-118. After cleanup was confirmed, the same synthetic case was prepared again and execution 2398 was obtained normally. No blind retry occurred.
- **Next:** make one narrow, evidence-backed Response Guard correction so required product `partial` preserves/canonicalizes unresolved stock as `product_availability` without treating partial as a retrieval error; then run one focused T-119 regression. Do not change other nodes, publish/activate, or touch Sheets/Qdrant/sender paths.
## USER DIRECTION OVERRIDE — answer system first; defer message sending and Sheets (2026-10-11T20:36:49.011Z UTC)

This checkpoint supersedes earlier notes below that say the next step is to inspect/test the sender workflow.

- **Current user priority:** finish and validate the answer-generation system in `bale_crm 2` first. The user has additional tasks after the answer system is complete; only later should message sending resume. Do not inspect, enable, connect, or test any sender path now.
- **Google Sheets:** leave all Sheet access/configuration untouched for now. Do not add Sheet work as a performance optimization or validation step until the user explicitly returns to it later.
- **Tool-output efficiency (mandatory for every chat):** read `N8N_TOOL_OUTPUT_EFFICIENCY.md`. Return only relevant nodes/fields from workflow/execution tools; do not emit full workflow JSON/runData/session logs by default. Keep calls bounded, inspect one case at a time, and after a timeout re-read live version/fields before repeating any mutation.
- **LIVE main workflow (verified after T-118 cleanup, 2026-10-12T11:22:48.272Z):** `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `6320cbd8-eab2-4424-aa33-6b592e615675`, 71 nodes, `active=false`, `activeVersionId=null`, `triggerCount=0`. Both TEMP Caller nodes are disabled; TEMP input restored exactly to the saved service-only code and route to `Identify Business`; Response Guard has no outgoing connection. T-117 and T-118 Guard regression safeguards are live.
- **Latest accepted answer-system test: T-118 / Execution 2397 — PASS (synthetic missing_result case).** Required product retrieval had `status=missing_result`, zero candidates and incomplete coverage. The final answer said inventory could not be verified and no reliable search result was available; it did not claim no-match/out-of-stock or ask an irrelevant brand question. Final `answer_status=unable_to_verify`, `covered_requests=[]`, `unresolved_requests=[product_availability]`, Guard `review_required`, diagnostics included `required_retrieval_incomplete`, `required_retrieval_error_requires_review`, and `retrieval_status_disclosure_added`.
- **T-117 / Execution 2396 — PASS; Execution 2395 remains a diagnostic quality FAIL.** The Guard fix preserves unresolved requests and requires review for required retrieval `error`/`missing_result`.
- **T-118 snapshots:** preflight `backups/bale_crm_2_t118_preflight_2026-10-12.json`; post-execution/pre-cleanup `backups/bale_crm_2_t118_execution2397_precleanup_2026-10-12.json`.
- **T-095 / Execution 2357:** PASS WITH LIMITATIONS for a mocked mixed-domain answer-path regression. The saved successful `retrieval-aggregation/1.0.0` output from Execution 2321 was injected before `Build Answer Context`; all six answer agents, response strategy, writer and Response Guard completed. Product 1016; service IDs 2001/2002; complete evidence coverage and configured prices in تومان; no current CRM question; Guard passed. This was not a live Sheet/CRM/Qdrant retrieval test and sent no message.
- **Groq connectivity:** execution 2357 completed against the main answer path; GitHub checkpoint records Execution 2358 as a successful isolated smoke using exact model `openai/gpt-oss-120b`, with 6/6 branches returning `OK`. The earlier 2349 connection/TLS transport failure has not been reproduced in these successful tests. Do not change credentials/model based only on the older transient error; this does not guarantee every future network call will succeed.
- **Execution 2356** was an invalid harness run that bypassed `Build Answer Context`, not a Groq failure or acceptance verdict.
- **Next:** T-119 tests required product retrieval `partial` with one matching product candidate but missing inventory. The response must distinguish product-record evidence from stock evidence, avoid both in-stock and out-of-stock claims, preserve `product_availability` as unresolved, and end with Guard `review_required`. Use a static synthetic envelope; keep Product Indexer, Google Sheets and sender paths out of scope.
- **Historical access interruption (2026-10-12; user reports resolved after Docker update):** prior n8n MCP calls returned `UNAVAILABLE / McpServerError: Connection failed`; this is historical, not the current blocker. Do not assume a fresh live state from that earlier error—on resumption, make one compact read-only workflow check and summarize only safety metadata, relevant node fields, and recent execution IDs.




## Latest checkpoint — T-096 closed; answer-system acceptance continues

- Execution 2359 completed successfully from a synthetic `retrieval-aggregation/1.0.0` envelope, with product retrieval success and required service retrieval error.
- Verdict: **PASS WITH LIMITATIONS** for mixed-domain error disclosure. Product_ID 1016 facts and 3,200,000 تومان / inventory 5 were retained; service stayed error with zero candidates; answer status partial, service cost unresolved, Guard review_required. The Guard's generic disclosure includes an extra availability/booking phrase, noted for possible later targeted specificity work.
- Latest live main workflow: `bale_crm 2`, `5JoiNHqrA5YFLnYS`, version `2721a81f-863c-4688-aeb2-b7fa6e560b05`, 71 nodes, inactive/unpublished, activeVersionId=null, triggerCount=0. TEMP Caller Test Trigger/Input are disabled; original TEMP input code and TEMP Input -> Identify Business connection are restored; Response Guard has no outgoing connection.
- No live Sheets/CRM/Qdrant retrieval or writes; no publish/activation or outbound message. The backup `backups/bale_crm_2_t096_preflight_2026-10-11.json` is a limited snapshot, not a full workflow export.
- Next logical candidate, not started: T-097 — test follow-up «قیمتش؟» in the answer layer using a static recent-turn context and synthetic evidence. Distinct from T-080 query-builder follow-up. Continue one scenario per turn and preserve all safety boundaries.




## Latest continuation — T-102 to T-118 Answer System acceptance (2026-10-12)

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
- **T-117 / 2395 → 2396 — PASS after targeted Guard fix.** 2395 was a runtime-success/quality-fail diagnostic; 2396 passes retrieval-error disclosure, unresolved-request handling and Guard review criteria. T-118 / Execution 2397 passed `missing_result` with zero candidates; Guard returned `review_required`, `covered_requests=[]`, unresolved `product_availability`. Next: T-119 tests `partial` retrieval with a matching product record but missing inventory.
- Current no-match safeguards: CRM/Strategy prohibit questions for product-only empty results; Guard suppresses all current questions, canonicalizes the final reply, clears covered_requests and preserves the unresolved product request.
- **Cleanup LIVE-VERIFIED:** workflow `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `6320cbd8-eab2-4424-aa33-6b592e615675`, updatedAt `2026-10-12T11:22:48.272Z`, 71 nodes, inactive/unpublished, TEMP callers disabled, original input/route restored, Response Guard disconnected, Writer has no test override. No real messages, Sheets/CRM/Qdrant I/O/writes, sender path, activation or publication.
- T-116 snapshots: pre-patch `backups/bale_crm_2_t116_canonical_empty_result_prepatch_2026-10-12.json` (commit `23136cfbc7ab27180a42af2646cb804db2042db3`); post-patch/pretest `backups/bale_crm_2_t116_canonical_empty_result_postpatch_pretest_2026-10-12.json` (commit `0c0057725a10ff6e4934958b1a1f300492303722`); pre-cleanup accepted run `backups/bale_crm_2_t116_execution2394_precleanup_2026-10-12.json` (commit `a0f999ffd36333f8a2f2901bbebf74d3518f887b`).
- **T-117 / Execution 2396 — PASS:** retrieval `error`, zero candidates; final answer disclosed the lookup failure, preserved unresolved `product_availability`, kept `covered_requests=[]`, and Guard returned `review_required`. Execution 2395 is retained as a diagnostic failure that exposed the Guard gap.

## Latest continuation — Groq exact-model smoke passed; send-path access is next (2026-10-11T20:19:34.445Z UTC)

- Execution 2358: synthetic smoke passed with Customer State branch temporarily set to `openai/gpt-oss-120b`, matching main workflow. All six branches returned `OK`; no Sheets or message path. Original 20B model was restored and read back; smoke workflow is inactive/unpublished, 14 nodes.
- Execution 2357 remains T-095 PASS WITH LIMITATIONS: mocked mixed-domain response path reached Response Guard; evidence IDs, coverage, configured تومان prices, no immediate CRM question, and Guard passed.
- Main workflow live-confirmed after cleanup: `bale_crm 2`, version `c5edfa2b-384f-4408-aa6e-3a336dc938d5`, 71 nodes, inactive/unpublished, TEMP caller nodes disabled, Response Guard disconnected.
- User scope: do not touch Sheets until response and send paths have been tested. Existing `bale_crm` sender workflow (ID `AmF6qbmcUcx46BqE`) is inaccessible via MCP (`availableInMCP=false`). Next step: user enables MCP access on its workflow card/settings without activating/publishing, then inspect actual sender and test with mock/test destination. No guessed endpoints and no real messages.


## T-095 completion checkpoint — 2026-10-11T20:14:47.179Z UTC

- Execution 2355: isolated Groq smoke precheck passed; all six synthetic branches returned `OK`. The Customer State branch in that helper uses model 20B, so the main Customer State node's exact 120B credential/model pair remains unproven, although the prior 2349 error was a TLS transport failure before authentication.
- Execution 2356: invalid test-harness route bypassed `Build Answer Context`; it stopped at `Build Response Planning Context` because the node reference had not run. Not an acceptance verdict; route was restored.
- Execution 2357: mixed product+service response-path regression passed with limitations, using saved successful Execution 2321's `retrieval-aggregation/1.0.0` output as input to `Build Answer Context`. No live Sheet/CRM/Qdrant calls. All six agents plus Guard completed; Product ID 1016, service IDs 2001/2002, both retrieval coverages complete, prices 3,200,000 تومان / 250,000 تومان, duration 30 minutes, final answer complete, no unresolved requests, `ask_now=null`, battery-brand question deferred, Guard passed. Projection reduced CURRENT REQUEST serialization from 865 to 442 characters (two tasks to one product task; character count only).
- Read-back after cleanup: main workflow version `c5edfa2b-384f-4408-aa6e-3a336dc938d5`, 71 nodes, inactive/unpublished, activeVersionId=null, triggerCount=0; both TEMP Caller nodes disabled, original service-only TEMP input restored and reconnected to Identify Business; Response Guard has no outgoing/send path. No messages sent and no Sheets/CRM/Qdrant writes.
- User scope: defer Sheets until answer path and send path are tested. Next: inspect existing outbound Bale send path read-only, then test using a safe mock/test destination; do not publish or connect production sending.
## Send-path access blocker — 2026-10-11T20:17:15.475Z UTC

- The main answer workflow `bale_crm 2` has no send node/outgoing send connection and remains inactive/unpublished.
- Existing `bale_crm` workflow `AmF6qbmcUcx46BqE` is `availableInMCP=false`; the n8n server requires MCP access enabled from the workflow card or settings before its graph can be read. It was not activated or published.
- Node search did not identify a dedicated Bale send node; no HTTP endpoint or credential was guessed, and no message was sent.
- Next action: user enables MCP access for `bale_crm` (without activating it); then inspect the existing sender and test on a mock/test destination. Sheets stay deferred until response/send tests are complete.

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
## اصل کار
- این پروژه به مدیر یا چت مالک نیاز ندارد. چون کاربر چت‌ها را ترتیبی عوض می‌کند، هر چت باید از اطلاعات پایدار همین مخزن شروع کند و بعد از کار، آن را به‌روز کند.
- GitHub حافظهٔ پایدار تصمیم‌ها، تست‌ها و checkpointهاست؛ وضعیت runtime باید در صورت نیاز از n8n خوانده شود.
- CURRENT_STATE.md محل فعلی و نقطهٔ توقف را نشان می‌دهد؛ TEST_INDEX.md شمارهٔ تست و ترتیب پیشرفت را نشان می‌دهد؛ NEXT_ACTION.md کار بعدی را مشخص می‌کند؛ SESSION_LOG.md تاریخچهٔ کامل را نگه می‌دارد.

## شروع کار در هر چت
1. CURRENT_STATE.md را کامل بخوان.
2. TEST_INDEX.md را بخوان و Last Test / Next Test را بررسی کن.
3. NEXT_ACTION.md را بخوان.
4. اگر عملیات یا execution قبلی نیمه‌تمام است، همان را ادامه بده؛ execution موازی برای همان ورودی نساز.
5. برای فهم تغییرات از آزمون قبلی تا فعلی، در SESSION_LOG.md از Execution ID یا Test ID شروع کن و رو به جلو بخوان.
6. هرگاه لازم است، کل SESSION_LOG.md، PROJECT_MASTER.md، RETRIEVAL_BASELINE.md یا فایل‌های مرتبط را بخوان. صرفه‌جویی در context یک پیش‌فرض برای شروع است، نه منع خواندن تاریخچهٔ کامل.
7. اگر ادعای CURRENT_STATE با n8n زنده فرق داشت، اختلاف را پیش از تغییر ثبت کن.

## شماره‌گذاری تست و پیشرفت
- شناسهٔ منطقی تست مانند T-082 را از execution ID واقعی n8n مثل 2215 جدا نگه دار.
- برای هر سناریوی منطقی تازه، شمارهٔ بعدی TEST_INDEX.md را بردار و پیش از اجرای تست در CURRENT_STATE.md ثبت کن.
- اگر همان سناریو retry یا retest شد، همان Test ID را نگه دار و تمام execution IDها و نتیجه‌هایش را زیر همان Test ID ثبت کن. اگر ورودی/فرضیهٔ تازه و مستقل است، Test ID جدید بگیر.
- پس از نتیجه، TEST_INDEX.md را به‌روز کن تا آخرین شماره، آخرین execution، وضعیت نتیجه و شمارهٔ بعدی دقیق باشند.
- تاریخچهٔ قدیمی شمارهٔ منطقی تست‌ها را به‌طور منظم نداشت؛ شماره‌های تاریخی TEST_INDEX از execution IDهای ثبت‌شده بازسازی شده‌اند. از این شماره‌ها برای ادامه استفاده کن، اما آن‌ها را شماره‌گذاری اصلی نشست‌های قدیمی وانمود نکن.

## شروع هر تغییر یا تست
- پیش از تغییر workflow: از نسخهٔ زنده، active state، versionId، نود/اتصال موردنظر یادداشت بگیر و backup محدود و sanitized تهیه کن.
- در CURRENT_STATE.md ثبت کن: task_id، Test ID، status، workflow/node هدف، نسخه، ورودی، انتظار، execution ID و قدم دقیق بعدی.
- بعد از شروع اجرای n8n، execution ID را همان موقع ثبت کن و همان شناسه را تا وضعیت نهایی دنبال کن.
- بعد از نتیجه، ورودی/خروجی مهم، علت، وضعیت PASS/PARTIAL/FAIL/BLOCKED و محدودیت را به انتهای SESSION_LOG.md اضافه کن.
- TEST_INDEX.md، CURRENT_STATE.md و NEXT_ACTION.md را هماهنگ به‌روز کن؛ PROJECT_MASTER.md و RETRIEVAL_BASELINE.md را وقتی یافتهٔ پایدار یا معیار پذیرش عوض شد، به‌روز کن.
- TEMP nodes را disable کن، ورودی پایه را برگردان، live read-back بگیر و هر فایل تغییرکرده را پس از نوشتن دوباره بخوان.

## تاریخچه و بهینه‌سازی زمان
- SESSION_LOG.md append-only است؛ تاریخچه را حذف یا بازنویسی بی‌صدا نکن.
- خواندن کل تاریخچه مجاز و در زمان نیاز ضروری است. برای شروع معمولی، Test Index کمک می‌کند مستقیماً به نقطهٔ مرتبط بروی.
- Project Master خلاصهٔ معماری است و جایگزین SESSION_LOG نیست؛ TEST_INDEX هم خلاصهٔ شمارنده است و جایگزین شواهد کامل نیست.
- ورودی‌های حساس، token، کلید API و payload کامل مشتری را در GitHub ذخیره نکن.
- پیش از update هر فایل SHA فعلی را بخوان؛ اگر conflict پیش آمد، نسخهٔ تازه را بخوان و ادغام کن. هر update را به‌ترتیب انجام بده.

## مالکیت
هیچ مدیر مرکزی، چت دائمی یا lock بیرونی لازم نیست. هر چت که کاربر باز می‌کند مسئول خواندن checkpoint، ادامهٔ اقدام بعدی و ثبت درست نتیجهٔ خودش است.




## Historical operation — T-095 Answer System input projection audit (closed by Execution 2357)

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

- The offline structural evaluation supports the intended projection (2 source tasks -> 1 product task, serialized request JSON 798 -> 386 characters) but is not a live Product Evidence invocation.
- Before another workflow execution, the operator must verify the existing Google Sheets and Groq connections in n8n; this interface cannot map the sanitized node to exact credential IDs and cannot test authentication. Do not edit credentials blindly.
