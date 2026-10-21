# ممیزی فقط‌خواندنی گراف‌های n8n — فازهای 1/2/4

**زمان بازبینی:** 2026-10-20  
**نوع کار:** خواندن metadata، node inventory و connection graph؛ هیچ workflow اجرا یا ویرایش نشده است.  
**محدودیت:** این سند نتیجهٔ بازخوانی ساختار است، نه تست رفتاری end-to-end یا تضمین اینکه همهٔ امکانات ارائه‌دهنده/دیتابیس کشف شده‌اند.

## 1. وضعیت زندهٔ workflowهای بررسی‌شده

| Workflow | ID | Draft version | Active | Active version | Nodes | گزارش |
|---|---|---|---|---|---:|---|
| bale_crm 2 | 5JoiNHqrA5YFLnYS | c1c3005f-04cf-4aa6-9300-ceb612318b74 | false | null | 72 | پاسخ‌سازی و Guard؛ مسیر write/send کامل در گراف قابل مشاهده نیست |
| n8n crm phase 2 | z1ucdEDelWvLXR70 | ed260c89-1dfc-42c9-a27c-17d905baad4b | false | null | 20 | تحلیل/پیشنهاد وجود دارد؛ مسیر ذخیرهٔ تاریخچه جدا افتاده است |
| n8n crm phase 4 | 4WbjLyw6AWo229Ym | 585bf818-dff3-4b44-ac9c-1367c810912e | false | null | 148 | صف پیگیری و کنترل‌های ایمنی با DataTable وجود دارد؛ مسیر ارسال واقعی در node inventory دیده نشد |

هر سه workflow با metadata خوانده شده‌اند؛ هیچ execution انجام نشده است. غیرفعال‌بودن فعلی مانع آن نیست که بعضی Manual Test Triggerها، در صورت اجرا، به DataTable write/delete یا مدل خارجی برسند.

## 2. Phase 1 — bale_crm 2

- گراف 72 node دارد؛ دو node از نوع Google Sheets هستند: Load Business Profile و Load Customer State.
- مسیر customer state به Build Customer Context می‌رسد؛ مسیر تولید پاسخ به Response Guard ختم می‌شود.
- Response Guard در گراف فعلی outgoing connection ندارد.
- node inventory شامل Google Sheets append/update یا DataTable persistence برای ثبت هر turn/assistant response/current state نیست.
- node inventory شامل outbound sender/Telegram/Instagram/Bale/HTTP Request node نیز نیست.
- شش Execute Workflow caller به Product/Service/CRM Lookup مربوط‌اند؛ callerی به n8n crm phase 2 در این گراف دیده نشد.
- TEMP Caller Test Trigger و TEMP Caller Test Input غیرفعال‌اند. Workflow active=false، activeVersionId=null و triggerCount=0 گزارش شده است.

**نتیجه:** نسخهٔ فعلی، به‌تنهایی مسیر کامل «پاسخ‌سازی → تحویل واقعی → ثبت response و update state در Google Sheets» را در گراف نشان نمی‌دهد. این با هدف نهایی مالک برای ثبت/به‌روزرسانی داده شکاف دارد. این نتیجه دربارهٔ همین workflow و graph خوانده‌شده است؛ نباید به معنای نبود هر ذخیره‌ساز در کل n8n تعبیر شود.

## 3. Phase 2 — n8n crm phase 2

- workflow فعلی inactive، بدون active version و با 20 node است.
- مسیر اصلی تحلیل از Build Analysis Work Plan به IF LLM Analysis Enabled? می‌رود؛ مسیر LLM از Prepare Evidence Work Units به Phase 2 — Evidence Extractor Chain (JSON)، سپس Validate Evidence Extraction Output، Build Proposed Change Plan و Build Data Adapter Contract (No I/O) می‌رسد.
- Build Data Adapter Contract (No I/O) در گراف بازخوانی‌شده terminal است.
- Prepare Phase 2 History Record، IF History Record Ready? و Persist Phase 2 Analysis History (Idempotent Upsert) در connection graph به مسیر تحلیل متصل نیستند.
- یک DataTable upsert node وجود دارد، اما مسیر آن متصل نیست؛ workflow نیز در گراف main فراخوانی نشده است.
- هیچ Google Sheets node در این workflow دیده نشد.

