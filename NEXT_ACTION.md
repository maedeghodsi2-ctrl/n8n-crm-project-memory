# اقدام بعدی واحد

- تاریخ: 2026-10-11
- هدف: تعیین اینکه خطای Execution 2165 در HTTP Service Search Gateway مشکل اتصال موقت است یا مسیر gateway، بدون اجرای مجدد کل caller workflow.

## وضعیت زنده
- bale_crm 2 ID=5JoiNHqrA5YFLnYS, versionId=43056a6a-e83c-4226-8f8c-ce0eda672fdb, updatedAt=2026-10-11T04:41:00.852Z, active=false, activeVersionId=null, 49 nodes.
- TEMP Caller Test Trigger و TEMP Caller Test Input هنوز وجود دارند اما هر دو disabled هستند؛ حذف کامل انجام نشده. Edit Fields اصلی مقدار «باتری برای پژو 206 می‌خوام» را دارد.
- Snapshot پیش از تغییرات این دور در backups/bale_crm_2_pre_retrieval_baseline_2026-10-11.json موجود است.

## شواهد آخرین اصلاح
- Execution 2165، ورودی «تعویض روغن موتور برای پژو 206».
- PASS: Task Generator پس از اصلاح relation_rules projection سه فیلتر پیکربندی‌شده category=تعویض و سرویس، car=پژو 206 و related_product=روغن موتور ساخت.
- PASS: Service Query Builder همان فیلترها را حفظ کرد.
- PARTIAL: Service Lookup به‌خاطر خطای اتصال HTTP Service Search Gateway نتوانست خروجی بدهد. این خطا جدا از منطق فیلتر است. اجرای 2012 و 2076 شواهد قبلی سالم‌اند.

## اقدام بعدی واحد
1. فقط تنظیمات/مسیر HTTP Service Search Gateway را بررسی کن و یک read-only direct search از Product Indexer با همان query و filters اجرا کن؛ تغییر داده نده و کل caller را دوباره اجرا نکن.
2. اگر gateway سالم بود، فقط یک retest از همان سناریو انجام بده و همان execution را بخوان. اگر transport دوباره شکست خورد، BLOCKED ثبت کن.
3. پس از تثبیت gateway، به RETRIEVAL_BASELINE.md برگرد و semantic benchmark بدون فیلتر و پوشش کامل Service collection را ادامه بده؛ سپس token/context audit را اجرا کن.

## قواعد
- Workflow publish نشود؛ Answer Agent، aggregation و ارسال Bale در این فاز ساخته نشوند.
- CRM واقعی و تست کامل CRM Lookup به مرحلهٔ ساخت دادهٔ تاریخچهٔ واقعی موکول است.
- technical_specs دامنهٔ آینده است و اقدام فعال نیست.
- خطای TPM مدل از خطای retrieval جدا شمرده شود.
