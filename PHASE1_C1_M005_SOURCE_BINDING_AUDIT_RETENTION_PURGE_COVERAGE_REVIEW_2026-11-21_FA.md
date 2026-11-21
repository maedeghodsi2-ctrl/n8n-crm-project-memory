# ممیزی پوشش Retention و Purge برای C1 — کلاس source_binding_audit

**تاریخ:** 2026-11-21  
**مالک:** Phase 1  
**Operation ID:** COORD-2026-11-21-P1-020  
**وضعیت:** DOCS-ONLY / STATIC-REPOSITORY-READ / NO_DDL / NO_DATABASE_EXECUTION  
**دامنه:** فقط تطبیق کد منبع Migrationهای 005 تا 008، کاتالوگ منطقی Retention، Engineering Defaults و طرح C1.  
**نتیجهٔ کلیدی:** کلاس منطقی `source_binding_audit` در اسناد وجود دارد، اما در کاتالوگ فیزیکی فعلی PostgreSQL و allowlist نهایی Purge وجود ندارد. پس هیچ policy فعال، assignment trigger، redaction path یا purge API فیزیکی برای آن اثبات نشده است.

---

## 1. خلاصهٔ تصمیم

C1 به یک مسیر Retention مستقل و Business-scoped برای تاریخچهٔ Resource Claim، نسخه‌های Source Connection و نسخه‌های Business Source Binding نیاز دارد. یک کلاس کافی است:

`BUSINESS / source_binding_audit`

این کلاس باید lifecycle این سه لایه را پوشش دهد؛ از جمله claim، اولین activation، review/rejection، disable/revoke، انتقال مالکیت، predecessor claim و اتصال‌های قدیمی/جدید. این گزارش کلاس جدید جداگانه‌ای برای Connection یا Binding پیشنهاد نمی‌کند.

**مبنای مهندسی منتخب برای audit metadata:** 365 روز از timestamp رویداد دیتابیس، با disposition برابر `REDACT_CONTENT`. این مقدار از Engineering Defaults نسخهٔ 2026-11-20 می‌آید؛ یک engineering default است، نه نظر حقوقی، تأیید قرارداد، گواهی انطباق یا اثبات اجرای فیزیکی. policy واقعی فقط زمانی وجود دارد که migration مجاز، کلاس و policy هر Business را ایجاد کند و مسیر write/purge آن با acceptance مستقل اثبات شود.

پیشنهاد اجرایی آینده:
- افزودن کلاس و policyهای Business در migration افزایشی بعدی C1، پس از بسته‌شدن owner/source و retention gates؛
- ساخت جدول append-only اختصاصی و trigger تخصصی assignment/redaction، به‌جای تکیهٔ مستقیم بر trigger عمومی M005؛
- ثبت event در همان transaction تغییر وضعیت Claim/Connection/Binding؛
- استفاده از capabilityهای موجود به‌صورت محدود: verifier برای نوشتن event و retention worker برای redaction؛
- ترجیح یک purge API اختصاصی و محدود برای این کلاس، به‌جای توسعهٔ بیشتر allowlist عمومی M007؛
- fail-closed در policy/hold lookup ناموجود، مبهم یا غیرقابل دسترس.

هیچ‌کدام از موارد پیشنهادی در این گزارش به‌عنوان DDL یا مجوز اجرا تلقی نمی‌شود.

## 2. اسناد و نسخه‌های تطبیق‌داده‌شده

