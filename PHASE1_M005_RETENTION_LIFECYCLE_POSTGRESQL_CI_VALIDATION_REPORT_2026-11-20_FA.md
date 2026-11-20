# گزارش اعتبارسنجی M005 — Retention / Lifecycle / Bounded Redaction

**تاریخ:** 2026-11-20  
**PR:** [#4 — Phase 1: add M005 retention, lifecycle and bounded redaction](https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/pull/4)  
**نتیجه Merge:** موفق — `75498c72afb4bda3a59facb434166cb5289c21fa`  
**CI Run:** [44718103678 — run #51](https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/actions/runs/44718103678)  
**Migration:** `005_phase1_retention_policy_and_purge.sql`  
**Normalized SHA-256:** `7df523759b6e0efdb647543c44a828faba74b6958d80452f94f189f5f87f4fd2`

## نتیجه کلی

<badge>PASS</badge> هر سه job در GitHub Actions موفق شدند. M005 در زنجیرهٔ مستقل PostgreSQL 17.11 اعمال شد؛ Smokeها اجرا شدند؛ Rollback معکوس از 005 تا 001 انجام شد و پاک‌بودن schemaهای آزمایشی تأیید شد. تست‌های هم‌زمانی قبلی Identity/Ingress/Outbox و Provider Ordering و تست‌های جدید ثبت Business و CAS چرخهٔ عمر نیز موفق شدند. بررسی Windows PowerShell 5.1 و PowerShell 7 هم موفق بود.

این نتیجه فقط گواهی CI میزبانی‌شده و دیتابیس موقت است؛ **به معنی اجرای M005 روی `crm_state` یا تأیید آماده‌بودن برای Production نیست.**

## Jobهای CI

| Job | نتیجه | شواهد |
|---|---|---|
| `postgres-17-sandbox` | PASS | ساخت Roleهای sandbox، checksum، Apply 001–005، Smoke، Rollback 005→001 و بررسی نبود schemaهای Phase 1 |
| `postgres-17-identity-concurrency` | PASS | Apply و Smoke، تست‌های دو‌نشستی Identity/Ingress/Outbox، Provider Ordering و M005 Registration/Lifecycle |
| `windows-powershell-preflight` | PASS | Parse اسکریپت‌ها با Windows PowerShell 5.1 و بررسی checksum با PowerShell 5.1 و 7 |

### جزئیات PostgreSQL Sandbox

- نسخهٔ سرویس: PostgreSQL 17.11 در runner میزبانی‌شدهٔ GitHub.
- تعداد رکوردهای migration ledger پس از Apply: شش migration از 001 تا 005 (با 004a).
- تمام Smoke fixtureهای 002، 003، 004، 004a و 005 موفق شدند.
- Rollback به ترتیب معکوس 005، 004a، 004، 003، 002، 001 اجرا شد.
- در پایان، نبود schemaهای `crm_control`, `crm_identity`, `crm_runtime` تأیید شد.

### جزئیات تست M005

- ثبت Business با UUID v4 تولیدشده در PostgreSQL و replay idempotent؛ payload متفاوت با همان request key رد شد.
- Bootstrap سیاست‌های Business و رویداد آغازین lifecycle بررسی شد.
- مسیرهای ACTIVE، SUSPENDED، reactivation، version conflict و transition نامعتبر بررسی شدند.
- خاموش‌شدن Channel هنگام suspension و عدم روشن‌شدن خودکار آن در reactivation بررسی شد.
- مقدار policy/class ارسالی از بیرون با assignment ثابت دیتابیس جایگزین شد.
- تلاش برای جلو بردن زمان terminal/expiry به آینده از طریق UPDATE بی‌اثر ماند.
- Hold فعال مانع purge شد؛ پس از release، یک رکورد منقضی‌شده redacted شد و ردیف، شناسه، actor، reason و evidence reference باقی ماند.
- Namespace مستقل Platform policy و hold نیز تست شد؛ کلاس‌های اختیاری Intake/Source/Qdrant/Poll در V1 فعال نشدند.
- Rollback جدید پیش از حذف ستون‌ها، FKها و کلیدهای مرکب را صریحاً حذف می‌کند.

### جزئیات تست هم‌زمانی M005

تست جدید `database/tests/005_phase1_retention_policy_lifecycle_concurrency_ci.py` دو سناریو را در دو نشست PostgreSQL اجرا کرد:

1. دو درخواست ثبت هم‌زمان با request key و payload یکسان: نتیجهٔ مورد انتظار `registered` و `duplicate_noop` با Business_ID یکسان — PASS.
2. دو انتقال متفاوت Lifecycle با expected version یکسان: دقیقاً یک انتقال `transitioned` و درخواست دیگر `version_conflict` — PASS.

این تست داده‌های synthetic را commit می‌کند و فقط برای دیتابیس موقت CI طراحی شده است.

## اصلاحات مهم قبل از CI نهایی

- شش رابطهٔ conflict، Business_ID را از والد معتبر می‌گیرند و FK مرکب parent/business دارند؛ در نتیجه scope دو کسب‌وکار قابل جابه‌جایی نیست.
- policy ID و class هر ردیف از trigger ثابت دیتابیس می‌آید؛ caller نمی‌تواند کلاس یا policy ردیف را انتخاب کند.
- زمان‌های terminal و expiry توسط دیتابیس تعیین و پس از ثبت immutable می‌شوند؛ تاریخ redaction نیز به ساعت پایگاه‌داده محدود شده است.
- پاک‌سازی `business_lifecycle_events` فقط `event_metadata` را redacted می‌کند؛ `reason` و `evidence_reference` برای حداقل شواهد governance حفظ می‌شوند.
- مجوز مستقیم policy/hold/audit برای runtime، migrator و capability roleها مسدود است؛ مسیرهای محدود فقط از طریق APIهای SECURITY DEFINER ارائه می‌شود.

## محدودیت شواهد و کارهای باقی‌مانده

1. Smoke فعلی شاخهٔ واقعی purge را برای یک کلاس Business (`identity_operation_audit`) و کلاس Platform (`retention_governance_audit`) اجرا می‌کند. تمام شاخه‌های اختصاصی redaction مربوط به payload/conflict/receipt/customer-state هنوز fixture مستقل ندارند. پیش از فعال‌سازی Production باید پوشش class-by-class تکمیل شود.
2. Remote Desktop Commander در زمان این کار متصل نبود؛ بنابراین این CI جایگزین اجرای محلی PowerShell/Docker روی میزبان مالک نیست. هیچ ادعایی دربارهٔ اجرای محلی نشده است.
3. سیاست‌های 90/30/365 روزه تصمیم فنی V1 هستند، نه تأیید حقوقی یا انطباق قانونی. قبل از فعال‌سازی روی دادهٔ واقعی باید با قراردادها و jurisdictionهای مربوط بررسی شوند.
4. Business_IDهای قدیمی وارد نشده‌اند؛ فقط داده‌های synthetic CI استفاده شدند. هیچ legacy ID صرفاً بر اساس literal ورک‌فلو پذیرفته نشد.
5. هیچ داده یا migration روی live `crm_state` اعمال نشده است. نقش‌های live، Sheet، Qdrant، Provider، Credential، Docker/Deployment و workflowها دست‌نخورده ماندند.

## مرز معماری باقی‌مانده

- M001–M004 و 004a ثابت و بدون تغییر ماندند.
- فایل قدیمی `database/migrations/005_phase1_provider_update_poll_state.sql` بدون تغییر و خارج از manifest باقی ماند.
- M006 همچنان برای نسخهٔ اولیهٔ webhook deferred است؛ فقط با معرفی polling/cutover دوباره فعال می‌شود.
- مشکل webhook early-ack باید با commit-before-ack در API پایدار PostgreSQL حل شود؛ M006 راه‌حل آن نیست.
- ورک‌فلو اصلی `bale_crm 2` (79 node، version `29891f5a-6702-43e5-a485-e6567da7a465`) inactive/unpublished/unchanged باقی ماند.
- Phase 4 paused باقی ماند.

## نتیجه

M005 به‌عنوان migration افزایشی V1 در repo اصلی merge شده و CI سه‌گانهٔ PostgreSQL/Concurrency/PowerShell را با موفقیت گذرانده است. مرحلهٔ بعد، کامل‌کردن ماتریس تست redaction برای تمام کلاس‌ها و سپس ادامهٔ Package B است؛ هیچ انتشار یا اعمالی روی محیط live از این گزارش مجاز یا انجام‌شده تلقی نمی‌شود.
