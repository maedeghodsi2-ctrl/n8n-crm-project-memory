# اقدام بعدی واحد

- updated_on: 2026-10-10
- ساعت ثبت دقیق: در این نوبت تأیید نشده است.
- هدف: تشخیص اینکه آیا فیلتر دقیق‌تر موجود در قرارداد Service می‌تواند نتایج نامرتبط هم‌دسته را حذف کند.

## اقدام جاری: اضافه‌کردن یک فیلتر دقیق
- Query ثابت: «میخوام روغن موتور ماشین پژو دویست و شیش عوض کنم»؛ domain=service؛ collection=services؛ top-k=10.
- Execution 2145، بدون فیلتر: top-10 شامل دو خدمت درست اول و نتایج خودروهای دیگر/خدمات نزدیک بود.
- Execution 2146، car=پژو 206 و category=تعویض و سرویس: 8 مورد برگشت؛ خودروهای دیگر حذف شدند اما خدماتی مثل فیلتر روغن و روغن گیربکس باقی ماندند.
- فقط تغییر بعدی: اضافه‌کردن related_product="روغن موتور" به همان filters؛ query و بقیهٔ فیلترها ثابت بمانند.
- معیار قبولی: فقط Service_ID=2001 و 2002 (تعویض روغن موتور برای پژو 206، دو specification متفاوت) برگردند؛ count=2.
- اگر این تست پاس شد: بررسی کنیم آیا Agent 2: Service Query Builder فیلد related_product را طبق Business Config و task استخراج می‌کند یا این قرارداد در مسیر caller گم می‌شود. تا آن موقع هیچ prompt یا node را تغییر نده.
- Service parity: Execution 2102، 50/50 IDها و 10 فیلد مطابق؛ PASS.
- Product parity: IDs 1001–1020 و query برند کاسترول قبلاً پاس شده؛ تکرار نشود مگر drift ثابت شود.
- پس از این benchmarkها: بررسی semantic paraphrase/typo و fallback/no-exact-match، سپس ممیزی ورودی AI nodeها و context/token budget. اطلاعات مفید حذف نشود.
- Backup: پس از معیارهای پایان نسخهٔ پایه، snapshot قابل‌بازیابی از workflow draft و قراردادها تهیه شود. Answer Agent و outbound ممنوع.
