# گزارش نشست‌ها و تاریخچه تغییرات

این فایل append-only است: گزارش‌های قبلی را حذف یا بی‌صدا اصلاح نکنید. برای تصحیح، یادداشت جدید اضافه کنید. زمان‌ها بر اساس گزارش‌های نشست قبلی هستند؛ در صورت نامشخص بودن منطقه زمانی، حدس نزنید.

## 2026-10-10 — ثبت پرونده تحویل اولیه

### هدف
ساخت حافظه پایدار برای ادامه پروژه n8n CRM توسط دستیارهای مختلف، بدون انتقال دستی فایل در هر نشست.

### GitHub
- مخزن: https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory
- وضعیت تأییدشده از GitHub connector: repository موجود، private، default branch برابر `main`.
- مجوزهای برگشتی: admin=true، push=true، pull=true.
- تست واقعی نوشتن: ایجاد `README.md` با commit `ae0b0f470e4dc108bd4b4c7b1b9d8a18127fbd58` موفق بود.
- منابع: مستندات رسمی GitHub می‌گویند API محتوا می‌تواند فایل بسازد/به‌روزرسانی کند؛ برای به‌روزرسانی فایل موجود باید SHA فعلی فایل ارسال شود. https://docs.github.com/en/rest/repos/contents

### وضعیت n8n گزارش‌شده در نشست قبلی؛ نیازمند بازخوانی زنده
- Base URL: `https://desktop-60tp8ff.tail10f800.ts.net`
- `Product Lookup`, ID `Sos2bwKzNFh1Bnoq`: آخرین snapshot گزارش‌شده inactive بود؛ مسیر:
  `When Executed by Another Workflow → Prepare Product Search → HTTP Product Search Gateway → Parse Product Results`.
  تناقض: nodeCount=3 گزارش شده بود اما چهار نام نود ذکر شد. تاریخچه قدیمی‌تر Agent + Qdrant tool را ثبت کرده بود.
- `Product Indexer`, ID `HWl3w4iMas70Owsq`: آخرین snapshot گزارش‌شده active بود؛ مسیر عمومی index/search محصول و خدمت در کد دیده شده بود. اتصال واقعی Google Sheets به مسیر index باید دوباره بررسی شود.
- `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`: اجرای مستقیم با ابزار قبلی رد شد چون trigger workflow جزو triggerهای پشتیبانی‌شده نبود؛ این خطا به‌تنهایی خرابی کل workflow را ثابت نمی‌کند.

### تست‌های قبلی Qdrant/Indexer — گزارش نشست قبل
- Execution 1734: Product_ID 1004، Price=999999، Brand=کاسترول، Car=پژو 206؛ upsert و read-back گزارش‌شده موفق.
- Execution 1735: Product_ID 1005، Price=1250000، Brand=کاسترول، Car=پژو 206؛ upsert و read-back گزارش‌شده موفق.
- Execution 1736: Product_ID 1008، Price=980000، Brand=کاسترول، Car=پژو 207؛ upsert و read-back گزارش‌شده موفق.
- Execution 1737: collection Qdrant در آن زمان green، points_count=6، vector size=3072، distance=Cosine.
- این نتایج تست‌های قبلی‌اند؛ تعداد نقاط و وضعیت فعلی باید دوباره خوانده شوند. این تست‌ها ثابت نمی‌کنند تغییر Google Sheets به‌تنهایی Qdrant را sync می‌کند.

### Execution 1738 — تست شکست‌خورده Product Lookup
ورودی نمونه:
```json
{
  "user_id": "test",
  "query": "محصولات برند کاسترول",
  "lookup_type": "product_search",
  "filters": {"brand": "کاسترول"}
}
```
نتیجه گزارش‌شده:
- خطای `ExpressionExtensionError: invalid syntax` در `options.searchFilterJson`.
- Agent پس از دو iteration با `Max iterations (2) reached` شکست خورد.
- نتیجه: ناموفق؛ جست‌وجوی keyword تأیید نشده.
- در همان نشست تغییر موقت expression و تلاش rollback و حذف نودهای موقت انجام شده بود؛ rollback کامل روی topology فعلی تأیید نشده است. وضعیت زنده را پیش از هرگونه تغییر بخوان.

## 2026-10-10 — بازخوانی زنده و تثبیت توپولوژی

