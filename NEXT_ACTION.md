# اقدام بعدی واحد

- تاریخ: 2026-10-11
- هدف: کم‌کردن context غیرضروری در CRM Dependency Check بدون آسیب به تشخیص ارجاع‌های تاریخی.

## آخرین نتایج
- Execution 2188 PASS: enforcer دسته/محصول مرتبط را از relation_rules و field allowlist استخراج کرد.
- Execution 2194 PASS: rule تعویض فیلتر روغن، related_product=فیلتر روغن را به‌صورت config-driven اضافه کرد.
- Execution 2191 PASS: direct service request با Planner context gate، domain=service و همهٔ فیلترهای لازم را حفظ کرد.
- Execution 2197 PASS: follow-up «قیمتش؟» با customer context موجود، به Planner رسید و product را انتخاب کرد.
- Workflow inactive/unpublished است؛ TEMP caller nodes disabled و ورودی ثابت restore شده‌اند.

## اقدام بعدی واحد
در CRM Dependency Check Agent فقط projection بخش RELEVANT CUSTOMER HISTORY را تغییر بده:
1. داده‌های last_purchase/last_service/date/ID فقط وقتی پیام ارجاع تاریخی صریح دارد یا task config به CRM resolution نیاز دارد.
2. recent_turns برای پیام کوتاه/ارجاعی که برای فهم «قیمتش؟/همون مورد» لازم است، به‌صورت محدود حفظ شود.
3. vehicles فقط در context مرتبط با محصول/خدمت یا ارجاع تاریخی باشد.
4. routing capabilities و current task output تغییر نکند.
بعد یک تست ثابت «تعویض روغن موتور برای پژو 206» انجام بده و تأیید کن route مستقیم service باقی بماند؛ هیچ CRM Lookup واقعی یا ارسال Bale اجرا نشود.

## بعد از آن
در صورت PASS، backup sanitized کامل نسخهٔ draft جدید بگیر، checkpoint را تثبیت کن و یک گزارش نهایی PASS/PARTIAL/BLOCKED از retrieval baseline بده. Answer Multi-Agent و technical_specs خارج از این فاز هستند.