| منبع | Git blob SHA | استفاده در این ممیزی |
|---|---|---|
| `database/migrations/005_phase1_retention_policy_and_purge.sql` | `337077dd507c1f1321d81f40076b9cfb897c2392` | کاتالوگ اولیه، policyها، holdها، assignment trigger، lifecycle و purge |
| `database/migrations/006_phase1_business_config_revision_engine.sql` | `1fe94257d184a43d57248e64a00d302bbb67d17f` | افزودن دو کلاس Config و جایگزینی تابع Purge |
| `database/migrations/007_phase1_business_config_guarded_evidence_and_pinning.sql` | `1b21c98288a91770339a4a708fe1713bb7fb64f6` | افزودن کلاس Activation Evidence و نسخهٔ نهایی فعلی تابع Purge |
| `database/migrations/008_phase1_config_evidence_reverification.sql` | `45c413270d0a6f7ed5feae31d5f8aff17daa931e` | بررسی تغییرات بعدی؛ در این migration ارجاع Retention/Purge مشاهده نشد |
| `PHASE1_M005_CANONICAL_RETENTION_RECORD_CLASS_CATALOG_DRAFT_2026-11-17.md` | `272ccf49149d141a87cb82e63acb25b406c6e68f` | کلیدهای منطقی candidate و شرایط اولیهٔ source_binding_audit |
| `PHASE1_PHASE4_ENGINEERING_DEFAULTS_AND_SIMPLIFICATION_DECISIONS_V1_2026-11-20_FA.md` | `533d99255b8ae5b242ef61eb354ea50a04bb8c47` | Retention tiers، redaction و unknown-hold default |
| `PHASE1_M005_RETENTION_LIFECYCLE_POSTGRESQL_CI_VALIDATION_REPORT_2026-11-20_FA.md` | `f093264f25cc21040b3340536dc179f6300a3f98` | شواهد اولیهٔ M005 lifecycle/hold/purge CI |
| `PHASE1_M005_RETENTION_REDACTION_CLASS_MATRIX_CI_REPORT_2026-11-20_FA.md` | `1fc115ffe198c787260b8da586ec87e4c1992847` | شواهد ماتریس 17 Business + 1 Platform کلاس M005 |
| `PHASE1_C1_SOURCE_REGISTRY_ADDITIVE_MIGRATION_PROPOSAL_V1_2026-11-21.md` | `28e98f997b8a258cbc36c025867fe6d8a7d71755` | مدل فعلی Resource Claim / Connection version / Binding version و eventهای موردنیاز |

این بررسی فقط روی محتوای فعلی این فایل‌ها انجام شده است. اتصال PostgreSQL، بررسی catalog زنده، بررسی role membership روی target، parser/CI، اجرای SQL یا purge واقعی صورت نگرفت.

## 3. تفکیک کاتالوگ منطقی از کاتالوگ فیزیکی

### 3.1 وضعیت فیزیکی زنجیرهٔ 001–008

تعداد کلاس‌ها باید به تفکیک migration خوانده شود؛ گفتن اینکه «M005 به‌تنهایی 21 کلاس دارد» دقیق نیست:

| مرحله | کلاس‌های اضافه‌شده | تعداد Business تجمعی | Platform تجمعی |
|---|---|---:|---:|
| M005 اولیه | 17 کلاس Business + `retention_governance_audit` | 17 | 1 |
| M006 | `business_config_revision_snapshot` و `business_config_revision_audit` | 19 | 1 |
| M007 | `business_config_activation_evidence` | 20 | 1 |
| M008 | در فایل بررسی‌شده کلاس Retention/Purge جدیدی اضافه نمی‌کند | 20 | 1 |

بنابراین زنجیرهٔ فعلی 001–008 در مجموع 20 کلاس Business و یک کلاس Platform، یعنی 21 کلاس، در کاتالوگ فیزیکی تعریف می‌کند.

M005 در خطوط 37–64 کاتالوگ را ایجاد و 17 کلاس Business و یک کلاس Platform را seed می‌کند. M006 در ابتدای فایل خود دو کلاس Config را به همان کاتالوگ و برای Businessهای موجود به `retention_policies` اضافه می‌کند. M007 نیز `business_config_activation_evidence` را به کاتالوگ و policyهای Business اضافه می‌کند. در M008 هیچ ارجاعی به `retention_record_class_catalog`، `retention_policies` یا `purge_business_retention` در ممیزی ایستا پیدا نشد.

### 3.2 وضعیت source_binding_audit

