# فهرست تسک‌ها و معیارهای پذیرش فاز

**وضعیت:** BASELINE RECONCILED — اهداف اعلام‌شدهٔ مالک با اسناد و شواهد موجود تطبیق و deduplicate شده‌اند؛ اولویت‌ها/فازها در `phase-specification/22_MASTER_GOAL_AND_TASK_CLOSURE_PLAN.md` متمرکز شده‌اند. اجرای تسک‌ها، نگاشت فیزیکی داده و آماده‌بودن برای release همچنان باز است.  
**قاعده:** تسکِ طراحی، تسکِ پیاده‌سازی و تسکِ آزمون جدا ثبت می‌شوند. PASS محدود به دامنهٔ همان تست است.

## گروه 0 — تثبیت نیازمندی و منبع داده

### SPEC-001 — گردآوری اهداف مالک
وضعیت: RECONCILED_BASELINE — اهداف مالک با اسناد قبلی تطبیق داده شده و شناسه‌های G1–G19، اولویت پیشنهادی، تسک‌های مرتبط و معیارهای خروج در سند 22 ثبت شده‌اند.  
اقدام باقی‌مانده: حفظ ارتباط هر تغییر scope با شناسهٔ هدف و تسک؛ فاز 3 تا تعریف صریح مالک باز می‌ماند.  
پذیرش: هیچ هدف شناخته‌شده‌ای بدون اولویت، تسک/تصمیم، معیار پذیرش یا blocker ثبت‌نشده نماند؛ این وضعیت به‌معنی اجرای کامل نیازمندی‌ها نیست.

### DATA-001 — ممیزی فقط‌خواندنی شیت‌های آزمایشی با Gemini
وضعیت: PARTIAL — گزارش جدید Gemini در `phase-specification/24_GEMINI_SHEETS_AUDIT_REPORT_2026-10-21.md` شش تب اولیه، شمار ستون‌ها/ردیف‌ها و نام‌های مورد اختلاف را گزارش کرده است؛ بااین‌حال headerهای دقیق و مرتب همهٔ تب‌های اصلی و شمارش‌های کیفیت سراسری هنوز ارائه نشده‌اند.  
محدوده: شیت‌های فعلی بذر تست‌اند، نه schema نهایی؛ Gemini فقط Google Sheets را دیده و دربارهٔ n8n ادعایی نمی‌کند.  
پذیرش باقیمانده: headerهای دقیق و ordered، کیفیت ساختاری با شمارش‌ها، محدودیت پوشش تمام ردیف‌ها و تفکیک مشاهده/استنباط/پیشنهاد. پرامپت پیگیری: `phase-specification/25_GEMINI_FOLLOWUP_HEADER_AND_TEST_QA_PROMPT.md`.

### DATA-002 — تعریف مرجع داده برای هر فیلد
وضعیت: OPEN_SOURCE_OF_TRUTH_AND_FIELD_SEMANTICS — inventory اولیه تا حدی گزارش شده، اما معنای فیزیکی headerها، منبع قطعی دادهٔ محصولات و نقش شیت در برابر storage/index هنوز روشن نیست.  
پذیرش: برای هر داده، منبع اصلی تعیین شود: شیت مرجع، تاریخچهٔ تعامل، Qdrant index مشتق‌شده، حافظهٔ مشتق‌شده یا مقدار محاسباتی؛ تعارض، تازگی، مالکیت و سیاست update/reindex مشخص شود.

