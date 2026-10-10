# اقدام بعدی واحد

- updated_on: 2026-10-10
- هدف: پس از reset سهمیهٔ مدل، تأیید دو اصلاح کوچک در Query Builder با اجرای واقعی؛ سپس مرور baseline با کاربر.

## شواهد PASS — بدون تکرار
- Product/Qdrant: همهٔ شناسه‌های 1001–1020 مستقل read-back شدند؛ برند کاسترول چهار رکورد 1004، 1005، 1008 و 1009 را برگرداند.
- Service coverage: executions 2101/2102، تمام 50 شناسهٔ Service_ID 2001–2050 و 11 فیلد کلیدی با شیت برابر؛ بدون missing/extra/duplicate.
- Semantic smoke suite: 2093–2100؛ top candidate در سناریوهای matchدار مرتبط بود؛ در query بدون match دقیق، نامزدهای مشابه نادرست پایین‌تر ظاهر شدند.
- Exact filters: executions 2105–2107 و 2076 PASS، از جمله صفر نتیجهٔ صحیح برای حالت بدون match.
- Direct Service: Execution 2138، Service_ID=2009 و قیمت 100000 در رتبهٔ اول؛ این اجرا پیش از اصلاح User_ID prompt انجام شد.
- Direct CRM: Execution 2141، Last_Service_Date=2026-06-10 تا Knowledge Builder حفظ شد.
- CRM-assisted Service: Execution 2134، query «تعویض روغن» + فیلتر خودرو 206 تا Knowledge Builder رسید؛ هویت دقیق variant تاریخی هنوز partial است.
- Planner optional routing: Execution 2130، Product غیرضروری حذف شد و فقط Service+CRM اجرا شدند.

## اقدام بعدی
وقتی سهمیه در دسترس شد، دو تست LLM را به‌ترتیب و جداگانه بگیر:
1. محصول: «برای پژو 206 روغن موتور کاسترول می‌خوام». تأیید کن Product Query Builder عمومی‌شده query و approved filters را نگه می‌دارد و مسیر تا Knowledge Builder موفق است.
2. خدمت: «برای پژو 206 تعویض فیلتر هوا انجام می‌دید؟ قیمتش چقدره؟». تأیید کن Service Query Builder خروجی user_id=100001 دارد و Service_ID=2009 در رتبهٔ اول است.
اگر سهمیه هنوز محدود بود، یک بار BLOCKED ثبت کن و تکرار نکن. پس از PASS هر دو، baseline را با کاربر مرور کن؛ publish نکن و پاسخ‌ساز/aggregation/outbound اضافه نکن.

## محدودهٔ ثابت
- technical_specs طبق گفتگوهای قبلی برای آینده در نظر گرفته شده؛ در فاز فعلی مانع یا سؤال باز نیست.
- CRM-assisted Product/Service ممکن است به دلیل نبود شناسه/مشخصه در تاریخچه چند نامزد برگرداند؛ هرگز ID یا variant قطعی جعل نکن. مدل دادهٔ پیشنهادی در docs/CRM_DATA_MODEL.md است، فعلاً پیاده‌سازی/مهاجرت نکن.
- Qdrant semantic-only برای قیدهای دقیق یا جست‌وجوی کامل کافی نیست؛ فیلترهای payload را حفظ کن. SQL برای محاسبه/مرتب‌سازی/گزارش تراکنشی، فاز آینده است.
- Live draft: bale_crm 2, ID=5JoiNHqrA5YFLnYS, versionId=af3f8d8e-7655-40b8-aac4-cad5eb7b1c44, 47 nodes, active=false, activeVersionId=null, original Edit Fields input restored, no TEMP nodes/final answer.
- Backup: backups/bale_crm_2-retrieval-baseline-2026-10-10.json; pre-generic reference: backups/bale_crm_2-pre-genericization-2026-10-10.json.
- No publish, real outbound message, Google Sheets write or Qdrant write in this session.
