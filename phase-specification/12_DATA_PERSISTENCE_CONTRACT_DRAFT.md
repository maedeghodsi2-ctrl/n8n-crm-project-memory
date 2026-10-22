# قرارداد پیشنهادی ثبت پیام، وضعیت مشتری و به‌روزرسانی حافظه

**وضعیت:** DRAFT — قرارداد منطقی برای بازبینی؛ هنوز روی Google Sheets یا هیچ Workflow نوشته/اجرا نشده است.  
**تاریخ:** 2026-10-20  
**شواهد ساختاری:** گزارش‌های Gemini دربارهٔ 49 ستون CRM_Final؛ بازخوانی فقط‌خواندنی سه گراف n8n در 11_LIVE_WORKFLOW_READONLY_AUDIT_2026-10-20.md.

## 1. چرا به قرارداد مستقل نیاز داریم؟

گراف فعلی bale_crm 2 دو Google Sheets node با نام‌های Load Business Profile و Load Customer State دارد، اما مسیر قابل مشاهده‌ای برای ثبت هر turn، ثبت نتیجهٔ تحویل پاسخ یا update customer state پس از پاسخ در آن دیده نشد. بنابراین نباید فرض کنیم هدف write/update از قبل پیاده‌سازی شده است.

شیت فعلی CRM_Final یک بذر تست تخت است، نه schema نهایی. علاوه بر تکرار state و profile در هر turn، فهرست 49 header گزارش‌شده فیلدهای صریح Business_ID / Channel / Assistant_Message_ID / Delivery_Status مستقل را نشان نمی‌دهد. Response_Status به‌تنهایی برای تمایز وضعیت تولید پاسخ از وضعیت تحویل کافی نیست. این کمبودها باید در مدل منطقی برطرف شوند، اما به‌معنی مجوز تغییر فیزیکی Sheet نیستند.

## 2. لایه‌های داده و source of truth

### A. Conversation_Log — مرجع تاریخچهٔ پیام و turn
یک ردیف به‌ازای inbound message/turn؛ هویت رکورد با کلید پایدار و idempotency مشخص می‌شود. محتوای پیام ورودی پس از ثبت، history است و نباید به‌خاطر تغییر profile یا summary پاک شود. ستون‌های lifecycle مانند status و response/delivery metadata می‌توانند در همان رکورد به‌روز شوند؛ تغییر آن‌ها نباید محتوای اصلی inbound را بازنویسی کند.

فیلدهای کاندیدا:
- شناسه/مرز: Business_ID، Channel، Channel_Account_ID، Customer_ID، Platform_User_ID، Conversation_ID، Turn_ID، Inbound_Message_ID.
- idempotency/نسخه: Idempotency_Key، Processing_Attempt یا Retry_Count، Record_Version.
- زمان‌ها: Received_At، Response_Prepared_At، Delivery_Confirmed_At، Updated_At. تاریخ صرف را به datetime یا timezone تبدیل نکن مگر قرارداد صریح داشته باشد.
- متن/وضعیت: Customer_Message، Assistant_Response، Processing_Status، Response_Status، Delivery_Status، Error_Code.
- traceability: Evidence_Refs، Memory_Version_Before، Memory_Version_After، Summary_Version_Before/After در صورت نیاز.
- optional: Assistant_Message_ID یا provider delivery reference اگر کانال برگرداند.

تمام فیلدها در یک فیزیکی sheet لازم نیست؛ این قرارداد منطقی است و schema نهایی باید حداقل فیلدهای لازم را از optional جدا کند.

### B. Customer_State — نمای جاری مشتری
یک رکورد جاری به‌ازای هر Customer_ID در محدودهٔ یک Business_ID. history منبع حقیقت است؛ Customer_State نمای به‌روزشونده‌ای برای خواندن سریع است.