### DATA-003 — طراحی بستهٔ دادهٔ مصنوعی یک‌ماهه
وضعیت: SYNTHETIC_LAYER_CREATED_REPORTED; DETAILED_SCHEMA_QA_PENDING — طبق گزارش Gemini مورخ 2026-10-21، ۹ تب TEST_ با دو کسب‌وکار، ۸ مشتری، ۲۴ تبادل، ۸ محصول، ۸ خدمت/دوره، ۱۰ تراکنش و ۱۸ سناریو ایجاد شده‌اند. گزارش، کلیدها، foreign keyها، tenant isolation، تاریخ/تحویل و عدم تغییر تب‌های اولیه را PASS اعلام می‌کند؛ این‌ها فعلاً گزارش‌شده‌اند، نه مستقلاً خوانده‌شده.  
اقدام باقیمانده: exact header names/order و شمارش عددی QA را با `phase-specification/25_GEMINI_FOLLOWUP_HEADER_AND_TEST_QA_PROMPT.md` دریافت کن.  
پذیرش نهایی: schema دقیق با قرارداد هدف match شود؛ شمارش QA و خطاهای اصلاح‌شده شفاف باشد؛ زمان‌ها، references، status semantics و سناریوها با IDs مصنوعی و بدون cross-business leakage تأیید شوند؛ هیچ تب اصلی تغییر نکند.



### DATA-001A — رفع تناقض‌های inventory شیت
وضعیت: CLOSED — تناقض‌های گزارش رفع شد؛ محدودیت پوشش ردیف‌ها ثبت شد  
نتیجه: تعداد header برابر 49؛ تب داده‌دار CRM_Final؛ Sheet1 در فایل گزارش‌شده وجود ندارد؛ datetimeهای نمونه با +03:30 از date-only جدا شدند؛ duplicate check فقط نمونه‌ای است. این بستن تسک، DATA-001 را به PASS کامل تبدیل نمی‌کند.  
## گروه 1 — قرارداد داده و حافظهٔ مشتری

### MEM-001 — قرارداد canonical fieldها
پذیرش: نام واحد هر فیلد، نوع/shape، کلید مشتری، tenant/business/channel boundary و قواعد null/empty/missing/error مستند و validate شوند.

### MEM-002 — تفکیک وضعیت مشتری از تاریخچهٔ turnها
پذیرش: یک رکورد وضعیت به‌ازای کلید مشتری تعیین‌شده؛ تاریخچهٔ تعامل جدا؛ هیچ lookup مبهمی با اولین ردیف اتفاقی حل نشود.

### MEM-003 — نگهداری turn شامل پیام و پاسخ
پذیرش: User_Message و Assistant_Response با Turn_ID یکتا، زمان، وضعیت پردازش/تحویل و idempotency key به هم مرتبط باشند؛ پاسخ ارسال‌نشده sent نشود.

### MEM-004 — به‌روزرسانی امن خلاصه‌ها
پذیرش: Memory_Summary و Conversation_Summary/Current_State بعد از پاسخ موفق roll forward شوند؛ retry همان inbound باعث دو بار افزودن fact/turn نشود؛ failure وضعیت ارسال را جعل نکند.

### MEM-005 — پنجرهٔ اخیر
پذیرش: ۵ تبادل قبلی به‌ترتیب زمانی انتخاب شوند؛ هر item شامل پیام مشتری و پاسخ متناظر؛ پیام فعلی جدا باشد؛ ۱۰ فقط در تست مقایسه‌ای استفاده شود.

### MEM-006 — provenance، تعارض و خلاصهٔ فشرده
پذیرش: دادهٔ صریح/استنباطی، زمان و منبع تفکیک؛ ترجیح قدیمی/متعارض بی‌صدا overwrite نشود؛ خلاصه کوتاه بماند و fact مهم بیرون از window را با source_turn_id حفظ کند.

## گروه 2 — کیفیت پاسخ و بازیابی

### ANS-001 — قرارداد ورودی/خروجی هر domain
پذیرش: task دارای domain/task_type/mission/filters معتبر باشد؛ فیلتر صریح مشتری از بین نرود؛ domain اضافه/حذف نشود مگر طبق قرارداد.

### ANS-002 — صحت Product/Service/CRM retrieval
پذیرش: query/filter دقیق، نتیجهٔ معتبر، نتیجهٔ خالی و خطای منبع از هم تفکیک شوند؛ شرط موجودی/سازگاری یا وضعیت خدمت از رکورد دیگری قرض گرفته نشود.

### ANS-003 — جمع‌آوری evidence و unresolved
پذیرش: فقط فیلدهای حاضر/واقعاً خوانده‌شده به‌عنوان evidence ثبت شوند؛ missing، null، empty و retrieval error معنای جدا داشته باشند؛ unresolved تکراری/عمومی در کنار مورد دقیق باقی نماند.

