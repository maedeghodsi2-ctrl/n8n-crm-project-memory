# اقدام بعدی واحد

- updated_on: 2026-10-11
- ساعت ثبت دقیق: در این نوبت تأیید نشده است.
- هدف: ادامهٔ نسخهٔ پایهٔ retrieval با تست‌های خواندنی و قابل‌اندازه‌گیری؛ بدون تکرار آزمون‌های PASS و بدون تغییر زودهنگام prompt/داده.

## اقدام بعدی دقیق
Execution 2162 finished PASS for caller route/domain and User_ID propagation, but PARTIAL for service filter precision:
- Request Validator → Planner correctly selected only Service.
- Task Generator built one service task but filters only {car:"پژو 206"}; it omitted related_product="روغن موتور".
- CRM Dependency Check chose direct (correct for this request).
- Service Query Builder preserved user_id=100001 and the approved car filter.
- Service Lookup returned 10 results; oil-change IDs 2001/2002 were first/second but other services followed.

Immediate next step: roll back TEMP Caller Test Trigger / TEMP Caller Test Input and their connections, then read back 47 nodes, inactive/unpublished, original Edit Fields input and no TEMP nodes. After rollback, inspect only Task Generator's current projected Business Config and prompt to see whether relation_rules were included. Do not edit the prompt until that comparison is made.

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
