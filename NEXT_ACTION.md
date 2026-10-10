# اقدام بعدی واحد

- updated_on: 2026-10-10
- ساعت ثبت دقیق: در این نوبت تأیید نشده است.
- هدف: مقایسهٔ کنترل‌شدهٔ semantic search با فیلترهای ساختاریافته، بعد از تأیید parity کامل Services.

## اقدام جاری: همان query با فیلتر exact
- baseline no-filter: Execution 2145، query «میخوام روغن موتور ماشین پژو دویست و شیش عوض کنم»، domain=service، collection=services، top-k=10، filters خالی. دو نتیجهٔ اول 2002 و 2001 برای پژو 206 درست بودند؛ خودروهای دیگر و خدمات نزدیک نیز در top-10 بودند. PARTIAL برای query چندشرطی بدون فیلتر.
- فقط متغیر تغییرکننده: filters از {} به {car:"پژو 206", category:"تعویض و سرویس"}. همان query ثابت بماند.
- معیار قبولی: نتایج فقط از پژو 206 و دستهٔ مشخص باشند؛ هیچ پژو 207/405/سمند یا خدمت نامرتبط برنگردد. ثبت count و IDs.
- بعد از آن، یک query paraphrase/غلط‌نویسی دیگر بدون فیلتر و سپس fallback/no-exact-match بررسی شود. هر بار یک تست.
- Service parity: Execution 2102، 50 ردیف و 50 point (2001–2050)، بدون missing/extra/duplicate و بدون اختلاف 10 فیلد؛ PASS و ثابت.
- Product parity: IDs 1001–1020 و query برند کاسترول قبلاً پاس شده؛ تکرار نشود مگر drift ثابت شود.
- پس از retrieval benchmark، ممیزی context/token هر AI node با ورودی لازم/اختیاری/نامرتبط و بررسی rate limit؛ اطلاعات مفید برای کیفیت حذف نشود.
- بعد از معیار پایان نسخهٔ پایه، backup قابل‌بازیابی workflow draft و قراردادها. Answer Agent و outbound ممنوع.
