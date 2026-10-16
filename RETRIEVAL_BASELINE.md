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


# Retrieval Baseline — نسخهٔ پایهٔ قابل اتکای بازیابی اطلاعات

## Previous checkpoint — T-284 supplemental live semantic retrieval PASS (2026-10-16)

- **New query / predeclared target:** «چراغ چک پژو 206 روشن شده؛ برای پیدا کردن علت خطای خودرو چه خدمتی لازم است؟» Expected Service_ID=2048 (دیاگ خودرو / پژو 206); acceptance criterion set before execution: target within top 3.
- **PASS — Execution 2628:** target ranked **#1/10**, Qdrant score **0.8438859**, result count 10. The next two results were the same diagnostic service for Peugeot 207 (2049, #2, 0.8082228) and Samand (2050, #3, 0.7635028); related/unrelated services remain lower in the unfiltered top-10. This strengthens the declared Retrieval B sample but does not establish universal precision.
- **Route and side effects:** explicit mode=search; loader emitted operation=search, domain=service, collection=services; Gemini embedding POST and Qdrant search POST ran. HTTP Qdrant1 PUT/upsert is absent from execution run data. No Sheet, CRM, Qdrant-record writes or messages.
- **No cleanup changes needed:** main bale_crm 2 / 5JoiNHqrA5YFLnYS remains version c01d0f3b-583b-4afd-86ba-aa779cdac66d, inactive/unpublished, 72 nodes / 91 connections, zero triggers, both TEMP nodes disabled and Response Guard disconnected. Product Indexer versions/states and definition remained unchanged.
- **Evidence:** backups/bale_crm_2_t284_service_semantic_check_engine_execution2628_2026-10-16.json. R-281 remains **PASS for its defined sample, with known specificity limits**; R-276 remains PARTIAL and R-278 BLOCKED.


## Previous checkpoint — T-281 scoped semantic benchmark PASS; T-282 scoped live filter PASS (2026-10-15)

