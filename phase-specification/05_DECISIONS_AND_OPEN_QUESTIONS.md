# تصمیم‌ها و پرسش‌های باز فاز

**وضعیت:** سند زنده؛ موارد حل‌نشده عمداً باز باقی می‌مانند.

## تصمیم‌های فعلی که از گفتهٔ مالک/تست‌ها پشتیبانی می‌شوند

| ID | تصمیم/واقعیت | منبع/وضعیت |
|---|---|---|
| DEC-001 | حافظهٔ پایدار مشتری، خلاصهٔ مکالمه و پنجرهٔ کوتاه تاریخچه سه نقش جدا هستند. | گفتهٔ مستقیم مالک؛ تأیید شده |
| DEC-002 | پنجرهٔ کوتاه باید هم پیام مشتری و هم پاسخ دستیار را نگه دارد. | گفتهٔ مستقیم مالک؛ تأیید شده |
| DEC-003 | پنج تبادل کامل اخیر baseline شروع است؛ ده تبادل گزینهٔ مقایسه است، نه پیش‌فرض همهٔ Agentها. | T-390 و گفتهٔ مالک؛ تصمیم فعلی |
| DEC-004 | اگر مرجع خارج از context قابل‌اعتماد باشد یا مدل مطمئن نباشد، clarification بهتر از حدس است. | T-390؛ تست محدود |
| DEC-005 | تاریخ‌های پایه را نگه داریم و زمان سپری‌شده را در زمان نیاز محاسبه کنیم، تا state بی‌جهت کپی نشود. | مثال مستقیم مالک؛ مورد پذیرفته‌شده |
| DEC-006 | پاسخ ارسال‌نشده نباید sent ثبت شود؛ summary update باید delivery status را رعایت کند. | قرارداد ایمنی ثبت‌شده در طراحی؛ نیازمند تست یکپارچه |
| DEC-007 | نمونه‌های خودرو/روغن دادهٔ آزمایشی‌اند؛ طراحی نهایی باید generic و multi-business باشد. | اسناد پروژه |
| DEC-008 | هیچ‌وقت فقط به‌دلیل success اجرا ادعای صحت نکنیم؛ actual output و assertion کسب‌وکاری لازم است. | AI_RULES و پروتکل پروژه |
| DEC-009 | Product Lookup callers طبق گفتهٔ مالک دستی تست شده‌اند و نباید صرفاً از روی مقدار serialization تغییر کنند. | گفتهٔ مستقیم مالک؛ R-276 مسئلهٔ ایزوله‌سازی تست است، نه باگ تأییدشدهٔ caller |
| DEC-010 | شیت‌های موجود فقط بذر داده برای تست اولیه‌اند و schema نهایی نیستند؛ آن‌ها باید از نظر پوشش و شکاف‌ها ارزیابی شوند، سپس یک بستهٔ دادهٔ مصنوعی منسجم برای شبیه‌سازی کسب‌وکاری فعال طی حدود یک ماه پیشنهاد شود. | توضیح مستقیم مالک؛ تأییدشده |
| DEC-011 | Gemini در این گام فقط به Google Sheets دسترسی دارد؛ ممیزی آن باید صرفاً از شواهد شیت نتیجه‌گیری کند و نباید ادعای بررسی n8n یا workflowها کند. | توضیح مستقیم مالک؛ تأییدشده |
| DEC-012 | گزارش اولیهٔ Gemini فقط به‌عنوان بررسی مفهومی پذیرفته می‌شود؛ به دلیل نبود تعداد دقیق ردیف‌ها و فهرست کامل headerها، ممیزی DATA-001 هنوز کامل نیست. | گزارش ارائه‌شده توسط مالک در 2026-10-20؛ بازبینی مستندات، نه بازخوانی مستقل Sheets |
| DEC-013 | گزارش دوم Gemini فهرست 49 header شماره‌گذاری‌شده را در کنار ادعای 50 header ارائه می‌کند؛ همچنین CRM_Final و Sheet1 هر دو نام برده شده‌اند ولی محتوای Sheet1 روشن نیست. offset همگانی timestampها نیز با مثال تاریخ صرف قابل اثبات نیست. | گزارش ارائه‌شده توسط مالک در 2026-10-20؛ تاریخی، با رفع ابهام در DEC-014 |
| DEC-014 | گزارش سوم Gemini تناقض‌های ساختاری را حل می‌کند: CRM_Final با 49 header؛ Sheet1 تب جداگانه‌ای نیست؛ +03:30 فقط در نمونه‌های datetime مشاهده شده و duplicate check فقط نمونه‌ای بوده است. DATA-001 همچنان PARTIAL است چون کل ردیف‌ها و کیفیت سراسری بررسی نشده‌اند. | گزارش ارائه‌شده توسط مالک در 2026-10-20؛ مستقل از بازخوانی مستقیم شیت |

