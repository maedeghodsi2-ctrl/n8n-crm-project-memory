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

# مرجع اصلی پروژه n8n CRM

آخرین بازبینی مستندات: 2026-10-10 (زمان دقیق ثبت این snapshot تأیید نشده است).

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
فاز جاری فقط بازیابی اطلاعات است. پوشش داده‌های Product (۲۰ شناسه) و Service (۵۰ شناسه) در snapshot آزمایشی مستقل خوانده و با منبع مقایسه شده است؛ queryهای معنایی نمونه و فیلترهای دقیق هم آزموده شده‌اند. فیلتر دقیق برای قیود صریح لازم است، چون semantic-only می‌تواند نامزدهای مشابه ولی خارج از قید را پایین‌تر در نتایج نگه دارد. مسیرهای direct Service، direct CRM و CRM-assisted Service تا Knowledge Builder آزموده شده‌اند. CRM-assisted برای تعیین variant دقیقِ خرید/سرویس تاریخی همچنان محدود است، چون CRM شناسه/مشخصهٔ تاریخی کافی ذخیره نکرده است. technical_specs طبق تصحیح کاربر دامنهٔ آینده است و مانع فعلی نیست. Final Response Generator وجود ندارد؛ پاسخ‌ساز چندایجنتی و یکپارچه‌سازی نهایی، فاز بعد و فقط با برنامه‌ریزی کاربر است.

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
- bale_crm 2, ID 5JoiNHqrA5YFLnYS: در snapshot زندهٔ 2026-10-10، active=false، updatedAt=2026-10-10T19:52:24.600Z, draft versionId=af3f8d8e-7655-40b8-aac4-cad5eb7b1c44، activeVersionId=null، 47 نود. Edit Fields روی ورودی اصلی User_ID=100001 و User_Message=باتری برای پژو 206 می‌خوام برگشته است؛ هیچ TEMP node، Final Response Generator یا Resolution Output Parser باقی نمانده است. هیچ نسخه‌ای publish نشده است.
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
- وضعیت retrieval caller: Execution 1968 محصول 1009 را تأیید کرد؛ Execution 2012 Service Lookup مستقیم را اجرا کرد؛ Execution 2026 CRM مستقیم را با Last_Service_Date=2026-06-10 تأیید کرد؛ Execution 2018 CRM-assisted محصول تاریخی را resolve کرد اما دو کاندید داد؛ Execution 2069 مسیر CRM-assisted سرویس تاریخی را تا Service Lookup رساند؛ Execution 2076 فیلتر دقیق Category/Car/Specification را با یک نتیجهٔ Service_ID=2002 اثبات کرد. Execution 2068 به‌علت rate limit در Planner متوقف شد و برای PASS/FAIL مسیر محسوب نمی‌شود.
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
- HISTORICAL note superseded: بعداً Executionهای 1929، 1966 و 1968 محصول 1009 را با فیلتر/Caller بازیابی کردند؛ برای تکرار آن‌ها شاهد drift لازم است.

### Service tests
- Execution 1890: Service Lookup موفق اما با filters خالی بود؛ نتیجه ۱۰ خدمت داشت. فیلتر ساختاریافته آزموده نشد.
- Execution 1903: از webhook روی Product Indexer، query خدمت با filterهای category/car/related_product/specification یک نتیجه Service_ID=2002 برگرداند که Car=پژو 206 و Specification=10W40 داشت. این execution حاوی pinData بوده و اثبات pipeline واقعی با embedding زنده نیست.
- اجرای مستقیم Service Lookup از ابزار رد شد، چون trigger آن برای اجرا از این ابزار پشتیبانی نمی‌شد. execution تازه‌ای برای آن تلاش ایجاد نشد.

## مسائل باز، به‌ترتیب اهمیت
- **technical_specs — FUTURE / OUT OF CURRENT SCOPE:** در گفتگوهای طراحی، این دامنه برای توسعهٔ آینده منظور شده بود (نمونه: سؤال فنی مثل ظرفیت روغن موتور پژو 206). در نسخهٔ فعلی منبع و اتصال قابل‌اجرا ندارد، اما طبق توضیح کاربر فعلاً نباید به‌عنوان مانع فاز جاری مطرح شود یا برای آن از کاربر تصمیم خواسته شود.
- **CRM-assisted خرید تاریخی — PARTIAL:** CRM فقط متن خرید قبلی دارد و Product_ID ندارد. Product Lookup دو کاندید 1004 (10W40) و 1005 (5W40) می‌دهد؛ 1004 اول است اما یکتایی تضمین نشده.
- **CRM-assisted سرویس تاریخی — PARTIAL:** CRM فقط نام کلی «تعویض روغن» و تاریخ را ثبت کرده، نه Service_ID یا Specification. lookup دو گزینهٔ 10W40 و 5W30 را برمی‌گرداند؛ نباید یکی را به‌عنوان سرویس قبلی قطعی فرض کرد.
- **یکپارچه‌سازی/Answer System — خارج از فاز:** retrieval باید اول بسته شود؛ طراحی Multi-Agent Answer System بعداً و با برنامه‌ریزی کاربر شروع می‌شود.
## محدودهٔ تغییرات نشست‌ها
- نشست قبلی (طبق ثبت همان زمان): فقط فایل‌های GitHub تغییر کردند؛ هیچ Workflow، node یا داده‌ای در n8n تغییر نکرد.
- نشست retrieval فعلی: فقط draft `bale_crm 2` تغییر کرد؛ ورودی Resolution Agent محدود شد، قانون categorical filter در Task Generator/Service Query Builder اصلاح شد، CRM Dependency Check مسیر CRM مستقیم را از CRM-assisted جدا می‌کند، Build Resolved Lookup Items فیلترهای پشتیبانی‌نشده را نرمال می‌کند، و Build Final Tasks نیم‌فاصله/کاراکترهای نامرئی را هنگام تشخیص ارجاع تاریخی نرمال می‌کند. `Final Response Generator` حذف شد. Google Sheets و Qdrant در این دور تغییر نکردند؛ هیچ workflowای publish نشد.

