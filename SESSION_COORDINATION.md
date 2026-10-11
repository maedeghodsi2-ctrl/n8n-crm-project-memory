# Session Continuity Protocol — ادامهٔ پروژه بدون مدیر مرکزی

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


## Active operation — T-091 exact-code regression
- Recorded at: 2026-10-11T16:26:41.712Z UTC; local clock label 2026-10-11T19:26:41.712+03:00 Europe/Helsinki.
- Task: retest current Response Guard behavior for exact product code P-206-55 using the existing manual-only caller harness. No production triggers, sends, or writes are permitted.
- Main workflow version at checkpoint: `ae943831-65da-4f32-b73a-312554b8c61c`, 71 nodes, inactive/unpublished, zero production triggers. TEMP Caller Test Trigger/Input enabled only for manual draft tests; current input before this next run is the 55Ah battery + oil-change service scenario. No execution was running when the checkpoint was taken.
- Supporting Execution 2321 completed successfully on the regular product+service case; do not repeat it. The exact-code result from Execution 2311 remains the issue to retest.
- Only the exact-code test input may be changed for this run. After result, restore the prior input and disable TEMP Caller Test Trigger/Input. If another execution starts, resume it rather than launching a duplicate. Do not change Product Indexer/Qdrant/Google Sheets data while tracing.
