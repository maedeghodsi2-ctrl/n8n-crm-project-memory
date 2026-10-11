# اقدام بعدی واحد

- تاریخ: 2026-10-11
- هدف: تأیید relation-filter enforcer روی ruleای با دستهٔ مقصد متفاوت، برای سنجش generic بودن.

## آخرین نتایج
- Execution 2200 PASS: direct service query به مسیر direct رفت؛ category/car/related_product حفظ شدند؛ به Knowledge Builder رسید.
- Context JSON در ورودی‌های Validator/Planner/CRM Dependency برای همین درخواست از 2005 به 327 کاراکتر کاهش یافته؛ با Task Generator، چهار dynamic JSON payload از 4596 به 2613 کاراکتر رسیده‌اند. این character proxy است، نه token count.
- Full sanitized draft backup: backups/bale_crm_2_retrieval_baseline_context_gated_2026-10-11.json. Workflow inactive/unpublished، TEMP nodes disabled.

## اقدام بعدی واحد
با همان caller test، پیام را موقتاً به «نصب باتری برای پژو 206» تغییر بده و یک execution بگیر. Expected: Planner انتخاب service را انجام دهد؛ Enforce Configured Relation Filters بر اساس relation rule باتری، category=نصب و تعویض و related_product=باتری را اضافه/حفظ کند؛ car=پژو 206 نیز باقی بماند؛ Query Builder این سه filter را بدون تغییر عبور دهد و اجرا تا Knowledge Builder برسد. پس از پایان، input اصلی را restore کن، TEMP caller nodes را disabled و read-back تأیید کن.

## محدودیت
این فقط آزمون retrieval/rule mapping است؛ سراغ CRM-assisted history نمی‌رویم چون تست نهایی آن به دادهٔ واقعی CRM موکول شده است. هیچ publish یا ارسال Bale انجام نشود.
