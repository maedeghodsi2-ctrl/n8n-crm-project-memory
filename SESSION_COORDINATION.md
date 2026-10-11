# Session Continuity Protocol — ادامهٔ پروژه بدون مدیر مرکزی

## T-095 latest continuation checkpoint — 2026-10-11T17:44:13.823Z UTC

- The role-specific projection change is applied and was read back successfully on workflow bale_crm 2 (ID 5JoiNHqrA5YFLnYS), version 21cfd1c6-860d-4ac0-96d6-b5cf755b294d. Only Product Evidence Analyst.parameters.text changed in that operation; the product task projection retains message, requested_domains, and product-only tasks.
- Workflow was confirmed inactive/unpublished (active=false, activeVersionId=null); Response Guard still has no outgoing connection.
- For one controlled mixed-domain regression, TEMP Caller Test Trigger and TEMP Caller Test Input were temporarily enabled and the input set to the same Peugeot 206 battery + oil-change request used in baseline Execution 2321. Live read-back confirmed those temporary settings in workflow version 0d5742f3-e18f-424d-9607-ba18913ae45c; the workflow remained inactive/unpublished.
- Manual execution 2349 started at 2026-10-11T17:42:36.316Z. Status could not be read because n8n MCP calls repeatedly returned connection failures. Attempts to read and restore the temporary test setup also failed. Do not infer execution success/failure; do not launch a duplicate.
- Immediate next action: re-establish n8n read access; inspect the live workflow and execution 2349; restore TEMP Caller Test Trigger and TEMP Caller Test Input to disabled=true, reset TEMP Caller Test Input jsCode to the original service-only value (تعویض روغن موتور برای پژو 206), and read back to confirm. Do not publish/activate, write to CRM/Sheets/Qdrant, or execute another test until restoration and the existing execution status are confirmed.
## اصل کار
- این پروژه به مدیر یا چت مالک نیاز ندارد. چون کاربر چت‌ها را ترتیبی عوض می‌کند، هر چت باید از اطلاعات پایدار همین مخزن شروع کند و بعد از کار، آن را به‌روز کند.
- GitHub حافظهٔ پایدار تصمیم‌ها، تست‌ها و checkpointهاست؛ وضعیت runtime باید در صورت نیاز از n8n خوانده شود.
- CURRENT_STATE.md محل فعلی و نقطهٔ توقف را نشان می‌دهد؛ TEST_INDEX.md شمارهٔ تست و ترتیب پیشرفت را نشان می‌دهد؛ NEXT_ACTION.md کار بعدی را مشخص می‌کند؛ SESSION_LOG.md تاریخچهٔ کامل را نگه می‌دارد.

## شروع کار در هر چت
1. CURRENT_STATE.md را کامل بخوان.
2. TEST_INDEX.md را بخوان و Last Test / Next Test را بررسی کن.
3. NEXT_ACTION.md را بخوان.
4. اگر عملیات یا execution قبلی نیمه‌تمام است، همان را ادامه بده؛ execution موازی برای همان ورودی نساز.
5. برای فهم تغییرات از آزمون قبلی تا فعلی، در SESSION_LOG.md از Execution ID یا Test ID شروع کن و رو به جلو بخوان.
6. هرگاه لازم است، کل SESSION_LOG.md، PROJECT_MASTER.md، RETRIEVAL_BASELINE.md یا فایل‌های مرتبط را بخوان. صرفه‌جویی در context یک پیش‌فرض برای شروع است، نه منع خواندن تاریخچهٔ کامل.
7. اگر ادعای CURRENT_STATE با n8n زنده فرق داشت، اختلاف را پیش از تغییر ثبت کن.

## شماره‌گذاری تست و پیشرفت
- شناسهٔ منطقی تست مانند T-082 را از execution ID واقعی n8n مثل 2215 جدا نگه دار.
- برای هر سناریوی منطقی تازه، شمارهٔ بعدی TEST_INDEX.md را بردار و پیش از اجرای تست در CURRENT_STATE.md ثبت کن.
- اگر همان سناریو retry یا retest شد، همان Test ID را نگه دار و تمام execution IDها و نتیجه‌هایش را زیر همان Test ID ثبت کن. اگر ورودی/فرضیهٔ تازه و مستقل است، Test ID جدید بگیر.
- پس از نتیجه، TEST_INDEX.md را به‌روز کن تا آخرین شماره، آخرین execution، وضعیت نتیجه و شمارهٔ بعدی دقیق باشند.
- تاریخچهٔ قدیمی شمارهٔ منطقی تست‌ها را به‌طور منظم نداشت؛ شماره‌های تاریخی TEST_INDEX از execution IDهای ثبت‌شده بازسازی شده‌اند. از این شماره‌ها برای ادامه استفاده کن، اما آن‌ها را شماره‌گذاری اصلی نشست‌های قدیمی وانمود نکن.

