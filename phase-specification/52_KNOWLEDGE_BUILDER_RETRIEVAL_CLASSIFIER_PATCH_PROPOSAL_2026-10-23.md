# Knowledge Builder — پیشنهاد patch طبقه‌بندی retrieval بعد از T-398/T-400 (2026-10-23)

**وضعیت:** READ_ONLY_PATCH_PROPOSAL؛ هیچ تغییر اجرایی اعمال نشده است.  
**هدف:** انتقال قرارداد آزموده‌شدهٔ T-400 به کاندید Knowledge Builder، بدون شکستن وضعیت‌هایی که Build Answer Context و Response Guard فعلی انتظار دارند.

## 1. نسخه و شواهد منبع

- Workflow: `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`, saved draft version `2876a51e-a8f6-4a2e-ac2a-15fab14e4f51`, 72 nodes, inactive/unpublished.
- Node: `Knowledge Builder`, Code node, 21,059 characters at read-back.
- محل‌های مؤثر در نسخهٔ خوانده‌شده:
  - `extractError(raw)`: خطوط 120–135؛ errorهای مختلف را به متن واحد تقلیل می‌دهد.
  - `recordAttempt(...)`: خطوط 149–212؛ خطا را فقط `error` ثبت می‌کند و `count === 0` بدون آرایهٔ معتبر را `empty` می‌داند.
  - unsupported-route duplicate check: حدود خطوط 242–258؛ از `attempt.status === "error"` استفاده می‌کند.
  - domain aggregation: حدود خطوط 326–384؛ فقط `statuses.includes("error")` را به‌عنوان error می‌شناسد.
  - issue assembly: حدود خطوط 386–403؛ فقط `attempt.status === "error"` و `missing_result` را تشخیص می‌دهد.
- UI downstream compatibility: `Build Answer Context` و `Response Guard` وضعیت سطح دامنه مانند `error`, `missing_result`, `partial`, `success`, `empty` را مصرف می‌کنند. تغییر ناگهانی domain-level enum به `transport_error` یا `application_error` می‌تواند خطای لازم را از Guard پنهان کند.

## 2. طراحی پیشنهادی برای کاندید ایزوله

1. `extractError(raw)` فعلی را بدون تغییر برای مصرف‌کنندگان دیگر نگه‌دار؛ یک helper مجزا مثل `classifyRetrievalFailure(raw)` ایجاد کن که {kind, code, message} بدهد.
2. تشخیص صریح `failureKind=transport`, `transportError=true` و خطای اجرای بدون application envelope را از application error جدا کند. application envelope دارای `error.code`/`applicationError.code` از متن خطای اجرا جدا بماند.
3. در `recordAttempt`، وضعیت attempt می‌تواند `application_error` یا `transport_error` باشد و `error_kind/error_code/error` را جدا نگه دارد. اگر failure تشخیص داده شد، رکوردهای همراه آن نباید وارد knowledge payload شوند.
4. فقط آرایهٔ معتبر مورد انتظار، مثلاً `products[]` یا `services[]`، وضعیت خالی/موفق را تعیین می‌کند:
   - آرایهٔ معتبر با طول صفر → `empty`
   - آرایهٔ معتبر غیرخالی → `success`
   - فیلد لازم غایب، حتی اگر `count=0` → `missing_result`
   - فیلد موجود ولی نوع آن غیرآرایه → `invalid_result_schema` در attempt metadata و failure در aggregation
   - خطا همراه آرایه → error با payload خالی، نه success/empty
5. در aggregation، `application_error`, `transport_error` و legacy `error` همگی failure به‌حساب آیند. `invalid_result_schema` همراه `missing_result` یا failure شمرده شود. ولی domain-level status برای سازگاری با Guard فعلی به شکل‌های شناخته‌شده جمع شود: اگر نتیجهٔ مفیدی همراه failure باشد `partial`؛ اگر فقط failure باشد `error` یا `missing_result`؛ اگر نتیجهٔ معتبر خالی است `empty`.
6. Issueهای تفکیک‌شده بساز: `lookup_application_error`, `lookup_transport_error`, `lookup_result_schema_invalid`, `missing_lookup_result`. fallback duplicate check باید statusهای error جدید را هم بشناسد.
7. `coverage_complete` و `has_failures` باید false/true مطابق subtypeها و schema errorها تنظیم شوند؛ `successful_domains` و `failed_domains` همچنان بر اساس domain-level summary سازگار باقی بمانند.

این‌ها specification تغییر candidate است، نه دستور تغییر `bale_crm 2`.

## 3. Regression لازم پیش از درخواست integration

حداقل باید در کپی candidate بدون I/O همهٔ موارد زیر ثابت شوند:

- T-400 تمام 18 سناریو و 42 assertion همچنان پاس شوند.
- application error و transport error در attempt-level جدا بمانند.
- count صفر بدون آرایه به valid-empty تبدیل نشود.
- آرایهٔ مورد انتظار با نوع اشتباه و domain ناشناخته fail-closed شود.
- error همراه rows هیچ rows مصرف‌پذیری تولید نکند.
- success + error یا transport error در دامنهٔ یکسان، نتیجهٔ قابل‌استفاده را پنهان نکند اما `partial` و `has_failures=true` بدهد.
- failure در یک domain اجباری به `required_retrieval_complete=true` منجر نشود.
- وضعیت‌های تجمیع‌شده‌ای که Build Answer Context/Response Guard می‌خوانند همچنان fail-closed بمانند.
- کپی candidate، inactive/unpublished و فاقد HTTP، Google Sheets، CRM، Qdrant و send/caller اصلی باشد.

## 4. مرز آزمون caller

workflowهای mock Parent/Child برای مرز Execute Workflow وجود دارند، ولی درخواست اجرا در این جلسه به‌وسیلهٔ safety check مسدود شد و execution ID ندارد. آن مرز را تکرار یا دور نزن. بنابراین:

- T-398: diagnostic مدل فعلی، 7/9 رفتار مطابق و 2 شکاف.
- T-400: candidate normalizer، 18/18 PASS در حافظه.
- Execute Workflow parent/child failure propagation واقعی: **NOT TESTED**.
- Production Knowledge Builder patch: **NOT APPLIED**.

## 5. ممنوعیت‌ها و شروط باز

- هیچ تغییر به `bale_crm 2` در این قدم؛ node version و active state ثابت بمانند.
- هیچ اجرای Product/Service childهای اصلی، HTTP gatewayها، live caller، Sheets، CRM، Qdrant، Product Indexer یا sender.
- DATA-008، identity-map physical source، delivery receipt source semantics و token/latency targets همچنان جداگانه بازند.
