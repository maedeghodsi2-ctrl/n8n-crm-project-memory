# مشخصات ممیزی فقط‌خواندنی ساختار و مسیر داده‌های CRM — فاز یک

**تاریخ:** 2026-11-02  
**وضعیت:** AUDIT REQUIREMENTS ONLY — متن قابل کپی Gemini در گفتگو ارائه می‌شود و در این فایل نگهداری نمی‌شود.  
**هدف:** تعیین نگاشت فیزیکی و وابستگی‌های واقعی workbook پیش از هر تغییر یا پیاده‌سازی.

## دامنه

- فاز جاری فقط Essential State Extraction و به‌روزرسانی سریع Customer_State برای پاسخ بعدی است.
- Response Builder در T-500 بسته و freeze شده است.
- Phase 2 (استخراج کامل تاریخچه و تحلیل عمیق) و Phase 4 خارج از دامنه‌اند؛ Phase 4 نباید بررسی یا تغییر کند.
- تب‌های اصلی مورد توجه: Customer_State، CRM_Final، Business_Config_Master، Business Profile، product و Services.
- تب‌های V2، TEST، Adapter و گزارش‌های schema فقط از نظر نقش، ساختار و وابستگی بررسی می‌شوند؛ داده‌های آن‌ها synthetic/test هستند و منبع production محسوب نمی‌شوند.

## الزامات ممیزی

1. **Workbook inventory:** نام و ترتیب همه tabها، طبقه‌بندی تب‌ها، اندازه، header row، تعداد ستون/ردیف، hidden/protected state، named ranges، filters و data validationها.
2. **Schema profile:** نام دقیق و حرف ستون همه headerهای شش تب اصلی؛ تشخیص headerهای تکراری/خالی، نوع داده، فرمول و داده‌های خالی.
3. **Customer_State:** مقایسهٔ زوج‌ها و گروه‌های header تکراری؛ نوع و parseability ستون‌های JSON؛ معنای واقعی AD و BD/BE؛ سازگاری Recent_Turns با fixed slots؛ وجود User_ID تکراری و کیفیت timestampها.
4. **CRM_Final:** تفکیک event fields از snapshot/analysis fields؛ یکتایی و تکرار شناسه‌های event؛ وضعیت‌های processing/response؛ وجود یا نبود delivery receipt/status مستقل؛ completeness و ترتیب زمانی.
5. **Business_Config_Master:** تعداد configها و Business_IDهای یکتا/خالی؛ وجود دقیقاً یک config فعال برای هر Business_ID؛ parseability و ساختار objectهای تو در تو؛ شناسایی اینکه کدام بخش‌ها تنظیمات رفتاری‌اند و کدام lifecycle/config status.
6. **Cross-sheet dependencies:** فرمول‌ها، named ranges، dropdown/data validation، protected ranges و formula references که به ستون‌های مورد بررسی وابسته‌اند. گزارش باید از حذف/تغییر ستون، rename، reorder یا جابه‌جایی داده پیشگیری کند.
7. **Identity/linkage profile:** پوشش تطبیق aggregate میان Customer_State و CRM_Final بر اساس User_ID فعلی؛ تکرارها، orphanها و مواردی که به علت نبود Business_ID/Channel/Channel_Account_ID/Customer_ID قابل اتصال مطمئن نیستند.
8. **Candidate physical mapping:** برای هر فیلد canonical در Spec 109، محل فیزیکی احتمالی، evidence، confidence و وضعیت: direct candidate / conditional / ambiguous / missing / legacy read-only. Aggregate evidence به‌تنهایی مجوز نوشتن نیست.
9. **Architecture risks:** محدودیت‌های Google Sheets برای append/upsert، idempotency، هم‌زمانی چند پیام برای یک مشتری، atomic compare-and-set و retry. مواردی که از workbook قابل اثبات نیستند باید صریحاً unknown بمانند.
10. **Decision report:** مقایسهٔ گزینهٔ کم‌تغییر با گزینهٔ additive/versioned؛ پیشنهاد فقط در سطح طراحی، بدون اجرا. اولویت با کمترین ریسک مهاجرت و کمترین نیاز به تغییر آینده است.

## حریم خصوصی و اجرای فقط‌خواندنی

- هیچ سلول، header، فرمول، ردیف، named range، validation، protection یا tab را تغییر نده.
- هیچ tab یا helper formula/script جدید نساز؛ هیچ sort/filter ای که وضعیت فایل را تغییر دهد اجرا نکن.
- هیچ پیام مشتری، پاسخ، نام، username، User_ID، Turn_ID، Inbound_Message_ID، Business_ID واقعی یا مقدار شخصی را چاپ نکن.
- headerها، نام tabها، آدرس ستون/سلول، نام فیلدهای ساختاری، نوع داده و شمارش‌های aggregate مجازند.
- مقادیر حساس را فقط به صورت تعداد/درصد/وجود-عدم‌وجود گزارش کن. اگر نمی‌توانی بدون نمایش مقدار خام نتیجه بگیری، «قابل تعیین نبود» بنویس.
- فرمول‌ها را به شکل generalized و بدون literalهای واقعی یا شناسه‌ها گزارش کن.
- به هیچ وجه از اسم tab یا header به‌تنهایی معنای داده را قطعی فرض نکن.

## خروجی مورد انتظار

1. Inventory کامل workbook و دسته‌بندی تب‌ها.
2. Header map و schema profile شش تب اصلی.
3. Duplicate/header conflict و JSON/type profile.
4. Formula/dependency map بین tabها و ستون‌ها.
5. Aggregate linkage و event-lifecycle profile.
6. Canonical-to-physical candidate mapping با confidence و unresolved items.
7. Risk register شامل concurrency، idempotency، delivery evidence و tenant/channel identity.
8. دو گزینهٔ طراحی و توصیهٔ نهایی، همراه با مواردی که نیاز به تصمیم مالک دارند.

**این فایل فقط معیار ممیزی است؛ prompt قابل کپی باید در گفتگو ارائه شود، نه در GitHub. هیچ تغییری در Google Sheets مجاز نیست.**