در کاتالوگ منطقی، `source_binding_audit` یک candidate با scope برابر BUSINESS است. شرح قدیمی آن، audit lifecycle مربوط به `source_connections/business_source_bindings` را پوشش می‌دهد. مدل C1 فعلی علاوه بر این دو، `source_resource_claims` و predecessor/transfer provenance را اضافه کرده است؛ پس هنگام پیاده‌سازی باید دامنهٔ همان کلید منطقی به‌صورت روشن شامل هر سه لایه شود.

در سه migration 005/006/007، درج فیزیکی `source_binding_audit` مشاهده نشد. در allowlist نهایی تابع Purge که M007 آن را با `CREATE OR REPLACE FUNCTION crm_control.purge_business_retention` تعریف کرده، این کلاس نیز وجود ندارد. بنابراین:
- کلاس صرفاً logical candidate است؛
- policy فعال per-Business برای آن اثبات نشده؛
- trigger assignment/redaction برای آن وجود ندارد؛
- مسیر Purge برای آن وجود ندارد؛
- CI موفق کلاس‌های دیگر، این کلاس را پوشش نمی‌دهد.

همین تمایز برای `source_sync_job`، `source_event_receipt` و `catalog_projection_content` نیز لازم است. آن‌ها هم در کاتالوگ منطقی candidate هستند، نه مجوز یا policy فعال برای ساخت داده و projection.

## 4. مسیر واقعی Policy و Assignment در M005

### 4.1 کاتالوگ و policy per-Business

M005 این ساختارها را ایجاد می‌کند:
- `crm_control.retention_record_class_catalog`: scope، class، positive retention_days، clock_start_rule، expiry_action و v1_enabled؛
- `crm_control.retention_policies`: policy_id، Business_ID، record_class، version، retention_days، status، effective_from، creator و evidence reference؛
- unique index برای حداکثر یک policy فعال به ازای Business_ID + record_class؛
- namespace مستقل `platform_retention_policies` برای کلاس Platform.

Policyهای Business موجود با cross join بین Business Registry و کلاس‌های Business دارای `v1_enabled=true` seed می‌شوند. Trigger ثبت Business جدید نیز همین کاتالوگ را می‌خواند و برای Business تازه policyهای فعال کاتالوگ را provision می‌کند. در نتیجه، اگر `source_binding_audit` روزی با `v1_enabled=true` به کاتالوگ اضافه شود، طراحی فعلی M005 می‌تواند policy آن را برای Businessهای موجود و آینده bootstrap کند؛ اما فقط در صورتی که migration افزایشی جدید آن کلاس را واقعاً اضافه کند و completeness هر Business را verify کند.

### 4.2 محدودیت trigger عمومی M005

تابع `crm_control.assign_business_retention_policy()` یک trigger عمومی اما دارای parent-map محدود است. کلاس و والد از trigger arguments ثابت می‌آیند؛ caller نباید بتواند record_class یا policy_id انتخاب کند. تابع برای INSERT policy فعال Business را resolve کرده و policy ID، class و expiry را می‌گذارد. برای UPDATE، Business scope، class و policy ID را immutable می‌کند و فقط redaction timestamp را مدیریت می‌کند.

اما منطق محاسبهٔ terminal time داخل CASE روی نام جدول‌های شناخته‌شده نوشته شده و `source_binding_audit` در این parent/table map نیست. بنابراین اضافه‌کردن یک trigger با برچسب `direct` به‌تنهایی کافی نیست: باید مشخص شود ساعت event از کجا می‌آید و چه eventی terminal/expiry را آغاز می‌کند. برای C1، trigger تخصصی audit که دقیقاً timestamp رویداد را از دیتابیس بگیرد، از گسترش ضمنی این CASE عمومی امن‌تر و شفاف‌تر است.

## 5. مسیر واقعی Hold و Purge

### 5.1 Hold namespace

