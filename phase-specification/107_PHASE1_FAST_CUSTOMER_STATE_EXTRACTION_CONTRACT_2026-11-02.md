> **Schema reference:** detailed current logical field grouping is in [Spec 109 — canonical fast-state schema V2 reconciliation](109_PHASE1_CANONICAL_FAST_STATE_SCHEMA_V2_RECONCILIATION_2026-11-02.md). Existing V2 fixture workbook is a design reference only; the original six sheets remain protected until physical mapping is approved.

# قرارداد استخراج ضروریات و به‌روزرسانی سریع وضعیت مشتری — فاز یک

**تاریخ:** 2026-11-02  
**وضعیت:** DRAFT / OWNER-SCOPE-ALIGNED — قرارداد منطقی پیشنهادی؛ هنوز schema فیزیکی، Google Sheet یا workflow تغییر نکرده است.  
**دامنه:** فقط فاز یک؛ تکمیل Response Builder، استخراج حداقلی ضروریات برای پاسخ بعدی، ثبت رویداد و به‌روزرسانی سریع Customer_State.  
**خارج از دامنه:** استخراج کامل و تحلیل عمیق مشتری (فاز دو)، جریان‌های فاز چهار، ارسال واقعی، فعال‌سازی/انتشار، تغییر فیزیکی شیت تا پایان نگاشت و آزمون.

## 1. تصمیم دامنه‌ای که مالک تأیید کرده است

1. Response Builder وظیفهٔ پاسخ نهایی و مستند را دارد؛ این بخش در محدودهٔ deterministic/synthetic با T-500 بسته و freeze شده است.
2. فاز یک علاوه بر پاسخ‌گویی، فقط اطلاعاتی را استخراج و ذخیره می‌کند که برای پاسخ بهتر و سریع‌تر به تعامل بعدی ضروری است.
3. ورودی استخراج شامل پیام فعلی مخاطب، پاسخ نهایی تأییدشده توسط Response Guard و وضعیت قبلی مشتری است؛ نه کل تاریخچهٔ مکالمه.
4. پاسخ باید از همان مسیر/کانالی ارسال شود که ورودی از آن دریافت شده است. اطلاعات مسیر پاسخ باید از envelope رویداد ورودی حفظ شود و به یک کانال خاص hardcode نشود.
5. پس از پاسخ و ارسال، تحلیل کامل‌تر، استخراج جامع مکالمات و تحلیل رفتار/الگوها به فاز دو تعلق دارد. استخراج سریع فاز یک نباید به یک تحلیل‌گر سنگین یا چند Agent پرهزینه تبدیل شود.
6. فاز چهار پروژهٔ جداگانه‌ای است و این قرارداد هیچ تغییری در آن ایجاد نمی‌کند.

## 2. هدف داده‌ای

Customer_State باید یک **نمای جاری و فشرده به‌ازای هر مشتری در محدودهٔ یک کسب‌وکار** باشد؛ به‌طوری که برای پاسخ بعدی لازم نباشد تمام مکالمات خوانده شوند.

سه لایه را جدا نگه می‌داریم:

- **CRM_Final / Interaction Event:** رویدادهای پیام و پاسخ؛ برای هر ورودی یک رکورد قابل ردیابی و قابل بازیابی.
- **Customer_State:** آخرین وضعیت و حافظهٔ ضروری مشتری؛ یک رکورد جاری با version مشخص.
- **Business_Config_Master:** تنظیمات کسب‌وکار؛ مستقل از حافظهٔ مشتری.

CRM_Final منبع history است؛ Customer_State یک projection برای خواندن سریع است. خلاصه جایگزین رویداد خام نمی‌شود.

## 3. مرز استخراج سریع فاز یک

### 3.1 ورودی‌های مجاز استخراج‌گر