**نتیجه:** Workflow تحلیل و بخشی از chain وجود دارند، اما از روی graph فعلی نمی‌توان ادعا کرد که تحلیل پس از ثبت دادهٔ Phase 1 trigger می‌شود یا history/state را به‌طور قابل‌اعتماد ذخیره می‌کند. این مسیر پیش از acceptance فاز 2 نیازمند اتصال/قرارداد/تست ایزوله است. از آنجایی که node upsert فعلاً در گراف وجود دارد، کل workflow را برای تست اجرا نکن؛ اول مسیرها و fixture را جدا کن.

## 4. Phase 4 — n8n crm phase 4

- workflow فعلی inactive، بدون active version و دارای 148 node است.
- در آن صف follow-up با n8n DataTable و مسیرهای insert/get/update/delete و read-back/cleanup وجود دارد.
- Schedule Trigger — Phase 4 Due Scan به Read Pending Follow-up Actions و Classify Due Actions — Dispatch Safety Gate می‌رود. یکی از خروجی‌های ایمنی به Block Due Actions — Missing Dispatch Dependencies و سپس read-back می‌رسد.
- در inventory بررسی‌شده هیچ node type/name قابل‌شناسایی برای ارسال واقعی پیام در Telegram، Instagram، Bale، HTTP Request، email یا messenger sender دیده نشد.
- 23 DataTable node وجود دارد که بعضی مسیرها queue row insert/update/delete انجام می‌دهند. حتی بدون sender واقعی، اجرای branch نامناسب ممکن است state صف را تغییر دهد.
- Workflow دارای triggerهای تست دستی و یک Schedule Trigger است، اما inactive است و در این مرحله اجرا نشده است.

**نتیجه:** ساختار durable queue و بسیاری از safety/review test branchها وجود دارد؛ ولی از node inventory فعلی، تحویل واقعی پیام پس از خرید اثبات نمی‌شود. Phase 4 را با یک اجرای کلی آزمایش نکن؛ هر branch باید با شناسه‌های مصنوعی، بررسی side effectهای DataTable و read-back/cleanup اختصاصی ارزیابی شود.

## 5. شکاف‌های اجرایی که باید به تسک تبدیل شوند

1. **DATA-004 / DATA-005 — Phase 1 persistence contract:** تعریف دقیق Conversation_Log append، Customer_State update/upsert، provenance، null/missing، idempotency، delivery status و recovery پس از شکست؛ سپس تست روی no-I/O harness.
2. **PH2-002 / PH2-003 — Phase 2:** وصل‌کردن history record فقط پس از قرارداد schema؛ تضمین after-commit trigger، version guard، idempotency و عدم overwrite نتیجهٔ جدید با تحلیل قدیمی.
3. **PH4-002 / PH4-003 — Phase 4:** تعیین purchase event → follow-up action → approved dispatch contract. تا وقتی sender مجاز/قابل تست مشخص نیست، safety gate باید fail closed بماند.
4. **CHN-001..003:** ابتدا canonical channel envelope، بعد هر adapter؛ هیچ کانال/credential واقعی با این بازبینی فعال نشده است.
5. **QA-002 / REL-001:** تست end-to-end فقط در harness ایزوله با mock delivery، mock persistence و read-back؛ در بستهٔ تحویل محدودیت‌ها/تنظیمات/rollback نوشته شود.

## 6. اقدام بعدی امن

- ابتدا برای Phase 1، قرارداد canonical داده و رفتارهای append/update/supersede نهایی شود.
- سپس یک harness مصنوعی و بدون I/O برای Conversation_Log + Customer_State + Conversation_Summary ساخته/تکمیل شود؛ موارد duplicate retry، preference conflict، summary rollover و delivery confirmed/failed/unknown پوشش داده شوند.
- این harness فقط منطق/دادهٔ مصنوعی را آزمایش کند؛ تا وقتی passهای ایزوله و read-back اثبات نشده‌اند، main workflow، Sheets زنده، Phase 2/4 DataTable path یا sender اجرا نشوند.
- پس از اعتبارسنجی قرارداد و harness، تغییرات اجرایی جداگانه برنامه‌ریزی شوند؛ هیچ workflow در این مرحله فعال یا publish نشود.

## 7. نتیجهٔ ایمنی

این یک بازبینی metadata/graph است. هیچ workflow اجرا/ویرایش/publish/unpublish نشده؛ هیچ Sheet، DataTable، CRM، Qdrant یا منبع بیرونی خوانده/نوشته نشده؛ هیچ پیام واقعی ارسال نشده است.


## 8. Related lookup and Product Indexer source path — read-only update (2026-10-20)

