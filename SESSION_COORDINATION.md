# Session Continuity Protocol — ادامهٔ پروژه بدون مدیر مرکزی

## USER DIRECTION OVERRIDE — answer system first; defer message sending and Sheets (2026-10-11T20:36:49.011Z UTC)

This checkpoint supersedes earlier notes below that say the next step is to inspect/test the sender workflow.

- **Current user priority:** finish and validate the answer-generation system in `bale_crm 2` first. The user has additional tasks after the answer system is complete; only later should message sending resume. Do not inspect, enable, connect, or test any sender path now.
- **Google Sheets:** leave all Sheet access/configuration untouched for now. Do not add Sheet work as a performance optimization or validation step until the user explicitly returns to it later.
- **LIVE main workflow:** bale_crm 2, ID 5JoiNHqrA5YFLnYS, latest post-cleanup live-verified version 42b28b78-da4c-4913-9076-95da4cc1fef0, updatedAt 2026-10-12T05:47:51.770Z, 71 nodes, active=false, activeVersionId=null, triggerCount=0. Both TEMP Caller nodes are disabled, the original service-only input is restored and connected to Identify Business, and Response Guard has no outgoing connection.
- **Latest answer-system test: T-100 / Execution 2366 — PASS after a targeted Guard fix.** The synthetic multipart request covered battery price+inventory, Castrol 10W40 price, and 5W30 oil-change cost+duration. Writer covered all three sections with Product_ID 1016, Product_ID 1004, and Service_ID 2001; Guard status passed, answer_status complete, unresolved_requests empty. The Guard was corrected to scope attribute completeness checks to relevant requested records, avoiding a false missing-inventory flag on the oil record when stock was asked only for the battery.
- **T-095 / Execution 2357:** PASS WITH LIMITATIONS for a mocked mixed-domain answer-path regression. The saved successful `retrieval-aggregation/1.0.0` output from Execution 2321 was injected before `Build Answer Context`; all six answer agents, response strategy, writer and Response Guard completed. Product 1016; service IDs 2001/2002; complete evidence coverage and configured prices in تومان; no current CRM question; Guard passed. This was not a live Sheet/CRM/Qdrant retrieval test and sent no message.
- **Groq connectivity:** execution 2357 completed against the main answer path; GitHub checkpoint records Execution 2358 as a successful isolated smoke using exact model `openai/gpt-oss-120b`, with 6/6 branches returning `OK`. The earlier 2349 connection/TLS transport failure has not been reproduced in these successful tests. Do not change credentials/model based only on the older transient error; this does not guarantee every future network call will succeed.
- **Execution 2356** was an invalid harness run that bypassed `Build Answer Context`, not a Groq failure or acceptance verdict.
- **Next:** T-101 representative wording/language variation (English request over synthetic product evidence), then review any failures and broaden the test matrix. T-098 and T-099 passed with limitations; T-100 now passes for the tested multipart case after the Guard fix. Remaining gaps include broader wording coverage and the fact greeting-only was tested only after Build Answer Context, not through the upstream retrieval planner. Answer System is not declared complete yet. Product Indexer, Google Sheets, and sender paths remain out of scope.




## Latest checkpoint — T-096 closed; answer-system acceptance continues

- Execution 2359 completed successfully from a synthetic `retrieval-aggregation/1.0.0` envelope, with product retrieval success and required service retrieval error.
- Verdict: **PASS WITH LIMITATIONS** for mixed-domain error disclosure. Product_ID 1016 facts and 3,200,000 تومان / inventory 5 were retained; service stayed error with zero candidates; answer status partial, service cost unresolved, Guard review_required. The Guard's generic disclosure includes an extra availability/booking phrase, noted for possible later targeted specificity work.
- Latest live main workflow: `bale_crm 2`, `5JoiNHqrA5YFLnYS`, version `2721a81f-863c-4688-aeb2-b7fa6e560b05`, 71 nodes, inactive/unpublished, activeVersionId=null, triggerCount=0. TEMP Caller Test Trigger/Input are disabled; original TEMP input code and TEMP Input -> Identify Business connection are restored; Response Guard has no outgoing connection.
- No live Sheets/CRM/Qdrant retrieval or writes; no publish/activation or outbound message. The backup `backups/bale_crm_2_t096_preflight_2026-10-11.json` is a limited snapshot, not a full workflow export.
- Next logical candidate, not started: T-097 — test follow-up «قیمتش؟» in the answer layer using a static recent-turn context and synthetic evidence. Distinct from T-080 query-builder follow-up. Continue one scenario per turn and preserve all safety boundaries.