- scope و identity تأییدشده: Business_ID، Customer_ID و هویت کانال.
- پیام فعلی مخاطب، Inbound_Message_ID، Turn_ID، زمان و Conversation_ID در صورت وجود.
- Customer_State قبلی، با وضعیت Facts / Needs / Preferences / Active_Cases / Current_Request / Open_Questions.
- پاسخ نهایی پس از Response Guard؛ نه خروجی خام Writer یا پاسخ حذف/اصلاح‌نشده.
- covered/unresolved و evidence نهایی Guard فقط برای تعیین اینکه کدام بخش درخواست پاسخ داده شده یا باز مانده است.
- منبع معتبر کاتالوگ/CRM تنها وقتی برای تشخیص خرید یا سرویس واقعی لازم باشد و شناسهٔ آن در خروجی موجود باشد.

### 3.2 خروجی مورد انتظار

خروجی استخراج‌گر یک **State Delta** کوچک و نسخه‌دار است، نه بازنویسی کل پروندهٔ مشتری.

ساختار منطقی پیشنهادی:

    contract_version
    extraction_status
    business_id
    customer_id
    turn_id
    inbound_message_id
    expected_state_version
    delta:
      current_request
      facts
      needs
      preferences
      active_cases
      open_questions
      domain_interactions
      feedback_event
      conversation_summary_update
      memory_summary_update
    provenance
    warnings
    diagnostics

مقادیر extraction_status: NO_CHANGE، EXTRACTED، PARTIAL، REVIEW_REQUIRED، FAILED. خروجی خالی یا ناقص نباید به معنی پاک‌کردن دادهٔ قبلی باشد.

### 3.3 دسته‌های ضروری و کاربردشان

| دسته | چه چیزی نگه‌داری می‌شود | چه چیزی انجام نمی‌دهیم |
|---|---|---|
| Current_Request | قصد جاری، موضوع، موجودیت‌های درگیر، بخش‌های درخواست و وضعیت هر بخش | طبقه‌بندی عمیق شخصیت یا احتمال خرید |
| Facts | واقعیت‌های صریح/معتبر که روی پاسخ بعدی اثر دارند؛ همراه source و زمان | تبدیل حدس یا Customer_Insights به واقعیت |
| Needs | نیازهای جاری و حل‌نشدهٔ مشتری؛ وضعیت active/fulfilled/declined | استخراج فهرست بی‌پایان نیازهای احتمالی |
| Preferences | ترجیح صریح مشتری دربارهٔ محصول/خدمت، بودجه، واحد، زبان، لحن یا شیوهٔ پاسخ‌گویی | فعال‌کردن ترجیح صرفاً inferred به‌عنوان واقعیت قطعی |
| Active_Cases | شکایت، پشتیبانی، مسئله یا درخواست پیگیری که هنوز باز است | بستن شکایت صرفاً چون دستیار گفته «پیگیری می‌کنیم» |
| Open_Questions | اطلاعاتی که برای ادامهٔ همان درخواست لازم است و هنوز دریافت نشده | نگه‌داشتن سؤال حل‌شده در صف پیگیری |
| Domain_Interactions | خرید/خدمت/تعامل مهم و مرتبط با درخواست بعدی، با نوع منبع و سطح تأیید | تبدیل گفتهٔ مشتری به خرید تأییدشده یا مقدار خرید به موجودی فعلی کاتالوگ |
| Feedback_Event | تعریف، نارضایتی یا اصلاح صریحی که روی پاسخ بعدی/کیفیت خدمت اثر مستقیم دارد | امتیازدهی عاطفی یا تحلیل sentiment کامل |
| Conversation_Summary | موضوع فعلی، موجودیت‌های فعال، قیود، تصمیم‌ها و pendingها | کپی transcript یا خلاصهٔ کل تاریخچه |
| Memory_Summary | نکات ماندگار و مفید برای گفتگوهای بعدی | پروفایل‌سازی، demographic enrichment یا تحلیل بازاریابی |

### 3.4 اولویت ذخیره‌سازی

