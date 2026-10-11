# اقدام بعدی واحد

- تاریخ: 2026-10-11
- آخرین آزمون بسته‌شده: T-081 / n8n Execution 2215 — PASS.
- شمارهٔ بعدی برای یک سناریوی مستقل: T-082. شماره‌گذاری در TEST_INDEX.md مدیریت می‌شود؛ برای retry همان تست شماره را عوض نکن.

## وضعیت تثبیت‌شده
- Retrieval baseline به نقطهٔ برنامه‌ریزی فاز بعد با محدودیت‌های روشن رسیده است.
- آخرین workflow version: efec4d69-f164-47b9-a9f1-b6f878bbd367، 50 node، inactive/unpublished؛ TEMP test nodes disabled و ورودی پایه restore شده.
- Backup: backups/bale_crm_2_retrieval_baseline_final_2026-10-11.json.
- فهرست تست‌ها و شمارنده: TEST_INDEX.md. برای شواهد کامل هر execution، SESSION_LOG.md را جست‌وجو کن و هر زمان لازم بود کل تاریخچه را بخوان.

## اقدام بعدی
با کاربر برنامهٔ فاز بعد را طراحی کن: قرارداد خروجی و aggregation شاخه‌ها، بعد معماری Multi-Agent Answer System. پیش از توافق، Answer Agent، مسیر ارسال Bale یا workflow جدید نساز و workflow فعلی را publish نکن.

## محدودیت‌های باقیمانده
- Semantic-only results هنوز نویز دارند؛ فیلتر exact حفظ شود.
- Generic بودن برای هر business/domain جدید ثابت نشده است.
- Token savings فقط با character-count proxy سنجیده شد.
- CRM-assisted real-history و technical_specs برای فاز آتی‌اند.
