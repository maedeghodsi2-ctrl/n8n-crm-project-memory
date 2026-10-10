# اقدام بعدی واحد

- updated_on: 2026-10-10
- ساعت ثبت دقیق: در این نوبت تأیید نشده است.
- هدف: تست مسیر اصلی caller برای اینکه Task Generator فیلترهای پشتیبانی‌شده را درست بسازد؛ بعد از تست ورودی اصلی حتماً restore شود.

## اقدام جاری: یک تست کنترل‌شدهٔ caller
- Live draft snapshot: bale_crm 2, ID 5JoiNHqrA5YFLnYS, versionId af3f8d8e-7655-40b8-aac4-cad5eb7b1c44, inactive/unpublished, 48 nodes.
- Original Edit Fields.User_Message: «باتری برای پژو 206 می‌خوام»؛ User_ID=100001؛ User_Profile=gholi. این ورودی پس از تست باید عیناً restore و read-back شود.
- Service config: filter_fields شامل category, car, related_product, specification, availability؛ optional brand؛ mapping related_product→Related_Product. Gateway exact filter related_product قبلاً PASS شده (Execution 2147).
- فقط ورودی موقت: «تعویض روغن موتور برای پژو 206». یک بار اجرای دستی روی draft؛ بررسی Task Generator، Build Final Tasks و Service Query Builder.
- معیار: Task Generator باید فیلترهای دقیق و مجاز را از پیام/task استخراج کند؛ Query Builder باید آن‌ها را بدون تغییر منتقل کند. اگر فیلتر گم شد، همان نود مسئول را مشخص کن.
- محدودیت: no publish, no outbound, no data writes. پس از تست، User_Message اصلی را restore کن و read-back بگیر.
- بعد از caller test: semantic paraphrase/fallback و سپس context/token audit. بکاپ فقط پس از معیار پایان نسخهٔ پایه.