**ضروری در فاز یک:**
- درخواست و بخش‌های باز آن؛
- شکایت/پشتیبانی باز و اقدام بعدی لازم؛
- نیاز صریح و ترجیح صریح؛
- fact ضروری و دارای منبع؛
- رویداد خرید/خدمت مهم با تفکیک customer-reported از source-verified؛
- سؤال حل‌نشده؛
- آخرین پیام، شناسه‌ها، زمان‌ها و پنجرهٔ پنج تبادل کامل.

**اختیاری و فقط در صورت اثر مستقیم بر پاسخ بعدی:**
- feedback صریح؛
- علاقه یا الگوی تکرارشونده که مشتری روشن بیان کرده؛
- قید یا محدودیت موقت.

**خارج از استخراج سریع فاز یک / متعلق به فاز دو:**
- تحلیل عمیق احساسات و شخصیت؛
- امتیازدهی لید و احتمال خرید؛
- دسته‌بندی بازاریابی و ارزش طول عمر مشتری؛
- الگوهای رفتاری چندماهه و تحلیل روند؛
- استخراج جامع تمام جزئیات مکالمات قدیمی؛
- Customer_Insights یا Buying_Signals تحلیلی گسترده.

## 4. قواعد اعتبار و provenance

هر مقدار قابل استفاده باید منشأ مشخص داشته باشد. ساختار حداقلی یک fact/preference/case:

- key و value؛
- value_type؛
- evidence_class: explicit، source_verified، derived، inferred، unknown؛
- claim_status: customer_reported، verified، tentative، disputed، stale، superseded، resolved؛
- source_type و source_ref؛
- source_turn_id / inbound_message_id در صورت ارتباط؛
- observed_at؛
- supersedes_ref در صورت جایگزینی مقدار قدیمی.

قواعد:

1. **پیام مشتری** می‌تواند گفتهٔ مشتری را ثابت کند؛ نه لزوماً صحت بیرونی آن را. «خریدم» با وضعیت customer_reported ذخیره می‌شود، مگر سفارش/منبع معتبر آن را تأیید کند.
2. **منبع معتبر کسب‌وکار** می‌تواند وضعیت کاتالوگ یا سفارش را تأیید کند؛ ولی به‌تنهایی علاقه یا ترجیح مشتری را ثابت نمی‌کند.
3. **پاسخ دستیار** منبع واقعیت دربارهٔ مشتری نیست. فقط می‌تواند برای ثبت پاسخ آماده‌شده، بخش‌های پاسخ‌داده‌شده و وضعیت turn استفاده شود.
4. توصیهٔ محصول/خدمت به معنی پذیرش مشتری نیست. خرید، انتخاب یا رضایت فقط با گفته/رویداد معتبر مشتری ثبت می‌شود.
5. ترجیح inferred می‌تواند با برچسب tentative نگه داشته شود، اما نباید با ترجیح explicit رقابت کند یا جای آن را بگیرد.
6. پاسخ «مشکل را پیگیری می‌کنیم» به معنی حل‌شدن complaint نیست. resolved فقط با مدرک معتبرِ رفع مشکل/تأیید مشتری ثبت می‌شود.
7. اطلاعات نامشخص، خالی یا بدون منبع، با مقدار حدسی پر نمی‌شود.

## 5. قواعد ادغام State Delta و جلوگیری از ازدست‌رفتن داده

عملیات مجاز باید صریح باشند: ADD، CONFIRM، UPDATE_WITH_SOURCE، SUPERSEDE، MARK_STALE، RESOLVE و NO_CHANGE.