## پرسش‌های باز که باید پاسخ بگیرند

### دربارهٔ کسب‌وکار و مرز فاز
- آیا این فاز فقط تا تکمیل پاسخ‌گویی و حافظهٔ قابل‌اعتماد است، یا Memory Manager و تحلیل‌ها هم شرط تحویل‌اند؟
- کدام دامنه‌ها Must هستند: product، service، CRM history، technical specs، general knowledge؟ نسخهٔ فعلی طبق اسناد، technical_specs را future/deferred می‌داند؛ مالک باید تأیید کند.
- کدام کانال‌ها در نسخهٔ نخست در محدوده‌اند؟ Bale اکنون ثبت شده، کانال‌های دیگر در تاریخچه ایدهٔ آینده‌اند.
- آیا یک n8n instance و چند Business_ID داریم یا هر کسب‌وکار Workflow/Sheet جدا خواهد داشت؟

### دربارهٔ شیت و source of truth
- فایل و tabهای عملیاتی زنده کدام‌اند و کدام tab منبع حقیقت هر فیلد است؟
- آیا User_ID globally unique است یا باید Business_ID و Platform در کلید باشد؟
- آیا یک ردیف فعلی یک inbound، یک turn جفت‌شده یا snapshot مشتری است؟
- آیا مجازیم بعداً tab جدید Customer_State/Conversation_Log اضافه کنیم یا باید شیت فعلی را حفظ کنیم؟
- تاریخچهٔ کامل تا چه مدت نگه داشته می‌شود؟ آیا سیاست حذف/retention خاصی وجود دارد؟
- آیا خرید/سرویس از منبع سفارش مستقل قابل‌خواندن است یا فقط خلاصهٔ CRM وجود دارد؟

### دربارهٔ حافظه و گفتگو
- چه فیلدهایی واقعاً برای پاسخ ضروری‌اند و کدام فقط برای analytics/follow-up آینده‌اند؟
- کدام دسته fact در Memory_Summary نگه داشته شود و چه زمانی fact قدیمی منسوخ شود؟
- سقف context/tokens/cost در هر turn چیست؟
- آیا خلاصهٔ حافظه با هر پاسخ موفق بازنویسی شود یا فقط وقتی واقعیت/ترجیح معناداری تغییر می‌کند؟
- وقتی ارسال پاسخ fail/unknown است، inbound چگونه ثبت و retry می‌شود بدون اینکه پاسخ نادرست sent فرض شود؟

### دربارهٔ پذیرش/تست
- نسخهٔ نهایی را مالک در کدام محیط import و آزمایش می‌کند؟
- کدام ورودی‌های واقعیِ anonymized یا سناریوهای دستی مالک برای پذیرش ضروری‌اند؟
- چه معیارهای عددی برای latency و هزینه قابل‌قبول است؟
- آیا نسخهٔ نهایی باید شامل چند Workflow مستقل یا export بسته‌ای با ترتیب import باشد؟

## تصمیم/چارچوب تازه برای دادهٔ تست (2026-10-20)

- مرحلهٔ اول: گزارش دقیق آنچه واقعاً موجود است.
- مرحلهٔ دوم: ارزیابی فاصلهٔ آن با سناریوی کسب‌وکار فرضی که حدود یک ماه کامل فعالیت داشته است.
- مرحلهٔ سوم: پیشنهاد اولویت‌دار برای داده‌ها/tabها/روابط/سناریوهای مصنوعیِ مفقود، همراه حجم پیشنهادی و معیار انسجام.
- مرحلهٔ چهارم: مالک پیشنهاد و محدوده را بررسی می‌کند؛ سپس طرح و backlog نهایی می‌شوند. تا قبل از تأیید، هیچ داده یا ساختار زنده‌ای تغییر نمی‌کند.
- Gemini لازم نیست architecture یا رفتار n8n را بداند؛ فقط evidence شیت را گزارش می‌کند. تحلیل workflowها در این پروژه جداگانه انجام می‌شود.

## سیاست حل پرسش‌ها

هیچ پاسخی را از روی حدس پر نکن. برای هر مورد یکی از این وضعیت‌ها استفاده شود:
- CONFIRMED_BY_OWNER
- EVIDENCE_BACKED
- PROPOSED
- OPEN
- DEFERRED

