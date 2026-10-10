# مرجع اصلی پروژه n8n CRM

آخرین بازبینی مستندات: 2026-10-10T16:27:09Z (2026-10-10T18:27:09+02:00 Europe/Warsaw). این فایل خلاصهٔ وضعیت جاری است؛ برای سابقهٔ کامل هر تست به SESSION_LOG.md مراجعه کن و پیش از هر تغییر، وضعیت زندهٔ n8n را دوباره بخوان.

## هدف پروژه
ساخت یک سامانهٔ عمومی و قابل توسعهٔ CRM/اتوماسیون چندایجنته روی n8n. پیام مشتری از Bale وارد می‌شود؛ سیستم ورودی را آماده و اعتبارسنجی می‌کند، هویت و وضعیت مشتری و حافظه را می‌خواند، Business Context را می‌سازد، Planner و Task Generator نیازها را مشخص می‌کنند، Query Builder تخصصی درخواست‌های product/service/CRM را آماده می‌کند و زیرورک‌فلوها دادهٔ داخلی را جست‌وجو می‌کنند. سپس سیستم باید پاسخ مناسب تولید کند و داده‌های CRM/حافظه را به‌روز نگه دارد.

- Google Sheets منبع دادهٔ کسب‌وکار و بخشی از وضعیت/حافظهٔ مشتری است.
- Qdrant برای retrieval و جست‌وجوی معنایی با فیلترهای ساختاریافته استفاده می‌شود.
- هدف نهایی فقط فروش نیست؛ معماری قرار است بعداً تحلیل مشتری، follow-up، کارهای مدیریتی و چندکسب‌وکاره را هم پشتیبانی کند.
- طراحی باید generic باشد؛ داده‌های روغن/خودرو، دادهٔ تست فعلی‌اند نه منطق ثابت سیستم.
- وب یا دانش عمومی نباید جای دادهٔ داخلی کسب‌وکار را بگیرد.

## قاعدهٔ اجرایی برای تمام نشست‌های بعدی

دیباگ باید گلوگاه‌محور باشد، نه node-by-node از ابتدا تا انتها. وضعیت و PASSهای مستندشده را reuse کن؛ از آخرین execution و output نود مشکوک شروع کن، فقط نود هدف و در صورت نیاز همسایهٔ مستقیمش را بررسی کن، یک متغیر را تغییر بده و همان مسیر کوتاه را دوباره اجرا کن. بررسی کامل graph فقط برای شواهد مسئلهٔ معماری/اتصال یا وقتی محل ایراد نامشخص است. برای جزئیات، `AI_RULES.md` بخش «روش اجباری دیباگ گلوگاه‌محور» مرجع است.

## اکنون در چه مرحله‌ای هستیم؟
پوشش Qdrant برای 20 محصول، read-back شناسه‌های 1001 تا 1020 و فیلترهای دقیق محصول تأیید شده‌اند. تست معتبر caller در Execution 1968 با پیام «روغن موتور کاسترول 10W40 برای پژو 405 می‌خوام» از Planner و Product Query Builder تا Product Lookup و Knowledge Builder موفق شد؛ فیلترهای category=روغن موتور، brand=کاسترول، car=پژو 405 ساخته شدند و فقط محصول 1009 (Price=920000، Inventory=14) حفظ شد. اجرای مسیر هنوز در Knowledge Builder پایان می‌یابد؛ ساخت/تحویل پاسخ نهایی تأیید نشده است. همچنین pin قدیمی Edit Fields مقدار «Castrol میخوام» دارد و در تست عادی روی مقدار تازه اولویت می‌گیرد؛ این مورد باید قبل از تست‌های بعدی مدیریت شود. هیچ workflowای publish نشده است.

## وضعیت زندهٔ workflowهای اصلی — بازبینی 2026-10-10

### Product Lookup — wrapper جست‌وجوی محصول
- ID: `Sos2bwKzNFh1Bnoq`
- active=false؛ updatedAt=`2026-10-10T05:05:10.131Z`; versionId=`c762aec1-ebad-48b6-b0c0-aa64c64f918f`.
- topology دقیقاً ۴ نود دارد:
  `When Executed by Another Workflow → Prepare Product Search → HTTP Product Search Gateway → Parse Product Results`.