## شروع هر تغییر یا تست
- پیش از تغییر workflow: از نسخهٔ زنده، active state، versionId، نود/اتصال موردنظر یادداشت بگیر و backup محدود و sanitized تهیه کن.
- در CURRENT_STATE.md ثبت کن: task_id، Test ID، status، workflow/node هدف، نسخه، ورودی، انتظار، execution ID و قدم دقیق بعدی.
- بعد از شروع اجرای n8n، execution ID را همان موقع ثبت کن و همان شناسه را تا وضعیت نهایی دنبال کن.
- بعد از نتیجه، ورودی/خروجی مهم، علت، وضعیت PASS/PARTIAL/FAIL/BLOCKED و محدودیت را به انتهای SESSION_LOG.md اضافه کن.
- TEST_INDEX.md، CURRENT_STATE.md و NEXT_ACTION.md را هماهنگ به‌روز کن؛ PROJECT_MASTER.md و RETRIEVAL_BASELINE.md را وقتی یافتهٔ پایدار یا معیار پذیرش عوض شد، به‌روز کن.
- TEMP nodes را disable کن، ورودی پایه را برگردان، live read-back بگیر و هر فایل تغییرکرده را پس از نوشتن دوباره بخوان.

## تاریخچه و بهینه‌سازی زمان
- SESSION_LOG.md append-only است؛ تاریخچه را حذف یا بازنویسی بی‌صدا نکن.
- خواندن کل تاریخچه مجاز و در زمان نیاز ضروری است. برای شروع معمولی، Test Index کمک می‌کند مستقیماً به نقطهٔ مرتبط بروی.
- Project Master خلاصهٔ معماری است و جایگزین SESSION_LOG نیست؛ TEST_INDEX هم خلاصهٔ شمارنده است و جایگزین شواهد کامل نیست.
- ورودی‌های حساس، token، کلید API و payload کامل مشتری را در GitHub ذخیره نکن.
- پیش از update هر فایل SHA فعلی را بخوان؛ اگر conflict پیش آمد، نسخهٔ تازه را بخوان و ادغام کن. هر update را به‌ترتیب انجام بده.

## مالکیت
هیچ مدیر مرکزی، چت دائمی یا lock بیرونی لازم نیست. هر چت که کاربر باز می‌کند مسئول خواندن checkpoint، ادامهٔ اقدام بعدی و ثبت درست نتیجهٔ خودش است.




## Active operation — T-095 Answer System input projection audit (read-back pending)

- Recorded at: 2026-10-11T17:25:17.216Z UTC / 2026-10-11T20:25:17.216+03:00 Europe/Helsinki.
- T-091 source/schema audit and T-092 exact-code Guard refinement are closed within source limits. Product sheet headers contain no SKU/Product_Code/Model_Code; Execution 2346 is the final accepted exact-code response test.
- Baseline T-095 is read-only Execution 2321, status=success, 2026-10-11T16:23:21.353Z–16:25:09.089Z. All six Answer System agents and Response Guard succeeded.
- Baseline live workflow before the attempted projection update: `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`, versionId `629926f7-2822-44bf-8270-9d2f4c8b0730`, 71 nodes, inactive/unpublished, zero production triggers; TEMP caller nodes disabled; Response Guard disconnected.
- Read-only audit report: `backups/bale_crm_2_t095_projection_audit_2026-10-11.json`. Pre-change snapshot: `backups/bale_crm_2_t095_pre_product_evidence_projection_2026-10-11.json`.
- Evidence-backed redundancy: Product Evidence Analyst and Service Evidence Analyst each receive the full request object including task detail for the opposite domain. Planned single change: narrow only Product Evidence Analyst's CURRENT REQUEST projection to the original message, requested_domains and product-domain tasks; keep product status/records/customer priorities/system prompt intact.
- **Mutation outcome is unconfirmed.** The n8n MCP call timed out before returning validation/update/read-back results; later read-only n8n calls failed with connection errors. Do not run a regression or attempt another mutation until live read-back establishes whether the Product Evidence text changed and captures the current versionId.
- Once n8n is reachable: read live main workflow and Product Evidence node. Compare with the pre-change snapshot. If unchanged, validate and apply the one projection update. If already changed, verify the exact text before proceeding. Then run one controlled mixed-domain regression and verify product/service evidence, statuses/coverage, currency, CRM question state and Guard behavior.
- No workflow publish/activation, messages or Google Sheets/Qdrant/CRM writes occurred in this audit. Keep `bale_crm 2` inactive, Response Guard disconnected, and do not alter Product Indexer's inline Gemini key or Qdrant auth/network/TLS.
