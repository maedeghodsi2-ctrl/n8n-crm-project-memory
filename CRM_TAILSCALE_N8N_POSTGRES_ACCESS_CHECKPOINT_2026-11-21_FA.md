# گزارش دسترسی Tailscale، n8n و PostgreSQL — 2026-11-21

**دامنه:** ادامهٔ کار CRM / Answer Core پس از راه‌اندازی Tailscale Funnel توسط مالک.  
**نوع شواهد:** USER_PROVIDED، LIVE_VERIFIED، EXECUTION_VERIFIED، HISTORICAL و NOT_TESTED مطابق هر بخش.

## 1. مسیر دسترسی

- تصویر ارائه‌شده توسط مالک نشان می‌دهد یک Funnel در حالت foreground، HTTP سرویس محلی `127.0.0.1:5678` را منتشر کرده است.
- متادیتای زندهٔ Workflowهای Bale در n8n همان hostname مربوط به Funnel را در URL وبهوک ثبت‌شده نشان می‌دهد. این با مسیر ارائه‌شده توسط مالک سازگار است.
- اتصال n8n CRM Server در این نشست قابل استفاده است و جست‌وجوی زنده **224 workflow** برگرداند.
- Funnel فعلی فقط همان سرویس n8n روی پورت 5678 را منتشر می‌کند؛ این به‌تنهایی دسترسی Shell/Windows Host یا پورت PostgreSQL را فراهم نمی‌کند.
- Desktop Commander در زمان بررسی هیچ دستگاه متصل‌شده‌ای گزارش نکرد. بنابراین دسترسی مستقیم به PowerShell، Docker Host، فایل‌های میزبان و تنظیمات داخلی n8n از این مسیر هنوز برقرار نیست.

## 2. وضعیت زندهٔ Workflowهای مرتبط

| Workflow | ID | Version | Nodes | Active / Published |
|---|---|---|---:|---|
| bale_crm 2 | `5JoiNHqrA5YFLnYS` | `29891f5a-6702-43e5-a485-e6567da7a465` | 79 | false / no active version |
| TEMP - Answer Core Interactive Pilot | `SOCV6GS0ZXJKUJTj` | `ca7c454f-a54a-483d-879d-0117b0e09732` | 27 | false / no active version |
| CRM PostgreSQL Credential Smoke Test | `aZzUXoe9lZBk77sQ` | `1bf8ae1f-c4e8-4f7d-be08-0bdafb2c67d1` | 2 | false / no active version |

- در `bale_crm 2` شش Agent پاسخ‌ساز در همان گراف اصلی حضور دارند؛ بنابراین هنوز دلیل فنی برای ساخت اتصال شش‌گانهٔ مجزا از Main اثبات نشده است.
- تاریخچهٔ ذخیره‌شدهٔ `bale_crm 2` در اتصال فعلی فقط یک نسخه را نشان می‌دهد.
- Answer Core Pilot تاریخچهٔ نسخه‌های مستقل متعددی دارد؛ آخرین نسخه، Guard وعدهٔ ذخیرهٔ حافظه بدون رسید موفق را سخت‌گیرانه‌تر می‌کند.
- این وضعیت Active=false با اجرای سرویس n8n یا فعال‌بودن Funnel یکی نیست. این دو Workflow در این اتصال عمداً draft/inactive هستند.

## 3. اتصال زندهٔ PostgreSQL

### Execution 5617 — اتصال فقط‌خواندنی

- Workflow: `CRM PostgreSQL Credential Smoke Test`
- Status: SUCCESS
- Event time: `2026-11-21T05:09:38.525Z`
- Database: `crm_state`
- PostgreSQL: `17.11`
- Database role: `crm_app`
- Query: فقط `SELECT` برای metadata اتصال و flags نقش.

نتیجه نشان داد Credential موجود به دیتابیس CRM متصل است. همین نقش `crm_app` دارای `SUPERUSER`، `CREATEDB` و `CREATEROLE` است؛ پس نباید برای عملیات عادی Customer Workflow به‌عنوان Runtime Credential استفاده شود.

### Execution 5618 — موجودی فقط‌خواندنی دیتابیس

