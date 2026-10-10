# اقدام بعدی واحد

- updated_on: 2026-10-10
- ساعت ثبت دقیق: در این نوبت تأیید نشده است.
- هدف: caller test معتبر برای Service Query Builder با ورودی واقعاً تأییدشده قبل از اجرا.

## اقدام جاری: اجرای کنترل‌شده با preflight read-back
- Live baseline: versionId=8f8fc21c-779b-49c3-b833-27eda99cfd98، active=false، activeVersionId=null، 47 nodes. Edit Fields اصلی: User_ID=100001، User_Message=«باتری برای پژو 206 می‌خوام»، User_Profile=gholi.
- Execution 2148 نامعتبر است: setup پیام اصلی را تغییر نداده بود؛ Edit Fields output «Castrol میخوام» داشت. خروجی آن برای ارزیابی منطق استفاده نشود.
- روش معتبر: با updateNodeParameters(replace=true) کل parameters نود Edit Fields را با assignments کامل و پیام هدف جایگزین کن؛ trigger موقت را اضافه/وصل کن؛ سپس live read-back را بخوان و فقط اگر مقدار دقیق پیام هدف تأیید شد اجرا کن.
- پیام هدف: «تعویض روغن موتور برای پژو 206». یک execution manual، بعد خواندن همان execution.
- معیار: Task Generator باید task سرویس بسازد و فیلترهای پشتیبانی‌شده و روشن مثل car=پژو 206 و related_product=روغن موتور را در صورت تأیید از متن استخراج کند؛ Service Query Builder همان filters را منتقل کند.
- Rollback: بعد از یک execution، حتی اگر error/rate limit داد، پیام اصلی را با updateNodeParameters(replace=true) restore کن، اتصال trigger و خود trigger موقت را حذف کن، سپس read-back: 47 nodes، inactive/unpublished، پیام اصلی، بدون property تودرتو.
- No publish, no outbound, no Google Sheets/Qdrant writes. اگر preflight مقدار هدف را تأیید نکرد، اجرا نکن.
- Retrieval benchmark ثابت: Service parity 2102 PASS؛ no-filter 2145 PARTIAL؛ car+category 2146 PARTIAL؛ car+category+related_product 2147 PASS با IDs 2002/2001.
- پس از caller test معتبر: token/context audit؛ بعد semantic paraphrase/fallback؛ سپس backup قابل‌بازیابی. Answer Agent ممنوع.
