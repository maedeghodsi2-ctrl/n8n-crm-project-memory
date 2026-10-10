# مرجع اصلی پروژه n8n CRM

آخرین بازبینی مستندات: 2026-10-10T11:16:49Z (2026-10-10T07:16:49-04:00 (IANA timezone name not independently verified)). این فایل خلاصهٔ وضعیت جاری است؛ برای سابقهٔ کامل هر تست به SESSION_LOG.md مراجعه کن و پیش از هر تغییر، وضعیت زندهٔ n8n را دوباره بخوان.

## هدف پروژه
ساخت یک سامانهٔ عمومی و قابل توسعهٔ CRM/اتوماسیون چندایجنته روی n8n. پیام مشتری از Bale وارد می‌شود؛ سیستم ورودی را آماده و اعتبارسنجی می‌کند، هویت و وضعیت مشتری و حافظه را می‌خواند، Business Context را می‌سازد، Planner و Task Generator نیازها را مشخص می‌کنند، Query Builder تخصصی درخواست‌های product/service/CRM را آماده می‌کند و زیرورک‌فلوها دادهٔ داخلی را جست‌وجو می‌کنند. سپس سیستم باید پاسخ مناسب تولید کند و داده‌های CRM/حافظه را به‌روز نگه دارد.

- Google Sheets منبع دادهٔ کسب‌وکار و بخشی از وضعیت/حافظهٔ مشتری است.
- Qdrant برای retrieval و جست‌وجوی معنایی با فیلترهای ساختاریافته استفاده می‌شود.
- هدف نهایی فقط فروش نیست؛ معماری قرار است بعداً تحلیل مشتری، follow-up، کارهای مدیریتی و چندکسب‌وکاره را هم پشتیبانی کند.
- طراحی باید generic باشد؛ داده‌های روغن/خودرو، دادهٔ تست فعلی‌اند نه منطق ثابت سیستم.
- وب یا دانش عمومی نباید جای دادهٔ داخلی کسب‌وکار را بگیرد.

## اکنون در چه مرحله‌ای هستیم؟
مرحلهٔ فعلی تشخیص و رفع پوشش ناقص داده در Product Lookup است. تست‌های زنده نشان می‌دهند Product_ID=1009 از collection فعلی بازیابی نمی‌شود؛ قبل از تغییر prompt یا فیلترها باید Google Sheet زنده و پوشش index تأیید و سپس sync/backfill امن تکمیل شود. بعد از اصلاح پوشش، retrieval برای پرسش‌های خودرو/مدل و نتایج نامرتبط دوباره تست می‌شود. معماری کلی/Planner فعلاً بازنویسی نشود.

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
- active=true؛ updatedAt=`2026-10-10T05:05:07.618Z`; versionId=`6e21f88f-b552-4551-be1d-564690f55d81`.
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
- `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`: در snapshot زنده active=false؛ شامل Request Validator، بارگذاری Customer State/Context، Planner Agent، Task Generator، Product/Service/CRM Query Builderها، lookup subworkflowها و مسیرهای CRM resolution است. یک trigger آزمایشی هم وجود دارد؛ پیش از استفاده دوباره، ورودی و side effectهای مسیر را بررسی کن.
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

