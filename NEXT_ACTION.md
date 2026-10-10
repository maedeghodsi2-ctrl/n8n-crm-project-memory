# اقدام بعدی واحد

- updated_on: 2026-10-10
- ساعت ثبت دقیق: در این نوبت تأیید نشده است.
- هدف: آغاز نسخهٔ پایهٔ قابل‌اتکای Retrieval با بررسی کامل parity بین Service source و Service Qdrant، بدون تغییر داده.

## اقدام جاری: فقط تشخیص اختلاف Service source ↔ Qdrant
- Workflow اصلی: bale_crm 2 (5JoiNHqrA5YFLnYS)؛ Product Indexer (HWl3w4iMas70Owsq)؛ Service Indexer: پیش از اجرا ID و schema زنده را پیدا کن.
- ورودی: فهرست Service_ID و فیلدهای retrieval از منبع زنده و Qdrant.
- انتظار: هر رکورد منبع برای Service_ID یکتا در index وجود داشته باشد و فیلدهای نام، دسته، خودرو، مشخصات، قیمت، مدت و موجودی مطابق باشند.
- معیار قبولی: گزارش IDهای missing/extra/duplicate و فیلدهای stale/mismatch؛ هیچ write انجام نشود تا اختلاف مشخص و اصلاح هدفمند برنامه‌ریزی شود.
- محصول: parity قبلی برای IDs 1001–1020 و query برند کاسترول ثبت شده؛ تکرار نشود مگر شاهد تغییر/ناسازگاری جدید.
- پس از parity: تست Retrieval کوچک و معیارمند برای exact filters، semantic paraphrase بدون filter، multi-constraint query و no-exact-match/fallback؛ هر تست با query/filters/collection/top-k/count/IDs ثبت شود.
- پس از retrieval: ممیزی ورودی هر AI node و اندازهٔ context/token قبل از کم‌کردن اطلاعات؛ ورودی‌های مفید برای کیفیت حذف نشوند.
- CRM Lookup: تست تاریخچهٔ واقعی مشتری بعد از آماده‌شدن دادهٔ واقعی و مجاز انجام می‌شود؛ فعلاً فقط قرارداد و رفتار با fixture مشخص بررسی شود.
- Backup gate: پس از رسیدن به معیار قبولی نسخهٔ پایه، snapshot قابل‌بازیابی از workflow draft و config/contract تهیه شود؛ workflow همچنان unpublished بماند.

## معیار پایان نسخهٔ پایه
1. Source/index parity برای Product و Service گزارش و اختلاف‌های قابل‌رفع اصلاح شده باشند.
2. Exact filters و semantic/fallback در ماتریس محدود هر دو دامنه پاس شوند؛ candidateهای دقیق از related/alternative جدا و قابل‌ردیابی باشند.
3. هیچ candidate صرفاً به دلیل شباهت معنایی به‌عنوان exact معرفی نشود؛ اگر شواهد کافی نیست، ابهام در metadata خروجی حفظ شود.
4. قراردادهای عمومی از Business Config استفاده کنند و به نام خودرو/محصول خاص وابسته نباشند.
5. Context هر AI node حداقل‌گرایانه اما کافی باشد و rate-limit از retrieval error جدا ثبت شود.
6. بکاپ قبل از فاز Answer System تهیه و read-back/قابلیت بازیابی آن تأیید شود.

## محدودیت‌ها
- هیچ Answer Agent/aggregation نهایی/outbound ساخته نشود.
- PASSهای ثبت‌شده را تکرار نکن مگر شاهد مشخصی از drift/ناسازگاری وجود داشته باشد.
- در هر گام یک فرضیه و یک تست؛ قبل از اصلاح index، اختلاف source/index باید ثابت شود.
