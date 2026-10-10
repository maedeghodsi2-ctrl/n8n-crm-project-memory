# بودجهٔ زمینه و مصرف توکن در ایجنت‌ها

آخرین وضعیت مستندشده: 2026-10-10  
هدف این سند: نگه‌داشتن زمینهٔ هر ایجنت در کمترین اندازهٔ کافی و جلوگیری از ارسال کل پروفایل/پیکربندی به هر نود. مقادیر طول پرامپت بر حسب نویسه‌اند، نه توکن؛ تعداد توکن مصرفی دقیق از این طول‌ها قابل استنتاج نیست.

## اصول طراحی

1. **یک بار آماده‌سازی، چندین بار استفاده:** در مرحلهٔ شناسایی/ثبت کسب‌وکار، منبع، mapping، شناسه، فیلترهای مجاز و قابلیت‌ها را تحلیل و در Business Config ذخیره کن. هنگام هر پیام، فقط config لازم برای کار فعلی را به مدل بده.
2. **وظیفهٔ واحد برای هر Agent:** Planner فقط دامنه‌های لازم را انتخاب می‌کند؛ Task Generator فقط task می‌سازد؛ Dependency Checker فقط direct یا CRM-assisted را تعیین می‌کند؛ Query Builder فقط درخواست بازیابیِ task تأییدشده را می‌سازد؛ Resolution فقط ارجاع تاریخی را با CRM روشن و lookupهای لازم را تولید می‌کند.
3. **زمینهٔ محدود به دامنه:** Product Query Builder فقط پیکربندی محصول را می‌گیرد؛ Service Query Builder فقط پیام و task تأییدشده را می‌گیرد؛ Resolution فقط domain فعلی + CRM و سابقهٔ مرتبط را می‌گیرد.
4. **خلاصه به‌جای تکرار:** خلاصهٔ جاری مشتری و آخرین خرید/خدمت برای تصمیم‌گیری سریع است. CRM turn log فقط وقتی جزئیات تاریخی لازم است جست‌وجو می‌شود؛ ستون‌های خلاصه‌ای که در هر ردیف مکالمه تکرار شده‌اند نباید شش بار به مدل فرستاده شوند.
5. **خروجی ساختاریافته و کم‌حجم:** هر نود فقط آنچه downstream لازم دارد برگرداند. نتایج خام تمام دامنه‌ها، payloadهای کامل Qdrant و هر ردیف CRM نباید بدون نیاز به همهٔ مراحل بعدی منتقل شوند.
6. **محدودیت نرخ، خرابی داده نیست:** خطای TPM از Groq را جدا از خطای مسیر retrieval و خطای معنایی ثبت کن؛ اجرای موازی/تکرار سریع، احتمال برخورد دوباره به TPM را بالا می‌برد.

## جریان اطلاعات پیشنهادی و وضعیت فعلی