فیلدهای کاندیدا:
- Business_ID، Customer_ID، state version، Updated_At.
- Memory_Summary برای حقایق باارزش آینده‌نگر.
- Conversation_Summary / Current_State برای موضوع جاری، گزینه‌های فعال، قیود، تصمیم، سؤال باز و کار بعدی.
- ترجیحات ساخت‌یافته با source Turn_ID، observed_at، status (explicit / inferred / confirmed / stale / superseded) و در صورت نیاز confidence/expiry.
- Last_Message_At و Last_Response_At به‌عنوان فیلدهای نگه‌داری‌شده برای خواندن سریع، با تعریف صریح معنایشان.
- Opt_Out و Contact_Preference با سیاست غیرقابل overwrite شدن توسط inference.
- فیلدهای پایهٔ CRM فقط در صورت نیاز روشن؛ شمارنده‌هایی مثل Purchase_Count یا مدت غیرفعال بهتر است از رویدادهای معتبر محاسبه شوند، مگر performance testing ذخیره‌کردنشان را توجیه کند.

### C. Channel_Identity_Map — شناسهٔ کانال و مشتری
شناسهٔ Telegram، Instagram، Bale یا کانال دیگر را خودکار یکی فرض نکن. نگاشت پیشنهادی:
Business_ID + Channel + Channel_Account_ID + Platform_User_ID → Customer_ID.
دو حساب/کانال فقط وقتی به یک Customer_ID متصل شوند که قانون هویت قابل‌اعتماد وجود داشته باشد؛ صرف مشابهت username کافی نیست. در نبود نگاشت مطمئن، دادهٔ مشتریان را با هم ادغام نکن.

### D. منبع دادهٔ محصول/خدمت
Catalog و رکورد منبع معتبر از Customer_State جدا هستند. Qdrant یک index برای retrieval است، نه مرجع اصلی رکورد. SQL می‌تواند بعداً برای query دقیق یا hybrid retrieval ارزیابی شود، اما انتخاب SQL برای جست‌وجو به‌تنهایی تصمیمی دربارهٔ جایگزین‌کردن Google Sheets به‌عنوان ذخیره‌ساز اصلی نیست؛ این دو تصمیم جدا هستند.

## 3. کلیدها و idempotency

- Inbound idempotency باید از شناسهٔ پایدار provider/event استفاده کند. شکل کاندیدا: Business_ID + Channel + Channel_Account_ID + Inbound_Message_ID.
- Turn_ID داخلی باید یکتا باشد، اما به‌تنهایی جایگزین idempotency ورودی provider نیست.
- تکرار همان Inbound_Message_ID باید همان رکورد را بازیابی/ادامه دهد و turn/fact دوم نسازد.
- یک متن مشابه با Inbound_Message_ID متفاوت می‌تواند پیام واقعی جدا باشد؛ محتوا به‌تنهایی کلید dedup نیست.
- اگر کانال شناسهٔ پایدار پیام ندهد، سیاست fallback باید جداگانه طراحی و با معیار دقت/false-dedup آزمون شود؛ شناسهٔ غیرقابل‌اعتماد نباید کلید قطعی جلوه داده شود.

## 4. lifecycle پیشنهادی

| مرحله | Conversation_Log | Customer_State |
|---|---|---|
| Inbound received | insert once؛ Processing_Status=received؛ Delivery_Status=not_attempted | Last_Message_At می‌تواند پس از ثبت موفق inbound به‌روز شود؛ summary نهایی هنوز لزوماً commit نشده است |
| Processing | همان event به processing تغییر کند؛ attempt/error ثبت شود | state قبلی حفظ؛ از retry پیام جدید ساخته نشود |
| Response prepared | Assistant_Response candidate و Response_Status=ready/drafted ثبت شود | summary جدید هنوز به delivered تعبیر نشود |
| Delivery confirmed | Delivery_Status=confirmed؛ Delivery_Confirmed_At/provider receipt ثبت شود | Conversation_Summary/Current_State و Memory_Summary طبق قرارداد roll forward شوند؛ Last_Response_At به‌روز شود |
| Delivery failed | Delivery_Status=failed؛ خطا و امکان retry مشخص | پاسخ به‌عنوان sent ذخیره نشود؛ summary به‌گونه‌ای تغییر نکند که پاسخ delivered فرض شود |
| Delivery unknown | Delivery_Status=unknown؛ provider reference/attempt حفظ شود | از ارسال مجدد کور جلوگیری شود؛ ابتدا reconciliation یا قانون retry مورد تأیید اجرا شود |
| Persistence failed after delivery confirmed | row/version update با همان idempotency key مجدداً تلاش شود | فقط persistence retry شود؛ پیام دوباره ارسال نشود |
| Analysis requested | رویداد/version موفق به صف Phase 2 داده شود | Phase 2 فقط بعد از commit معتبر اجرا شود؛ failure آن پاسخ/تاریخچهٔ قبلی را خراب نکند |

