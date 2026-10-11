# CURRENT STATE — n8n CRM

> نقطهٔ ادامهٔ مشترک برای هر چت. از این فایل و TEST_INDEX شروع کن؛ تاریخچه کامل همیشه قابل خواندن است.

- Last update: 2026-10-11T05:57:47.717Z (2026-10-11T08:57:47+03:00 Europe/Helsinki)
- Canonical repo: https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory
- Phase: retrieval baseline با محدودیت‌های مستندشده بسته شده؛ قدم بعدی برنامه‌ریزی فاز بعد با کاربر است. Answer Multi-Agent هنوز ساخته نشده.
- Last completed test: **T-081 / n8n Execution 2215** — direct Product Query Builder regression, PASS.
- Next new logical test: **T-082**. اگر retest مربوط به T-081 باشد، همان Test ID را نگه دار و فقط execution ID جدید را به آن اضافه کن.
- Workflow: bale_crm 2 / ID=5JoiNHqrA5YFLnYS / versionId=efec4d69-f164-47b9-a9f1-b6f878bbd367 / updatedAt=2026-10-11T05:38:51.559Z / 50 nodes / active=false / activeVersionId=null.
- Final cleanup read-back: TEMP Caller Test Trigger/Input هر دو disabled=true؛ ورودی TEMP به «تعویض روغن موتور برای پژو 206» برگشته است.
- Final sanitized full backup: backups/bale_crm_2_retrieval_baseline_final_2026-10-11.json.
- Current operation: none running. No half-finished execution is awaiting a result.
- Next action pointer: NEXT_ACTION.md. Test lookup and progression: TEST_INDEX.md. Complete history: SESSION_LOG.md; stable design: PROJECT_MASTER.md; criteria matrix: RETRIEVAL_BASELINE.md.

## آخرین تغییرهای مهم
- Execution 2215 / T-081: درخواست مستقیم روغن کاسترول 10W40 برای پژو 206، فیلترهای category/brand/car حفظ شدند، Product_ID=1004 رتبهٔ اول، Knowledge Builder موفق.
- Execution 2212 / T-080: «قیمتش؟» به query مشخص روغن 10W40 کاسترول برای پژو 206 تبدیل شد؛ Product_ID=1004 رتبهٔ اول. prompt فشرده 1445 کاراکتری رفتار را حفظ کرد.
- Execution 2203 / T-077: نصب باتری با category=نصب و تعویض به Knowledge Builder رسید.
- Execution 2194 / T-073: تعویض فیلتر روغن، فیلتر related_product را از relation rule گرفت.
- Execution 2188 / T-070: relation enforcer برای تعویض روغن category و related_product گمشده را اضافه کرد.
- شماره‌های T در TEST_INDEX به‌صورت retrospective navigation از execution IDs ثبت‌شده بازسازی شده‌اند؛ این‌ها شماره‌های اصلی و تاریخی قبلی نیستند. شناسهٔ اجرای واقعی همیشه معیار جست‌وجوی دقیق در SESSION_LOG است.

## خلاصهٔ سلامت
- Product coverage: PASS برای IDs 1001–1020 در snapshot خوانده‌شده.
- Service source/Qdrant parity: PASS برای IDs 2001–2050 در snapshot Execution 2101/2102.
- Semantic ranking روی smoke set: PASS برای رتبهٔ هدف در queryهای آزموده‌شده؛ specificity بدون فیلتر PARTIAL.
- Relation rules: PASS روی سه نمونهٔ محصول/خدمت آزموده‌شده؛ generic support برای domainهای آینده اثبات نشده.
- Product follow-up + direct query: PASS برای دو نمونهٔ ثبت‌شده؛ همهٔ follow-upها اثبات نشده‌اند.
- Context savings: character-count proxy است، نه token usage واقعی.
- CRM-assisted history واقعی: DEFERRED؛ technical_specs خارج از محدودهٔ فعلی.

## محدودیت‌ها و guardrails
- Workflow غیرفعال و منتشرنشده بماند تا طرح فاز بعد با کاربر بررسی شود.
- هیچ Answer Agent، aggregation پاسخ یا مسیر ارسال Bale نساز.
- هشدار غیرمسدودکنندهٔ disconnected Edit Fields هنوز وجود دارد و در این فاز تغییر نکرده.
