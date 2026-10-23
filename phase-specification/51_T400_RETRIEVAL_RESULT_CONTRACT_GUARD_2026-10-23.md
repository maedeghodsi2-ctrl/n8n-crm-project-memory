# T-400 — قرارداد candidate برای نرمال‌سازی نتیجهٔ retrieval (2026-10-23)

**وضعیت:** `PASS_SCOPED_N8N_RETRIEVAL_CONTRACT_GUARD` — اجرای واقعی کاندید بدون I/O با fixtureهای ساختگی؛ نه رفتار parent/caller واقعی.

## نتیجهٔ اجرا
- **Execution 3254 — success**
- **18/18 سناریو PASS؛ 42/42 assertion PASS؛ 0 شکست**
- Workflow: [CRM — Retrieval Result Contract Guard (Synthetic, No I/O)](https://desktop-60tp8ff.tail10f800.ts.net/workflow/Y0ffcRswvLINF7mL)
- ID: `Y0ffcRswvLINF7mL`؛ versionId: `3ca8fe62-65be-48f1-b4ce-14d7ecddce1f`
- Read-back بعد از اجرا: `active=false`، `activeVersionId=null`، دو node (Manual Trigger + Code)، بدون external I/O و credentials.
- کد دقیق: [tests/retrieval_result_contract_guard_t400.js](../tests/retrieval_result_contract_guard_t400.js)
- گزارش: [backups/retrieval_result_contract_guard_execution3254_2026-10-23.json](../backups/retrieval_result_contract_guard_execution3254_2026-10-23.json)

## دو شکاف T-398 و وضعیت آن‌ها

| شکاف قبلی | قرارداد کاندید در T-400 | نتیجه |
|---|---|---|
| خطای application و شکست transport هر دو به `error` تبدیل می‌شدند | وضعیت‌های مستقل `application_error` و `transport_error`؛ خطای انتقال کد پایدار `LOOKUP_TRANSPORT_FAILURE` می‌گیرد | PASS در مدل مرجع |
| `count=0` بدون آرایهٔ لازم به‌عنوان `empty` شناخته می‌شد | فقط `products:[]` یا `services:[]` با نوع آرایه معتبر است؛ نبود آرایه `missing_result` و نوع اشتباه `invalid_result_schema` می‌شود | PASS در مدل مرجع |

موارد تکمیلی: خطا بر payload هم‌زمان تقدم دارد؛ آرایهٔ دامنهٔ اشتباه به‌عنوان نتیجه قبول نمی‌شود؛ duplicate rows با شناسهٔ پایدار حذف و هشدار ثبت می‌شود؛ count اعلامی بر آرایهٔ معتبر غلبه نمی‌کند و اختلاف آن قابل مشاهده است؛ domain ناشناخته رد می‌شود.

## مرز شواهد و گام بعدی
این harness تابع نرمال‌سازی پیشنهادی را با خروجی مصنوعی آزمایش می‌کند. نه Knowledge Builder فعلی تغییر کرده و نه parent واقعی یا Execute Workflow boundary اجرا شده است. اجرای جداگانهٔ parent/child stub به‌دلیل safety check ابزار مسدود شد؛ آن را دوباره اجرا نمی‌کنیم یا دور نمی‌زنیم. پس انتقال این قرارداد به کاندید parent باید به‌صورت بازبینی/پیاده‌سازی مجزا انجام شود و تست مرز caller همچنان NOT TESTED بماند.

هیچ Product/Service child اصلی، HTTP gateway، caller واقعی، Sheet، CRM، Qdrant، sender یا Product Indexer اجرا/تغییر نکرد.