| نود | ورودی مجاز/مفید | نباید دریافت کند | وضعیت مشاهده‌شده |
|---|---|---|---|
| Request Validator | پیام فعلی، قابلیت‌های کلی کسب‌وکار و خلاصهٔ کوتاه مشتری | payload کامل کاتالوگ یا همهٔ ردیف‌های CRM | پرامپت فعلی حدود 1,579 نویسه + system حدود 1,221 نویسه؛ در آزمون 2124 پاس شد |
| Planner Agent | پیام، فهرست دامنه‌های واقعاً قابل اجرا، 2 خودرو/چند نوبت اخیر و خلاصه/تاریخچهٔ کوتاه مرتبط | full domain schema، همهٔ mappingها و دادهٔ همهٔ دامنه‌ها | پرامپت runtime فقط business summary/available domains + compact context می‌سازد؛ system در 2026-10-10 سخت‌گیرانه‌تر شد که complementary domain فقط به درخواست صریح اضافه شود؛ اجرای تأییدی این تغییر در ID 2130 آغاز شد و نتیجه هنوز در آخرین ثبت این فایل وارد نشده |
| Task Generator Agent | پیام، خروجی Planner، config فقط برای دامنه‌های انتخاب‌شده، field mapping/indexer همان دامنه‌ها، history کوتاه و recent turns فقط برای follow-up | config و mapping دامنه‌های انتخاب‌نشده، history کامل، دادهٔ واقعی کل کاتالوگ | ورودی expression حدود 3,577 نویسه + system حدود 2,812 نویسه؛ runtime payload از قبل محدود است، اما prompt system می‌تواند در دور بعد کوتاه شود |
| Product Query Builder | پیام، User_ID، یک task تأییدشده، Product config/mappings و context خرید فقط برای ارجاع تاریخی | Service/CRM schemas کامل، کل customer history، نتایج retrieval | user template حدود 1,138 نویسه + system حدود 1,741 نویسه؛ به‌صورت دامنه‌ای محدود شده |
| Service Query Builder | پیام، یک task تأییدشده و فیلترهای همان task | اطلاعات همهٔ کاتالوگ، کل CRM، فیلترهایی که upstream تأیید نکرده | user template حدود 1,512 نویسه + system حدود 3,486 نویسه؛ system بیش از حد تکراری و یک مثال Peugeot/oil-change غیرجنریک دارد؛ هدف کاهش آن است |
| CRM Query Builder | پیام، User_ID، یک CRM task با فیلتر User_ID و مقصد موردنیاز | Product/Service catalog و full customer profile | user template حدود 290 نویسه + system حدود 3,487 نویسه؛ system طولانی‌تر از وظیفهٔ واقعی است و کاندید کاهش مستقل |
| CRM Dependency Check Agent | پیام، تسک‌های تولیدشده، قابلیت‌های domainهای انتخاب‌شده، شناسه/نام/تاریخ CRM و فقط بخش سابقه‌ای مرتبط با ارجاع | full business_config، تمام mappings/indexer config و recent turns نامرتبط | user template حدود 2,721 نویسه + system حدود 1,725؛ runtime input اکنون فقط خلاصهٔ routing capability و تاریخچهٔ محدود می‌دهد. در 2124 مسیر crm_assisted درست انتخاب شد |
| CRM Assist Query Builder | User_ID، نیازهای CRM و شناسهٔ customer | کاتالوگ Product/Service یا جواب نهایی | user template حدود 584 + system حدود 975 نویسه؛ کم‌حجم |
| Resolution Agent (Basic LLM Chain) | task جاری، فیلترهای تأییدشده، دامنهٔ مربوط + CRM، آخرین نام/تاریخ/شناسه‌های مرتبط، حداکثر دو recent turn در صورت ارجاع تاریخی | کل Customer 360، full config و همهٔ ردیف‌های CRM با فیلدهای تکراری، catalog results پیش از lookup | user template حدود 4,248 نویسه + system حدود 1,489 نویسه. خروجی JSON متنی در Execution 2122 تولید شد؛ Execution 2124 کل مسیر تا Knowledge Builder را PASS کرد بعد از اینکه Builder فیلد `text` و source-to-domain normalization را پشتیبانی کرد. در آخرین تست، CRM rows به factهای تکراری‌زدایی‌شده تبدیل شدند |
| Build Resolved Lookup Items | پاسخ Resolution، business config لازم برای domain و فیلترهای supported | full CRM turn log یا پاسخ مشتری | اکنون object/string متن را parse می‌کند، منبع نامی مثل Service را با دامنهٔ موجود در config نگاشت می‌کند و role/type را از task اصلی پر می‌کند |
| Knowledge Builder | نتایج بازیابی‌شدهٔ لازم برای کل درخواست، با مقادیر مهم و diagnostics | کل payload بی‌نیاز یا اطلاعات تکراری | فعلاً مرحلهٔ آخر retrieval است؛ پاسخ‌ساز نهایی در این فاز وجود ندارد |

## مورد واقعی مصرف توکن