### ANS-004 — Response Guard
پذیرش: کنترل‌های مثبت و منفی برای ترکیب چند domain، فیلدهای ناقص، contradictory evidence، رکورد نامرتبط، موجودی/availability، قیمت/مدت، empty/error و خروجی ناقص writer اجرا شوند.

### ANS-005 — Caller orchestration
پذیرش: success/empty/error/transport error هر subworkflow به‌شکل ایزوله و قابل اثبات آزمایش شود؛ تست از parent واقعی به HTTP gateway زنده نرسد.

## گروه 3 — زمینه و مصرف توکن

### CTX-001 — بررسی prompt projectionها
پذیرش: مشخص شود هر Agent واقعاً چه بخشی از Memory_Summary، Conversation_Summary، Recent_Turns و Current_Message را می‌بیند؛ window config با slice محدودکنندهٔ بعدی اشتباه نشود.

### CTX-002 — حل ارجاع‌های نزدیک
پذیرش: عبارت‌هایی مثل «اون یکی»، «همون قبلی»، «قیمتش» وقتی مرجع در ۱ تا ۵ تبادل اخیر دیده می‌شود، با شواهد و بدون حدس درست حل شود.

### CTX-003 — کنترل بیرون از پنجره
پذیرش: اگر مرجع خارج از history window و در خلاصهٔ قابل‌اعتماد نیست، سیستم clarification بدهد، نه اینکه گزینه بسازد.

### TOK-001 — ثبت token usage واقعی
پذیرش: برای هر فراخوانی مدل، model ID/version، prompt tokens، completion tokens، total tokens، finish reason و وضعیت خطا ثبت شود، در صورت ارائهٔ provider usage. character count فقط proxy نامیده شود.

### TOK-002 — مقایسهٔ پنجره/خلاصه/پروژکشن
پذیرش: با ورودی/مدل/وظیفه ثابت، ۵ و ۱۰ تبادل یا خلاصهٔ کوتاه/بلند مقایسه شوند؛ دقت، evidence، clarification، token usage و خطا کنار هم گزارش شوند.

### TOK-003 — کنترل بودجهٔ کل
پذیرش: مصرف تمام agent callها در یک turn و فضای لازم برای جواب نهایی اندازه‌گیری شود؛ timeout/quota/rate-limit و fallback ایمن تست شود.

## گروه 4 — ایزوله‌سازی، یکپارچه‌سازی و تحویل

### QA-001 — ساخت fixture مصنوعی قابل تکرار
پذیرش: مشتری جدید/قدیمی، تاریخچه، preference، پیام با ارجاع، missing field، duplicate inbound، شکست تحویل و دو کسب‌وکار مجزا را پوشش دهد؛ هیچ PII واقعی در fixture نباشد.

### QA-002 — تست مسیر کامل ایزوله
پذیرش: ورودی → validation → planner → task generation → retrieval stubs → response evidence/writer/guard → mock delivery acknowledgement → memory update؛ هیچ live HTTP، message sender یا data write واقعی اجرا نشود.

### QA-003 — rollback و regression
پذیرش: قبل/بعد نسخه ثبت شود، cleanup/read-back انجام شود و تست‌های قبلی مرتبط دوباره شکسته نشده باشند.

### REL-001 — بستهٔ نسخهٔ قابل تست توسط مالک
پذیرش: exports sanitized، نسخه‌ها، credential placeholders، variable/connection checklist، تست‌های pass/fail، محدودیت‌های باقیمانده، import instructions و rollback آماده باشد.

### REL-002 — پذیرش تست دستی مالک
پذیرش: مالک نسخه را در محیط خودش import کند و checklist توافق‌شده را اجرا کند. این کار بعد از آماده‌شدن بسته است؛ هیچ تولیدی از سمت این پروژه فعال/منتشر نشود.


## گروه 5 — اهداف عمومی، کانال‌ها، فاز 2 و فاز 4

