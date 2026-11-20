## MANDATORY CONVERSATION PROTOCOL — applies to every project chat

Before continuing project work, read [CHAT_RESPONSE_STATUS_PROTOCOL.md](CHAT_RESPONSE_STATUS_PROTOCOL.md). Every assistant response in every project chat must end with exactly one of these tags on the final line: `[STATUS: CONTINUE]`, `[STATUS: USER_DECISION]`, or `[STATUS: GEMINI_TASK]`. Their exact meanings, selection rules and new-chat handoff requirements are defined in the protocol file. This is an explicit owner instruction, not optional formatting.

---

## Phase 4 technical update — PUBLIC knowledge and lifecycle integration candidate (2026-11-08)

This section records a specific, user-requested Phase 4 continuation. It does not change any newer global active-scope override recorded in NEXT_ACTION.md / CURRENT_STATE.md.

- Main Business Knowledge Indexer pZ2ToSqNSi4F1yNW (11 nodes, inactive) now embeds only the PUBLIC fields Public_Business_Name and Business_Category; INTERNAL Brand_Tone and Approved_Facts_JSON are excluded before Gemini. Internal-only input fails closed (4608, 4618).
- Retrieval subworkflow 83sE08vRyxU28A8n (5 nodes, inactive) requires exact Business_ID + Embedding_Profile + Privacy_Class=PUBLIC. The collection has four keyword indexes and final verifier 4644 PASS, points_count=0.
- Lifecycle integration candidate 1FjYFBA7k0IZAZ0Y (6 nodes, inactive) uses event_type-only query construction, requires verified source and Business Config identity match, preserves original event for internal downstream processing, and attaches only PUBLIC retrieved knowledge. Final candidate positive test 4641; negative event gate 4629; Business Config tenant mismatch 4634.
- 468-node lifecycle parent 4WbjLyw6AWo229Ym remains unchanged/inactive. No real SMS or customer data was used. The owner has deferred Webhook authentication key creation until productization.
- Business_Profile still has zero real records and Crosswalk Read_Allowed flags remain false; no real initial load is approved.
- Detailed report: [PHASE4_LIFECYCLE_KNOWLEDGE_PRIVACY_INTEGRATION_2026-11-08.md](PHASE4_LIFECYCLE_KNOWLEDGE_PRIVACY_INTEGRATION_2026-11-08.md).

---

## Latest Phase 4 state — retrieval profile compatibility hardened (2026-11-08)

- Main indexer pZ2ToSqNSi4F1yNW: 11-node inactive draft 86fce92a-8601-4d41-a770-99d6b72568cd, document embeddings use gemini-embedding-001:RETRIEVAL_DOCUMENT:3072:v1, sequential content-hash dedupe remains.
- Internal retrieval subworkflow 83sE08vRyxU28A8n: version 89ba48b8-d9a6-4219-ab60-7431801b6639, inactive, 5 nodes. Query embeddings use RETRIEVAL_QUERY; Qdrant filters on exact Business_ID and exact document Embedding_Profile; post-result guard checks model/task/dimensions/profile again.
- A/B retest after the compatibility filter passed: 4578/4579 A-only, 4580/4581 B-only. Synthetic test records 4576/4577 were deleted 4582/4583; final verifier 4584 PASS, primary collection healthy/empty.
- Retrieval module is not yet connected to lifecycle parent 4WbjLyw6AWo229Ym; do not patch parent until privacy-approved query-construction contract and isolated integration candidate pass.
- Test harness N127GsCNriyXDYkJ, inactive, version deeba405-e9f3-4ba3-8e82-710eabaef225, restored to unknown synthetic tenant.
- Business_Profile and Pilot_Business_Config have 0 real rows; all 148 Crosswalk Read_Allowed/Write_Allowed flags false; INTERNAL fields lack external Gemini authorization.
- Owner defers Header Auth key until productization; don't request now. Main remains inactive; unauthenticated webhook is not a release security pass.
- No customers, purchases, SMS, Phase 1, Product Indexer, Products or Services collections modified.

Full report: [PHASE4_BUSINESS_KNOWLEDGE_RETRIEVAL_2026-11-08.md](PHASE4_BUSINESS_KNOWLEDGE_RETRIEVAL_2026-11-08.md).

