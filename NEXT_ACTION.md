# اقدام بعدی واحد

- updated_on: 2026-10-10
- ساعت ثبت دقیق: در این نوبت تأیید نشده است.
- هدف: تست و تثبیت کیفیت جست‌وجوی معنایی بدون فیلتر در Qdrant، با حفظ index parity تأییدشده.

## اقدام جاری: یک benchmark semantic بدون فیلتر
- شواهد ثابت: Service source/index parity پاس شده؛ 50 ردیف Services و 50 point با IDs 2001–2050، بدون missing/extra/duplicate و بدون اختلاف 10 فیلد retrieval (Execution 2102). تکرار نشود مگر داده یا index تغییر کند.
- Product parity: IDs 1001–1020 و query برند کاسترول در گزارش قبلی پاس شده؛ تکرار نشود مگر شاهد drift وجود داشته باشد.
- تست بعدی: یک query طبیعی فارسی بدون فیلتر برای محصول یا خدمت؛ ثبت دقیق query، domain/collection، top-k، count، IDs و ارتباط هر نتیجه با درخواست. فقط read-only search؛ هیچ upsert یا تغییر شیت انجام نشود.
- معیار تشخیص: اگر رکورد مرتبط در top-k نیاید ولی با exact ID/filter وجود داشته باشد، مسئله ranking/query representation است نه index coverage. اگر با ID هم پیدا نشود، دوباره بررسی index parity همان رکورد.
- بعد از تست اول، یک فرضیه و یک تغییر در هر بار؛ سپس ماتریس محدود exact/multi-constraint/fallback را ادامه بده.
- بعد از retrieval، ممیزی ورودی AI nodeها و مصرف توکن؛ دادهٔ مفید حذف نشود.
- پس از رسیدن به معیارهای نسخهٔ پایه، snapshot قابل‌بازیابی از workflow draft و قراردادهای config تهیه شود. Answer Agent و outbound فعلاً ممنوع.