### GEN-001 — قرارداد عمومی چندکسب‌وکاری
وضعیت: PLANNED  
پذیرش: یک fixture حداقل دو کسب‌وکار را پوشش دهد؛ داده، سیاست‌ها، کاتالوگ، لحن، retrieval و state بین دو Business_ID نشت نکند و منطق به یک vertical hard-code نشده باشد.

### ANS-006 — پوشش چندبخشی سؤال و پاسخ grounded
وضعیت: PLANNED  
پذیرش: پرسش تک‌بخشی و چندبخشی به domain/taskهای لازم شکسته شود؛ پاسخ بخش‌های دارای evidence را بدهد، موارد نامعلوم/خطادار را جداگانه مشخص کند و ادعای بدون پشتوانه نسازد.

### TONE-001 — پاسخ متناسب با هر مشتری/برند
وضعیت: PLANNED  
پذیرش: fixtureهای explicit preference (کوتاه/مفصل، رسمی/صمیمی)، preference نامعلوم و preference متعارض تست شوند؛ پاسخ مناسب باشد، اما inference به‌عنوان fact پایدار ذخیره نشود.

### STATE-001 — تشخیص وضعیت و واکنش مناسب در Phase 1
وضعیت: PLANNED  
پذیرش: customer stage، مسئلهٔ باز/حل‌شده، اعتراض یا شکایت، نیاز به شفاف‌سازی و نیاز احتمالی به انسان از روی evidence تشخیص داده شود؛ پاسخ/وضعیت باهم تناقض نداشته باشند. تحلیل عمیق‌تر asynchronous در Phase 2 جدا نگه داشته شود.

### DATA-004 — قرارداد امن ثبت و به‌روزرسانی دادهٔ ضروری
وضعیت: IMPLEMENTATION_GAP_CONFIRMED_BY_READ_ONLY_GRAPH_AUDIT — contract/harness first  
پذیرش: message/turn به history افزوده شود؛ آخرین زمان‌ها و state طبق قرارداد update شوند؛ fact جدید append یا fact قبلی با قواعد صریح supersede شود؛ source/time/status نگه داشته شود؛ retry duplicate نسازد؛ delivered/sent بدون acknowledgment ثبت نشود. تست فقط fixture/mock write داشته باشد.

### RET-001 — تکمیل معیارهای Qdrant و ارزیابی SQL hybrid
وضعیت: DEPENDS_ON_EXISTING_QDRANT_WORK  
پذیرش: کیفیت semantic retrieval و structured filtering با target ranking/precision و سناریوهای no-match/error سنجیده شود. سپس queryهای دقیق/structured در مقایسه با Qdrant به‌تنهایی ارزیابی شوند؛ SQL فقط اگر کیفیت/latency یا هزینه را بهتر کند اضافه شود. وضعیت اتصال live در این task باید مستقل بررسی شود.

### CHN-001 — قرارداد آداپتور چندکاناله
وضعیت: PLANNED — rollout order OPEN  
پذیرش: inbound/outbound contract، نگاشت platform user ID، thread/message ID، timestamp، delivery status، retry و opt-out تعریف شود. Telegram و Instagram در فهرست کانال‌های هدف باشند؛ کانال اولِ release توسط مالک تعیین شود. تست‌ها از mock connector استفاده کنند.

### PERF-001 — کیفیت، توکن و latency در سطح کل turn
وضعیت: PLANNED  
پذیرش: برای هر Agent و کل turn مدل/نسخه، prompt/completion/total tokens در صورت دسترسی provider، latency، failure/retry و معیار کیفیت ثبت شود؛ context projectionها حداقل لازم باشند؛ تغییر معماری فقط با مقایسهٔ کنترل‌شده و حفظ کیفیت پذیرفته شود.

### PH2-001 — Workflow تحلیل پس از ثبت داده
وضعیت: LIVE_READ_ONLY_REVIEWED_INACTIVE — مسیر تحلیل بخشی دارد؛ history persistence فعلاً disconnected است  
پذیرش: trigger فقط پس از تکمیل Phase 1 و ثبت موفق داده فعال شود؛ پردازش تکراری idempotent باشد؛ خروجی تحلیل ساخت‌یافته با source/time/version تولید شود؛ inference از fact صریح جدا بماند؛ failure به history/پاسخ موفق قبلی آسیب نزند؛ خروجی برای پاسخ بعدی قابل خواندن باشد. اثر روی latency پاسخ فعلی سنجیده شود.

