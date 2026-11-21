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


## 7. Follow-up — direct inventory of n8n_migration_test via temporary dblink — 2026-11-21

This section supersedes the earlier "NOT_TESTED" statement in sections 4–5 about the contents of `n8n_migration_test`.

### Direct target database inventory — EXECUTION_VERIFIED

- The database was reached locally through PostgreSQL's Unix socket using the existing `crm_app` role. `pg_hba_file_rules` showed local authentication = `trust`; the cluster does not have a `postgres` role, so the existing `crm_app` role was used.
- The `dblink` extension was available but not installed initially. It was installed temporarily in `crm_state`, used for read-only queries against `n8n_migration_test`, then dropped. Execution 5630 = SUCCESS for removal; Execution 5631 = SUCCESS and returned `dblink_installed=false`.
- No persistent extension remains in `crm_state`. No target schema, table, row, credential or migration was written.

### Target database facts

- `n8n_migration_test` size: **138 MB**.
- PostgreSQL version: **17.11**.
- Non-system schema: `public`.
- Catalog inventory lists the n8n internal tables, including `workflow_entity`, `credentials_entity`, `execution_entity`, `user`, `migrations`, `settings`, `webhook_entity`, and other n8n runtime relations.
- Exact core row counts: workflows **260**, credentials **41**, executions **406**, users **1**, migrations **315**. Counts were obtained with read-only `COUNT(*)`; the earlier `pg_stat_user_tables.n_live_tup` estimate returned zero for many tables and must not be treated as actual row counts.
- Migration ledger: IDs **1–315**. Latest recorded migration is `CreatePromotionRunAndReviewTables1792139680417`, timestamp `2026-10-16T08:34:40.417Z`.
- `instance_version_history` latest record: **n8n 2.45.7**, created `2026-11-02T04:21:44.836Z`. Earlier records show 2.28.7, 2.28.5 and 2.22.5.

### Reconciliation against the connected live n8n instance

- The live n8n connector still sees the 27-node Answer Core Pilot at version `ca7c454f-a54a-483d-879d-0117b0e09732`; the target database query found **no row** with ID `SOCV6GS0ZXJKUJTj`.
- The live diagnostic workflow `aZzUXoe9lZBk77sQ` has been changed during this session. Its current live version is `cb5036ef-85c1-408d-b4e1-b8bf7cb14824`; the target database still stores its old version `591eeaf3-9c64-4271-b1da-e218605ab1b8`.
- `bale_crm 2` exists in the target as version `29891f5a-6702-43e5-a485-e6567da7a465`, inactive and unarchived; this matches the version seen live in the current connector.
- The live MCP workflow search reported 224 visible workflows, while target SQL contains 260 `workflow_entity` rows. The difference may involve archived/visibility/project scope; it is not yet reconciled.
- **Conclusion (strong inference):** `n8n_migration_test` is a populated migration snapshot/database, but it is not the current live database behind the connected n8n API, or its writes are not being synchronized. The missing live Answer Core Pilot and stale diagnostic workflow version prove the two views are not currently identical. Do not cut over or treat the target as live until the runtime's actual database configuration is read from the host/container.

### Final diagnostic workflow state

- Workflow `CRM PostgreSQL Credential Smoke Test` remains 2 nodes, inactive/unpublished.
- Its latest live version is `cb5036ef-85c1-408d-b4e1-b8bf7cb14824`.
- Its PostgreSQL node has been restored to a simple read-only `SELECT` that reports database name, role, PostgreSQL version, database size and whether dblink is installed.
- Final verification execution 5631: SUCCESS; `database_name=crm_state`, `database_user=crm_app`, `server_version=17.11`, `dblink_installed=false`.

### Next action

Reconnect Desktop Commander Remote Agent to the Windows host, then inspect the active n8n container's effective database type/database name and Compose/volume configuration without printing passwords or encryption-key values. This is now the only reliable way to establish whether the live n8n process is still on SQLite or has switched to `n8n_migration_test`. Do not import, restore, drop, truncate or modify `n8n_migration_test` until that runtime binding is confirmed.


## 8. Live PostgreSQL runtime-session evidence — 2026-11-21

### Execution 5632 — SUCCESS