- **T-281 / R-281 — PASS for the declared baseline sample, with specificity limits.** The original four Product + three Service unfiltered smoke queries remain in scope. Four live supplemental queries also meet target-rank/coverage criteria: Execution 2616 ranked Service_ID=2042 #1/10 (0.87953734); Execution 2625 ranked Service_ID=2045 #1/10 (0.8460463); Execution 2626 ranked Product_ID=1009 #1/10 (0.82050455); broad query «فیلتر برای پژو 405» (Execution 2627) returned both expected IDs 1013 and 1015 at ranks 1 and 2. Full top-10 IDs/ranks are retained. This passes the declared sample, not a universal ranking guarantee: narrow single-target top-10 precision can be 0.1 because related items/other vehicles appear lower down.
- **T-282 / R-282 — PASS within the scoped live filter matrix.** Executions 2617–2624 verify Product brand, vehicle+category, numeric price range; Service exact vehicle, vehicle+category, vehicle+specification; plus true no-match in both collections. Price test returned IDs 1001/1006/1005 in range 1,000,000–1,400,000 and excluded 1004 (999,999). Pinned builder/parser matrix remains 52/52 (2606–2613). Exhaustive aliases/all domains are not claimed.
- **Invocation / safety:** Every live execution 2616–2627 explicitly used `mode=search`; Qdrant search POST ran and `HTTP Qdrant1` PUT/upsert did not. Gemini embedding POST and local Qdrant read-only search POST did run. No workflow definition, Sheets, CRM or Qdrant record writes, workflow activation/publication, or messages occurred.
- **Main workflow read-back:** `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `c01d0f3b-583b-4afd-86ba-aa779cdac66d`, inactive/unpublished, zero triggers, 72 nodes / 91 connections; both TEMP nodes disabled, Response Guard disconnected. Product Indexer definition remained unchanged.
- **Evidence:** `backups/bale_crm_2_t281_t282_live_search_suite_executions2616_2627_2026-10-15.json`; T-279/T-280 evidence and limits remain unchanged.
- **Progress:** **15/18 goal groups (83.3%)** have scoped positive PASS evidence; **3/18 (16.7%) remain PARTIAL** (Answer System gates 10/12 and Retrieval D). Tasks: **8 PASS** (R-274/275/277/279/280/281/282/283), **1 PARTIAL** (R-276), **1 BLOCKED** (R-278). This is evidence coverage, not production readiness.

## Revalidation amendment — T-279 and T-280 (2026-10-15)

T-279 / Retrieval E is **PASS for the fixed four-part synthetic request**. Controlled Baseline Execution 2614 reported Writer `promptTokens=4,419`; Candidate D Execution 2615 reported `3,830`, a reduction of 589 tokens / 13.3288%. Both runs used identical pinned outputs from `Build Response Planning Context` and `Response Strategy Agent`, the same model/settings and only differed in `Build Response Writer Context.parameters.jsCode`. Both quality ledgers passed 10/10; all four requested values, source IDs/fields, units, complete status, unresolved list and Guard passed were preserved. Writer context decreased 10,376→7,702 chars (25.7710%). Raw evidence: `backups/bale_crm_2_t279_controlled_baseline_execution2614_precleanup_2026-10-15.json`, `backups/bale_crm_2_t279_controlled_candidateD_execution2615_precleanup_2026-10-15.json`; cleanup snapshot: `backups/bale_crm_2_t279_controlled_execution2614_2615_postcleanup_2026-10-15.json`. Audit: `backups/bale_crm_2_t279_t280_revalidation_2026-10-15.json`.

T-280 / Retrieval A remains **PASS for the paired 2026-10-10 historical snapshot only**: exact 50/50 Service IDs 2001–2050; zero missing/extra/duplicate IDs or point/payload ID mismatches; 550 field comparisons, zero mismatches. This does not assert current freshness. Full paired raw data: `backups/bale_crm_2_t280_service_source_index_audit_execution2102_2026-10-15.json`.

## هدف
قبل از ساخت پاسخ‌گوی نهایی، بخش بازیابی را تا جایی که داده و ابزار فعلی اجازه می‌دهند قابل اعتماد و تا حد ممکن جنریک کنیم. این سند معیار سنجش را مشخص می‌کند؛ هر مرحله با شاهد واقعی و خروجی ثبت‌شده بسته می‌شود، نه صرفاً با اجرای موفق workflow.

## مرز فعلی
در محدودهٔ فعال:
- Product retrieval از Google Sheets/Qdrant
- Service retrieval از Google Sheets/Qdrant
- Task generation، filter preservation و ساخت query برای مسیرهای بالا
- بهینه‌سازی ورودی مدل‌ها برای رساندن دادهٔ لازم، نه کل context
- ثبت تست‌ها، نسخه‌ها، گلوگاه و rollback در همین مخزن

خارج از محدودهٔ این فاز:
- ساخت پاسخ‌گوی نهایی، aggregation پاسخ و ارسال Bale
- ساختن یا redesign کردن CRM واقعی و تست نهایی CRM Lookup روی تاریخچهٔ مکالمات واقعی؛ کاربر خواسته این مرحله بعدتر و با دادهٔ CRM واقعی انجام شود. تست‌های فعلی CRM فقط شواهد اولیه‌اند.
- technical_specs؛ طبق متن‌های قبلی دامنهٔ آینده است و مانع این فاز نیست.
- جایگزینی Qdrant با SQL. محدودیت‌های جست‌وجوی معنایی که ذاتاً از نوع موتور می‌آیند فعلاً پذیرفته می‌شوند و بعداً در صورت نیاز می‌توان بخش ساختاریافته/ترتیب‌دهی را با SQL پوشش داد.

## معیارهای قبولی پایه

### A. پوشش و تازگی داده
- رکوردهای منبع و شناسه‌های آن با رکوردهای ایندکس‌شده مقایسه شوند.
- هر رکورد منبع باید با شناسهٔ ثابت قابل خواندن باشد و فیلدهای موجود در payload (شناسه، نام، برند/خودرو/دسته، مشخصات، قیمت/موجودی یا فیلدهای متناظر خدمت) با منبع همان snapshot هماهنگ باشند.
- پاسخ acknowledged یا چند search موفق به تنهایی قبولی پوشش کامل نیست؛ ثبت جداگانهٔ count منبع، count کالکشن، شناسه‌های خوانده‌شده و اختلاف‌ها لازم است.
- Product: read-back هر 20 شناسهٔ 1001–1020 در ثبت قبلی PASS شده است؛ از اول تکرار نشود مگر تست تازه تناقض نشان دهد.
- Service: تا پیش از گزارش کامل بودن، تعداد ردیف‌های منبع، شناسه‌های Service_ID و پوشش Qdrant به‌صورت مستقیم و قابل مقایسه ثبت شود.

### B. جست‌وجوی معنایی بدون فیلتر
جست‌وجوی معنایی قرار نیست اطلاعات غایب را بسازد. برای هر query باید ground truth از کاتالوگ معلوم باشد و شناسه/رتبهٔ واقعی نتایج ثبت شود.
- اجرای پایه: حداقل 4 query محصول و 3 query خدمت با تنوع بیان طبیعی و بدون filters.
- برای یک موجودیت مشخص: شناسهٔ مورد انتظار باید حداکثر در رتبهٔ 3 ظاهر شود، مگر ثبت شود که query ذاتاً مبهم است.
- برای درخواست broad که چند رکورد همگی مرتبط‌اند: همهٔ رکوردهای هدف باید در top-10 باشند اگر تعدادشان حداکثر 10 است؛ نتایج نامرتبط و جایگاهشان نیز ثبت شود.
- امتیاز شباهت/رتبه با صحت داده اشتباه نشود؛ اگر point دادهٔ درستی دارد اما پایین رتبه می‌گیرد، مسئلهٔ ranking است نه indexing.
- اول benchmark بدون تغییر انجام شود؛ prompt، embedding، topK و score threshold را هم‌زمان تغییر نده. هر اصلاح یک متغیر در هر دور.


#### Live semantic ranking extension — R-281 PASS for declared sample (2026-10-15)

The original minimum of four Product and three Service queries is retained; the live add-on executions 2616, 2625, 2626 and 2627 extend the sample. Targets 2042, 2045 and 1009 ranked #1; both broad-query Product targets 1013 and 1015 ranked #1/#2. Each single-target result met the declared top-3 criterion, and the broad two-target request had both expected records in top-10. Full top-10 IDs/scores and related hits are recorded in `backups/bale_crm_2_t281_t282_live_search_suite_executions2616_2627_2026-10-15.json`. This closes R-281 for its declared sample only. No-filter precision can be low for single-target requests, and universal semantic ranking is not claimed.


#### Live semantic ranking extension — R-281 PASS for declared sample (2026-10-15)

The original baseline minimum of four Product and three Service queries is retained. Live supplemental executions 2616, 2625, 2626 and 2627 add two Service single-target queries, one Product single-target query, and one broad two-target Product query. Expected targets 2042, 2045 and 1009 ranked #1; both expected Product targets 1013 and 1015 ranked #1/#2. This satisfies the declared top-3 / target-top-10 criteria for the selected sample. Full top-10 IDs and distractors: `backups/bale_crm_2_t281_t282_live_search_suite_executions2616_2627_2026-10-15.json`. Limitation: no-filter precision can be low on narrow prompts because related categories and same-named services for other vehicles appear lower down; no universal semantic ranking claim is made. Exact hard constraints should still be passed through the structured filter route.

### C. فیلترهای دقیق و ساختاریافته
- حداقل 3 تست Product: برند، خودرو+دسته، قید عددی قیمت/موجودی در صورت پشتیبانی source config.
- حداقل 3 تست Service: خودرو، خودرو+دسته/محصول مرتبط، خودرو+مشخصهٔ دقیق.
- در queryهای دارای شرط دقیق، نتیجه باید همهٔ شروط صریح را رعایت کند؛ اگر هیچ موردی منطبق نیست، خروجی خالی درست است و نباید فیلتر برای گرفتن نتیجه ضعیف شود.
- فیلتر فقط از task تأییدشده و فیلدهای مجاز config بیاید؛ query معنایی ابزار تولید مقدار قطعی برای filter نیست.

#### Checkpoint T-282 — pinned structured-filter matrix (2026-10-15)

Eight Product Indexer test-mode executions passed 52/52 assertions (Executions 2606–2613). The cases covered Product brand/category, vehicle/Price numeric bounds, Product_ID/Inventory lower bound; Service vehicle/category, aliases `model`/`service_type`/related_product, and model/specification/availability; pinned empty response preserved `count=0`; unsupported `policy_catalog` on the product-only search route failed before HTTP. Every HTTP node was pinned, no live network request or external write occurred, and Product Indexer definition remained unchanged. These tests establish query-construction/parser behavior only; they do **not** prove live Qdrant matching, true no-match, ranking or freshness. Summary: `backups/bale_crm_2_t282_filter_matrix_summary_2026-10-15.json`.

### D. Generic بودن
- هیچ prompt عمومی نباید خودرو، برند، category یا مقدار کسب‌وکار خاصی را ثابت فرض کند.
- فیلدها، source، relation rule و فیلترهای مجاز از Business Config خوانده شوند.
- relation rules فقط وقتی به مدل داده شوند که یکی از domainهای درگیر واقعاً در task منتخب باشد؛ مقدار فیلتر فقط وقتی ساخته شود که قاعدهٔ صریح config بر task اعمال شود.
- Domain جدیدی که data source/adapter ندارد «خودکار پشتیبانی‌شده» اعلام نشود؛ قرارداد generic و اتصال اجرایی دو معیار جدا هستند.

### E. مصرف توکن و context
- هر مدل فقط داده‌ای را در prompt بگیرد که برای مسئولیت خودش لازم است؛ داشتن داده در workflow item مجوز فرستادن همهٔ آن به مدل نیست.
- Request Validator: پیام فعلی، فهرست capabilityهای قابل اجرا، و فقط context مختصر برای فهم follow-up مبهم.
- Planner: پیام فعلی، دامنه‌های واقعاً متصل، و context فقط اگر پیام به تاریخچه/ارجاع کوتاه متکی است.
- Task Generator: output پلن، config همان domainهای منتخب، mapping/filter fields مرتبط، relation rules مرتبط، و fact/history موردنیاز همان درخواست. نه کل Customer Context.
- Domain Query Builder: User_ID، پیام در صورت نیاز، task تأییدشده، فیلدهای مجاز و config مرتبط. نباید کل پروفایل مشتری را بگیرد.
- CRM Dependency Check / Resolution: تاریخچه و فیلدهای CRM فقط برای taskهایی که ارجاع تاریخی دارند؛ در Resolution فقط فیلدهای موردنیاز همان entity و دادهٔ CRM واقعاً برگشتی.
- اطلاعات مفید حذف نشود: اگر پرسش دربارهٔ ترجیح، سابقه، مورد قبلی یا پیگیری است، همان context لازم باید به نود مربوط برسد.
- برای هر تغییر input projection قبل/بعد، اندازهٔ متن ورودی مدل و کیفیت خروجی در یک سناریوی ثابت ثبت شود.
- خطای TPM مدل از منطق retrieval جدا شمرده شود؛ کاهش context می‌تواند فشار را کم کند ولی تضمین نمی‌کند rate limit سازمانی کاملاً حذف شود.

## ترتیب اجرا / checkpoint
1. [انجام شد] Backup/snapshot تنظیمات live قبل از تغییرات این دور در `backups/bale_crm_2_pre_retrieval_baseline_2026-10-11.json` ذخیره شد.
2. [در حال انجام] rollback موقت‌های caller؛ حذف کامل توسط safety checker مسدود شد، هر دو نود فعلاً disabled شده‌اند و workflow همچنان inactive است. برای جلوگیری از تست اشتباه، disabled ماندنشان باید در read-back تأیید شود.
3. [PASS / PARTIAL] projection مربوط به Task Generator اصلاح شد و Execution 2165 نشان داد برای درخواست فقط-service، relation rule مرتبط ارسال و فیلترهای category/car/related_product ساخته شدند. Service Query Builder همان فیلترها را حفظ کرد. پایان end-to-end به‌علت قطع اتصال HTTP Service Search Gateway ناقص ماند.
4. اجرای semantic benchmark بدون فیلتر، ابتدا روی Product سپس Service، با collection/filters/limit/output/expected IDs ثبت شود.
5. پوشش کامل Service collection در برابر منبع اصلی مقایسه شود.
6. بررسی مرحله‌ای prompt inputهای مدل و حذف فیلدهای غیرلازم با مقایسهٔ اندازهٔ prompt و حفظ کیفیت. اصلاح‌ها تک‌به‌تک و با همان سناریوی کنترل انجام شود.
7. پس از تمام معیارهای A–E، snapshot بعد از اصلاحات گرفته شود و نسخهٔ پایه به‌عنوان نسخهٔ قابل بازگشت ثبت شود.

## Checkpoint جدید — Execution 2165 (2026-10-11)
- relation-rule projection: PASS؛ Task Generator برای فقط-service، category/car/related_product را طبق config تولید کرد.
- Service Query Builder: PASS برای حفظ فیلترها.
- Service Lookup end-to-end: PARTIAL؛ HTTP Service Search Gateway خطای connection closed داد، پس مرحلهٔ بعد فقط connectivity/read-only direct search است.
- فعلی: bale_crm 2 versionId=43056a6a-e83c-4226-8f8c-ce0eda672fdb; active=false; activeVersionId=null; 49 nodes; TEMP nodes disabled but not removed.

## وضعیت فعلی ثبت‌شده
- bale_crm 2: workflow ID `5JoiNHqrA5YFLnYS`; inactive; draft version قبل از disable کردن temporary nodes برابر `eec064c0-85a6-41ad-9421-de2f3ba0bf1f`.
- پس از غیرفعال‌کردن موقتی‌ها: versionId `20cc8cb0-af14-42ac-a396-6cef8ef0d3ba`, updatedAt `2026-10-11T04:37:07.214Z`, 49 nodes, activeVersionId=null. `Edit Fields` به ورودی اصلی `باتری برای پژو 206 می‌خوام) متصل باقی است؛ هر دو TEMP Caller Test nodes غیرفعال هستند ولی هنوز حذف نشده‌اند.
- Backup در GitHub ذخیره و parse-verify شده؛ 49 node، نسخهٔ قبل از disable. این snapshot تنظیمات sanitized است و secrets/تاریخچه اجرا را شامل نمی‌شود.
- آخرین شاهد برای گلوگاه task filters: Execution 2162، ورودی `تعویض روغن موتور برای پژو 206`; Task Generator با وجود relation rule موجود در config، فقط `car` را برگرداند. علت مستقیم omission در prompt projection مشخص است؛ هنوز اصلاح نشده است.