## Latest continuation — T-098 to T-100 Answer System acceptance (2026-10-12)

- **T-098 / Execution 2362 — PASS WITH LIMITATIONS (synthetic ambiguous follow-up).** The message was “قیمتش؟” with two possible prior references: a 55Ah battery (Product_ID 1016, 3,200,000 تومان) and Castrol 10W40 oil (Product_ID 1004, 999,999 تومان). CRM Question Prioritizer and Strategy correctly asked which of the two the customer meant; no product was arbitrarily selected; Guard passed with status clarification_required and evidence IDs 1016/1004. Writer also showed both source-backed prices before asking for clarification, which is grounded but less conservative than asking first. This does not prove all ambiguous follow-ups or live CRM history.
- **T-099 / Execution 2363 — PASS WITH LIMITATIONS (synthetic greeting-only answer path).** Input “سلام”, requested_domains empty and all domain statuses not_requested. Product and Service Evidence branches skipped; Customer State classified greeting, CRM Question Prioritizer returned ask_now=null, Writer replied “سلام، در خدمتم.” and Guard passed / complete with no evidence or unresolved request. This started at Build Answer Context, so it does not prove the upstream planner avoids every live retrieval call for greetings.
- **T-100 diagnostic Execution 2364 — Guard false positive identified.** The answer accurately covered battery price+stock, Castrol oil price, and 5W30 service cost+duration, but Guard marked partial because it required Inventory on the unrelated oil row. Execution 2365 showed the first scope-aware patch still split clauses incorrectly because the Persian semicolon “؛” was omitted. Neither 2364 nor 2365 is an accepted PASS.
- **T-100 / Execution 2366 — PASS (accepted rerun).** After restoring the exact Guard snapshot and adding Persian semicolon handling, the same three-part request returned: battery 55Ah at 3,200,000 تومان, 5 in stock; Castrol 10W40 at 999,999 تومان; 5W30 oil-change service at 250,000 تومان and 30 minutes. Strategy covered all three request parts and selected Product_IDs 1016/1004 plus Service_ID 2001. Guard status passed, answer_status complete, unresolved_requests empty. The synthetic input came directly into Build Answer Context; no live upstream retrieval was invoked.
- **Targeted Guard correction:** price, inventory, and booking missing-field checks now scope to rows linked to the corresponding request clause or selected/evidenced records instead of blindly checking every row in the domain. Node-config validation passed and T-100/2366 runtime confirmed the result. This patch is limited by current clause splitting; broad punctuation/wording variation still needs acceptance tests.
- **Cleanup LIVE-VERIFIED:** workflow bale_crm 2 / 5JoiNHqrA5YFLnYS, version 42b28b78-da4c-4913-9076-95da4cc1fef0, updatedAt 2026-10-12T05:47:51.770Z, 71 nodes, inactive/unpublished, activeVersionId=null, triggerCount=0. Both TEMP Caller nodes disabled, original TEMP input code restored and original route to Identify Business restored. Response Guard has no outgoing connection. Only the pre-existing disconnected Edit Fields warning remains. No publish/activation, sender test, real message, Sheet/CRM/Qdrant I/O or writes.
- **Backups:** T-098 snapshot: backups/bale_crm_2_t098_pre_ambiguity_2026-10-12.json; T-099 snapshot: backups/bale_crm_2_t099_pre_greeting_2026-10-12.json; T-100 snapshots: backups/bale_crm_2_t100_multipart_preflight_2026-10-12.json, backups/bale_crm_2_t100_pre_inventory_scope_guard_2026-10-12.json, backups/bale_crm_2_t100_guard_scope_rerun_preflight_2026-10-12.json, backups/bale_crm_2_t100_persian_clause_fix_rerun_2026-10-12.json. These are targeted snapshots, not full workflow exports.
- **Next:** T-101 representative wording/language variation; the Answer System remains incomplete. Keep Product Indexer, Google Sheets and sender workflows out of scope.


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
