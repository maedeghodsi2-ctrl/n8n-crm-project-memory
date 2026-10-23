# QA-005 — DATA-010 قرارداد کانونیکال: آزمون ایزولهٔ مرجع (2026-10-23)

**وضعیت:** `PASS_SCOPED_N8N_SYNTHETIC_CONTRACT_HARNESS` — آزمون واقعی در یک workflow مستقلِ بدون I/O؛ نه Adapter runtime و نه یکپارچه‌سازی عملیاتی.

## نتیجهٔ اجرا

- **T-397 — Execution 3249: success**
- **21/21 سناریو PASS؛ 56/56 assertion PASS؛ 0 خطا**
- Workflow: `CRM — QA-005 DATA-010 Contract Reference Model (Synthetic, No I/O)`
- Workflow ID: `HK5B0zKQJ6E24DqP`؛ versionId: `da651a0a-5a31-4c5e-a12e-0a87ec8e399b`
- زمان اجرا: `2026-10-23T12:22:15.395Z` تا `2026-10-23T12:22:16.061Z` (UTC)
- Read-back بعد از اجرا: `active=false`، `activeVersionId=null`، دو node، همان versionId؛ هیچ node خارجی یا credentialی ندارد.
- کد ذخیره‌شدهٔ دقیق نود آزمون: [qa_005_n8n_harness_code_execution3249.js](../tests/qa_005_n8n_harness_code_execution3249.js)
- اجرای ساخت‌یافته: [گزارش JSON](../backups/qa_005_contract_reference_model_result_2026-10-23.json)
- workflow در n8n: https://desktop-60tp8ff.tail10f800.ts.net/workflow/HK5B0zKQJ6E24DqP

## پوشش

| گروه | سناریوها | کنترل |
|---|---|---|
| هویت و جداسازی | 01–05 | نگاشت مرکب کسب‌وکار/کانال/حساب/Platform_User_ID؛ Customer_ID جدا؛ رد scope مفقود/مبهم؛ عدم ادغام شناسهٔ یکسان میان کسب‌وکارها |
| هدر تکراری | 06 | name-only mapping برای هدر تکراری block می‌شود؛ موقعیت صریح در fixture مرجع قابل تشخیص است |
| history و inbound | 07–08، 19 | پیام فعلی به Recent_Turns نشت نمی‌کند؛ پنج تبادل واقعی و مرتب؛ حذف تبادل ناقص |
| retrieval و delivery | 09–11 | valid-empty جدا از source-error؛ legacy `sent` بدون receipt برابر confirmed نیست؛ کنترل مثبت receipt |
| fact و provenance | 12–13، 15–16 | Fact/Insight/نیاز استنباطی تفکیک؛ preference بدون منبع unknown؛ snapshot خرید/خدمت غیر authoritative؛ stale با هشدار |
| نوع داده و envelope | 14، 17–18 | missing/null/empty/0/false/unknown؛ JSON بر اساس نوع قراردادی فیلد؛ context در reject/block برابر null |
| projection و بودجه | 20–21 | کاراکتر به‌جای token گزارش نمی‌شود؛ شناسه‌ها و current inbound در قرارداد projection جدا می‌مانند |

## محدودیت شواهد

این workflow فقط **مدل مرجع قراردادی** را در حافظه اجرا کرد. PASS آن رفتار همین منطق در نود فعلی Build Customer Context، Adapter عملیاتی، Google Sheets duplicate-header serialization، caller واقعی یا gateway retrieval را اثبات نمی‌کند. تست هیچ شیت/CRM/Qdrant/HTTP/caller/sender/Product Indexer را نخواند یا اجرا نکرد.

بازها:
1. معنا و مقدار درست 9 گروه هدر تکراری Customer_State؛ در نبود شواهد فیزیکی موقعیت، mapping همچنان BLOCKED است.
2. crosswalk قطعی DATA-008/DATA-006 و مالکیت/تازگی source در DATA-002/DATA-007.
3. قرارداد نهایی کامل‌بودن تبادل قبلی وقتی متن پاسخ هست ولی تأیید تحویل وجود ندارد؛ fixture این آزمون پرچم synthetic `exchange_complete` دارد.
4. سقف واقعی token/latency؛ هنوز هدف عددی مصوب نیست و این آزمون token provider را اندازه نمی‌گیرد.
5. تست رفتار parent/caller برای product/service نیازمند mock child resultهای success/empty/error/transport در یک harness مستقل دیگر است.

## تصمیم اجرایی

QA-005 در محدودهٔ **synthetic contract harness** PASS_SCOPED شد؛ این مورد را به adapter/integration PASS تعمیم نده. DATA-008 همچنان blocker نگاشت فیزیکی است. گام بعدی: parent/caller stub harness بدون gateway خارجی، سپس candidate projection adapter با schema صریح و synthetic inputs. bale_crm 2 اصلی inactive/unpublished می‌ماند.

هیچ node/workflow اصلی، Sheet، داده، endpoint، Qdrant، Product Indexer یا مسیر ارسال تغییر نکرده است.
