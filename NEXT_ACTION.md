# اقدام بعدی واحد

- تاریخ: 2026-10-11
- هدف: اصلاح context برای follow-upهای کوتاه در Product Query Builder.

## آخرین شواهد
- Execution 2197: ورودی «قیمتش؟» با شش نوبت recent-turn و last_purchase موجود بود؛ Planner دامنه product را انتخاب کرد، اما Agent 1: Product Query Builder کوئری عمومی «price of the product» و filters خالی تولید کرد. Product Lookup ده کاندیدای عمومی و شامل خودرو/دسته‌های نامرتبط داد.
- علت مشخص: regex زمینهٔ Product Query Builder فقط عبارت‌های تاریخی صریح را تشخیص می‌دهد؛ «قیمتش؟» را نمی‌گیرد.
- workflow inactive/unpublished است؛ temp nodes disabled و ورودی ثابت restore شده است.

## اقدام بعدی واحد
فقط text projection در Agent 1: Product Query Builder را تغییر بده: recent turns محدود (حداکثر 3، پیام مشتری و پاسخ دستیار کوتاه) برای follow-upهای ضمیرمحور/قیمت/موجودی/کدوم/چنده و ارجاع تاریخی، و last_purchase فقط در صورت نیاز تاریخی یا follow-up که محصول مشخص در recent turns ندارد. SystemMessage را فعلاً تغییر نده. سپس ورودی «قیمتش؟» را دوباره اجرا و query/result را با Execution 2197 مقایسه کن؛ اگر همچنان query عمومی بود، در مرحلهٔ بعد فقط دستورالعمل SystemMessage را اصلاح کن.

## محدودیت‌ها
- از طریق temp caller فقط تست کن؛ بعد input را به «تعویض روغن موتور برای پژو 206» برگردان و هر دو TEMP node را disabled و read-back verify کن.
- هیچ پیام واقعی نفرست، هیچ workflow را publish نکن، هیچ ردیف Sheets/Qdrant را تغییر نده.