### PH4-001 — پیام‌های ازپیش‌تعیین‌شده پس از خرید
وضعیت: LIVE_READ_ONLY_REVIEWED_INACTIVE — queue/safety branches وجود دارند؛ outbound sender در node inventory مشاهده نشد  
پذیرش: خرید حضوری و آنلاین و ورودی‌های لازم به trigger/template درست نگاشت شوند؛ consent/opt-out، channel, scheduling، idempotency، retry و delivery acknowledgment رعایت شوند؛ تست فقط synthetic/mock باشد و هیچ پیام واقعی ارسال نشود. این task از تحویل Phase 1 جداگانه مدیریت شود.

### AI-CO-001 — ثبت و ارزیابی پیشنهادهای تکمیلی AI
وضعیت: PROCESS_REQUIREMENT  
پذیرش: هنگام طراحی taskها، پیشنهادهای بهبود با دلیل، ارزش، هزینه/ریسک، وابستگی و اولویت ارائه شوند؛ پیشنهادها از تصمیم‌های مالک جدا ثبت شوند و هیچ تغییر اجرایی بدون مجوز اعمال نشود.


## کاندیداهای آینده، جدا از حداقل نسخهٔ پاسخ‌گویی

Insight Analyzer، Follow-up Manager، Knowledge Gap Finder، Channel Tracker، گزارش مدیریتی، تشخیص hot lead و تحلیل اعتراض‌های تکراری. این‌ها فقط پس از تأیید دامنه توسط مالک از Future به Must/Should منتقل می‌شوند.

## معیار پایان

- همهٔ Must-haveهای تأییدشده دارای خروجی و معیار پذیرش باشند.
- هیچ مورد BLOCKED بی‌تصمیم و بدون توضیح باقی نماند.
- خطاهای ابزار و rate-limit به‌عنوان PASS ثبت نشوند.
- همهٔ تست‌های مهم positive و negative باشند.
- token usage واقعی تا جایی که provider گزارش می‌دهد ثبت شده باشد.
- گراف/نسخهٔ workflow و cleanup از روی live read-back تأیید شود.
- بستهٔ قابل تست مالک آماده باشد و workflow production فعال/منتشر نشود.



## Prioritization and completion rules (2026-10-20)

The proposed Must/Should/Conditional/Future classification, delivery gates, state persistence contract, performance metrics and traceability map are in [09_REQUIREMENTS_TRACEABILITY_AND_RELEASE_PLAN.md](09_REQUIREMENTS_TRACEABILITY_AND_RELEASE_PLAN.md). The status of the existing A–F test inventory and the non-duplicative next test candidate are in [10_PHASE1_TEST_STATUS_AND_NEXT_MATRIX.md](10_PHASE1_TEST_STATUS_AND_NEXT_MATRIX.md). Use these two docs as the planning crosswalk; detailed node test cases remain here and in the current test index.

### Additional tasks identified by the owner-goal reconciliation

### CHN-002 — Telegram adapter and staged integration
Priority proposal: SHOULD for connector rollout; channel-neutral adapter contract CHN-001 is Phase 1 MUST.  
Acceptance: canonical inbound mapping, platform/user/thread/message IDs, timestamps, permitted update types, opt-out, rate limits, delivery receipt, idempotent retry and mock tests. Any real connector test needs separate authorization and approved credentials.

### CHN-003 — Instagram adapter and staged integration
Priority proposal: SHOULD for connector rollout; channel-neutral adapter contract CHN-001 is Phase 1 MUST.  
Acceptance: verify platform capabilities and permissions first; define supported message types, identity/thread mapping, status/retry and opt-out; mock tests must prove failure handling. Do not assume Telegram and Instagram expose identical capabilities.