## Checkpoint — Execution 2167
- PASS: direct read-only Product Indexer service search with semantic query plus exact metadata filters returned exactly two expected service variants (2002 / 10W40, 2001 / 5W30).
- HTTP gateway endpoint configured by Service Lookup matches the production Service Search Webhook in Product Indexer. Execution 2165 connection close remains a transient/undetermined caller transport issue; do not claim it is conclusively fixed without need-based retest.
- Next: unfiltered Product semantic baseline query “محصولات برند کاسترول”; expected IDs 1004, 1005, 1008, 1009 within top-10.

 
## Semantic baseline Product #1 — Execution 2168
- Query: «محصولات برند کاسترول»؛ فیلتر خالی، limit=10.
- Expected IDs 1004,1005,1008,1009 در ranks 1,2,4,3 قرار گرفتند؛ recall@10=1.0؛ precision@10=0.40 چون شش خروجی دیگر از برندهای دیگرند.
- Verdict: candidate recall/ranking PASS؛ unfiltered specificity PARTIAL. این محدودیت به نفع حفظ فیلترهای دقیق است، نه دلیل حذف semantic search.
- Next query: «روغن مناسب پژو 206» بدون فیلتر؛ expected IDs 1001,1004,1005,1006 in top-10.

 
## Semantic baseline Product #2 — Execution 2169
- Query: «روغن مناسب پژو 206»; no filters; limit=10.
- Expected IDs 1001,1004,1005,1006 occupy ranks 1–4 (actual order 1001,1006,1005,1004); recall@10=4/4, precision@10=0.40 for this narrow ground-truth set.
- Lower ranks included the 206 oil filter and oil/filter results for 207/405. Verdict: top-rank/candidate recall PASS; specificity without exact filters PARTIAL.
- Next: «فیلتر روغن برای پژو 206» without filters; expected 1003 top-3.

 
## Checkpoint: Product semantic test #3 pending
- Execution 2170 started for «فیلتر روغن برای پژو 206» with no filters; expected Product_ID=1003 in top-3.
- First status read failed due to tool transport error. Test result is pending/unknown, not a retrieval failure. Read the same execution ID once more before any retry.

 
## Semantic baseline Product #3 — Execution 2170
- Query: «فیلتر روغن برای پژو 206»; no filters; limit=10.
- Product_ID=1003 appeared at rank #1 (PASS for target-rank criterion). Other-car filters and products from unrelated categories appeared in lower ranks.
- Verdict: semantic recall/ranking PASS; narrow-query specificity without explicit filters PARTIAL.
- Two data-read attempts had transport errors; output was recovered from the same execution ID without re-running the test.
- Next: «باتری برای پژو 206» without filters; expected Product_ID=1016 in top-3.

 
## Semantic baseline Product #4 — Execution 2171
- Query «باتری برای پژو 206»; no filters; limit=10.
- Product_ID=1016 (battery for Peugeot 206) ranked #1; IDs 1017 (battery for 207) and 1018 (battery for Pride) ranked #2 and #3.
- Verdict: target rank PASS; exact vehicle specificity PARTIAL without structured car filter.
- Product starter benchmark is complete for four query types; no-filter semantic search places the intended targets at the top but includes related items from other cars/categories below.
- Next: Service semantic benchmark from «تعویض روغن موتور برای پژو 206»; target IDs 2001 and 2002 in top-3.

 
## Semantic baseline Service #1 — Execution 2172
- Query «تعویض روغن موتور برای پژو 206»; no filters; limit=10.
- Expected Service_IDs 2001/2002 appeared ranks 1 and 2. Recall@10=2/2; exact-task precision@10=2/10 because related oil/filter services and other-car services were also returned lower down.
- Verdict: intended ranking PASS; exactness without structured car/service filters PARTIAL.
- Next: «تعویض فیلتر روغن برای پژو 206» without filters; expected Service_ID=2006 top-3.