- Prepare query غیرخالی را اعتبارسنجی می‌کند و filters/user_id/lookup_type را عبور می‌دهد. Gateway یک POST به `/webhook/product-search` می‌فرستد؛ Parse انتظار آرایهٔ products را دارد.
- تناقض تاریخی تعداد نودها حل شده است: تعداد زنده چهار نود است؛ گزارش قدیمی «سه نود» اشتباه بود. توپولوژی Agent + Qdrant tool که در گفتگوهای قدیمی دیده می‌شد، topology فعلی Product Lookup نیست.

### Product Indexer — gateway جست‌وجو و ایندکس
- ID: `HWl3w4iMas70Owsq`
- active=true؛ draft updatedAt=`2026-10-10T11:28:34.934Z`; draft versionId=`90877b23-4576-448a-a91c-8d86b9844e20`; activeVersionId منتشرشده همچنان `38f32a65-5c5e-456c-b565-893d197fc7e6` است.
- نود خواندن شیت و trigger دستی فقط در draft برای read-only موقتاً تغییر کردند؛ سپس غیرفعال و اتصال `Webhook → Default Data Loader1` بازگردانده شد. نسخه‌ای publish نشد.
- در مسیر search، Default Data Loader1 دامنهٔ product/service را تشخیص می‌دهد، collection مناسب را انتخاب می‌کند و فیلترهای دقیق را به `qdrant_filter.must` تبدیل می‌کند.
- فیلترهای محصول شامل Product_ID، brand، car، category، price و inventory هستند. فیلترهای خدمت شامل Service_ID، category/service_type، car/model، related_product، brand، specification و availability هستند.
- نود HTTP Qdrant search از collection و `qdrant_filter` ساخته‌شده استفاده می‌کند. نتیجهٔ retrieval برای محصول به‌طور معمول از collection products و برای خدمت از services خوانده می‌شود.
- مسیر ورودیِ جست‌وجو با مسیر index/upsert متفاوت است. موفقیت search ثابت نمی‌کند تمام ردیف‌های شیت index شده‌اند.

### Service Lookup
- ID: `gONgzHHGqdCHDDge`
- active=false؛ updatedAt=`2026-10-10T05:05:12.652Z`; versionId=`c5b4a1bb-b5e2-4f91-802e-ccadf2afb40d`.
- topology چهار نود خطی است:
  `When Executed by Another Workflow → Prepare Service Search → HTTP Service Search Gateway → Parse Service Results`.
- تست 1890 با filters خالی ۱۰ خدمت برگرداند؛ این اجرا صحت فیلترهای exact را تأیید نمی‌کند. اجرای مستقیم این wrapper با ابزار اجرا رد شد، چون فقط Execute Workflow Trigger دارد؛ در نتیجه آن تلاش execution جدیدی تولید نکرد.

### Service Indexer
- ID: `mEad1xwhDxR63Mmg`
- active=false؛ updatedAt=`2026-10-10T05:03:30.411Z`.
- Execution 1901 ظاهراً success بود، اما embedding مشاهده‌شده نمونهٔ کوتاه `[0.001,0.002,0.003]` بود؛ به‌عنوان اثبات اجرای واقعی Gemini معتبر نیست. Execution 1875 هم در HTTP Gemini Service با memory crash متوقف شد.
- فعلاً این زیرمسیر اولویت کار نیست؛ ابتدا تست‌های Product Lookup مطابق خواستهٔ کاربر ادامه پیدا کنند.

