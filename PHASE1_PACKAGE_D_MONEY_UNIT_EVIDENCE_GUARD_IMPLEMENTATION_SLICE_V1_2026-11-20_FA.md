# بستهٔ D — برش مهندسی Money Unit / Price Evidence / Guard برای V1

**تاریخ:** ۲۰۲۶-۱۱-۲۰  
**وضعیت:** برش طراحی/شکاف فنی آماده است؛ DDL و اتصال واقعی به Source Binding تا تکمیل C1 و دریافت مجوز منبع اجرا نمی‌شود.

## 1. هدف و مرز

این برش، زیرساخت Package B را به قرارداد Money Unit و قیمت متصل می‌کند، بدون آنکه مقدار ارز، denomination، scale، Source Binding یا مجوز را حدس بزند. منبع قیمت معتبر و binding تأییدشده مرجع مبلغ هستند؛ respondent، locale، کشور، نام شهر، Config alias و LLM هیچ‌کدام authority محسوب نمی‌شوند.

مبنای طراحی: PHASE1_PHASE4_MONEY_UNIT_PROFILE_PRICE_EVIDENCE_AND_GUARD_CANONICAL_BASELINE_V1_2026-11-19.md، طرح Money Unit release plan و migrationهای ادغام‌شدهٔ 006/007/008.

## 2. شواهد قبلی که باید reuse شوند

- MU-01…MU-28: 28/28 تصمیم مصنوعی Money Unit.
- CG-01…CG-12: 12/12 تصمیم مصنوعی Profile/Guard compatibility.
- CE-01…CE-08: 8/8 تصمیم مصنوعی Operator Evidence.
- مجموع: 48/48 تصمیم مرجع مصنوعی پذیرفته شده‌اند. موارد معادل دوباره اجرا نشوند؛ این نتایج همچنان reference-rule evidence هستند، نه اجرای n8n/Source/Production.

## 3. وضعیت فعلی Package B که D مصرف می‌کند

### 3.1 قابلیت‌های موجود

- Config snapshot شامل رشتهٔ JSON نسخه‌بندی‌شدهٔ price_currency_unit است.
- validator نسخهٔ money-unit/v1 شکل JSON، کلیدهای ثابت، نوع‌ها، شناسه‌های versioned، factor اعشاری مثبت، precision و طول payload را اعتبارسنجی می‌کند.
- M007 Evidence را به Business_ID، Revision_ID، Config_Version، Snapshot_Hash و Money_Unit_Profile_Hash متصل می‌کند.
- Evidence دارای Source_Binding_ID، Source_System_Key، Source_Schema_Version، Source_Field_Key، Unit_Definition_ID، evidence_reference، Verified_By/At، Valid_Until و status است.
- M008 امکان STALE/EXPIRED/REVOKED/MISMATCH/REVIEW_REQUIRED و ثبت Evidence جایگزین برای همان Revision را می‌دهد.

### 3.2 شکاف‌های فنی که باید با Migration افزایشی بعد از C1 بسته شوند

1. Source_Binding_ID در جدول Evidence فعلی فقط UUID است و هنوز composite FK به Business Source Binding ندارد؛ پس tenant-scoped referential integrity واقعی تا ایجاد C1 ثابت نشده است.
2. تابع create_business_config_activation_evidence، hash کل رشتهٔ Money Unit Profile را با Config snapshot تطبیق می‌دهد، اما unit_definition_id ارسالی را صریحاً با price_currency_unit.unit_definition_id داخل همان snapshot برابر نمی‌کند. این باید fail-closed اصلاح شود.
3. source_system_key / source_schema_version / source_field_key باید پس از C1 با فیلدهای دقیق همان Binding مقایسه شوند؛ صرف وجود string کافی نیست.
4. Evidence فعلی valid_until و verified_at دارد، ولی بازهٔ اعتبار مؤثر profile/source، freshness_checked_at و scope fingerprint مربوط به item/SKU/variant/location را به‌صورت مستقل نگهداری نمی‌کند. حداقل دادهٔ لازم باید از exact C1 binding/approved evidence contract استخراج و بدون ذخیرهٔ raw rows یا secrets ثبت شود.
5. هیچ Price Evidence Adapter یا Price-aware final Guard عملیاتی در این Migrationها ایجاد نشده است. Legacy scalar Guard، Money Unit Profile JSON یا Evidence را به‌صورت خودکار parse/authenticate نمی‌کند.

این اصلاحات باید در migration افزایشی بعد از C1 انجام شوند؛ migrationهای ادغام‌شدهٔ M006/M007/M008 بازنویسی نشوند.

## 4. حداقل برش فیزیکی Package D پس از C1

### 4.1 Evidence linkage hardening