## Semantic baseline Service #2 — Execution 2174
- Query «تعویض فیلتر روغن برای پژو 206»; no filters; limit=10; collection=services.
- Expected Service_ID=2006 within top-3; actual rank #1. Rank criterion PASS (recall@3=1/1).
- Actual top-10 IDs: 2006, 2007, 2008, 2009, 2039, 2002, 2001, 2010, 2040, 2030.
- Exact-task precision@10=1/10 for the requested oil-filter change on Peugeot 206; other cars and adjacent service types are present, so no-filter specificity remains PARTIAL.
- Execution 2174 succeeded through the live Product Indexer path with a fresh embedding and Qdrant search; pinData was empty. No workflow, prompt, embedding config, topK, Sheet, or Qdrant records were changed.
- Next: query «تعویض روغن گیربکس برای پژو 206» without filters; expect Service_ID=2030 in top-3. Record full top-10/ranks.



## Semantic baseline Service #3 — Execution 2175
- Query «تعویض روغن گیربکس برای پژو 206»؛ no filters؛ limit=10؛ collection=services.
- Expected Service_ID=2030 in top-3; actual rank #1 (target ranking PASS, recall@3=1/1).
- Top-10 IDs: 2030, 2031, 2032, 2002, 2001, 2033, 2006, 2042, 2003, 2004. Exact-task precision@10=1/10; adjacent service types and other-car records remain in results.
- Execution 2175 succeeded on the live Product Indexer path with filters empty and pinData absent; no workflow/prompt/embedding/topK/data changes were made.
- Service semantic smoke set now has three requests with targets ranked #1: engine-oil change (2001/2002 top 2), oil-filter change (2006 #1), gearbox-oil change (2030 #1). This is a small benchmark, not comprehensive proof of all semantic queries or complete collection coverage.
- Coverage parity is reproducibly documented by T-280 / Execution 2102: 50 source rows and 50 Qdrant `services` points; IDs 2001–2050 exactly match; missing/extra/duplicate=0; `point.id` matches `payload.metadata.Service_ID`; 550 comparisons over 11 fields yielded zero mismatches. Full paired rows, indexed points, assertions and timestamp are stored in `backups/bale_crm_2_t280_service_source_index_audit_execution2102_2026-10-15.json`. The paired read is historical (2026-10-10), so it proves snapshot parity, not current freshness. Do not repeat the accepted Product ID 1001–1020 check or run index mode.