M005 دو namespace جدا دارد:
- `retention_holds`: Business_ID + record_class + policy_id؛ unique index برای یک hold فعال به ازای Business_ID + class؛
- `platform_retention_holds`: مستقل و فقط برای policyهای Platform.

APIهای Business hold و release تحت `crm_platform_admin` اجرا می‌شوند و رویدادهای governance را در policy Platform ثبت می‌کنند. API مستقیم table DML به runtime/migrator و capabilityهای عادی داده نشده است.

تابع Purge Business قبل از انتخاب رکوردهای منقضی‌شده، وجود hold فعال دقیق همان Business_ID + record_class را بررسی می‌کند؛ اگر hold فعال باشد، مقدار صفر برمی‌گرداند. Hold release یک transition جداگانه و auditشده است.

### 5.2 محدودیت مهم: UNKNOWN hold

Engineering Defaults مقرر می‌کند که **unknown legal-hold state برابر held** باشد. M005 جدول hold و API place/release دارد، اما یک state سه‌حالتهٔ پایدار `clear / held / unknown` یا status مستقل برای «نتوانستیم وضعیت را تعیین کنیم» تعریف نکرده است.

در نتیجه، برای C1 نباید «عدم مشاهدهٔ یک hold row» را در همهٔ شرایط به معنی clear تلقی کرد. نبودن hold فقط وقتی clear محسوب می‌شود که lookup روی target معتبر، policy درست، Business_ID درست و class دقیق، موفق و بدون ابهام انجام شده باشد. اگر lookup خطا دهد، policy/hold scope غایب یا مبهم باشد، role دسترسی نداشته باشد یا integrity قابل اتکا نباشد، purge باید blocked/held شود؛ نه اینکه صرفاً چون نتیجه‌ای برنگشته ادامه دهد. این یک requirement برای مسیر جدید C1 است، نه ادعای وجود tri-state API در M005.

### 5.3 نسخهٔ نهایی Purge در M007

تابع Purge در مسیر فعلی چند بار به‌صورت افزایشی جایگزین شده است:
- M005 پایهٔ `purge_business_retention` را با allowlist اولیه می‌سازد؛
- M006 همان تابع را برای دو کلاس Config گسترش می‌دهد؛
- M007 نسخهٔ جاری را برای `business_config_activation_evidence` نیز گسترش می‌دهد.

نسخهٔ نهایی M007:
- `SECURITY DEFINER` با search_path ثابت دارد؛
- capability `crm_retention_worker` را بررسی می‌کند؛
- batch size را به بازهٔ 1..500 محدود می‌کند؛
- hold فعال را قبل از purge بررسی می‌کند؛
- class را از CASE ثابت allowlist می‌گیرد؛
- رکوردهای منقضی‌شده را با `FOR UPDATE ... SKIP LOCKED` و به‌صورت bounded انتخاب می‌کند؛
- ستون‌های محتوایی تعریف‌شده برای همان class را redact می‌کند و `retention_redacted_at` دیتابیسی می‌گذارد؛
- تعداد رکوردهای redacted را در `retention_purge_operations` ثبت و فقط count را برمی‌گرداند.

این API در نسخهٔ فعلی هیچ branch برای `source_binding_audit` ندارد. اضافه‌کردن نام کلاس به کاتالوگ به‌تنهایی مسیر redaction را ایجاد نمی‌کند.

## 6. Engineering Defaults و معنی آن‌ها

Engineering Defaults مورخ 2026-11-20 سه tier را انتخاب می‌کند:
- محتوای terminal: 90 روز از terminal completion یا explicit conflict disposition؛
- diagnostic جزئیات حل‌شده: 30 روز از resolution؛
- audit/governance metadata: 365 روز از event.

برای `source_binding_audit` tier سوم مناسب‌ترین default است: 365 روز از event timestamp تولیدشده در دیتابیس، سپس REDACT_CONTENT. این انتخاب:
- تصمیم مهندسی V1 است؛
- قانونی/قراردادی بودن آن را تأیید نمی‌کند؛
- سیاست per-Business فعال نمی‌سازد؛
- به‌تنهایی اجازهٔ پاک‌سازی eventهای فعال/مورد اختلاف/مورد نیاز برای replay یا transfer را نمی‌دهد.

