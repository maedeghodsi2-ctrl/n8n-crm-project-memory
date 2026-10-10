# اقدام بعدی واحد

- updated_on: 2026-10-10
- ساعت ثبت دقیق: در این نوبت تأیید نشده است.
- هدف: بررسی اینکه Service Query Builder در مسیر اصلی می‌تواند فیلتر related_product را از task/config استخراج کند؛ gateway exact filters پاس شده است.

## اقدام جاری: ممیزی قرارداد فیلتر Service در caller
- Execution 2147: همان query با filters car=پژو 206، category=تعویض و سرویس، related_product=روغن موتور فقط IDs 2002 و 2001 را برگرداند؛ PASS.
- Execution 2146: car+category تعداد 8 نتیجه می‌داد و خدمات هم‌دستهٔ نامرتبط باقی می‌ماندند.
- Execution 2145: بدون فیلتر، دو نتیجهٔ درست اول بودند اما سایر خودروها و خدمات نزدیک هم در top-10 دیده شدند.
- اقدام: Business Config مربوط به service و prompt/output نود Agent 2: Service Query Builder را بخوان؛ بررسی کن related_product در filter_fields / optional_filter_fields هست یا نه و آیا Query Builder آن را از پیام به فیلتر تبدیل می‌کند. فعلاً هیچ تغییر نده.
- Service source/index parity: Execution 2102، 50/50 IDs و 10 فیلد مطابق؛ PASS.
- Product parity: IDs 1001–1020 و query برند کاسترول قبلاً پاس شده؛ ثابت بماند.
- بعد از این ممیزی، فقط یک تغییر در قرارداد/Builder و یک تست مستقیم caller. سپس ادامهٔ semantic paraphrase و fallback.
- پس از Retrieval، ممیزی ورودی AI nodeها و token/context budget؛ دادهٔ مفید برای کیفیت حذف نشود. در پایان نسخهٔ پایه، backup قابل‌بازیابی تهیه شود. Answer Agent و outbound ممنوع.
