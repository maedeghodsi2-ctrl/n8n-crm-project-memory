## وضعیت جاری — baseline کامل اهداف/تسک و draftهای Gate 1 (2026-10-22)

- **۱۹ هدف، ۶۲ task ID یکتا:** [Goal–Task Completeness Audit](36_GOAL_TASK_COMPLETENESS_AUDIT_2026-10-22.md). رجیستر کامل با backlog تطبیق داده شد؛ هیچ شناسهٔ تکراری یا جاافتاده‌ای در crosswalk وجود ندارد.
- **پنج draft منطقی Gate 1:** [DATA-010 Context schema](37_DATA_010_CANONICAL_CONTEXT_SCHEMA_DRAFT_2026-10-22.md)، [SCOPE-001 capability/source matrix](38_SCOPE_001_DOMAIN_SOURCE_CAPABILITY_MATRIX_DRAFT_2026-10-22.md)، [ID-001 identity bridge](39_ID_001_IDENTITY_BRIDGE_CONTRACT_DRAFT_2026-10-22.md)، [CFG-001 business config](40_CFG_001_BUSINESS_CONFIG_CONTRACT_DRAFT_2026-10-22.md)، [ARCH-001 multi-Agent architecture/budget](41_ARCH_001_MULTI_AGENT_ORCHESTRATION_BUDGET_CONTRACT_DRAFT_2026-10-22.md).
- **قدم بعدی:** تکمیل non-destructive physical header/field crosswalk و source-of-truth (DATA-008/006/002/007), بعد از آن بازبینی مشترک schema/identity/domain/config/Agent contracts و یک QA-005 تجمیعی. بدون fixture retrieval تکراری و بدون تغییر main workflow/Sheets.

## مرجع جاری برنامهٔ کامل هدف‌ها و تسک‌ها — 2026-10-22

- **رجیستر کامل:** [36_GOAL_TASK_COMPLETENESS_AUDIT_2026-10-22.md](36_GOAL_TASK_COMPLETENESS_AUDIT_2026-10-22.md) — نگاشت G1–G19 به 62 شناسهٔ تسک یکتا، اولویت/وابستگی/معیار پذیرش، تصمیم‌های باز و Definition of Ready/Done.
- **Backlog جزئیات:** [03_TASK_BACKLOG_AND_ACCEPTANCE.md](03_TASK_BACKLOG_AND_ACCEPTANCE.md). هشت تسک تکمیلی: SPEC-002، SCOPE-001، ID-001، CFG-001، ARCH-001، DATA-010، QA-005 و PERF-002 مشروط.
- **گام بعدی:** Gate 1 قرارداد منبع/هدر، identity bridge و schema استاندارد؛ هیچ workflow یا Sheet اصلی تغییر نمی‌کند. از T-396 به‌عنوان baseline استفاده کن و از جمع‌آوری تکی FX-009 تا FX-018 صرف‌نظر کن.
- **آخرین ممیزی Adapter:** Execution 3125، 18/20 کنترل ساختاری پاس، 21 یافته و 11 blocker؛ [شواهد](../backups/fx_adapter_fixture_audit_execution3125_2026-10-22.json). این نتیجه runtime PASS نیست.

## تصمیم فعلی — ساده‌سازی روند تست Adapter

- با دریافت FX-001 تا FX-008، درخواست ردیف‌های باقی‌ماندهٔ Gemini را متوقف کردیم؛ جمع‌آوری ده Fixture دیگر به‌صورت رفت‌وبرگشت‌های جدا، قبل از تثبیت schema ارزش کافی ندارد.
- **شواهد آخر:** [Execution 3125](../backups/fx_adapter_fixture_audit_execution3125_2026-10-22.json): 18/20 assertion ساختاری پاس، 21 یافته و 11 blocker؛ تست runtime Adapter نیست.
- **اقدام بعدی:** [تصمیم استفاده از T-396 به‌عنوان baseline](35_DECISION_STOP_FIXTURE_HARVEST_USE_T396_BASELINE_2026-10-22.md). ابتدا schema canonical را یک‌بار مشخص کن، سپس فقط regressionهای واقعاً کم‌پوشش را در یک harness no-I/O تجمیع‌شده اجرا کن. هیچ workflow اصلی یا شیتی تغییر نکند.

