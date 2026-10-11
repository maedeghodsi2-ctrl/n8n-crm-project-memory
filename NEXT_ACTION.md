# اقدام بعدی واحد

- تاریخ: 2026-10-11
- هدف: ممیزی متمرکز مصرف context از Task Generator Agent، بدون بازبینی کامل workflow.

## آخرین نتایج
- Service semantic smoke tests: Execution 2172 (2001/2002 رتبه‌های 1 و 2)، Execution 2174 (2006 رتبهٔ 1)، Execution 2175 (2030 رتبهٔ 1). این سه آزمون واقعی، بدون فیلتر و read-only بودند. اختصاصی‌بودن top-10 بدون فیلتر PARTIAL است.
- پوشش منبع/ایندکس خدمات از قبل در Execution 2101/2102 PASS شده: 50 ردیف شیت و 50 point Qdrant برای IDهای 2001–2050؛ missing/extra/duplicate IDs=0 و mismatch فیلدهای کلیدی=0. صرفاً به‌خاطر نشست جدید تکرار نشود، مگر نشانهٔ تازه‌ای از drift وجود داشته باشد.
- هیچ داده یا پیکربندی در اجرای 2172–2175 تغییر نکرد.

## اقدام بعدی واحد
از snapshot زندهٔ «bale_crm 2» فقط نود «Task Generator Agent» و ورودی/خروجی مرتبط Execution 2165 را بخوان. prompt projection فعلی و داده‌هایی را که واقعاً به مدل ارسال می‌شوند بررسی کن؛ فهرست کن کدام فیلدها برای task construction و relation_rules ضروری‌اند و کدام زائدند. طول ورودی فعلی را ثبت کن؛ فعلاً prompt یا هیچ نودی را تغییر نده و کل graph را بازبینی نکن.

## بعد از آن
- اگر یک بخش زائد و بدون ارزش تصمیمی اثبات شد، فقط همان projection را تغییر بده و سناریوی ثابت «تعویض روغن موتور برای پژو 206» را دوباره اجرا کن؛ اندازهٔ input و حفظ فیلترهای category/car/related_product را قبل و بعد مقایسه کن.
- داده‌ای که کیفیت خروجی را بهتر می‌کند حذف نشود. محدودیت TPM از correctness بازیابی جدا ثبت شود.
- CRM واقعی و technical_specs خارج از فاز فعلی هستند؛ workflow اصلی inactive/unpublished است و TEMP caller test nodes باید disabled بمانند.