همچنین Engineering Defaults می‌گوید source-event receipts، source bindings و Qdrant catalog projections تا زمانی که Package C و مسیر حذف/read-back آن پیاده‌سازی و اثبات نشده‌اند، disabled بمانند. این دستور با پیشنهاد C1 برای ایجاد audit history تضاد ندارد: audit lifecycle می‌تواند جزء کنترل‌پلین باشد، اما source sync و Qdrant projection همچنان قابلیت‌های جدا و gated هستند.

## 7. پوشش CI و مرز شواهد

### 7.1 M005 class-matrix CI

PR #5 / run `44721655340` در GitHub-hosted PostgreSQL 17.11:
- 17 کلاس Business موجود در نسخهٔ M005 و یک کلاس Platform را از مسیر purge اجرا کرده؛
- سه job شامل PostgreSQL sandbox، دو-session concurrency و Windows PowerShell/checksum با موفقیت تکمیل شده‌اند؛
- hold فعال، unresolved/review_required، redaction metadata و tenant/policy boundaries در fixtureها بررسی شده‌اند.

این ماتریس 18 کلاسه، ماتریس اولیهٔ M005 است؛ نه 21 کلاس زنجیرهٔ فعلی و نه source_binding_audit. کلاس‌های Config که در M006/M007 اضافه شدند، به‌عنوان کلاس مستقل جدید در همین M005 PR#5 matrix محسوب نشده‌اند. شواهد جداگانهٔ Package B و migrationهای 006/007 وجود دارند، اما هیچ‌کدام اجرای آیندهٔ source_binding_audit را اثبات نمی‌کنند.

### 7.2 محدودیت شواهد

- CI روی PostgreSQL موقت GitHub اجرا شده؛ به معنی اعمال M005–M008 در crm_state نیست.
- CI نتیجهٔ purge source_binding_audit را ندارد چون کلاس و API هنوز وجود ندارند.
- CI membership/grant واقعی `crm_source_verifier` یا `crm_retention_worker` روی target بعدی C1 را اثبات نمی‌کند.
- CI policy و hold واقعی یک Business را provision یا تأیید نمی‌کند.
- هیچ Google Sheet/Qdrant/source/real customer row در این ممیزی خوانده نشده است.

## 8. طراحی پیشنهادی integration آیندهٔ C1

این بخش recommendation طراحی است، نه migration source و نه approval برای اجرا.

### 8.1 کاتالوگ و policy seed

در migration افزایشی C1 پس از 001–008:
1. کلید دقیق `BUSINESS / source_binding_audit` اضافه شود؛
2. clock start برابر رویداد مشخصی مانند `source_binding_audit_event_occurred_at` باشد که خود دیتابیس تولید می‌کند؛
3. tier منتخب 365 روز و expiry action برابر `REDACT_CONTENT` ثبت شود؛
4. کلاس تنها در همان migration فعال شود که جدول audit، writer/trigger، hold path و purge path آن نیز در همان بسته حاضر و قابل تست باشند؛
5. برای Businessهای موجود policy فعال و یکتا provision شود و completeness آن بررسی شود؛
6. Businessهای آینده از Bootstrap trigger موجود M005 policy همان class را دریافت کنند؛
7. هیچ policy برای class به‌صورت جداگانه یا زودتر از مسیر قابل اجرا seed نشود.

### 8.2 جدول append-only و audit event

