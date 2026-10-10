# محدوده و معیار قبولی نسخهٔ پایهٔ بازیابی اطلاعات

آخرین آزمون‌ها: 2026-10-10  
مقصود این سند: مشخص‌کردن اینکه از Qdrant در فاز فعلی چه انتظاری داریم، چه چیزی با شواهد تأیید شده و چه چیزی هنوز نباید تضمین‌شده معرفی شود. این سند شامل پاسخ‌ساز یا مسیر ارسال پیام نیست.

## 1) تعریف هدف

نسخهٔ پایه باید بتواند:
1. رکوردهای ایندکس‌شدهٔ محصول و خدمت را با شناسه و metadata صحیح نگه دارد.
2. برای سؤال‌های متنی، نامزدهای معنایی مرتبط را معمولاً در رتبه‌های ابتدایی پیدا کند.
3. هر قید صریح و پشتیبانی‌شده مثل خودرو، دسته، برند، مشخصه یا شناسه را به فیلتر دقیق تبدیل کند و آن قید را در مسیر جست‌وجو حفظ کند.
4. اگر مجموعهٔ رکوردهای منطبق با فیلتر دقیق خالی است، نتیجهٔ خالی بدهد؛ به‌جای اینکه رکورد مشابه ولی مخالف قید را جایگزین کند.
5. نتایج و عدم قطعیت را طوری برگرداند که مرحلهٔ بعد بتواند پاسخ مناسب بسازد.

## 2) مرز مسئولیت Qdrant

Qdrant دو قابلیت متفاوت را در همین مسیر فراهم می‌کند:
- **بازیابی معنایی:** نامزدها را بر اساس نزدیکی معنایی مرتب می‌کند. به‌تنهایی تضمین نمی‌کند همهٔ نتایج دقیقاً با خودرو، برند، مشخصه یا دستهٔ ذکرشده منطبق باشند.
- **فیلتر payload:** شرط‌های ساختاریافته مثل `metadata.Car` یا `metadata.Specification` را قبل/حین بازیابی اعمال می‌کند. شرط دقیق باید از درخواست تأییدشده و Business Config بیاید، نه اینکه فیلتر از متن به‌طور حدسی ساخته شود.

در تنظیم فعلی Product Indexer، جست‌وجو `limit: 10` دارد و `score_threshold` ندارد. بنابراین:
- حداکثر ۱۰ نامزد از یک جست‌وجو برمی‌گردد؛ این خروجی فهرست جامع همهٔ رکوردهای منطبق نیست.
- از semantic-only برای کشف نامزدها استفاده می‌کنیم، نه برای اثبات موجودبودن/نبودن یک رکورد دقیق.
- فعلاً حد امتیاز شباهت سراسری اضافه نمی‌کنیم؛ پیش از آن باید حداقل امتیاز مناسب برای مدل، داده و نوع پرسش با پرسش‌های برچسب‌خورده کالیبره شود.
- خواسته‌هایی مثل «تمام رکوردها»، شمارش جامع، محاسبهٔ دقیق، مرتب‌سازی/کمینه/بیشینه و گزارش‌های تراکنشی، در این نسخه تضمین نمی‌شوند و گزینهٔ مناسب‌ترشان در فاز بعد می‌تواند SQL باشد.

مرجع فنی Qdrant:
- جست‌وجو، فیلتر، تعداد نتیجه و score threshold: https://qdrant.tech/documentation/search/search/
- فیلترهای ساختاریافته: https://qdrant.tech/documentation/search/filtering/
- توصیه دربارهٔ کالیبره‌کردن score threshold: https://qdrant.tech/documentation/search-tuning/before-tuning-a-qdrant-collection/

## 3) آزمون پوشش و صحت داده — PASS برای مجموعهٔ فعلی تست

### Products
- شیت محصول در ثبت زندهٔ قبلی ۲۰ شناسهٔ `1001–1020` داشته است.
- طبق ثبت آزمون‌های قبلی، همهٔ ۲۰ شناسه مستقل read-back شده‌اند و فیلدهای مهم با شیت تطبیق داشته‌اند.
- جست‌وجوی برند کاسترول، چهار رکورد مورد انتظار `1004, 1005, 1008, 1009` را برگردانده است.
- برای این ادعا، count رسمی مستقل کالکشن از endpoint شمارش خوانده نشده؛ شاهد موجود، read-back همهٔ شناسه‌های مورد انتظار و تست‌های جست‌وجو است.

