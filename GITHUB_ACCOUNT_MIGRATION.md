# GitHub account migration

- Effective date: 2026-11-07
- Canonical account: `maedeghodsi2-ctrl`
- Canonical repository: [`maedeghodsi2-ctrl/n8n-crm-project-memory`](https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory)
- Source account: `emh7snew-boop`
- Source repository: [`emh7snew-boop/8n-parallel-workflow-project`](https://github.com/emh7snew-boop/8n-parallel-workflow-project)
- Source branch: `main`
- Source commit: `73ff44fd3243e86900c63e5a74d708dad6517379`
- Source tracked files: 4 (all copied byte-for-byte under `archive/emh7snew/8n-parallel-workflow-project/`)
- Source repository remains private and intact. A single final README redirect notice was committed to point agents to the canonical destination; no archive flag, branch protection, permission or access setting was changed. After that redirect commit, the source is treated as read-only.

All future agents must use the canonical destination repository only. The source copy is an archival snapshot; do not continue writing to the source account. The tracked-file snapshot is complemented by a metadata archive of 113 commits, the one main branch, and both open Issues (including comments). This is not a Git object-database mirror; repository settings, Actions secrets, and external services are not cloned.

Current n8n workflow graphs and accessible Data Table rows are stored separately under `workflow-backups/2026-11-07/` and `account-backups/2026-11-07/`.


## Phase 1 workflow bundle
- File: `workflow-backups/2026-11-07/phase-1-workflows.json`
- 7 workflows / 94 nodes; includes the current `bale_crm 2`, historical `bale_crm`, its three direct lookup dependencies, and two explicitly named Phase 1 synthetic harnesses.
- Exact read-back verification passed.

## Phase 4 and SMS.ir workflow bundles
- File 1: `workflow-backups/2026-11-07/phase-4-workflows-part-1.json` — 11 workflows / 539 nodes.
- File 2: `workflow-backups/2026-11-07/phase-4-workflows-part-2.json` — 11 workflows / 114 nodes.
- Total: 22 workflows / 653 nodes.
- The large part-1 JSON was read back by blob SHA and parsed successfully; part 2 was also read back and compared byte-for-byte.
- All 29 selected Phase 1/Phase 4/SMS.ir workflows were inactive at export time; none was executed, activated, or modified.
- Workflow definitions include nodes and connections; credential secret values were not exported (IDs/names remain as references). No credential secrets were found requiring redaction.

## What was not migrated
n8n credential secret values, execution histories and payloads, Google Sheets workbook contents, Qdrant collections/vectors, provider account secrets, Docker/host volumes, Redis/PostgreSQL state, binary storage, repository settings, GitHub Actions secrets, and the Git commit object database are not included. Commit metadata and issue text/comments were exported separately; this does not recreate the original Git history objects.


## تکمیل بکاپ live ورک‌فلوها و Data Tables — 2026-11-07

مهاجرت اولیهٔ فایل‌های مخزن GitHub قبلاً انجام شده بود. در این مرحله، snapshotهای زندهٔ n8n و Data Tableها نیز به همان مقصد خصوصی اضافه شدند.

### وضعیت نهایی snapshot
- مقصد واحد: `maedeghodsi2-ctrl/n8n-crm-project-memory` (Private).
- پروژهٔ n8n خوانده‌شده: `tMufGxwGrR88hvA4`.
- Phase 1: 9 workflow / 116 node؛ فایل جدید `workflow-backups/2026-11-07/phase-1-workflows-live-complete.json`.
- Phase 4: 22 workflow / 653 nodes:
  - Core: 3 workflows / 502 nodes؛ Main = 468 nodes، Recovery Worker = 28، Inspector = 6.
  - Support part 1: 10 workflows / 101 nodes.
  - Support part 2: 9 workflows / 50 nodes.
- مجموع: 31 workflows / 769 nodes.
- تمام 31 گراف با `get_workflow_details(detailLevel=full)` خوانده شدند؛ هیچ read failure نداشتیم.
- از ورک‌فلوهای Phase 1، تنها `Product Indexer` در زمان snapshot فعال بود (13 nodes). Main `bale_crm 2` غیرفعال بود.
- Main فاز 4 و Recovery Worker و Inspector همگی غیرفعال بودند.
- هیچ وضعیت active/published یا هیچ نود/connection در n8n تغییر نکرد.

### Data Tables
- 8 جدول و schema آن‌ها ذخیره شد.
- 7 جدول عملیاتی/تحلیلی خالی بودند؛ مجموع ردیف آن‌ها صفر.
- `Workflow_Backups_2026_10_09` شامل 704 ردیف بود؛ تمام ردیف‌ها در 8 صفحه به مخزن منتقل شدند.
- Read-back همهٔ صفحات: 704 ردیف، 704 شناسه یکتا، بازهٔ پیوستهٔ 1 تا 704، بدون ردیف تکراری یا جاافتاده.
- مسیر فایل‌ها: `account-backups/2026-11-07/data-tables/workflow-backups-rows-01.json` تا `workflow-backups-rows-08.json`.

### Credentials و محرمانگی
- فهرست metadata برای 39 credential ثبت شد.
- مقادیر secret/API key/password/refresh token/private key صادر یا در Git ثبت نشدند.
- گراف‌ها شامل ارجاع‌های شناسه/نام Credential هستند؛ برای مهاجرت به n8n دیگر باید Credentialها جداگانه و امن دوباره ایجاد/متصل شوند.

### محدودیت دامنهٔ بکاپ
این خروجی، snapshot کامل گراف‌های انتخاب‌شدهٔ Phase 1/4 و Data Tableهای قابل‌دسترسی است؛ byte-for-byte backup از Docker/n8n host نیست. execution history و payloadهای اجرا، environment/encryption secrets، Google Sheets و Google Drive محتوا، Qdrant collections/vectors، PostgreSQL/Docker volumes، Redis و binary data در این بکاپ نیستند. برای آن منابع، باید بکاپ جداگانهٔ کنترل‌شده گرفته شود.

### دستور برای تمام ایجنت‌ها
از این تاریخ به بعد فقط از `maedeghodsi2-ctrl/n8n-crm-project-memory` بخوانید و در آن بنویسید. مخزن `emh7snew-boop/8n-parallel-workflow-project` فقط آرشیو است. اگر حساب canonical در اتصال GitHub موجود نیست، writeها را متوقف کنید و از مالک بخواهید آن را reconnect کند؛ به حساب قبلی برنگردید. جزئیات قابل کپی برای ایجنت بعدی در `AGENT_HANDOFF_CANONICAL_GITHUB_2026-11-07.md` است.