Execution 2070 در Request Validator با خطای Groq TPM مواجه شد: limit=8000، used=6018، requested=4398 برای `openai/gpt-oss-120b`. این failure قبل از مسیر retrieval رخ داد؛ آن را به‌عنوان خرابی Qdrant یا داده ثبت نکن.

تست‌های متعدد مسیر اصلی در فاصلهٔ کوتاه هم prompt/context را در هر اجرا دوباره به مدل می‌فرستند و می‌توانند همین محدودیت را تحریک کنند. برای هر اصلاح، یک تست هدفمند اجرا کن؛ همزمان چند مسیر main workflow را اجرا نکن.

## معیار موفقیت برای بهینه‌سازی زمینه

- برای هر Agent، ورودی runtime شامل فقط فیلدهای لازم برای تصمیم همان نود باشد.
- فیلدهای تکراری میان ردیف‌های CRM deduplicate شوند؛ اگر لازم نیست، متن کامل پیام‌های قدیمی ارسال نشود.
- optional domains فقط با درخواست صریح یا وابستگی واقعی انتخاب شوند، نه صرفاً به‌دلیل وجود relation rule.
- یک domain غیرقابل‌اجرا یا بدون منبع از prompt حذف شود؛ از context مدل برای ساختن منبع فرضی استفاده نشود.
- نتیجهٔ تغییر با دو شاخص سنجیده شود: (الف) correctness همان task/route؛ (ب) اندازهٔ واقعی context/خروجی. کاهش تعداد نویسه‌های prompt به‌تنهایی اثبات کاهش توکن runtime نیست.
- تغییر چند پرامپت به‌طور همزمان ممنوع؛ prompt بعدی پس از تأیید قبلی کوتاه شود.

## کارهای بعدی پیشنهادی

1. نتیجهٔ Execution 2130 را بخوان؛ تأیید کن انتخاب optional product برای پیام «نام و قیمت سرویس قبلی» حذف شده یا خیر.
2. پس از تأیید، System Prompt سرویس را کوتاه و مثال ثابت Peugeot را حذف کن؛ همان مسیر Direct Service را با query representative تست کن.
3. سپس System Prompt CRM Query Builder را جداگانه کوتاه کن و فقط direct CRM را تست کن.
4. بعد از پایدارشدن نسخهٔ پایه، یک backup تازه از workflow draft بگیر. هیچ‌یک از این تغییرها را publish نکن تا کاربر صریحاً فاز انتشار را شروع کند.


## Outcome update — 2026-10-10
- Execution 2130 confirms the stricter Planner optional-domain rule: historical-service request selected required Service + CRM and no Product. Execution 2134 returned the corrected semantic query to service lookup and reached Knowledge Builder.
- Service Query Builder user prompt/system prompt: system reduced from 3486 to 1111 chars; user template reduced to 258 chars after adding User_ID explicitly. Execution 2138 validated top relevant Service_ID=2009, price 100000, but that execution occurred before User_ID was re-added to the prompt. The added User_ID is statically in the template now but is NOT TESTED yet.
- CRM Query Builder system reduced from 3487 to 905 chars. Execution 2141 passed direct CRM retrieval and preserved Last_Service_Date=2026-06-10.
- Product Query Builder system reduced from 1741 to 1196 chars, removing hard-coded brand/vehicle examples. Execution 2143 hit Groq TPD before Planner (used 199275/200000, requested965); execution 2144 hit Groq TPD at Planner (used199610, requested989). No test reached Product Query Builder; the update is NOT TESTED, not failed.
- The main draft remains inactive/unpublished, 47 nodes, versionId af3f8d8e-7655-40b8-aac4-cad5eb7b1c44. Original input restored; temporary test trigger and input adjustments removed.
- Backup refreshed/read back: backups/bale_crm_2-retrieval-baseline-2026-10-10.json.
- Next priority after quota reset: test one direct Product request for the new generic Product Query Builder; only if it passes, test one direct Service request to verify user_id=100001 is propagated. One execution at a time; stop after a further rate-limit error.