---

## Latest Phase 4 state — tenant-scoped Business Knowledge retrieval tested (2026-11-08)

- Main indexer `pZ2ToSqNSi4F1yNW`: 11-node draft `86fce92a-8601-4d41-a770-99d6b72568cd`, inactive/unpublished; uses `RETRIEVAL_DOCUMENT` 3072 profile and content-hash dedupe.
- Internal read-only retrieval module: `83sE08vRyxU28A8n`, 5 nodes, inactive, in Eren work; uses `RETRIEVAL_QUERY` 3072 and mandatory exact `metadata.Business_ID` Qdrant filter plus a post-result tenant equality guard.
- Test harness: `N127GsCNriyXDYkJ`, 3 nodes, inactive.
- A/B tenant isolation: A returned only A (4565/4566); B returned only B (4567/4568). Unknown tenant returned empty (4569/4570). Missing Business_ID rejected before embedding/search (4571/4572).
- Synthetic A/B points inserted for retrieval and exact-deleted (4563/4564, 4573/4574); final read-only verifier 4575 PASS, points_count=0.
- Retrieval module is not yet integrated with the 468-node lifecycle parent `4WbjLyw6AWo229Ym`; no parent changed.
- Business_Profile/Pilot_Business_Config have zero actual rows; all 148 Crosswalk Read_Allowed/Write_Allowed flags false; INTERNAL fields lack external Gemini approval. No real indexing.
- Owner defers Header Auth key to productization; do not request it now. Main indexer remains inactive; unauthenticated Webhook not approved for public/live data.
- No customer data, messages, Phase 1, Product Indexer, Products or Services collections modified.

Full evidence: [PHASE4_BUSINESS_KNOWLEDGE_RETRIEVAL_2026-11-08.md](PHASE4_BUSINESS_KNOWLEDGE_RETRIEVAL_2026-11-08.md).

---

## Latest Phase 4 state — content-hash dedupe integrated and regression-tested (2026-11-08)

- Main indexer `pZ2ToSqNSi4F1yNW`: 11-node draft `f77c808b-604c-4b41-afa4-f4873508e172`, inactive/unpublished.
- New upsert path checks the exact existing Qdrant point Content_Hash before Gemini. Same hash skips embedding; changed/new hash calls Gemini then upserts the same deterministic point ID. Delete branch remains separate.
- Candidate 4/4 accepted: 4547, 4549, 4550, 4551; temporary collection cleanup 4552.
- Main-path regression accepted: V1 upsert 4554, replay skip 4555, V2 update 4556, exact delete 4557; final verifier 4558 PASS with main collection points_count=0.
- Qdrant `phase4_business_knowledge`: healthy, 3072/Cosine, Business_ID and Document_ID keyword indexes, zero points. Candidate temporary collection absent.
- This dedupe mechanism is sequential GET→IF→Gemini→PUT, not an atomic distributed lock. Do not claim concurrent independent deliveries can never both embed.
- Owner decision: Header Auth key is deferred until productization; do not request or schedule now. Main stays inactive; unauthenticated webhook is a known temporary limitation, not release security.
- Business_Profile 0 actual rows; Pilot_Business_Config 0 rows; all 148 Schema_Crosswalk Read_Allowed/Write_Allowed flags false. No real initial load until data-source permissions and INTERNAL-field approval/public-only scope are resolved.
- No customer/purchase data, SMS, Phase 1, Product Indexer, Products or Services collections modified.

Full evidence: [PHASE4_CONTENT_HASH_DEDUPE_CANDIDATE_2026-11-08.md](PHASE4_CONTENT_HASH_DEDUPE_CANDIDATE_2026-11-08.md).

---

## Latest Phase 4 source/permission gate — 2026-11-08