جدول پیشنهادی: `crm_control.source_binding_audit` با ستون‌های حداقلی:
- `audit_event_id` UUID؛
- `business_id TEXT NOT NULL`؛
- `event_type` از finite allowlist؛
- `resource_claim_id`، `source_connection_id`، `source_binding_id` در صورت ارتباط با آن event؛
- `predecessor_resource_claim_id` و transfer correlation reference فقط برای provenance کنترل‌پلین؛
- `actor_principal` از `session_user`؛
- `reason_code` از finite vocabulary، نه free text دلخواه؛
- `evidence_reference` opaque ID/hash؛ نه URL حاوی secret، credential، OAuth token یا raw source data؛
- `event_metadata` محدود و sanitize‌شده؛
- `occurred_at` از ساعت دیتابیس؛
- `idempotency_key` و request fingerprint با unique scope روی Business؛
- `retention_policy_id`، `retention_record_class='source_binding_audit'`، `retention_terminal_at`، `retention_expires_at` و `retention_redacted_at`.

برای انتقال بین دو Business، دو event در دو tenant scope جدا ثبت شود؛ event قدیمی برای release در Business قبلی و event جدید برای claim جدید در Business مقصد. هر دو می‌توانند یک transfer correlation reference مشترک داشته باشند؛ اما predecessor reference فقط provenance کنترل‌پلین است، نه مجوز خواندن دادهٔ Business قبلی. از raw Sheet rows، customer data، credential ID، token، email/display name principal یا secret در audit payload استفاده نشود.

### 8.3 Trigger و نویسندهٔ مجاز

- جدول append-only باشد؛ DELETE ممنوع باشد.
- INSERT فقط از یک API محدود مانند `crm_control.record_source_binding_audit(...)` یا از مسیر SECURITY DEFINER داخل transitionهای C1 صورت بگیرد.
- writer باید actor را از `session_user` استخراج کند و event_time را از ساعت دیتابیس بگیرد؛ caller نباید actor، Business_ID، occurred_at، policy_id یا class را انتخاب کند.
- idempotency replay با همان key و همان fingerprint نتیجهٔ duplicate_noop بدهد؛ همان key با fingerprint متفاوت conflict/review_required بسازد.
- audit insert باید در همان transaction تغییر وضعیت Claim/Connection/Binding انجام شود؛ state transition بدون audit commit نشود.
- `crm_source_verifier` در migration 006 به‌عنوان capability role شناخته شده است، اما وجود role در preflight فایل به‌تنهایی membership/grant واقعی روی stage را ثابت نمی‌کند. پیش از استفاده باید role، membership و exact EXECUTE grant در target مجاز re-read شود.
- direct INSERT/UPDATE/DELETE روی جدول برای `crm_runtime`، `crm_migrator`، workflow credentials و اپراتورهای عادی ممنوع بماند.

### 8.4 Redaction trigger

از الگوی تخصصی `protect_business_config_revision_audit()` در M006 و `protect_business_config_activation_evidence()` در M007 استفاده شود؛ نه فرض اینکه trigger عمومی M005 بدون تغییر برای این جدول مناسب است.

- INSERT: policy فعال همان Business/class resolve شود؛ actor، occurred_at، class، policy ID و expiry دیتابیسی تنظیم شوند.
- UPDATE عادی و DELETE: ممنوع.
- تنها `crm_retention_worker` از مسیر purge محدود بتواند یک‌بار فیلدهای محتوایی/metadata مجاز را redacted کند؛ تمام هویت، scope، event type، actor، occurred_at، idempotency, hash/referenceهای مجاز و retention metadata باید unchanged بمانند.
- redacted row قابل restore یا تغییر مجدد نباشد.
- evidence reference باید یک شناسه/هش opaque باشد و نباید محتوای سند خارجی یا secret را در خود داشته باشد؛ نگهداری سند مقصد، اگر وجود داشت، policy جداگانه می‌خواهد.

### 8.5 Hold و شرایط eligibility

