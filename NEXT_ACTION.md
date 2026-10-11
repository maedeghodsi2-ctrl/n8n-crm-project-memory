# اقدام بعدی واحد

- تاریخ: 2026-10-11
- هدف: قطعی‌کردن فیلترهای relation-rule بدون اتکا به خروجی تصادفی مدل.

## آخرین نتیجه
- Execution 2182: PASS برای ورودی «تعویض روغن موتور برای پژو 206»؛ Task Generator و Service Query Builder هر سه فیلتر category/car/related_product را حفظ کردند، و مسیر به Knowledge Builder رسید.
- Execution 2185: FAIL برای همان قرارداد؛ category دوباره حذف شد، با اینکه relation rule و mapping در config موجود بودند. Query Builder درست عمل کرد و دو فیلتر دریافتی را بدون تغییر حفظ کرد.
- نتیجه: prompt-only relation preservation ناپایدار است. منبع رابطهٔ معتبر وجود دارد، پس باید constraintهای موجود در config به‌صورت deterministic تکمیل شوند.
- Task Generator context payload: 2286 chars؛ systemMessage فشرده: 2376 chars. برآورد combined character proxy نسبت به baseline 13.7% کمتر است؛ token count واقعی در execution ثبت نشده است.

## اقدام بعدی واحد
یک Code node سبک و configuration-driven با نام `Enforce Configured Relation Filters` بین Task Generator Agent و ورودی دوم Merge4 اضافه کن. فقط rule مربوط به target domain را بررسی کند، با مقایسهٔ User_Message + mission + فیلترهای موجود یک rule غیرمبهم را انتخاب کند، و هر constraint گمشده‌ای را که به filter_fields / optional_filter_fields از target domain map می‌شود اضافه کند. فیلترهای موجود را overwrite نکند و هیچ field/value خارج از config نسازد. سپس همان ورودی ثابت را اجرا کن؛ انتظار سه فیلتر category=تعویض و سرویس، car=پژو 206 و related_product=روغن موتور تا Query Builder و Knowledge Builder است.

## محدودیت تست
- قبل از تغییر، از backup `backups/bale_crm_2_before_relation_filter_enforcer_2026-10-11.json` استفاده کن.
- workflow inactive/unpublished بماند؛ TEMP caller nodes فقط هنگام اجرای تست enabled و بعد disabled شوند.
- CRM واقعی/تست کامل CRM Lookup و technical_specs خارج از دامنه‌اند؛ هرگز مسیر ارسال Bale را وصل یا publish نکن.
- پس از PASS، token/context audit را روی Planner Agent ادامه بده؛ Request Validator برای ورودی‌های دارای follow-up/history/preferences اکنون context شرطی دارد.