### PH2-002 — Structured analysis output contract
Priority proposal: MUST for Phase 2, gated by Phase 1 reliable persistence.  
Acceptance: analysis output schema includes entity/customer key, source event/version, computed_at, explicit-vs-inferred status, confidence or uncertainty where appropriate, fact references, expiry/supersession rule and fields used by Phase 1 response context.

### PH2-003 — Post-commit analysis trigger and retry
Priority proposal: MUST for Phase 2, gated by PH2-002.  
Acceptance: trigger fires only after the required Phase 1 commit; the same event is safe to retry; analysis failure does not undo or resend the delivered reply; stale analysis cannot overwrite a newer version; latency and utility to a later response are measured.

### PH4-002 — Purchase event and message-template mapping
Priority proposal: MUST for Phase 4.  
Acceptance: online and in-person purchase types have defined required inputs, missing-field behavior, deterministic template selection and test evidence for every branch.

### PH4-003 — Consent, deduplication and delivery safety
Priority proposal: MUST for Phase 4 before any actual send is permitted.  
Acceptance: opt-out and allowed-contact policy block sends correctly; event/message idempotency prevents duplicates; unknown delivery is not blindly retried; failure/retry and confirmed receipt are covered using mock delivery first.

### DATA-005 — Persistence failure and reconciliation
Priority proposal: MUST for Phase 1 persistence acceptance; implementation not started.  
Acceptance: synthetic cases cover write timeout, partial write, duplicate retry, delivery confirmed but state write failed, delivery unknown and recovery without sending a duplicate reply. Read-back and idempotency behavior are proven in an isolated harness.

### SEC-001 — Data minimization and business/channel isolation
Priority proposal: MUST for Phase 1.  
Acceptance: only fields necessary for reply/status are projected into an agent prompt; age/gender/city are omitted unless the use case requires them; test fixtures prove no cross-business or cross-channel identity/context leak; secrets remain in credentials/config rather than exports.



## Read-only graph audit 2026-10-20 — implementation gap confirmed

Reference: [11_LIVE_WORKFLOW_READONLY_AUDIT_2026-10-20.md](11_LIVE_WORKFLOW_READONLY_AUDIT_2026-10-20.md).

- **DATA-004/DATA-005:** the current 72-node main graph has Load Business Profile and Load Customer State Google Sheets nodes, but no visible per-turn append / customer-state update persistence path and no outbound sender node. Treat this as an implementation gap, not a test passed.
- **PH2-001/PH2-002/PH2-003:** phase 2 graph is inactive (20 nodes). Its analysis path ends at Build Data Adapter Contract (No I/O); Prepare Phase 2 History Record, IF History Record Ready? and the DataTable upsert are disconnected from that path; main graph does not call this workflow.
- **PH4-001/PH4-002/PH4-003:** phase 4 graph is inactive (148 nodes). Durable DataTable queue/review/safety branches exist, including actual DataTable mutations if executed, but no outbound sender node was found in the inspected inventory. Do not execute the whole workflow without branch isolation, synthetic IDs and cleanup/read-back.
- These are current draft-graph observations only; no workflow was executed or changed. Use the live workflow IDs/versions and exact gaps recorded in the audit document.


## DATA-PERSISTENCE-CONTRACT-2026-10-20 — قرارداد منطقی قبل از write path

مرجع: [12_DATA_PERSISTENCE_CONTRACT_DRAFT.md](12_DATA_PERSISTENCE_CONTRACT_DRAFT.md). Current graph audit confirms the main Phase 1 draft has no visible turn/state write path; this is not a completed feature.

ترتیب اجباری برای DATA-004 / DATA-005:
1. توافق بر Conversation_Log, Customer_State, identity mapping و lifecycle statuses.
2. ایجاد/تکمیل synthetic no-I/O harness برای append/upsert/idempotency/delivery-gated summary rollover.
3. PASS با assertions مثبت/منفی، then read-only comparison against main graph.
4. فقط بعد از پذیرش قرارداد/harness، برنامهٔ تغییر main workflow و Sheets physical mapping را بساز؛ همهٔ writeهای عملیاتی تا آن زمان ممنوع می‌مانند.


