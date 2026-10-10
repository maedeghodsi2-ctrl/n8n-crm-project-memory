# قدم بعدی واحد

- updated_at_utc: 2026-10-10T16:44:42Z
- updated_at_local: 2026-10-10T18:44:42+02:00 Europe/Warsaw
- هدف: خروجی متنی معتبر `Final Response Generator` را به مسیر پاسخ موجود Bale وصل کن، بدون ارسال آزمایشی به مشتری و بدون publish.

## وضعیت ثابت‌شده؛ این موارد را از اول تکرار نکن
- پوشش Product در Qdrant و exact filter retrieval پیشتر تأیید شده است؛ در Execution 1968 محصول 1009 با Price=920000، Inventory=14، Brand=کاسترول و Car=پژو 405 وارد `Knowledge Builder` شد.
- نود `Final Response Generator` در `bale_crm 2` draft ساخته شده، از `Knowledge Builder` ورودی می‌گیرد و به `Groq Chat Model1` وصل است.
- Execution 1973 واحد پول «تومان» و وعدهٔ خرید/رزرو را بدون پشتوانه اضافه کرد؛ prompt اصلاح شد. Execution 1978 هنوز زمان‌بندی سرویس را وعده می‌داد؛ prompt یک بار دیگر اصلاح شد. Execution 1983 خروجی متنی قابل‌قبولی ساخت: محصول 1009 و سرویس مرتبط 2004 را ذکر کرد، واحد پول حدس نزد و قول انجام عملیات نداد.
- پس از تست، `Edit Fields` به مقدار اصلی `باتری برای پژو 206 می‌خوام` برگشت؛ هیچ `TEMP User Input` باقی نمانده است. workflow منتشر نشده، active=false و activeVersionId=null.
- نسخهٔ draft فعلی: `3d8dcd6e-d118-4f94-90ce-eef70dd8f065`; 49 nodes. `Final Response Generator` خروجی main متصل ندارد و فعلاً هیچ پیامی ارسال نمی‌شود.

## تنها اقدام: اتصال به مسیر outbound موجود
1. فقط گراف یا workflow مربوط به دریافت/پاسخ Bale را پیدا کن. از طریق MCP، جزئیات `bale_crm`، `crm atoumation` و `aliagha` قبلاً با پیام «Workflow is not available in MCP» مسدود شد؛ دسترسی MCP را برای workflow دقیق outbound فعال کن یا از گراف آن در n8n استفاده کن.
2. هیچ نود سالم در مسیر Planner → Product Query Builder → Product Lookup → Knowledge Builder را دوباره audit نکن. تمرکز فقط بر نود/مسیر خروجی Bale و قراردادی که متن پاسخ را دریافت می‌کند.
3. وقتی نود outbound و schema ورودی‌اش مشخص شد، فقط connection/mapping لازم از `Final Response Generator.output` را اضافه کن. در تست draft، ارسال واقعی را خاموش/جدا نگه دار.
4. معیار قبولی: متن خروجی 1983 یا پاسخ هم‌ارز از مسیر output درست به مرحلهٔ ارسال برسد؛ اجرای آزمایش موجب ارسال واقعی پیام نشود؛ پس از rollback/تست، وضعیت publish و connectionهای دست‌خورده read-back شوند.

## روش اجرا و محدودیت‌ها
- گلوگاه‌محور عمل کن: یک فرضیه، یک تغییر، یک تست؛ آخرین output را reuse کن؛ همهٔ نودها را از اول بررسی نکن.
- برای اجرای کند، همان execution را پس از فاصله‌ای کوتاه بررسی کن؛ execution موازی نساز. بعد از خطای تکراری اتصال، `BLOCKED` ثبت کن.
- Product/Qdrant/Google Sheets را در این اقدام تغییر نده.
- pin قدیمی `Edit Fields` با مقدار `Castrol میخوام` هنوز در test data وجود دارد؛ برای تست ورودی جدید از روش rename/rollback مستندشده استفاده کن یا pin را در UI پاک کن.
- هیچ workflowای publish نکن و در این مرحله هیچ پیام واقعی مشتری ارسال نکن.
- نتایج/rollback را در `SESSION_LOG.md` ثبت کن و همین فایل‌های تغییرکرده را بعد از نوشتن دوباره از GitHub بخوان.
