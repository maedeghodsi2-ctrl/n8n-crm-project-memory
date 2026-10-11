# CURRENT STATE — n8n CRM

> نقطهٔ ادامهٔ مشترک برای هر چت. از این فایل و TEST_INDEX شروع کن؛ تاریخچهٔ کامل در صورت نیاز همیشه قابل خواندن است.

- Last update: 2026-10-11T06:14:36.275Z (2026-10-11T09:14:36+03:00 Europe/Helsinki)
- Canonical repo: https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory
- Phase: **Retrieval Baseline + deterministic aggregation v1.0.0 tested**. قدم بعدی طراحی سیستم پاسخ‌گویی با کاربر است؛ Answer System هنوز ساخته نشده.
- Last completed test: **T-084 / n8n Execution 2231** — controlled lookup-error handling, PASS.
- Next new logical test: **T-085**. Retest همان سناریو باید Test ID قبلی را نگه دارد.
- Workflow: `bale_crm 2` / ID=`5JoiNHqrA5YFLnYS` / versionId=`3283a019-01b6-4264-b67a-12f5823058ed` / 50 nodes / active=false / activeVersionId=null.
- Retrieval contract: `RETRIEVAL_OUTPUT_CONTRACT.md`, `contract_version="retrieval-aggregation/1.0.0"`; `Knowledge Builder` خروجی یکتا و ساخت‌یافته می‌دهد.
- Final sanitized snapshot after aggregation: `backups/bale_crm_2_retrieval_aggregation_v1_2026-10-11.json`. Pre-change snapshot: `backups/bale_crm_2_pre_aggregation_2026-10-11.json`.
- Final cleanup read-back: TEMP Caller Test Trigger/Input هر دو `disabled=true`؛ ورودی TEMP به «تعویض روغن موتور برای پژو 206» برگشته؛ workflow ID زیرشاخهٔ Product Lookup به `=Sos2bwKzNFh1Bnoq` restore شده.
- Current operation: none running. Workflow inactive/unpublished and has no production trigger.
- Next action pointer: `NEXT_ACTION.md`. Test progression: `TEST_INDEX.md`. Full history: `SESSION_LOG.md`; stable project design: `PROJECT_MASTER.md`; criteria matrix: `RETRIEVAL_BASELINE.md`.

## آخرین تست‌های بسته‌شده

- **T-082 / Execution 2223 — PASS:** تجمیع هم‌زمان product و service؛ Product_ID 1004/1005 و Service_ID 2001/2002؛ هر دو status=success، `retrieval.status=complete` و `required_retrieval_complete=true`. شمارش خام پس از اصلاح mirror double-count درست است (۲ برای هر دامنه).
- **T-082 / Execution 2218 — initial run:** منطق آرایه‌ها و وضعیت درست بود اما مقدار `raw_result_count` در اثر دریافت دوبارهٔ همان آیتم از Merge دوبرابر شده بود؛ اصلاح شد و Execution 2223 به‌عنوان rerun پذیرفته شد.
- **T-083 / Execution 2228 — PASS:** فیلتر دقیق برند ساختگی، صفر نتیجهٔ معتبر؛ product status=empty، count=0، بدون issue.
- **T-084 / Execution 2231 — PASS:** خطای کنترل‌شدهٔ «Workflow does not exist» در Product Lookup به‌جای متوقف‌کردن workflow به aggregator رسید؛ product status=error، کلی status=failed، `required_retrieval_complete=false` و issue از نوع `lookup_error`. Workflow execution خودش success بود تا diagnostics قابل خواندن بماند. شناسهٔ زیرworkflow بلافاصله restore شد.
- **T-081 / Execution 2215 — PASS:** direct Product Query Builder regression؛ Product_ID 1004 رتبهٔ اول.

## قرارداد تجمیع و رفتار

- یک خروجی با envelope پایدار `request`, `business`, `customer`, `retrieval`, `knowledge` ساخته می‌شود.
- آرایه‌های داده فقط در `knowledge.<domain>` هستند؛ `retrieval.domains.<domain>` فقط وضعیت، task/search metadata، شمارنده و خطا را نگه می‌دارد.
- وضعیت domain می‌تواند `not_requested`, `success`, `empty`, `error`, `missing_result`, `partial`, یا `unexpected_result` باشد؛ empty با error/missing یکی نیست.
- شش Execute Workflow lookup call برای ادامه‌دادن روی error و خروجی‌دادن هنگام نبود item پیکربندی شده‌اند. مسیر خطا به‌صورت کنترل‌شده روی Product Lookup واقعاً تست شده؛ پنج call دیگر جداگانه با خطای تزریقی تست نشده‌اند.
- رکوردهای تکراری از payload نهایی حذف می‌شوند؛ شمارش raw از تکرار همان execution item که صرفاً از Merge دوباره دیده می‌شود دوباره افزایش نمی‌یابد.
- Relation filter از business config می‌آید؛ اگر match پیکربندی‌شده پیدا نشود، safeguard قدیمی نتایج خدمات را یک‌باره حذف نمی‌کند.

## سلامت پایه و محدودیت‌ها

- Product coverage: PASS برای IDs 1001–1020 در snapshot خوانده‌شده.
- Service source/Qdrant parity: PASS برای IDs 2001–2050 در snapshot Execution 2101/2102.
- Semantic ranking روی smoke set: PASS برای رتبهٔ هدف در queryهای آزموده‌شده؛ specificity بدون فیلتر PARTIAL.
- Relation rules: PASS روی سه مثال؛ generic support برای domainهای آینده اثبات نشده.
- Product follow-up + direct query: PASS برای نمونه‌های ثبت‌شده، نه تمام follow-upها.
- Token savings فقط با character-count proxy سنجیده شده، نه token count دقیق.
- CRM-assisted با تاریخچهٔ واقعی مشتری DEFERRED؛ `technical_specs` خارج از محدودهٔ فعال است.
- هشدار غیرمسدودکنندهٔ disconnected `Edit Fields` همچنان وجود دارد؛ در این مرحله تغییر نکرد.



## In-progress checkpoint — Answer System design draft
- Task: define the first bounded goals and architecture for the future Multi-Agent Answer System from existing conversation decisions and the tested retrieval contract.
- Phase: design/documentation only; no n8n workflow, Google Sheets, Qdrant, CRM data, or outbound channel changes are allowed in this step.
- Source of truth: `RETRIEVAL_OUTPUT_CONTRACT.md` v1.0.0, `RETRIEVAL_BASELINE.md`, prior conversation requirements, and user's current instructions.
- Required constraints: use the existing single normalized Knowledge Builder envelope; keep Qdrant's known semantic-only limitations within accepted scope and defer structured SQL improvements; keep realistic CRM history testing deferred until CRM data is ready; exclude `technical_specs` from the active phase.
- Token/context rule: give each AI node the smallest sufficient task-specific projection; preserve context that materially improves resolution (especially short follow-ups, historical references, relevant rules/preferences); do not equate fewer characters with proven token savings.
- Current substep: persist the draft goals/architecture in `ANSWER_SYSTEM_DESIGN.md`, then update project state and read back each changed file.
- Resume marker: if interrupted before the next write, continue from this checkpoint; do not re-audit retrieval or rebuild its aggregator.

## Guardrails

- Workflow غیرفعال و منتشرنشده بماند تا سیستم پاسخ‌گویی با کاربر طراحی شود.
- فعلاً Answer Agent، aggregation متن پاسخ، مسیر ارسال Bale یا workflow جدید نساز.
- هیچ ارسال واقعی یا write به Google Sheets/Qdrant در تست‌های aggregation انجام نشد.