- از Business hold namespace موجود M005 برای class دقیق `source_binding_audit` استفاده شود؛ APIهای place/release همان مسیرهای محدود admin باشند.
- hold یک کلاس Business، hold همهٔ Qdrant projection یا همهٔ source data نیست. هر external copy class خودش را لازم دارد.
- purge فقط پس از expiry و پس از رفع تمام eligibility blockers انجام شود: audit موردنیاز برای claim فعال، resource/connection/binding reference فعال طبق تعریف نهایی، transfer/sync/delete/reconciliation در حال انتظار، unresolved/review_required یا legal hold.
- قاعدهٔ قدیمی catalog می‌گوید تا وقتی هیچ active binding به آن record اشاره می‌کند و pending source sync/delete task باقی است purge نشود. تعریف دقیق «reference فعال به audit event» باید در acceptance freeze شود تا نه retention بی‌نهایت ناخواسته ایجاد شود و نه تاریخچهٔ موردنیاز زودتر از موعد پاک شود.
- اگر وضعیت hold یا policy قابل اعتماد خوانده نشود، purge blocked/held است. عدم دسترسی یا عدم قطعیت نباید clear تفسیر شود.

### 8.6 API محدود Purge

گزینهٔ کم‌ریسک‌تر برای C1 یک تابع اختصاصی مانند `crm_control.purge_source_binding_audit(p_business_id text,p_limit integer DEFAULT 100)` است:
- `SECURITY DEFINER` با search_path ثابت؛
- فقط `crm_retention_worker` حق EXECUTE داشته باشد؛
- batch limit سخت و محدود، مثلاً 1..500، و خروجی فقط count؛
- Business_ID از ورودی معتبر control-plane/role scope کنترل شود و class از داخل تابع ثابت باشد؛
- policy lookup، active hold check، unknown/error fail-closed؛
- فقط رویدادهای منقضی‌شده و eligible را با `FOR UPDATE SKIP LOCKED` بردارد؛
- metadata مشخص‌شده را redact و redacted_at را با ساعت دیتابیس ثبت کند؛
- count و outcome را در `retention_purge_operations` موجود ثبت کند؛ این جدول خودش از class `purge_operation_audit` استفاده می‌کند.

این گزینه نیاز به افزودن branch جدید به تابع عمومی M007 ندارد و rollback آن نیز محدودتر است. اگر در آینده تصمیم به گسترش تابع عمومی گرفته شد، migration باید تعریف دقیق M007 را جایگزین کند و rollback نیز همان نسخهٔ دقیق را restore کند؛ افزودن صرف یک CASE ناقص پذیرفتنی نیست.

## 9. Acceptance مستقل لازم برای C1

تست‌های آینده باید در suite مستقل C1/retention تعریف شوند؛ نه با تکرار ماتریس 17+1 M005 یا freeze کردن بی‌دلیل تست‌های قبلی. حداقل پوشش:

1. درج کلاس دقیق و policy per-Business برای تمام Businessهای موجود؛ بدون missing یا duplicate active policy.
2. Business جدید پس از migration از trigger bootstrap M005 همان policy را می‌گیرد.
3. policy missing/retired/ambiguous باعث توقف writer می‌شود؛ هیچ audit event بدون policy معتبر ساخته نمی‌شود.
4. actor، occurred_at، policy ID و class از session/database تعیین می‌شوند؛ caller نمی‌تواند آن‌ها را spoof کند.
5. eventهای Resource Claim، Connection version و Binding version در Business scope درست ثبت می‌شوند.
6. transfer بین دو Business دو event مستقل می‌سازد؛ predecessor link هرگز data grant نمی‌شود.
7. همان idempotency key + fingerprint نتیجهٔ duplicate_noop؛ key یکسان با fingerprint متفاوت conflict.
8. source row، Sheet content، PII غیرضروری، OAuth token، secret و n8n credential ID هیچ‌وقت وارد audit payload نمی‌شود.
9. UPDATE/DELETE عادی رد می‌شود؛ retention worker فقط یک redaction دقیق و برگشت‌ناپذیر می‌تواند انجام دهد.
10. رکورد unexpired، موردنیاز برای reference فعال، دارای sync/delete pending، unresolved یا review_required purge نمی‌شود.
11. hold فعال مانع purge می‌شود؛ پس از release، رکورد فقط در صورت انقضای زمان و رفع تمام شروط دیگر eligible می‌شود.
12. unknown/failed/ambiguous hold یا policy lookup نتیجهٔ purge را blocked/held می‌کند؛ نه clear.
13. batch limit نامعتبر رد؛ concurrency دو purge worker با SKIP LOCKED رکورد را دوباره redact یا count را دوباره ثبت نمی‌کند.
14. purge operation audit در `purge_operation_audit` ثبت می‌شود و هیچ محتوای raw برنمی‌گرداند.
15. exact EXECUTE grants و نبود direct DML برای runtime/migrator/credentialها بررسی می‌شود.
16. rollback و clean schema روی PostgreSQL 17.11 disposable، CI هر دو job و PowerShell checksum/preflight به‌صورت مستقل تأیید می‌شود.