- Status: SUCCESS
- Event time: `2026-11-21T05:12:33.449Z`
- Query: فقط خواندن `pg_catalog` و metadata دیتابیس/schema/relation؛ هیچ ردیف عملیاتی، اطلاعات مشتری، DDL یا داده‌ای تغییر نکرد.
- Databaseهای موجود روی همان PostgreSQL server: `crm_state`، `n8n_migration_test`، `postgres`.
- دیتابیس جاری Credential همچنان `crm_state` است.
- Schemaهای غیرسیستمی در `crm_state`: فقط `phase4_smsir`.
- Relationهای دیده‌شده در `crm_state`:
  - `phase4_smsir.inbound_action_confirmation`
  - `phase4_smsir.inbound_receipt_ledger`
- Schemaهای `crm_control`، `crm_identity` و `crm_runtime` در دیتابیس جاری `crm_state` وجود نداشتند.
- `n8n_migration_test` به‌عنوان یک database جدا روی همان server وجود دارد؛ اما با Credential فعلی که به `crm_state` متصل است، schema/tableهای آن database خوانده نشده‌اند.

### تغییر محدود Workflow تشخیصی

- فقط Workflow تشخیصی و غیرفعال `CRM PostgreSQL Credential Smoke Test` به‌روزرسانی شد.
- تنها نود تغییرکرده: `Verify PostgreSQL Credential`.
- Query به گزارش catalog-only برای database/schema/relation names و candidate migration-ledger names تبدیل شد.
- نسخهٔ جدید: `1bf8ae1f-c4e8-4f7d-be08-0bdafb2c67d1`.
- Read-back نسخه و query موفق بود؛ Workflow همچنان inactive/unpublished و دو نودی باقی ماند.
- نسخهٔ قبلی در History حفظ شده است.
- هیچ تغییر در `bale_crm 2`، Answer Core Pilot، credential values، schema، table، role، row، Qdrant، Sheets یا مسیر ارسال پیام انجام نشد.

## 4. سابقهٔ موجود (نه وضعیت فعلی)

- Execution 4803 در 2026-11-09 برای `Phase 4 — PostgreSQL Atomic Inbox Ledger Setup` موفق بود.
- در همان execution، schema و ledger ساخته/بررسی شده و `ledger_row_count=0` گزارش شده بود.
- این نتیجه فقط وضعیت همان اجرای تاریخی را ثابت می‌کند؛ مقدار صفر را به وضعیت امروز تعمیم نده.
- CIهای PostgreSQL 17 در GitHub، مهاجرت‌های تعریف‌شده را روی دیتابیس‌های موقت تأیید کرده‌اند؛ این شواهد، اجرای همان مهاجرت‌ها در `crm_state` یا `n8n_migration_test` را ثابت نمی‌کند.

## 5. محدودیت دسترسی و اقدام بعدی

- Credential قابل استفادهٔ فعلی فقط `CRM PostgreSQL - Local` است و database آن `crm_state` و role آن `crm_app` با دسترسی superuser است.
- Credential جداگانه‌ای برای `n8n_migration_test` در فهرست Credentialهای قابل دسترس این پروژه دیده نشد.
- بنابراین موجودبودن `n8n_migration_test` تأیید شده، اما محتوای آن، جدول‌ها، migration ledger و اینکه n8n واقعاً به آن مهاجرت کرده یا نه، هنوز **NOT_TESTED / NOT_VERIFIED** است.
- اقدام بعدی کم‌خطر: مالک یک Credential جداگانهٔ read-only برای `n8n_migration_test` در همین n8n project فراهم کند؛ ترجیحاً با role ممیزی غیر-superuser و دسترسی صرفاً به catalog metadata. Secret در چت یا GitHub ارسال نشود.
- پس از در دسترس قرار گرفتن Credential، فقط inventory schema/relation/migration ledger خوانده می‌شود. هیچ import، drop، truncate، DDL، credential mutation یا cutover اجرا نشود.
- اگر منظور از «نسخهٔ دوم» یک n8n installation مستقل است، Funnel فعلی که به localhost:5678 اشاره می‌کند آن instance دوم را منتشر نمی‌کند؛ برای آن، URL/connection مستقل لازم است.

## 6. مرزهای ثابت

- `bale_crm 2` و Answer Core Pilot فعلاً inactive/unpublished باقی بمانند.
- `crm_state` از `n8n_migration_test` جدا بماند؛ این دو database را با هم ادغام یا جایگزین فرض نکن.
- Credential سوپریوزر `crm_app` به Main یا Customer State runtime متصل نشود.
- هیچ اطلاعات واقعی مشتری خوانده یا نوشته نشد و هیچ پیام بیرونی ارسال نشد.