### Services — ممیزی کامل فعلی
- Execution 2101: فقط شیت خوانده شد؛ ۵۰ ردیف با شناسه‌های `2001–2050`.
- Execution 2102: کالکشن `services` با scroll خوانده شد؛ ۵۰ نقطه، `next_page_offset=null`.
- شناسه‌های شیت و Qdrant با هم مقایسه شدند: شناسهٔ جاافتاده، شناسهٔ اضافه یا ID تکراری پیدا نشد.
- برای تمام ۵۰ رکورد، این ۱۱ فیلد دقیقاً مقایسه شد: `Service_ID, Name, Category, Car, Related_Product, Brand, Specification, Price, Duration, Availability, Description`.
- نتیجه: صفر رکورد با اختلاف؛ PASS.
- این ممیزی فقط خواندنی بود. در اجرای 2102 نودهای `Default Data Loader Service`, `HTTP Gemini Service`, `Merge Service`, `HTTP Qdrant Service` و loop ایندکس اجرا نشدند. پس هیچ upsert یا تغییر داده‌ای در این ممیزی انجام نشد.
- مسیر موقت ممیزی حذف شد و اتصال اصلی `Get Service Rows → Loop Service Rows (Batch 2)` بازگردانده و با read-back تأیید شد.

توجه: Service Dataset این پروژه دادهٔ آزمایشی است؛ PASS پوشش آن به معنای آماده‌بودن اطلاعات تجاری واقعی نیست.

## 4) تست‌های semantic-only — سنجش رتبه‌بندی، نه تطابق دقیق

### Products
| Execution | Query | نتیجهٔ مشاهده‌شده | ارزیابی |
|---|---|---|---|
| 2093 | برای پژو 206 چه روغن موتوری دارید؟ | چهار روغن 206 در رتبه‌های 1–4؛ بعدتر روغن 207/405 و فیلتر نیز برگشته‌اند | رتبهٔ اول مرتبط؛ بدون فیلتر نتایج مشابه ولی خارج از قید هم وجود دارد |
| 2094 | محصولات برند کاسترول | چهار محصول کاسترول در رتبه‌های 1–4؛ نتیجهٔ نامرتبط از رتبهٔ 5 | رتبه‌بندی مناسب برای این پرسش در مجموعهٔ فعلی |
| 2096 | فیلتر هوای مناسب پژو 405 | فیلتر هوای 405، شناسهٔ 1013، رتبهٔ 1 | رتبهٔ اول درست |
| 2097 | باتری 55 آمپر برای پژو 206 | باتری 206، شناسهٔ 1016، رتبهٔ 1؛ باتری 207، شناسهٔ 1017، رتبهٔ 2 | رتبهٔ اول درست؛ خودرو باید hard filter باشد |
| 2098 | لنت ترمز جلو برای پژو 206 | لنت 206، شناسهٔ 1019، رتبهٔ 1؛ لنت 207، شناسهٔ 1020، رتبهٔ 2 | رتبهٔ اول درست؛ خودرو باید hard filter باشد |

### Services
| Execution | Query | نتیجهٔ مشاهده‌شده | ارزیابی |
|---|---|---|---|
| 2095 | تعویض روغن موتور برای پژو 206 | شناسه‌های 2001 و 2002، دو مشخصهٔ مربوط به پژو 206، رتبه‌های 1–2 | نامزدهای اول درست؛ نتایج هم‌معنا ولی خارج از خودرو/نوع هم پایین‌ترند |
| 2100 | تعویض فیلتر هوا برای پژو 206 | خدمت 2009 برای پژو 206 رتبهٔ 1 | رتبهٔ اول درست |
| 2099 | تعویض فیلتر هوا برای پژو 405 | نتایج اول شامل خدمات فیلتر 207/206 و فیلتر روغن 405 بود | جست‌وجوی معنایی بدون فیلتر، خدمت اشتباه را پیشنهاد می‌کند؛ در کاتالوگ فعلی خدمت فیلتر هوای 405 وجود ندارد، پس باید قید دقیق را اعمال کرد و نتیجهٔ خالی گرفت |