### CRM و ورک‌فلو اصلی
- `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`: active=false، updatedAt=`2026-10-10T16:21:21.816Z`, draft versionId=`0c522d48-ea79-4d3f-a2b4-59bcc3364d42`, activeVersionId=null، 48 نود. مقدار User_Message در `Edit Fields` به `باتری برای پژو 206 می‌خوام` برگشته و اتصال `TEMP Test Trigger → Edit Fields → Identify Business` درست است؛ هیچ نود موقتی باقی نمانده است. Execution 1968 با ورودی هدف واقعی success شد و تا Knowledge Builder دادهٔ محصول 1009 را حفظ کرد. Execution 1961 نیز success بود ولی به علت pin قدیمی، ورودی اجراشده `Castrol میخوام` بود و نباید برای ورودی هدف شمرده شود. پاسخ نهایی هنوز ساخته/تحویل نشده است.
- `CRM Lookup`, ID `gYngKOS3UiiGj9l2`: active=false.
- `Product Lookup`, `Service Lookup` و `Service Indexer` نیز در snapshot فعلی غیرفعال‌اند؛ Product Indexer فعال است.
- از فهرست ۱۲ workflow، ابزار n8n دسترسی MCP را برای همه برنگرداند؛ وضعیت ابزار/اجرا برای workflowهای غیرقابل‌دسترسی نباید با خرابی workflow یکی فرض شود.

## دادهٔ مرجع آزمون محصول
در جدول محصولی که کاربر در 2026-10-09 ارائه کرد، شناسه‌های 1001 تا 1020 وجود داشتند. در همان داده، چهار محصول با برند کاسترول دیده می‌شدند:
- 1004 — روغن موتور 206 10W40؛ پژو 206؛ قیمت 950000 در آن snapshot
- 1005 — روغن موتور 206 5W40؛ پژو 206؛ قیمت 1250000
- 1008 — روغن موتور 207 10W40؛ پژو 207؛ قیمت 980000
- 1009 — روغن موتور 405 10W40؛ پژو 405؛ قیمت 920000
این جدول snapshot ارائه‌شده از طرف کاربر است، نه تضمین اینکه Google Sheet زنده تا همین لحظه تغییر نکرده است.

## آخرین یافتهٔ زنده — شیت Product و Qdrant، 2026-10-10
- LIVE_VERIFIED — Execution 1909 در نود Get row(s) in sheet از spreadsheet Bale_CRM_Test، تب product، 20 ردیف شناسهٔ 1001 تا 1020 خواند. مقدار زندهٔ 1004 برابر Price=999999 و Car=پژو 206 است؛ مقدار 1009 برابر روغن موتور 405 10W40، Price=920000، Inventory=14، Brand=کاسترول، Car=پژو 405 است. شیت ویرایش نشد.
- EXECUTION_VERIFIED — 17 عملیات upsert با embedding زندهٔ Gemini با طول 3072 و پاسخ Qdrant acknowledged انجام شد: شناسه‌های جدید 1006،1007،1009،1010 تا 1020 (14 شناسه) و refresh رکوردهای 1001 تا 1003 (3 شناسه). شناسه‌های 1004،1005 و 1008 از قبل موجود بودند؛ 1004 با قیمت زندهٔ 999999 حفظ شد.
- EXECUTION_VERIFIED — read-back مستقل برای تمام شناسه‌های 1001 تا 1020، با قیمت/برند/خودروی مطابق شیت، موفق شد. Executionها: 1001/1941، 1002/1942، 1003/1944، 1004/1945، 1005/1946، 1006/1948، 1007/1949، 1008/1947، 1009/1911 و 1929، 1010/1950، 1011/1951، 1012/1952، 1013/1960، 1014/1953، 1015/1954، 1016/1955، 1017/1956، 1018/1957، 1019/1958، 1020/1959. همه PASS.
- EXECUTION_VERIFIED — Execution 1928: filter برند کاسترول چهار نتیجهٔ 1004،1005،1009،1008 داد. Execution 1929: filters دسته روغن موتور + پژو 405 + کاسترول تنها 1009 را داد. Execution 1930: فیلتر هوا + پژو 405 تنها 1013 را داد. Execution 1931 بدون فیلتر، 1009 را رتبهٔ اول آورد اما در top-10 چند نتیجهٔ نزدیک معنایی نامرتبط هم دیده شد؛ برای خواستهٔ دقیق فیلتر ساختاریافته نگه داشته شود.
- تعداد pointها: با snapshot قبلی 6 point و اضافه‌شدن 14 شناسهٔ جدید، انتظار 20 point داریم و تمام 20 شناسه مستقل بازیابی شدند؛ endpoint مستقل /points/count این دور اجرا نشد، بنابراین count رسمی collection جداگانه خوانده نشده است.
- تغییر runtime: دادهٔ Google Sheets تغییر نکرد؛ داده‌های Qdrant عمداً همگام شد. هیچ workflowای publish نشد و activeVersionId منتشرشدهٔ Product Indexer ثابت ماند.
- وضعیت caller: اجرای 1932/1937 قبلاً به runData نرسید؛ اما تست کنترل‌شدهٔ تازه Execution 1968 با ورودی صحیح status=success شد و تا Knowledge Builder محصول 1009 را حفظ کرد. خروجی نهایی پاسخ همچنان اثبات نشده است.
## تست‌های انجام‌شده و نتیجه
## تست‌های انجام‌شده و نتیجه

