# مرجع اصلی پروژه n8n CRM

آخرین جمع‌بندی مستند: 2026-10-10. این سند مرجع جمع‌بندی است، نه جایگزین خواندن وضعیت زنده n8n.

## هدف
ساخت اتوماسیون CRM مبتنی بر n8n برای دریافت پیام‌های Bale، نگه‌داری حافظه مشتری، تحلیل درخواست، جست‌وجوی محصولات/خدمات از داده‌های داخلی و پاسخ‌گویی. Google Sheets منبع داده کسب‌وکار است؛ Qdrant برای جست‌وجو/ذخیره بردارها استفاده می‌شود.

مسیر باید generic باشد و نباید به یک محصول یا خودرو محدود شود. برای پاسخ‌های کسب‌وکاری از داده داخلی استفاده شود؛ وب یا دانش عمومی نباید جایگزین داده‌های موجود شود. برای درخواست ترکیبی، سیستم در مسیر توسعه باید بتواند نیازهای مستقل را به جست‌وجوهای ساختاریافته تبدیل کند، اما این رفتار تا زمان تست واقعی موفق، تأییدشده محسوب نمی‌شود.

## اتصال‌ها و workflowهای ثبت‌شده
- n8n base URL: `https://desktop-60tp8ff.tail10f800.ts.net`
- `Product Lookup`: ID `Sos2bwKzNFh1Bnoq`
- `Product Indexer`: ID `HWl3w4iMas70Owsq`
- `bale_crm 2`: ID `5JoiNHqrA5YFLnYS`

### Product Lookup — وضعیت نیازمند تأیید
آخرین snapshot گزارش‌شده: inactive؛ مسیر:
`When Executed by Another Workflow → Prepare Product Search → HTTP Product Search Gateway → Parse Product Results`

منطق گزارش‌شده:
- Prepare Product Search ورودی را از `$input.first().json` می‌خواند و در صورت نیاز `output` رشته‌ای را parse می‌کند؛ query خالی را رد می‌کند و فیلترها، user_id و lookup_type را عبور می‌دهد.
- HTTP Product Search Gateway یک POST به `https://desktop-60tp8ff.tail10f800.ts.net/webhook/product-search` می‌فرستد با mode=search و query/filters/user_id/lookup_type.
- Parse Product Results انتظار آرایه `products` را دارد.

**اختلاف باز:** گزارش nodeCount=3 بوده، ولی چهار نود ذکر شده‌اند. سابقه قدیمی‌تر مسیر Agent + Qdrant tool را نشان می‌دهد. تا خواندن مجدد، هیچ‌کدام را topology قطعی فعلی فرض نکن.

### Product Indexer — وضعیت نیازمند تأیید
آخرین snapshot گزارش‌شده active بود. نام نودهای دیده‌شده در گزارش قبلی شامل:
- `Default Data Loader1` — Code؛ تشخیص عملیات search/index و نگاشت domain محصول/خدمت
- `HTTP Gemini` — embedding از `gemini-embedding-001:embedContent`
- `Merge`
- `Product Operation Switch`
- `HTTP Qdrant Product Search`
- `Parse Product Search Results`
- `HTTP Qdrant1` — upsert
- `Webhook`, `Product Search Webhook`, `Service Search Webhook`
- `Get row(s) in sheet` در snapshot وجود داشت، ولی اتصال آن به مسیر فعال index اثبات نشده بود.
این فهرست snapshot تاریخی است؛ پیش از اقدام، نام‌ها، اتصالات و فعال بودن نودها را از وضعیت زنده بخوان.

### bale_crm 2
شناسه `5JoiNHqrA5YFLnYS`. اجرای مستقیم قبلی توسط ابزار رد شد چون trigger پشتیبانی‌شده‌ای برای اجرای مستقیم پیدا نشد. این موضوع به‌تنهایی خرابی کل workflow را ثابت نمی‌کند.

## نتایج تست قبلی
- Execution 1734: Product_ID 1004؛ Price=999999، Brand=کاسترول، Car=پژو 206؛ upsert و read-back گزارش‌شده موفق.
- Execution 1735: Product_ID 1005؛ Price=1250000، Brand=کاسترول، Car=پژو 206؛ upsert و read-back گزارش‌شده موفق.
- Execution 1736: Product_ID 1008؛ Price=980000، Brand=کاسترول، Car=پژو 207؛ upsert و read-back گزارش‌شده موفق.
- Execution 1737: Qdrant در آن زمان green، points_count=6، vector size=3072، distance=Cosine.
- Execution 1738: keyword search با فیلتر brand=کاسترول شکست خورد؛ `ExpressionExtensionError: invalid syntax` در `options.searchFilterJson` و سپس `Max iterations (2) reached`. این تست ناموفق است.

## نکات تفسیر
- upsert موفق، sync خودکار Google Sheets را ثابت نمی‌کند.
- status 200 به‌تنهایی کیفیت نتایج جست‌وجو را ثابت نمی‌کند.
- جست‌وجوی معنایی و فیلتر exact دو مفهوم جدا هستند.
- pinned/mock data تست واقعی سرویس‌های بیرونی نیست.
- خروجی خراب فارسی در یک ترمینال به‌تنهایی اثبات نمی‌کند متن در Qdrant خراب ذخیره شده؛ read-back مستقل لازم است.

## قدم بعدی
به `NEXT_ACTION.md` مراجعه کن. قدم اول فقط خواندن وضعیت زنده Product Lookup و حل اختلاف topology است؛ هیچ تغییری تا قبل از آن انجام نشود.
