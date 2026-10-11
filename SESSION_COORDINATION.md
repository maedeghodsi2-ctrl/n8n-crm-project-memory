# Session Continuity Protocol — ادامهٔ پروژه بدون مدیر مرکزی

## T-095 latest continuation checkpoint — 2026-10-11T18:35:03.368Z UTC

- **LIVE_VERIFIED:** the Product Evidence Analyst request projection is applied and read back. Workflow `bale_crm 2` (ID `5JoiNHqrA5YFLnYS`) currently has versionId `a8301613-dddc-421b-8ace-8e2926d91209`, remains inactive/unpublished (`active=false`, `activeVersionId=null`, `triggerCount=0`), and still has 71 nodes. Only the Product Evidence Analyst CURRENT REQUEST projection was the intended persistent change; its product-only task filter remains present.
- **EXECUTION_VERIFIED:** manual Execution 2349 started `2026-10-11T17:42:36.316Z`, stopped `2026-10-11T17:43:58.834Z`, status `error`. Upstream retrieval/planning reached Knowledge Builder successfully, but `Groq - Customer State [GPT-OSS-120B]` / `Customer State & Style Analyst` failed with `Connection error.` before Product Evidence Analyst or Response Guard ran. This is **not** a pass/fail verdict on the projection; do not count it as a regression pass.
- **LIVE_VERIFIED restoration:** `TEMP Caller Test Trigger` and `TEMP Caller Test Input` are both disabled. TEMP input code is restored to the original service-only request: `تعویض روغن موتور برای پژو 206`. The workflow remains inactive/unpublished; Response Guard has no outgoing connection.
- **Next:** one retry of the same logical T-095 mixed product+service regression is allowed because Execution 2349 is confirmed stopped and the temporary route is restored. Before retry, update this checkpoint, temporarily set the same mixed input and enable only the two existing TEMP caller nodes; read back; execute one manual run and inspect that execution ID only. Afterward restore the service-only input and disable both nodes, then read back. If the same Groq connection error recurs, stop and mark T-095 blocked/inconclusive; do not launch another duplicate.
- No production activation, outbound messages, or Google Sheets/Qdrant/CRM writes have been performed as part of this audit. Keep all existing guardrails.
## اصل کار
- این پروژه به مدیر یا چت مالک نیاز ندارد. چون کاربر چت‌ها را ترتیبی عوض می‌کند، هر چت باید از اطلاعات پایدار همین مخزن شروع کند و بعد از کار، آن را به‌روز کند.
- GitHub حافظهٔ پایدار تصمیم‌ها، تست‌ها و checkpointهاست؛ وضعیت runtime باید در صورت نیاز از n8n خوانده شود.
- CURRENT_STATE.md محل فعلی و نقطهٔ توقف را نشان می‌دهد؛ TEST_INDEX.md شمارهٔ تست و ترتیب پیشرفت را نشان می‌دهد؛ NEXT_ACTION.md کار بعدی را مشخص می‌کند؛ SESSION_LOG.md تاریخچهٔ کامل را نگه می‌دارد.

## شروع کار در هر چت
1. CURRENT_STATE.md را کامل بخوان.
2. TEST_INDEX.md را بخوان و Last Test / Next Test را بررسی کن.
3. NEXT_ACTION.md را بخوان.
4. اگر عملیات یا execution قبلی نیمه‌تمام است، همان را ادامه بده؛ execution موازی برای همان ورودی نساز.
5. برای فهم تغییرات از آزمون قبلی تا فعلی، در SESSION_LOG.md از Execution ID یا Test ID شروع کن و رو به جلو بخوان.
6. هرگاه لازم است، کل SESSION_LOG.md، PROJECT_MASTER.md، RETRIEVAL_BASELINE.md یا فایل‌های مرتبط را بخوان. صرفه‌جویی در context یک پیش‌فرض برای شروع است، نه منع خواندن تاریخچهٔ کامل.
7. اگر ادعای CURRENT_STATE با n8n زنده فرق داشت، اختلاف را پیش از تغییر ثبت کن.

## شماره‌گذاری تست و پیشرفت
- شناسهٔ منطقی تست مانند T-082 را از execution ID واقعی n8n مثل 2215 جدا نگه دار.
- برای هر سناریوی منطقی تازه، شمارهٔ بعدی TEST_INDEX.md را بردار و پیش از اجرای تست در CURRENT_STATE.md ثبت کن.
- اگر همان سناریو retry یا retest شد، همان Test ID را نگه دار و تمام execution IDها و نتیجه‌هایش را زیر همان Test ID ثبت کن. اگر ورودی/فرضیهٔ تازه و مستقل است، Test ID جدید بگیر.
- پس از نتیجه، TEST_INDEX.md را به‌روز کن تا آخرین شماره، آخرین execution، وضعیت نتیجه و شمارهٔ بعدی دقیق باشند.
- تاریخچهٔ قدیمی شمارهٔ منطقی تست‌ها را به‌طور منظم نداشت؛ شماره‌های تاریخی TEST_INDEX از execution IDهای ثبت‌شده بازسازی شده‌اند. از این شماره‌ها برای ادامه استفاده کن، اما آن‌ها را شماره‌گذاری اصلی نشست‌های قدیمی وانمود نکن.