- Execution 4530: 276 Data Dictionary rows, 148 Schema_Crosswalk rows; all 148 have Read_Allowed=False and Write_Allowed=False (110 OPEN, 38 MAPPED). MAPPED is not permission.
- Nine mappings target Business_Profile; none is authorized for reading. Do not use Business_Config_Master or legacy Business Profile source as a substitute.
- Data Dictionary: name/category PUBLIC; Brand_Tone/Approved_Facts_JSON INTERNAL. Explicit Index_Allowed is absent; owner approval needed before real INTERNAL fields reach Gemini.
- Main synthetic Webhook/Gemini/Qdrant upsert/delete tests 4518/4521/4522/4523/4524 passed, but were manual trigger injections, not external authenticated HTTP.
- Business_Profile and Pilot_Business_Config remain empty. Main Webhook still authentication=none; dedicated Header Auth credential/Apps Script install remain owner gates.
- [Crosswalk permission audit](PHASE4_SCHEMA_CROSSWALK_READ_PERMISSION_AUDIT_2026-11-08.md)
- [Latest Phase 4 checkpoint](PHASE4_BUSINESS_KNOWLEDGE_INDEXER_CHECKPOINT_2026-11-08.md)

---

## Latest Phase 4 continuation — 2026-11-08

- Main-path synthetic upsert/embedding/Qdrant/read-back/delete/empty-state passed: executions 4518, 4521, 4522, 4523, 4524. This is manual n8n trigger-input evidence, not external HTTP Header Auth proof.
- Corrected source audit 4529 confirms Business_Profile=0 and Pilot_Business_Config=0 actual data rows (empty Sheets placeholders no longer count).
- Data Dictionary: name/category PUBLIC; brand tone/approved facts INTERNAL; explicit Index_Allowed permission is absent. Do not send real INTERNAL fields to Gemini until owner approval or the index allowlist is narrowed.
- Apps Script source now serializes concurrent edit triggers with LockService and retries transient webhook errors up to three attempts; source is not yet installed in live Apps Script.
- Main Webhook still authentication=none. Owner must create the dedicated Phase4 Header Auth credential and Script Property; do not reuse SMS.ir credential and do not install the trigger yet.
- [Latest authoritative Phase 4 checkpoint](PHASE4_BUSINESS_KNOWLEDGE_INDEXER_CHECKPOINT_2026-11-08.md)
- [Webhook setup](PHASE4_BUSINESS_PROFILE_WEBHOOK_SETUP_2026-11-08.md)
- [Apps Script source](PHASE4_BUSINESS_PROFILE_SHEETS_SYNC.gs)
- [Main and diagnostic workflow snapshots — 5 workflows / 42 nodes](workflow-backups/2026-11-08/phase4-main-source-auth-and-readiness-backup.json)

---

## Current Phase 4 status — 2026-11-08

- Main Business Knowledge Indexer `pZ2ToSqNSi4F1yNW` remains **inactive** and uses the Gemini Account 1 credential verified by live 3072-dim embeddings.
- Main-path synthetic Upsert → exact Qdrant read-back → main-path exact Delete → zero-point audit passed (executions 4518, 4521, 4522, 4523, 4524).
- The dedicated `phase4_business_knowledge` collection is healthy and empty; no customer, purchase, SMS, Product or Service data was indexed.
- Remaining release blocker: install a separate Header Auth credential and authenticated Google Sheets edit-trigger sender. Do not reuse the SMS.ir credential and do not activate the main workflow yet.
- Owner setup instructions: [PHASE4_BUSINESS_PROFILE_WEBHOOK_SETUP_2026-11-08.md](PHASE4_BUSINESS_PROFILE_WEBHOOK_SETUP_2026-11-08.md).
- Prepared source: [PHASE4_BUSINESS_PROFILE_SHEETS_SYNC.gs](PHASE4_BUSINESS_PROFILE_SHEETS_SYNC.gs).
- Detailed execution evidence: [PHASE4_BUSINESS_KNOWLEDGE_INDEXER_CHECKPOINT_2026-11-08.md](PHASE4_BUSINESS_KNOWLEDGE_INDEXER_CHECKPOINT_2026-11-08.md).
- Next steps: [NEXT_ACTION.md](NEXT_ACTION.md).

---

## Latest authoritative Phase 4 checkpoint — 2026-11-08

Main workflow pZ2ToSqNSi4F1yNW remains inactive/unpublished, 8 nodes, version 43162bdd-5dd5-438f-ace7-4feb52c78d41. Its current Gemini credential is Google Gemini(PaLM) Api account, ID N6TCXEMwftLEQiU2.