- missing، null و empty در delta به‌صورت پیش‌فرض **no-op** هستند؛ هیچ‌کدام فرمان پاک‌کردن مقدار قبلی نیستند.
- صفر و false مقدار معتبرند و نباید مانند خالی تفسیر شوند.
- overwrite بدون provenance و state version ممنوع است.
- ترجیح/واقعیت قدیمی superseded می‌شود، نه اینکه history و source آن حذف شود.
- حل درخواست فقط بخش مربوط را از Open_Questions خارج می‌کند؛ بخش‌های دیگر درخواست حفظ می‌شوند.
- چند شکایت/پرونده با شناسهٔ مستقل نگه داشته می‌شوند؛ یک status عمومی جایگزین همهٔ آن‌ها نمی‌شود.
- خرید و خدمت در Domain_Interactions با domain/event_type و verification_status جدا می‌شوند.
- اجرای دوبارهٔ همان inbound با همان Idempotency_Key باید همان رویداد و همان delta را ادامه دهد؛ نباید turn یا fact تکراری بسازد.
- هر به‌روزرسانی Customer_State باید expected_state_version داشته باشد. mismatch باعث conflict/re-read/merge کنترل‌شده می‌شود، نه overwrite آخرین state.
- شکست استخراج نباید پیام یا پاسخ را حذف کند. رویداد خام و پاسخ آماده‌شده باید قابل بازیابی بمانند و delta ناموفق برای retry مستقل حفظ شود.

## 6. زمان‌بندی تعامل، پاسخ و تحویل

ورودی، پاسخ آماده‌شده و تحویل سه وضعیت مستقل‌اند:

| رویداد | ثبت لازم | اثر بر وضعیت جاری |
|---|---|---|
| Inbound received | رویداد ورودی و شناسهٔ idempotency | Last_Message_At به‌روز می‌شود؛ Current_Request می‌تواند pending شود |
| Response prepared | پاسخ نهایی Guard‌شده و response status | پاسخ آماده است؛ هنوز delivered تلقی نمی‌شود |
| Essential delta prepared | State Delta و Extraction_Status | تغییرات دارای منبع آمادهٔ merge هستند |
| Delivery confirmed | تأیید/شناسهٔ رسید کانال، در صورت ارائه | Last_Response_At به‌روز؛ turn واجد شرایط Recent_Turns می‌شود |
| Delivery failed/unknown | failure/receipt status و provider reference در صورت وجود | turn به‌عنوان exchange کامل ثبت نمی‌شود؛ از ارسال مجدد کور جلوگیری می‌شود |
| State persistence failed | event و delta قبلی حفظ می‌شود | فقط update/reconciliation تکرار می‌شود؛ پیام دوباره ارسال نمی‌شود |

پاسخ باید از reply route همان inbound dispatch شود؛ حداقل اطلاعات route شامل Channel، Channel_Account_ID، Conversation_ID و Recipient/Platform_User_ID در envelope رویداد است. این اطلاعات نباید از متن کاربر حدس زده شوند.

**مرز سرعت:** استخراج سریع باید فقط یک delta کوچک بسازد. تحلیل کامل بعد از ارسال یا مسیر جداگانهٔ فاز دو است. هر عملیات پس از ارسال در فاز یک صرفاً finalize کردن receipt/state lifecycle است، نه تحلیل مجدد مکالمه.

## 7. schema منطقی پیشنهادی Customer_State

یک ردیف به‌ازای ترکیب Business_ID + Customer_ID؛ Channel identityها درون ردیف نگه‌داری می‌شوند تا یک Customer_ID بتواند چند هویت کانالیِ تأییدشده داشته باشد.

| گروه | ستون منطقی پیشنهادی | نوع | ضرورت |
|---|---|---|---|
| Scope | Business_ID | string | required |
| Scope | Customer_ID | string | required |
| Scope | Channel_Identities | JSON array | required برای کانال‌های مجاز |
| Version | State_Version | integer | required |
| Profile | Profile | JSON object | optional، فقط اطلاعات ضروری |
| Durable state | Facts | JSON array/object | required |
| Durable state | Needs | JSON array | required |
| Durable state | Preferences | JSON array | required |
| Cases | Active_Cases | JSON array | required |
| Request | Current_Request | JSON object | required |
| Request | Open_Questions | JSON array | required |
| Domain | Domain_Interactions | JSON array | required |
| Summary | Conversation_Summary | string | required |
| Summary | Memory_Summary | string | required |
| Context | Recent_Turns | JSON object {max_turns:5,items:[]} | required |
| Lifecycle | Last_Inbound_Message_ID | string | required |
| Lifecycle | Last_Turn_ID | string | required |
| Lifecycle | Last_Message_At | timestamp | required |
| Lifecycle | Last_Delivered_Turn_ID | string/null | required |
| Lifecycle | Last_Response_At | timestamp/null | required |
| Lifecycle | State_Update_Status | enum | required |
| Lifecycle | Updated_At | timestamp | required |
| Safety | Opt_Out | boolean/unknown | فقط پس از رفع ابهام semantics |
| Safety | Contact_Preference | typed value/unknown | فقط با تفکیک از consent |

