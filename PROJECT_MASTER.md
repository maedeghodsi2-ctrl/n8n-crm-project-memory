# مرجع اصلی پروژه n8n CRM

آخرین جمع‌بندی مستند: 2026-10-10. این سند مرجع جمع‌بندی است، نه جایگزین خواندن وضعیت زنده n8n.

## هدف
ساخت اتوماسیون CRM مبتنی بر n8n برای دریافت پیام‌های Bale، نگه‌داری حافظه مشتری، تحلیل درخواست، جست‌وجوی محصولات/خدمات از داده‌های داخلی و پاسخ‌گویی. Google Sheets منبع داده کسب‌وکار است؛ Qdrant برای جست‌وجو/ذخیره بردارها استفاده می‌شود.

مسیر باید generic باشد و نباید به یک محصول یا خودرو محدود شود. برای پاسخ‌های کسب‌وکاری از داده داخلی استفاده شود؛ وب یا دانش عمومی نباید جایگزین داده‌های موجود شود. برای درخواست ترکیبی، سیستم در مسیر توسعه باید بتواند نیازهای مستقل را به جست‌وجوهای ساختاریافته تبدیل کند، اما این رفتار تا زمان تست واقعی موفق، تأییدشده محسوب نمی‌شود.

## اتصال‌ها و workflowهای ثبت‌شده
- n8n base URL: `https://desktop-60tp8ff.tail10f800.ts.net`
- `Product Lookup`: ID `Sos2bwKzNFh1Bnoq`
- `Product Indexer`: ID `HWl3w4iMas70Owsq`
- `Service Lookup`: ID `gONgzHHGqdCHDDge`
- `Service Indexer`: ID `mEad1xwhDxR63Mmg`
- `bale_crm 2`: ID `5JoiNHqrA5YFLnYS`

## توپولوژی زنده تأییدشده — 2026-10-10

### Product Lookup
- active=false, updatedAt=`2026-10-10T05:05:10.131Z`, versionId=`c762aec1-ebad-48b6-b0c0-aa64c64f918f`.
- دقیقاً ۴ نود:
  `When Executed by Another Workflow → Prepare Product Search → HTTP Product Search Gateway → Parse Product Results`.
- Prepare ورودی JSON و output متنی JSON را می‌پذیرد، query خالی را رد می‌کند و filters/user_id/lookup_type را عبور می‌دهد.
- Gateway به endpoint `/webhook/product-search` درخواست POST می‌فرستد؛ Parse انتظار آرایه `products` دارد.
- اختلاف قبلی شمارش نودها حل شده؛ عدد ۳ نادرست بوده است.

### Product Lookup — تست جست‌وجوی برند
- Execution 1888: status=success؛ query «محصولات برند کاستروول»، filters.brand «کاسترول»؛ سه محصول برگشتند و Brand تمام آن‌ها «کاسترول» بود.
- Execution 1883 نیز با همین فیلتر برند سه محصول از همان برند برگرداند.
- این نتیجه تأیید می‌کند فیلتر برند در این ورودی و این اجرا کار می‌کند؛ به‌تنهایی اثبات جامع بودن همه فیلترهای محصول نیست.

### Service Lookup
- active=false, updatedAt=`2026-10-10T05:05:12.652Z`, versionId=`c5b4a1bb-b5e2-4f91-802e-ccadf2afb40d`.
- دقیقاً ۴ نود خطی:
  `When Executed by Another Workflow → Prepare Service Search → HTTP Service Search Gateway → Parse Service Results`.
- Prepare query غیرخالی و filters object را عبور می‌دهد؛ gateway POST به `/webhook/service-search` می‌فرستد و Parse انتظار آرایه `services` را دارد.
- Execution 1890 موفق بود اما filters خالی بودند؛ این اجرا correctness فیلتر ساختاریافته را تأیید نمی‌کند.

### Product Indexer
- active=true, updatedAt=`2026-10-10T05:05:07.618Z`, versionId=`6e21f88f-b552-4551-be1d-564690f55d81`.
- در `Default Data Loader1`، mode=search دامنه product/service را پشتیبانی می‌کند و `qdrant_filter.must` می‌سازد.
- برای service exact fields شامل Service_ID, Category, Car, Related_Product, Brand, Specification, Availability در payload زیر metadata هستند.
- `HTTP Qdrant Product Search` از collection انتخاب‌شده استفاده می‌کند و `filter:$json.qdrant_filter` را در body می‌فرستد.
- Execution 1903 با query خدمت و فیلترهای Category/Car/Related_Product/Specification یک نتیجه Service_ID=2002 برگشت داد که Car=پژو 206 و Specification=10W40 بود. این اجرا pinData دارد؛ پس اتصال واقعی embedding را اثبات نمی‌کند.

### Service Indexer
- active=false, updatedAt=`2026-10-10T05:03:30.411Z`.
- Execution 1901 status=success بود ولی دادهٔ embedding مشاهده‌شده نمونه کوتاه `[0.001,0.002,0.003]` است؛ به‌عنوان تأیید embedding واقعی Gemini محسوب نمی‌شود.
- Execution 1875 با خطای memory crash در `HTTP Gemini Service` شکست خورد.
- خطر امنیتی: کلید API در header نود HTTP Gemini به‌شکل مقدار مستقیم وجود دارد؛ secret در این مخزن درج نشده. کلید باید rotate شود و به credential امن منتقل شود.

## نتایج قبلی که همچنان فقط تاریخی‌اند
- Execution 1734: Product_ID 1004؛ Price=999999، Brand=کاسترول، Car=پژو 206؛ upsert و read-back گزارش‌شده موفق.
- Execution 1735: Product_ID 1005؛ Price=1250000، Brand=کاسترول، Car=پژو 206؛ upsert و read-back گزارش‌شده موفق.
- Execution 1736: Product_ID 1008؛ Price=980000، Brand=کاسترول، Car=پژو 207؛ upsert و read-back گزارش‌شده موفق.
- Execution 1737: Qdrant در آن زمان green، points_count=6، vector size=3072، distance=Cosine.
- Execution 1738: keyword search قدیمی از Agent/ابزار با خطای `ExpressionExtensionError: invalid syntax` در `options.searchFilterJson` شکست خورد. آن topology قدیمی Product Lookup فعلی نیست.

## اصول تفسیر
- upsert موفق، sync خودکار Google Sheets را ثابت نمی‌کند.
- status=success به‌تنهایی کیفیت داده را ثابت نمی‌کند.
- pinned/mock data تست واقعی سرویس بیرونی نیست.
- جست‌وجوی معنایی و فیلتر exact جدا هستند.
- از دانش عمومی برای جایگزینی داده داخلی استفاده نشود.

## قدم بعدی
به `NEXT_ACTION.md` مراجعه کن؛ تا قبل از تست فیلتر غیرخالی Service Search، هیچ تغییر معماری یا prompt انجام نشود.
