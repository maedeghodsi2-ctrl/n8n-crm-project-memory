# پرامپت #28 — ساخت واقعی لایهٔ آزمایشی Canonical Adapter در Google Sheets

**Workbook:** Bale_CRM_Test  
**URL:** https://docs.google.com/spreadsheets/d/13lzf5dHPRnVM2TNbVsdQLMPtvDxtw9zTsNV-TWHYlh4/edit  
**هدف:** به‌جای گزارش‌گیری دوباره، چهار تب آزمایشیِ تمیز، قابل‌خواندن و پرشده بساز تا توسعه و تست Adapter بر پایهٔ قرارداد و دادهٔ موجود پیش برود.

## نقش و محدودیت دسترسی

تو فقط به Google Sheets دسترسی داری. قرار نیست n8n، Workflow، GitHub، Qdrant، API یا credential را بررسی کنی. خروجی تو باید **خود تب‌های جدید و داده‌های داخل آن‌ها** باشد، نه صرفاً پیشنهاد یا گزارش متنی.

## قوانین غیرقابل‌مذاکره

1. هیچ‌کدام از شش تب اصلی را تغییر نده: `CRM_Final`, `Customer_State`, `product`, `Services`, `Business_Config_Master`, `Business Profile`. نه سلول، نه فرمول، نه قالب، نه نام تب.
2. تب‌های آزمایشی موجود را هم ویرایش نکن. فقط چهار تب جدید با نام‌های یکتای زیر بساز. اگر هر نام از قبل وجود دارد، آن را overwrite نکن؛ در گزارش توقف و نام موجود را اعلام کن.
3. برای fixture از دادهٔ مصنوعی استفاده کن. متن واقعی، نام، تماس، profile یا مقدار داده‌ای از تب‌های اصلی را کپی نکن. برای ساخت Adapter legacy فقط می‌توانی headerهای `CRM_Final` را بخوانی؛ ردیف‌های دادهٔ اصلی ممنوع‌اند.
4. تب‌های `TEST_` موجود را فقط برای درک ساختار و استفاده از داده‌های مصنوعی همان تب‌ها بخوان. آن‌ها را تغییر نده.
5. هرگز برای پرکردن جای خالی حدس نزن. هر نگاشت مبهم را `UNKNOWN` یا `REJECTED_AMBIGUOUS` ثبت کن و دلیل بده.
6. مقدارهای missing، null، رشتهٔ خالی، `unknown`، آرایهٔ خالی، عدد صفر و `false` را یکسان‌سازی نکن.
7. خروجی باید مستقل و قابل ممیزی باشد. هر ردیف باید شناسهٔ مصنوعی و ارجاع منبع آزمونی داشته باشد. دادهٔ اصلی نباید در هیچ خروجی جدید ظاهر شود.

## نام دقیق چهار تب جدید

1. `TEST_Adapter_V1_Field_Map`
2. `TEST_Adapter_V1_Source_Scope`
3. `TEST_Adapter_V1_Context_Output`
4. `TEST_Adapter_V1_Validation`

فقط اگر هر چهار نام هنوز وجود ندارند، آن‌ها را ایجاد و پر کن. ابتدا از نبودن همین چهار نام مطمئن شو.

---

## تب 1 — TEST_Adapter_V1_Field_Map

یک ردیف برای هر header از 49 header گزارش‌شدهٔ `CRM_Final` بساز. ستون‌ها:

`Map_ID, Source_Tab, Source_Field, Target_Context_Path, Mapping_Type, Transformation_Rule, Evidence_Class, Missing_Null_Empty_Rule, Authority_Level, Mapping_Status, Notes`

قواعد:
- هر 49 header باید دقیقاً یک بار ثبت شوند؛ `Source_Field` را تغییر نده.
- `Mapping_Type` یکی از `DIRECT`, `TRANSFORM`, `DERIVED`, `NON_AUTHORITATIVE_SNAPSHOT`, `OPTIONAL`, `DO_NOT_MAP`, `UNKNOWN` باشد.
- `Evidence_Class` بین `EXPLICIT`, `INFERRED`, `SYSTEM`, `LEGACY_UNKNOWN`, `NOT_APPLICABLE` تمایز بگذارد. صرف وجود فیلدهایی مانند `Customer_Insights`، `Likes` یا `Preferences`، صریح‌بودن یا اعتبار fact را ثابت نمی‌کند.
- `Assistant_Response` به معنی تحویل قطعی نیست؛ `Response_Status` و `Last_Response_At` به‌تنهایی تأیید تحویل نیستند. برای ردیف legacy، وضعیت delivery را `unknown_legacy` یا معادل روشن آن نگه دار.
- `Purchase_Count`, `Last_Purchase`, `Last_Service` و فیلدهای مشابه قدیمی را snapshot غیرمرجع ثبت کن؛ از آن‌ها رویداد خرید/خدمت قطعی نساز.
- هیچ target path برای دادهٔ ناموجود/نامعلوم اختراع نکن. برای `Business_ID`, `Channel` و فیلدهای delivery که در 49 header حضور ندارند، در Notes ثبت کن که از این source قابل استخراج نیستند و باید از scope/config جداگانه تأمین شوند.

