# اقدام بعدی واحد

- updated_on: 2026-10-10
- هدف: بعد از بازشدن سهمیهٔ Groq، دو تغییر کوچک Query Builder را با دو تست کنترل‌شده تأیید کن؛ سپس baseline retrieval را با کاربر مرور کن.

## شواهد تثبیت‌شده — دوباره اجرا نکن
- Product/Qdrant: تمام شناسه‌های 1001–1020 مستقل read-back شدند؛ query برند کاسترول چهار رکورد 1004، 1005، 1008 و 1009 را برگرداند.
- Service parity: Executionهای 2101/2102؛ تمام 50 شناسهٔ 2001–2050 با 11 فیلد کلیدی تطبیق داشتند؛ صفر missing/extra/duplicate یا mismatch. بررسی read-only بود.
- Semantic-only smoke tests: executions 2093–2100؛ نامزد مرتبط معمولاً رتبهٔ اول بود، اما وقتی رکورد دقیق وجود ندارد، نتایج مشابه نامرتبط نیز ممکن‌اند.
- Exact filters: executions 2105–2107 و 2076 PASS؛ فیلتر خودرو/دسته/مشخصه حفظ شد و حالت بدون رکورد منطبق به‌درستی صفر نتیجه داد.
- Direct Service: Execution 2138؛ Service_ID=2009 با قیمت 100000 رتبهٔ اول بود. این اجرا پیش از اصلاح user_id در پرامپت انجام شد.
- Direct CRM: Execution 2141؛ Last_Service_Date=2026-06-10 تا Knowledge Builder حفظ شد.
- CRM-assisted Service: Execution 2134؛ query «تعویض روغن» و فیلتر خودرو 206 تا Knowledge Builder رسید؛ variant تاریخی 10W40/5W30 هنوز یکتا نیست.
- Planner optional-domain routing: Execution 2130؛ برای درخواست سرویس تاریخی محصول اختیاری حذف شد.

## اقدام جاری واحد: تأیید نهایی دو تغییر Query Builder
بعد از reset سهمیه، این دو تست را به‌ترتیب اجرا کن؛ اجرای موازی نساز:
1. ورودی محصول: «برای پژو 206 روغن موتور کاسترول می‌خوام». Product Query Builder جدید باید query و approved filters را حفظ کند و مسیر Product Lookup تا Knowledge Builder موفق شود.
2. ورودی خدمت: «برای پژو 206 تعویض فیلتر هوا انجام می‌دید؟ قیمتش چقدره؟». Service Query Builder باید user_id=100001 را برگرداند و Service_ID=2009 در رتبهٔ اول باشد.
اگر سهمیه هنوز محدود بود، پس از یک شکست rate-limit متوقف شو و BLOCKED ثبت کن. بعد از PASS هر دو، baseline را با کاربر مرور کن؛ workflow را publish نکن.

## دامنه و محدودیت‌ها
- technical_specs در گفتگوهای قبلی برای آینده در نظر گرفته شده؛ نه مانع این فاز است و نه سؤال باز.
- CRM-assisted Product/Service ممکن است به دلیل نبود شناسه/مشخصهٔ تاریخی چند نامزد بدهد؛ ID یا variant قطعی جعل نکن. مدل دادهٔ پیشنهادی در docs/CRM_DATA_MODEL.md ثبت شده، فعلاً schema یا شیت مهاجرت داده نشود.
- Qdrant semantic-only برای قیدهای دقیق یا گزارش/مرتب‌سازی جامع تضمین ندارد؛ exact filters حفظ شوند. SQL برای محاسبه/مرتب‌سازی/گزارش تراکنشی در آینده بررسی می‌شود.
- Live draft: bale_crm 2, ID=5JoiNHqrA5YFLnYS, versionId=af3f8d8e-7655-40b8-aac4-cad5eb7b1c44, 47 nodes, active=false, activeVersionId=null; ورودی اصلی برگشته، TEMP nodes و Final Response Generator وجود ندارند.
- Backup: backups/bale_crm_2-retrieval-baseline-2026-10-10.json. نسخه قبل از genericization در backups/bale_crm_2-pre-genericization-2026-10-10.json.
- هیچ پاسخ‌ساز نهایی، aggregation یا outbound ساخته نشود مگر در فاز بعد با برنامه‌ریزی صریح کاربر.