### Product/Qdrant قدیمی
- خروجی مستقیم Qdrant که در تاریخ 2026-10-09 ارائه شد: collection products سبز بود و ۴ point با IDهای 1001 تا 1004 داشت. رکورد 1004 هنوز Price=950000 و Car=سمند را نشان می‌داد، در حالی‌که جدول همان گفتگو Car=پژو 206 داشت. این خروجی تاریخی است؛ تعداد pointها در وضعیت فعلی مجدداً read-back نشده است.
- Execution 1731: دادهٔ محصول 1004 با Price=999999 و Car=پژو 206 به loader رسید و Qdrant پاسخ acknowledged داد. acknowledged به‌تنهایی خواندن مجدد را ثابت نمی‌کند.
- تست‌های 1734، 1735 و 1736 برای شناسه‌های 1004، 1005 و 1008 انجام شدند؛ تاریخچه گزارش می‌کند upsert و read-back مقادیر این رکوردها موفق بود.
- Execution 1737: در آن زمان collection products، points_count=6، vector size=3072 و distance=Cosine گزارش شد. این تعداد، وضعیت امروز را ثابت نمی‌کند.
- مسیر قدیمی Agent/Qdrant tool در Execution 1738 خطای `ExpressionExtensionError: invalid syntax` در `options.searchFilterJson` و سپس `Max iterations (2) reached` داشت. این خطا مربوط به توپولوژی قدیمی است؛ بدون تست جدید نباید گفت همین خطا در gateway فعلی هم وجود دارد.

### Product Lookup فعلی — اجرای واقعی از caller
- Execution 1883: mode=integrated، status=success؛ query «محصولات برند کاسترول»، filter برند کاسترول؛ سه نتیجه از همین برند برگشت.
- Execution 1888: mode=integrated، status=success؛ query «محصولات برند کاستروول» (با تفاوت املایی)، filters.brand=کاسترول، user_id=100001؛ سه نتیجه برگشت: Product_IDهای 1005، 1004 و 1008، و Brand هر سه کاسترول بود.
- این تست نشان می‌دهد فیلتر برند روی سه point موجود در نتیجه اعمال شده است؛ اما با جدول کاربر که چهار محصول کاسترول داشت، 1009 در خروجی حاضر نبود. **کامل‌بودن مجموعهٔ indexed یا علت نبودن 1009 هنوز اثبات نشده است.**
- این تست برای بستن کامل کیفیت retrieval کافی نیست؛ مرحلهٔ بعدی یک درخواست هدفمند برای محصول 1009 است تا جست‌وجوی کلیدواژه و فیلترهای دقیق در برابر دادهٔ مورد انتظار آزموده شوند.

