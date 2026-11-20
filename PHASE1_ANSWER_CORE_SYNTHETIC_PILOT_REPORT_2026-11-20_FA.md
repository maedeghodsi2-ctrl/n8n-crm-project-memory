# گزارش تکمیل هستهٔ پاسخ‌ساز — محیط آزمایشی مصنوعی

**تاریخ:** 2026-11-20  
**وضعیت:** محیط تست مستقل ساخته و اجرا شده؛ فقط Synthetic / Manual / No Send؛ اتصال عملیاتی به منبع کسب‌وکار انجام نشده است.

## 1. هدف و مرز کار

برای حرکت به سمت نسخهٔ اولیهٔ قابل آزمایش، یک محیط مستقل از Workflow اصلی ساخته شد تا هستهٔ شش‌نقشی Answer Core با قراردادهای فعلی Phase 1 / Phase 4 روی ورودی‌های ساختگی اجرا شود. این کار معماری مشترک یا gateهای فیزیکی A/B/C/D را جایگزین نمی‌کند.

- Workflow: `TEMP - Answer Core Pilot (Synthetic / No Send)`
- ID: `SOCV6GS0ZXJKUJTj`
- نسخهٔ نهایی فعلی: `40ea54f6-33a7-4219-aac9-48ca95c5ef37`
- n8n project: `Eren work` (personal project)
- تعداد نود: 19؛ چهار گروه canvas؛ تنها Trigger، Manual است.
- شش نقش Groq به شش Credential مستقل و موجود متصل شده‌اند؛ هر شش مدل `openai/gpt-oss-120b` هستند.
- وضعیت: `active=false` و `activeVersionId=null`؛ منتشر نشده است.
- Fixture نهایی به سناریوی پایهٔ ساختگی Product + Service بازگردانده شده است.

**دقت دربارهٔ ارتباط بیرونی:** اجرای شش نقش از API مدل‌های Groq استفاده می‌کند؛ بنابراین درخواست‌های مدل به Groq ارسال شده‌اند، اما ورودی‌ها و رکوردهای استفاده‌شده در این اجراها کاملاً ساختگی بوده‌اند. در Workflow هیچ نود Google Sheets، PostgreSQL، Qdrant، HTTP Request، Webhook، Execute Workflow، Data Table، Provider، Bale یا Send وجود ندارد. هیچ دادهٔ واقعی مشتری، موجودی، قیمت، پیام یا منبع کسب‌وکار به Groq فرستاده نشده است.

## 2. اجزای استفاده‌شده از Answer Core

- Build Answer Context
- Customer State & Style Analyst
- CRM Question Prioritizer
- Product Evidence Analyst
- Service Evidence Analyst
- Merge Answer Analyses
- Build Response Planning Context
- Response Strategy Agent
- Build Response Writer Context
- Response Writer Agent
- Response Guard

منطق context budget، قراردادهای ورودی/خروجی، evidence ledger، تفکیک retrieval status از missing attribute، قواعد CRM question، قواعد source conflict و Guard از Workflow اصلی برداشته شده‌اند. تغییرات این نسخه فقط در محیط آزمایشی اعمال شده‌اند؛ Workflow اصلی و نودهای آن تغییر نکرده‌اند.

## 3. تست‌های مصنوعی اجراشده

| سناریو | Execution | نتیجه |
|---|---:|---|
| پاسخ کامل Product + Service | 5158 | PASS؛ پاسخ فارسی، وضعیت complete و Guard=passed |
| پیام صرفاً سلام | 5150 | PASS؛ پاسخ کوتاه «سلام، در خدمتم.»؛ Guard=passed |
| شکایت باز + سؤال factual قیمت | 5151 | PASS؛ قیمت منبع پاسخ داده شد؛ فروش/پیشنهاد حذف شد؛ complaint_suppression_applied=true؛ Guard=passed |
| نبودن فیلدهای Price و Inventory در رکورد موجود | 5149 | PASS؛ unable_to_verify و هر دو درخواست unresolved؛ هیچ قیمت/موجودی ساخته نشد؛ incomplete_coverage اشتباهاً اضافه نشد |
| جست‌وجوی Product بدون نتیجه | 5140، 5142 | PASS؛ نبود نتیجه به معنی ناموجود بودن تلقی نشد؛ سؤال برند جایگزین ساخته نشد؛ فشار فروش none |
| بازیابی ناقص، 1 از 2 رکورد | 5152 | PASS؛ مقدار رکورد بازگشتی حفظ شد، وضعیت partial شد و Guard ناقص‌بودن پوشش را افشا کرد |
| Service Duration موجود، Availability مفقود | 5153 → 5154 | ابتدا تکرار alias در unresolved کشف شد؛ اصلاح شد؛ اکنون فقط `service_availability` unresolved می‌ماند، مدت پاسخ داده می‌شود و رزرو حدس زده نمی‌شود |
| دو قیمت متعارض بدون precedence | 5155 | PASS؛ هر دو مقدار فقط به‌عنوان تعارض گزارش شدند؛ قیمت قطعی انتخاب نشد؛ پاسخ partial/unresolved، بدون سؤال برند و با واحد `credits` دقیقاً یک‌بار؛ Guard=review_required با `requested_field_conflict_preserved` |
| تکرار نهایی سناریوی پایه پس از اصلاحات | 5158 | PASS؛ Guard=passed |

در سناریوهای empty، missing-field، partial coverage و conflicting source، `review_required` رفتار مورد انتظار Fail-Closed است؛ معنی آن شکست اجرای Workflow نیست، بلکه جلوگیری از اعلام پاسخ قطعی در نبود شواهد کافی است. تست‌ها Synthetic Reference هستند و هیچ‌کدام تأییدکنندهٔ دسترسی یا صحت منبع واقعی نیستند.

