# CURRENT STATE — n8n CRM

> این فایل خلاصهٔ اجراییِ کوتاه برای انتقال بین چت‌هاست. برای تاریخچهٔ کامل به SESSION_LOG.md مراجعه کن؛ لازم نیست آن را کامل بخوانی.

- آخرین به‌روزرسانی: 2026-10-11T05:15:08.793Z (2026-10-11T07:15:08+02:00 Europe/Berlin)
- فاز: Retrieval baseline؛ پاسخ‌ساز چندایجنتی و یکپارچه‌سازی پاسخ هنوز شروع نشده‌اند.
- مخزن canonical: https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory
- وضعیت Workflow: `bale_crm 2`, ID=`5JoiNHqrA5YFLnYS`, نسخهٔ draft فعلی `586a4b2b-9fd7-48bd-a849-b1bd9babb69b`, `active=false`, `activeVersionId=null`, 49 نود. نسخه‌ای publish نشده است.
- TEMP Caller Test Trigger/Input در این لحظه فقط برای اجرای کنترل‌شدهٔ Execution `2182` موقتاً enabled هستند؛ پس از خواندن خروجی همان execution باید هر دو disabled شوند و با read-back تأیید شوند. Edit Fields disconnected warning قدیمی ثبت شده و فعلاً گلوگاه این تست نیست.

## عملیات در جریان
- task_id: `retrieval-context-optimization-2026-10-11`
- status: `IN_PROGRESS`
- execution_id: `2182`
- ورودی ثابت: «تعویض روغن موتور برای پژو 206»
- هدف قبولی: Task Generator و Service Query Builder باید هر سه فیلتر `category=تعویض و سرویس`, `car=پژو 206`, `related_product=روغن موتور` را حفظ کنند؛ اجرای مسیر باید تا Knowledge Builder برسد؛ هیچ پیام واقعی فرستاده نشود.
- اقدام اول بعد از بازشدن این فایل: همان Execution `2182` را بخوان؛ اجرای دیگری نساز. بعد از خروجی، TEMP nodes را disable و وضعیت Workflow را verify کن.

## آخرین نتایج retrieval
- Product semantic tests: executions 2168–2171؛ هدف‌های آزمایشی در top ranks بودند، اما درخواست‌های بدون فیلتر هنوز نتایج مشابه/نامرتبط هم دارند.
- Service semantic tests: 2172، 2174، 2175؛ هدف‌های مورد انتظار به‌ترتیب (2001/2002 رتبه‌های 1–2)، 2006 رتبهٔ 1، و 2030 رتبهٔ 1 بودند. این مجموعهٔ کوچک آزمون جامع نیست.
- Service source/index parity: execution 2101/2102؛ 50 ردیف منبع و 50 point برای Service_IDهای 2001–2050، بدون missing/extra/duplicate ID و بدون اختلاف فیلدهای کلیدی در آن snapshot. بدون شواهد drift تکرار نشود.
- Task Generator: execution 2165 ساخت task و فیلترهای category/car/related_product را تأیید کرد؛ انتهای end-to-end آن زمان به خطای اتصال Service Lookup برخورد کرد.
- Execution 2176 بعد از context gating، category را حذف کرد؛ این regression در prompt relation-rule guard اصلاح شد. Execution 2179 پس از guard موفق شد هر سه فیلتر را حفظ کند و به Knowledge Builder برسد.
- در Execution 2176، projection JSON با همان Merge3 ورودی از 2591 به 2286 کاراکتر محاسبه شد (305 کاراکتر / 11.8% کاهش در payload JSON؛ این شمار کاراکتر است، نه token count). Prompt system سپس از 4032 به 2376 کاراکتر فشرده شد. با ورودی 2286، مجموع این دو بخش برآوردی 4662 کاراکتر است در برابر baseline برابر 5403 کاراکتر؛ retest نهایی این نسخه Execution 2182 است.

## محدوده و قواعد
- Qdrant exact filters را برای قیدهای صریح حفظ کن؛ نتایج semantic بدون فیلتر فقط candidate ranking را نشان می‌دهند.
- CRM واقعی و تست نهایی CRM Lookup روی تاریخچهٔ واقعی برای بعد است؛ technical_specs دامنهٔ آینده است.
- SQL جایگزین فعلی Qdrant نیست؛ محدودیت ذاتی semantic ranking فعلاً جدا ثبت شود.
- Token/context audit باید وظیفه‌محور باشد: دادهٔ بی‌فایده را حذف کن، نه داده‌ای را که تصمیم/خروجی را بهتر می‌کند.
- هیچ answer agent، پاسخ‌ساز تک‌نودی یا مسیر ارسال Bale نساز. Workflow را publish نکن.
- Backup پیش از تغییر: [task_generator_before_context_optimization_2026-10-11.json](backups/task_generator_before_context_optimization_2026-10-11.json)
- Backup اولیهٔ workflow: [bale_crm_2_pre_retrieval_baseline_2026-10-11.json](backups/bale_crm_2_pre_retrieval_baseline_2026-10-11.json)

## Next action
بلافاصله پس از پایان Execution 2182، بررسی فیلترهای سه‌گانه و rollback TEMP node حالت disabled؛ سپس نتیجهٔ 2176 (FAIL)، 2179 (PASS) و 2182 را append-only در SESSION_LOG.md ثبت و NEXT_ACTION.md را به اقدام بعدی یکتا تغییر بده.