### Service tests
- Execution 1890: Service Lookup موفق اما با filters خالی بود؛ نتیجه ۱۰ خدمت داشت. فیلتر ساختاریافته آزموده نشد.
- Execution 1903: از webhook روی Product Indexer، query خدمت با filterهای category/car/related_product/specification یک نتیجه Service_ID=2002 برگرداند که Car=پژو 206 و Specification=10W40 داشت. این execution حاوی pinData بوده و اثبات pipeline واقعی با embedding زنده نیست.
- اجرای مستقیم Service Lookup از ابزار رد شد، چون trigger آن برای اجرا از این ابزار پشتیبانی نمی‌شد. execution تازه‌ای برای آن تلاش ایجاد نشد.

## مسائل باز، به‌ترتیب اهمیت
- **پاسخ نهایی — اولویت اول:** Execution 1968 نشان داد caller را می‌توان با روش تست کنترل‌شده از Query Builder تا Product Lookup/Knowledge Builder اجرا کرد؛ فقط Product_ID=1009 باقی ماند. اجرای این مسیر در Knowledge Builder پایان یافت و خروجی تولیدشده برای مشتری دیده نشد. گام بعدی: گراف و workflowهای مرتبط را برای پاسخ‌ساز/خروجی موجود بررسی کن و مسیر تولید متن پاسخ را در draft به‌صورت قابل‌آزمون کامل کن؛ هیچ پیام واقعی برای مشتری ارسال یا workflow منتشر نشود. pin قدیمی Edit Fields (`Castrol میخوام`) همچنان مانع اعتماد به تست معمولی با تغییر مستقیم مقدار است؛ پیش از تست بعدی آن را در UI پاک کن یا روش rename/rollback مستندشده را به‌کار ببر. پس از ثبت این یافته، اتصال n8n MCP قطع شد؛ نود پاسخ‌ساز جدید ایجاد نشده و ادامهٔ آن منوط به بازخوانی زندهٔ workflow پس از بازیابی اتصال است.
2. **Semantic relevance بدون فیلتر:** Execution 1931 برای «روغن موتور 405 10W40» محصول درست 1009 را اول برگرداند اما چند نتیجهٔ نزدیک معنایی نامرتبط هم در top-10 بودند. این مسئله از پوشش داده جدا است؛ پس از تکمیل مسیر پاسخ نهایی و جداگانه، با یک تغییر در هر نوبت بررسی شود.
3. **Sync خودکار:** 20 رکورد فعلی به‌صورت یک‌باره از شیت زنده به Qdrant upsert و read-back شدند؛ اما همگام‌سازی خودکار برای تغییرهای آیندهٔ شیت هنوز end-to-end آزمایش نشده است.
4. **Count مستقل:** هر شناسهٔ 1001 تا 1020 read-back شد؛ endpoint رسمی /points/count مستقیم اجرا نشده است.
5. **Service exact filters و CRM memory:** Service Lookup با اجرای زندهٔ غیر-pinned کامل تأیید نشده؛ گزارش تاریخی crm_rows=0 نیز باز است. این‌ها بعد از caller/response در اولویت‌اند.
## محدودهٔ تغییرات نشست‌ها
- نشست قبلی (طبق ثبت همان زمان): فقط فایل‌های GitHub تغییر کردند؛ هیچ Workflow، node یا داده‌ای در n8n تغییر نکرد.
- ادامهٔ فعلی نشست: Google Sheets فقط خوانده شد؛ 17 upsert واقعی به Qdrant انجام شد و تمام شناسه‌های 1001 تا 1020 مستقل read-back شدند. شیت و Promptها تغییر نکردند. دو workflow در draft برای خواندن/QA موقتاً تغییر کردند، سپس وضعیت قبلی بازیابی شد؛ هیچ نسخه‌ای publish نشد و activeVersionId منتشرشدهٔ Product Indexer ثابت ماند.

## قدم بعدی
NEXT_ACTION.md را دنبال کن: پاسخ‌ساز و مسیر خروجی متنی پس از Knowledge Builder را در graph و workflowهای مرتبط بررسی و در draft تکمیل کن. Product Query Builder → Product Lookup → Knowledge Builder در Execution 1968 با ورودی هدف و خروجی محصول 1009 تأیید شد. workflow را publish نکن و نود ارسال Bale را در تست فعال نکن.