Execution 4506 proved that this current credential reaches gemini-embedding-001 and returns a finite 3072-dimensional embedding in about 1.03 seconds.

Credential 2, Google Gemini(PaLM) Api account 2 (CJxqK8Kdslncck9A), was retested in execution 4510 and returns SERVICE_DISABLED for Google Cloud project 118658555246. This is optional repair if the second credential is retained as backup; it is not a VPN problem and does not block the currently configured Main credential.

Phase 4 normalizer + ingress trust contract execution 4511: 16/16 PASS_CANDIDATE. It confirms the four-field allowlist, stable point identity, content hash changes, safe delete routing, source-tab checks and fail-closed data checks. It also reproduces the live security gap: webhook authentication is none and the current normalizer accepts a body-supplied Business_ID. The intended server-bound tenant policy separately rejects missing authentication and Business_ID spoofing, but it is not installed in Main.

Phase 4 exact Main normalizer + real Gemini + Qdrant V1/V2/delete candidate execution 4514: 12/12 PASS_CANDIDATE. Two real finite 3072-dimensional embeddings; stable point ID across V1/V2; new content hash persisted; exact read-back; delete uses same point ID; delete read-back returns zero. All writes used only a temporary synthetic collection.

Execution 4515 verified the leftover failed-attempt collection had zero points; execution 4516 deleted that exact empty collection. Final GET-only Qdrant audit 4517 confirms Qdrant 1.18.2, products=20, services=50 and only the original Phase 4 collections remain.

Real release blockers are now source content and ingress security: Business_Profile has 0 data rows, Pilot_Business_Config has 0 rows, and the live webhook has authentication none. The production phase4_business_knowledge collection remains empty (last accepted empty-state audit 4499).

Keep Phase 4 Main inactive. Next steps: obtain genuine owner-approved Business_Profile content; implement authenticated header/HMAC source-to-webhook binding with server-trusted Business_ID; verify the Google Sheets on-edit sender; then run real initial load and update/delete read-back. Do not use customer or purchase rows as substitute knowledge.

Reports: PHASE4_REAL_GEMINI_QDRANT_CANDIDATE_2026-11-08.md and PHASE4_GEMINI_CREDENTIAL_2_SMOKE_TEST_2026-11-08.md.
Workflow bundle: workflow-backups/2026-11-08/phase4-gemini-qdrant-normalizer-candidates.json (6 workflows / 40 nodes).

---

## Latest project checkpoint — 2026-11-08 (Product + Service)

- Product actual Gemini→Qdrant candidate 4491: 10/10 PASS_CANDIDATE; 21 embeddings; exact filter matrix 5/5; upsert replay idempotent; tenant-scoped delete passed.
- Service actual Gemini→Qdrant candidate 4504: 10/10 PASS_CANDIDATE; 51 embeddings; explicit Specification exact matrix 5/5; replay idempotent; tenant-scoped delete passed.
- Post-test GET audit 4505 confirms existing products=20/services=50 unchanged; both original payload schemas still lack Business_ID. Phase 4 collections were untouched.
- T-491 PARTIAL / RELEASE OPEN; T-492 PARTIAL CANDIDATE / RELEASE FAIL.
- Groq smoke 4497/4498: 8/8 tested credentials return Organization has been restricted; remaining 12 spare keys untested. See [Groq restriction report](GROQ_CREDENTIAL_ORGANIZATION_RESTRICTION_SMOKE_TEST_2026-11-08.md).
- [Product candidate report](T491_T492_PRODUCT_INDEX_PROJECTION_CANDIDATE_RESULTS_2026-11-07.md)
- [Service candidate report](T492_SERVICE_INDEXER_GEMINI_QDRANT_CANDIDATE_2026-11-08.md)
- [Additional Service workflow backup — 2 workflows / 27 nodes](workflow-backups/2026-11-08/t491-t492-service-gemini-qdrant-candidate.json)

---