## قدم بعدی

NEXT_ACTION.md را دنبال کن: پس از reset سهمیهٔ مدل، فقط دو تغییر Query Builder که هنوز retest نشده‌اند را جداگانه تأیید کن: Product Query Builder عمومی‌شده و انتقال User_ID در Service Query Builder. technical_specs خارج از دامنهٔ فعال است. PASSهای ثابت را تکرار نکن و پاسخ‌ساز/aggregation/outbound نساز.

## تصحیح دامنه و ارزیابی بازیابی — 2026-10-10
- USER_PROVIDED / HISTORICAL: technical_specs در گفتگوهای قبلی به‌عنوان دامنهٔ آینده و برای نمونه سؤال‌هایی مانند ظرفیت روغن مطرح شده بود؛ اکنون در فاز فعال نیست. منبع آن لازم نیست قبل از پایان کار جاری تعیین شود و نباید دوباره به‌عنوان اقدام بعدی پیشنهاد شود.
- EXECUTION_VERIFIED: مشکل قدیمی کالکشن products که فقط 4 رکورد و مقدار قدیمی محصول 1004 داشت، بعداً با همگام‌سازی رفع شد. در ثبت موجود، شناسه‌های 1001–1020 مستقل خوانده شدند، مقادیر کلیدی با شیت تطبیق داشت و query برند کاسترول چهار محصول 1004، 1005، 1008 و 1009 را برگرداند. این پوشش برای محصولات فعلی شاهد قوی است؛ count رسمی مستقل collection جداگانه خوانده نشده و کیفیت همهٔ queryهای معنایی را تضمین نمی‌کند.
- EXECUTION_VERIFIED: Product exact filters و caller پاس شده‌اند؛ Service direct و exact filter پاس شده‌اند، اما census کامل همهٔ service points انجام نشده؛ CRM direct روی Last_Service_Date پاس شده؛ CRM-assisted برای هر دو دامنه مسیر retrieval را پاس می‌کند ولی تشخیص variant تاریخی هنوز partial است.
- INFERENCE: برای هدف generic بودن، فقط دو دامنهٔ محصول/خدمت را نباید معیار کافی دانست. قراردادهای task/query/filter باید از Business Config و ورودی تأییدشده پیروی کنند، بدون hard-code دامنه/فیلد؛ هر دامنهٔ آینده فقط پس از فراهم‌شدن source و اتصال واقعی قابل اجراست.
- LIVE_VERIFIED: bale_crm 2 در نسخهٔ draft af3f8d8e-7655-40b8-aac4-cad5eb7b1c44، با 47 نود، غیرفعال و منتشرنشده است؛ هیچ پاسخ‌ساز یا مسیر ارسال پیام در محدودهٔ فعلی ساخته نشود.


## اصلاحات و آزمون‌های 2026-10-10 — وضعیت جاری
- PASS: کالکشن services با 50 ردیف منبع (Service_ID 2001–2050) مقایسهٔ مستقل شد؛ 50 point در Qdrant، صفر شناسهٔ جاافتاده/اضافه/تکراری و صفر اختلاف در 11 فیلد مهم. ممیزی read-only بود؛ هیچ upsertی اجرا نشد.
- PASS: semantic smoke tests برای چند پرسش محصول/خدمت، نتیجهٔ مرتبط را در رتبهٔ نخست آوردند؛ موارد مشابه ولی خارج از قید نیز در پایین‌ترِ فهرست دیده شدند. این دلیل حفظ exact filters است، نه ادعای تطبیق سخت semantic-only.
- PASS: exact-filter executions 2105–2107؛ شامل نتیجهٔ خالی صحیح برای خدمتی که با قیود دقیق در کاتالوگ نیست.
- PASS: CRM-assisted Service از execution 2134 با query «تعویض روغن» و فیلتر خودرو 206 به Knowledge Builder رسید؛ variant دقیق 10W40/5W30 از تاریخچهٔ CRM قابل تشخیص نیست.
- PASS: execution 2130 انتخاب دامنه را اصلاح کرد؛ برای سرویس تاریخی فقط Service+CRM اجرا شد و Product غیرضروری حذف شد.
- PASS: execution 2138 جست‌وجوی مستقیم تعویض فیلتر هوای پژو 206 را اجرا کرد؛ Service_ID=2009 با قیمت 100000 در رتبهٔ اول بود. همان تست نشان داد User_ID در خروجی Query Builder خالی بود؛ prompt اصلاح شد تا User_ID را عبور دهد، اما این اصلاح به‌دلیل محدودیت سهمیه هنوز retest نشده است.
- PASS: execution 2141 سؤال مستقیم تاریخچهٔ مشتری را فقط از CRM بازیابی کرد و Last_Service_Date=2026-06-10 تا Knowledge Builder حفظ شد.
- NOT TESTED / BLOCKED: prompt تازهٔ Product Query Builder به‌دلیل TPD rate limit در executions 2143 و 2144 به نود Query Builder نرسید؛ این‌ها خرابی retrieval نیستند. بعد از reset سهمیه، فقط همان تغییر را با یک تست محصول تأیید کن.
- Backup جاری workflow در مسیر backups/bale_crm_2-retrieval-baseline-2026-10-10.json به نسخهٔ af3f8d8e-7655-40b8-aac4-cad5eb7b1c44 به‌روزرسانی و مستقل خوانده شد؛ 47 نود، inactive، بدون credentials/TEMP/final-answer nodes.

