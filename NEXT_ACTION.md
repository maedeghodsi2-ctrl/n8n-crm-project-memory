# قدم بعدی واحد

- updated_at_utc: 2026-10-10T11:16:49Z
- updated_at_local: 2026-10-10T07:16:49-04:00 (IANA timezone name not independently verified)
- هدف: حل ریشه‌ای نبودن محصول 1009 در Product Lookup و رفع پوشش ناقص collection؛ نه صرفاً ثبت خطا.
- تغییرات n8n در این نشست: هیچ تغییر پیکربندی/داده‌ای انجام نشد؛ فقط executionهای تشخیصی read/search روی webhook موجود اجرا شدند.

## شواهد قطعی فعلی
- Product Indexer: `HWl3w4iMas70Owsq`, active=true، versionId=`6e21f88f-b552-4551-be1d-564690f55d81`.
- Execution 1904: query «روغن موتور 405 10W40» با فیلترهای exact برند/خودرو/دسته → embedding طول 3072، Qdrant صفر نتیجه.
- Execution 1905: فقط فیلتر برند کاسترول → سه نتیجه 1004، 1005، 1008.
- Execution 1906: بدون فیلتر → شش نتیجه 1008، 1004، 1005، 1001، 1003، 1002؛ هیچ 1009 نیست و نتایج مدل خودرو هم نامرتبط‌اند.
- Execution 1907: فیلتر مستقیم Product_ID=1009 → صفر نتیجه.
- در workflow، نودهای Google Sheets Get Rows، ساخت collection و trigger دستی disabled هستند؛ مسیر full-sheet sync فعلی فعال و اثبات‌شده نیست.

## اقدام بعدی واحد: تأیید منبع و پوشش index، سپس اصلاح
1. **ابتدا فقط read-only:** دادهٔ زندهٔ Google Sheet محصول را بخوان و برای Product_ID=1009 وجود ردیف و مقادیر Brand/Car/Category/Name/Price را تأیید کن. اگر امکان خواندن امن بدون تغییر workflow موجود نیست، یک مسیر موقت/جداگانهٔ read-only بساز یا از مسیر مجاز داده استفاده کن؛ مسیر فعلی را بی‌برنامه فعال نکن.
2. تعداد کل pointهای collection `products` را از endpoint رسمی count یا روش مستقل بخوان و با تعداد ردیف‌های منبع مقایسه کن؛ فقط به تعداد نتیجهٔ یک query اکتفا نکن.
3. اگر Sheet ردیف 1009 را دارد ولی Qdrant ندارد، علت محتمل full-sheet sync ناقص است. سپس مسیر backfill/sync تمام ردیف‌ها را با embedding زنده و upsert idempotent طراحی کن؛ پیش از اجرا ورودی، overwrite behavior و side effects را بررسی کن.
4. پس از sync، count و read-back را بررسی کن؛ سپس تست‌های 1904 و 1907 را تکرار کن و انتظار داشته باش Product_ID=1009 با metadata منطبق بر Sheet پیدا شود.
5. فقط بعد از تأیید پوشش کامل، جداگانه به مسئلهٔ semantic relevance در Execution 1906 بپرداز: پرسش 405 نباید محصولات 206/207 یا فیلتر روغن را بدون دلیل بالا بیاورد. هر تغییر retrieval یک‌متغیره و با regression tests انجام شود.

## محدودیت مهم
فعلاً Prompt، embedding model، top-k یا exact filters را برای جبران رکورد گمشده تغییر نده. شواهد فعلی نشان می‌دهند فیلترها به‌درستی ساخته شده‌اند و شناسهٔ 1009 در collection قابل‌جست‌وجو پیدا نمی‌شود. اگر ردیف منبع هم وجود نداشت، تشخیص به‌جای indexing باید به دادهٔ مرجع برگردد.

## پس از اقدام
- ثبت execution ID، input/output و count/read-back در انتهای SESSION_LOG.md.
- هم‌راستاسازی PROJECT_MASTER.md و NEXT_ACTION.md.
- هر تغییر workflow را جداگانه ثبت کن و بعد از آن نسخه/اتصالات/active state را دوباره بخوان.
- هیچ API key/token یا دادهٔ حساس را ثبت نکن.