## Latest project checkpoint — 2026-11-08
- Actual Gemini→Qdrant Product candidate Execution 4491: 10/10 PASS_CANDIDATE; 21 actual 3072-dim embeddings; exact filter 5/5; upsert replay idempotent; tenant-scoped delete passed; temporary collection cleaned.
- Post-run Qdrant audit 4502 confirms original products=20/services=50 and no production payload indexes were changed. Phase 4 collections were untouched.
- Groq smoke tests 4497/4498: 8/8 tested credentials (six role + grok n1/n2) returned Organization has been restricted; remaining n3–n14 untested. See [Groq report](GROQ_CREDENTIAL_ORGANIZATION_RESTRICTION_SMOKE_TEST_2026-11-08.md).
- T-491 PARTIAL / RELEASE OPEN; T-492 PARTIAL CANDIDATE / RELEASE FAIL; T-493 FAIL for tested credentials / partial pool coverage.
- [Full Product projection evidence](T491_T492_PRODUCT_INDEX_PROJECTION_CANDIDATE_RESULTS_2026-11-07.md)
- [Additional workflow backups — 6 workflows / 62 nodes](workflow-backups/2026-11-08/t491-t492-gemini-qdrant-and-groq-smoke-candidates.json)

---

## Latest Phase 4 Business Knowledge Indexer checkpoint (2026-11-08)

- Phase 4-only work created the inactive, unpublished two-path indexer: one-time `Business_Profile` bootstrap plus Webhook-driven upsert/delete using a deterministic per-business Qdrant point ID.
- Dedicated `phase4_business_knowledge` collection is healthy (3072-dimensional Cosine) with `metadata.Business_ID` and `metadata.Document_ID` keyword indexes; verified empty (0 points).
- Qdrant V1→V2 update and tenant isolation tests passed with synthetic vectors; this is **not** real Embedding evidence.
- Real source blocker: `Business_Profile` and `Pilot_Business_Config` currently contain headers only (0 data rows). Embedding blocker: Gemini API is disabled in Google Cloud project `118658555246`; existing provider alternatives were also blocked/exhausted.
- Main indexer remains inactive. Do not activate until a real Embedding provider passes, approved Business_Profile data exists, and the Webhook source is authenticated/connected.
- [Detailed checkpoint, executions, workflows and next action](PHASE4_BUSINESS_KNOWLEDGE_INDEXER_CHECKPOINT_2026-11-08.md).

---

## Latest T-491/T-492 candidate checkpoint (2026-11-07)
- Product projection candidate: Execution 4440, 20/20 PASS_CANDIDATE using 20 read-only Product source rows plus synthetic edge cases.
- Combined tenant + exact attribute candidate: Execution 4437, 12/12 PASS_CANDIDATE; index read-back 4438, 4/4 PASS.
- Temporary collections were deleted; post-cleanup audit 4442 confirms products=20, services=50 and unchanged empty payload schemas.
- Active Product Indexer remains unchanged/active; bale_crm 2 remains unchanged/inactive. T-491 partial and T-492 release gate still open.
- [Full report](T491_T492_PRODUCT_INDEX_PROJECTION_CANDIDATE_RESULTS_2026-11-07.md)

---

## Current owner-prioritized work queue (2026-10-29)

<!-- CANONICAL_GITHUB_ACCOUNT_POLICY -->
## مرجع یگانهٔ GitHub و حساب اصلی پروژه

از تاریخ 2026-11-07، مخزن مرجع و منبع واحد اطلاعات پروژه فقط این است:

- حساب GitHub: `maedeghodsi2-ctrl` (پروفایل متصل‌شده با ایمیل maedeghodsi2@gmail.com)
- مخزن اصلی: [n8n-crm-project-memory](https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory)

تمام ایجنت‌ها و نشست‌ها باید از همین مخزن بخوانند و فقط همین مخزن را به‌روزرسانی کنند. از حساب `emh7snew-boop` یا مخزن قبلی برای ادامهٔ کار استفاده نکنید. در صورت در دسترس نبودن حساب اصلی، عملیات نوشتن را متوقف کنید و به حساب قبلی برنگردید. نسخهٔ فایل‌های مخزن قبلی در مسیر `archive/emh7snew/8n-parallel-workflow-project/` نگهداری می‌شود و از نظر رویه فقط خواندنی است؛ سطح دسترسی، تنظیم Archive یا Branch Protection مخزن مبدأ تغییر نکرده است.

هیچ API key، رمز عبور، token، credential secret، شماره تماس یا دادهٔ واقعی مشتری را در Git ثبت نکنید.


