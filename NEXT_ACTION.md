# اقدام بعدی واحد

- تاریخ: 2026-10-11
- اولویت فوری: وضعیت execution 2170 را بخوان؛ query جدید نساز.

## اجرای در انتظار
- Product Indexer ID=HWl3w4iMas70Owsq، execution ID=2170.
- Query: «فیلتر روغن برای پژو 206»، domain=product، filters خالی.
- انتظار: Product_ID=1003 در top-3، ترجیحاً رتبهٔ اول.
- خواندن اول وضعیت execution به‌خاطر خطای transport ابزار ناموفق شد؛ نتیجهٔ بازیابی نامعلوم است. فقط همان ID را یک بار دیگر بخوان؛ اگر دوباره transport error بود، BLOCKED ثبت کن و از اجرای موازی خودداری کن.

## شواهد قبلی تثبیت‌شده
- Execution 2168: query برند کاسترول بدون filters، چهار شناسهٔ کاسترول را در رتبه‌های 1–4 آورد؛ recall@10=4/4, precision@10=4/10.
- Execution 2169: query روغن مناسب 206 بدون filters، چهار روغن 206 را در رتبه‌های 1–4 آورد؛ recall@10=4/4, precision@10=4/10.
- Execution 2167: direct Service Indexer search با فیلترهای exact دو variant خدمت 2002/10W40 و 2001/5W30 را برگرداند.

## بعد از حل execution 2170
- ثبت نتیجهٔ معنایی در SESSION_LOG و RETRIEVAL_BASELINE.
- سپس آزمون بدون filters برای «باتری برای پژو 206»، بعد 4 query معنایی خدمت و کامل‌بودن Service collection.
- workflow اصلی inactive/unpublished؛ TEMP caller nodes هنوز disabled و باقی مانده‌اند. هیچ index/upsert انجام نشود.