## شروع هر تغییر یا تست
- پیش از تغییر workflow: از نسخهٔ زنده، active state، versionId، نود/اتصال موردنظر یادداشت بگیر و backup محدود و sanitized تهیه کن.
- در CURRENT_STATE.md ثبت کن: task_id، Test ID، status، workflow/node هدف، نسخه، ورودی، انتظار، execution ID و قدم دقیق بعدی.
- بعد از شروع اجرای n8n، execution ID را همان موقع ثبت کن و همان شناسه را تا وضعیت نهایی دنبال کن.
- بعد از نتیجه، ورودی/خروجی مهم، علت، وضعیت PASS/PARTIAL/FAIL/BLOCKED و محدودیت را به انتهای SESSION_LOG.md اضافه کن.
- TEST_INDEX.md، CURRENT_STATE.md و NEXT_ACTION.md را هماهنگ به‌روز کن؛ PROJECT_MASTER.md و RETRIEVAL_BASELINE.md را وقتی یافتهٔ پایدار یا معیار پذیرش عوض شد، به‌روز کن.
- TEMP nodes را disable کن، ورودی پایه را برگردان، live read-back بگیر و هر فایل تغییرکرده را پس از نوشتن دوباره بخوان.

## تاریخچه و بهینه‌سازی زمان
- SESSION_LOG.md append-only است؛ تاریخچه را حذف یا بازنویسی بی‌صدا نکن.
- خواندن کل تاریخچه مجاز و در زمان نیاز ضروری است. برای شروع معمولی، Test Index کمک می‌کند مستقیماً به نقطهٔ مرتبط بروی.
- Project Master خلاصهٔ معماری است و جایگزین SESSION_LOG نیست؛ TEST_INDEX هم خلاصهٔ شمارنده است و جایگزین شواهد کامل نیست.
- ورودی‌های حساس، token، کلید API و payload کامل مشتری را در GitHub ذخیره نکن.
- پیش از update هر فایل SHA فعلی را بخوان؛ اگر conflict پیش آمد، نسخهٔ تازه را بخوان و ادغام کن. هر update را به‌ترتیب انجام بده.

## مالکیت
هیچ مدیر مرکزی، چت دائمی یا lock بیرونی لازم نیست. هر چت که کاربر باز می‌کند مسئول خواندن checkpoint، ادامهٔ اقدام بعدی و ثبت درست نتیجهٔ خودش است.




## Active operation — T-095 Answer System input projection regression

## T-095 latest continuation checkpoint — 2026-10-11T18:35:03.368Z UTC

- **LIVE_VERIFIED:** the Product Evidence Analyst request projection is applied and read back. Workflow `bale_crm 2` (ID `5JoiNHqrA5YFLnYS`) currently has versionId `a8301613-dddc-421b-8ace-8e2926d91209`, remains inactive/unpublished (`active=false`, `activeVersionId=null`, `triggerCount=0`), and still has 71 nodes. Only the Product Evidence Analyst CURRENT REQUEST projection was the intended persistent change; its product-only task filter remains present.
- **EXECUTION_VERIFIED:** manual Execution 2349 started `2026-10-11T17:42:36.316Z`, stopped `2026-10-11T17:43:58.834Z`, status `error`. Upstream retrieval/planning reached Knowledge Builder successfully, but `Groq - Customer State [GPT-OSS-120B]` / `Customer State & Style Analyst` failed with `Connection error.` before Product Evidence Analyst or Response Guard ran. This is **not** a pass/fail verdict on the projection; do not count it as a regression pass.
- **LIVE_VERIFIED restoration:** `TEMP Caller Test Trigger` and `TEMP Caller Test Input` are both disabled. TEMP input code is restored to the original service-only request: `تعویض روغن موتور برای پژو 206`. The workflow remains inactive/unpublished; Response Guard has no outgoing connection.
- **Next:** one retry of the same logical T-095 mixed product+service regression is allowed because Execution 2349 is confirmed stopped and the temporary route is restored. Before retry, update this checkpoint, temporarily set the same mixed input and enable only the two existing TEMP caller nodes; read back; execute one manual run and inspect that execution ID only. Afterward restore the service-only input and disable both nodes, then read back. If the same Groq connection error recurs, stop and mark T-095 blocked/inconclusive; do not launch another duplicate.
- No production activation, outbound messages, or Google Sheets/Qdrant/CRM writes have been performed as part of this audit. Keep all existing guardrails.

- Evidence-backed reason for the single persistent change: before the change, Product Evidence Analyst received the full request including Service task details. Only its CURRENT REQUEST projection was narrowed to message, requested_domains, and product-domain task fields (domain/role/type/mission/filters); product status/records, customer priorities/facts and system prompt were preserved.
- Baseline for comparison is successful mixed-domain Execution 2321. Execution 2349 is a blocked/inconclusive attempt due to a Customer State Groq `Connection error`, not a product-projection failure. Next attempt is one same-T-095 retry only after pre-execution checkpoint; then restore temporary caller nodes and read back.
- Keep the workflow unpublished, do not connect Response Guard to any send node, and do not write to external CRM/Sheets/Qdrant data.
