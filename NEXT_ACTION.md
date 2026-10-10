# اقدام بعدی واحد

- updated_on: 2026-10-10
- ساعت ثبت دقیق: در این نوبت تأیید نشده است.
- هدف: رفع مانع اعتبار تست caller؛ خروجی Edit Fields باید با پارامتر زنده مطابقت داشته باشد.

## اقدام جاری: بررسی pinned/stale data در Edit Fields از داخل n8n UI
- Live baseline: workflow bale_crm 2، ID 5JoiNHqrA5YFLnYS، versionId 86e29f82-52e1-45f0-9b87-2cc8c5e545ca، active=false، activeVersionId=null، 47 nodes.
- Edit Fields parameters read-back: User_ID=100001، User_Message=«باتری برای پژو 206 می‌خوام»، User_Profile=gholi؛ هیچ property تودرتویی باقی نمانده است.
- Execution 2151 preflight مقدار تست «تعویض روغن موتور برای پژو 206» را تأیید کرده بود، ولی خروجی خود node برابر «Castrol میخوام» بود و Planner به rate limit خورد. Execution 2148 هم نامعتبر است. از خروجی این دو اجرا برای تشخیص filter builder استفاده نکن.
- ابزار workflow موجود عملیات unpin ندارد و get_workflow_details دادهٔ pin را نشان نمی‌دهد. در UI نود Edit Fields را باز کن و اگر خروجی pinned دارد، Unpin data را بزن؛ پارامترهای node را تغییر نده.
- پس از unpin: یک اجرای manual با ورودی «تعویض روغن موتور برای پژو 206» انجام بده و قبل از بررسی خروجی Task Generator تأیید کن Edit Fields همان پیام را تحویل داده است. اگر rate limit آمد، همان execution ثبت شود و retry پشت‌سرهم نکن.
- بعد از معتبرشدن caller test: یک تغییر برای بهینه‌سازی context در Request Validator، تست، سپس Planner و Task Generator به همین ترتیب. دادهٔ لازم برای follow-up/history حذف نشود.
- Retrieval ثابت: Service parity 2102 PASS؛ semantic no-filter 2145 PARTIAL؛ car+category 2146 PARTIAL؛ car+category+related_product 2147 PASS با IDs 2002/2001.
- بعد از معیارهای پایان نسخهٔ پایه، backup قابل‌بازیابی workflow/config تهیه شود. هیچ Answer Agent/outbound یا publish.