## تب 2 — TEST_Adapter_V1_Source_Scope

این تب مرز هویت legacy row را برای تست شفاف می‌کند. ستون‌ها:

`Scope_ID, Source_Tab, Source_Row_Ordinal, Source_Record_Ref, Business_ID, Customer_ID, Legacy_User_ID, Turn_ID, Inbound_Message_ID, Scope_Binding_Type, Mapping_Status, Evidence_Refs_JSON, Rejection_Reason`

قواعد:
- فقط برای ردیف‌های مصنوعی `TEST_Legacy_CRM_Final` و شناسه‌های مصنوعی تب‌های TEST_ ایجاد کن.
- `Business_ID` را از روی شباهت username، متن پیام یا User_ID حدس نزن. اگر رابطهٔ یکتا و صریح با `TEST_Customer_State` یا `TEST_Channel_Identity_Map` قابل اثبات نیست، `Mapping_Status=REJECTED_AMBIGUOUS` و دلیل ثبت کن.
- چون legacy `CRM_Final` فیلد `Business_ID` ندارد، پذیرش legacy row بدون ستون business فقط با یک binding تک‌کسب‌وکاری صریح مجاز است. برای dataset دوکسب‌وکاری، scope برای هر ردیف باید جدا و قابل ردیابی باشد.
- `Source_Row_Ordinal` فقط برای ردیف دادهٔ `TEST_Legacy_CRM_Final` است، نه تب اصلی. شمارهٔ ردیف نباید تنها شناسهٔ پایدار باشد؛ `Source_Record_Ref` مصنوعی/مشتق از شناسه‌های ثابت همان TEST_ ردیف را بساز.
- ردیف‌های ردشده را حذف نکن. این‌ها fixture منفی ضروری‌اند.

## تب 3 — TEST_Adapter_V1_Context_Output

این تب خروجیِ موردانتظارِ Adapter را با یک ردیف به‌ازای هر **درخواست تست/turn جاری** ثبت می‌کند. ستون‌ها دقیقاً:

`Adapter_Test_ID, Scope_ID, Source_Record_Ref, Context_Contract_Version, Business_ID, Customer_ID, Current_Inbound_JSON, Profile_JSON, Facts_JSON, Preferences_JSON, Needs_JSON, Pain_Points_JSON, Complaints_JSON, Current_State_JSON, Purchase_History_JSON, Service_History_JSON, Active_Cases_JSON, Recent_Turns_JSON, Conversation_Summary_JSON, Memory_Summary_JSON, Customer_Insights_JSON, Open_Questions_JSON, Priority_Signals_JSON, Buying_Signals_JSON, Risk_Flags_JSON, Automation_State_JSON, Last_Message_At, Last_Response_At, Memory_Version, Processing_Status, Response_Status, Delivery_Status, Followup_State, Next_Followup_At, Last_Followup_At, Contact_Preference, Opt_Out, Source_Refs_JSON, Adapter_Status, Adapter_Warnings_JSON`

Rules for values:
- هر ستون `*_JSON` حاوی JSON معتبر باشد، نه JSON ناقص؛ اگر داده‌ای وجود ندارد از نمایشی استفاده کن که نبودن را از مقدار خالی/unknown جدا کند و این قرارداد را در Validation توضیح بده.
- ساختار objectهای context باید حداقل این کلیدها را پشتیبانی کند:
  - `Profile`: profile fields only when present.
  - `Facts`: factهای دارای منبع مشخص؛ از `Customer_Insights` به‌طور خودکار fact نساز.
  - `Preferences`: value، evidence type، source turn و timestamp اگر واقعاً موجودند؛ در غیر این صورت evidence type برابر unknown بماند.
  - `Current_State`: current intent/topic، active entities، constraints، decision، next action و open questions در صورت وجود.
  - `Purchase_History`, `Service_History`, `Active_Cases`, `Recent_Turns`, `Automation_State`: ساختار جداگانه و JSON معتبر.
- `Recent_Turns_JSON` حداکثر پنج **تبادل کامل قبلی** را به ترتیب زمانی از قدیمی به جدید نگه دارد؛ هر تبادل باید پیام مشتری و پاسخ متناظر هر دو را داشته باشد. inbound جاری نباید داخل پنجرهٔ قبلی تکرار شود.
- `Current_Inbound_JSON` باید پیام/Turn/Inbound_Message_ID جاری را جداگانه نشان دهد؛ `Turn_ID` را به‌جای `Inbound_Message_ID` قرار نده.
- فیلدهای Purchase/Service snapshot را از رویداد مرجع خرید/خدمت جدا برچسب بزن؛ از شمارنده‌های قدیمی، تاریخچهٔ قطعی تولید نکن.
- برای legacy row، `Delivery_Status` به‌صورت `unknown_legacy` بماند مگر fixture خودش رسید تأیید واقعی/ساختگیِ صریح داشته باشد؛ متن Assistant_Response یا Last_Response_At مدرک تحویل نیست.
- کلید داده باید با `Business_ID + Customer_ID` scope شود. نبودن Business_ID یا Customer_ID، یا binding مبهم، باید خروجی reject/blocked بسازد، نه انتخاب اولین ردیف.
- `Opt_Out=true` باید مستقل و صریح حفظ شود و تحت هیچ شرایطی به false یا unknown تبدیل نشود.
- همهٔ شناسه‌ها و اطلاعات افراد باید ساختگی باشند؛ از ردیف‌های اصلی هیچ مقداری کپی نکن.

