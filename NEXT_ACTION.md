# اقدام بعدی واحد

- تاریخ: 2026-10-11
- هدف: ادامهٔ benchmark معنایی Service بدون فیلتر.

## آخرین نتیجه
- Execution 2172، query «تعویض روغن موتور برای پژو 206»، no filters, limit=10.
- Service_ID 2001 (5W30) و 2002 (10W40) رتبه‌های اول و دوم بودند؛ recall@10=2/2. نتایج مشابه برای پژو 207/405 و سرویس‌های دیگر پایین‌تر دیده شدند.
- برداشت: target ranking PASS؛ exact car/service specificity بدون metadata filter PARTIAL.

## اقدام بعدی واحد
یک semantic search بدون filters با query «تعویض فیلتر روغن برای پژو 206» اجرا کن. انتظار ground truth: Service_ID=2006 در top-3. ترتیب کامل top-10 و رتبهٔ موارد نامرتبط را ثبت کن؛ prompt/embedding/topK را تغییر نده.

## بعد از آن
- یک query خدمت دیگر با ground truth (مثلاً تعویض روغن گیربکس برای پژو 206) را بسنج.
- بعد source rows و Service_IDهای شیت را با شناسه‌های Qdrant مقایسه کن.
- سپس token/context audit.
- CRM واقعی و technical_specs خارج از فاز فعلی هستند؛ workflow اصلی inactive/unpublished است و TEMP caller test nodes disabled باقی می‌مانند.
