# اقدام بعدی واحد

- updated_on: 2026-10-10
- ساعت ثبت دقیق: در این نوبت تأیید نشده است.
- هدف: رفع مانع تست caller و بعد تکمیل generic بودن Retrieval؛ هیچ منطق را بر اساس اجرای دارای ورودی stale تغییر نده.

## اقدام جاری: بررسی pinned/stale output در Edit Fields از داخل n8n UI
- Live baseline: workflow bale_crm 2، ID 5JoiNHqrA5YFLnYS، versionId 86e29f82-52e1-45f0-9b87-2cc8c5e545ca، active=false، activeVersionId=null، 47 nodes.
- Edit Fields parameters read-back: User_ID=100001، User_Message=«باتری برای پژو 206 می‌خوام»، User_Profile=gholi؛ هیچ property تودرتویی باقی نمانده است.
- Execution 2151: preflight پارامتر «تعویض روغن موتور برای پژو 206» بود اما خروجی node «Castrol میخوام» شد؛ Planner به rate limit خورد. Execution 2148 هم نامعتبر است. این اجراها برای ارزیابی caller استفاده نشوند.
- ابزار workflow موجود عملیات unpin ندارد و get_workflow_details دادهٔ pin را نشان نمی‌دهد. در UI نود Edit Fields را باز کن و اگر خروجی pinned دارد، Unpin data را بزن؛ پارامترهای node را تغییر نده.
- پس از unpin: یک اجرای manual با ورودی «تعویض روغن موتور برای پژو 206» انجام بده؛ قبل از بررسی خروجی Task Generator، تأیید کن Edit Fields همان پیام را تحویل داده است. اگر rate limit آمد، همان execution ثبت شود و retry پشت‌سرهم نکن.
- شواهد Qdrant مستقل از caller: Service parity Execution 2102 PASS (50/50 IDs و 10 فیلد مطابق). Service no-filter 2145 PARTIAL؛ car+category 2146 PARTIAL؛ car+category+related_product 2147 PASS (IDs 2002/2001). Product no-filter 2152 PARTIAL but useful candidates; exact car/category/brand 2153 PASS (IDs 1004/1005).
- بعد از caller معتبر: token/context optimization یک نود در هر بار، با حفظ context مفید؛ سپس fallback/candidate-pool benchmark.
- پیش از backup، API keyهای hard-coded در نودهای embedding به n8n credential منتقل و هر دو indexer بررسی شوند؛ مقدار secret در GitHub/log ذخیره نشود.
- بعد از معیار پایان نسخهٔ پایه، backup قابل‌بازیابی workflow/config. Answer Agent و outbound ممنوع.
