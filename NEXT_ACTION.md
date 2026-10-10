# اقدام بعدی واحد

- updated_at_utc: 2026-10-10T17:40:00Z
- updated_at_local: 2026-10-10T19:40:00+02:00 Europe/Warsaw
- هدف: فاز بازیابی اطلاعات را با تعیین تکلیف فقط شکاف‌های باقی‌مانده جمع‌بندی کن؛ وارد طراحی یکپارچه‌سازی یا Multi-Agent Answer System نشو.

## شواهد PASS — از اول تکرار نکن
- Product مستقل و caller: Executionهای 1966 و 1968؛ محصول 1009 برای پژو 405 با قیمت 920000 و موجودی 14 بازیابی شد.
- Service مستقیم: Execution 2012؛ Service Lookup ده مورد مرتبط برای پژو 206 برگرداند و دو نتیجهٔ نخست 2002 (10W40) و 2001 (5W30) بودند.
- Service exact filter: Execution 2076 از مسیر read-only Product Indexer با فیلترهای Category=تعویض و سرویس، Car=پژو 206 و Specification=10W40 دقیقاً Service_ID=2002 را برگرداند (قیمت 250000، مدت 30 دقیقه، وضعیت موجود).
- CRM مستقیم: Execution 2026؛ Last_Service_Date=2026-06-10 در خروجی CRM و Knowledge Builder حفظ شد.
- CRM-assisted محصول تاریخی: Execution 2018؛ نام خرید قبلی و تاریخ‌ها resolve شدند ولی دو محصول 1004/1005 برگشتند؛ هنوز تطبیق یکتای قطعی نداریم.
- CRM-assisted سرویس تاریخی: Execution 2069؛ متن «همون سرویسی که دفعه قبل...» به route=crm_assisted رفت، اطلاعات CRM خوانده شد، فیلتر Category نامعتبر استفاده نشد و Service Lookup نتایج مربوط را برگرداند. دو گزینهٔ اول 2002/10W40 و 2001/5W30 بودند.

## شکاف‌های باقیمانده
1. technical_specs — BLOCKED: خروجی آن در Switch بی‌اتصال است؛ data_sources.technical_specs و spreadsheet tab متناظر وجود ندارد؛ workflow/indexer فنی هم پیدا نشد.
2. تطبیق محصول تاریخی — PARTIAL: CRM شناسهٔ Product_ID پایدار ندارد؛ دو کاندید 1004/1005 حاضرند و یک نتیجهٔ یکتا تضمین نشده.
3. تطبیق سرویس تاریخی — PARTIAL: CRM فقط نام کلی «تعویض روغن» و تاریخ را ذخیره کرده، نه Service_ID یا Specification. نمی‌توان یکی از 10W40/5W30 را سرویس قبلی قطعی اعلام کرد.

## اقدام فعلی
با کاربر دو تصمیم داده‌ای را مشخص کن: منبع معتبر technical_specs از کجا می‌آید، و برای شناسایی خرید/سرویس تاریخی آیا شناسهٔ پایدار باید در CRM ذخیره شود یا name-to-catalog matching جداگانه تعریف شود. بعد از این تصمیم‌ها می‌توان فاز retrieval را نهایی کرد.

## محدودیت‌ها
- وضعیت زندهٔ bale_crm 2: active=false، activeVersionId=null، versionId=31e91a18-ab96-4bae-9927-54954d00dd99، 48 نود. Edit Fields به مقدار اصلی «باتری برای پژو 206 می‌خوام» برگشته؛ هیچ TEMP User Input یا Final Response Generator باقی نمانده است.
- هیچ workflowای publish نکن و Google Sheets/Qdrant را تغییر نده مگر پس از تصمیم روشن.
- پاسخ‌ساز Multi-Agent و یکپارچه‌سازی نهایی خارج از فاز جاری است؛ تا برنامه‌ریزی بعدی با کاربر نود answer/aggregation/outbound اضافه نکن.
- PASSهای ثبت‌شده را دوباره تست نکن مگر ورودی یا قرارداد تغییر کند. تغییر = یک فرضیه، یک نود هدف، یک تست؛ همان Execution در حال اجرا را بخوان.
- نتایج در SESSION_LOG.md ثبت شوند و فایل تغییرکرده پس از نوشتن دوباره خوانده شود.