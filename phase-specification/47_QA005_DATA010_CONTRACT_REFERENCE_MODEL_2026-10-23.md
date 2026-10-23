# QA-005 — DATA-010 قرارداد کانونیکال: آزمون ایزولهٔ مرجع (2026-10-23)

**وضعیت:** `PASS_SCOPED_LOCAL_SYNTHETIC_CONTRACT_QA` — فقط مدل مرجع قرارداد؛ نه Adapter runtime و نه یکپارچه‌سازی n8n.

## نتیجهٔ اجرا

- **21/21 سناریو PASS**
- **56/56 assertion PASS**
- خطا: 0
- اجرای شبکه، Google Sheets، CRM، Qdrant، HTTP، caller/sender یا Product Indexer: **هیچ‌کدام انجام نشد**
- نسخهٔ قرارداد آزموده‌شده: `crm.customer-context/1.0.0`
- Runner مرجع: [qa_005_contract_reference_model.py](../tests/qa_005_contract_reference_model.py)
- گزارش ساخت‌یافته: [qa_005_contract_reference_model_result_2026-10-23.json](../backups/qa_005_contract_reference_model_result_2026-10-23.json)

## پوشش

| گروه | سناریوها | شرط اصلی |
|---|---|---|
| هویت و جداسازی | 01–05 | نگاشت مرکب کسب‌وکار/کانال/حساب/Platform_User_ID؛ شناسهٔ مشتری canonical جدا؛ نبود/ابهام باعث reject و context=null؛ برخورد شناسه بین دو کسب‌وکار به اختلاط منجر نمی‌شود |
| هدر تکراری | 06 | نگاشت صرفاً بر اساس نام تکراری Block شود؛ موقعیت فقط وقتی مجاز است که صریحاً در قرارداد تأیید شده باشد |
| سابقه و پیام فعلی | 07–08، 19 | پیام فعلی خارج از Recent_Turns؛ سقف پایه پنج تبادل واقعی؛ رکورد ناقص حذف شود؛ سابقهٔ ساختگی ایجاد نشود |
| نتیجهٔ retrieval و lifecycle | 09–11 | valid-empty از source-error جدا؛ literal قدیمی `sent` بدون receipt، تحویل تأییدشده نیست؛ کنترل مثبت برای receipt موجود |
| fact و provenance | 12–13، 15–16 | Facts از Insights و نیاز استنباطی جدا؛ ترجیح بدون منبع `unknown`؛ snapshot خرید/خدمت غیر authoritative؛ تازگی `stale` صریح |
| نوع داده و ایمنی envelope | 14، 17–18 | missing/null/empty/0/false/unknown تفکیک؛ نوع JSON از قرارداد صریح فیلد می‌آید نه جست‌وجوی کلمهٔ JSON در نام ستون؛ خروجی reject/block فاقد context قابل مصرف |
| context و projection | 20–21 | شمار کاراکتر به‌جای token گزارش نمی‌شود؛ سقف عددی token هنوز OPEN؛ شناسه‌ها و پیام ورودی در projection حفظ می‌شوند |

## محدودیت شواهد

این یک **reference-model conformance check** با دادهٔ ساختگی است. قبولی آن نشان می‌دهد معیارهای فوق در مدل مرجع قابل بیان و آزمودن‌اند؛ به معنی اجرای همین منطق در adapter عملیاتی یا تأیید رفتار n8n نیست. هیچ دسترسی به شیت یا دادهٔ مشتری وجود نداشت.

موارد باز:
1. معنای واقعی 9 گروه header تکراری در `Customer_State`؛ تا روشن‌شدن قرارداد فیزیکی، حذف/rename و map-by-name ممنوع.
2. crosswalk فیزیکی DATA-008 / DATA-006 و مرجع حقیقت/تازگی DATA-002 / DATA-007.
3. قرارداد نهایی اینکه تبادل دارای پاسخ متنی ولی delivery نامعلوم چه زمانی «تبادل کامل» حساب می‌شود؛ suite از پرچم مصنوعی `exchange_complete` استفاده می‌کند.
4. سقف واقعی prompt/completion/total tokens و latency؛ هنوز عدد مصوبی وجود ندارد و این آزمون token provider را اندازه‌گیری نکرده است.
5. parent-level Product/Service success/empty/error/transport tests نیازمند stub جداگانه‌اند؛ هیچ gateway زنده فراخوانی نشده است.

## نتیجهٔ اجرایی

QA-005 در سطح **قرارداد مرجع مصنوعی** PASS_SCOPED شد. DATA-008 همچنان blocker نگاشت فیزیکی است. گام بعدی امن: یک crosswalk معنایی برای موقعیت‌های تکراری و نوع هر یک از 24 مقدار متنی کاندید JSON تعریف شود، فقط در حد گزارش/شواهد موجود؛ اگر موقعیت/مصرف‌کننده قابل اثبات نیست، آن فیلد BLOCKED بماند. پس از آن، مسیرهای parent/caller با stub بدون I/O و projection adapter واقعی در کپی ایزوله سنجیده شوند.

هیچ workflow، node، شیت، source data، Qdrant یا مسیر ارسال تغییر نکرده است.