## یافتهٔ زندهٔ جدید — regression Product_ID=1009 (2026-10-10T11:16Z)
- Execution 1904 از webhook زندهٔ Product Indexer: query «روغن موتور 405 10W40» با filters دقیق category=روغن موتور، car=پژو 405، brand=کاسترول؛ embedding طول 3072 ساخته شد، Qdrant `status=ok` اما صفر نتیجه.
- Execution 1905 با فیلتر فقط برند کاسترول سه محصول 1004، 1005 و 1008 برگرداند.
- Execution 1906 با همان query و filters خالی شش point (1008، 1004، 1005، 1001، 1003، 1002) برگرداند؛ هیچ‌کدام 1009 نبودند و چند مورد از نظر خودرو/نوع محصول نامرتبط بودند.
- Execution 1907 با filter مستقیم `Product_ID=1009` نیز صفر نتیجه داد.
- تشخیص: **INFERENCE با اطمینان بالا**، مسئلهٔ اصلی فعلی پوشش/تازگی collection یا عدم تطابق payload برای 1009 است، نه Prompt. فیلترهای exact به شکل مورد انتظار ساخته و ارسال شدند. جست‌وجوی بدون فیلتر مسئلهٔ جداگانهٔ semantic relevance/ranking را نشان می‌دهد.
- **LIVE_VERIFIED:** نودهای `Get row(s) in sheet`، `HTTP Request` مربوط به ساخت collection و trigger دستی در Product Indexer disabled هستند؛ مسیر full-sheet sync فعال و اثبات‌شده نیست. هنوز Google Sheet زنده و count رسمی collection مستقلاً خوانده نشده‌اند.
- اقدام فعلی: ابتدا Google Sheet زنده را read-only بررسی کن؛ سپس full-sheet sync/backfill امن، count/read-back و تست مجدد 1009. تا آن زمان prompt، embedding، top-k یا exact filters را تغییر نده.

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
1. **Product Lookup / completeness — اولویت اول:** تست‌های زندهٔ 1904 و 1907 با فیلترهای exact و مستقیم Product_ID=1009 صفر نتیجه دادند؛ تست بدون فیلتر 1906 شش محصول دیگر را برگرداند و 1009 در میانشان نبود. محتمل‌ترین علت پوشش ناقص/قدیمی بودن collection یا mismatch در payload است. Google Sheet زنده و count رسمی collection هنوز بررسی نشده‌اند.
2. **Keywords و filters:** یک تست برند با فیلتر exact موفق بود؛ هنوز چند ورودی محصولی متفاوت و کنترل‌شده برای query/retrieval آزمایش نشده‌اند.
3. **Full-sheet sync:** شواهد قبلی نشان می‌دهد upsert تک‌رکوردی از ورودی مستقیم کار می‌کند؛ اما sync خودکار هر ۲۰ ردیف Google Sheets به Qdrant ثابت نشده است.
4. **Data freshness:** خروجی تاریخی Qdrant برای 1004 با شیت آن زمان اختلاف داشت. تست‌های بعدی read-back برای 1004/1005/1008 موفق گزارش شدند، اما snapshot کامل فعلی products هنوز ثبت نشده است.
5. **Service path:** فیلتر exact سرویس هنوز با اجرای واقعیِ غیر-pinned تأیید نشده است؛ فعلاً اولویت پایین‌تری از Product Lookup دارد.
6. **CRM/memory:** مسیر Planner/Task Generation و lookupهای CRM در ورک‌فلو اصلی وجود دارند، اما از نتایج فعلی نمی‌توان صحت end-to-end کل CRM را قطعی اعلام کرد. در یکی از گزارش‌های قبلی crm_rows=0 با وجود یافتن ردیف مشتری ذکر شده بود؛ علت آن هنوز حل نشده است.

## محدودهٔ تغییرات نشست‌ها
- نشست قبلی: فقط فایل‌های GitHub تغییر کردند؛ هیچ Workflow، node یا داده‌ای در n8n تغییر نکرد.
- این نشست: چهار اجرای تشخیصی read/search روی webhook موجود Product Indexer انجام شد؛ هیچ workflow، node، connection، prompt یا رکورد Google Sheets/Qdrant تغییر داده نشد. اسناد GitHub برای ثبت شواهد جدید به‌روزرسانی می‌شوند.

## قدم بعدی
NEXT_ACTION.md را دنبال کن: منبع زندهٔ Google Sheets را read-only تأیید کن، پوشش Qdrant را با count/read-back مستقل مشخص کن، سپس full-sheet sync/backfill امن را تکمیل و Product_ID=1009 را دوباره تست کن. prompt/filterها را برای جبران رکورد index‌نشده تغییر نده.