## وضعیت جاری Fixture Adapter تا FX-006

- **گام بعد:** read-back فقط‌خواندنی FX-007 و FX-008 طبق [پرامپت #31](31_GEMINI_READBACK_ADAPTER_FIXTURE_PACK_BATCH_PROMPT.md)، سپس دو‌تا‌دو‌تا تا FX-018.
- **ممیزی اجرای 3122:** [شواهد JSON](../backups/fx_adapter_fixture_audit_execution3122_2026-10-22.json) و [گزارش یافته‌ها](33_ADAPTER_FIXTURE_AUDIT_FX001_FX006_2026-10-22.md). 12/14 کنترل ساختاری پاس؛ 15 یافته، 9 blocker؛ هنوز تست runtime Adapter نیست.
- **شکاف اصلی در FX-005/006:** ورودی حاوی تاریخچهٔ لازم برای تست 5-turn یا رکورد ناقص TURN_SYN_301 نیست؛ پس expected history از input قابل تولید/تأیید نیست. `Response_Status=sent` نیز بدون شواهد پاسخ آمده و User_ID به Customer_ID نگاشت نشده است.
- قرارداد canonical باید با T-396 یکسان‌سازی شود و context rejected نباید برای Agent بعدی مصرف‌پذیر باشد، پیش از آن‌که actual-vs-expected runtime comparator ساخته شود.

## مرحلهٔ فعلی: استخراج دو ردیفی و ممیزی قرارداد Adapter

- **پرامپت #31 — [read-back دو ردیفی Fixture Pack](31_GEMINI_READBACK_ADAPTER_FIXTURE_PACK_BATCH_PROMPT.md):** فقط FX-005 و FX-006 را از تب موجود، مستقیم و فقط‌خواندنی از Google Sheets برگردان؛ سپس با فرمان «ادامهٔ read-back #31» هر بار دو ردیف بعدی را تا FX-018 بگیر. خروجی ۱۸ ردیف در یک پاسخ قبلاً در FX-005 قطع شد.
- **ممیزی جزئی FX-001 تا FX-004:** [گزارش یافته‌ها و blockerها](32_PARTIAL_ADAPTER_FIXTURE_CONTRACT_AUDIT_2026-10-22.md)، شواهد اجرای ایزوله: [Execution 3114](../backups/fx_adapter_fixture_partial_audit_execution3114_2026-10-22.json). این یک fixture-contract audit با no-I/O است، نه تست اجرای Adapter.
- پیش از actual-vs-expected runtime comparison باید پنج blocker بسته شود: context پر در FX-002/FX-004 با status ردشده؛ `Response_Status=sent` بدون شواهد در FX-003؛ تناقض شمارش ACCEPTED؛ اختلاف قرارداد schema با T-396. موارد دِداپ current inbound، نگاشت User_ID به Customer_ID، ردیف decoy چندمستاجری و منبع‌گذاری intent/needs هم ثبت شده‌اند.

## مرحلهٔ بعد: استخراج محتوای واقعی Fixture Pack

- **پرامپت #30 — [استخراج فقط‌خواندنی ۱۸ ردیف موجود](30_GEMINI_READBACK_ADAPTER_FIXTURE_PACK_PROMPT.md):** گزارش #29 وجود تب و ۱۸ ردیف را اعلام کرده، اما مقادیر واقعی سلول‌ها را تحویل نداده است. این پرامپت همان تب را مستقیم از Sheets می‌خواند و هر ۱۷ فیلد را در سه آرایهٔ JSON برمی‌گرداند؛ هیچ تغییری در Sheets انجام نمی‌دهد و به مسیر محلی CSV وابسته نیست.
- خطای `FileNotFoundError` قبلی فقط به مسیر محلیِ پیدا‌نشده مربوط است؛ نه اثبات خرابی تب Google Sheets است و نه اثبات موفقیت read-back.
- بعد از دریافت ردیف‌های واقعی، آن‌ها را در یک harness جدا و no-I/O اجرا و actual را با expected مقایسه کن. هیچ runtime PASS از گزارش Gemini نتیجه نگیرد.

## مرحلهٔ بعد: دادهٔ Adapter قابل اجرای واقعی

- **پرامپت #29 — [ساخت Adapter Fixture Pack](29_GEMINI_BUILD_ADAPTER_FIXTURE_PACK_PROMPT.md):** یک تب تازه با حداقل ۱۸ مورد کامل JSON ورودی/خروجی موردانتظار بساز تا بعداً در هارنس n8n قابل اجرا و مقایسه باشد. گزارش تعداد PASS به‌تنهایی کافی نیست.

## ادامهٔ عملی بعد از ممیزی

- **پرامپت #28 — ساخت fixture واقعی برای Canonical Adapter:** [28_GEMINI_BUILD_CANONICAL_ADAPTER_FIXTURE_PROMPT.md](28_GEMINI_BUILD_CANONICAL_ADAPTER_FIXTURE_PROMPT.md). این پرامپت از Gemini می‌خواهد چهار تب TEST_ تازه را ایجاد و پر کند، نه اینکه صرفاً گزارش بدهد. تب‌های اصلی و TEST_های قبلی باید دست‌نخورده بمانند.
- یافتهٔ blocker هدرهای تکراری: [27_GEMINI_HEADER_RECONCILIATION_FINDINGS_2026-10-21.md](27_GEMINI_HEADER_RECONCILIATION_FINDINGS_2026-10-21.md).

# مشخصات مستقل فاز تکمیل CRM هوشمند

**وضعیت:** DRAFT — نیازمندی‌ها و backlog تجمیع شده‌اند؛ نگاشت فیزیکی داده و پذیرش کامل dataset هنوز باز است، بنابراین آمادهٔ تغییر workflow یا شیت عملیاتی نیست.  
**آخرین به‌روزرسانی:** 2026-10-21  
**مخزن:** n8n-crm-project-memory (مخزن حافظه و مستندات، جدا از Workflowهای اجرایی n8n)

این پوشه محل مستقل نگه‌داری اهداف، نیازمندی‌ها، طراحی داده، فهرست تسک‌ها، معیارهای پذیرش و تصمیم‌های معماری فاز است. اهداف تکمیلی مالک و نقشهٔ اولیهٔ فازها در 08_OWNER_GOALS_AND_PHASE_MAP.md گردآوری شده‌اند؛ این نقشه همچنان DRAFT است. این مستندات، مشخصات محصول/فاز هستند؛ جایگزین وضعیت زندهٔ n8n، شواهد execution یا مستندات فنی موجود نمی‌شوند. آخرین گزارش Gemini برای شیت و وضعیت شکاف‌های باقی‌مانده در `24_GEMINI_SHEETS_AUDIT_REPORT_2026-10-21.md` ثبت شده است؛ دقیق‌ترین قدم بعدی، پرامپت `25_GEMINI_FOLLOWUP_HEADER_AND_TEST_QA_PROMPT.md` است.

## ترتیب مطالعه

1. [Scope and Goals](01_SCOPE_AND_GOALS.md) — اهداف تأییدشده، محدوده و مواردی که هنوز باید از مالک پروژه تأیید شوند.
2. [Customer Data and Memory Model](02_CUSTOMER_DATA_AND_MEMORY_MODEL.md) — مدل پیشنهادی شیت، تاریخچه، حافظهٔ پایدار، خلاصهٔ گفتگو و پنجرهٔ کوتاه.
3. [Task Backlog and Acceptance](03_TASK_BACKLOG_AND_ACCEPTANCE.md) — برنامهٔ تسک‌ها، وابستگی‌ها و شرایط پذیرش نسخهٔ قابل تحویل.
4. [Gemini Sheet Audit Prompt](04_GEMINI_SHEETS_AUDIT_PROMPT.md) — پرامپت ممیزی فقط‌خواندنی شیت واقعی.
5. [Decisions and Open Questions](05_DECISIONS_AND_OPEN_QUESTIONS.md) — تصمیم‌های ثبت‌شده و مواردی که هنوز نباید درباره‌شان حدس زد.
6. [Gemini Audit Review](06_GEMINI_AUDIT_REVIEW_2026-10-20.md) — ارزیابی گزارش‌های دریافت‌شده و محدودیت‌های ممیزی فقط‌خواندنی.
7. [Synthetic Dataset Plan — Draft](07_SYNTHETIC_DATASET_PLAN_DRAFT.md) — طرح مقدماتی دادهٔ مصنوعی 30روزه، روابط و ماتریس سناریوها.
8. [Owner Goals and Phase Map](08_OWNER_GOALS_AND_PHASE_MAP.md) — اهداف کلی، نقشهٔ فاز 1/2/4 و موارد باز.
9. [Requirements Traceability and Release Plan](09_REQUIREMENTS_TRACEABILITY_AND_RELEASE_PLAN.md) — اولویت‌های پیشنهادی، وابستگی‌ها، Gateها و نگاشت هدف به تسک/شواهد.
10. [Phase 1 Test Status and Next Matrix](10_PHASE1_TEST_STATUS_AND_NEXT_MATRIX.md) — نگاشت تست‌های قدیمی به A–F، شکاف‌های باز، موارد مسدود و قدم بعدی بدون تکرار PASSهای قبلی.
11. [Live Workflow Read-only Audit](11_LIVE_WORKFLOW_READONLY_AUDIT_2026-10-20.md) — وضعیت metadata/گراف فازهای 1/2/4 و شکاف‌های اجرایی قابل مشاهده.
12. [Data Persistence Contract — Draft](12_DATA_PERSISTENCE_CONTRACT_DRAFT.md) — قرارداد پیشنهادی conversation log، customer state، idempotency، delivery و recovery.
13. [T-391 Synthetic Persistence Harness](13_T391_SYNTHETIC_PERSISTENCE_CONTRACT_HARNESS.md) — طرح/شواهد تست قراردادی در حافظهٔ مصنوعی، بدون I/O.
14. [CRM_Final to Canonical Field Map — Draft](14_CRM_FINAL_TO_CANONICAL_FIELD_MAP_DRAFT.md) — نگاشت پیشنهادی 49 هدر به event/state/derived/optional fields، بدون تغییر شیت.
15. [T-391 Execution Evidence](../backups/crm_persistence_contract_harness_t391_execution3017_2026-10-20.json) — خلاصهٔ execution 3017 و assertionهای مصنوعی.
16. [T-392 Indexer Mode Guard Harness](15_T392_INDEXER_MODE_GUARD_HARNESS.md) — طرح و معیار پذیرش تست synthetic برای fail-closed mode/domain؛ بدون تماس زنده با Product Indexer.
17. [T-393 Active Loader Behavior Reproduction](16_T393_ACTIVE_LOADER_BEHAVIOR_REPRODUCTION.md) — تست جداگانهٔ کپی کد loader فعال با ورودی ساختگی، بدون HTTP/Qdrant.
18. [T-393 Execution Evidence](../backups/product_indexer_loader_t393_execution3019_2026-10-20.json) — خروجی واقعی اجرای 3019 و چهار assertion case.

## قوانین مهم این پوشه

- نیازمندی تأییدشده را از پیشنهاد، استنباط و ایدهٔ آینده جدا نگه دارید.
- تست ساختاری، تست یک Agent، تست کل مسیر و آمادگی برای production چهار وضعیت جدا هستند.
- GitHub مخزن طراحی، کد/اسناد و شواهد است؛ خود GitHub پایگاه‌دادهٔ عملیاتی مشتریان نیست.
- Google Sheets را تا تمام‌شدن ممیزی و تأیید طرح داده تغییر ندهید. مرحلهٔ فعلی فقط خواندن ساختار موجود و تهیهٔ گزارش است.
- هیچ رمز، API key، credential export یا اطلاعات شناسایی‌کنندهٔ مشتری در این پوشه ثبت نشود.
- نهایی‌شدن مشخصات به معنی تغییر خودکار n8n نیست. پس از تأیید مالک، هر تسک باید جداگانه پیاده‌سازی، آزمایش و ثبت شود.

## هدف تحویل

پس از بسته‌شدن نیازمندی‌ها و تسک‌ها، یک بستهٔ نسخهٔ قابل انتقال به مالک آماده می‌شود: Workflow JSONهای نسخه‌بندی‌شده و sanitized، تنظیمات/قراردادهای لازم، مجموعه تست و نتایج، چک‌لیست استقرار، روش بازگشت، محدودیت‌های شناخته‌شده و دستورالعمل تست دستی مالک. نسخهٔ نهایی این فاز به‌صورت خودکار فعال یا منتشر نمی‌شود؛ مالک آن را در محیط خودش import و آزمایش خواهد کرد.

## ارتباط با اسناد عملیاتی

- وضعیت جاری و checkpoint: [CURRENT_STATE.md](../CURRENT_STATE.md)
- اقدام بعدی پروژه: [NEXT_ACTION.md](../NEXT_ACTION.md)
- نقشهٔ پاسخ‌گویی و تست‌های باقیمانده: [ANSWER_SYSTEM_COMPLETION_ROADMAP.md](../ANSWER_SYSTEM_COMPLETION_ROADMAP.md)
- قوانین اجرای امن و دیباگ: [AI_RULES.md](../AI_RULES.md)

این پوشه فعلاً یک مشخصات زنده و قابل تکمیل است، نه ادعای اینکه همهٔ اهداف پروژه مشخص یا همهٔ تسک‌ها آمادهٔ اجرا شده‌اند.

18. [INDEX-001 Fail-Closed Candidate Design](17_INDEXER_FAIL_CLOSED_CANDIDATE_DESIGN.md) — طرح اصلاح candidate، قرارداد مسیرهای search/index و معیارهای T-394؛ بدون تغییر live.

19. [Gemini Read-only Tab Reconciliation Prompt](18_GEMINI_TAB_RECONCILIATION_PROMPT.md) — پرامپت فقط‌خواندنی برای حل اختلاف نام تب‌های گزارش‌شده توسط Gemini و ارجاعات ذخیره‌شده در n8n.

20. [T-395 Multi-business State Routing Harness](19_T395_MULTI_BUSINESS_STATE_ROUTING_HARNESS.md) — برنامهٔ تست مصنوعی برای business config selection و جداسازی Customer_State.

21. [T-395 Execution Evidence](../backups/multi_business_routing_t395_execution3020_2026-10-21.json) — نتیجهٔ آزمون قرارداد چندکسب‌وکاری، Execution 3020.

21. [T-396 Legacy Customer Context Adapter Harness](20_T396_LEGACY_CUSTOMER_CONTEXT_ADAPTER_HARNESS.md) — قرارداد مصنوعی تبدیل لاگ تخت به context استاندارد، بدون شیت یا I/O.

22. [Phase Completion Traceability](21_PHASE_COMPLETION_TRACEABILITY.md) — اهداف کلان، تست‌های واقعی، gapهای پیاده‌سازی و وابستگی‌های باقی‌مانده برای Phase 1/2/4.

23. [T-396 Execution Evidence](../backups/legacy_customer_context_adapter_t396_execution3021_2026-10-21.json) — نتیجهٔ واقعی 15 سناریو و 41 assertion برای قرارداد adapter، بدون I/O.

24. [Master Goal & Task Closure Plan](22_MASTER_GOAL_AND_TASK_CLOSURE_PLAN.md) — رجیستر جامع اهداف، اولویت‌ها، وضعیت همهٔ گروه‌های تسک، inventory تست‌های باقی‌مانده، blockerها و Gateهای تحویل.

25. [Gemini Sheets Audit + Synthetic Dataset Prompt](23_GEMINI_SHEETS_AUDIT_AND_SYNTHETIC_DATASET_PROMPT.md) — پرامپت مرحله‌ای برای inventory فقط‌خواندنی تب‌های واقعی و ساخت دادهٔ کاملاً مصنوعی در تب‌های TEST_ جدا، بدون تغییر شیت‌های قبلی.

26. [Gemini Sheets Audit Report](24_GEMINI_SHEETS_AUDIT_REPORT_2026-10-21.md) — گزارش دریافتی کاربر از Gemini دربارهٔ شش تب اولیه، شمارش‌ها و ۹ تب TEST؛ محدودیت‌های شواهد نیز ثبت شده است.

27. [Gemini Follow-up Header & Test QA Prompt](25_GEMINI_FOLLOWUP_HEADER_AND_TEST_QA_PROMPT.md) — پرامپت قبلی برای exact ordered headers و QA scoreboard.

28. [Gemini Exact Header Inventory Prompt](26_GEMINI_EXACT_HEADER_INVENTORY_PROMPT.md) — درخواست فقط‌خواندنی فهرست لفظی و مرتب headerهای همهٔ تب‌ها و فهرست assertionهای ۴۷ کنترل QA.
