# گزارش اعتبارسنجی PostgreSQL بستهٔ B — موتور نسخه‌بندی Business Config

**تاریخ:** ۲۰۲۶-۱۱-۲۰  
**وضعیت:** پیاده‌سازی زیرساختی V1 و آزمون مصنوعی PostgreSQL تأیید شد؛ اتصال منبع، فعال‌سازی واقعی Config و انتشار Runtime همچنان انجام نشده‌اند.

## نتیجه

PR شمارهٔ ۶ با عنوان feat(phase1): add Business Config revision engine به شاخهٔ main ادغام شد.

- نشانی PR: https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/pull/6
- Commit ادغام Squash: b3f09a09f09388f178a3188ce7a59f9afb3a7c54
- GitHub Actions نهایی: [Run 44734364718](https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/actions/runs/44734364718)
- نتیجه: هر سه Job با وضعیت **SUCCESS** تمام شدند.

## دامنهٔ پیاده‌سازی

### Migration 006 — 006_phase1_business_config_revision_engine

زیرساخت PostgreSQL برای Revision غیرقابل‌تغییر Config، Snapshot Hash، اعتبارسنجی deterministic نسخهٔ V1، جریان وضعیت Draft/Validated/Approved/Active/Superseded/Rejected/Cancelled، Current Pointer و فعال‌سازی با CAS اضافه شد. APIهای audit، ایجاد Draft، ویرایش Draft، validation، approval، activation، rollback-draft و pin/read کردن Config برای Response Batch نیز در همین بسته قرار دارند.

### Migration 007 — 007_phase1_business_config_guarded_evidence_and_pinning

کلاس Retention مستقل برای Config Activation Evidence، انتساب Policy از سمت DB، زمان Retention متصل به پایان وضعیت Revision، مسیر محدود Source Verifier، redaction کنترل‌شده، مجوز یک‌بارمصرف تراکنشی برای pin کردن Config به Response Batch و گسترش purge allowlist اضافه شد.

### Migration 008 — 008_phase1_config_evidence_reverification

امکان ثبت Evidence جایگزین برای همان Revision غیرقابل‌تغییر اضافه شد. Source Verifier می‌تواند Evidence قبلی را به وضعیت محدودکننده‌ای مانند STALE ببرد و Evidence جدیدی ثبت کند. Rollback این Migration در صورت وجود چند Evidence برای یک Revision، از بازگرداندن قید یکتایی به‌شکل ناامن خودداری می‌کند.

ماتریس Retention از ۱۸ به **۲۱ کلاس** توسعه یافت: کلاس‌های موجود، Config Snapshot، Config Audit، Config Activation Evidence و Platform Governance در آزمون matrix پوشش داده شدند.

## شواهد آزمون

| بخش | نتیجه |
|---|---|
| postgres-17-sandbox | PASS — Apply زنجیرهٔ ۰۰۱ تا ۰۰۸، همهٔ Smokeها، rollback معکوس ۰۰۸→۰۰۱ و تأیید پاک‌بودن Schema |
| postgres-17-identity-concurrency | PASS — تست‌های دو-نشستی موجود، ثبت Business/Lifecycle، idempotency ساخت Config Draft و Activation CAS |
| windows-powershell-preflight | PASS — parse اسکریپت‌ها در Windows PowerShell 5.1 و checksumها در PowerShell 5.1 و 7 |

جزئیات concurrency جدید:
- دو درخواست هم‌زمان با payload و idempotency key یکسان، تنها **یک Revision و یک Audit Event** ایجاد کردند؛ هر دو پاسخ به همان Revision اشاره کردند.
- دو Activation هم‌زمان با expected-current یکسان، دقیقاً یک برنده داشتند: activated و version_conflict.
- وضعیت نهایی، یک Revision فعال و یک Revision برنده در Current Pointer را نشان داد.

Checksumهای نرمال‌شدهٔ نهایی:

| Migration ID | SHA-256 |
|---|---|
| 005_phase1_retention_policy_and_purge | 606720a46107644d3cb83bed92d8848993452e0a7ecc6c3e826b6b6ccf1e6d0a |
| 006_phase1_business_config_revision_engine | ac1dd77f9191b765158083cbae03c2c5e14daffcf3a862c8f849ae861daeaf72 |
| 007_phase1_business_config_guarded_evidence_and_pinning | 9a169791def46566db9c659ade27dad87fca47fb0f46ffcf9e22b4facc3ec23d |
| 008_phase1_config_evidence_reverification | 9502384bec3927609163c7b8d43148fe1cfbf7736421afa2cca41159a9ef403b |

## مرز اعتبار نتیجه

این نتیجه فقط اثبات اجرای Migrationها و تست‌های مصنوعی در **GitHub-hosted PostgreSQL 17.11 موقت** است؛ تمرین محلی Docker یا شاهدی از دیتابیس زندهٔ crm_state نیست.

در این تغییر:
- هیچ دادهٔ واقعی Business/Customer/Price/Source خوانده یا نوشته نشد.
- هیچ Source Binding واقعی، Credential، Google Sheet، Qdrant، Provider، مجوز Production یا deployment ساخته/تغییر داده نشد.
- هیچ Config واقعی برای Business فعال نشد و هیچ projection به Sheet انجام نشد.
- هیچ n8n workflow اجرا، منتشر یا فعال نشد.
- bale_crm 2 بدون تغییر، inactive/unpublished باقی ماند؛ Phase 4 همچنان paused است.
- Migration مفهومی polling یعنی M006 safe-ack همچنان deferred است. Migration فیزیکی با شناسهٔ 006_phase1_business_config_revision_engine مربوط به Package B Config است و با طراحی polling یکی نیست.

## ادامهٔ وابستگی‌ها

گام بعدی Package C1 است: ساخت زیرساخت Source Connection/Binding فقط در وضعیت PENDING_VERIFICATION و disabled، با دادهٔ مصنوعی و تست‌های مجاز. این کار به معنی اتصال منبع واقعی یا اعطای مجوز خواندن نیست. سپس Package D برای Money Unit/Profile/Evidence/Guard تکمیل می‌شود. فعال‌سازی واقعی Config فقط بعد از شواهد دقیق C1/D و تأییدهای لازم مجاز خواهد بود؛ C2 Resolver/Sync/Qdrant و یکپارچه‌سازی Answer Core بعد از آن باقی می‌مانند.