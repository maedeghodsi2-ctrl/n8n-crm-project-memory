# اقدام بعدی واحد

- تاریخ: 2026-10-11
- هدف: اصلاح تنها گلوگاه تأییدشده در Task Generator و تکرار همان سناریوی کنترل‌شده.

## وضعیت امن فعلی
- Workflow bale_crm 2، ID 5JoiNHqrA5YFLnYS، active=false و activeVersionId=null است. نسخهٔ live draft فعلی: 20cc8cb0-af14-42ac-a396-6cef8ef0d3ba، updatedAt=2026-10-11T04:37:07.214Z، 49 nodes.
- پیش از تغییرات این دور، snapshot تنظیمات نسخهٔ eec064c0-85a6-41ad-9421-de2f3ba0bf1f در backups/bale_crm_2_pre_retrieval_baseline_2026-10-11.json ذخیره شد.
- دو نود TEMP Caller Test Trigger و TEMP Caller Test Input هنوز وجود دارند اما غیرفعال‌اند؛ حذف‌شان در یک update توسط safety checker مسدود شد. هیچ تستی را از آن‌ها اجرا نکن. Edit Fields به ورودی اصلی برگشته است.
- هیچ workflowی publish نشده، دادهٔ Product/Service/Qdrant تغییر نکرده و هیچ پیام واقعی ارسال نشده.

## گلوگاه بعدی (یک تغییر، یک تست)
Execution 2162 با ورودی «تعویض روغن موتور برای پژو 206» موفق بود، اما Task Generator فقط فیلتر car=پژو 206 را ساخت. کد user-prompt این نود، relation_rules را فقط وقتی بیش از یک domain انتخاب شده باشد به مدل می‌دهد؛ این اجرا فقط service بود، در نتیجه rule مربوط به product_to_service حذف شده بود.
- اول فقط projection مربوط به business_config.relation_rules در نود Task Generator اصلاح شود تا ruleهای درگیر با domain منتخب، حتی اگر یک domain باشد، در دسترس باشند.
- برای جلوگیری از hard-code، ruleها بر اساس domainهای سمت source/target در کلید relation (مثل product_to_service) انتخاب شوند؛ مقادیر خود ruleها عیناً از config بیایند.
- فعلاً prompt system را تغییر نده. همان ورودی exact را تست کن و ببین خروجی فقط car می‌دهد یا فیلترهای قابل‌توجیه و از config آمده را هم می‌سازد. اگر نمی‌سازد، آن موقع دور بعدی فقط prompt instruction بررسی شود.
- معیار قبولی: فیلترهای اضافه‌شده باید توسط relation_rule صریح توجیه شوند، با filter_fields دامنه تطبیق داشته باشند، مقدار ساختگی نداشته باشند و Lookup خدمت‌های 10W40/5W30 مربوط به پژو 206 را حذف نکند.

## دامنه و معیارهای کامل‌کردن فاز
- به RETRIEVAL_BASELINE.md مراجعه کن. محدوده Product/Service semantic retrieval، exact filters، index coverage، generic بودن، token/context optimization را با معیارهای آن سند کامل کن.
- ایراد قدیمی Product Qdrant (تمام 20 شناسه و فیلدهای مهم read-back + چهار نتیجهٔ کاسترول) شواهد PASS دارد؛ تست‌های ثابت را تکرار نکن مگر تغییر وابستگی یا تناقض جدید.
- Service collection coverage و مجموعهٔ queryهای semantic بدون فیلتر هنوز باید با معیارهای سند بررسی شود.
- CRM واقعی/CRM Lookup کامل را تا زمانی که دادهٔ تاریخی واقعی و مدل دادهٔ CRM برای مرحله بعد آماده شود، معیار توقف این فاز نکن. تست‌های فعلی CRM صرفاً شاهد مقدماتی‌اند.
- technical_specs آینده است و اقدام فعلی نیست.
- پاسخ‌ساز Multi-Agent / aggregation / ارسال Bale در این فاز ساخته نشود.

## پروتکل ادامه
1. همین فایل و آخرین entry در SESSION_LOG را بخوان.
2. همان execution/test path را بررسی کن؛ بخش‌های PASS را از اول اجرا نکن.
3. قبل از هر write، versionId/active state را read-back کن؛ هر بار فقط یک تغییر.
4. بعد از اجرای تست، SESSION_LOG و NEXT_ACTION را فوری ثبت و هر فایل تغییرکرده را از GitHub دوباره بخوان.
5. اگر execution/tool error رخ داد، شناسه و آخرین نتیجه را همین‌جا ثبت کن؛ به ابتدای ممیزی برنگرد.