تغییر محدوده، schema زنده یا Workflow اجرایی قبل از تأیید مسائل وابسته ممنوع است.


### دربارهٔ مجموعه‌دادهٔ آزمایشی یک‌ماهه — موارد تازه پس از گزارش Gemini
- آیا حوزهٔ خودرو/تعویض روغن/قطعات را به‌عنوان **دامنهٔ نمونهٔ تست** می‌پذیریم، در حالی که معماری CRM همچنان عمومی و چندکسب‌وکاری بماند؟
- آیا دادهٔ موجودی و قیمت در سناریوی آزمایشی از کاتالوگ ساختگیِ ثابت می‌آید یا برای فازهای بعد منبع بیرونی/سیستم انبار لازم است؟ در فاز تست باید منبع حقیقت هر فیلد مشخص باشد.
- ساعات کاری و منطقهٔ زمانیِ سناریوی نمونه چیست؟ تا روشن‌شدن این مورد، پیک آخر هفته و +03:30 فرضیهٔ گزارش Gemini محسوب می‌شود، نه تصمیم قطعی.
- اندازهٔ dataset بر اساس پوشش تست تعیین شود یا حجم بزرگ‌تر هم هدف مستقل دارد؟ پیشنهاد 100–150 مشتری هنوز تأیید نشده است.
- کدام فیلدهای پروفایل واقعاً برای پاسخ لازم‌اند؟ سن، جنسیت و شهر فقط در صورت ضرورت روشن و با دادهٔ مصنوعی استفاده شوند.


### نتیجهٔ رفع ابهام در گزارش سوم Gemini
- تعداد headerهای CRM_Final طبق گزارش نهایی 49 است؛ فهرست قبلی 49 مورد داشت و ادعای 50 اشتباه اعلام شد.
- طبق گزارش نهایی، Sheet1 تب جداگانه‌ای در فایل نیست؛ اشارهٔ قبلی به آن فرض پیش‌فرض نادرست بود.
- +03:30 فقط در نمونه‌های datetime گزارش شده؛ ستون‌های Last_Purchase_Date و Last_Service_Date date-only هستند.
- duplicate بررسی‌شده فقط به ردیف‌های نمونه محدود بوده؛ یکتایی کل مجموعه اثبات نشده است.
- هیچ درخواست دیگری از Gemini لازم نیست مگر بعداً دسترسی/روش شمارش کامل فراهم شود. DATA-001 با محدودیت پوشش بسته نمی‌شود و PARTIAL باقی می‌ماند.


## ثبت اهداف تکمیلی مالک — 2026-10-20

این موارد خواسته‌های مستقیم مالک‌اند. آن‌ها به معنی تأیید live Workflow یا تکمیل implementation نیستند.

