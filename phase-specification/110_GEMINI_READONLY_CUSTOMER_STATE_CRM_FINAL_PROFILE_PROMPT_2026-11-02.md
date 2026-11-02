# پرامپت ممیزی aggregate و فقط‌خواندنی Customer_State / CRM_Final

**هدف:** تکمیل physical mapping فاز یک قبل از هر تغییر در Google Sheets.  
**فایل:** Bale_CRM_Test  
**تب‌های مجاز برای خواندن:** Customer_State، CRM_Final، Business_Config_Master  
**محدودیت سخت:** هیچ سلول، header، فرمول، ردیف یا tab تغییر نکند. هیچ تب جدید ساخته نشود.

## دستور اجرا برای Gemini

فقط سه تب نام‌برده را بخوان. هیچ پیام مشتری، شناسهٔ مشتری/کاربر، نام، username، متن پاسخ یا مقدار شخصی ردیف‌ها را در خروجی چاپ نکن. فقط شمارش‌های aggregate، نوع داده، وضعیت parse و مقایسهٔ تعدادها را گزارش کن. اگر چیزی از این موارد را نمی‌توانی فقط به‌صورت aggregate محاسبه کنی، بنویس «قابل تعیین نبود» و مقدار خام را نمایش نده.

### A. Customer_State

1. نام و ترتیب دقیق 58 header فعلی را فقط تأیید کن؛ اگر تغییر کرده‌اند، فهرست نام/موقعیت را بدون دادهٔ ردیف گزارش کن.
2. تعداد data row، ردیف کاملاً خالی، ردیف با User_ID خالی، تعداد User_IDهای یکتا و تعداد User_IDهایی که بیش از یک ردیف دارند را فقط به‌صورت عدد گزارش کن؛ هیچ User_ID را چاپ نکن.
3. برای duplicate pairs زیر فقط این چهار عدد را بده: هر دو پر، هر دو دقیقاً برابر، هر دو پر ولی متفاوت، فقط ستون چپ/راست پر. اگر مقایسهٔ دقیق ممکن نیست، دلیل را بگو:
   - Q Conversation_Summary ↔ AG Conversation_Summary
   - R Memory_Summary ↔ AH Memory_Summary
   - S Customer_Insights ↔ AI Customer_Insights
   - Y Last_Message_At ↔ AV Last_Message_At
   - Z Last_Response_At ↔ AW Last_Response_At
   - AA Processing_Status ↔ AY Processing_Status
   - AB Response_Status ↔ AZ Response_Status
   - AC Memory_Version ↔ AX Memory_Version
   - E Updated_At ↔ BF Updated_At
4. ستون AD با header برابر Memory_Version را جدا بررسی کن: تعداد خالی، عددی، تاریخ/زمان، متن و سایر نوع‌ها را گزارش کن؛ مقدار واقعی سلول‌ها را چاپ نکن.
5. ستون BD Contact_Preference و BE Opt_Out را بدون نمایش مقدار بررسی کن و فقط فراوانی نوع‌ها را گزارش بده: boolean، timestamp/date، text، empty، other. اگر BE timestamp است، فقط تعداد timestampها را بگو.
6. برای ستون‌های JSON/ساختاری F Profile، G Facts، H Preferences، I Needs، J Pain_Points، K Complaints، L Current_State، M Purchase_History، N Service_History، O Active_Cases، P Recent_Turns، T Open_Questions، U Priority_Signals، V Buying_Signals، W Risk_Flags و X Automation_State، برای هر ستون تعداد این گروه‌ها را گزارش کن: valid object، valid array، valid scalar/string، blank/null، malformed JSON/parse failure، non-JSON text. هیچ نمونه یا مقدار ردیف چاپ نکن.
7. برای P Recent_Turns، فقط توزیع تعداد itemها را بده: صفر، 1 تا 4، دقیقاً 5، بیشتر از 5، parse failure. همچنین تعداد itemهایی که هر دو متن customer_message و assistant_response دارند و تعداد ناقص را گزارش کن. متن‌ها چاپ نشوند.
8. برای fixed slots از AJ تا AN (Recent_Customer_Message_1..5) و AO تا AS (Recent_Assistant_Response_1..5)، فقط تعداد ردیف‌هایی را گزارش کن که هر پنج زوج کامل‌اند، بعضی زوج‌ها ناقص‌اند، یا هیچ داده‌ای ندارند.
9. برای Last_Turn_ID در AT و Last_Message_ID در AU، فقط تعداد خالی/غیرخالی و duplicate count را گزارش کن. مقدار شناسه‌ها چاپ نشوند.

### B. CRM_Final

1. نام و ترتیب دقیق 49 header فعلی و تعداد data row را تأیید کن؛ اگر تغییر کرده‌اند، فهرست جدید را گزارش کن.
2. تعداد User_ID یکتا، تعداد Turn_ID یکتا/تکراری، تعداد Inbound_Message_ID یکتا/تکراری و تعداد ردیف‌های دارای duplicate event ID را گزارش کن؛ هیچ شناسه‌ای چاپ نشود.
3. برای ستون‌های Response_Status و Processing_Status فقط شمارش هر مقدار distinct را بده؛ متن ردیف یا ID نمایش داده نشود.
4. فقط یادآوری کن که Response_Status='sent' به‌تنهایی اثبات تحویل کانال نیست. اگر Delivery_Status یا receipt مستقل در header نیست، صریحاً همین gap را گزارش کن.
5. برای فیلدهای event اصلی A:F (User_ID، Turn_ID، Inbound_Message_ID، Created_At، Customer_Message، Assistant_Response) و timestampهای AN/AO، فقط تعداد خالی/غیرخالی را بده.
6. برای Created_At، Last_Message_At و Last_Response_At فقط تعداد مقدارهای دارای timezone offset، بدون offset، date-only، blank و invalid را گزارش کن. مقدار واقعی چاپ نشود.
7. توزیع تعداد ردیف به‌ازای هر User_ID را به‌صورت aggregate بده: یک ردیف، 2 تا 5 ردیف، بیشتر از 5 ردیف. هیچ ID یا متن گفتگو نمایش داده نشود.

### C. Business_Config_Master

1. تعداد data row و تأیید headerهای 20گانه A:T را گزارش کن.
2. برای business_id فقط تعداد مقدارهای یکتا/خالی را گزارش کن؛ مقدار Business_ID یا business_name را چاپ نکن.
3. برای config_status فقط فراوانی مقدارهای distinct را گزارش کن. چون تعداد ردیف کم است، اگر گزارش مقدار خام ممکن است کسب‌وکار را شناسایی کند، فقط بگو آیا دقیقاً یک ردیف config_status برابر active وجود دارد یا خیر و آیا duplicate active وجود دارد.
4. برای domain_configs، field_mappings، relation_rules، indexer_configs و data_sources فقط تعداد JSON object/array معتبر، خالی و malformed را بده.
5. هیچ معنای جدیدی از روی نام header استنباط نکن.

## قالب خروجی

فقط سه بخش Customer_State، CRM_Final و Business_Config_Master را با جدول‌های aggregate ارائه کن. در انتها یک بخش کوتاه با عنوان «Physical mapping blockers» بساز و فقط مواردی را بنویس که از aggregateها قابل تعیین نیستند یا نیاز به تصمیم مالک دارند.

**هیچ تغییر در فایل انجام نده. هیچ tab جدیدی ایجاد نکن. هیچ مقدار خام مشتری/کاربر/پیام را چاپ نکن.**
