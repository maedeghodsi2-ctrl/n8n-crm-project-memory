# اقدام بعدی واحد

- تاریخ checkpoint: 2026-10-11
- آخرین آزمون بسته‌شده: **T-084 / n8n Execution 2231 — PASS**.
- شمارهٔ بعدی برای یک سناریوی مستقل: **T-085**؛ retry همان سناریو شمارهٔ قبلی را نگه می‌دارد.
- Workflow فعلی: `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`, versionId `3283a019-01b6-4264-b67a-12f5823058ed`, 50 nodes، inactive/unpublished.
- قرارداد تجمیع: `RETRIEVAL_OUTPUT_CONTRACT.md`; نسخهٔ پایه و محدودیت‌ها: `RETRIEVAL_BASELINE.md`.
- Backup پس از aggregation: `backups/bale_crm_2_retrieval_aggregation_v1_2026-10-11.json`.
- TEMP Caller Test nodes غیرفعال و ورودی restore شده‌اند؛ Product Lookup child ID restore شده است.

## اقدام بعدی

**با کاربر دربارهٔ طراحی سیستم پاسخ‌گویی نهایی حرف بزن؛ تا وقتی طرح توافق نشده هیچ Answer Agent یا مسیر ارسال Bale نساز و workflow را publish نکن.**

در گفت‌وگو باید تصمیم بگیریم پاسخ‌ساز دقیقاً چه ورودی‌هایی از قرارداد می‌گیرد، با نتیجهٔ خالی یا خطای بازیابی چه برخوردی می‌کند، کدام داده‌ها را مجاز است بیان کند، و پاسخ چنددامنه‌ای را چطور سازمان‌دهی کند. این مرحله هنوز طراحی است، نه پیاده‌سازی.

## نتیجهٔ تثبیت‌شده

- تجمیع product/service در Execution 2223 PASS: دو دامنه با status=success، شمار خام و نهایی درست و بدون issue.
- نتیجهٔ خالی در Execution 2228 PASS: domain=empty، count=0، بدون خطا.
- خطای کنترل‌شده در Execution 2231 PASS: خطا از lookup به aggregator رسید، بدون توقف اجرای اصلی و با status=failed / issue صریح.
- Execution 2218 ایراد double-count در diagnostics را آشکار کرد؛ اصلاح شد و rerun آن 2223 است.
- هیچ Answer Agent، response aggregation، outbound Bale path یا انتشار انجام نشده است.

## موارد خارج از محدودهٔ این مرحله

- CRM-assisted با تاریخچهٔ واقعی هنوز deferred است.
- `technical_specs` هنوز خارج از محدودهٔ فعال است.
- Semantic-only results هنوز noise دارند؛ فیلتر exact حفظ شود.
- عمومی‌بودن برای هر business/domain جدید end-to-end اثبات نشده است.
