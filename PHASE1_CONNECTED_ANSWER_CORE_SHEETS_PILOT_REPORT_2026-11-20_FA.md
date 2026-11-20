# گزارش پایلوت متصل Answer Core با Google Sheets — 2026-11-20

**وضعیت:** مسیر محدود و دستی Connected Read-only Pilot در n8n با موفقیت اجرا شد؛ ورکفلو اصلی دست‌نخورده و غیرفعال باقی مانده است.

## 1. تصمیم معماری ثبت‌شده از طرف مالک پروژه

- هر کسب‌وکار Google Account و فضای اطلاعاتی مستقل خودش را دارد؛ منبع مشترک بین کسب‌وکارها در مدل راه‌اندازی عادی فرض نمی‌شود.
- در راه‌اندازی اولیه، اپراتور/تیم ما فایل و تب‌های دقیق را انتخاب و به ورکفلو همان کسب‌وکار متصل می‌کند؛ runtime قرار نیست فایل یا Credential را حدس بزند.
- نام‌های نمایشی فایل‌ها و منابع می‌توانند از مشخصات کسب‌وکار تولید شوند؛ شناسهٔ داخلی Business_ID ثابت و مستقل از نام شرکت باقی می‌ماند.
- Credential به‌صورت ثابت به ورکفلو/adapter همان کسب‌وکار متصل می‌شود؛ انتخاب پویا و arbitrary Credential ID از داده، caller یا LLM ممنوع است.
- این تصمیم، کارهای فنی متعارف را به engineering واگذار می‌کند و نیاز به پرسش تکراری دربارهٔ همان انتخاب‌های قبلی را حذف می‌کند.

## 2. اجرای انجام‌شده

ورکفلو آزمایشی مستقل:

- Name: `TEMP - Answer Core Pilot (Read-only Sheets / No Send)`
- Workflow ID: `SOCV6GS0ZXJKUJTj`
- Current version at checkpoint: `bf72b82a-c332-4413-adbd-47fa8f32d62b`
- 25 nodes; one Manual Trigger; inactive and unpublished.
- URL: https://desktop-60tp8ff.tail10f800.ts.net/workflow/SOCV6GS0ZXJKUJTj

دو نود Google Sheets به شکل read-only و با Credential ثابتِ متصل به این پایلوت اضافه شد:
- Product tab: خواندن 20 ردیف در اجرای موفق نهایی.
- Services tab: خواندن 50 ردیف در اجرای موفق نهایی.

مسیر متصل داده‌های غیرضروری را به Answer Core نمی‌فرستد:
- Product: فقط Product_ID، Name، Category، Brand، Car و Description.
- Service: فقط Service_ID، Name، Category، Car، Related_Product، Specification، Duration و Description.
- Price، Inventory و Availability از context مدل حذف شده‌اند.
- ردیف‌های Customer_State و CRM_Final در این پایلوت خوانده نشده‌اند.
- داده‌های منتخب کاتالوگ برای تحلیل به Groq فرستاده می‌شوند؛ دادهٔ مشتری یا قیمت/موجودی در این تست ارسال نشده است.

## 3. اصلاحات ناشی از اجرای واقعی

- اجرای 5206 نشان داد نود Services به‌ازای هر ردیف Product دوباره اجرا می‌شد؛ با `executeOnce=true` اصلاح شد تا تب خدمات فقط یک بار خوانده شود.
- اجرای 5208 تکرار ناشی از اجرای چندباره و فیلتر بیش‌ازحد گسترده را آشکار کرد؛ خواندن و فیلترها محدود شدند.
- فیلتر نهایی فقط رکوردهای منطبق با پژو 206 و 5W-30 را برای Product و سرویس تعویض روغن موتور همان خودرو/مشخصات را برای Service انتخاب می‌کند.
- اجرای 5212 نشان داد تفاوت دو نام/برند در دو رکورد مستقل نباید به‌عنوان تناقض همان رکورد تعبیر شود؛ ورودی تست صریحاً درخواست فهرست گزینه‌های مستقل می‌کند.
- اجرای 5214 پس از افزودن قاعدهٔ زبانی Writer و اصلاح deterministic Guard، پاسخ را با عبارت خنثی «گزینه‌های ثبت‌شده» تولید کرد؛ عبارت ambiguous «موجود برای ...» دیگر استفاده نمی‌شود، مگر آنکه Inventory صریح و cite شده باشد.

## 4. شواهد تست

### Connected baseline — execution 5214

- Status: SUCCESS.
- Product rows read: 20; Service rows read: 50.
- Matching Product records: 2 — IDs 1001 and 1006.
- Matching Service record: 1 — ID 2001.
- Product Evidence coverage: 2/2; Service Evidence coverage: 1/1.
- Response Strategy: complete; unresolved requests: none.
- Response Writer: complete.
- Final Guard: passed.
- CRM Delta node produced a candidate-only result; no persistence or CRM write took place.

نمونهٔ پاسخ نهایی:

> گزینه‌های ثبت‌شده برای روغن 5W-30 مناسب پژو 206 عبارتند از: روغن سنتتیک مخصوص پژو 5W30 206 (برند توتال) و روغن موتور 206 5W30 (برند الف). مدت زمان سرویس تعویض روغن موتور برای پژو 206 30 دقیقه است.

### Negative missing-attribute regression — execution 5210

در این تست، سؤال دربارهٔ قیمت، موجودی و Availability بود، اما این فیلدها عمداً از context مدل حذف شده بودند:

- Answer status: `unable_to_verify`.
- Guard: `review_required`.
- درخواست‌های unresolved: price، stock و service_availability.
- هیچ قیمت، موجودی یا وضعیت خدمت حدس زده نشد.

## 5. مرزهای عدم‌تغییر

- `bale_crm 2` (ID `5JoiNHqrA5YFLnYS`) پس از بررسی مجدد همچنان 79 node، version `29891f5a-6702-43e5-a485-e6567da7a465`، inactive و unpublished است؛ هیچ تغییری در آن انجام نشد.
- پایلوت مستقل نیز inactive و unpublished باقی مانده است.
- هیچ Google Sheets write، CRM write، Customer_State/CRM_Final read، PostgreSQL/DDL/role/grant، Qdrant operation، Provider/Bale call، webhook receive/send یا deployment انجام نشد.
- مسیر قدیمی Product/Service Indexer و Qdrant تغییر نکرده است.
- مسیر synthetic regression قبلی در همین پایلوت حفظ شده و با mode selector قابل انتخاب است.
- هشدار canvas با 8 top-level boxes بعد از collapse، از قبل موجود و غیرمسدودکننده است؛ اجرای workflow با موفقیت پایان یافت.

## 6. گام بعدی

ادامهٔ امن برای نزدیک‌شدن به pilot قابل‌استفاده:
1. افزودن Customer State / CRM context به‌صورت read-only و فقط پس از تعیین رکورد مشتری در ورودی آزمایشی؛
2. ورودی دستی/آزمایشی قابل‌تغییر برای پیام مشتری به‌جای متن ثابت fixture؛
3. تکمیل mappingهای generic بر اساس راه‌اندازی per-business، بدون اتصال مسیر ارسال و بدون نوشتن داده تا transactional Customer State API و release gates مربوط آماده شوند.

این گزارش فقط وضعیت پایلوت دستیِ read-only را اثبات می‌کند؛ استقرار چندکسب‌وکاری یا اتصال end-to-end به کانال پیام را اثبات نمی‌کند.