| ID | هدف/تصمیم ثبت‌شده | وضعیت |
|---|---|---|
| DEC-015 | CRM باید عمومی و قابل استفاده برای کسب‌وکارهای مختلف باشد؛ نمونهٔ خودرو فقط دامنهٔ تست است و نباید logic hard-code شود. | OWNER_CONFIRMED |
| DEC-016 | پاسخ‌ها تا حد ممکن همهٔ بخش‌های سؤال را بر مبنای دادهٔ کسب‌وکار و context موجود پوشش دهند؛ در نبود evidence یا هنگام خطا/ابهام باید محدودیت/clarification باشد، نه حدس. | OWNER_CONFIRMED |
| DEC-017 | لحن و سبک پاسخ با شخصیت/ترجیحات قابل‌استنباط و به‌ویژه ترجیحات صریح هر مشتری و لحن برند سازگار شود. | OWNER_CONFIRMED |
| DEC-018 | سیستم باید وضعیت مشتری/درخواست را تشخیص دهد و واکنش مناسب نشان دهد؛ Phase 2 برای تحلیل عمیق‌تر و مستقل بعد از پایان پردازش و ثبت داده در نظر گرفته شده است. | OWNER_CONFIRMED_GOAL; workflow live not verified |
| DEC-019 | دادهٔ ضروری باید در Google Sheets در صورت توافق به‌عنوان storage ثبت/به‌روزرسانی شود؛ تاریخچه حفظ و state/facts طبق قواعد صریح append/update/supersede شوند. | OWNER_CONFIRMED_GOAL; write contract OPEN |
| DEC-020 | پس از تکمیل و ارزیابی Qdrant، SQL به‌عنوان جست‌وجوی مکمل تنها در صورت اثبات ارزش از نظر دقت/سرعت/هزینه بررسی شود. | OWNER_CONFIRMED_AS_OPTION; integration OPEN |
| DEC-021 | کیفیت جواب، پوشش سؤال، مصرف واقعی توکن هر Agent و زمان کل پاسخ هم‌زمان بهینه شوند؛ تعداد Agent یا کوتاهی prompt به‌تنهایی معیار موفقیت نیست. | OWNER_CONFIRMED |
| DEC-022 | معماری هدف باید برای Telegram، Instagram و کانال‌های دیگر قابل توسعه باشد؛ rollout order و الزامات API کانال‌ها هنوز باز است. | OWNER_CONFIRMED_GOAL |
| DEC-023 | Phase 4 دربارهٔ پیام‌های ازپیش‌تعیین‌شده پس از خرید حضوری/آنلاین با ورودی‌های متفاوت است؛ مالک گفته پیاده‌سازی آن در n8n شروع شده، ولی وضعیت live مستقلاً بررسی نشده است. | OWNER_REPORTED_IN_PROGRESS |
| DEC-024 | دستیار طراحی باید فعالانه ایدهٔ مالک را با پیشنهادهای بهبود، ریسک‌ها، edge cases و trade-off کامل کند و پیشنهاد را از تغییر تأییدشده جدا نگه دارد. | OWNER_CONFIRMED_PROCESS_PREFERENCE |
| DEC-025 | مالک در حال حاضر نمی‌داند کدام اهداف قبلاً ثبت شده‌اند؛ بنابراین اهداف بالا باید با مستندات پیشین deduplicate شوند و فهرست Must/Should/Future بعد از جمع‌بندی نهایی شود. | OWNER_CONFIRMED |
| DEC-026 | برای پوشش کامل سؤال، همهٔ بخش‌های دارای شواهد پاسخ داده شوند؛ فقدان داده یا ابهام باید صریح بماند و با حدس پر نشود. | OWNER_CONFIRMED_INTERPRETATION |
| DEC-027 | اولویت‌بندی پیشنهادی و Gateهای تحویل در سند traceability متمرکز شده‌اند؛ وضعیت‌ها و اتصالات live فازها تا زمان read-back مستقل، فقط owner-reported هستند. | DOCUMENTED_PROPOSAL |
| DEC-028 | Read-only source inspection finds active Product Indexer defaults missing mode/operation to index, routes non-search modes to index payload, and has a connected Qdrant PUT route; active graph lacks the draft validator nodes. This is a HIGH fail-closed safety gap to verify/mitigate in an isolated candidate only. | LIVE_VERIFIED static graph/code inspection on 2026-10-20; no endpoint invoked or fix applied |
| DEC-029 | T-393 / Execution 3019 reproduced that a copy of the active Product Indexer loader outputs operation=index for missing mode and mode=lookup, while valid product/service search stays search. Test had no external I/O; active Indexer was untouched. This confirms payload behavior but not an actual Qdrant write. | EXECUTION_VERIFIED isolated Code-copy harness, 2026-10-20; INDEX-001 remains open |
| DEC-030 | The fail-closed mitigation remains design-only; any candidate must be a new inactive workflow based on the exact active snapshot, with search-only routes and a separate authorized ingestion route. This document does not authorize candidate creation or active mutation. | DESIGN_PROPOSAL; 2026-10-21 |
| DEC-031 | Service Indexer draft config uses Bale_CRM_Test / Services → Gemini embedding → Qdrant services/points, but the workflow is inactive and no ingestion was run. Product Indexer active graph's Google Sheets / product node is disabled, so Product source of truth remains unresolved. | LIVE_VERIFIED graph configuration only; 2026-10-21 |
| DEC-032 | Main workflow's current configuration is not generic yet: Identify Business hardcodes A001; Business Profile loader has no row filter while Build Business Profile takes the first row; Customer_State lookup filters only User_ID, not Business_ID. This is a read-only implementation gap and needs a synthetic multi-business contract test before any fix. | LIVE_VERIFIED node configuration/code, 2026-10-21 |
| DEC-033 | T-396 validates the proposed legacy flat CRM row → normalized Customer Context adapter in a synthetic no-I/O harness (Execution 3021: 15/15 cases, 41/41 assertions). This does not establish that the live Sheet has the expected tabs or columns; DATA-008 remains the prerequisite for physical mapping and integration. | EXECUTION_VERIFIED scoped simulation, 2026-10-21 |

### نقشهٔ فازها و پرسش‌های باز

