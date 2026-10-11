# n8n CRM — Project Memory

این مخزن مرجع مشترک پروژه بین چت‌هاست. هر چت باید از checkpoint موجود ادامه دهد، نه اینکه بر اساس حافظهٔ خودش پروژه را از نو بررسی کند. وضعیت runtime فقط از n8n تأیید می‌شود؛ GitHub تصمیم‌ها، شواهد و checkpoint را نگه می‌دارد.

## شروع اجباری هر چت
1. [CURRENT_STATE.md](CURRENT_STATE.md) را بخوان؛ اگر عملیاتی در جریان است، همان را ادامه بده.
2. [SESSION_COORDINATION.md](SESSION_COORDINATION.md) و [AI_RULES.md](AI_RULES.md) را بخوان.
3. [NEXT_ACTION.md](NEXT_ACTION.md) را بخوان؛ فقط یک اقدام فعال باید در آن باشد.
4. [RECORDING_PROTOCOL.md](RECORDING_PROTOCOL.md) را بخوان.
5. **کل SESSION_LOG.md یا PROJECT_MASTER.md را در هر نشست نخوان.** فقط آخرین ثبت مرتبط را با GitHub search یا fetch_file با start_line/end_line بازیابی کن؛ از PROJECT_MASTER فقط بخش مرتبط را بخوان.
6. اگر کار فعلی به runtime وابسته است، فقط همان execution و نودهای گلوگاه و همسایهٔ مستقیم را در n8n بررسی کن.

## پس از هر اقدام مهم
- پیش از تغییر، checkpoint کوتاه و بکاپ sanitized متناسب با دامنه ثبت کن.
- execution_id را بلافاصله بعد از شروع ثبت کن و همان اجرا را تا تعیین تکلیف پیگیری کن؛ اجرای موازی برای یک ورودی نساز.
- نتیجهٔ دقیق، input/expected/actual، PASS/PARTIAL/FAIL/BLOCKED و شواهد را به انتهای SESSION_LOG.md اضافه کن.
- CURRENT_STATE.md را برای وضعیت جاری و NEXT_ACTION.md را برای دقیقاً یک قدم بعدی به‌روز کن.
- اگر معماری یا یافتهٔ پایدار تغییر کرد، PROJECT_MASTER.md و RETRIEVAL_BASELINE.md را به‌روزرسانی کن.
- هر فایل تغییرکرده را از GitHub دوباره بخوان و ذخیره‌شدنش را تأیید کن.
- درخواست «فقط GitHub» یعنی هیچ Workflow یا دادهٔ n8n تغییر نکند.

## فایل‌های کلیدی
- [CURRENT_STATE.md](CURRENT_STATE.md): خلاصهٔ وضعیت زنده/عملیاتی و checkpoint برای resume.
- [SESSION_COORDINATION.md](SESSION_COORDINATION.md): هماهنگی چند چت، جلوگیری از تداخل، و پروتکل checkpoint.
- [NEXT_ACTION.md](NEXT_ACTION.md): تنها اقدام بعدی، ورودی و معیار قبولی.
- [AI_RULES.md](AI_RULES.md): قواعد اجباری کار و دیباگ.
- [RECORDING_PROTOCOL.md](RECORDING_PROTOCOL.md): زمان، شواهد و شیوهٔ ثبت.
- [PROJECT_MASTER.md](PROJECT_MASTER.md): معماری و یافته‌های پایدار؛ لازم نیست کامل در هر نشست خوانده شود.
- [RETRIEVAL_BASELINE.md](RETRIEVAL_BASELINE.md): معیارهای نسخهٔ پایه و benchmarkها.
- [SESSION_LOG.md](SESSION_LOG.md): تاریخچهٔ append-only؛ فقط بخش مرتبط را بخوان.
- [backups/](backups/): snapshotهای بازگشت؛ همهٔ backupها sanitized هستند و الزاماً one-click import نیستند.

## فاز پروژه
اکنون فقط retrieval و بهینه‌سازی ورودی ایجنت‌ها در حال تثبیت است. پاسخ‌ساز Multi-Agent و یکپارچه‌سازی خروجی‌ها فاز بعد هستند و تا برنامه‌ریزی صریح کاربر نباید آغاز شوند.

## اعتبار شواهد
موفقیت workflow به‌تنهایی صحت نتیجه را ثابت نمی‌کند. execution واقعی، خروجی pin/mock، وجود رکورد و کیفیت ranking باید جدا ثبت شوند. هیچ secret یا payload حساس مشتری در مخزن قرار نگیرد.
