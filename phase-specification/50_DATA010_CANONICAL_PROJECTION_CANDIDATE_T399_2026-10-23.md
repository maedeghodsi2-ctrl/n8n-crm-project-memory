# T-399 — کاندید projection از CRM تخت به DATA-010 canonical context (2026-10-23)

**وضعیت:** `PASS_SCOPED_N8N_SYNTHETIC_PROJECTION_QA` — مدل candidate با fixtureهای مصنوعی در n8n اجرا شد؛ نه نگاشت فیزیکی و نه integration عملیاتی.

## نتیجهٔ نهایی پذیرفته‌شده
- **Execution 3253 — success**
- **22/22 سناریو PASS؛ 62/62 assertion PASS؛ 0 شکست**
- Workflow مستقل: [CRM — DATA-010 Canonical Context Projection Candidate (Synthetic, No I/O)](https://desktop-60tp8ff.tail10f800.ts.net/workflow/Ih1qai9ZELfQUAVl)
- Workflow ID: `Ih1qai9ZELfQUAVl`؛ versionId: `d5ae1e37-afe6-40b8-b7a9-d5726835d0a2`
- Read-back بعد از اجرا: active=false، activeVersionId=null، فقط Manual Trigger و Code؛ بدون credential و بدون node خارجی/I/O.
- کد دقیق: [tests/qa_data010_canonical_projection_candidate_t399.js](../tests/qa_data010_canonical_projection_candidate_t399.js)
- گزارش ساخت‌یافته: [backups/qa_data010_canonical_projection_candidate_execution3253_2026-10-23.json](../backups/qa_data010_canonical_projection_candidate_execution3253_2026-10-23.json)

## چه چیزی پوشش داده شد؟
- envelope نسخه‌دار `crm.customer-context/1.0.0` و projection جداگانه برای ورودی‌های فعلی `Build Customer Context`;
- الزام Business_ID و نگاشت صریح Business/Channel/Account/Platform_User_ID به Customer_ID؛ عدم alias کردن Customer_ID با User_ID؛ رد نگاشت مفقود/مبهم؛
- جداسازی دو کسب‌وکار با Platform_User_ID یکسان و رد ردیف‌هایی که با Customer_ID نگاشت‌شده تعارض دارند؛
- رد مجموعهٔ source که به‌صورت مختلط Business_IDدار و بدون Business_ID است؛
- حفظ Current_Inbound جدا از Recent_Turns، حذف تکرار بر پایهٔ هر یک از Turn_ID یا Inbound_Message_ID، و نگه‌داشتن حداکثر پنج تبادل قبلی؛
- تبادل اخیر فقط با پیام مشتری، پاسخ و receipt مصنوعی تأییدشده وارد پنجره می‌شود؛ متن قدیمی `Response_Status=sent` بدون receipt، Delivery_Status را confirmed نمی‌کند؛
- Facts از Customer_Insights جدا، provenance ترجیح نامعلوم، snapshotهای خرید/خدمت `authoritative=false`؛
- نگه‌داشتن stateهای missing/null/empty/sentinel/zero/false و خطای parse JSON در provenance/warning؛ متن عادی طبق قرارداد text پذیرفته می‌شود؛
- برای source kind برابر Customer_State، وجود duplicate header حل‌نشده باعث BLOCKED و context=null می‌شود؛ هیچ ستون فیزیکی به‌صورت حدسی انتخاب نمی‌شود.

## محدودیت‌ها و تصمیم فنی
این آزمون mapping را **روی fixtureهای مصنوعی** بررسی می‌کند و هیچ‌یک از شیت‌های `CRM_Final` یا `Customer_State` را نخوانده است. Identity map عملیاتی هنوز منبع فیزیکی approved ندارد؛ تأیید single-business source در اینجا فقط پارامتر مصنوعی است؛ semantics رسید تحویل در منبع قدیمی هم اثبات نشده. بنابراین این PASS به معنی اتصال امن به Google Sheets، pass شدن node فعلی یا تأیید production نیست.

تاریخچهٔ توسعه نیز حفظ می‌شود: یک اجرای اولیه قبل از اصلاح سه assertion را fail کرد و یک تلاش بعدی قبل از آزمون نهایی با خطای کد متوقف شد. هیچ‌کدام PASS شمرده نشده‌اند؛ فقط اجرای نهایی 3253 پس از اصلاح و read-back پذیرفته است.

## گام بعدی
1. شکاف‌های T-398 را به regression contract candidate تبدیل کن: transport error از application error جدا، و `count=0` بدون `products[]/services[]` نتیجهٔ خالی معتبر نباشد.
2. به‌دلیل مسدودشدن فراخوانی واقعی Parent/Child stub توسط safety check، همان فراخوانی را تکرار یا دور نزن؛ نگه‌داشتن آن به‌عنوان NOT TESTED صحیح است.
3. سپس projection را با fixtureهای واقعیِ مجاز و crosswalk فیزیکی DATA-008 تطبیق بده؛ تا آن زمان هیچ integration به `bale_crm 2` انجام نشود.

هیچ main workflow، node اصلی، Google Sheet، CRM، Qdrant، Product Indexer یا مسیر ارسال تغییر نکرد یا اجرا نشد.