## 4. اصلاحات انجام‌شده در محیط آزمایشی

1. نبودن یک فیلد در رکورد از ناقص بودن پوشش جست‌وجو جدا شد؛ برای Price/Inventory مفقود، فقط `requested_field_missing_from_source` ثبت می‌شود.
2. در خروجی‌های بدون نتیجه، سؤال برند/جایگزین برای جبران خطای سیستم ساخته نمی‌شود؛ Guard نبود نتیجه را به موجود نبودن کالا تبدیل نمی‌کند.
3. هنگام شکایت باز، پاسخ factual حفظ می‌شود ولی فروش و پیشنهاد خرید suppress می‌شود.
4. تشخیص تعارض مقدارهای یک فیلد، پاسخ را partial و unresolved می‌کند و از انتخاب دلخواه یک مقدار جلوگیری می‌کند.
5. نرمال‌سازی واحد قیمت در Guard idempotent شد تا واحد دوبار به مبلغ اضافه نشود.
6. برای Availability سرویس، aliasهای هم‌معنی در unresolved به یک شناسهٔ canonical تبدیل شدند.
7. prompt نویسنده برای کوتاه‌تر کردن برچسب‌های تکراری بهبود یافت؛ تکرار خود مقدار گرانروی که از قبل داخل نام محصول است هنوز یک مورد جزئیِ قابل اصلاح در iteration بعدی است.

## 5. آنچه هنوز برای شروع آزمایش با کسب‌وکار واقعی آماده نیست

این محیط تست، اتصال به A001 یا هر کسب‌وکار واقعی نیست. موارد زیر هنوز پیاده‌سازی یا اثبات نشده‌اند:

- Tenant identity معتبر و Trusted Context از Registry/Control Plane؛
- خواندن واقعی Product/Service/CRM از Source Binding معتبر؛
- Config revision فعال و Money Unit Profile / evidence تأییدشده؛
- tenant-safe Catalog Search و Qdrant projection؛
- Customer State commit، event transaction و استخراج/به‌روزرسانی پایدار CRM؛
- Outbox و Gateway/Ingress واقعی؛
- دریافت/ارسال از کانال Bale یا Provider.

## 6. gateهای باقی‌مانده و مسیر بعدی

گزارش و فهرست تصمیم‌های یک‌جای مالک پلتفرم در `PHASE1_PHASE4_PLATFORM_OWNER_RELEASE_DECISION_PACKET_V1_2026-11-19.md` باقی می‌ماند. این packet صریحاً می‌گوید پیشنهادهای آن approval محسوب نمی‌شوند و هنوز اجرای فیزیکی A/B/C مجاز نشده است. موارد مهم شامل Business_ID issuer/import و قواعد lifecycle، مقادیر/Bootstrap نگهداری M005، migration identity و role matrix، منبع اصلی Config و JSON schemas/Status، مالکیت و manifest منبع A001، Google principal/Reader ACL، field/External-AI allowlists، Qdrant tenant cutover، و قرارداد Price_Currency_Unit و شواهد آن هستند.

پس از ثبت صریح همان تصمیم‌ها، ترتیب مشترک حفظ شود:

1. Package A: Registry + M005 + lifecycle + M006 طبق migration manifest تأییدشده.
2. Package B: Config revision engine و schema/CAS synthetic tests.
3. Package C1: Source Connection/Binding در حالت PENDING_VERIFICATION/disabled با verifier محدود.
4. Package D: اثبات source و Money Unit Profile/evidence و adapter/Guard.
5. فعال‌سازی Config واقعی با expected-current CAS فقط پس از تأیید Money Unit.
6. Package C2: Resolver/Source Sync/Qdrant فقط پس از Config و Binding معتبر.
7. سپس طرح جداگانهٔ اتصال Answer Core به Gateway، Customer State، persistence و Outbox.
8. Provider receive/send آخرین gate مستقل است.

## 7. عدم تغییرات و وضعیت Workflow اصلی

- `bale_crm 2` (ID `5JoiNHqrA5YFLnYS`) در بازخوانی همین جلسه: 79 نود، نسخهٔ draft `29891f5a-6702-43e5-a485-e6567da7a465`، `active=false` و `activeVersionId=null`. هیچ نود/اتصال/credential/setting آن تغییر نکرد و اجرا نشد.
- Phase 4 همچنان paused است؛ این کار به Agent یا Workflow فاز 4 دست نزد.
- هیچ Sheet، Customer_State، منبع قیمت/موجودی، دیتابیس، migration، role/grant، Qdrant، Provider/Bale، Docker، deployment یا مجوز واقعی تغییر نکرد.
- فقط Workflow جداگانهٔ synthetic pilot ایجاد و اصلاح شد و 6 نقش Groq با دادهٔ ساختگی اجرا شدند.
- هیچ Acceptance ID از TEST_INDEX یا T-series ایجاد/تغییر نکرده است؛ Execution IDهای فوق شناسه‌های اجرای n8n هستند.

**نتیجه:** هستهٔ پاسخ‌ساز در یک محیط آزمایشی مستقل با fixtureهای مصنوعی اجراپذیر شده و مهم‌ترین رفتارهای complete، greeting، complaint suppression، missing field، empty result، incomplete coverage، service availability و conflicting source به‌صورت محدود آزمایش شده‌اند. این یک نقطهٔ شروع معتبر برای توسعهٔ تدریجی است؛ هنوز pilot متصل به منبع یا کانال واقعی نیست.