Recent_Turns شامل دقیقاً پنج تبادل کامل قبلی به ترتیب زمانی است؛ هر آیتم هر دو متن Customer_Message و Assistant_Response، Turn_ID، Inbound_Message_ID، زمان و Delivery_Status دارد. Current_Inbound بیرون این پنجره است. ورودی pending/failed/unknown به‌صورت تبادل کامل وارد پنجره نمی‌شود.

Memory_Summary باید از Facts/Needs/Preferences/Cases/Domain_Interactions جاری قابل بازسازی باشد؛ متن خلاصه به‌تنهایی منبع حقیقت نیست.

## 8. schema منطقی پیشنهادی CRM_Final

CRM_Final برای تاریخچهٔ تعامل و ممیزی باقی می‌ماند. حداقل مجموعهٔ منطقی برای رویدادهای جدید:

- Scope: Business_ID، Customer_ID، Channel، Channel_Account_ID، Platform_User_ID؛
- Event IDs: Conversation_ID، Turn_ID، Inbound_Message_ID، Idempotency_Key؛
- Inbound: Received_At، Customer_Message؛
- Response: Assistant_Response، Response_Prepared_At، Response_Status؛
- Delivery: Delivery_Status، Delivery_Confirmed_At، Provider_Message_ID؛
- Processing: Processing_Status، Extraction_Status، Error_Code؛
- Delta: Extraction_Delta، State_Version_Before، State_Version_After؛
- Audit: Created_At، Updated_At.

این مجموعه **طرح منطقی** است، نه هدر نهایی مصوب. ستون‌های فعلی CRM_Final به‌صورت تاریخی حفظ می‌شوند؛ تا پیش از مهاجرت و read-back، ستون/ردیف قدیمی حذف یا جابه‌جا نمی‌شود.

## 9. تطبیق با شیت‌های فعلی و محدودیت‌های فیزیکی

### Customer_State

گزارش قبلی 58 ستون A:BF را نشان می‌دهد. ستون‌های تکراری Q/AG، R/AH، S/AI، Y/AV، Z/AW، AA/AY، AB/AZ و AC/AX نباید با نام header به object تبدیل یا بدون تعیین precedence overwrite شوند. ستون AD با header تکراری Memory_Version در نمونه مقدار سرویس دارد؛ نباید به memory version نگاشت شود. BD و BE نیز به دلیل ابهام contact/opt-out قابل نوشتن نیستند.

تا قبل از تعیین تکلیف precedence، adapter باید داده را به‌صورت ماتریس مرتب positional بخواند و write فقط با column index/range تأییدشده انجام شود. این سند هیچ‌یک از headerهای فعلی را rename/delete نمی‌کند.

### CRM_Final

گزارش فعلی 49 ستون را نشان می‌دهد. فیلدهای A:F شامل User_ID، Turn_ID، Inbound_Message_ID، Created_At، Customer_Message و Assistant_Response برای event مفیدند؛ بقیهٔ ستون‌های profile/analysis/history در بسیاری از ردیف‌ها snapshot هستند، نه event ledger مستقل. Business_ID، Channel، Channel_Account_ID و Delivery_Status مستقل در headerهای گزارش‌شده وجود ندارند.

### Business_Config_Master