### دسترسی‌ها
- n8n MCP: خواندن فهرست ۱۲ Workflow، جزئیات Workflowها، ۱۸ متادیتای credential و execution data موفق بود.
- GitHub: مخزن private `maedeghodsi2-ctrl/n8n-crm-project-memory` خوانده شد؛ مجوزهای مخزن admin/push/pull همگی true هستند.
- فایل‌های `AI_RULES.md`, `NEXT_ACTION.md`, `PROJECT_MASTER.md`, `SESSION_LOG.md` به‌عنوان مرجع خوانده شدند.
- هیچ workflow یا دادهٔ کسب‌وکار در این مرحله تغییر داده نشد.

### Product Lookup — topology زنده تأیید شد
- Workflow ID: `Sos2bwKzNFh1Bnoq`
- active=false; updatedAt=`2026-10-10T05:05:10.131Z`; versionId=`c762aec1-ebad-48b6-b0c0-aa64c64f918f`
- دقیقاً ۴ نود هستند:
  1. `When Executed by Another Workflow` — executeWorkflowTrigger
  2. `Prepare Product Search` — Code
  3. `HTTP Product Search Gateway` — HTTP Request
  4. `Parse Product Results` — Code
- اتصال‌ها خطی و تأییدشده‌اند: Trigger → Prepare Product Search → HTTP Product Search Gateway → Parse Product Results.
- تناقض گزارش پیشین حل شد: شمارش ۳ نود اشتباه بوده؛ در snapshot زنده چهار نود وجود دارد. توپولوژی Agent + Qdrant قدیمی دیگر topology فعلی Product Lookup نیست.

### اجرای واقعی Product Lookup
- Execution 1888، mode=integrated، status=success، آخرین نود `Parse Product Results`.
- ورودی: query=`محصولات برند کاستروول`, filters=`{"brand":"کاسترول"}`, user_id=`100001`.
- Prepare Product Search مقدارها را حفظ کرد و gateway پاسخ واقعی با ۳ محصول برگرداند؛ هر سه Brand=`کاسترول`.
- خروجی‌ها: Product_ID 1005 (Car=پژو 206), 1004 (Car=پژو 206), 1008 (Car=پژو 207). نتیجه از نظر اعمال فیلتر برند سازگار است؛ typo موجود در query به‌تنهایی باعث از کار افتادن فیلتر ساختاری نشد.
- Execution 1883 نیز query برند را با status=success و سه محصول از همان برند برگرداند.
- در این بررسی هیچ پارامتر یا topologyای تغییر نکرد.

### مسیر جست‌وجو در Product Indexer
- Workflow ID: `HWl3w4iMas70Owsq`, active=true, updatedAt=`2026-10-10T05:05:07.618Z`, versionId=`6e21f88f-b552-4551-be1d-564690f55d81`.
- `Default Data Loader1` برای `mode=search` دامنه را product/service تشخیص می‌دهد؛ service را به collection `services` و product را به `products` می‌فرستد.
- فیلترهای ساختاریافته به `qdrant_filter.must` تبدیل می‌شوند؛ service exact keys شامل `metadata.Service_ID`, `metadata.Category`, `metadata.Car`, `metadata.Related_Product`, `metadata.Brand`, `metadata.Specification`, `metadata.Availability` هستند.
- نود `HTTP Qdrant Product Search` از `$json.collection` استفاده می‌کند و درخواست را به `/collections/{collection}/points/search` می‌فرستد؛ body دارای `vector`, `limit:10`, `with_payload:true`, `filter:$json.qdrant_filter` است.
- Execution 1903 موفق بود؛ query خدمت با Car=پژو 206 و Specification=10W40، یک خدمت Service_ID=2002 با Car=پژو 206 و Specification=10W40 برگرداند. این execution با pinData شروع شده است؛ بنابراین برای صحت pipeline دارای embedding واقعی یا اتصال زنده در تمام مراحل، evidence محسوب نمی‌شود، اما خروجی ثبت‌شده با filter و نتیجهٔ مورد انتظار سازگار است.

### Service Lookup — topology زنده
- Workflow ID: `gONgzHHGqdCHDDge`, active=false, updatedAt=`2026-10-10T05:05:12.652Z`, versionId=`c5b4a1bb-b5e2-4f91-802e-ccadf2afb40d`.
- ۴ نود خطی: `When Executed by Another Workflow → Prepare Service Search → HTTP Service Search Gateway → Parse Service Results`.
- Execution 1890 status=success بود اما filters ورودی خالی بود و ۱۰ سرویس برگشت؛ بنابراین این اجرا آزمون اعمال فیلتر exact نیست.

