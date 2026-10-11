# اقدام بعدی واحد

- تاریخ: 2026-10-11
- هدف: ادامهٔ benchmark معنایی Product.

## آخرین نتیجه: Execution 2170
- Query «فیلتر روغن برای پژو 206»، filters خالی، limit=10؛ Product_ID=1003 رتبهٔ اول شد (PASS برای رتبهٔ هدف).
- خروجی پایین‌تر شامل فیلترهای خودروهای 207/405 و چند کالای دیگر هم بود؛ semantic retrieval بدون فیلتر همچنان دقیقاً معادل query تجاری با شروط قطعی نیست.
- خواندن خروجی دو بار transport error داشت؛ با همان execution ID و فقط نود نهایی موفق شد. اجرای تکراری ساخته نشد.

## اقدام بعدی واحد
یک تست semantic بدون filters با query «باتری برای پژو 206» اجرا کن. انتظار ground truth: Product_ID=1016 در top-3، ترجیحاً رتبهٔ اول. خروجی کامل top-10 و rank هدف را ثبت کن. prompt/embedding/topK را تغییر نده.

## بعد از آن
- 4 query اولیهٔ Product را جمع‌بندی کن.
- benchmark معنایی Service با queryهای نماینده انجام بده.
- تعداد ردیف‌ها/Service_IDها در منبع و Qdrant را مقایسه کن.
- audit مصرف توکن و ورودی context نودهای مدل را انجام بده.
- CRM واقعی و technical_specs خارج از این فاز هستند. Workflow غیرفعال و منتشرنشده می‌ماند؛ TEMP caller test nodes disabled هستند.