گزارش مالک 20 header A:T و یک ردیف داده دارد. business_id موجود است؛ config_status وجود دارد اما enum و معنای فعال بودن آن هنوز از روی header ثابت نشده است. greeting_enabled، emoji_enabled و offer_help تنظیمات رفتاری‌اند، نه active status کسب‌وکار. یک ردیف داده اثبات‌کنندهٔ رفتار چندکسب‌وکاری نیست.

### Identity blocker

کلید هدف: Business_ID + Channel + Channel_Account_ID + Platform_User_ID → Customer_ID. شیت‌های اصلی گزارش‌شده ستون‌های این کلید را کامل ندارند و identity-map عملیاتی تأیید نشده است. در main فعلی Identify Business مقدار A001 را hardcode می‌کند و Load Customer State فقط بر اساس User_ID و اولین ردیف جست‌وجو می‌کند. قبل از هر write باید این مسیر fail-closed و scope-safe شود.

## 10. معیارهای پذیرش پیش از پیاده‌سازی فیزیکی

1. سلام/تشکر/no-change نباید حافظهٔ پایدار بی‌جهت بسازد.
2. نیاز صریح در پیام مشتری با source Turn_ID ذخیره شود.
3. preference explicit در برابر inferred جدا بماند؛ inferred نتواند explicit را overwrite کند.
4. شکایت جدید با status open ساخته شود؛ پاسخ «پیگیری می‌کنیم» آن را resolved نکند.
5. شکایت فقط با مدرک معتبر resolved شود و از Open_Questions حذف کنترل‌شده انجام گیرد.
6. ادعای خرید مشتری customer_reported بماند؛ خرید source-verified فقط با منبع سفارش/تراکنش معتبر.
7. مقدار Quantity در تاریخچهٔ خرید هرگز Inventory کاتالوگ نشود.
8. درخواست چندبخشی؛ فقط parts پاسخ‌داده‌شده بسته شوند و باقی unresolved بمانند.
9. پنج تبادل کامل حفظ شوند و Current_Inbound جدا باشد؛ پاسخ بدون delivery confirmation به‌عنوان completed exchange وارد نشود.
10. همان Inbound_Message_ID retry‌شده رکورد/fact تکراری نسازد.
11. متن یکسان با Inbound_Message_ID متفاوت، در صورت معتبر بودن، turn مستقل بماند.
12. Customer A/B، Business A/B و دو Channel Account با هم نشت داده نداشته باشند.
13. conflict در State_Version باعث overwrite بی‌قید نشود.
14. missing/null/empty/0/false/unknown/source-error متمایز بمانند.
15. شکست extractor یا Customer_State updater، event و final answer را از بین نبرد؛ delta برای retry مستقل باقی بماند.
16. delivery failed/unknown به delivered تبدیل نشود و sender دوباره فراخوانی نشود.
17. حجم/شکل State Delta محدود و در بودجهٔ fast path باقی بماند.
18. هیچ data item بدون source_ref و evidence_class وارد Facts/Preferences قطعی نشود.

## 11. ترتیب اجرای پیشنهادی

- **S1 — Schema freeze منطقی:** نام/نوع/ضرورت هر فیلد Customer_State و CRM_Final و sub-schemaهای JSON مصوب شود.
- **S2 — Physical mapping:** ستون‌های موجود Customer_State/CRM_Final به schema منطقی map شوند؛ تکراری‌ها، AD، BD/BE، timestamp/status precedence و فقدان business/channel identity حل شوند. هیچ شیتی تا تصویب mapping تغییر نمی‌کند.
- **S3 — Extraction contract harness:** ورودی‌های واقعی‌شکل اما کاملاً synthetic؛ خروجی JSON extractor، provenance و delta assertions.
- **S4 — Merge/idempotency harness:** merge نسخه‌دار، conflict، retry، no-op null/empty و حفظ state قبلی.
- **S5 — Fast path candidate:** استخراج سبک + Guard-final response + CRM event/state projection در یک candidate بدون Sheets/CRM/Channel I/O.
- **S6 — Physical write readiness:** فقط پس از PASS و تصمیم صریح دربارهٔ محدودیت Google Sheets در concurrency/atomicity، نوشتن در candidate/mock و سپس پیاده‌سازی محدود با read-back و rollback plan. هیچ main workflow activation یا send authorization از این قرارداد نتیجه نمی‌شود.