- **Phase 1:** هستهٔ پاسخ‌گویی، multi-business/multi-channel architecture، شواهد و Guard، تطبیق لحن، تشخیص وضعیت پایه و ثبت/به‌روزرسانی امن داده.
- **Phase 2:** Workflow تحلیل جداگانه پس از تکمیل Phase 1 و ثبت داده، با خروجی ساخت‌یافته برای بهترشدن پاسخ‌های بعدی.
- **Phase 3:** هنوز از مالک شرحی دریافت نشده؛ هیچ رفتار یا معماری برایش فرض نشود.
- **Phase 4:** پیام‌های ازپیش‌تعیین‌شده مبتنی بر خرید حضوری/آنلاین و ورودی‌های رخداد؛ با idempotency، consent/opt-out و آزمون mock.
- کانال‌های هدف: Telegram، Instagram و موارد بعدی؛ ترتیب انتشار هنوز OPEN.
- Qdrant تکمیل/سنجش شود؛ SQL فقط بعد از مقایسهٔ retrieval و اثبات ارزش افزوده.
- Google Sheets write semantics، output schema فاز 2، trigger/template mapping فاز 4، SLOهای latency/token/cost و دامنهٔ دقیق کسب‌وکارهای/کانال‌های release هنوز باید طراحی و تأیید شوند.



## اولویت‌بندی پیشنهادی و ترتیب اجرایی
سند [09_REQUIREMENTS_TRACEABILITY_AND_RELEASE_PLAN.md](09_REQUIREMENTS_TRACEABILITY_AND_RELEASE_PLAN.md) مرجع طبقه‌بندی پیشنهادی Must/Should/Conditional/Future و Gateهای تحویل است. موارد مهم باز:
- کانال دقیق اولین release و ترتیب Telegram/Instagram.
- سقف عددی latency/cost/token پس از baseline اندازه‌گیری‌شده.
- قرارداد نهایی Google Sheets append/update, idempotency و reconciliation.
- output schema و version policy در Phase 2.
- purchase event/template mapping و مجوز/بازهٔ تماس در Phase 4.
- معیار benchmark که لازم است تا SQL ارزش افزوده داشته باشد.
- تعریف Phase 3 یا تأیید اینکه هنوز scope ندارد.


### Active Product Indexer fail-closed risk
طبق بازخوانی فقط‌خواندنی در 2026-10-20، Product Indexer در حال حاضر active است و active loader در صورت خالی‌بودن mode، index را انتخاب می‌کند؛ هر مقدار غیر search از شاخهٔ index می‌گذرد و HTTP Qdrant1 PUT به آن شاخه متصل است. Webhookهای جست‌وجو در active version مستقیم به loader متصل‌اند، در حالی که validatorهای draft در active نیستند.

تا زمان candidate ایزوله و معیار fail-closed تأییدشده، هیچ Product Indexer endpoint با mode خالی/نامعتبر یا mode=index فراخوانی نشود و هیچ HTTP Qdrant1 PUT اجرا نشود. وضعیت active/deactive تغییر نکرده است؛ رفع این gap به‌صورت تغییر جداگانه و با مجوز صریح برنامه‌ریزی شود. 


### Service Indexer detail inspection status
در 2026-10-21، ابتدا خواندن جزئیات Service Indexer با شناسه mEad1xwhDxR63Mmg خطا داد، اما یک read-only read-back بعدی موفق شد. draft غیرفعال آن به تب Bale_CRM_Test / Services وصل است و پس از Gemini embedding به Qdrant collection services/points می‌نویسد. این فقط مسیر تنظیم‌شده است؛ چون workflow غیرفعال است، دادهٔ زنده یا ingestion موفق تأیید نشده. هیچ اجرای آن انجام نشد.


## تکمیل رجیستر هدف/تسک و تصمیم‌های 2026-10-22

| ID | تصمیم/وضعیت | اثر عملی |
|---|---|---|
| DEC-034 | رجیستر اسناد، 19 هدف G1–G19 را به 62 task ID یکتا وصل می‌کند. سند جامع: `36_GOAL_TASK_COMPLETENESS_AUDIT_2026-10-22.md`. این یک baseline مستنداتی است، نه ادعای اجرای نیازمندی‌ها یا تأیید همهٔ scopeها. | برای هدف جدید، ابتدا crosswalk را به‌روزرسانی کن تا تسک تکراری ساخته نشود. |
| DEC-035 | read-back جفتی Gemini برای FX-001…FX-008 تکرارهای غیرمفید ایجاد کرد و ورودی/expected چند سناریو ناسازگار بود. جمع‌آوری FX-009…FX-018 به‌شکل تکی متوقف شود؛ از T-396 به‌عنوان baseline و QA-005 برای gapهای واقعی استفاده شود. شواهد Execution 3125: `backups/fx_adapter_fixture_audit_execution3125_2026-10-22.json`. | هیچ نیازمندی محصولی فقط به‌دلیل دریافت 18 Fixture گزارش‌شده بسته نمی‌شود؛ برای regression لازم، fixture اصلاح‌شده و مستقل ساخته شود. |
| DEC-036 | خروجی T-396 و Expected_Context_JSONهای Gemini هنوز قرارداد یکسان ندارند. | DATA-010 باید یک schema/version را قبل از comparison یا implementation تثبیت کند؛ هیچ‌کدام از دو شکل به‌صورت ضمنی مرجع نهایی فرض نشود. |
| DEC-037 | `Customer_ID` نباید بدون نگاشت صریح با legacy/channel `User_ID` یکی فرض شود. | ID-001 یک نگاشت scopeدار `Business_ID + Channel/Account + Platform_User_ID → Customer_ID` و رفتار fail-closed برای collision/missing/ambiguity لازم دارد. |