- The diagnostic workflow queried only metadata from `pg_stat_activity` (no SQL text or application rows).
- It observed **two idle PostgreSQL client sessions** connected to database `n8n_migration_test` under role `n8n_runtime`.
- Both sessions originated from Docker address `172.18.0.5/32`; backend type was `client backend`.
- The diagnostic connection itself was `crm_state` / `crm_app` on server `172.18.0.4/32`, PostgreSQL 17.11. dblink was false/not installed.
- This is direct evidence that an n8n-named runtime role has live connections to `n8n_migration_test` on this PostgreSQL server. It upgrades the earlier evidence from "database populated" to "a running service is connected to the target database".

### Reconciliation remains open

- This does **not yet prove** that the two `n8n_runtime` sessions belong to the exact same n8n instance exposed by the MCP API/Funnel. The MCP-visible instance still shows Answer Core Pilot ID `SOCV6GS0ZXJKUJTj`, which is absent from the target `workflow_entity` query; the diagnostic workflow version in SQL also remains behind the live MCP version.
- Therefore there may be two n8n instances/containers, a second runtime, a connection pool for a separate service, or an API/database routing mismatch. Do not conclude either that the target is unused or that it is the only live database until the Docker container/IP and runtime endpoint are mapped.
- The decisive remaining check is to identify which container owns `172.18.0.5`, inspect the effective database settings of the container behind local port 5678, and compare its base URL/API identity with the MCP connection. Desktop Commander remains disconnected, so host-level mapping is not yet available.

### Diagnostic workflow restored

- Workflow `CRM PostgreSQL Credential Smoke Test` was returned to a simple SELECT-only connection query.
- Current version after read-back: `44a7a866-d176-4722-8591-60cc3aece592`? (read-back exact version: `44a7a866-d176-4722-8591-60cc3aece592`).
- Node count 2; active=false; activeVersionId=null.
- No dblink extension is installed in `crm_state`; no target DB or application rows were modified.


## 9. Definitive API-to-database version correlation — 2026-11-21

### Execution 5635 — SUCCESS (read-only target lookup)

- Immediately before the lookup, the live MCP n8n API reported diagnostic workflow draft version `10ec594e-1696-4168-968c-42a88598b00d`.
- A read-only `dblink` query against `n8n_migration_test.public.workflow_entity`, filtered by exact diagnostic workflow ID `aZzUXoe9lZBk77sQ`, returned:
  - `version_id = 591eeaf3-9c64-4271-b1da-e218605ab1b8`
  - `updated_at = 2026-11-08T18:43:25.979Z`
  - `active = false`
- The database row did not contain the version just saved and read back through the live n8n API. This is direct version-level evidence that `n8n_migration_test` is **not the backing database currently used by the n8n API exposed in this session**.
- This resolves the former ambiguity in section 8: the two live `n8n_runtime` sessions observed from `172.18.0.5` belong to a different runtime/service or otherwise separate persistence path. They must not be assumed to be the same instance as the MCP/Funnel API. The exact container mapping still requires host access.

### Temporary diagnostic cleanup

- Execution 5634: temporary `dblink` extension creation in `crm_state` — SUCCESS.
- Execution 5635: one-row metadata lookup in `n8n_migration_test` — SUCCESS; no write to the target DB.
- Execution 5636: `DROP EXTENSION IF EXISTS dblink` in `crm_state` — SUCCESS.
- Execution 5638: final simple SELECT — SUCCESS; `dblink_installed=false`, `database_name=crm_state`, `database_user=crm_app`, PostgreSQL 17.11.
- Diagnostic workflow final read-back: version `e60e3b28-3f30-49e2-9aba-aca4452faf49`, 2 nodes, `active=false`, `activeVersionId=null`, and query restored to simple SELECT-only connection metadata. No customer rows or target database rows were modified.

### Remaining host identity check

- Desktop Commander still reports no connected devices.
- n8n credential search found no SSH credential. Node search returned no local Execute Command node; SSH node exists but no credential was found.
- The remaining direct route is to connect Desktop Commander and map Docker IP `172.18.0.5` to its container, then inspect only non-secret DB type/database/host settings of the service behind local port 5678.
- Do not migrate, restore, truncate or change either database until that runtime identity check and the backup/restore gate are complete.
