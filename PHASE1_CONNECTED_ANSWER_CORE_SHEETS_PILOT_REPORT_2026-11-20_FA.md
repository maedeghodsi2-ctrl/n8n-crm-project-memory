# گزارش پایلوت تعاملی Answer Core با Google Sheets — 2026-11-20

**وضعیت:** پایلوت تعاملی Form-based و Connected Read-only در n8n با اجرای موفق تست‌های Product، Service و سناریوهای ساختگی Customer State بررسی شده است؛ ورکفلو اصلی دست‌نخورده و غیرفعال باقی مانده است.

## 1. تصمیم معماری ثبت‌شده از طرف مالک پروژه

- هر کسب‌وکار Google Account و فضای اطلاعاتی مستقل خودش را دارد؛ منبع مشترک بین کسب‌وکارها در مدل راه‌اندازی عادی فرض نمی‌شود.
- در راه‌اندازی اولیه، اپراتور/تیم ما فایل و تب‌های دقیق را انتخاب و به ورکفلو همان کسب‌وکار متصل می‌کند؛ runtime قرار نیست فایل یا Credential را حدس بزند.
- نام‌های نمایشی فایل‌ها و منابع می‌توانند از مشخصات کسب‌وکار تولید شوند؛ شناسهٔ داخلی Business_ID ثابت و مستقل از نام شرکت باقی می‌ماند.
- Credential به‌صورت ثابت به ورکفلو/adapter همان کسب‌وکار متصل می‌شود؛ انتخاب پویا و arbitrary Credential ID از داده، caller یا LLM ممنوع است.
- این تصمیم، کارهای فنی متعارف را به engineering واگذار می‌کند و نیاز به پرسش تکراری دربارهٔ همان انتخاب‌های قبلی را حذف می‌کند.

## 2. اجرای انجام‌شده

ورکفلو آزمایشی مستقل:

- Name: `TEMP - Answer Core Interactive Pilot (Read-only / No Send)`
- Workflow ID: `SOCV6GS0ZXJKUJTj`
- Current version at checkpoint: `11405eea-ec61-4bba-95d4-a5a9e13325d2`
- 27 nodes; one Manual Trigger plus one Form Trigger; inactive and unpublished. The Form Trigger accepts a free-text customer message and a synthetic customer-scenario choice.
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

## 6. ادامهٔ امن بعد از Stage 2

1. گسترش تست‌های چندنوبتی Customer State با پروفایل‌های ساختگی و بررسی حفظ اطلاعات شناخته‌شده، اصلاح تعارض‌ها، شکایت و اولویت‌بندی سؤال‌ها.
2. اضافه‌کردن سناریوهای بیشتر برای دامنه‌های عمومی، پرسش‌های ترکیبی و ویژگی‌های فاقد منبع؛ هر ادعای قیمت/موجودی/Availability باید همان‌طور که اکنون هست به evidence صریح وابسته بماند.
3. طراحی جداگانهٔ مسیر تراکنشی Customer State (نسخه، idempotency، conflict handling و receipt) قبل از هرگونه ذخیرهٔ واقعی؛ Candidate فعلی هرگز معادل persistence نیست.
4. بررسی مجدد C1/منبع فقط در محدودهٔ دقیق مالکیت و مجوزهای مصوب؛ این پایلوت مجوز عمومی Source Reader یا تغییر Crosswalk ایجاد نمی‌کند.

هیچ activation، انتشار عمومی فرم، ارسال پیام یا ذخیرهٔ CRM بخشی از این مرحله نیست.

## 7. Interactive Form + Synthetic Customer Context — Stage 2

**Current workflow**
- Name: `TEMP - Answer Core Interactive Pilot (Read-only / No Send)`
- ID: `SOCV6GS0ZXJKUJTj`
- Current draft: `11405eea-ec61-4bba-95d4-a5a9e13325d2`
- 27 nodes; Manual Synthetic trigger and Form Trigger; inactive/unpublished.
- Test form fields: `message` (required textarea), `customer_scenario` (required dropdown).
- Form output projection returns only answer, answer status, Guard status, unresolved requests, synthetic customer-context marker, CRM candidate status and explicit `crm_state_saved=false` / `message_sent=false`.

**Synthetic Customer State scenarios**
- New synthetic customer.
- Returning synthetic customer with known Peugeot 206 fact and a recent turn.
- Synthetic open complaint; no real order or case lookup is connected.
- Synthetic stored Peugeot 206 with a new Peugeot 207 correction proposal.
- No actual Customer_State or CRM_Final rows are read.

**Verified executions**
- 5216 — returning synthetic customer: prior Peugeot 206 fact recognized as already known; CRM Question Prioritizer returned `ask_now=null`, so the system did not ask for the vehicle again.
- 5218 — complaint follow-up: after a false-promise regression was found, Writer and Guard were tightened. Final answer clearly states order status/follow-up is not connected; `unable_to_verify`, unresolved `order_status_follow_up`, Guard `review_required`. No follow-up was claimed.
- 5220 — service-only query for engine oil change on Peugeot 206: Product domain skipped, gearbox service excluded, service records 2001/2002 retained, 30-minute answer, complete, Guard passed.
- 5221 — form input for 10W40: only Product 1004 (Castrol) selected; final form projection returned the answer and explicit no-save/no-send flags.
- 5222 — price + inventory query for Product 1004: Price and Inventory absent from model context; both preserved as unresolved; answer partial, Guard review_required; no fabricated amount or stock.
- 5224 — existing Peugeot 206 corrected to Peugeot 207: candidate conflict marked `review_required` / `manual_review`; no persisted change. The Writer no longer claims profile update.
- 5226 — combined 5W30 Products + engine oil service: Product IDs 1001/1006 and Service ID 2001; complete answer; Guard passed. Persian-digit evidence quote normalization prevents a false rejection.
- 5227 — explicit statement “my car is Peugeot 206”: extracted `facts.vehicle_model` proposal; `candidate_ready`; Persian-digit quote validated; `persistence.attempted=false`, `persisted=false`.

**Source / capability boundaries**
- Every form execution reads Product and Services once using the fixed static credential; no real customer rows are read.
- Product Price/Inventory and Service Availability remain excluded from the model context.
- Order-status lookup, customer-case follow-up, Customer State read/write, booking and message send capabilities are explicitly disabled in this pilot.
- No Google Sheets writes, CRM persistence, PostgreSQL/DDL/permission changes, Qdrant operation, Provider/Bale call or deployment occurred.
- The test form is not a production URL: the workflow remains inactive/unpublished. Use the Form Trigger's test mode in the n8n editor to manually test.
- A pre-existing non-blocking canvas warning remains: 10 top-level boxes with all groups collapsed. The executions above completed successfully.

This stage verifies editable query input, fixed-source read-only retrieval, synthetic customer-state handling, guarded response generation and candidate-only CRM extraction. It does not verify real customer-row access, transactional persistence, public form deployment or end-to-end messaging.
