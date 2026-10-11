# Session Continuity Protocol — ادامهٔ پروژه بدون مدیر مرکزی

## T-095 latest continuation checkpoint — 2026-10-11T18:38:02.892Z UTC

- **LIVE_VERIFIED:** Product Evidence Analyst CURRENT REQUEST projection remains applied. Main workflow `bale_crm 2` (ID `5JoiNHqrA5YFLnYS`) has current versionId `9e1a96dd-7c17-4ccf-8f6b-9ebfa791ff09`; it remains inactive/unpublished (`active=false`, `activeVersionId=null`, `triggerCount=0`), with 71 nodes.
- **EXECUTION_VERIFIED, attempt 1 — Execution 2349:** `error`, started `2026-10-11T17:42:36.316Z`, stopped `2026-10-11T17:43:58.834Z`. `Groq - Customer State [GPT-OSS-120B]` / `Customer State & Style Analyst` failed with `Connection error.` before Product Evidence Analyst or Response Guard ran.
- **EXECUTION_VERIFIED, attempt 2 — Execution 2354:** `error`, started `2026-10-11T18:36:00.819Z`, stopped `2026-10-11T18:36:28.842Z`. `Load Business Profile` failed with `The connection to the server was closed unexpectedly, perhaps it is offline.` before Product Evidence Analyst or Response Guard ran.
- **Result:** neither execution is evidence for or against the Product Evidence projection; T-095 projection regression remains **BLOCKED/INCONCLUSIVE**, not PASS or FAIL. No third workflow execution is authorized until the external/model connection instability is checked.
- **LIVE_VERIFIED restoration:** TEMP Caller Test Trigger and TEMP Caller Test Input are both `disabled=true`; TEMP input code restored to the original service-only request `تعویض روغن موتور برای پژو 206`. Response Guard still has no outgoing connection. The workflow remains inactive/unpublished.
- **Next:** inspect the configuration and connection status of only the two failing upstream dependencies (Groq Customer State and Load Business Profile) without executing the workflow or writing business data. Resume the same T-095 regression only after connectivity is stable; then inspect target agent input/output and restore temporary nodes again.
- No publication/activation, outbound message, or deliberate CRM/Google Sheets/Qdrant write occurred in these attempts. Keep all guardrails.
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

## T-095 latest continuation checkpoint — 2026-10-11T18:38:02.892Z UTC

- **LIVE_VERIFIED:** Product Evidence Analyst CURRENT REQUEST projection remains applied. Main workflow `bale_crm 2` (ID `5JoiNHqrA5YFLnYS`) has current versionId `9e1a96dd-7c17-4ccf-8f6b-9ebfa791ff09`; it remains inactive/unpublished (`active=false`, `activeVersionId=null`, `triggerCount=0`), with 71 nodes.
- **EXECUTION_VERIFIED, attempt 1 — Execution 2349:** `error`, started `2026-10-11T17:42:36.316Z`, stopped `2026-10-11T17:43:58.834Z`. `Groq - Customer State [GPT-OSS-120B]` / `Customer State & Style Analyst` failed with `Connection error.` before Product Evidence Analyst or Response Guard ran.
- **EXECUTION_VERIFIED, attempt 2 — Execution 2354:** `error`, started `2026-10-11T18:36:00.819Z`, stopped `2026-10-11T18:36:28.842Z`. `Load Business Profile` failed with `The connection to the server was closed unexpectedly, perhaps it is offline.` before Product Evidence Analyst or Response Guard ran.
- **Result:** neither execution is evidence for or against the Product Evidence projection; T-095 projection regression remains **BLOCKED/INCONCLUSIVE**, not PASS or FAIL. No third workflow execution is authorized until the external/model connection instability is checked.
- **LIVE_VERIFIED restoration:** TEMP Caller Test Trigger and TEMP Caller Test Input are both `disabled=true`; TEMP input code restored to the original service-only request `تعویض روغن موتور برای پژو 206`. Response Guard still has no outgoing connection. The workflow remains inactive/unpublished.
- **Next:** inspect the configuration and connection status of only the two failing upstream dependencies (Groq Customer State and Load Business Profile) without executing the workflow or writing business data. Resume the same T-095 regression only after connectivity is stable; then inspect target agent input/output and restore temporary nodes again.
- No publication/activation, outbound message, or deliberate CRM/Google Sheets/Qdrant write occurred in these attempts. Keep all guardrails.

- The one persistent code change is still limited to Product Evidence Analyst CURRENT REQUEST projection (message + requested domains + product-only tasks); product status, product records, customer preferences/facts and system prompt remain intact.
- Two same-scenario controlled attempts were blocked by independent upstream connection failures, not by the changed node: Execution 2349 failed at Groq Customer State; Execution 2354 failed at Load Business Profile. The Product Evidence Analyst and Response Guard were not reached by either.
- TEMP Caller Test Trigger/Input were restored and read-back verified disabled; input is service-only. Do not repeat full workflow tests until upstream dependencies can be checked without execution and are stable.