## 10. گیت‌ها و موارد حل‌نشده

| مورد | وضعیت فعلی | شرط بسته‌شدن |
|---|---|---|
| C1 static architecture | Phase 4 ACK برای طراحی مستنداتی؛ نه DDL | این ACK صرفاً معماری را می‌بندد |
| source owner manifest | BLOCKED | منبع، Business_ID، principal، exact resource/tab/schema و اختیار مالک مشخص شود |
| explicit source Read permission | BLOCKED | مجوز Read-only واقعی و محدود به همان resource/field ثبت و تأیید شود |
| physical source_binding_audit class | ABSENT | migration افزایشی مجاز، class و policy واقعی را ایجاد کند |
| per-Business policy | NOT SEEDED | همهٔ Businessهای مربوط دقیقاً یک policy فعال معتبر داشته باشند |
| write/redaction triggers | ABSENT | append-only writer و redaction trigger مستقل، همراه با tests، پیاده‌سازی شود |
| purge allowlist/API | ABSENT | API اختصاصی C1 و exact grant اجرا و read-back شود |
| hold eligibility | PARTIAL FOUNDATION | policy/hold lookup نامطمئن باید held باشد؛ معنای active reference و external transfer evidence freeze شود |
| external Qdrant copy | SEPARATE / DISABLED | C1 read یا audit هیچ مجوز projection/delete برای Qdrant نمی‌دهد |
| PostgreSQL/CI | EXISTING BASELINE ONLY | C1 migration و acceptance مستقل روی disposable 17.11 |
| live/stage DB state | NOT TOUCHED IN THIS REVIEW | هر اقدام آینده نیازمند claim، target identity preflight و مجوز مستقل |

Legacy `005_phase1_provider_update_poll_state.sql` همچنان خارج از manifest و بدون تغییر می‌ماند. هیچ تغییر در M005 تا M008، checksum، runner یا CI به‌عنوان بخشی از این گزارش انجام نشده است.

## 11. گزارش اقدامات انجام‌نشده

در این ممیزی:
- هیچ SQL اجرا یا parse نشده؛
- هیچ CI یا smoke test مجدداً اجرا نشده؛
- هیچ اتصال PostgreSQL، role membership probe، grant یا credential operation انجام نشده؛
- هیچ Google Sheet، Source row، Qdrant collection یا customer/price data خوانده نشده؛
- هیچ workflow/n8n/Docker/host/volume/back-up تغییر نکرده؛
- هیچ purge واقعی یا policy/hold row ایجاد یا تغییر داده نشده؛
- هیچ C1 proposal، M005–M008 migration، rollback، manifest یا CI file ویرایش نشده است.

**نتیجهٔ نهایی:** M005 تا M007 چارچوب مناسبی برای policy per-Business، hold و bounded redaction فراهم کرده‌اند؛ اما `source_binding_audit` هنوز فقط کلید منطقی candidate است. برای فعال‌شدن آن باید در بستهٔ C1 یک class/policy، audit writer، specialized trigger و purge route مستقل و قابل‌آزمون اضافه شود. تا پیش از تحقق source-owner/read-permission و retention gates، C1 همچنان DOCS-ONLY و NOT APPROVED FOR DDL باقی می‌ماند.