## Audit-order correction — 2026-10-11
- Service source/index parity PASS is reproducibly captured by T-280 / Execution 2102 for its 2026-10-10 paired snapshot; see `backups/bale_crm_2_t280_service_source_index_audit_execution2102_2026-10-15.json`. This does not establish current freshness after the snapshot.
- Next: T-276 caller-level error-vs-empty matrix across the in-scope Product/Service paths. Reuse existing T-257/T-259 controls; do not repeat accepted fixtures unchanged. Keep CRM-history and technical_specs out of scope.


## Checkpoint — Task Generator input/context audit (2026-10-11)
- LIVE_VERIFIED: current draft of bale_crm 2 remains inactive/unpublished; Task Generator Agent is connected directly from Merge3 to Merge4. The live Task Generator prompt projection has 3965 characters of expression code plus a 2904-character systemMessage; these are configuration lengths, not runtime token counts.
- Input projection includes selected-domain config and filtered relation_rules, but also full planner_output, all available_domains, and a compact customer_context with vehicle/brand/location facts, preferences, last purchase/service summaries. Up to 3 recent turns are conditionally added using a small Persian keyword regex.
- Those context fields are candidates for a measured test, not safe-to-delete by assumption. Preserve domain-relevant information and the recent single-domain relation rule behavior.
- BLOCKED: reading existing execution 2165 node data twice failed due n8n MCP connection errors. Do not create a new execution or make a prompt change until actual rendered input and size can be checked.
- Next: once read access recovers, inspect existing execution 2165 only at Merge3 and Task Generator Agent, measure actual projection/context size, and evaluate the smallest safe reduction against the fixed oil-change test. Do not re-audit the rest of the workflow.