## 12. مرزبندی باقی‌مانده

- این قرارداد فقط فاز یک است. فاز دو مالک تحلیل جامع/استخراج کامل/تحلیل رفتار و enrichment است.
- فاز چهار خارج از دامنه است و نباید برای تکمیل این کار بازبینی یا تغییر داده شود.
- Response Builder deterministic scope در T-500 بسته و freeze است؛ این قرارداد استخراج سریع را به آن اضافه می‌کند، نه اینکه دوباره تست‌های پاسخ‌ساز را از نو باز کند.
- هیچ شیت، tab، header، workflow یا مسیر ارسال در زمان تهیهٔ این سند تغییر نکرده است.


## Addendum — provider-scoped message identity and transport evidence (2026-11-02)

Bale's official Bot API documentation identifies `Chat.id` as the conversation identifier and `Message.message_id` as unique within that conversation. Therefore the event idempotency contract is:

`Business_ID + Channel + Channel_Account_ID + Conversation_ID + Inbound_Message_ID`

For Bale, Conversation_ID is the provider Chat.id. Platform_User_ID remains a separate part of customer identity resolution:
`Business_ID + Channel + Channel_Account_ID + Platform_User_ID -> Customer_ID`.

Do not use Platform_User_ID as a replacement for Conversation_ID in event idempotency, especially for group chats where sender identity and conversation identity are different. No message-text hash is accepted as the sole idempotency key.

The reviewed public Bale Bot API documentation says successful `sendMessage` returns the sent Message object. The documented Update object types reviewed are incoming message / edited message / callback / pre-checkout events; a client delivery or recipient-read receipt is not documented in the reviewed Bot API surface. Record a successful method response as provider acceptance / send acknowledgement, not proof that a recipient received or read the message. A separate partner/business capability, if any, must be independently verified before use.

Recent_Turns item requirements are refined to include Turn_ID, Conversation_ID, Inbound_Message_ID, both message texts, delivery status, delivery receipt/reference, delivery-confirmed timestamp and a source reference for the confirmation. Legacy items without those elements remain legacy context, not confirmed-complete exchanges.


## Superseding lifecycle addendum — provider acceptance versus recipient delivery (2026-11-02)

This addendum supersedes the earlier Section 6 rule that required recipient-delivery confirmation before a turn could enter Recent_Turns.

For conversational continuity, Recent_Turns eligibility is based on successful provider send acceptance, not recipient delivery/read:
- send_status=accepted only when the provider returns a successful API result and a provider_message_id.
- send_accepted_at and send_acceptance_source_ref are required.
- recipient_delivery_status remains unknown unless a separately supported authoritative receipt proves delivered/failed.
- recipient_read_status remains unknown unless a supported read receipt exists.
- A failed or ambiguous send does not enter Recent_Turns. An ambiguous timeout must not cause a blind resend.
- Request parts progress to response_sent after provider acceptance; recipient-delivered/read remain separate optional facts.
- Canonical times are Last_Response_Accepted_At and optional Last_Recipient_Delivered_At. Legacy Last_Response_At is read-only until physical mapping is approved.

Canonical Recent_Turns item requires Turn_ID, Conversation_ID, Inbound_Message_ID, both message texts, Send_Status=accepted, Provider_Message_ID, Send_Accepted_At and Send_Acceptance_Source_Ref. Recipient delivery/read statuses are stored independently and may remain unknown. Window size remains five.

The prior test rule in candidate v0.4 (delivery-confirmed-only) is superseded by candidate v0.5, execution 3837, which passed 46/46 cases and 102/102 assertions as PASS_CANDIDATE.