- Composite FK بر اساس Business_ID + Source_Binding_ID به جدول C1.
- فقط Binding متعلق به همان Business و logical domain مربوط به inventory/price پذیرفته شود.
- Binding باید verified و operationally eligible برای read-only verification باشد؛ pending/disabled/revoked/expired رد شود.
- source_system_key، source_schema_version، source_field_key و schema/field-map fingerprint از همان Binding بیایند؛ caller/LLM تعیین‌کننده نیست.
- unit_definition_id و تمام جزئیات پروفایل از Config snapshot immutable خوانده و با hash و شناسهٔ evidence تطبیق داده شوند.
- Effective interval و freshness باید هم با Config Revision و هم با Binding و Evidence هم‌پوشانی معتبر داشته باشند.
- فقط metadata/hash/evidence reference نگهداری شود؛ raw inventory rows، customer rows، token، OAuth secret، private URL یا credential ID وارد Evidence نشوند.
- هیچ currency-only registry/table جدید در V1 ساخته نشود؛ از Config revision، C1 Source Binding و Platform-owned unit-definition contract استفاده شود.

### 4.2 Decimal-safe Price Evidence Adapter

ورودی مجاز: trusted Business_ID، یک Config Revision pin شده، Source_Binding_ID مجاز، Money Unit Profile و Evidence معتبر، exact source record reference و رشتهٔ مبلغ از allowlisted field.

گام‌های قطعی:
1. تطبیق Business/Revision/Config_Version/Binding/Schema/Field/Profile/Evidence.
2. بررسی current/effective interval و freshness داخلی.
3. تطبیق exact product/SKU/variant/branch-location/effective-period؛ branch price-master فقط با join key تأییدشده.
4. تفکیک صفر صریح از null/missing.
5. رد negative ordinary sale price، delimiter مبهم، precision اضافه یا هر تبدیل نیازمند rounding تأییدنشده.
6. محاسبه فقط با decimal-safe/integer arithmetic؛ binary float ممنوع.
7. حفظ مبلغ و denomination منبع برای نمایش؛ silent conversion ممنوع.
8. خروجی محدود VerifiedPriceFact شامل مبلغ canonical decimal string و display text قفل‌شده، unit definition/version و evidence references.

LLM فقط display value قفل‌شده و bounded evidence context مورد نیاز را دریافت می‌کند؛ مبلغ/واحد را محاسبه، گرد، تبدیل یا کامل نمی‌کند.

### 4.3 Price-aware final Guard

- قیمت ادعاشده توسط Writer باید دقیقاً با amount + denomination + display value همان VerifiedPriceFact برابر باشد.
- mismatch در tenant/item/variant/location/binding/config revision/profile/evidence/freshness => blocked یا review_required.
- stale/expired/denied/missing/ambiguous source هیچ قیمت قابل‌نمایشی تولید نمی‌کند.
- Out-of-stock و Price دو fact مستقل‌اند: قیمت ممکن است معتبر باشد، اما available/sale claim همچنان باید جداگانه رد شود.
- قیمت معتبر مجوز purchase/booking/payment/send نیست.
- scalar legacy guard نباید JSON object یا JSON text مربوط به money-unit/v1 را به‌عنوان currency display string دریافت کند.

## 5. تست‌های جدید لازم پس از C1

۴۸ تست مرجع MU/CG/CE تکرار نمی‌شوند. فقط integration cases جدید اجرا شوند:

| Case | انتظار |
|---|---|
| Evidence Source_Binding_ID متعلق به Business دیگر است | composite FK/Guard رد کند |
| unit_definition_id evidence با Profile فرق دارد | رد قبل از verified status |
| source_system/schema/field با Binding نمی‌خواند | رد |
| Binding pending/disabled/revoked/expired است | نه read و نه price use |
| profile/evidence effective intervalها هم‌پوشانی ندارند | رد |
| freshness threshold نقض شده | stale و عدم quote |
| amount صفر صریح است | مقدار صفر حفظ شود |
| amount null/missing است | price_missing |
| decimal separator مبهم یا scale بیش از precision مجاز است | invalid_amount / precision_violation |
| Writer مبلغ یا واحد را تغییر داده است | Price Guard رد کند |
| قیمت معتبر است ولی stock صریحاً zero/out-of-stock است | price claim فقط در صورت policy مجاز؛ availability رد |
| درخواست tenant دیگر یا binding alias جعلی است | قبل از I/O رد |

تمام integrationها در ابتدا synthetic و روی PostgreSQL/adapter isolated باشند. هیچ Source Read واقعی برای سبزکردن fixture لازم نیست.

## 6. وابستگی و گیت

- C1 Source Connection/Binding باید ابتدا با exact owner/source manifest و explicit read-only permission تعریف/تأیید شود؛ تا آن زمان C1 registry DDL، binding row، Source Reader و منبع واقعی اجرا نمی‌شوند.
- C1 preflight: PHASE1_PACKAGE_C1_SOURCE_BINDING_PREFLIGHT_GATE_AUDIT_2026-11-20_FA.md.
- پس از C1، migration افزایشی D با exact Binding FK/evidence linkage، adapter/Guard synthetic tests و rollback طراحی شود.
- Config واقعی فقط بعد از exact verified C1 binding + D profile/evidence + Guard pass فعال خواهد شد.
- C2 Resolver/Source Sync/Qdrant و Answer Core integration پس از گیت‌های فوق باقی می‌مانند.

## 7. عدم اثر

این فایل فقط برش مهندسی/طراحی است. هیچ migration، table، role، grant، Source Binding، credential، Sheet، Qdrant، provider یا n8n workflow در این مرحله تغییر نکرده است.