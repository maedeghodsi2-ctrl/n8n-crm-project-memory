# اقدام بعدی واحد

- updated_at_utc: 2026-10-10T17:41:00Z
- updated_at_local: 2026-10-10T19:41:00+02:00 Europe/Warsaw
- هدف: فاز بازیابی اطلاعات را با تعیین تکلیف فقط شکاف‌های باقی‌مانده جمع‌بندی کن؛ وارد طراحی یکپارچه‌سازی یا Multi-Agent Answer System نشو.

## شواهد PASS — از اول تکرار نکن
- **Product Lookup مستقل — Execution 1966:** query روغن 405 10W40 با فیلترهای category/car/brand فقط Product_ID=1009 با Price=920000 و Inventory=14 برگرداند.
- **Product در caller — Execution 1968:** مسیر Product Query Builder → Product Lookup → Knowledge Builder محصول 1009 را برای Peugeot 405 درست حفظ کرد.
- **Service مستقیم در caller — Execution 2012:** فیلتر category نادرست حذف شد؛ query سرویس تعویض روغن پژو 206 با filters فقط car=پژو 206 به Service Lookup رسید و 10 نتیجه داشت که دو نتیجهٔ اول 2002 (10W40) و 2001 (5W30) بودند.
- **Service exact filter — Execution 2076:** جست‌وجوی read-only از Product Indexer با filters دقیق category=تعویض و سرویس، car=پژو 206 و specification=10W40 دقیقاً یک مورد داد: Service_ID=2002، تعویض روغن موتور، قیمت 250000، مدت 30 دقیقه، وضعیت موجود.
- **CRM مستقیم — Execution 2026:** سؤال تاریخ آخرین تعویض روغن از route=crm عبور کرد؛ CRM Lookup count=6 بود و Last_Service_Date=2026-06-10 در Knowledge Builder حفظ شد.
- **CRM-assisted برای محصول تاریخی — Execution 2018:** CRM Assist Query Builder → CRM Lookup → Resolution Agent → Build Resolved Lookup Items → Product Lookup اجرا شد؛ متن خرید قبلی و تاریخ‌ها resolve شدند، اما دو محصول 1004/1005 برگشتند.
- **CRM-assisted برای سرویس تاریخی — Execution 2069:** بعد از نرمال‌سازی نیم‌فاصله/کاراکترهای نامرئی در Build Final Tasks، عبارت «همون سرویسی که دفعه قبل...» به route=crm_assisted رفت. CRM تاریخ 2026-06-10 را خواند، Resolution Agent یک درخواست Service ساخت، Build Resolved Lookup Items فیلتر category نامعتبر را عبور نداد، و Service Lookup موارد مرتبط را برگرداند؛ دو گزینهٔ اول 2002/10W40 و 2001/5W30 بودند.
- **Exact filters در منبع Qdrant برای service — Execution 2076:** خروجی واقعی پس از اعمال سه شرط دقیق فقط Service_ID=2002 بود؛ این تست search بود و هیچ ردیفی را تغییر نداد.

## شکاف‌های باقیمانده
1. **technical_specs — BLOCKED:** Switch خروجی technical_specs را به هیچ نودی وصل نمی‌کند؛ در Business Config فقط retrieval=semantic موجود است و data_sources.technical_specs تعریف نشده. جست‌وجوی هدفمند workflowها نیز هیچ technical/spec indexer نشان نداد؛ spreadsheet نیز تب تکنیکال ندارد. منبع معتبر باید مشخص شود.
2. **CRM-assisted محصول تاریخی — PARTIAL:** CRM فقط Last_Purchase متنی «روغن 206 10W40 کاسترول» دارد و Product_ID پایدار ندارد. دو کاندید 1004 (10W40) و 1005 (5W40) در خروجی حاضرند؛ 1004 اول و با متن تاریخی سازگار است، اما نتیجهٔ یکتا تضمین نشده. بدون تصمیم دربارهٔ شناسهٔ تاریخی یا name-to-catalog matching، schema/داده را خودسرانه تغییر نده.
3. **CRM-assisted سرویس تاریخی — PARTIAL از نظر یکتایی:** CRM فقط نام کلی «تعویض روغن» و تاریخ را دارد؛ Service_ID/Specification تاریخی ثبت نشده. retrieval درست به دو گزینهٔ تعویض روغن موتور 10W40 و 5W30 می‌رسد. نباید یکی را سرویس قبلی قطعی فرض کرد.

## اقدام فعلی
با کاربر فقط دربارهٔ دو وابستگی داده‌ای تصمیم‌گیری کن: منبع معتبر technical_specs از کجا باید بیاید و آیا برای خرید/سرویس تاریخی باید شناسهٔ پایدار در CRM ثبت شود یا در یک مرحلهٔ مشخص name-to-catalog matching انجام شود. بعد از تعیین تکلیف، فاز retrieval را می‌توان نهایی اعلام کرد.

## محدودیت‌ها و روش اجرا
- `bale_crm 2` اکنون 48 نود دارد، active=false، activeVersionId=null، versionId=`31e91a18-ab96-4bae-9927-54954d00dd99`; `Edit Fields` روی پیام اصلی `باتری برای پژو 206 می‌خوام` است؛ هیچ `TEMP User Input` یا `Final Response Generator` باقی نمانده است.
- هیچ workflowای publish نشود. در این دور Google Sheets و Qdrant تغییر نکردند.
- فاز Answer Agent/Multi-Agent پاسخ و مرحلهٔ نهایی integration خارج از scope هستند؛ تا توافق با کاربر هیچ نود answer/aggregation/outbound اضافه نکن.
- از گلوگاه‌محور بودن پیروی کن: یک فرضیه، یک تغییر، یک تست؛ execution در حال اجرا را دوباره بخوان و اجرای موازی نساز.
- نتایج/rollback در SESSION_LOG.md ثبت شوند و فایل‌های به‌روزشده دوباره از GitHub خوانده شوند.