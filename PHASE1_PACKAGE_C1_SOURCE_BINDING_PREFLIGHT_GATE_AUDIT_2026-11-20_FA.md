# بررسی آمادگی و گیت شروع Package C1 — Source Connection / Binding

**تاریخ:** ۲۰۲۶-۱۱-۲۰  
**وضعیت:** C1 از نظر طراحی آمادهٔ پیاده‌سازی است؛ شروع DDL و ثبت Binding واقعی تا دریافت manifest دقیق منبع و مجوز صریح Read متوقف می‌ماند.

## 1. تصمیم اجرایی

Package B اکنون در CI مصنوعی PASS است؛ اما این به معنی وجود Source Binding واقعی نیست. قرارداد C1 صراحتاً Source Connection را از Binding و هر دو را از Config/permission جدا می‌کند. بنابراین هیچ مقدار Config یا alias منطقی مثل product/service مجوز انتخاب Workbook، Tab، Credential یا خواندن منبع محسوب نمی‌شود.

**گیت بسته‌نشده:** یک manifest معتبر و قابل‌حسابرسی که برای هر Business_ID منبع مالکیت‌شده، resource، tab، schema و read permission را مشخص کند. بدون آن، Source Registry DDL/row، Source Reader، read آزمایشی، Sheet/Qdrant یا External-AI فعال نمی‌شود.

## 2. شواهد موجود و محدودیت آن‌ها

### 2.1 Crosswalk و دسترسی

- بررسی read-only مورخ ۲۰۲۶-۱۱-۱۷ برای ۲۰ ستون Business_Config_Master، ۱۴ مورد MAPPED و ۶ مورد OPEN گزارش کرده است؛ تمام ۲۰ ردیف همچنان Read_Allowed=FALSE و Write_Allowed=FALSE هستند. MAPPED فقط تطبیق پیشنهادی است، نه مجوز دسترسی.
- ممیزی Crosswalk مورخ ۲۰۲۶-۱۱-۰۸ شامل ۱۴۸ ردیف بوده و تمام ۱۴۸ ردیف Read_Allowed=FALSE و Write_Allowed=FALSE داشته‌اند؛ ۳۸ مورد MAPPED هم مجوز خواندن نداشته‌اند.
- در Business_Config_Master مقدار data_sources فقط alias منطقی Product/Service/CRM است؛ Workbook/Tab/Principal/Credential/field grants داخل آن وجود ندارد.
- Pilot_Business_Config و Business_Profile در ممیزی Phase 4 صفر ردیف داده داشته‌اند؛ این Workbook جایگزین عملیاتی منبع Phase 1 نیست.

### 2.2 ساختارهای Phase 1 که قبلاً فقط خوانده شده‌اند

- Product census قدیمی‌تر (execution 4434، ۲۰۲۶-۱۱-۰۷): ۲۰ ردیف و ۹ header؛ Business_ID در tab وجود نداشته است.
- Service census قدیمی‌تر (execution 4503، ۲۰۲۶-۱۱-۰۸): ۵۰ ردیف و ۱۲ header؛ Business_ID در tab وجود نداشته است.
- Aliasهای تاریخی Product/Service با نام فیزیکی tab یکسان نیستند: Product در برابر product و Service در برابر Services. این فقط یک یافتهٔ تاریخی است و برای اجرای فعلی یا مجوز lookup کافی نیست.
- این censusها fresh read امروز نیستند و نباید به‌عنوان وضعیت جاری Sheets/ACL یا permission استفاده شوند.

### 2.3 Package A/B

- M005، Package A، B registry و retention migrationها در GitHub-hosted PostgreSQL 17.11 CI تست شده‌اند؛ این‌ها روی crm_state زنده اعمال نشده‌اند.
- PR #6، Package B synthetic Config revision/evidence/pinning را در CI تأیید کرده است، اما هیچ Source_Binding واقعی یا قیمت/منبع واقعی ساخته نشده است.
- Source Binding design نیز C1 verifier را از normal Source Reader/Scheduler و customer/LLM مسیر جدا می‌کند.

## 3. پیش‌فرض‌های مهندسی برای اولین نسخهٔ C1

این‌ها انتخاب‌های فنی برای کاهش پیچیدگی هستند و جایگزین مجوز صاحب منبع نمی‌شوند:

1. یک Source Connection برای هر Business_ID و یک Binding دقیق برای هر Business_ID + logical domain؛ هیچ multi-tenant/shared-workbook فرضی بدون ستون/قرارداد معتبر Business_ID پذیرفته نمی‌شود.
2. شروع تمام رکوردهای جدید با status=PENDING_VERIFICATION و enabled=false؛ تا پایان verification هیچ normal Reader/Scheduler یا Resolver نباید آن‌ها را مصرف کند.
3. V1 فقط READ-only snapshot/reconcile است. Write, incremental webhook, External-AI و Qdrant projection خاموش می‌مانند.
4. هر Binding به یک Connection متعلق به همان Business_ID با composite tenant-scoped FK متصل می‌شود.
5. Field/filter/operation allowlist دقیق و default-deny است؛ alias منطقی Config صرفاً برای lookup پس از احراز Binding معتبر است.
6. Credential به‌صورت static و در adapter ثابت نگه داشته می‌شود؛ انتخاب credential ID از Sheet/Config/DB/caller/LLM ممنوع است.
7. Source Verifier اپراتوری، Scheduler و Source Reader سه قابلیت جدا هستند؛ no direct runtime table DML/DDL و exact function grants.
8. هر fetch باید محدود به یک Binding/Workbook/Tab در هر execution باشد؛ خطای ناقص، timeout، 403، schema drift، duplicate ID یا empty مبهم هرگز مجوز delete/tombstone نیست.

## 4. حداقل ورودی manifest برای باز کردن گیت

برای هر Business_ID باید منبع مالکیت‌شده و مجاز مشخص باشد. حداقل فیلدهای لازم در manifest:

| فیلد | الزام |
|---|---|
| Business_ID | شناسهٔ canonical موجود در Business Registry یا manifest import تأییدشده |
| Source_Owner / Authority | مالک/مرجع کسب‌وکاری که منبع را کنترل می‌کند |
| Source_System | سیستم واقعی (مثلاً Google Sheets)، نه alias منطقی |
| Resource_ID | شناسهٔ دقیق Workbook/Document؛ نه URL حدسی یا نام نمایشی |
| Tab_ID / Tab_Name | tab دقیق، ترجیحاً شناسهٔ پایدار |
| Domain | کلید منطقی ثبت‌شده در Platform Domain Catalog |
| Schema_Fingerprint | header/schema version و fingerprint تازه و read-only |
| Record_ID_Field | کلید پایدار و یکتا در محدودهٔ منبع |
| Field/Filter Allowlist | فقط فیلدهای دقیق موردنیاز و فیلترهای مجاز |
| Read Permission | تأیید صریح read-only و principal مجاز به منبع |
| Credential Boundary | credential ثابت/مالک آن و ACL منبع؛ بدون secret/token در manifest |
| Empty/Completeness Policy | حد سطر/صفحه، pagination، empty source behavior و معیار کامل بودن snapshot |
| Effective/Verification Evidence | مرجع تأیید، actor و زمان؛ secret یا raw customer row در evidence ذخیره نشود |

اگر هر فیلد نامشخص باشد، آن Binding در وضعیت PENDING_VERIFICATION می‌ماند و هیچ I/O اجرا نمی‌شود.

## 5. اقداماتی که فعلاً نباید انجام شوند

- ساخت Source Connection/Binding واقعی از روی data_sources alias یا Crosswalk MAPPED.
- فعال کردن Read_Allowed/Write_Allowed یا تغییر Data_Dictionary/Crosswalk.
- ایجاد/استفاده از Google credential، Service Account ACL یا ن8n node برای منبع واقعی.
- اجرای Google Sheets read برای تأیید منبع در نبود read permission.
- ساخت Source Sync Job/Reader یا customer-triggered Resolver برای یک Binding تأییدنشده.
- ساخت Qdrant collection/point، reindex یا tenant backfill.
- استخراج Money Unit Profile واقعی، قیمت، denomination یا amount scale از نمونه/locale/نام کشور/متن respondent.

## 6. ادامهٔ مسیر

پس از دریافت manifest و مجوز Read برای منبع منتخب، C1 را به شکل additive و synthetic-first پیاده می‌کنیم: schema + composite FK + default-deny allowlists + Source Verifier PENDING→VERIFIED/REVIEW/REVOKED API + audit/retention + rollback + PostgreSQL 17.11 tests. پس از آن Package D همان Binding و Price field دقیق را به Money Unit Profile و Verification Evidence متصل می‌کند. Config واقعی فقط پس از C1/D و Guard فعال می‌شود.

**مرز مهم:** این گزارش فقط preflight طراحی/شواهد repository است؛ هیچ منبعی خوانده نشده، هیچ permission تغییر نکرده و هیچ DDL/row برای C1 ایجاد نشده است.