نکتهٔ اصلی: دریافت inbound، تولید پاسخ و تحویل پاسخ سه رخداد متفاوت‌اند. یک Status عمومی نباید هر سه را مبهم کند. قرارداد نهایی باید دقیقاً تعریف کند Response_Status و Delivery_Status هرکدام چه معنا و مقدار مجازی دارند.

## 5. قواعد به‌روزرسانی حافظه

1. Message/history جدید به رویداد مربوط اضافه شود؛ history قدیمی حذف یا با summary جایگزین نشود.
2. Last_Message_At به دریافت inbound و Last_Response_At به پاسخ تحویل‌شده اشاره کند؛ این معنای متفاوت باید در schema مستند باشد.
3. ترجیح صریح جدید می‌تواند مقدار جاری را supersede کند، اما واقعیت قبلی در history و source باقی بماند.
4. inference نباید fact صریح را ساکتانه بازنویسی کند. اگر داده متعارض است، status تعارض/stale حفظ شود تا policy تصمیم بگیرد.
5. Conversation_Summary موضوع و گزینه‌های جاری، قیدها، تصمیم‌های تأییدشده و open questionها را نگه دارد؛ موارد حل‌شده از pending list خارج شوند.
6. Memory_Summary فقط اطلاعات باارزش بین‌گفتگویی را نگه دارد؛ Recent_Turns از 5 تبادل کامل معتبر (هرکدام پیام+پاسخ) استخراج شود و Current_Inbound جدا بماند.
7. فیلدهایی مثل مدت غیرفعال از timestamp پایه محاسبه شوند؛ متن تکراری مشتق‌شده ذخیره نشود مگر نیاز کاربردی ثابت شود.
8. Opt_Out/منع تماس یک محدودیت سخت است و نباید با مدل زبانی یا استنباط سبک مشتری تغییر کند.

## 6. شکست‌های ذخیره و هم‌زمانی

Google Sheets ممکن است atomicity، uniqueness enforcement و concurrency control محدود داشته باشد. قبل از اتصال واقعی باید این موارد با fixture/mock اثبات شوند:
- دو retry هم‌زمان روی یک inbound؛
- دو turn سریع برای یک Customer_ID؛
- read-before-write که در فاصلهٔ بین آن دو duplicate ایجاد می‌کند؛
- موفقیت delivery ولی شکست update Customer_State؛
- partial write یا timeout با نتیجهٔ مبهم؛
- conflict دو نسخهٔ state یا summary stale؛
- row lookup با چند ردیف برای همان Customer_ID.

حداقل محافظ‌های پیشنهادی: idempotency key، serialization/lock per customer یا مکانیزم معادل، state version، read-back و persistence retry مستقل از sender. اگر Google Sheets نتواند این معیارها را در بار/هم‌زمانی موردنیاز برآورده کند، باید ذخیره‌ساز/queue اتمیک‌تر را در تصمیم جداگانه بررسی کنیم؛ در این مرحله storage جدیدی تصویب نشده است.

## 7. معیارهای پذیرش برای harness مصنوعی

پیش از تغییر workflow اصلی، یک harness صرفاً کد/دادهٔ synthetic و بدون Sheets/CRM/Qdrant/Channel I/O باید اثبات کند:

1. inbound جدید دقیقاً یک turn ایجاد می‌کند.
2. retry با همان idempotency key همان turn را update/continue می‌کند و duplicate fact/turn نمی‌سازد.
3. متن مشابه با inbound ID متفاوت، در صورت مجازبودن، turn مستقل می‌ماند.
4. explicit preference با source Turn_ID و timestamp در state ثبت می‌شود.
5. inferred preference با برچسب inference نگه داشته می‌شود و fact قطعی نمی‌شود.
6. ترجیح جدیدِ متناقض، مقدار جاری را طبق policy supersede/stale می‌کند و منبع قبلی را حفظ می‌کند.
7. پاسخ آماده‌شده و delivery failed/unknown به delivered/sent تبدیل نمی‌شوند.
8. delivery confirmed، response state و summary را درست roll forward می‌کند و سؤال حل‌شده از pending خارج می‌شود.
9. در سناریوی delivery confirmed ولی persistence failure، retry فقط update است و sender دوباره صدا زده نمی‌شود.
10. Customer A/B و Business A/B با هم نشت داده ندارند.
11. null، missing، empty، unknown، صفر و false معانی متفاوت و قابل validation دارند.
12. خروجی هر مورد دارای before/after state و assertions صریح است؛ execution success به‌تنهایی PASS محسوب نمی‌شود.

## 8. تصمیم‌های هنوز باز

- آیا Google Sheets در نسخهٔ اولیه هم source of truth برای Conversation_Log و هم Customer_State است، یا فقط تست/storage سبک و بعدها یک DB/queue پایدارتر؟
- آیا Conversation_Log و Customer_State فیزیکی در tabهای جدا هستند، یا ابتدا از schema فعلی CRM_Final با mapping کنترل‌شده استفاده می‌شود؟
- آیا summary/state فقط پس از delivery confirmed commit می‌شوند، در حالی که Last_Message_At روی inbound ثبت می‌شود؟ این سند این را به‌عنوان پیشنهاد فعلی تعریف کرده و نیازمند پذیرش تست است.
- کلید واقعی Business_ID/Channel_Account_ID و سیاست merge customer identity.
- مقدارهای enum نهایی، retry limits و سقف timeouts.
- concurrency و حجم موردانتظار که تعیین می‌کند Google Sheets قابل‌قبول است یا باید datastore اتمیک‌تر بررسی شود.
- آیا source provider قابلیت delivery idempotency/receipt/reconciliation دارد؛ برای هر کانال جدا بررسی شود.

هیچ‌کدام از موارد بالا هنوز مجوز ایجاد تب، تغییر شیت یا تغییر workflow نیست. ابتدا این قرارداد باید با طرح dataset و test matrix تطبیق یابد، سپس یک harness مصنوعی اعتبارسنجی شود.


## T-391 synthetic contract-model result (2026-10-20)

The proposed lifecycle was translated into a pure in-memory n8n harness and verified in Execution 3017:
- 12/12 cases passed; 48/48 assertions passed.
- Duplicate replay, explicit/inferred preference provenance, explicit supersession, delivery failed/unknown/pending, persistence-only retry after confirmed delivery, business isolation and empty-value semantics passed the model’s checks.
- Harness ID 1Qlh7sSD3eaBrbNv remains inactive/unpublished with no external I/O nodes.
- This is only a model test. It does not pass DATA-004 end-to-end or prove the Google Sheets write path. Main workflow, Phase 2, Phase 4 and live storage were not executed.
- Compact evidence: backups/crm_persistence_contract_harness_t391_execution3017_2026-10-20.json.


## تکمیل ارتباط با Gate 1 — 2026-10-22

قرارداد ساختار ورودی/خروجی Context در پیش‌نویس [37_DATA_010_CANONICAL_CONTEXT_SCHEMA_DRAFT_2026-10-22.md](37_DATA_010_CANONICAL_CONTEXT_SCHEMA_DRAFT_2026-10-22.md) تعریف شده؛ نگاشت source-of-truth/فیلدها در [43_DATA_002_006_007_SOURCE_OF_TRUTH_CROSSWALK_DRAFT_2026-10-22.md](43_DATA_002_006_007_SOURCE_OF_TRUTH_CROSSWALK_DRAFT_2026-10-22.md) و شکاف‌های دقیق گراف در [42_GATE1_READONLY_WORKFLOW_SOURCE_FINDINGS_2026-10-22.md](42_GATE1_READONLY_WORKFLOW_SOURCE_FINDINGS_2026-10-22.md) ثبت شده‌اند. این اسناد، قرارداد منطقی را برای طرح داده و تست ایزوله بهتر می‌کنند؛ هنوز source schema فیزیکی، transaction store، write path و delivery/receipt path را تأیید نمی‌کنند. هیچ tab یا workflow از این طریق تغییر نکرده است.