### Service Indexer — اجرای اخیر
- Workflow ID `mEad1xwhDxR63Mmg`, active=false, updatedAt=`2026-10-10T05:03:30.411Z`.
- Execution 1901 status=success. نودهای آن شامل Get Service Rows, Loop Service Rows (Batch 2), Default Data Loader Service, HTTP Gemini Service, Merge Service و HTTP Qdrant Service بودند.
- دادهٔ embedding مشاهده‌شده در execution برابر نمونه کوتاه `[0.001,0.002,0.003]` است؛ به همین علت این execution به‌عنوان تأیید embedding واقعی Gemini در نظر گرفته نمی‌شود. Execution 1875 نیز قبلاً در HTTP Gemini Service با خطای memory crash شکست خورده بود.
- یک API key در پارامتر header یکی از نودهای HTTP Gemini به‌صورت مستقیم تنظیم شده است. مقدار secret عمداً در این گزارش درج نمی‌شود. لازم است کلید در provider rotate شود و credential امن جایگزین مقدار ثابت شود.

### وضعیت تست بعدی
توپولوژی Product Lookup ثبت و تناقض قبلی رفع شده است. قدم بعدی پروژه، تست کنترل‌شده‌ای برای اعمال فیلترهای exact در Service Search از طریق gateway با یک مجموعه فیلتر غیرخالی است؛ یک متغیر در هر تست تغییر کند و تست success نود به‌تنهایی معادل correctness تلقی نشود.


## ادامه همان نشست — تلاش تست زنده Service Lookup

- فراخوانی ابزار execute_workflow برای Service Lookup با ورودی فیلتر ساختاریافته رد شد؛ خود ابزار اجازهٔ اجرای مستقیم این workflow را نداد چون trigger آن فقط `Execute Workflow Trigger` است، نه یکی از triggerهای مجاز برای اجرای مستقیم.
- در نتیجه execution جدیدی از wrapper ایجاد نشد و **تست زندهٔ Service Lookup انجام‌نشده باقی مانده است**؛ این شکست ابزار نباید به‌عنوان شکست منطق workflow تفسیر شود.
- Execution 1903 از Product Indexer همچنان فقط شواهد خروجی قبلی و دارای `pinData` است؛ نباید به‌عنوان تست واقعی wrapper یا embedding واقعی Gemini ثبت شود.
- قدم بعدی اصلاح‌شده: چون Service Lookup فقط ورودی زیرورکفلو است، آن را از یک trigger واقعیِ caller (مثلاً مسیر آزمایشی موجود در `bale_crm 2` که نود `TEMP QA Trigger 20261010` در execution 1884 داشت) با ورودی فیلترشده صدا بزن؛ قبل از اجرا topology و ورودی نود caller را دوباره بخوان و مطمئن شو مسیر آزمایشی به پاسخ‌گویی/ارسال پیام مشتری یا نوشتن دادهٔ غیرمرتبط وصل نیست. اگر اجرای caller ممکن است side effect داشته باشد، به‌جای آن فقط gateway واقعی `/webhook/service-search` را با ورودی JSON مشخص آزمایش کن.
- هیچ تغییری در workflow در این تلاش انجام نشد.


## 2026-10-10 — استانداردسازی حافظهٔ پروژه و هم‌راستاسازی قدم بعدی

- recorded_at_utc: 2026-10-10T10:00:46.095Z
- recorded_at_local: 2026-10-10T12:00:46.095+02:00 Europe/Berlin
- هدف: بررسی اینکه حافظهٔ GitHub برای تحویل پروژه به دستیارهای دیگر کافی و یکدست است؛ ثبت وضعیت کلی، تست‌ها، مشکلات و قدم بعدی.
- نوع شواهد: LIVE_VERIFIED + EXECUTION_VERIFIED + USER_PROVIDED + HISTORICAL.
- محدودهٔ این نشست: فقط مستندات GitHub. هیچ workflow، node، connection، prompt یا دادهٔ Google Sheets/Qdrant تغییر نکرد.

