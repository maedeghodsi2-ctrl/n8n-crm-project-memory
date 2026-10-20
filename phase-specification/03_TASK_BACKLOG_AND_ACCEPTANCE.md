# فهرست تسک‌ها و معیارهای پذیرش فاز

**وضعیت:** DRAFT — تعداد و اولویت نهایی بعد از اتمام فهرست اهداف توسط مالک تثبیت می‌شود.  
**قاعده:** تسکِ طراحی، تسکِ پیاده‌سازی و تسکِ آزمون جدا ثبت می‌شوند. PASS محدود به دامنهٔ همان تست است.

## گروه 0 — تثبیت نیازمندی و منبع داده

### SPEC-001 — گردآوری اهداف مالک
وضعیت: IN_PROGRESS  
اقدام: جمع‌کردن اهداف فاز در یک سند و علامت‌زدن هر مورد به‌عنوان must-have، should-have یا future.  
پذیرش: مالک محدودهٔ نسخهٔ پایه و مرز اهداف آینده را تأیید کند.

### DATA-001 — ممیزی فقط‌خواندنی Google Sheets با Gemini
وضعیت: READY_FOR_OWNER_RUN  
وابستگی: مالک پرامپت موجود در 04_GEMINI_SHEETS_AUDIT_PROMPT.md را به Gemini متصل به Sheets بدهد.  
پذیرش: خروجی ساختار واقعی تب‌ها، headerها، کلیدها، تکرارها، فرمول‌ها، ستون‌های خالی و ریسک‌ها را بدون تغییر داده گزارش کند.

### DATA-002 — تعریف مرجع داده برای هر فیلد
وضعیت: BLOCKED_ON_DATA_001  
پذیرش: برای هر داده مشخص شود منبع اصلی کدام است: شیت عملیاتی، تاریخچهٔ تعامل، Qdrant index، حافظهٔ مشتق‌شده یا مقدار محاسباتی. تعارض/تازگی هرکدام روشن باشد.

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

