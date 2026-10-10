# قدم بعدی واحد

آخرین به‌روزرسانی: 2026-10-10

## وضعیت
مخزن GitHub خصوصی تأیید شده و دسترسی خواندن/نوشتن از طریق اتصال GitHub آزمایش شده است. فایل‌های handoff در حال ثبت هستند.

## قدم بعدی پروژه n8n
**فقط وضعیت زنده Product Lookup را تثبیت کن؛ هنوز هیچ تغییری در workflow نده.**

Workflow ID: `Sos2bwKzNFh1Bnoq`

1. جزئیات زنده workflow را بخوان: active، updatedAt، نسخه، همه نودها (نام و type) و connections.
2. executionهای اخیر را بخوان و topology فعلی را با گزارش قبلی مقایسه کن.
3. اختلاف ثبت‌شده: آخرین snapshot قبلی مسیر gateway را نشان می‌داد:
   `When Executed by Another Workflow → Prepare Product Search → HTTP Product Search Gateway → Parse Product Results`
   ولی `nodeCount=3` گزارش شده بود، در حالی که چهار نام نود ذکر شده بود. تاریخچه قدیمی‌تر Agent + Qdrant tool را نشان می‌دهد. این اختلاف هنوز حل نشده است.
4. خروجی واقعی را به `SESSION_LOG.md` اضافه کن و `PROJECT_MASTER.md` را فقط پس از تأیید وضعیت زنده اصلاح کن.

## معیار پایان این قدم
یک snapshot معتبر از workflow فعلی، connections و executionهای اخیر ثبت شده باشد و اختلاف topology روشن شود. تا آن زمان هیچ expression، prompt، node یا connection تغییر نکند.

## تست بعدی، فقط بعد از تکمیل قدم بالا
اگر topology فعلی gateway-based بود، endpoint مقصد `/webhook/product-search` و workflow دریافت‌کننده را شناسایی کن. سپس یک تست جست‌وجوی واقعی با ورودی مشخص انجام بده و خروجی تمام مراحل تا parse را با داده زنده Google Sheets مقایسه کن. تست keyword قبلی شکست خورده و نباید موفق تلقی شود.