### قوانین و قالب داده
- فایل موجود AI_RULES.md تکمیل شد: ترتیب اجباری شروع، تست تک‌متغیره، تفاوت status اجرا با صحت داده، ممنوعیت اتکا به pinned/mock، حفظ محدودهٔ درخواستی کاربر و روند به‌روزرسانی GitHub.
- فایل جدید RECORDING_PROTOCOL.md ساخته شد: timestamp UTC و محلی Europe/Berlin، حفظ event_timeهای منبع، برچسب شواهد، قالب تست، و قوانین خواندن SHA/نوشتن/تأیید مجدد.
- README.md به‌روزرسانی شد تا ترتیب شروع همهٔ دستیارها و نقش هر فایل را مشخص کند.
- SESSION_LOG.md append-only باقی ماند؛ این یادداشت به انتهای آن افزوده شد.
- PROJECT_MASTER.md بازنویسی شد تا خلاصهٔ جاری و تست‌های تأییدشده/نامشخص را در یک محل نگه دارد.
- NEXT_ACTION.md با خواستهٔ ثبت‌شدهٔ کاربر همسو شد: تمرکز بعدی Product Lookup و keyword/retrieval است؛ تست Service دیگر قدم اول نیست.
- بعد از نوشتن، فایل‌ها از GitHub دوباره خوانده شدند تا ذخیره‌شدن بررسی شود.

### خلاصهٔ کلی پروژه
هدف پروژه CRM/اتوماسیون چندایجنته و عمومی روی n8n است: ورود پیام Bale، Customer State/Memory و Business Context، Request Validator، Planner/Task Generator، Query Builderهای تخصصی، Product/Service/CRM Lookup و استفاده از Google Sheets و Qdrant. مرحلهٔ کنونی کیفیت retrieval محصول است؛ معماری فعلاً نباید بازنویسی شود.

### یافته‌های فعلی مهم
- وضعیت live Product Lookup: ID `Sos2bwKzNFh1Bnoq`, active=false، چهار نود و مسیر Gateway تأیید شد. اختلاف تعداد نودهای گزارش قبلی حل شد.
- وضعیت live Product Indexer: ID `HWl3w4iMas70Owsq`, active=true.
- Execution 1888: mode=integrated/status=success، query «محصولات برند کاستروول»، filters.brand=کاسترول؛ Product_IDهای 1005، 1004 و 1008 برگشتند و برند هر سه کاسترول بود.
- با توجه به جدول کاربری 2026-10-09، چهار محصول کاسترول وجود داشتند و 1009 در خروجی 1888 نبود. این اختلاف حل نشده و علت آن از شواهد فعلی قطعی نیست.
- دادهٔ تاریخی Qdrant در 2026-10-09 چهار point داشت و 1004 با Price=950000 و Car=سمند بازگشته بود؛ بعداً تست‌های 1734–1736 برای 1004/1005/1008 و read-back موفق گزارش شدند. این شواهد ثابت نمی‌کند کل ۲۰ ردیف شیت همگام است.
- Execution 1738 از توپولوژی Agent/Tool قدیمی خطای Search Filter داشت. topology فعلی Product Lookup از Gateway استفاده می‌کند؛ آن خطای قدیمی را نباید بدون تست جدید به مسیر فعلی نسبت داد.
- Executionهای Service 1890 و 1903 برای صحت فیلتر واقعی کافی نیستند (1890 با filters خالی؛ 1903 دارای pinData). تلاش اجرای مستقیم wrapper Service Lookup هم به‌دلیل نوع Trigger توسط ابزار رد شد و execution جدیدی نساخت.
- مسئلهٔ full-sheet sync و تازگی کامل collection همچنان باز است.
- قاعدهٔ همکاری در AI_RULES ثبت شده: موضوعی که کاربر از محدودهٔ فعلی خارج کند، نباید بی‌درخواست در NEXT_ACTION یا پاسخ‌های بعدی دوباره مطرح شود.

### تصمیم و قدم بعدی
یک تست واقعی Product Lookup برای query «روغن موتور 405 10W40» با فیلترهای category=روغن موتور، car=پژو 405، brand=کاسترول انجام شود. خروجی مورد انتظار از snapshot شیت کاربر Product_ID=1009 است. قبل از اجرا مسیر caller و side effectها بررسی شوند. در صورت نبودن خروجی، Qdrant را فوراً re-index نکن؛ نخست مشخص کن تست واقعاً زنده بوده و اختلاف در retrieval/data coverage کجاست.