## Checkpoint — 2026-10-10 — تعریف محدودهٔ نسخهٔ پایهٔ Retrieval
- وضعیت checkpoint در زمان ثبت اولیه planning بود؛ اجرای‌های ثبت‌شده بعدی parity و ماتریس محدود retrieval را تکمیل کرده‌اند. وضعیت جاری را از آخرین بخش «اصلاحات و آزمون‌های 2026-10-10» بخوان.
- USER_PROVIDED: کاربر تأکید کرد ایرادهای قابل‌رفع Retrieval باید قبل از پاسخ‌ساز برطرف شوند، نسخه تا حد ممکن generic شود و پس از معیار قبولی از workflow بکاپ گرفته شود. محدودیت ذاتی Qdrant که بعداً با SQL/منبع ساختاریافته پوشش داده می‌شود، فعلاً خارج از معیار رفع کامل است.
- HISTORICAL: در گفتگوهای قبلی، Retrieval باید Exact Search، Related Search و Alternative Search را تا حد لازم انجام دهد؛ نتایج را به Candidate Pool تبدیل کند و تفاوت تطبیق دقیق/جزئی/عدم‌تطبیق را برای هر candidate روشن نگه دارد. پاسخ‌سازی ممنوع باقی می‌ماند.
- محدودهٔ پیشنهادی نسخهٔ پایه:
  1. Source/index parity: Product IDs 1001–1020 و Service IDs 2001–2050 در آزمون‌های ثبت‌شده با source تطبیق داده شدند؛ اگر source/version عوض نشده، تکرار نشود.
  2. Retrieval contract: برای Product و Service ماتریس کوچکی شامل exact filters، paraphrase/variation معنایی بدون فیلتر، query چندشرطی و no-exact-match/fallback. معیارها: exact filter حفظ شود؛ نتیجهٔ exact از related جدا باشد؛ candidate نامرتبط exact معرفی نشود؛ count و top candidates قابل‌ردیابی باشند.
  3. Candidate pool: اگر exact match صفر است، چند query مرتبط محدود اجرا شود (مثلاً car/category، brand/category، general relevant)، سپس deduplicate با شناسهٔ ثابت و match context برای هر نتیجه. سقف queryها و top-k قابل‌تنظیم باشد تا جست‌وجوی بی‌پایان و token bloat ایجاد نشود.
  4. Generic contracts: domain, source, ID field, query fields, supported filters, result fields, limits و normalization از Business Config بیایند؛ استثنای domain-specific فقط با شواهد و config، نه هاردکد نام محصول/خودرو.
  5. Token/context budget: برای هر AI node ورودی‌های لازم/اختیاری/نامرتبط مشخص شوند؛ اطلاعاتی که تصمیم یا کیفیت را بهتر می‌کند حذف نشود. ابتدا context واقعی و خطا/مصرف token بررسی شود، سپس ورودی زائد کم شود. rate-limit از retrieval failure جدا ثبت شود.
  6. CRM Lookup: تست تاریخچهٔ واقعی مشتری بعد از آماده‌شدن دادهٔ واقعی/مجاز انجام شود؛ فعلاً دادهٔ تست به‌عنوان تاریخچهٔ واقعی معرفی نشود.
  7. Backup gate: پس از پاس‌شدن معیارها و قبل از Answer System، snapshot قابل‌بازیابی از workflow draft و config/contract تهیه شود؛ نسخهٔ جاری unpublished بماند.
- ترتیب کار: ابتدا فقط parity کامل Service را بررسی کن؛ گزارش اختلاف، بدون تغییر داده. سپس بر اساس اختلاف واقعی اصلاح هدفمند و همان کنترل را دوباره اجرا کن. بعد ماتریس Retrieval را با یک تست در هر بار پیش ببر. در پایان context optimization را اندازه‌گیری‌شده انجام بده.
- ممنوع: ساخت Answer Agent، نود ارسال Bale، تغییر Google Sheets/Qdrant بدون اختلاف مستند و برنامهٔ اصلاح، یا اجرای دوبارهٔ PASSهای ثابت بدون دلیل.
- Timestamp: تاریخ ثبت مشخص است؛ ساعت دقیق در این checkpoint تأیید نشده است.


## 2026-10-10 — Service source/index parity
- نوع شواهد: EXECUTION_VERIFIED. Execution 2102، Service Indexer، status=success، زمان اجرا 2026-10-10T19:19:02.222Z تا 19:19:06.283Z.
- منبع: Get Service Rows از Google Sheets برگرداند 50 ردیف با Service_IDهای 2001 تا 2050.
- Qdrant read-back: نود موقت audit در همان execution، 50 point با IDs 2001 تا 2050 برگرداند.
- مقایسه: missing=0، extra=0، duplicate source IDs=0، duplicate Qdrant IDs=0؛ فیلدهای Name, Category, Car, Related_Product, Brand, Specification, Price, Duration, Availability, Description مقایسه شدند؛ mismatch=0.
- نتیجه: PASS برای parity منبع/index در snapshot این اجرا. هیچ تغییر داده‌ای در این گام انجام نشد. این نتیجه فقط همان snapshot را پوشش می‌دهد و به‌تنهایی کیفیت ranking معنایی را ثابت نمی‌کند.
- قدم بعدی: benchmark محدود semantic retrieval بدون فیلتر را با یک query مشخص اجرا کن؛ ثبت query، top-k/count/IDs و relevance، سپس فقط یک متغیر را اصلاح کن.


## 2026-10-10 — Semantic retrieval baseline, service paraphrase, no filters
- نوع شواهد: EXECUTION_VERIFIED. Product Indexer active webhook execution 2145؛ زمان 2026-10-10T19:58:56.942Z تا 19:58:59.071Z؛ mode=search؛ domain=service؛ collection=services.
- ورودی دقیق: query=«میخوام روغن موتور ماشین پژو دویست و شیش عوض کنم»؛ filters={}؛ qdrant_filter.must=[]؛ top-k در نود Qdrant برابر 10.
- خروجی Qdrant top-10 (ID/score): 2002/.8116812، 2001/.8046106، 2004/.7879685، 2003/.7878909، 2006/.7622545، 2005/.7563809، 2030/.7531121، 2007/.74889535، 2008/.74509037، 2031/.7370978.
- ارزیابی: دو نتیجهٔ اول خدمت تعویض روغن موتور برای پژو 206 هستند؛ اما نتایج مرتبطِ خودروهای دیگر و خدمات نزدیک (فیلتر روغن/روغن گیربکس) نیز در top-10 آمده‌اند. برای درخواست چندشرطی، جست‌وجوی معنایی بدون فیلتر به‌تنهایی تضمین نمی‌کند خودرو/نوع خدمت رعایت شود. این یک شاهد ranking/relevance است، نه index coverage issue؛ parity اجرای 2102 قبلاً پاس شده.
- نتیجه: PARTIAL برای query بدون فیلتر؛ هیچ تغییر workflow یا داده انجام نشد.
- قدم بعدی: همان query را با فیلترهای exact car/category اجرا کن؛ بررسی کن آیا نتایج نامرتبط حذف می‌شوند. فقط یک متغیر (filters) تغییر کند.