### بکاپ تعریف workflowهای n8n
- snapshotهای قدیمی‌تر فاز ۱ و ۴ در مسیرهای تاریخی قبلی نگهداری می‌شوند؛ برای وضعیت فعلی فقط از bundleهای live در بخش بعد استفاده کنید.
- [گزارش مهاجرت و محدودیت‌ها](GITHUB_ACCOUNT_MIGRATION.md)
<!-- CANONICAL_GITHUB_ACCOUNT_POLICY -->

## جدیدترین بکاپ کامل فازهای ۱ و ۴ و داده‌های n8n (2026-11-07)
- [مانیفست و پوشش بکاپ](ACCOUNT_BACKUP_MANIFEST_2026-11-07.md)
- [فاز ۱ — snapshot زنده، ۹ workflow / ۱۱۶ نود](workflow-backups/2026-11-07/phase-1-workflows-live-complete.json)
- [فاز ۴ — Main و Recovery، ۳ workflow / ۵۰۲ نود](workflow-backups/2026-11-07/phase-4-core-workflows-live.json)
- [فاز ۴ — support part 1، ۱۰ workflow / ۱۰۱ نود](workflow-backups/2026-11-07/phase-4-support-workflows-live-part-1.json)
- [فاز ۴ — support part 2، ۹ workflow / ۵۰ نود](workflow-backups/2026-11-07/phase-4-support-workflows-live-part-2.json)
- [Manifest جدول‌ها و تعداد ردیف‌ها](account-backups/2026-11-07/data-tables/data-table-schema-and-row-manifest.json)
- [Credential inventory — فقط metadata، بدون secret](account-backups/2026-11-07/credentials/credential-metadata-inventory.json)
- [T-491/T-492 Qdrant + Product projection candidate results](T491_T492_PRODUCT_INDEX_PROJECTION_CANDIDATE_RESULTS_2026-11-07.md)
- [T-491/T-492 combined Qdrant contract](T491_T492_QDRANT_TENANT_EXACT_ATTRIBUTE_CONTRACT_2026-11-07.md)
- [دستور انتقال به ایجنت بعدی](AGENT_HANDOFF_CANONICAL_GITHUB_2026-11-07.md)
- [T-491/T-492 diagnostic workflows — 4 workflows / 30 nodes](workflow-backups/2026-11-07/t491-t492-qdrant-candidates-and-cleanup.json)
- [T-491/T-492 Product projection and cleanup — 2 workflows / 18 nodes](workflow-backups/2026-11-07/t491-t492-product-projection-candidate-and-cleanup.json)

Use [OWNER_PRIORITY_AND_REMAINING_WORK_2026-10-29.md](OWNER_PRIORITY_AND_REMAINING_WORK_2026-10-29.md) as the authoritative, owner-confirmed order of current tasks. It supersedes historical roadmap action ordering when conflicting. Current focus: request-part integration → unique Gate 10/12 tests → customer memory/state rollover → owner-run Gemini physical source/schema mapping → remaining dependent Phase 1 tasks. Security hardening, overall CRM graph completion and actual message receive/send work are deferred by the owner.


---

# n8n CRM — Project Memory

این مخزن حافظهٔ پایدار و مشترک پروژه است تا هر چت، حتی اگر چت قبلی در دسترس نباشد، مسیر را پیدا کند و دقیقاً از checkpoint بعدی ادامه دهد. **مدیر مرکزی لازم نیست**؛ کاربر چت‌ها را به‌صورت ترتیبی استفاده می‌کند و هر چت باید وضعیت ذخیره‌شده را بخواند، کار را انجام دهد و آن را به‌روز کند.