## Context projection optimization and relation-filter reliability — 2026-10-11
- Task Generator context gating reduced the projected JSON payload for the fixed service request from 2591 to 2286 characters; current compact systemMessage is 2376 chars. Combined character proxy is 4662 versus previous 5403 (−13.7%; this is NOT a model tokenizer count).
- Execution 2179 and 2182 demonstrated the three required filters can be produced/preserved: category=تعویض و سرویس, car=پژو 206, related_product=روغن موتور. Execution 2176 and 2185 both omitted category despite relevant relation rule being present; prompt-only enforcement is therefore not stable enough.
- Request Validator context gating passed classification/planning for the fixed query in Execution 2185; Task Generator's filter omission was the remaining failure. Query Builder preserved only the filters it received.
- Corrective design: introduce a deterministic config-driven node after Task Generator to map matching relation-rule target fields to allowed filter aliases and add only missing constraints; do not hard-code automotive values. Keep context gating conditional and retain history/preferences when request cues indicate they matter.
- Current live draft stays inactive/unpublished. No real customer messages or business-data writes were made in executions 2176, 2179, 2182, 2185.



## Deterministic relation enforcement PASS — Execution 2188
- Fixed case «تعویض روغن موتور برای پژو 206»: Task Generator initially produced car only; `Enforce Configured Relation Filters` added category=تعویض و سرویس and related_product=روغن موتور based on relation config and allowed service filters.
- Query Builder preserved category/car/related_product; execution reached Knowledge Builder with status success and pinData empty. No production publish or business-data writes.
- This proves the one representative product-to-service relation only; other rule patterns still require representative tests.


## Relation enforcer generic smoke test #2 and Planner context gate — 2026-10-11
- Execution 2194 for «تعویض فیلتر روغن برای پژو 206»: enforcer mapped the matching configured rule and added related_product=فیلتر روغن; category/car remained; query builder preserved all three, reached Knowledge Builder. PASS for this relation example.
- Execution 2191 for fixed direct service request: Request Validator=planner/business_request; Planner selected only service; all category/car/related_product filters survived to Knowledge Builder. PASS.
- Execution 2197 for short follow-up «قیمتش؟»: Merge3 included six recent turns; Validator classified it as a business request; Planner selected product; workflow reached Knowledge Builder. PASS for one follow-up example.
- Current context reductions remain character-count estimates, not true tokenizer measurements. No production publish or business-data writes occurred.


## CRM Dependency context gate PASS — Execution 2200 (2026-10-11)
- Fixed direct-service request classified as business_request, Planner selected service, CRM Dependency Check chose execution_route=direct, and Query Builder preserved category/car/related_product; reached Knowledge Builder.
- This verifies the gate does not disrupt this direct path. Explicit CRM-assisted historical path remains untested end-to-end by design; that phase depends on later real-history data.
- Character-count proxy from real Merge3 input: Request Validator/Planner/CRM Dependency dynamic context payloads 2005 -> 327 chars (−83.7%); including Task Generator's compact JSON 2591 -> 2286, four dynamic JSON snippets 4596 -> 2613 (−43.1%). Not model token usage.