نتیجه: برای پرسش‌های دارای قید صریح، semantic-only به‌تنهایی معیار قبول نیست. پاسخ قابل اتکا باید قیدهای پشتیبانی‌شده را به فیلتر ساختاریافته تبدیل کند.

## 5) تست‌های فیلتر دقیق — PASS

| Execution | شرایط فیلتر | شناسه‌های برگشتی | انتظار |
|---|---|---|---|
| 2105 | Product: `category=روغن موتور`, `car=پژو 206` | 1001, 1006, 1004, 1005 | چهار روغن 206؛ بدون خودرو/دستهٔ دیگر |
| 2106 | Service: `category=تعویض و سرویس`, `car=پژو 206`, `related_product=روغن موتور` | 2001, 2002 | فقط دو سرویس تعویض روغن موتور برای 206 |
| 2107 | Service: `category=تعویض و سرویس`, `car=پژو 405`, `related_product=فیلتر هوا` | صفر نتیجه | درست: کاتالوگ فعلی خدمت منطبق ندارد؛ نباید خدمات 206/207 برگردد |
| 2076 | Service: دستهٔ تعویض و سرویس + خودرو 206 + مشخصه 10W40 | 2002 | یک رکورد دقیق (قیمت 250000، مدت 30 دقیقه، موجود) |

تست‌های قدیمی‌تر 1928/1929 نیز فیلتر برند کاسترول و ترکیب دسته/خودرو/برند را برای محصولات تأیید کردند.

## 6) معیار قبولی نسخهٔ پایه

برای بستن فاز retrieval، همهٔ موارد زیر باید پاس باشند:
1. پوشش index: همهٔ شناسه‌های منبع در نمونهٔ آزمایشی وجود داشته باشند؛ هیچ ID اضافه/جاافتاده یا metadata مهم متفاوت نباشد.
2. semantic smoke suite: پرسش‌های برچسب‌خوردهٔ فعلی، نامزد درست را در رتبه‌های ابتدایی بیاورند؛ queryهایی که واقعاً رکورد منطبق ندارند با جست‌وجوی unfiltered تشخیص داده نشوند.
3. exact-filter suite: هر شرط صریح و پشتیبانی‌شده به فیلتر دقیق تبدیل شود، همهٔ نتایج تمام شرط‌ها را رعایت کنند، و نبودن نتیجه باعث حذف فیلتر نشود.
4. ورودی غیرقابل‌شناسایی یا سابقهٔ مبهم، به ID یا مشخصهٔ ساختگی تبدیل نشود.
5. مسیرهای direct Product, direct Service, direct CRM و CRM-assisted هر کدام با ورودی نماینده در caller تا خروجی Knowledge Builder تست شوند.
6. این تست‌ها فقط شاخهٔ retrieval/Knowledge Builder را می‌بندند؛ هنوز صحت پاسخ نهایی مشتری، ارسال Bale، همهٔ پیام‌های آزاد، همهٔ کسب‌وکارها یا SQL را اثبات نمی‌کنند.

## 7) وضعیت فعلی — آخرین نتیجه