## شروع هر چت
1. [CURRENT_STATE.md](CURRENT_STATE.md) را بخوان: وضعیت فعلی، آخرین تست بسته‌شده، نسخهٔ زنده و نقطهٔ توقف.
2. [TEST_INDEX.md](TEST_INDEX.md) را بخوان: شمارهٔ آخرین آزمون، شناسهٔ اجرای واقعی n8n و شمارهٔ بعدی.
3. [NEXT_ACTION.md](NEXT_ACTION.md) را بخوان: اقدام بعدی دقیق و معیار قبولی.
4. [SESSION_COORDINATION.md](SESSION_COORDINATION.md)، [AI_RULES.md](AI_RULES.md) و [RECORDING_PROTOCOL.md](RECORDING_PROTOCOL.md) را رعایت کن.
5. برای دیدن اینکه از آخرین تست تا امروز چه تغییر کرده، ابتدا entry مربوط به Execution ID را در [SESSION_LOG.md](SESSION_LOG.md) پیدا کن و از همان‌جا جلو بیا. [PROJECT_MASTER.md](PROJECT_MASTER.md) و [RETRIEVAL_BASELINE.md](RETRIEVAL_BASELINE.md) برای معماری و معیارهای پذیرش‌اند.

## تاریخچه کامل است و قابل خواندن می‌ماند
- SESSION_LOG.md تاریخچهٔ کامل و append-only است؛ هر زمان برای فهم تصمیم‌ها، تناقض‌ها یا زنجیرهٔ تغییرات لازم است، کل فایل را بخوان. توصیه به خواندن بخش مرتبط فقط برای شروع سریع‌تر است، نه محدودیت دسترسی.
- TEST_INDEX.md خلاصهٔ مسیر و شماره‌های تست است و جایگزین شواهد کامل SESSION_LOG.md نیست.
- PROJECT_MASTER.md دانش پایدار معماری و تصمیم‌ها را نگه می‌دارد؛ هر زمان لازم است می‌توان آن را کامل خواند.
- تست‌نودها و نسخهٔ n8n را از وضعیت زنده هم تأیید کن؛ فایل GitHub به‌تنهایی تضمین نمی‌کند runtime تغییر نکرده است.

## شماره‌گذاری آزمون‌ها
- شمارهٔ پروژه مثل T-082 با n8n execution ID مثل 2215 یکی نیست.
- TEST_INDEX.md آخرین شماره و شمارهٔ بعدی را نگه می‌دارد. یک تست منطقی ممکن است چند execution ID (تلاش/تکرار) داشته باشد.
- تاریخچهٔ قدیمی شمارهٔ منطقی پیوسته نداشت؛ بخش تاریخی index برای پیدا کردن شواهد بازسازی شده است و نباید به‌عنوان شمارهٔ اصلی و قدیمی پروژه تعبیر شود.
- هر تست جدید باید یک شماره بگیرد، نتیجه‌اش در SESSION_LOG ثبت شود و TEST_INDEX و CURRENT_STATE و NEXT_ACTION به‌روز شوند.

## پس از هر تغییر یا تست
- پیش از تغییر: checkpoint و در صورت نیاز بکاپ sanitized ثبت کن.
- بعد از شروع اجرا، همان execution ID را تا نتیجه دنبال کن؛ اجرای تکراری موازی برای فرار از تأخیر نساز.
- خروجی مورد انتظار، خروجی واقعی، PASS/PARTIAL/FAIL/BLOCKED و محدودیت را ثبت کن.
- TEMP nodes را غیرفعال کن، ورودی آزمایشی را restore کن و live state را read-back بگیر.
- فایل‌های تغییرکرده را پس از نوشتن دوباره بخوان و ذخیره‌شدنشان را تأیید کن.
- هیچ secret یا payload حساس CRM را داخل مخزن قرار نده.
- درخواست «فقط GitHub» یعنی هیچ Workflow یا دادهٔ n8n تغییر نکند.

## مشخصات مستقل فاز و تدوین تسک‌ها
- [phase-specification/README.md](phase-specification/README.md): نقطهٔ شروع مشخصات فاز، جدا از فایل‌های Workflow اجرایی.
- [اهداف و محدوده](phase-specification/01_SCOPE_AND_GOALS.md): نیازمندی‌های تأییدشده و مواردی که هنوز تأیید مالک را می‌خواهند.
- [مدل داده و حافظه](phase-specification/02_CUSTOMER_DATA_AND_MEMORY_MODEL.md): حافظهٔ پایدار، خلاصهٔ گفتگو، پیام+پاسخ اخیر و قواعد کمینه‌سازی داده.
- [Backlog و معیارهای پذیرش](phase-specification/03_TASK_BACKLOG_AND_ACCEPTANCE.md): فهرست تسک‌ها و شرایط تحویل نسخهٔ قابل تست.
- [پرامپت ممیزی فقط‌خواندنی Gemini/Sheets](phase-specification/04_GEMINI_SHEETS_AUDIT_PROMPT.md): ممیزی ساختار واقعی شیت بدون هیچ تغییر.
- [تصمیم‌ها و پرسش‌های باز](phase-specification/05_DECISIONS_AND_OPEN_QUESTIONS.md): تفکیک تصمیم‌های قطعی از پیشنهادها و موارد باز.