### تصمیم‌های scope باز که باید به task مربوطه وصل بمانند

- **Domain scope Phase 1:** به SCOPE-001 وصل است. baseline پیشنهادی product، service، business config/rules و customer/CRM context از منبع approved است؛ technical/general knowledge تنها با منبع و رفتار مجاز مشخص. ادعای پشتیبانی از همهٔ دامنه‌ها بدون source/contract ممنوع است.
- **اولین کانال release:** CHN-001 قرارداد MUST است؛ ترتیب live rollout برای Telegram/Instagram یا کانال‌های بعدی هنوز OPEN و هر اتصال واقعی نیازمند acceptance/authorization اختصاصی است.
- **Physical schema/source-of-truth:** DATA-008، DATA-006، DATA-002، DATA-007 و DATA-010 موانع Gate 1 هستند. تب Customer_State را با هدر تکراری map/edit نکن.
- **SLO عددی:** latency/token/cost پس از baseline اندازه‌گیری‌شده تعریف شود؛ عدد هدف از خود ساخته نشود.
- **Phase 3:** همچنان تعریف‌نشده.
- **SQL:** فقط با benchmark ثابت و source ساختاریافتهٔ معتبر؛ Conditional.
- **100–150 مشتری:** ایدهٔ اندازه‌گیری است، نه حداقل dataset اجباری؛ PERF-002 مشروط است.
- **Phase 2/4:** taskها تعریف شده‌اند، ولی Gate مستقل و dependency خودشان را دارند؛ sender واقعی خاموش می‌ماند.
 
### DEC-038 — Business configuration semantics
قرارداد تنظیمات کسب‌وکار فقط انتخاب یک ردیف بر اساس Business_ID نیست؛ locale/tone، currency/unit، domain/source allowlist و contact/channel policy باید به‌عنوان semantics مستقل مشخص شوند. پیش‌نویس: [40_CFG_001_BUSINESS_CONFIG_CONTRACT_DRAFT_2026-10-22.md](40_CFG_001_BUSINESS_CONFIG_CONTRACT_DRAFT_2026-10-22.md). وضعیت: DRAFT_CREATED; physical crosswalk remains open.

### DEC-039 — Multi-Agent role/budget contract
معماری چند-Agent باید role I/O، evidence, parallelism, model/provider budget و fallback را مشخص کند؛ محدودیت provider باید هنگام اندازه‌گیری از وضعیت فعلی تأیید شود، نه از مقدار تاریخی. پیش‌نویس: [41_ARCH_001_MULTI_AGENT_ORCHESTRATION_BUDGET_CONTRACT_DRAFT_2026-10-22.md](41_ARCH_001_MULTI_AGENT_ORCHESTRATION_BUDGET_CONTRACT_DRAFT_2026-10-22.md). وضعیت: DRAFT_CREATED; provider baseline remains open.

### DEC-040 — Read-only workflow tenant/config gaps
بازخوانی read-only نسخهٔ ذخیره‌شدهٔ `bale_crm 2` نشان داد `Load Business Profile` بدون filter می‌خواند و `Build Business Profile` اولین row را می‌گیرد؛ `Identify Business` مقدار `A001` را hard-code می‌کند؛ `Load Customer State` و `CRM Lookup` با `User_ID` تنها فیلتر می‌کنند و business scope را enforce نمی‌کنند؛ `Build Customer Context` در نبود max_turns مقدار 20 می‌گذارد و بخشی از identity/provenance را در projection حذف می‌کند. جزئیات: [42_GATE1_READONLY_WORKFLOW_SOURCE_FINDINGS_2026-10-22.md](42_GATE1_READONLY_WORKFLOW_SOURCE_FINDINGS_2026-10-22.md). این‌ها design blockers ثبت می‌شوند؛ هیچ workflow/Sheet تغییر نکرده یا اجرا نشده است.