Additional live definition reads clarified the data path:
- CRM Lookup workflow gYngKOS3UiiGj9l2 is inactive, four nodes, no active version. Load CRM Records is configured for Bale_CRM_Test / CRM_Final; its connected path is Prepare CRM Lookup → Load CRM Records → Parse CRM Results.
- Product Lookup workflow Sos2bwKzNFh1Bnoq and Service Lookup workflow gONgzHHGqdCHDDge are inactive child graphs with HTTP POST search gateways to the product-search and service-search webhooks.
- Product Indexer HWl3w4iMas70Owsq is currently active=true, activeVersionId 38f32a65-5c5e-456c-b565-893d197fc7e6 (13 nodes); draft is 409272f2-39c5-4dca-a3a8-154cd040533f (15 nodes). The active graph contains a disabled Google Sheets node targeting Bale_CRM_Test / product; this node is not the active source path. The active graph includes Qdrant search plus a connected HTTP Qdrant1 PUT route to products/points via Product Operation Switch.
- No Product Indexer route was invoked. No indexing mode, HTTP request, Qdrant write, Google Sheets read/write, or workflow edit/activation occurred in this source audit.

**Safety observation:** Product Indexer is currently active despite the test-phase expectation that no indexing/write route be exercised. Its current activation state was read, not changed. The active PUT route must remain uninvoked; any change to activation is outside this read-only step and the existing restriction against altering Product Indexer.

**Unresolved:** the authoritative master source and field contract for products/services remain unknown. Search gateways and Qdrant demonstrate a retrieval path, not the master record lifecycle.


## 9. Safety gap in active Product Indexer mode routing — static/read-only finding

**Severity:** HIGH — fail-closed input validation gap from the current active graph and Code node text. This is a static inspection, not an endpoint execution.

- Current active version: 38f32a65-5c5e-456c-b565-893d197fc7e6; workflow active=true. Draft version 409272f2-39c5-4dca-a3a8-154cd040533f is different and has 15 nodes versus 13 in the active graph.
- In the active Default Data Loader1 code, line 4 sets mode to String(p.mode || p.operation || "index").trim().toLowerCase(). It branches to search only when mode equals search; the later code constructs operation=index for other modes. Thus a missing/unknown mode appears to fall through into the index payload rather than returning a fail-closed validation error.
- The active graph directly connects Product Search Webhook and Service Search Webhook to Default Data Loader1; the two validator nodes seen in the newer draft are absent from the active graph.
- Product Lookup and Service Lookup child definitions currently send explicit mode=search, so their normal request shape is explicit. This does not protect against malformed/manual requests to the active Webhooks.
- The active Product Operation Switch connects the index operation to HTTP Qdrant1 PUT at the products/points endpoint. No request or Qdrant write was made during this inspection.

**Boundary:** do not invoke any Product Indexer webhook with missing/invalid mode, do not run mode=index, and do not execute the HTTP Qdrant1 PUT route. Do not change active status or publish/edit Product Indexer under the current restrictions. Before any implementation, prepare a versioned isolated candidate from the active snapshot, add fail-closed mode/domain validation, and prove missing/unknown mode never reaches a Qdrant write, while normal product/service search stays search-only.


## 10. T-393 execution confirms the active loader payload behavior (isolated copy only)

On 2026-10-20, T-393 ran Execution 3019 in the separate Code-only harness zq98yBnqpyG2hLv1. The exact 7,537-character Default Data Loader1 source was copied read-only from active Product Indexer version 38f32a65-5c5e-456c-b565-893d197fc7e6. Results: 4/4 cases and 24/24 assertions passed; externalIO=false, realHTTP=false, qdrantWrites=false.

The missing-mode fixture and unsupported mode=lookup fixture both emitted operation=index payloads in memory; valid product/service search fixtures returned operation=search with the expected server-derived domain and collection. The test did not call the active workflow or any webhook/HTTP/Qdrant route, and no PUT was executed.

**Conclusion:** the suspected fail-open payload behavior is now reproduced from a copy of the active Code node. This still does not prove a Qdrant write occurred, does not fix the live Product Indexer, and does not make malformed requests safe. INDEX-001 remains HIGH/open. The active workflow remains active and unchanged; mitigation must be an authorized isolated candidate, not an active mutation.


## 11. Candidate mitigation proposal after T-393

Design-only proposal: phase-specification/17_INDEXER_FAIL_CLOSED_CANDIDATE_DESIGN.md. No candidate was created and neither active nor draft Product Indexer was changed. Missing/unsupported mode must never default to index; search routes are search-only with server-owned domain/collection; ingestion, if retained, is separate and source/schema-authorized before any PUT-capable node. T-394 is planned, not executed.

