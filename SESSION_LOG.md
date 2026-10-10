# گزارش نشست‌ها و تاریخچه تغییرات

این فایل append-only است: گزارش‌های قبلی را حذف یا بی‌صدا اصلاح نکنید. برای تصحیح، یادداشت جدید اضافه کنید. زمان‌ها بر اساس گزارش‌های نشست قبلی هستند؛ در صورت نامشخص بودن منطقه زمانی، حدس نزنید.

## 2026-10-10 — ثبت پرونده تحویل اولیه

### هدف
ساخت حافظه پایدار برای ادامه پروژه n8n CRM توسط دستیارهای مختلف، بدون انتقال دستی فایل در هر نشست.

### GitHub
- مخزن: https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory
- وضعیت تأییدشده از GitHub connector: repository موجود، private، default branch برابر `main`.
- مجوزهای برگشتی: admin=true، push=true، pull=true.
- تست واقعی نوشتن: ایجاد `README.md` با commit `ae0b0f470e4dc108bd4b4c7b1b9d8a18127fbd58` موفق بود.
- منابع: مستندات رسمی GitHub می‌گویند API محتوا می‌تواند فایل بسازد/به‌روزرسانی کند؛ برای به‌روزرسانی فایل موجود باید SHA فعلی فایل ارسال شود. https://docs.github.com/en/rest/repos/contents

### وضعیت n8n گزارش‌شده در نشست قبلی؛ نیازمند بازخوانی زنده
- Base URL: `https://desktop-60tp8ff.tail10f800.ts.net`
- `Product Lookup`, ID `Sos2bwKzNFh1Bnoq`: آخرین snapshot گزارش‌شده inactive بود؛ مسیر:
  `When Executed by Another Workflow → Prepare Product Search → HTTP Product Search Gateway → Parse Product Results`.
  تناقض: nodeCount=3 گزارش شده بود اما چهار نام نود ذکر شد. تاریخچه قدیمی‌تر Agent + Qdrant tool را ثبت کرده بود.
- `Product Indexer`, ID `HWl3w4iMas70Owsq`: آخرین snapshot گزارش‌شده active بود؛ مسیر عمومی index/search محصول و خدمت در کد دیده شده بود. اتصال واقعی Google Sheets به مسیر index باید دوباره بررسی شود.
- `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`: اجرای مستقیم با ابزار قبلی رد شده بود چون trigger workflow جزو triggerهای پشتیبانی‌شده نبود؛ این خطا به‌تنهایی خرابی workflow را اثبات نمی‌کند.

### تست‌های قبلی Qdrant/Indexer — گزارش نشست قبل
- Execution 1734: Product_ID 1004، Price=999999، Brand=کاسترول، Car=پژو 206؛ upsert و read-back گزارش‌شده موفق.
- Execution 1735: Product_ID 1005، Price=1250000، Brand=کاسترول، Car=پژو 206؛ upsert و read-back گزارش‌شده موفق.
- Execution 1736: Product_ID 1008، Price=980000، Brand=کاسترول، Car=پژو 207؛ upsert و read-back گزارش‌شده موفق.
- Execution 1737: collection Qdrant در آن زمان green، points_count=6، vector size=3072، distance=Cosine.
- این نتایج تست‌های قبلی‌اند؛ تعداد نقاط و وضعیت فعلی باید دوباره خوانده شوند. این تست‌ها ثابت نمی‌کنند تغییر Google Sheets به‌تنهایی Qdrant را sync می‌کند.

### Execution 1738 — تست شکست‌خورده Product Lookup
ورودی نمونه:
```json
{
  "user_id": "test",
  "query": "محصولات برند کاسترول",
  "lookup_type": "product_search",
  "filters": {"brand": "کاسترول"}
}
```
نتیجه گزارش‌شده:
- خطای `ExpressionExtensionError: invalid syntax` در `options.searchFilterJson`.
- Agent پس از دو iteration با `Max iterations (2) reached` شکست خورد.
- نتیجه: ناموفق؛ جست‌وجوی keyword تأیید نشده.
- در همان نشست تغییر موقت expression و تلاش rollback و حذف نودهای موقت انجام شده بود؛ rollback کامل روی topology فعلی تأیید نشده است. وضعیت زنده را پیش از هرگونه تغییر بخوان.

### قدم بعدی
فقط وضعیت زنده Product Lookup را تثبیت کن؛ topology، connections، active state، updatedAt و executionهای اخیر را ثبت کن. تا حل اختلاف، هیچ prompt یا پارامتری را تغییر نده.
