# Session Coordination — چند چت، یک پروژه

## اصل مشترک
- GitHub این مخزن، مرجع پایدار و مشترک چت‌هاست؛ حافظهٔ شخصی هر چت یا متن طولانی گفتگو مرجع اصلی نیست.
- `CURRENT_STATE.md` خلاصهٔ عملیاتی و checkpoint کوتاه است؛ `NEXT_ACTION.md` دقیقاً یک کار بعدی را تعیین می‌کند؛ `SESSION_LOG.md` تاریخچهٔ append-only است.
- `PROJECT_MASTER.md` برای معماری و توضیح‌های عمیق است؛ برای شروع لازم نیست کل فایل خوانده شود.

## پروتکل شروع
1. `CURRENT_STATE.md` را کامل بخوان.
2. `AI_RULES.md` و `NEXT_ACTION.md` را بخوان.
3. فقط آخرین چند ورودی مرتبط از `SESSION_LOG.md` را بازیابی کن؛ کل log را یکجا دانلود نکن. از `fetch_file(start_line, end_line)` یا GitHub search برای execution ID / heading مشخص استفاده کن.
4. برای جزئیات طراحی، فقط قسمت مرتبط `PROJECT_MASTER.md` یا `RETRIEVAL_BASELINE.md` را بخوان.
5. status واقعی execution/workflow را در n8n فقط در حد task جاری بررسی کن.

## پروتکل عملیات و checkpoint
- پیش از تغییر، در `CURRENT_STATE.md` ثبت کن: task_id، status=IN_PROGRESS، workflow/node هدف، نسخه، expected result، execution_id در صورت شروع اجرا، و قدم دقیق بعدی.
- قبل از تغییر پارامترهای workflow، بکاپ محدود و sanitized از node/connectionهای مربوطه بگیر؛ هیچ secret یا payload حساس CRM را داخل GitHub ذخیره نکن.
- پس از شروع اجرای کند، execution_id را در checkpoint ثبت کن و همان شناسه را پیگیری کن؛ برای همان ورودی اجرای موازی نساز.
- هر نتیجهٔ مهم را همان لحظه در checkpoint کوتاه ثبت کن، سپس جزئیات کامل را به انتهای SESSION_LOG اضافه کن.
- پس از پایان، status را COMPLETED یا BLOCKED کن، TEMP nodeها را rollback/disable و read-back کن، NEXT_ACTION را به یک اقدام تبدیل کن.
- اگر پیام/ابزار قطع شد، چت بعدی از آخرین checkpoint شروع می‌کند؛ تست‌های PASS بدون evidence تازه تکرار نمی‌شوند.

## جلوگیری از تداخل چند چت
- قبل از کار، CURRENT_STATE و NEXT_ACTION را تازه بخوان؛ اگر یک operation فعال با execution در حال اجرا ثبت شده، کار جدید موازی شروع نکن و همان operation را resume کن.
- برای update هر فایل، SHA فعلی را دوباره بخوان و با همان SHA بنویس. خطای SHA/conflict یعنی چت دیگری احتمالاً فایل را تغییر داده؛ نسخهٔ تازه را بخوان و تغییرها را ادغام کن، کورکورانه retry نکن.
- روی یک فایل هم‌زمان چند write نزن؛ تغییرهای GitHub را sequential اجرا کن. SESSION_LOG فقط append-only است.
- lock موجود در CURRENT_STATE یک قرارداد هماهنگی است، نه قفل سرور؛ در صورت stale operation ابتدا همان execution و آخرین timestamp را بررسی کن، سپس status را با یک checkpoint جدید reclaim کن.

## چه چیزی کجا ذخیره می‌شود؟
- CURRENT_STATE.md: خلاصهٔ کنونی، عملیات در جریان، نسخه‌ها و اقدام فوری.
- NEXT_ACTION.md: یک هدف قابل آزمون با input / expected / acceptance criteria.
- SESSION_LOG.md: شواهد هر execution/تغییر، شکست‌ها و rollbackها، بدون حذف تاریخچه.
- RETRIEVAL_BASELINE.md: معیارهای قبولی و benchmarkهای نسخهٔ پایه.
- backups/: snapshotهای بازگشت؛ همیشه sanitized و با یادداشت محدودیت restore.
- PROJECT_MASTER.md: معماری و یافته‌های پایدار؛ نه جایگزین checkpoint جاری.

## بهینه‌سازی مصرف token بین چت‌ها
- اول CURRENT_STATE کوتاه را بخوان؛ SESSION_LOG و PROJECT_MASTER را کامل در هر نشست وارد context نکن.
- فقط payload همان نود، execution یا چند خط لازم را بازیابی کن؛ embeddingهای کامل، secrets و دادهٔ مشتری را به گفتگو یا GitHub منتقل نکن.
- شمار کاراکتر با token count یکی نیست؛ صرفه‌جویی را تا حد ممکن با usage واقعی مدل بسنج و اگر usage در execution موجود نیست صریحاً char-count proxy بنویس.