### DEC-041 — Crosswalk before further fixture work
Source-of-truth, physical headers and identity/scope must be reconciled using [43_DATA_002_006_007_SOURCE_OF_TRUTH_CROSSWALK_DRAFT_2026-10-22.md](43_DATA_002_006_007_SOURCE_OF_TRUTH_CROSSWALK_DRAFT_2026-10-22.md). Do not continue serial Gemini fixture harvesting; do not modify original Customer_State while duplicate header ambiguity remains.



## ممیزی یک‌بارهٔ Gemini و پیشنهاد پنج تصمیم داده — 2026-10-23

### DEC-042 — Inventory هدرهای Customer_State تکمیل‌شده، resolution هنوز باز است
گزارش نهایی Gemini نه header تکراری را در ستون‌های E/BF، Q/AG، R/AH، S/AI، Y/AV، Z/AW، AA/AY، AB/AZ و AC/AD/AX گزارش می‌کند؛ Memory_Version سه‌بار وجود دارد. طبقهٔ مدرک GEMINI-REPORT است. محل فیزیکی اکنون گزارش شده، اما برابری/تفاوت مقدارها، قصد معنایی و رفتار واقعی n8n مشخص نشده. تا پیش از مقایسه و بررسی consumerها، حذف/rename درجا یا map-by-name برای این فیلدها ممنوع است. جزئیات در سند 46 و بخش 7 سند 43 آمده‌اند.

### DEC-043 — CRM_Final و V2_Legacy_CRM_Final فقط در schema/header منطبق گزارش شده‌اند
Gemini گزارش کرده هر دو 49 header با متن، case و ترتیب یکسان دارند. این data-row equality نیست. V2_Legacy_CRM_Final مصنوعی می‌ماند و منبع عملیاتی محسوب نمی‌شود.

### DEC-044 — هیچ مهاجرت کلی از شیت‌های اصلی به V2 تصویب نیست
V2 تست مصنوعی است. منبع حقیقت باید به تفکیک موجودیت تعیین شود. طبق read-only graph findings، CRM_Final در مسیر CRM Lookup پیکربندی شده، اما ستون‌های آن event و snapshot را ترکیب می‌کنند؛ product و Services کاندید منبع کاتالوگ‌اند، و مالکیت/freshness جریان ingestion محصولات همچنان باز است. Qdrant شاخص جست‌وجوی مشتق‌شده تلقی شود، نه master اثبات‌شده. وضعیت: EVIDENCE_BACKED/DESIGN_RULE؛ migration approval ندارد.

### DEC-045 — الگوی پیشنهادی multi-tenancy برای candidate schema
پیشنهاد پیش‌فرض برای مدیریت ساده و توسعه به کسب‌وکارهای متعدد: جدول‌های مشترک با Business_ID اجباری و کلیدهای مرکب مطابق موجودیت، نه sheet تکراری برای هر کسب‌وکار. در هر lookup، scope معتبر و Customer_ID canonical لازم است؛ User_ID تنها یا first-row selection کافی نیست. وضعیت: PROPOSED, not owner-approved physical schema; workflow فعلی هنوز این شرط را کامل پیاده نکرده است.

### DEC-046 — فارسی‌محور کردن لایهٔ مدیریتی با adapter صریح
پیشنهاد: توضیحات/فرهنگ فیلدها فارسی؛ برای جدول‌های مدیریتی جدید header فارسی ممکن است، مشروط به adapter نسخه‌دار و بدون ابهام به کلید canonical فنی. headerهای شیت‌های اصلی و کلیدهایی که workflow فعلی مصرف می‌کند فعلاً تغییر نمی‌کنند. برای یک مفهوم دو ستون دوزبانهٔ تکراری ایجاد نشود. وضعیت: مطابق جهت‌گیری مالک؛ طراحی فیزیکیِ نهایی همچنان پیشنهادی است.

### DEC-047 — نگرانی JSON تا ارائهٔ نمونهٔ خراب، failure بازتولیدشده نیست
گزارش Gemini از رشته‌های JSON خام/ناصاف به‌عنوان ریسک نام می‌برد، اما نمونهٔ خراب یا نتیجهٔ parser ارائه نکرد. مورد را در QA-005 پوشش بده؛ آن را هنوز به‌عنوان باگ اثبات‌شده ثبت نکن.

