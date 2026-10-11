# CURRENT STATE — n8n CRM

> خلاصهٔ اجرایی برای انتقال بین چت‌ها؛ به‌جای خواندن کامل SESSION_LOG.md از این فایل و NEXT_ACTION.md ادامه بده.

- آخرین به‌روزرسانی: 2026-10-11T05:20:01.372Z (2026-10-11T08:20:01+03:00 Europe/Helsinki)
- فاز: تثبیت retrieval و بهینه‌سازی ورودی ایجنت‌ها؛ طراحی پاسخ‌ساز Multi-Agent هنوز شروع نشده است.
- مخزن canonical: https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory
- Workflow: `bale_crm 2`, ID=`5JoiNHqrA5YFLnYS`, versionId=`77a4fba4-fc3e-4a94-8bda-a8760fac5d25`, active=false, activeVersionId=null, 49 nodes. این نسخه قبل از اضافه‌شدن relation enforcer است.
- TEMP Caller Test Trigger/Input در آخرین read-back disabled=true بودند. هر تست تازه: فقط موقتاً enable و بعد disable + read-back.

## عملیات جاری
- task_id: `deterministic-relation-filter-enforcement-2026-10-11`
- status: `IN_PROGRESS`
- آخرین اجرای ثابت: 2185؛ رسید به Knowledge Builder ولی category از Task Generator حذف شد.
- اقدام بعدی: افزودن node قاعده‌محور `Enforce Configured Relation Filters` میان Task Generator Agent و Merge4 (ورودی دوم). سپس retest ثابت و بررسی فیلترهای category/car/related_product.
- backup قبل از تغییر: [bale_crm_2_before_relation_filter_enforcer_2026-10-11.json](backups/bale_crm_2_before_relation_filter_enforcer_2026-10-11.json). Backup پیش از context optimization: [bale_crm_2_pre_retrieval_baseline_2026-10-11.json](backups/bale_crm_2_pre_retrieval_baseline_2026-10-11.json).

## نکات تأییدشده
- Product semantic tests 2168–2171: اهداف آزمون در رتبه‌های اول بودند، ولی semantic-only نتیجه‌های مشابه/نامرتبط را هم می‌آورد.
- Service semantic tests 2172/2174/2175: هدف هر سه درخواست نمونه در رتبه‌های 1–2 / 1 / 1 قرار گرفت؛ این مجموعه کوچک است، نه proof جامع کیفیت.
- Service index parity: Execution 2101/2102 PASS برای 50 row و 50 point با IDهای 2001–2050 و بدون اختلاف کلیدی در آن snapshot؛ بی‌دلیل تکرار نشود.
- Task Generator context: برای درخواست مستقیم سرویس، JSON projection از 2591 به 2286 کاراکتر کاهش یافته؛ systemMessage از متن طولانی 4032 به 2376 کاراکتر فشرده شد. مجموع برآورد کاراکتری 4662 در برابر 5403 قبلی، کاهش 13.7%؛ این token count واقعی نیست.
- Execution 2179 و 2182: سه فیلتر category/car/related_product درست ساخته شدند. Execution 2176 و 2185 همان category را حذف کردند؛ پس prompt-only relation rule کافی و قطعی نیست.
- Request Validator context projection اکنون شرطی است؛ Execution 2185 classification=planner/business_request و Planner required_domains=service را حفظ کرد.
- هیچ پیام واقعی ارسال نشده و هیچ Google Sheets/Qdrant write یا workflow publish انجام نشده است.

## خارج از دامنه
CRM واقعی و تست نهایی CRM Lookup روی تاریخچهٔ واقعی بعدتر انجام می‌شود. technical_specs حوزهٔ آینده است. SQL جایگزین فوری Qdrant نیست. مسیر ارسال Bale و پاسخ‌ساز Multi-Agent را نساز.