## تب 4 — TEST_Adapter_V1_Validation

حداقل 15 تست/Assertion را به ردیف‌های مستقل تبدیل کن. ستون‌ها:

`Validation_ID, Adapter_Test_ID, Test_Group, Scenario, Input_Refs_JSON, Expected_Status, Expected_Behavior, Required_Assertions_JSON, Negative_Assertions_JSON, Actual_Check_Result, Validation_Status, Failure_Reason, Evidence_Refs_JSON`

حتماً این حالت‌ها پوشش داده شوند:
1. Basic legacy mapping با binding تک‌کسب‌وکاری صریح.
2. نبود Business_ID → reject.
3. منبع مشترک بدون Business_ID و بدون binding صریح → reject.
4. جداسازی دو Business_ID حتی اگر Legacy_User_ID یا شناسهٔ کانال یکسان باشد.
5. نبود Customer_ID/User_ID → reject.
6. نگه‌داشتن حداکثر پنج تبادل کامل قبلی با ترتیب زمانی درست.
7. پیام قبلی بدون Assistant_Response وارد Recent_Turns نشود.
8. current inbound از Recent_Turns جدا بماند.
9. Customer_Insights به‌تنهایی Fact صریح نسازد.
10. preference بدون provenance با evidence type ناشناخته باقی بماند.
11. تفاوت missing/null/empty/unknown/empty array/0/false حفظ شود.
12. Response_Status/Last_Response_At مدرک تحویل محسوب نشوند.
13. purchase/service snapshots به event قطعی تبدیل نشوند.
14. Turn_ID و Inbound_Message_ID متمایز بمانند.
15. ترکیب ردیف‌های دارای/فاقد Business_ID باهم fail-closed شود.
16. Opt_Out=true بدون تغییر حفظ شود.
17. source ref مفقود یا header duplicate/ambiguous باعث guess کردن نشود.

در `Validation_Status` فقط `PASS`, `FAIL`, `NOT_CHECKABLE` یا `BLOCKED_AMBIGUOUS_SOURCE` به‌کار ببر. اگر دادهٔ موجود برای assertion کافی نیست، آن را NOT_CHECKABLE یا BLOCKED ثبت کن؛ PASS ساختگی نزن.

## روش ساخت و بازبینی

1. ابتدا حضور/عدم حضور نام دقیق هر چهار تب جدید را بررسی کن. اگر هرکدام از قبل موجود است، هیچ چیزی را overwrite نکن؛ متوقف شو و فقط نام تب‌های موجود را گزارش بده.
2. headerها و فقط داده‌های synthetic تب‌های `TEST_` لازم را بخوان. هیچ data row از تب‌های اصلی نخوان.
3. چهار تب جدید را بساز و همهٔ ردیف‌ها را داخلشان بنویس؛ گزارش یا schema خالی به‌تنهایی کافی نیست.
4. پس از نوشتن، همان چهار تب جدید را دوباره بخوان و header/order، تعداد ردیف‌ها، JSON معتبر و assertionهای validation را کنترل کن.
5. تعداد ردیف‌ها و نتیجهٔ واقعی را ثبت کن. هر FAIL یا NOT_CHECKABLE را دقیق گزارش بده؛ هیچ موردی را صرفاً برای رسیدن به همه PASS تغییر وضعیت نده.
6. در پایان صریحاً تأیید کن که شش تب اصلی و نه تب TEST_ موجود بدون تغییر مانده‌اند.

## قالب پاسخ نهایی

به فارسی، کوتاه و قابل اجرا:
- چهار تب ایجادشده + تعداد ردیف هرکدام.
- تعداد assertionهای واقعی PASS/FAIL/NOT_CHECKABLE/BLOCKED.
- تعداد source rowهای پذیرفته و ردشده، و دلیل رد.
- تعداد recent turns معتبر که ساخته شد و تأیید جدایی current inbound.
- مشکلات و blockerهای باقی‌مانده.
- تأیید اینکه هیچ تب اصلی یا TEST_ قبلی تغییر نکرد.
- بدون بازنشر دادهٔ ردیفی، متن مشتری یا هر مقدار حساس.

**این کار را انجام بده؛ فقط راهنمایی نده و ساخت را به کاربر واگذار نکن.**
