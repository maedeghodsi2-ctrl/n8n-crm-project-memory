# اقدام بعدی واحد

- updated_on: 2026-10-10
- ساعت ثبت دقیق: در این نوبت تأیید نشده است.
- هدف: ممیزی context/token با شواهد موجود و رفع ورودی‌های زائد بدون حذف دادهٔ مفید برای کیفیت.

## اقدام جاری: Request Validator و Planner context audit
- Live workflow: bale_crm 2، ID 5JoiNHqrA5YFLnYS، versionId 45924b33-7b61-4363-a140-6a777c90671e، updatedAt 2026-10-10T20:03:18.684Z، active=false، activeVersionId=null، 47 nodes.
- Edit Fields پس از rollback read-back شد: User_ID=100001، User_Message=«باتری برای پژو 206 می‌خوام»، User_Profile=gholi.
- Caller test از ابزار BLOCKED شد چون workflow trigger node ندارد؛ workflow تغییر ساختاری ندادیم. هیچ trigger موقت اضافه نکن مگر بعداً صریحاً برنامه‌ریزی شود.
- بررسی بعدی: Request Validator prompt/input و اجرای ناموفق 2070، سپس Planner Agent prompt/input. مشخص کن context چه فیلدهایی دارد و کدام واقعاً برای نقش آن نود لازم است.
- معیار: فهرست input fields لازم/شرطی/زائد با شواهد؛ ابتدا فقط یک نود را بهینه کن، سپس اگر امکان اجرای کنترل‌شده بود همان مسیر را تست کن. دادهٔ مفید حذف نشود؛ TPM failure از retrieval failure جدا بماند.
- Retrieval شواهد ثابت: Service parity Execution 2102 PASS؛ no-filter Execution 2145 PARTIAL؛ car+category Execution 2146 PARTIAL؛ car+category+related_product Execution 2147 PASS با IDs 2002 و 2001.
- Product parity IDs 1001–1020 و query برند کاسترول قبلاً PASS است؛ تکرار نشود مگر drift ثابت شود.
- پس از Retrieval و context criteria، backup قابل‌بازیابی از workflow draft و قراردادها تهیه شود. Answer Agent و outbound ممنوع.
