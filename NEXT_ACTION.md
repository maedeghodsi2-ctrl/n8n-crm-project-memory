# اقدام بعدی واحد

- تاریخ: 2026-10-11
- هدف: ادامهٔ benchmark معنایی Service بدون فیلتر.

## آخرین نتیجه
- Execution 2174، query «تعویض فیلتر روغن برای پژو 206»، no filters, limit=10.
- Service_ID=2006 رتبهٔ اول شد؛ recall@3=1/1. top-10 IDs: 2006, 2007, 2008, 2009, 2039, 2002, 2001, 2010, 2040, 2030.
- برداشت: target ranking PASS؛ exact car/service specificity بدون metadata filter PARTIAL چون خودروهای دیگر و خدمات مشابه نیز برگشتند.

## اقدام بعدی واحد
یک semantic search بدون filters با query «تعویض روغن گیربکس برای پژو 206» اجرا کن. انتظار ground truth: Service_ID=2030 در top-3. ترتیب کامل top-10 و رتبهٔ موارد نامرتبط را ثبت کن؛ prompt/embedding/topK را تغییر نده.

## بعد از آن
- source rows و Service_IDهای شیت خدمات را با شناسه‌های Qdrant مقایسه کن تا پوشش index خدمات مستقل از ranking ارزیابی شود.
- سپس token/context audit: ورودی هر Agent را در برابر وظیفه‌اش بررسی کن و فقط داده‌های زائد را حذف کن؛ داده‌ای که کیفیت تصمیم/خروجی را بهتر می‌کند حذف نشود.
- CRM واقعی و technical_specs خارج از فاز فعلی هستند؛ workflow اصلی inactive/unpublished است و TEMP caller test nodes disabled باقی می‌مانند.