## Relation-rule battery installation test — Execution 2203
- Input «نصب باتری برای پژو 206»; target domain=service. Task Generator generated category=نصب و تعویض, car=پژو 206, related_product=باتری; enforcer preserved them; CRM Dependency Check chose direct route; last node Knowledge Builder. PASS for a third relation scenario with a different configured category. In this test, Task Generator already supplied the category, so enforcer backfill for this category is not separately proven.
- TEMP nodes disabled and input restored after execution; workflow inactive/unpublished.

## Product follow-up query bug — Execution 2197
- «قیمتش؟» was planned as product, but Product Query Builder output query=«price of the product» and filters empty despite recent-turn/customer context on Merge3. Product Lookup returned generic candidates. This is a demonstrated gap in the existing query-builder context regex.
- Next: conditionally expose recent turns for short referential/price/availability follow-ups and purchase-history summary only when helpful; retest the same input.


## نسخهٔ پایهٔ retrieval — نتیجهٔ پذیرش اولیه (2026-10-11)

وضعیت کلی: **READY_FOR_NEXT_PHASE_PLANNING_WITH_LIMITATIONS**. این checkpoint اثبات می‌کند مسیرهای آزمایش‌شده به‌اندازه‌ای پایدار شده‌اند که طراحی فاز بعد با کاربر شروع شود؛ به معنی بدون‌نقص بودن همهٔ درخواست‌ها یا آماده‌بودن کامل برای production نیست.

| معیار | وضعیت | شواهد / مرز نتیجه |
|---|---|---|
| A. پوشش دادهٔ محصول | PASS | شناسه‌های محصول 1001–1020 پیش‌تر read-back شدند و فیلدهای کلیدی با منبع تطبیق داشتند؛ تکرار بی‌دلیل ممنوع. |
| A. پوشش دادهٔ خدمت | PASS (paired historical snapshot, reproducible) | T-280 / Execution 2102: 50 source rows and 50 Qdrant points; Service_ID 2001–2050 exact set; missing/extra/duplicate=0; point.id vs payload ID mismatch=0; 11 fields × 50 rows = 550 comparisons, mismatches=0. Full raw data + ledger: `backups/bale_crm_2_t280_service_source_index_audit_execution2102_2026-10-15.json`. Read window 2026-10-10; current freshness after that is not asserted. |
| B. بازیابی معنایی محصول | **PARTIAL — smoke set passes; broader rank criteria unproven** | T-2168–T-2171 چهار query ثبت‌شده را پوشش می‌دهند؛ top-3/top-10 برای queryهای جدید و متنوع اثبات نشده است. بررسی محدودیت اجرای امن: `backups/bale_crm_2_t281_live_retrieval_safety_audit_2026-10-15.json`. |
| B. بازیابی معنایی خدمت | **PARTIAL — smoke set passes; broader rank criteria unproven** | T-2172/T-2174/T-2175 اهداف مشخص را در رتبه‌های بالا آورده‌اند، اما نمونه محدود است و گسترش رتبه‌بندی زنده از مسیر امن متصل قابل اجرا نبود؛ audit فوق را ببینید. |
| C. structured filters | **PASS for the scoped live baseline matrix** | Live Executions 2617–2624 verify Product brand, vehicle+category and vehicle+price-range; Service vehicle exact, vehicle+category, and vehicle+specification; true no-match in both collections. All emitted records satisfied actual Qdrant filters; no upsert ran. Audit `backups/bale_crm_2_t281_t282_live_search_suite_executions2616_2627_2026-10-15.json`. This is not exhaustive alias/domain coverage. |
| D. config-driven relation rules | PASS روی 3 مثال / PARTIAL برای universal generic claim | 2188 روغن موتور، 2194 فیلتر روغن و 2203 نصب باتری. Enforcer constraintهای مجاز را از config/map/filter allowlist تکمیل می‌کند، بدون overwrite. دامنه‌ها و adapterهای آینده هنوز تست نشده‌اند. |
| E. context/token optimization | **PASS (controlled fixed-input token measurement)** | T-279 / Executions 2614–2615: identical pinned upstream outputs; only Writer Context code changed; real provider promptTokens 4,419→3,830 (−13.3288%), quality 10/10 on both runs and cleanup parity PASS. Older character-proxy measurements are historical diagnostics only. |
| Product Query Builder follow-up | PASS در نمونهٔ آزموده‌شده | 2197 کوئری عمومی داشت؛ 2209 query دقیق‌تر و Product_ID 1004 رتبه 1؛ 2212 همان رفتار را با SystemMessage فشردهٔ 1445 کاراکتری نگه داشت. |
| Product Query Builder direct regression | PASS | 2215: query «روغن موتور 10W40 کاسترول پژو 206», filters category/brand/car حفظ، Product_ID=1004 رتبه 1؛ 1005 (5W40) بعدی بود. فیلد specification در allowlist محصول نیست و نباید جعل شود. |
| CRM-assisted real-history resolution | DEFERRED | نیازمند داده/تاریخچهٔ CRM واقعی است؛ فعلاً به‌عنوان شکست retrieval شمرده نمی‌شود و در این فاز نباید ساختگی تست شود. |
| technical_specs | FUTURE SCOPE | طبق تصمیم قبلی خارج از محدودهٔ فعال است. |
| Answer Multi-Agent / output aggregation / Bale send | NEXT PHASE — NOT STARTED | باید ابتدا با کاربر طراحی شود؛ در این مرحله هیچ Answer Agent ساخته یا Workflow منتشر نشده. |

