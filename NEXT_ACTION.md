# اقدام بعدی واحد

- هدف: ایمن‌کردن draft پس از تست caller و سپس تکمیل فیلتر دقیق خدمت؛ هیچ اجرای جدیدی تا rollback انجام نشود.

## فوری‌ترین اقدام — rollback harness موقت
- وضعیت آخرین خواندن موفق: bale_crm 2، ID=5JoiNHqrA5YFLnYS، versionId=eec064c0-85a6-41ad-9421-de2f3ba0bf1f، updatedAt=2026-10-11T04:32:10.760Z، 49 nodes، active=false، activeVersionId=null.
- موقت‌ها: `TEMP Caller Test Trigger` → `TEMP Caller Test Input` → `Identify Business`. اجرای 2162 تمام شده است. `Edit Fields` اصلی تغییر نکرد.
- دو بار get_workflow_details با خطای transport `UNAVAILABLE / Connection failed` برگشت. **Rollback هنوز انجام نشده** چون n8n connection در دسترس نبود. همین که دسترسی برگشت، ابتدا فقط این عملیات را اجرا کن: حذف اتصال TEMP Caller Test Trigger → TEMP Caller Test Input؛ حذف اتصال TEMP Caller Test Input → Identify Business؛ حذف هر دو TEMP node.
- بلافاصله read-back بگیر و تأیید کن: 47 nodes، هیچ TEMP node، active=false، activeVersionId=null و Edit Fields با ورودی اصلی «باتری برای پژو 206 می‌خوام».
- تا این تأیید انجام نشده، اجرای تازه، prompt edit، publish یا هر تغییر دیگری ممنوع است.

## پس از rollback — گلوگاه بعدی
Execution 2162 PASS برای Request Validator، Planner، Service route و User_ID propagation؛ PARTIAL برای دقت فیلتر: Task Generator فقط `car=پژو 206` داد و `related_product=روغن موتور` را نساخت. Service Lookup 10 نتیجه داد و IDهای 2001/2002 را اول آورد.
بعد از rollback، فقط ورودی/پرامپت Task Generator را بررسی کن: آیا relation_rules برای دامنهٔ service در projection ورودی‌اش آمده بود؟ اگر نیامده، محتمل است از config مفید محروم بوده باشد؛ اگر آمده، prompt instruction را بررسی کن. علت را قبل از اصلاح اثبات کن. سپس فقط یک اصلاح و همان تست را اجرا کن، با harness موقت جدید و rollback فوری.

## Recovery note — do not continue workflow changes yet

- Execution 2162 completed successfully and is already recorded in CURRENT_WORK_CHECKPOINT.md / SESSION_LOG.md.
- Two consecutive n8n read calls then failed with a transport/connection error, so rollback status could not be verified.
- Treat TEMP Caller Test Trigger and TEMP Caller Test Input as still present until a live read proves otherwise.
- First action when n8n access is restored: remove the two temporary nodes and their connections, then verify 47 nodes, inactive/unpublished state, original Edit Fields fields and no TEMP nodes.
- Do not start another test or edit Task Generator until that rollback is confirmed.


## شواهد تثبیت‌شده — از اول تکرار نکن
- Product_ID 1001–1020: read-back مستقل PASS؛ query برند Castrol exact چهار محصول 1004/1005/1008/1009 را برگرداند.
- Execution 2152: product no-filter query «روغن کاسترول مناسب برای دویست و شیش»؛ 1004 و 1005 رتبه‌های اول را گرفتند، اما نتایج دیگر خودروها/محصولات هم پایین‌تر بودند.
- Execution 2153: exact car/category/brand filter همان query فقط 1004/1005 را داد.
- Execution 2102: سرویس 50/50 source-index parity، بدون missing/extra/duplicate/mismatch.
- Execution 2145: service no-filter paraphrase؛ 2002 و 2001 رتبهٔ اول/دوم، ولی خدمات مشابه و خودروهای دیگر هم پایین‌تر بودند.
- Execution 2147: car/category/related_product exact filter فقط 2002/2001 را برگرداند.
- Execution 2141/2026: CRM مستقیم تاریخ 2026-06-10 را نگه داشت. CRM-assisted Service مسیر را گذراند، اما variant تاریخی هنوز از دادهٔ فعلی قابل اثبات نیست.
- Execution 2151 نامعتبر برای داوری route/query builder است: output نود Edit Fields با مقدار live قبل اجرا فرق داشت و Planner به rate limit برخورد کرد. pin/stale cause هنوز اثبات نشده؛ ابزار موجود unpin نمی‌کند. تا زمانی که ورودی واقعی معتبر نشده، prompt/logic caller را بر اساس این execution تغییر نده.
- Product Query Builder prompt retest executions 2143/2144 نیز به‌دلیل provider/token rate limit به نود هدف نرسید.

## Scope and constraints
- technical_specs در آینده پیگیری می‌شود، نه در فاز فعلی.
- CRM Lookup روی تاریخچهٔ واقعی و تطبیق شناسهٔ خرید/سرویس را کاربر می‌خواهد پس از آماده‌شدن داده‌های CRM و احتمالاً بعد از مرحلهٔ پاسخ‌گو بررسی کند؛ از دادهٔ آزمایشی نتیجهٔ نهایی تجاری نگیر.
- پاسخ‌ساز، aggregation و outbound/Bale شروع نشود.
- برای بهینه‌سازی توکن، بعد از تست معنایی جاری، ورودی واقعی هر ایجنت را بررسی کن؛ فقط فیلدی را حذف کن که برای تصمیمش کاربرد ندارد. تاریخچهٔ مرتبط با follow-up یا اشارهٔ تاریخی نباید کورکورانه حذف شود.
- قبل از backup قابل‌بازیابی نهایی، secret ثابت در پارامتر embedding باید بدون ثبت/نمایش مقدار آن به n8n credential منتقل شود. Snapshot موجود در backups/bale_crm_2_draft_2026-10-11_reference-snapshot.json صرفاً snapshot مرجع sanitized است و تضمین import مستقیم ندارد.
- Workflow bale_crm 2 فعلاً active=false و activeVersionId=null است؛ هیچ workflow یا داده‌ای publish/تغییر نکند مگر یک گلوگاه با شواهد مشخص و قبل/بعد ثبت شده باشد.
