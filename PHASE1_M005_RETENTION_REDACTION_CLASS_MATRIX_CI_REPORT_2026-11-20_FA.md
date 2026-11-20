# گزارش تکمیل ماتریس پاک‌سازی M005 — 2026-11-20

## نتیجه

<badge color="success">PASS — هر ۳ job</badge>

PR #5 با عنوان `test(phase1): run complete M005 retention redaction matrix in CI` در شاخهٔ اصلی ادغام شد.

- PR: https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/pull/5
- Merge commit: `e69d0241a16c5939222c4a75aea0688239163da9`
- GitHub Actions run: https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/actions/runs/44721655340
- Run number: 61
- CI head commit: `d278d7c0b5fd8b3edcf23969016830a84f5bdb27`

## محدودهٔ تست

Fixture مستقل و rollback-only با نام `database/tests/005_phase1_retention_purge_class_matrix_smoke.sql` به هر دو job مبتنی بر PostgreSQL متصل شد. تست همهٔ ۱۷ کلاس فعال Business و کلاس مستقل Platform را از مسیر واقعی API پاک‌سازی اجرا می‌کند:

1. inbound payload و conflict detail
2. provider update payload و conflict detail
3. response content و conflict detail
4. outbound message content و conflict detail
5. provider receipt detail و conflict detail
6. customer-state delta و conflict detail
7. identity operation audit
8. provider update operation audit
9. coordinator event detail
10. business lifecycle audit
11. purge operation audit
12. Platform retention governance audit

ماتریس برای هر کلاس، تعداد رکوردهای redacted را کنترل می‌کند و پس از آن، محتوای حساس را در برابر حفظ شناسه‌ها، Business scope، کلیدهای idempotency/provider، status، hashها و metadataهای لازم audit بررسی می‌کند. همچنین حالت‌های unresolved/review/unknown را کنترل می‌کند. یک رسید `review_required` نیز به‌صورت مشخص اضافه شد تا تا پیش از اعمال/حل شدن، expiry یا redaction نگیرد.

این Fixture فقط داده‌های ساختگی می‌سازد و در پایان rollback می‌شود؛ برای تست زمان انقضا، تنها مقدار `retention_expires_at` به‌صورت کنترل‌شده در محیط rollback-only عقب برده می‌شود. این تست به معنی اجرای purge روی دادهٔ زنده نیست.

## شواهد CI

| Job | نتیجه | موارد تأییدشده |
|---|---|---|
| `postgres-17-sandbox` | PASS | PostgreSQL 17.11، checksum، Apply 001–005، lifecycle smoke و ماتریس ۱۸کلاسه، rollback معکوس 005→001 و تأیید پاک بودن schema |
| `postgres-17-identity-concurrency` | PASS | Apply و هر دو Smoke؛ تست‌های دو-نشستی identity/ingress/outbox، provider ordering و M005 registration/lifecycle CAS؛ تأیید دیتابیس disposable |
| `windows-powershell-preflight` | PASS | parse اسکریپت‌ها در Windows PowerShell 5.1 و checksum در PowerShell 5.1 و PowerShell 7 |

## اصلاح checksum نسخهٔ جاری M005

پس از ادغام PR #4، یک اصلاح یک‌خطی در مسیر پاک‌سازی `response_content` در نسخهٔ main وجود داشت: متن پاسخ به‌جای NULL با marker برابر `[redacted]` جایگزین می‌شود. محتوای Migration تغییر کرده بود، اما checksum داخل ledger و allowlist ابزار PowerShell همان مقدار نسخهٔ قبلی مانده بود؛ بنابراین CI بعدی پیش از اجرای تست‌ها checksum mismatch گزارش کرد.

PR #5 checksum نرمال‌شدهٔ فعلی را در فایل Migration و `database/sandbox/Sandbox.Common.ps1` هماهنگ کرد:

```text
606720a46107644d3cb83bed92d8848993452e0a7ecc6c3e826b6b6ccf1e6d0a
```

این مقدار به‌طور مستقل در Linux PostgreSQL job و Windows PowerShell 5.1/7 تأیید شد. checksum قبلی `7df523...` در گزارش PR #4، به نسخهٔ همان زمان تعلق دارد و برای سابقهٔ آن CI حفظ شده است.

## مرز ایمنی و مواردی که انجام نشدند

- فقط GitHub-hosted PostgreSQL 17.11 disposable و CI ویندوزی استفاده شد.
- Local Docker rehearsal انجام نشد؛ Remote Desktop Commander در این جلسه متصل نبود.
- Migration روی `crm_state` زنده اجرا نشد.
- هیچ Business_ID واقعی import نشد.
- هیچ تغییر در n8n، Google Sheets، Qdrant، provider، credential، production grants یا deployment انجام نشد.
- `bale_crm 2` همچنان inactive/unpublished و بدون تغییر است؛ Phase 4 paused باقی ماند.
- M001–M004 و 004a تغییر نکردند. فایل قدیمی `005_phase1_provider_update_poll_state.sql` همچنان خارج از manifest است و M006 deferred باقی می‌ماند.

## گام بعدی

با بسته شدن ماتریس M005، مرحلهٔ فنی بعدی بازبینی قرارداد و سپس تکمیل **Package B — Config Engine** است. پیاده‌سازی باید additive، قابل rollback و صرفاً در محیط آزمایشی بماند؛ فعال‌سازی Config یا هر اتصال به live CRM به گیت جداگانه نیاز دارد.

---