Service Indexer ID mEad1xwhDxR63Mmg detail retrieval failed again on 2026-10-21 with an internal tool error. Its detailed graph is unverified and must not be inferred from Product Indexer.


## 12. Service Indexer source path read-back resolved (2026-10-21)

A later read-only read of Service Indexer ID mEad1xwhDxR63Mmg succeeded. Its current draft is inactive, version 89159ab4-333b-4ce4-8897-b8aa861b9825, activeVersionId=null, 9 nodes:
- Manual Trigger → Get Service Rows → Loop Service Rows (Batch 2) → Default Data Loader Service.
- Get Service Rows is configured for Google Sheets file Bale_CRM_Test, tab Services.
- Default Data Loader Service maps Service_ID, Name, Category, Car, Related_Product, Brand, Specification, Price, Duration, Availability and Description into embedding text.
- The flow calls Gemini embedding and then HTTP Qdrant Service PUT to the services/points route.
- A generic HTTP Request PUT to the services collection and Webhook are disabled in this draft.
- The workflow is inactive. This is a configured draft ingestion path, not proof of operational ingestion or current row quality. No execution, sheet read, embedding request, or Qdrant write was performed.

For Product Indexer HWl3w4iMas70Owsq, the active version 38f32a65-5c5e-456c-b565-893d197fc7e6 remains active. Its Google Sheets node targeting Bale_CRM_Test / product is disabled. The Product source of truth therefore remains unresolved.


## 13. Sheet tab inventory mismatch — main graph versus Gemini report (2026-10-21)

Read-only n8n node configuration reports these cached tab references in Bale_CRM_Test:
- bale_crm 2 / Load Business Profile → Business_Config_Master (configured sheet ID 925179641).
- bale_crm 2 / Load Customer State → Customer_State (configured sheet ID 397528547).
- CRM Lookup / Load CRM Records → CRM_Final.
- Service Indexer draft / Get Service Rows → Services (configured sheet ID 1849796062).
- Product Indexer active version includes a disabled Google Sheets node targeting product.

This conflicts with the earlier Gemini report that only CRM_Final was visible. The n8n node's cached name/ID is not proof the tab still exists or contains data; neither is the Gemini report sufficient to prove the configured refs are current. No direct Google Sheets API read occurred and no workflow was run. Reconcile with the read-only prompt at phase-specification/18_GEMINI_TAB_RECONCILIATION_PROMPT.md before physical schema or write-path design.


## 14. Multi-business resolution and customer-state scoping gap (2026-10-21)

Read-only detail retrieval of main workflow 5JoiNHqrA5YFLnYS (draft c1c3005f-04cf-4aa6-9300-ceb612318b74; inactive; 72 nodes; activeVersionId=null) showed:
- Identify Business returns a hard-coded BUSINESS_ID = A001.
- Load Business Profile references Bale_CRM_Test / Business_Config_Master with no filtersUI; Build Business Profile processes only $input.first().
- Load Customer State references Bale_CRM_Test / Customer_State and filters only lookupColumn User_ID = {{$json.User_ID}}, returnFirstMatch=true. It does not filter by Business_ID.
- Merge Customer State uses combine-by-position to merge input and state.

These settings block safe generic multi-business behavior if more than one business config/state exists: profile resolution depends on first input order, and identical User_IDs in two businesses can select the wrong state. This is a configuration/code risk observation, not proof it has happened with current sheet rows. No execution or sheet read occurred.

T-395 is planned to validate the required contract with a synthetic two-business fixture. The main workflow remains untouched/inactive. Do not use T-395 as evidence of current node correctness; it tests the intended contract only.


## 15. New owner-returned Gemini tab inventory report (2026-10-21)

A later Gemini report supplied by the owner lists six original tabs: CRM_Final, Customer_State, product, Services, Business_Config_Master and Business Profile, with the counts recorded in phase-specification/24_GEMINI_SHEETS_AUDIT_REPORT_2026-10-21.md. It also reports nine TEST_ tabs created for a synthetic dataset.

This supersedes the earlier reported-inventory mismatch as a tab-name hypothesis: the newer report says Business_Config_Master, Customer_State, Services and product are present. It does not independently verify that n8n references are current or that node field mappings match the actual header names. The returned report did not include all ordered headers or a numerical QA scoreboard. DATA-008 is therefore PARTIAL_REPORT_RECEIVED, not closed. Follow up with phase-specification/25_GEMINI_FOLLOWUP_HEADER_AND_TEST_QA_PROMPT.md. Until that header crosswalk is available, do not edit node references, workflow logic or any original sheet.
