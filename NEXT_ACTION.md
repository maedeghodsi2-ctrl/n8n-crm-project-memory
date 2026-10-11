# اقدام بعدی واحد

- تاریخ: 2026-10-11
- هدف: تأیید تغییر context gate در Planner و برگرداندن caller test به حالت امن.

## نتیجهٔ اخیر
- Execution 2188 PASS برای deterministic relation filter enforcement: فیلترهای category/car/related_product تا Query Builder و Knowledge Builder حفظ شدند.
- Planner Agent text projection برای کاهش context غیرضروری تغییر کرده و Execution 2191 با ورودی ثابت شروع شده است. آخرین وضعیت running است؛ هنوز output نودها در دسترس نبود.
 
## اقدام بعدی واحد
همان Execution 2191 را تا خروجی نهایی پیگیری کن. معیار قبولی: Request Validator=planner/business_request، Planner required_domains=[service], optional_domains=[]، Task Generator و Enforce Configured Relation Filters با category=تعویض و سرویس، car=پژو 206، related_product=روغن موتور، Query Builder فیلترها را حفظ کند و اجرا به Knowledge Builder برسد. پس از نتیجه، TEMP Caller Test Trigger و TEMP Caller Test Input را disabled کن و read-back بگیر؛ workflow نباید publish شود.

## پس از قبولی
- تست کوتاه context برای یک follow-up/history درخواست انجام بده تا Planner context gate فقط پیام‌های واضح را بدون history خلاصه کند؛ اگر روش تست caller قابل استفاده است، پس از تغییر موقت حتماً به ورودی ثابت بازگردان.
- سپس ممیزی متمرکز context روی CRM Dependency Check Agent (برای ارجاع تاریخی) انجام بده. PASSهای Product/Service retrieval و parity را تکرار نکن.
- پس از جمع‌شدن retrieval baseline، backup sanitized جدید بگیر و گزارش PASS/PARTIAL/BLOCKED بده. پاسخ‌ساز Multi-Agent و Bale send path خارج از این فاز هستند.