## 2026-10-10 — Exact filter comparison for semantic service query
- نوع شواهد: EXECUTION_VERIFIED. Execution 2146؛ query ثابت با اجرای 2145: «میخوام روغن موتور ماشین پژو دویست و شیش عوض کنم»؛ domain=service؛ collection=services؛ top-k=10.
- متغیر تغییرکرده نسبت به 2145: filters={car:"پژو 206", category:"تعویض و سرویس"}.
- Qdrant filter: metadata.Category exact match + metadata.Car exact match.
- نتیجهٔ واقعی: 8 مورد؛ IDs به ترتیب: 2002, 2001, 2006, 2030, 2009, 2033, 2021, 2039. هیچ خودرو دیگری نیامد، اما خدمات دیگری از همان دسته (فیلتر روغن، روغن گیربکس، فیلتر هوا، مایع ترمز، شمع و فیلتر کابین) باقی ماندند.
- نتیجه: PARTIAL؛ car filter کار می‌کند، ولی category به‌تنهایی نوع خدمت را به اندازهٔ کافی دقیق نمی‌کند. دادهٔ منبع/ایندکس سالم است (Execution 2102). هیچ workflow یا داده‌ای تغییر نکرد.
- قدم بعدی: همان query و همان car/category filters را نگه دار و فقط related_product="روغن موتور" اضافه کن؛ انتظار دو گزینهٔ 2001 و 2002. اگر پاس شد، نتیجه می‌گوید قرارداد query builder باید فیلترهای معنایی-ساختاریافته را از task/config درست استخراج کند، نه اینکه embedding را مقصر بدانیم.


## 2026-10-10 — Service related_product exact filter PASS
- نوع شواهد: EXECUTION_VERIFIED. Product Indexer execution 2147؛ query ثابت با اجراهای 2145 و 2146؛ domain=service؛ collection=services؛ top-k=10.
- filters={car:"پژو 206", category:"تعویض و سرویس", related_product:"روغن موتور"}. Qdrant filter از metadata.Car، metadata.Category و metadata.Related_Product با exact match ساخته شد.
- نتیجه: count=2؛ به ترتیب Service_ID=2002 (10W40) و Service_ID=2001 (5W30). هر دو دقیقاً تعویض روغن موتور برای پژو 206 هستند. خدمات دیگر حذف شدند.
- نتیجه: PASS برای ترکیب این فیلترها و اجرای gateway. این هنوز ثابت نمی‌کند caller/Service Query Builder در تمام درخواست‌ها related_product را درست استخراج می‌کند.
- قدم بعدی: فقط قرارداد/Business Config و خروجی Service Query Builder را بررسی کن؛ اگر فیلد مجاز/قابل‌تولید نیست، علت را ثبت کن و قبل از تغییر یک گلوگاه مشخص کن.


## 2026-10-10 — Caller diagnostic blocked by workflow trigger limitation; input restored
- نوع شواهد: LIVE_VERIFIED + BLOCKED.
- پیش از تست، فقط Edit Fields.User_Message موقتاً به «تعویض روغن موتور برای پژو 206» تغییر داده شد؛ اجرای ابزار برای workflow اصلی با executionMode=manual رد شد چون workflow trigger node ندارد. بنابراین هیچ downstream node اجرا نشد و این نتیجه را به‌عنوان PASS/FAIL منطق حساب نمی‌کنیم.
- Rollback: User_Message به مقدار اصلی «باتری برای پژو 206 می‌خوام» برگردانده شد؛ read-back زنده تأیید کرد User_ID=100001 و User_Profile=gholi هم ثابت‌اند.
- Live state پس از rollback: versionId=45924b33-7b61-4363-a140-6a777c90671e، updatedAt=2026-10-10T20:03:18.684Z، active=false، activeVersionId=null، nodeCount=47. هیچ workflowای publish نشد؛ هیچ Google Sheet/Qdrant یا پیام خروجی تغییر نکرد.
- اصلاح شمارش: گزارش قبلی 48 node برای این snapshot دقیق نبود؛ read-back فعلی 47 node است.
- نتیجه: BLOCKED برای اجرای caller از ابزار؛ تست دستی در UI یا طراحی یک trigger آزمایشی قابل rollback لازم است. برای جلوگیری از تغییر معماری ناخواسته، trigger جدید اضافه نشد.
- قدم بعدی: token/context audit گلوگاه‌محور بر اساس prompt و executionهای موجود؛ به‌ویژه Request Validator که قبلاً با TPM limit متوقف شده، سپس Planner/Task Generator. فقط ورودی‌های واقعاً زائد را هدف بگیر.