### DEC-048 — توقف رفت‌وبرگشت بیشتر Gemini برای موارد پوشش‌داده‌شده
گزارش یک‌بارهٔ 2026-10-23 برای inventory و ساخت فرهنگ فیلد کافی است؛ فعلاً درخواست تازه‌ای برای Gemini و بازخوانی serial FX-009…FX-018 لازم نیست. فقط اگر QA-005 یا بررسی read-only یک حقیقت مادیِ مشخص را نتواند پیدا کند، شکاف دقیق را مستند کن؛ سپس یک درخواست هدفمند و تجمیعی مطرح شود.

### پیشنهادهای پیش‌فرض برای بررسی مالک (تغییر عملیاتی اجرا نمی‌شود)
1. هدرهای تکراری در شیت قدیمی را حذف/rename نکن؛ ابتدا مقایسهٔ non-empty/null/equality، منطق مصرف‌کننده و رفتار parse. برای schema پاک، کاندید جدید و adapter کم‌ریسک‌تر از اصلاح حدسی درجاست.
2. شیت‌های V2 فقط fixture بمانند. هیچ انتقال کلیِ عملیاتی به داده‌های مصنوعی صورت نگیرد.
3. candidate multi-tenant بر پایهٔ جدول مشترک + Business_ID اجباری و کلید مرکب طراحی شود.
4. برای تب‌ها/هدرهای مدیریتی جدید، فارسی را ترجیح بده و canonical field mapping را یک‌جا در adapter اعمال کن.
5. شواهد Sheets، n8n و Qdrant از هم تفکیک شوند؛ Gemini فقط دربارهٔ workbook evidence گزارش دهد.

این توصیه‌ها با گزارش مالک سازگارند اما به‌تنهایی مجوز تغییر header، migration، workflow یا Qdrant نیستند.


### DEC-049 — ناسازگاری داخلی در مجموع ستون‌های ممیزی یک‌باره
گزارش 2026-10-23 جمع ستون‌های 13 تب V2 را 214 و مجموع 6 تب اصلی + V2 را 362 اعلام می‌کند؛ ولی جمع تعداد ستون‌های هر 13 تب V2 که در همان گزارش فهرست شده 229 است، و با 148 ستون اصلی برابر 377 می‌شود. بنابراین اختلاف 15 ستون هنوز حل نشده؛ معلوم نیست خطای جمع‌بندی است یا رکوردهای فرهنگ فیلد مفقودند. علاوه بر آن، گزارش فعلی 10 تب TEST می‌شمارد، در حالی که inventory قبلی 9 تب TEST ثبت کرده بود. وضعیت: OPEN — نیازمند یک read-back تجمیعی از تب‌های گزارش Gemini، نه بازخوانی fixtureها. پرامپت هدفمند آماده شده است: `Gemini_Audit_Consistency_Check_FA.txt`. فقط دو تب ممیزی خود Gemini قابل اصلاح‌اند؛ هیچ تب داده تغییر نکند.


### DEC-050 — بستن مغایرت شمار ستون‌ها و محدودیت heuristic ممیزی JSON (2026-10-23)
گزارش تکمیلی Gemini با inventory کد/CSV، 35 تب را در گروه‌های 6 اصلی + 13 V2 + 9 سناریوی TEST + 5 Adapter V1 + 2 گزارش فهرست می‌کند. شمار ستون‌ها: 148 اصلی + 214 V2 = 362؛ فرهنگ فیلد نیز 362 رکورد گزارش شده و تعدادها به تفکیک تب تطبیق دارند. اختلاف قدیمی 15 ستونی ناشی از مقادیر مقدماتی نادرست برای V2_Customer_State (34 به‌جای 21)، V2_Scenario_Matrix (15 به‌جای 14) و V2_Adapter_Fixture_Pack (18 به‌جای 17) بوده است. شواهد با برچسب GEMINI-REPORT پذیرفته می‌شوند، نه read-back مستقل این دستیار.

محدودیت: heuristic بررسی JSON، ستون C از V2_SCHEMA_AUDIT_FA را به دلیل وجود واژه JSON در متن عنوان گزارش اشتباهاً نامزد JSON گرفته و 36 سلول را «نیازمند قرارداد» شمرده است. پس از کنارگذاشتن این false positive، 24 مقدار متن عادی در فیلدهای کاندید JSON باقی می‌ماند؛ این موارد JSON نامعتبر نیستند و باید در QA ایزوله بر اساس قرارداد فیلد دسته‌بندی شوند. وضعیت: inventory شمارشی CLOSED طبق گزارش؛ JSON CONTRACT PARTIAL. هیچ تب داده‌ای تغییر نکند و ممیزی عمومی دیگری از Gemini درخواست نشود.