- پوشش داده‌های Product: PASS طبق ممیزی قبلی؛ شناسه‌های 1001–1020 جداگانه read-back شدند و فیلدهای مهم با شیت تطبیق داشتند. چهار رکورد کاسترول 1004، 1005، 1008، 1009 در query برند برگشتند؛ count رسمی مستقل collection این ادعا را تکمیل نکرده است.
- پوشش داده‌های Service: PASS، Executionهای 2101/2102؛ تمام 50 شناسهٔ 2001–2050 و 11 فیلد مهم با منبع برابر بود؛ هیچ شناسهٔ جاافتاده/اضافه/تکراری یا اختلاف فیلد وجود نداشت.
- Semantic-only ranking: smoke suite در 2093–2100 نشان داد نامزد مرتبط معمولاً رتبهٔ اول است، اما نامزدهای مشابهِ خارج از قید هم می‌توانند پایین‌تر برگردند. برای قید صریح و اثبات نبود match از فیلتر دقیق استفاده کن.
- Exact filters: PASS در 2105–2107 و 2076؛ شامل صفر نتیجهٔ صحیح برای حالت بدون رکورد منطبق.
- Direct Service: Execution 2138 تا Knowledge Builder موفق بود؛ Service_ID=2009 برای تعویض فیلتر هوای پژو 206 با قیمت 100000 رتبهٔ اول شد. User_ID در همان اجرا خالی بود؛ prompt اصلاح شده تا User_ID را عبور دهد، اما این تغییر نهایی هنوز تست نشده است.
- Direct CRM: PASS، Execution 2141؛ فقط CRM انتخاب شد و Last_Service_Date=2026-06-10 تا Knowledge Builder حفظ شد.
- CRM-assisted Service: PASS مسیر، Execution 2134؛ query «تعویض روغن» و filter خودرو 206 به Service Lookup رفت و نتایج به Knowledge Builder رسید. تشخیص اینکه variant تاریخی 10W40 بوده یا 5W30 همچنان PARTIAL است.
- Planner optional-domain selection: PASS، Execution 2130؛ برای درخواست سرویس تاریخی، Product غیرضروری اجرا نشد.
- Product Query Builder prompt تازه: NOT TESTED؛ Execution 2143 با TPD limit پیش از Planner متوقف شد و Execution 2144 در Planner هم با TPD متوقف شد. این دو execution به Product Query Builder یا Qdrant نرسیدند و خرابی retrieval نیستند.
- محدودیت‌های پذیرفته‌شده: limit=10، نبود تضمین exhaustive با semantic search، نبود SQL برای محاسبه/مرتب‌سازی/گزارش تراکنشی. این موارد نباید با تضعیف فیلترهای صریح پنهان شوند.
- وضعیت فعلی: دو prompt change هنوز به تست تأییدی نیاز دارند؛ بعد از reset quota هر بار فقط یک اجرا، بدون parallel/retry پی‌درپی.

## Addendum — baseline audit and caller routes (2026-10-10)
- technical_specs remains FUTURE / OUT OF CURRENT SCOPE per user correction. This does not block retrieval baseline completion.
- Service source/index coverage — PASS: Execution 2101 read 50 rows (Service_ID 2001–2050); Execution 2102 scrolled 50 Qdrant points with no next offset. All 11 key fields matched, no missing/extra/duplicate IDs; read-only audit only.
- Semantic-only smoke suite: executions 2093–2100. Queries with matching records generally ranked a relevant candidate first; 2099 proved that a query with no exact service match can still return semantically similar offers. Do not use semantic-only as exact compatibility proof.
- Exact-filter suite — PASS: executions 2105–2107 plus 2076; explicit car/category/related-product/specification constraints were enforced, including the correct zero-result negative case.
- Direct Service caller — PASS path: Execution 2138 returned Service_ID=2009 (air-filter replacement for Peugeot 206, Price=100000) first. At that time the Service Query Builder output had blank user_id; the prompt was updated to carry User_ID, but that exact change remains NOT TESTED due model quota.
- CRM-assisted Service — PASS path: Execution 2134 sent semantic query “تعویض روغن” and filter car=پژو 206 to service lookup and Knowledge Builder. Historical variant remains PARTIAL: 10W40/5W30 are both candidates because CRM has no unique historical spec/ID.
- Direct CRM — PASS: Execution 2141 routed the independent last-service-date question to CRM only and preserved Last_Service_Date=2026-06-10.
- Planner optional-domain selection — PASS: Execution 2130 did not launch optional Product Lookup for a service-only historical request; only Service+CRM were needed.
- Updated Product Query Builder system prompt — NOT TESTED: Execution 2143 failed before Planner at Groq TPD (limit 200000, used 199275, requested 965); execution 2144 failed at Planner (used 199610, requested 989). Neither execution reached Product Query Builder or Qdrant; do not classify them as retrieval failures.
- Latest draft at time of backup: versionId=af3f8d8e-7655-40b8-aac4-cad5eb7b1c44, 47 nodes, inactive/unpublished, original Edit Fields input restored, no TEMP/Final Response/structured parser nodes. Backup refreshed and read back at backups/bale_crm_2-retrieval-baseline-2026-10-10.json.
- Baseline can be considered close to a usable retrieval harness for the current synthetic datasets, but two changed Query Builder prompts still require one controlled test each when quota resets. After that, review the baseline with user before starting the next phase.