### DATA-006 — نگاشت هدرهای CRM_Final به فیلدهای کانونی
وضعیت: DRAFT_AVAILABLE — نام‌های tab و column counts گزارش شده‌اند؛ exact ordered header list برای CRM_Final و سایر تب‌ها باید در پیگیری Gemini دریافت و با map تطبیق داده شود. semantic/physical target mapping هنوز تأیید نشده است.  
مرجع: `phase-specification/14_CRM_FINAL_TO_CANONICAL_FIELD_MAP_DRAFT.md` و گزارش `phase-specification/24_GEMINI_SHEETS_AUDIT_REPORT_2026-10-21.md`.  
هدف: نگاشت هر 49 هدر گزارش‌شده دقیقاً یک‌بار به Conversation_Log، Customer_State، موجودیت مرتبط، فیلد مشتق‌شده، اختیاری یا مبهم؛ تشخیص فیلدهای ضروری lifecycle/identity/provenance که در headerهای گزارش‌شده نیستند.  
پذیرش: معنای source/time و صراحت/استنباط برای هر فیلد ثبت شود؛ تفاوت event history با current state روشن باشد؛ missing delivery status / channel/business identity / idempotency ثبت شود؛ هیچ Sheet یا workflow اجرایی تغییر نکند.


### DATA-007 — تعیین منبع حقیقت Product/Service و مسیر ورودی Indexer
وضعیت: OPEN — منبع اصلی هنوز از روی graph مشخص نشده است.  
شواهد فعلی: Product Lookup و Service Lookup به Search Webhookها POST می‌زنند؛ active Product Indexer یک Qdrant PUT route دارد، اما Google Sheets node مربوط به product در active graph غیرفعال است.  
اقدام: فقط read-only تعیین کن چه سامانه یا منبعی payloadهای index را تولید می‌کند، schema محصولات/خدمات کجاست، و برای هر فیلد کدام رکورد مرجع است. ابتدا active/draft تفاوت‌ها و callerهای مجاز را مستند کن؛ هیچ mode=index، HTTP Qdrant1 PUT، activation/deactivation یا workflow execution مجاز نیست.  
پذیرش: source of truth، input schema، collection mapping، update/reindex policy و مسئولیت‌های data freshness مستند شوند؛ Qdrant به‌عنوان index مشتق‌شده از منبع مرجع تفکیک شود؛ هیچ داده یا workflow در این مرحله تغییر نکند.


### INDEX-001 — Active Product Indexer must fail closed for missing/invalid mode
Priority proposal: HIGH / safety blocker for untrusted webhook inputs.  
Status: KNOWN_ACTIVE_GAP_REPRODUCED_IN_ISOLATED_COPY — no corrective change has been applied. See INDEX-002 and phase-specification/17_INDEXER_FAIL_CLOSED_CANDIDATE_DESIGN.md.  
Evidence: active Product Indexer version 38f32a65-5c5e-456c-b565-893d197fc7e6 is active=true, has a loader fallback default of index, and connects the index branch to HTTP Qdrant1 PUT. Search validators appear in draft but not in the inspected active graph. T-393 / Execution 3019 reproduced in an isolated copy of the exact loader source that missing mode and mode=lookup produce operation=index payloads; no endpoint or PUT was invoked.  
Acceptance after explicit authorization, in an isolated candidate only: missing mode, blank mode, unsupported mode, wrong domain and wrong collection reject before HTTP Qdrant1; explicit product/service mode=search stays on search only; active definition and version remain untouched; no publish/activate or live endpoint execution during test.


### INDEX-002 — Candidate design and T-394 acceptance
Status: DESIGN_DRAFT; no candidate workflow has been created.  
Reference: phase-specification/17_INDEXER_FAIL_CLOSED_CANDIDATE_DESIGN.md.  
Acceptance: exact active snapshot preserved; no default-to-index; explicit allowlisted mode; search routes search-only with server-derived domain/collection; ingestion separate and source/schema-authorized; invalid inputs terminate before any write-capable node; mock sink only; candidate stays inactive/unpublished. T-394 is planned only and must not be marked PASS before a candidate is tested.