## 2026-10-10 — Caller test 2151 failed at Planner; stale Edit Fields output
- نوع شواهد: EXECUTION_VERIFIED + LIVE_VERIFIED + INFERENCE + BLOCKED.
- Preflight live read-back پیش از execution 2151 تأیید کرد Edit Fields.User_Message=«تعویض روغن موتور برای پژو 206» و trigger موقت به Edit Fields متصل است.
- Execution 2151 (2026-10-10T20:08:40.792Z–20:09:07.807Z) خروجی Edit Fields را «Castrol میخوام» ثبت کرد، نه مقدار live preflight؛ Request Validator پاس شد اما Planner Agent به‌علت «The service is receiving too many requests from you» fail شد. پس این execution برای بررسی Task Generator/Service Query Builder قابل استفاده نیست.
- اختلاف پارامتر/خروجی شبیه pinned/stale node output است، اما pin data از get_workflow_details قابل مشاهده نیست و ابزار موجود عملیات unpin ندارد؛ علت دقیق هنوز اثبات نشده. execution 2148 نیز به‌عنوان تست نامعتبر کنار گذاشته شد.
- Rollback و read-back: TEMP trigger/connection حذف شدند؛ Edit Fields با updateNodeParameters(replace=true) به سه فیلد اصلی برگشت و property تودرتوی قبلی حذف شد. Live workflow versionId=86e29f82-52e1-45f0-9b87-2cc8c5e545ca، updatedAt=2026-10-10T20:09:38.287Z، active=false، activeVersionId=null، 47 nodes، ورودی اصلی «باتری برای پژو 206 می‌خوام»؛ TEMP node وجود ندارد.
- نتیجه: BLOCKED برای caller testing تا زمانی که stale/pinned output در n8n UI بررسی/حذف شود. هیچ workflow publish نشد و هیچ داده‌ای در Sheets/Qdrant تغییر نکرد.
- Token audit static: Request Validator و Planner هر دو recent turns و history fields را حتی برای پیام‌های مستقل در prompt می‌سازند؛ Task Generator نیز purchase/service history و preferences را همیشه می‌فرستد، درحالی‌که recent turns را شرطی می‌کند. این‌ها فرصت کاهش context هستند، اما باید بعد از رفع ورودی stale و با یک node/test در هر بار اصلاح شوند. TPM errors می‌توانند ناشی از مجموع چند LLM call در یک دقیقه هم باشند؛ صرفاً prompt size علت قطعی اعلام نشود.
- قدم بعدی: کاربر/اپراتور در UI بررسی کند آیا Edit Fields دارای pinned data است؛ اگر هست unpin شود. بعد یک اجرای caller با preflight و خروجی واقعی تکرار شود. تا آن زمان prompt/logic را تغییر نده.


## 2026-10-10 — Product semantic search baseline and exact filter comparison
- نوع شواهد: EXECUTION_VERIFIED. Product Indexer executions 2152 and 2153; active read-only search; collection=products; top-k=10.
- Execution 2152 input: query=«روغن کاسترول مناسب برای دویست و شیش»، filters={}.
- No-filter top-10 IDs/scores: 1004/.75379926, 1005/.7458719, 1008/.73010325, 1009/.7113054, 1006/.69544286, 1001/.68821335, 1007/.6656279, 1003/.6554711, 1011/.6356329, 1002/.62911147. First two are Castrol oils for Peugeot 206; next two are Castrol for Peugeot 207/405; following candidates include other brands for 206 and related filters.
- Execution 2153 kept query fixed and added filters car=پژو 206, category=روغن موتور, brand=کاسترول. Result count=2, IDs=1004 and 1005 only. Exact filter behavior PASS.
- Assessment: no-filter semantic search is a candidate generator, not a reliable exact constraint resolver. It surfaces useful exact and related/alternative candidates in rank order, but cannot guarantee car/brand/category constraints alone. Exact metadata filters correctly narrow the result set. This aligns with the prior Candidate Pool design; query builder must supply supported filters and later retrieval orchestration should keep exact vs related candidates distinct.
- No workflow/data changes in these tests; read-only searches only.


## 2026-10-10 — Security note for future backup
- نوع شواهد: LIVE_VERIFIED. در پارامترهای HTTP Gemini embedding node در Product Indexer مقدار API key به‌صورت literal داخل workflow parameters قرار دارد. مقدار کلید عمداً در این گزارش یا GitHub ذخیره نشده است.
- ریسک: backup/export از workflow ممکن است این secret را در فایل وارد کند؛ همچنین sharing/clone آن workflow می‌تواند secret را افشا کند.
- هیچ تغییری در credential/key انجام نشده است. پیش از ساخت backup قابل‌مشاركة/نسخهٔ پایه، انتقال key به n8n credential امن و بررسی مشابه Service Indexer لازم است. این مورد نباید باعث تغییر ناخواستهٔ embedding/index در میانهٔ benchmark شود.