این پوشه مشخصات زندهٔ فاز است؛ هنوز DRAFT است تا مالک اهداف کامل را اعلام و محدوده را تأیید کند. هیچ Workflow یا شیت عملیاتی در اثر ایجاد آن تغییر نکرده است.

## فایل‌های کلیدی
- [CURRENT_STATE.md](CURRENT_STATE.md): وضعیت اکنون و checkpoint.
- [Phase 4 — SMS.ir Poller-to-Receipt Integration Checkpoint (2026-11-10)](PHASE4_SMSIR_POLL_RECEIPT_INTEGRATION_2026-11-10.md): ۱۰/۱۰ Poller→Receipt، حذف رکورد Acceptance تکراری، Sandbox hard-lock با Attempt_ID دقیق در ۵۰۴۲ و Caller Allowlist محدود.
- [Phase 4 — Business / SMS.ir Registry Source Crosswalk Audit (2026-11-10)](PHASE4_SMSIR_REGISTRY_SOURCE_CROSSWALK_AUDIT_2026-11-10.md): PASSهای ۵۰۲۵، ۵۰۴۲ و ۵۰۴۴، وضعیت صفر جدول‌های عملیاتی، canonical Provider_Name و نگاشت باز Due Worker.
- [TEST_INDEX.md](TEST_INDEX.md): دفتر شماره‌گذاری تست‌ها و نگاشتشان به execution ID.
- [NEXT_ACTION.md](NEXT_ACTION.md): دقیقاً یک اقدام بعدی.
- [SESSION_LOG.md](SESSION_LOG.md): تاریخچهٔ کامل تغییرات و شواهد.
- [PROJECT_MASTER.md](PROJECT_MASTER.md): معماری و یافته‌های پایدار.
- [RETRIEVAL_BASELINE.md](RETRIEVAL_BASELINE.md): ماتریس پذیرش PASS/PARTIAL/DEFERRED.
- [ANSWER_SYSTEM_DESIGN.md](ANSWER_SYSTEM_DESIGN.md): اهداف، مرز، معماری نسخهٔ پایه و معیارهای پذیرش سیستم پاسخ‌گوی چندعامله.
- [RETRIEVAL_OUTPUT_CONTRACT.md](RETRIEVAL_OUTPUT_CONTRACT.md): قرارداد تجمیع خروجی محصول/خدمت/CRM و وضعیت‌های success/empty/error.
- [RETRIEVAL_OUTPUT_CONTRACT.md](RETRIEVAL_OUTPUT_CONTRACT.md): قرارداد تجمیع خروجی محصول/خدمت/CRM و وضعیت‌های success/empty/error.
- [SESSION_COORDINATION.md](SESSION_COORDINATION.md): شیوهٔ انتقال بین چت‌ها بدون مدیر مرکزی.
- [AI_RULES.md](AI_RULES.md): قواعد کار و دیباگ.
- [RECORDING_PROTOCOL.md](RECORDING_PROTOCOL.md): ثبت شواهد و شماره‌گذاری.
- backups/: snapshotهای sanitized برای بازگشت؛ هر backup الزاماً one-click import نیست.

## فاز پروژه
Retrieval baseline و قرارداد تجمیع قطعی v1.0.0 حفظ شده است. اسکلت چندایجنتی CRM-aware در `bale_crm 2` با ۷۱ نود بازخوانی و تأیید ساختاری شده؛ هنوز runtime test نشده و workflow inactive/unpublished است. Product Indexer active version با draft متفاوت است و بررسی امنیتی Webhook/Qdrant و چرخش کلید Gemini در `INDEXER_QDRANT_REVIEW.md` ثبت شده. تست تاریخچهٔ واقعی CRM، `technical_specs` و SQL برای آینده defer شده‌اند.