#### DATA-007 evidence update (2026-10-21)
- Service Indexer mEad1xwhDxR63Mmg draft version 89159ab4-333b-4ce4-8897-b8aa861b9825 is inactive with no active version. It is configured to read Bale_CRM_Test / Services, build embedding text, and PUT points to Qdrant collection services. No execution occurred, so this is a configured input path, not verified production freshness.
- Product Indexer active graph has a disabled Google Sheets node targeting Bale_CRM_Test / product; active payload ingestion source remains unknown.
- Do not execute either Indexer; source ownership and row quality must be established with read-only/owner-provided evidence.


### DATA-008 — Reconcile live Google Sheets tab inventory
Status: PARTIAL_REPORT_RECEIVED — Gemini reports six original tabs and classifies Business_Config_Master, Customer_State, CRM_Final, Services and product as PRESENT; it reports no original Conversation_Log, Purchase_History or Channel_Identity_Map. Counts are in `phase-specification/24_GEMINI_SHEETS_AUDIT_REPORT_2026-10-21.md`. Exact ordered header names for each original tab and detailed header/quality aggregates are still missing; physical mapping is not approved.
References: `phase-specification/23_GEMINI_SHEETS_AUDIT_AND_SYNTHETIC_DATASET_PROMPT.md`, `phase-specification/25_GEMINI_FOLLOWUP_HEADER_AND_TEST_QA_PROMPT.md`.
Acceptance remaining: exact current tab list/status + exact ordered headers + row/column counts + aggregate blank/duplicate/reference checks, without exposing old customer values or changing any non-TEST_ tab.


### GEN-002 — Resolve Business Config by Business_ID
Status: IMPLEMENTATION_GAP_CONFIRMED_BY_READ_ONLY_GRAPH_REVIEW.  
Evidence: main workflow Identify Business hard-codes A001; Load Business Profile has no lookup filter; Build Business Profile uses first input item.  
Acceptance: the target business ID is resolved from approved workflow/channel configuration; exactly one Business_Config_Master row is selected by Business_ID; missing, unknown or duplicate IDs fail closed; profile selection is independent of sheet row order; no business config falls back to first row.

### GEN-003 — Scope Customer_State by Business_ID + User_ID/Customer_ID
Status: IMPLEMENTATION_GAP_CONFIRMED_BY_READ_ONLY_GRAPH_REVIEW.  
Evidence: current Load Customer State filter uses only User_ID and returnFirstMatch=true; it does not include Business_ID.  
Acceptance: lookup key includes both business and customer identity; duplicate composite matches are surfaced; no state from another Business_ID is returned; missing customer state preserves the current inbound request and follows an explicit new-customer path. See T-395 synthetic contract matrix.

### QA-004 — Multi-business configuration/state isolation regression
Status: PASS_SCOPED_MULTI_BUSINESS_ROUTING_CONTRACT_SIMULATION (T-395 / Execution 3020); main workflow implementation gap remains.  
Reference: phase-specification/19_T395_MULTI_BUSINESS_STATE_ROUTING_HARNESS.md.  
Acceptance: 10/10 synthetic cases / 30/30 assertions in a Code-only inactive harness, then document limitations. This test does not certify the current main workflow until the actual graph is changed and an authorized integration test is completed.


### DATA-009 — Legacy Customer Context adapter contract
Status: PASS_SCOPED_LEGACY_CUSTOMER_CONTEXT_ADAPTER_CONTRACT_SIMULATION — T-396 / Execution 3021, 15/15 cases and 41/41 assertions passed. Evidence: backups/legacy_customer_context_adapter_t396_execution3021_2026-10-21.json.  
Reference: phase-specification/20_T396_LEGACY_CUSTOMER_CONTEXT_ADAPTER_HARNESS.md.  
Acceptance: first determine whether an execution was created; if one exists, inspect it, otherwise rerun once after confirming none exists. Only then count actual assertions and require 15/15 cases to pass; unscoped shared rows fail closed; recent window includes at most five completed exchanges; missing fields do not become invented facts; delivery remains unknown for legacy rows; purchase/service snapshot fields stay non-authoritative. Passing does not resolve DATA-008 or certify live sheet compatibility.