## 2026-10-11 — Scoped base retrieval work / resumable checkpoint
- LIVE_VERIFIED: Current draft bale_crm 2 snapshot is versionId 86e29f82-52e1-45f0-9b87-2cc8c5e545ca, updatedAt 2026-10-10T20:09:38.287Z, 47 nodes, inactive/unpublished. Prior notes contain older draft versions; do not assume the cause of version drift.
- ACTION_TAKEN: Added CURRENT_WORK_CHECKPOINT.md and RETRIEVAL_BASELINE_PLAN.md to make the next task resumable, and saved a sanitized 47-node/46-connection snapshot to backups/bale_crm_2_draft_2026-10-11_reference-snapshot.json. This snapshot does not preserve credential bindings and is not guaranteed directly importable. No n8n workflow or business data was changed in this documentation/checkpoint work.
- REUSED EVIDENCE: Service parity Execution 2102 has 50/50 IDs (2001–2050), zero missing/extra/duplicate and zero mismatch across compared business fields. Product IDs 1001–1020 are independently read back in previous tests.
- EXECUTION_VERIFIED: Service semantic-only Execution 2145 ranked Service_ID 2002/2001 first/second, but other related services and vehicle variants appeared lower in top 10. Exact filters car/category/related_product in Execution 2147 returned only 2002/2001.
- EXECUTION_VERIFIED: Product semantic-only Execution 2152 ranked Product_ID 1004/1005 first/second for “روغن کاسترول مناسب برای دویست و شیش”; other related vehicle/category candidates appeared lower in top 10. Exact filters in Execution 2153 returned only 1004/1005.
- INFERENCE: These tests support the bounded role for Qdrant: semantic search generates/ranks candidates, while explicit user constraints need exact metadata filters. Do not call semantic-only a hard constraint resolver and do not make SQL implementation part of this phase.
- BLOCKED: Caller testing cannot be used reliably until the stale-looking Edit Fields output mismatch is resolved; execution 2151 also hit provider rate limit at Planner. This is separate from Qdrant direct-search evidence. Do not modify caller prompts using these runs.
- TOKEN AUDIT: Prior conversation explicitly called out oversized inputs to CRM Assist Query Builder. Current live templates already select only a subset of business config/context in multiple nodes; continue with actual rendered payload audit, not assumed full-context delivery. Request Validator/Planner still supply up to three recent turns and previous product/service fields even for some fresh intents; test conditional projection one node at a time only once the input scenario can be run validly.
- SECURITY/BACKUP: Existing Session Log records a literal embedding API key inside Product Indexer workflow parameters. No value has been copied into this repo. Before exporting that workflow as an importable backup, move the key to an n8n credential and check the Service Indexer too. The sanitized bale_crm 2 reference snapshot created this turn does not include credential binding information.
- USER-PROVIDED SCOPE: finish feasible retrieval capabilities and establish a bounded pass/fail baseline before Answer System; technical_specs and realistic CRM transaction/history matching are deferred by user; optimize token use without depriving nodes of information that materially improves outcomes.
- NEXT ACTION (superseded by current checkpoint): Service semantic baseline is in progress. Latest verified query is Execution 2174 (Service_ID=2006 rank #1). The single next action is query «تعویض روغن گیربکس برای پژو 206» without filters; expect Service_ID=2030 in top-3. See NEXT_ACTION.md.


## دامنهٔ baseline بازیابی
- معیارهای نسخهٔ پایه، semantic queries، exact filters، پوشش کامل Service index، generic بودن و بهینه‌سازی context در RETRIEVAL_BASELINE.md تعریف شده‌اند.
- CRM واقعی/آزمون کامل CRM Lookup به مرحله‌ای موکول است که دادهٔ تاریخچهٔ واقعی آماده شود؛ technical_specs نیز دامنهٔ آینده است، نه مانع فاز جاری.
- پیش از اصلاحات retrieval، snapshot تنظیمات bale_crm 2 در مسیر backups/bale_crm_2_pre_retrieval_baseline_2026-10-11.json ذخیره شده است.


## Checkpoint 2026-10-11
- Retrieval baseline criteria: RETRIEVAL_BASELINE.md.
- PASS: Task Generator now receives relevant configured relation_rules for a single selected domain; Execution 2165 yielded category/car/related_product for a service request, and Service Query Builder preserved them.
- PARTIAL: Execution 2165 lookup failed at HTTP Service Search Gateway with connection closed error. Prior PASS executions 2012 and 2076 remain valid; next step isolates gateway connectivity.
- Temporary caller harness nodes remain in draft but are disabled; workflow stays inactive/unpublished.


## Checkpoint 2026-10-11 — direct Service Qdrant search
- Execution 2167 proves direct Product Indexer/service-search path: filters category=تعویض و سرویس, car=پژو 206, related_product=روغن موتور produced exactly Service_ID 2002 / 10W40 and 2001 / 5W30. Gemini embedding and Qdrant search were successful.
- Execution 2165 parent Service Lookup hit a connection-closed error; direct gateway route later worked. The specific parent transport error is undetermined rather than proven fixed.
- The next test is the no-filter product semantic benchmark, using defined expected IDs in NEXT_ACTION.md and RETRIEVAL_BASELINE.md.

 
## Semantic baseline Product — Execution 2168
- Query without filters «محصولات برند کاسترول» returned all expected IDs 1004,1005,1009,1008 at ranks 1–4; recall@10=4/4, but precision@10=4/10. Semantic retrieval finds good candidates, but exact brand requirements still require structured filtering.


## Checkpoint 2026-10-11 — Semantic baseline Service #2, Execution 2174
- LIVE_VERIFIED: Product Indexer active at test time; the query ran against the published active version (activeVersionId=38f32a65-5c5e-456c-b565-893d197fc7e6), without pinned data.
- EXECUTION_VERIFIED: query «تعویض فیلتر روغن برای پژو 206», filters empty, limit=10. Service_ID=2006 ranked #1; other cars/services occupy lower ranks. Target ranking PASS; exact specificity without filters PARTIAL.
- No workflow/prompt/embedding/topK or business-data writes occurred.
- Next action: «تعویض روغن گیربکس برای پژو 206», no filters, expected Service_ID=2030 in top-3. Then audit service index coverage against source rows, followed by node input/context token optimization.


## Checkpoint 2026-10-11 — Service semantic smoke tests, Execution 2175
- Three real no-filter service queries returned their expected service target(s) at the top: 2001/2002 (execution 2172), 2006 (2174), 2030 (2175). These establish target ranking on the tested examples only; they do not establish complete semantic quality or collection coverage.
- Exact-task specificity without filters remains PARTIAL because related service types and other vehicles appear in the top-10.
- No workflow, prompt, embedding, topK, Sheet, or Qdrant data changed in these tests.
- Next action (current): focused audit of Task Generator Agent's prompt projection and relevant Execution 2165 input/output; do not repeat the previously PASSed Service parity audit or scan the whole graph.



## Checkpoint correction 2026-10-11 — Reuse Service parity PASS
- Prior Execution 2101/2102 already compared 50 source service IDs against 50 Qdrant points (IDs 2001–2050) and found no missing/extra/duplicate IDs or key-field mismatch.
- Executions 2172–2175 were read-only. Therefore source/index audit is a stable PASS and must not be rerun without evidence of drift.
- The next focused action is to inspect only Task Generator Agent's current input projection and execution 2165 context/output, then decide whether any non-useful context can be removed without weakening generic relation-rule selection.



## Checkpoint 2026-10-11 — Task Generator context audit
- Current live node only was inspected; workflow bale_crm 2 remains draft/inactive with 49 nodes. Direct path: Merge3 → Task Generator Agent → Merge4.
- Prompt projection has 3965 chars of expression code and a 2904-char systemMessage, but runtime input/token length has not been measured.
- It sends full planner_output, all available_domains, selected-domain configs/mappings/indexer/relation rules, and compact customer history/preferences every time; recent turns are conditional on a Persian keyword regex. This identifies audit candidates, not confirmed waste.
- Execution 2165 node-data retrieval failed twice at the MCP transport layer. No change was made and the existing execution was not rerun.
- Next: retrieve Merge3 and Task Generator Agent data from the existing Execution 2165 when n8n access recovers. Measure actual projected input; only then select one safe context reduction and retest the fixed oil-change scenario.



## Checkpoint 2026-10-11 — Context optimization and relation filter contract
- Request Validator now sends compact customer context only when message is short, follow-up/history-related, preference-oriented, or references the customer personally. Execution 2185 still classified the fixed explicit service request correctly.
- Task Generator current request-scoped context projection: 2286 JSON chars; compact systemMessage 2376 chars. Combined character proxy fell 13.7% against baseline. Token usage itself was not exposed/measured.
- Relation-rule filters produced correctly in Execution 2182 but category was omitted in 2176 and 2185. This confirms prompt-only enforcement is stochastic; deterministic normalization should add missing configured target filters after Task Generator.
- A sanitized pre-enforcer draft backup exists at backups/bale_crm_2_before_relation_filter_enforcer_2026-10-11.json. Workflow remains inactive/unpublished and TEMP test nodes are disabled.
- Current next action is in NEXT_ACTION.md; do not re-run the service parity audit (Execution 2102 is PASS) or re-audit healthy nodes.



## Checkpoint — Execution 2188 deterministic relation filters
- PASS for fixed task «تعویض روغن موتور برای پژو 206»: post-Task-Generator Code node `Enforce Configured Relation Filters` sourced constraints from configured `relation_rules` and target domain `filter_fields`; Task Generator's output had car only, enforcer added category + related_product; Query Builder retained all three; reached Knowledge Builder.
- Workflow remains draft/inactive/unpublished, 50 nodes, TEMP caller nodes disabled after execution.
- Planner Agent input context is now conditionally projected to reduce unnecessary history context on clear full requests. Execution 2191 started to verify it; use CURRENT_STATE.md to resume.


## Checkpoint 2026-10-11 — relation and context smoke tests
- Execution 2194 passed a second distinct configured relation rule (oil filter): enforcer added related_product=فیلتر روغن from config and allowed fields; Query Builder preserved category/car/related_product; reached Knowledge Builder.
- Execution 2191 passed fixed explicit service selection with Planner context gate; required_domains=[service].
- Execution 2197 passed the short follow-up «قیمتش؟»: Validator invoked planning; Planner selected product; reached Knowledge Builder.
- TEMP nodes disabled and test input restored. Workflow remains inactive/unpublished. No business-data writes or real outbound messages.
- Next focus: reduce default historical CRM payload in CRM Dependency Check without removing recent turns from short/follow-up references.


## Checkpoint 2026-10-11 — CRM Dependency context gate and input size
- Execution 2200 PASS for direct service: CRM Dependency Check selected execution_route=direct; three service filters survived to Query Builder; Knowledge Builder executed successfully.
- On its actual Merge3 input, context JSON snippets for Request Validator, Planner and CRM Dependency changed from total 2005 to 327 chars for this clear direct request; including Task Generator, four variable JSON sections changed from 4596 to 2613 chars. These are character-count proxies, not tokenizer-measured savings.
- Full sanitized draft backup: backups/bale_crm_2_retrieval_baseline_context_gated_2026-10-11.json. Next validation: battery installation relation rule with distinct category «نصب و تعویض».


## Checkpoint 2026-10-11 — battery relation test and Product follow-up context defect
- Execution 2203 passed battery-installation routing through Knowledge Builder with category=نصب و تعویض, car=پژو 206, related_product=باتری.
- Execution 2197 identified a concrete issue: «قیمتش؟» was planned as product but Product Query Builder used generic query «price of the product» with empty filters, despite recent-turns and last-purchase context upstream. This becomes the next bottleneck; fix its context projection and retest the same follow-up before claiming generic follow-up retrieval is reliable.


## Retrieval baseline acceptance — 2026-10-11
- Overall: READY_FOR_NEXT_PHASE_PLANNING_WITH_LIMITATIONS. See RETRIEVAL_BASELINE.md for PASS/PARTIAL/DEFERRED matrix.
- Execution 2212: Product Query Builder short follow-up «قیمتش؟» produced query «قیمت روغن 10W40 کاسترول برای پژو 206»; Product_ID=1004 ranked #1. SystemMessage compacted to 1445 chars and behavior retained.
- Execution 2215: direct Castrol 10W40 / Peugeot 206 query preserved category/brand/car filters, Product_ID=1004 rank #1, Product_ID=1005 second; Knowledge Builder succeeded.
- Final draft version efec4d69-f164-47b9-a9f1-b6f878bbd367, inactive/unpublished, nodeCount=50; TEMP caller nodes disabled and test input restored. Final sanitized backup backups/bale_crm_2_retrieval_baseline_final_2026-10-11.json.
- No Answer Agent, aggregation, real outbound Bale message, or workflow publish was performed. Next is to co-design phase 2 with the user.


## Cross-chat continuity / canonical test index — 2026-10-11
- No central manager is required. The user switches chats sequentially; every chat resumes from GitHub checkpoint.
- TEST_INDEX.md reconstructs a navigation sequence T-001–T-081 from 79 individually referenced execution IDs plus 2168/2169 found only in the prior 2168–2171 range summary. This is a retrospective index, not a claim of original historical test numbering or a complete registry of every past run.
- Last completed indexed test is T-081 ↔ n8n Execution 2215 (PASS). Next independent logical test is T-082; retests of the same scenario keep the same Test ID and append additional Execution IDs.
- Full SESSION_LOG.md and PROJECT_MASTER.md remain readable whenever needed; the index speeds up resume but never replaces complete evidence.


## Retrieval aggregation output boundary v1.0.0 — 2026-10-11

- `Knowledge Builder` is now the normalized retrieval aggregation boundary for downstream nodes.
- Contract fields: `request`, `business`, `customer`, `retrieval`, `knowledge`; canonical records are only in `knowledge.<domain>`.
- Domain states separate `empty` from `error` and `missing_result`; a controlled error-path test demonstrates error capture.
- See `RETRIEVAL_OUTPUT_CONTRACT.md` for the exact schema, meanings, and test evidence.
- Last tests: T-082 / Execution 2223 PASS combined product+service; T-083 / 2228 PASS empty result; T-084 / 2231 PASS error reporting.
- Current workflow version after cleanup: `3283a019-01b6-4264-b67a-12f5823058ed`, inactive/unpublished; TEMP nodes disabled; next independent test T-085.
- Answer System design phase has been explicitly started by the user; draft requirements are recorded in ANSWER_SYSTEM_DESIGN.md. No answer nodes are implemented yet; next is a live read-back/backup and one incremental context-projection change in the inactive draft.


## Retrieval aggregation output boundary v1.0.0 — 2026-10-11

- `Knowledge Builder` is now the normalized retrieval aggregation boundary for downstream nodes.
- Contract fields: `request`, `business`, `customer`, `retrieval`, `knowledge`; canonical records are only in `knowledge.<domain>`.
- Domain states separate `empty` from `error` and `missing_result`; a controlled error-path test demonstrates error capture.
- See `RETRIEVAL_OUTPUT_CONTRACT.md` for the exact schema, meanings, and test evidence.
- Last tests: T-082 / Execution 2223 PASS combined product+service; T-083 / 2228 PASS empty result; T-084 / 2231 PASS error reporting.
- Current workflow version after cleanup: `3283a019-01b6-4264-b67a-12f5823058ed`, inactive/unpublished; TEMP nodes disabled; next independent test T-085.
- Answer System design phase has been explicitly started by the user; draft requirements are recorded in ANSWER_SYSTEM_DESIGN.md. No answer nodes are implemented yet; next is a live read-back/backup and one incremental context-projection change in the inactive draft.


## شروع فاز Answer System — 2026-10-11
- USER_PROVIDED: کاربر خواست بر اساس گفتگوهای قبلی، هدف‌های پاسخ‌گو مشخص و کار مرحله‌ای شروع شود؛ مصرف token باید با دادن دادهٔ مرتبط و کافی به هر نود بهینه شود، نه با محروم‌کردن Agent از اطلاعات مفید.
- ACTION_TAKEN: سند `ANSWER_SYSTEM_DESIGN.md` v0.1 ساخته شد. آن شامل تعریف موفقیت، مرزهای فاز، معماری چندعاملهٔ شرطی، رفتار success/empty/error/partial/missing، محدودیت ادعاها، قرارداد پاسخ داخلی، جدول context هر نقش و ماتریس 13 آزمون پذیرش است.
- Retrieval contract: `RETRIEVAL_OUTPUT_CONTRACT.md` v1.0.0 ورودی مرجع پاسخ‌گو است؛ هیچ تجمیع مجدد دادهٔ خام لازم نیست.
- Token evidence: در سناریوی ثابت، Task Generator context proxy از 5403 به 4662 نویسه رسید (−13.7%)؛ Product Query Builder systemMessage از 2233 به 1445 نویسه رسید (−35.3%) و Execution 2212 هدف تاریخی را در رتبهٔ اول بازیابی کرد. اینها character-count proxy هستند، نه اندازه‌گیری دقیق token usage.
- Scope: محدودیت semantic retrieval فعلی Qdrant با حفظ exact filterها پذیرفته است؛ SQL بعداً. `technical_specs` آینده است. آزمون CRM Lookup با تاریخچهٔ واقعی تا آماده‌شدن دادهٔ واقعی defer می‌ماند.
- Current action: ابتدا live read-back و backup sanitized؛ سپس فقط Build Answer Context قطعی در draft، بدون ساخت Agent/Composer هم‌زمان. تست مستقل بعدی T-085. Workflow باید inactive/unpublished بماند.
- No n8n, Sheet, Qdrant, CRM or outbound change was made while writing this design document.


## وضعیت زندهٔ جدید — Answer multi-agent scaffold (2026-10-11)
- Workflow فعلی `bale_crm 2` versionId=`40169ac5-1944-4d4c-8f02-ddc4f1e9da02`، 71 نود، inactive/unpublished، بدون production trigger است.
- اسکلت Answer System اضافه شده است: Build Answer Context، چهار تحلیل موازی/مشروط، Response Strategy، یک Response Writer و Response Guard.
- شش Groq model node نام‌گذاری و به Agent مناسب متصل شده‌اند؛ Credential ندارند و هیچ runtime test اجرا نشده است. ادعای PASS فعلاً فقط برای schema validation نودها و read-back اتصال‌هاست، نه رفتار مدل‌ها.
- CRM Question Prioritizer تنها سؤال مهم و مرتبط را برای پرسیدن در نوبت فعلی پیشنهاد می‌کند و پاسخ‌های واضح را به‌عنوان candidate update ثبت می‌کند. نوشتن به شیت مشتری هنوز پیاده‌سازی نشده است.
- Survey و proactive follow-up/lifecycle متعلق به فازهای بعد هستند.
- Snapshot: `backups/bale_crm_2_answer_agents_scaffold_2026-10-11.json`. اقدام بعدی: کاربر Credentialها را از طریق n8n تنظیم کند؛ سپس تست کنترل‌شده در Draft. هیچ Send/Publish یا Sheet/Qdrant/CRM write انجام نشده است.


## Live recovery / Indexer and Qdrant review — 2026-10-11
- Current main workflow was restored to 71-node answer scaffold; see CURRENT_STATE and SESSION_LOG. No publish or runtime test.
- Product Indexer is active with an older activeVersionId than its draft version. Draft-only search guards have been added to product-search/service-search endpoints, but not published.
- Product and Service Lookup use those routes; the unreferenced UUID webhook may be ingestion and was not disabled without external-caller verification.
- Inline Gemini API key must be rotated; Qdrant HTTP REST is supported but currently called without auth. Verify network binding/firewall and protect funnel webhooks before any publishing. See INDEXER_QDRANT_REVIEW.md.