### تغییرات مهم روی draft
- Task Generator relation-rule prompt-only behavior ناپایدار بود؛ نود Code با نام Enforce Configured Relation Filters بین Task Generator Agent و ورودی اول Merge4 اضافه شد.
- Request Validator, Planner, Task Generator, CRM Dependency Check و Product Query Builder حالا ورودی context را وظیفه‌محورتر محدود می‌کنند.
- Product Query Builder برای short follow-ups از recent turns استفاده می‌کند و در صورت نیاز last_purchase را صرفاً candidate می‌بیند؛ شناسه یا filter از history جعل نمی‌کند.
- اجرای نهایی و cleanup: draft versionId=efec4d69-f164-47b9-a9f1-b6f878bbd367, 50 node, active=false, activeVersionId=null؛ TEMP Caller Test nodes disabled و input به مقدار پایه برگردانده شده است.
- بکاپ sanitized نهایی: backups/bale_crm_2_retrieval_baseline_final_2026-10-11.json. این فایل credentials/exec history ندارد و تضمین one-click import نیست.

### مواردی که هنوز نباید ادعا شوند
- اینکه همهٔ queryهای semantic یا تمام انواع پیام بدون فیلتر درست می‌شوند.
- اینکه generic بودن برای هر domain یا هر business جدید end-to-end اثبات شده است.
- اینکه توکن دقیق X% کم شده؛ صرفاً character-count proxy داریم.
- اینکه CRM-assisted با سابقهٔ واقعی مشتری نهایی شده است.


## Deterministic output aggregation checkpoint — 2026-10-11

- Status: **PASS — retrieval aggregation v1.0.0 is ready as the contract for the next stage**; this is not the Answer System and does not certify all possible domain/business requests.
- Live workflow pointer after cleanup: versionId `3283a019-01b6-4264-b67a-12f5823058ed`, 50 nodes, inactive/unpublished, TEMP nodes disabled.
- Output schema and status vocabulary are documented in [RETRIEVAL_OUTPUT_CONTRACT.md](RETRIEVAL_OUTPUT_CONTRACT.md).
- T-082 / Execution 2223 validates two required domains at once: products 1004/1005 and services 2001/2002; both statuses success; overall complete; required retrieval complete; duplicate mirror counting fixed.
- T-083 / Execution 2228 validates a real zero-result lookup: product status empty, count zero, no errors.
- T-084 / Execution 2231 validates controlled failure reporting: Product Lookup error was passed to Knowledge Builder; domain status error; overall failed; required retrieval incomplete; issue details present.
- Six child lookup call nodes are configured to continue with an error item and with no child output; only the Product Lookup failure was explicitly injected and tested. Other call nodes have not individually been fault-injected.
- The Answer System remains deliberately unbuilt until its behavior/inputs/output rules are co-designed with the user.


## Deterministic output aggregation checkpoint — 2026-10-11

- Status: **PASS — retrieval aggregation v1.0.0 is ready as the contract for the next stage**; this is not the Answer System and does not certify all possible domain/business requests.
- Live workflow pointer after cleanup: versionId `3283a019-01b6-4264-b67a-12f5823058ed`, 50 nodes, inactive/unpublished, TEMP nodes disabled.
- Output schema and status vocabulary are documented in [RETRIEVAL_OUTPUT_CONTRACT.md](RETRIEVAL_OUTPUT_CONTRACT.md).
- T-082 / Execution 2223 validates two required domains at once: products 1004/1005 and services 2001/2002; both statuses success; overall complete; required retrieval complete; duplicate mirror counting fixed.
- T-083 / Execution 2228 validates a real zero-result lookup: product status empty, count zero, no errors.
- T-084 / Execution 2231 validates controlled failure reporting: Product Lookup error was passed to Knowledge Builder; domain status error; overall failed; required retrieval incomplete; issue details present.
- Six child lookup call nodes are configured to continue with an error item and with no child output; only the Product Lookup failure was explicitly injected and tested. Other call nodes have not individually been fault-injected.
- The Answer System remains deliberately unbuilt until its behavior/inputs/output rules are co-designed with the user.
