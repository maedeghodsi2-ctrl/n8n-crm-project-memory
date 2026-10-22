# ماتریس نیازمندی‌ها، اولویت‌های پیشنهادی و نقشهٔ تحویل CRM

**وضعیت:** DRAFT — اولویت‌ها پیشنهاد اجرایی‌اند و با شواهد/وابستگی‌ها باید تکمیل شوند؛ رجیستر تجمیعی همهٔ اهداف، task IDs و blockers در [22_MASTER_GOAL_AND_TASK_CLOSURE_PLAN.md](22_MASTER_GOAL_AND_TASK_CLOSURE_PLAN.md) است. این سند به معنی تکمیل پیاده‌سازی یا release readiness نیست.  
**تاریخ:** 2026-10-22  
**مرجع هدف‌ها:** 08_OWNER_GOALS_AND_PHASE_MAP.md  
**مرجع تسک‌ها:** 03_TASK_BACKLOG_AND_ACCEPTANCE.md  
**محدودهٔ این تغییر:** مستندات GitHub فقط؛ هیچ workflow یا Sheet اجرایی تغییر نکرده است.

## 1. نتیجهٔ کلان

### تکمیل baseline هدف/تسک (2026-10-22)
رجیستر [36_GOAL_TASK_COMPLETENESS_AUDIT_2026-10-22.md](36_GOAL_TASK_COMPLETENESS_AUDIT_2026-10-22.md) اکنون G1–G19 را به **۶۲ task ID یکتا** متصل می‌کند، شامل SPEC-002، SCOPE-001، ID-001، CFG-001، ARCH-001، DATA-010، QA-005 و PERF-002. SPEC-002 فقط بسته‌شدن مستندات را ثبت می‌کند؛ unresolvedها مثل source/schema، channel rollout، domain scope و metric target به‌صراحت OPEN می‌مانند. Implementation یا تغییر workflow اصلی هنوز شروع نشده است.


پروژه به‌عنوان یک CRM پاسخ‌گو، عمومی، چندکسب‌وکاری و قابل‌گسترش به چند کانال تعریف می‌شود. هستهٔ مشترک نباید به یک صنعت یا کانال وابسته شود. دادهٔ کسب‌وکار و سابقهٔ معتبر مشتری منبع پاسخ‌های مربوط به کسب‌وکارند؛ شواهد retrieval و کنترل نهایی باید مانع ادعاهای بی‌پشتوانه شوند. وضعیت پایهٔ مشتری در مسیر پاسخ تشخیص داده می‌شود، و تحلیل عمیق‌تر در Phase 2 پس از ثبت داده انجام می‌گیرد.

عبارت «به همهٔ سؤال‌ها پاسخ بده» به‌عنوان هدف پوشش کامل درخواست تفسیر می‌شود، نه مجوز حدس: پاسخ باید هر بخش قابل پاسخ را پوشش دهد و بخش نامعلوم، متناقض یا بازیابی‌نشده را جداگانه بیان کند یا برای رفع ابهام سؤال بپرسد.

## 2. اولویت‌های پیشنهادی Must / Should / Conditional / Future

این اولویت‌ها پیشنهاد طراحی بر پایهٔ گفته‌های مالک‌اند؛ مواردی که به اتصال، API، هزینه یا هدف عددی نیاز دارند باید قبل از release دقیق شوند.

### MUST — هستهٔ Phase 1
| ID | نیازمندی | تسک‌های اصلی |
|---|---|---|
| P1-01 | منطق عمومی و ایزوله برای چند کسب‌وکار؛ بدون hard-code شدن به vertical خاص | GEN-001, GEN-002, GEN-003, ID-001, CFG-001, MEM-001, DATA-010, QA-001, QA-004, QA-005, SEC-001 |
| P1-02 | ورودی استاندارد و اعتبارسنجی پیام، تشخیص مشتری/کسب‌وکار/کانال و جلوگیری از پردازش تکراری | ANS-001, DATA-004, CHN-001, ID-001, DATA-010 |
| P1-03 | تقسیم سؤال چندبخشی به domain/taskهای لازم و حفظ همهٔ درخواست‌ها تا پاسخ نهایی | ANS-001, ANS-006, SCOPE-001 |
| P1-04 | بازیابی محصول/خدمت/سابقه از منبع معتبر؛ تفکیک semantic retrieval، exact filters، empty و error | ANS-002, ANS-003, SCOPE-001, DATA-007, RET-001 |
| P1-05 | پاسخ مستند، کامل تا حد شواهد، و کنترل Guard برای دادهٔ ناقص/متناقض/نامرتبط | ANS-003, ANS-004, ANS-006 |
| P1-06 | لحن مطابق ترجیحات صریح مشتری و لحن کسب‌وکار؛ inference از fact جدا باشد | TONE-001, MEM-006, QA-005 |
| P1-07 | تشخیص وضعیت پایه و واکنش مناسب، از جمله clarification، اعتراض/شکایت و نیاز احتمالی به انسان | STATE-001 |
| P1-08 | حافظهٔ سه‌لایه: durable memory، rolling conversation summary/current state، و 5 تبادل کامل اخیر | MEM-002..MEM-006, CTX-001..CTX-003, DATA-010, QA-005 |
| P1-09 | ثبت تاریخچه و پاسخ و به‌روزرسانی state ضروری با idempotency، provenance، retry و delivery semantics درست | DATA-002, DATA-004, DATA-005, DATA-006, DATA-010, ID-001, MEM-003, MEM-004 |
| P1-10 | کنترل واقعی مصرف توکن و زمان کل، تحت محدودیت‌های مدل، بدون افت کیفیت پاسخ | TOK-001..TOK-003, PERF-001, ARCH-001, ARCH-001 |
| P1-11 | آزمون رگرسیون ایزوله و بستهٔ قابل import برای تست دستی مالک | QA-001..QA-005, REL-001..REL-002, SPEC-002 |
| P1-12 | قرارداد کانال‌مستقل، تا افزودن کانال جدید نیازمند بازنویسی منطق پاسخ نباشد | CHN-001 |

### MUST در نقشهٔ کلی محصول، اما پس از آماده‌شدن وابستگی‌ها
| حوزه | شرط آغاز | معیار تحویل |
|---|---|---|
| Phase 2 — تحلیل عمیق جداگانه | Phase 1 بتواند نتیجهٔ پاسخ و دادهٔ مربوط را قابل‌اعتماد ثبت کند | Workflow تحلیل پس از commit داده اجرا شود، خروجی قابل ردیابی و قابل مصرف برای پاسخ‌های بعدی بدهد، retry-safe باشد و پاسخ قبلی را خراب نکند |
| Phase 4 — پیام‌های ازپیش‌تعیین‌شده پس از خرید | رویداد خرید/ورودی‌ها، templateها، consent/opt-out و سیاست retry معلوم باشند | انتخاب template بر اساس event؛ deduplication؛ کنترل زمان/کانال/اجازهٔ تماس؛ delivery status مشخص؛ تست فقط با mock |
| اتصال کانال‌های هدف | قرارداد adapter و الزامات مجاز/فنی هر کانال مشخص باشد | هر adapter طبق acceptance اختصاصی همان کانال تست شود؛ rollout به‌صورت مرحله‌ای |

این دو Workflow بخشی از نقشهٔ محصول‌اند اما نباید شرط اجرای پاسخ جاری شوند یا بدون توجه به وابستگی‌ها هم‌زمان داخل مسیر latency حساس قرار گیرند. مالک گفته Phase 2 و Phase 4 در n8n جداگانه وجود دارند/شروع شده‌اند؛ وضعیت زندهٔ آن‌ها در این مستند مستقل تأیید نشده است.

### SHOULD — بهبودهای وابسته به اثبات ارزش
- اتصال واقعی Telegram و Instagram، با acceptance و مجوزها/credentialهای مستقل برای هرکدام؛ ترتیب انتشار هنوز باز است.
- مقایسهٔ جست‌وجوی SQL با Qdrant برای exact structured queries و افزودن SQL فقط اگر آزمایش بهبود قابل اندازه‌گیری در صحت، latency یا هزینه نشان دهد.
- توسعهٔ پوشش گفتگوها، تنوع مشتریان و scale test فراتر از regression fixtures حداقلی.
- بهبود خودکار پیشنهادهای Agent/parallelism در مواردی که latency کل را کاهش دهد و evidence و کیفیت را حفظ کند.

### CONDITIONAL / FUTURE
- حجم 100–150 مشتری: فقط گزینهٔ scale test؛ هدف نسخهٔ پایه نیست تا وقتی بر اساس ماتریس پوشش توجیه شود.
- تحلیل مدیریتی، hot leads، داشبورد، Knowledge Gap Finder، Channel Tracker و تحلیل تجمعی اعتراض‌ها: تا تأیید دقیق دامنه، Future/کاندیدا باقی بمانند. بخشی از تحلیل‌های مفید مشتری می‌تواند در Phase 2 لازم شود، اما analytics جامع را نباید خودکار به Phase 1 اضافه کرد.
- Phase 3: تعریف نشده؛ تسک/رفتاری برایش جعل نشود.

## 3. ترتیب اجرایی و دروازه‌های ورود به فاز بعد

### Gate 0 — Requirements & data contract
1. همهٔ اهداف اعلام‌شده در 08_OWNER_GOALS_AND_PHASE_MAP.md جمع‌آوری و تکراری‌ها حذف شوند.
2. برای هر نیازمندی owner priority، وابستگی، منبع حقیقت و acceptance تعیین شود.
3. field contract شامل کلید مشتری، business/channel boundary، missing/null/empty/unknown، زمان‌ها، وضعیت پاسخ/تحویل و قواعد append/update/supersede نوشته شود.
4. fixtureهای مصنوعی با IDs پایدار و expected evidence تعریف شوند.

**عبور:** نیازمندی‌های Must و معیارهای پذیرش قابل اجرا باشند؛ موارد باز و وابستگی‌ها پنهان نشده باشند.

### Gate 1 — Phase 1: answer & persistence core
1. جریان منطقی: channel adapter → canonical inbound → validation/deduplication → context/state loading → task/domain planning → evidence retrieval → answer strategy/writer → guard → delivery contract → log/state commit.
2. هر سؤال چندبخشی باید پوشش کاملِ مبتنی بر evidence داشته باشد؛ unresolvedها مجزا بمانند.
3. context از سه لایه ساخته شود؛ Agentها فقط projection لازم را بگیرند.
4. write path با mock/stub آزمایش شود و مسیر خطای persistence/send مستقل باشد.
5. تمام تست‌ها از harness ایزوله اجرا شوند.

**عبور:** positive و negative regressionهای ضروری pass؛ cleanup/read-back انجام؛ هیچ مسیر live/send/write در harness اجرا نشده؛ token/latency و محدودیت‌ها ثبت شده باشند.

### Gate 2 — handoff آمادهٔ تست مالک
1. Workflow exports تمیزشده و نسخه‌بندی‌شده، credential placeholders و dependency/setup checklist آماده شود.
2. تست‌های pass/fail، تنظیمات لازم، محدودیت‌ها، روش reset و rollback مستند شوند.
3. مالک نسخه را در محیط خودش import و تست کند؛ این به معنی فعال‌سازی production نیست.

### Gate 3 — Phase 2: after-commit analysis
1. trigger بعد از ثبت موفق داده و خروجی Phase 1 باشد.
2. تحلیل روی event/version مشخص اجرا شود و idempotency داشته باشد.
3. fact صریح از inferred status جدا و provenance/time/version نگه داشته شود.
4. failure/timeout تحلیل نباید پاسخ موفق قبلی یا conversation history را خراب کند.
5. اثبات شود خروجی تحلیل برای پاسخ‌های بعدی مفید است و هزینه/latency مناسبی دارد.

### Gate 4 — Phase 4: purchase-triggered messaging
1. source event، خرید آنلاین/حضوری، required inputs و template selection قرارداد شوند.
2. opt-out/consent، زمان مجاز، channel، deduplication، retry و delivery receipt تعریف شوند.
3. قبل از هر sender واقعی، تمام حالت‌ها با mock delivery و duplicate/retry controls تست شوند.
4. پذیرش این فاز مستقل است و نتیجه‌اش با پاسخ‌گویی Phase 1 قاطی نشود.

### Gate 5 — channel rollout and conditional SQL
- ابتدا adapter contract، سپس اتصال/تست هر کانال در محیط مجاز و مرحله‌ای.
- پس از Qdrant baseline، یک benchmark query suite ثابت اجرا شود؛ SQL only if evidence shows a benefit. معماری دو منبع بدون قرارداد consistency ایجاد نشود.

## 4. معماری منطقی پیشنهادی برای ثبت state و پیام

این قرارداد پیشنهادی نیازمند validate در محیط ایزوله است؛ این دستور برای نوشتن در منبع زنده نیست.

1. **Inbound receipt:** شناسهٔ پیام ورودی و کلید idempotency ثبت/رزرو شود تا retry ورودی یک رویداد دوباره نسازد.
2. **Response preparation:** پاسخ نهایی و evidence به‌صورت candidate با وضعیت pending آماده شود.
3. **Delivery attempt:** نتیجهٔ ارسال (در تست: mock) از وضعیت پردازش جدا باشد: pending / confirmed / failed / unknown.
4. **Commit after confirmed delivery:** در صورت acknowledgement معتبر، turn تکمیل، response delivered و summary/current state در یک مسیر retry-safe update شوند.
5. **Persistence failure after delivery:** اگر تحویل انجام شد ولی update شیت شکست خورد، فقط بخش persistence با کلید idempotent بازیابی شود؛ پیام دوباره ارسال نشود.
6. **Unknown delivery:** اگر معلوم نیست پیام تحویل شده، قبل از retry کور باید وضعیت از provider/adapter قابل reconciliation شود. ارسال تکراری ممکن است duplicate customer message بسازد.
7. **Analysis trigger:** Phase 2 فقط پس از commit قابل اعتماد داده trigger شود؛ اگر تحلیل fail شد، event ثبت‌شده از بین نرود و retry تحلیل مستقل باشد.

Google Sheets ممکن است برای حجم، race condition یا atomicity محدودیت داشته باشد؛ بنابراین write contract باید با retry/duplicate/concurrent cases آزمایش شود. وجود این ریسک مجوز جایگزینی فوری Sheets با دیتابیس دیگر نیست؛ تنها benchmark و نیاز واقعی می‌تواند تغییر ذخیره‌ساز را توجیه کند.

## 5. معیارهای سنجش عملکرد که باید قبل از بهینه‌سازی ثبت شوند

فعلاً مقدار عددی هدف را جعل نمی‌کنیم. در benchmark اولیه این موارد را برای هر Agent و کل turn ثبت کنیم:
- model/provider/version؛ prompt, completion and total tokens در صورت ارائهٔ provider؛ rate-limit/timeout/retry؛
- latency هر Agent و latency کل، با تفکیک زمان retrieval و persistence؛
- completeness روی سؤال چندبخشی؛ evidence correctness؛ unsupported-claim rate؛ clarification precision؛ state/memory update correctness؛
- تغییر کیفیت/زمان/هزینه نسبت به baseline در مقایسهٔ کنترل‌شده.

سپس هدف latency/cost و سقف توکن را بر اساس واقعیت مدل، rate limits و تجربهٔ دستی مالک تعیین کنیم. یک پاسخ سریع ولی نادرست یا ناقص، بهینه محسوب نمی‌شود.

## 6. Traceability — هدف به تسک و شواهد

| هدف | تسک‌ها | شواهد لازم |
|---|---|---|
| General/multi-business | GEN-001, MEM-001, QA-001 | positive/negative two-business isolation |
| سؤال چندبخشی و grounded | ANS-001..ANS-004, ANS-006 | assertion هر sub-request، source evidence و unresolved ledger |
| لحن شخصی | TONE-001, MEM-006 | explicit, absent, outdated and conflicting preferences |
| State-aware response | STATE-001, PH2-001 | fixtureهای stage/question/complaint/human-escalation؛ provenance |
| سه لایهٔ memory و ارجاع | MEM-002..MEM-006, CTX-001..CTX-003 | last 1–5 exchanges, out-of-window clarification, stale summary |
| ثبت و update ایمن | DATA-002, DATA-004, QA-003 | duplicate inbound, retry, write failure, delivery failed/unknown/confirmed |
| Qdrant و SQL مشروط | ANS-002, RET-001 | fixed benchmark, filter precision, no-match/error, SQL comparison if available |
| Token/latency | TOK-001..TOK-003, PERF-001 | actual provider usage, wall time, quality vs baseline |
| Multi-channel | CHN-001..CHN-003 | canonical envelope, channel IDs, mock delivery and errors |
| Phase 2 | PH2-001..PH2-003 | after-commit trigger, deterministic/versioned analysis, utility to next response |
| Phase 4 | PH4-001..PH4-003 | online/offline event, template selection, consent, opt-out, dedup, mock receipt |
| Owner handoff | REL-001, REL-002 | sanitized bundle, setup/rollback and owner's manual test list |

## 7. کارهای جدیدی که برای تکمیل backlog لازم‌اند

- **CHN-002 — Telegram adapter and staged integration:** mapping, auth/config, rate limits, update events, delivery receipt, retry; mock first and live tests only after authorization.
- **CHN-003 — Instagram adapter and staged integration:** supported message types, platform IDs, permissions/API limitations, delivery status and retries. Must not assume capabilities equal Telegram.
- **PH2-002 — Analysis output contract:** define structured fields, source/reference, timestamp, version, explicit fact vs inference and expiry/supersession rules.
- **PH2-003 — Post-commit trigger/retry:** verify trigger ordering after the Phase 1 commit, idempotency, failures and effect on latency.
- **PH4-002 — Purchase event and template mapping:** in-person/online purchase input contract and deterministic selection.
- **PH4-003 — Consent/dedup/delivery safety:** opt-out, approved contact window, event key, retry and mock delivery acknowledgement.
- **SEC-001 — Data minimization and boundary controls:** avoid unnecessary demographic/sensitive data; isolate customer state across businesses/platforms; secret/config separation.
- **DATA-005 — Persistence failure and reconciliation:** define handling when a record is partially updated, confirmed delivery cannot be written, or a retry observes an existing event.

## 8. Exit criteria for the whole project

1. Owner-confirmed Must tasks complete; Should/Future explicitly deferred.
2. Phase 1 answer quality, context, retrieval, Guard and persistence contracts pass isolated regression.
3. Phase 2 and Phase 4 have separate scope, acceptance and mock-tested failure handling before their release.
4. Qdrant has an accepted baseline; SQL decision is evidence-driven.
5. Target channels have channel-specific acceptance and no shared identity or send-state leakage.
6. Token/latency/quality measurements available for baseline and proposed optimizations.
7. Sanitized versioned deliverable includes dependencies, setup, safe manual test plan, known limits and rollback. No workflow is activated/published by the builder.


## 9. نتایج بازبینی ساختار زنده (2026-10-20)

بازبینی فقط‌خواندنی سه workflow نشان داد که نیازمندی‌های ثبت/تحویل هنوز در graph اصلی کامل نیستند:
- Phase 1 draft شامل دو Google Sheets node برای load کردن داده‌های business profile و customer state است، اما node قابل‌مشاهده‌ای برای ثبت turn/assistant response یا update وضعیت مشتری و نیز outbound sender ندارد.
- Phase 2 draft وجود دارد اما node مربوط به Persist Phase 2 Analysis History (Idempotent Upsert) از مسیر analysis جداست؛ Build Data Adapter Contract (No I/O) terminal است و main graph آن را صدا نمی‌زند.
- Phase 4 draft یک صف durable مبتنی بر DataTable و safety/review branches دارد؛ در node inventory قابل‌مشاهده sender نیست و اجرای branchهای دارای insert/update/delete می‌تواند state صف را تغییر دهد.

بنابراین DATA-004/DATA-005، PH2-002/003 و PH4-002/003 از taskهای طراحی صرف به **implementation gaps قابل مشاهده در draft** ارتقا می‌یابند. هیچ کدام با همین مشاهده بسته نمی‌شوند؛ قبل از تغییر باید contracts و isolated acceptance tests تکمیل شوند. جزئیات نسخه‌ها و graph در 11_LIVE_WORKFLOW_READONLY_AUDIT_2026-10-20.md آمده است.


## 10. قرارداد persistence قبل از ساخت write path

جزئیات پیشنهادی در [12_DATA_PERSISTENCE_CONTRACT_DRAFT.md](12_DATA_PERSISTENCE_CONTRACT_DRAFT.md) آمده است. ترتیب: inbox/idempotency → response preparation → delivery outcome → confirmation-gated state/summary update → independent persistence retry if the actual delivery was already confirmed. این ترتیب باید در synthetic no-I/O harness آزمایش شود؛ هیچ real sender یا Sheet write برای این تست مجاز نیست.



## Gate 1 source/schema update — 2026-10-22

The first logical contract drafts are recorded in files 37–41. The evidence-backed read-only constraints and source-to-entity map are now consolidated in [42_GATE1_READONLY_WORKFLOW_SOURCE_FINDINGS_2026-10-22.md](42_GATE1_READONLY_WORKFLOW_SOURCE_FINDINGS_2026-10-22.md) and [43_DATA_002_006_007_SOURCE_OF_TRUTH_CROSSWALK_DRAFT_2026-10-22.md](43_DATA_002_006_007_SOURCE_OF_TRUTH_CROSSWALK_DRAFT_2026-10-22.md). Current main graph selects the first unfiltered business-config row, state/CRM lookups are User_ID-only, and Customer_State header ambiguity is unresolved. These findings keep implementation behind Gate 1; no workflow or sheet changes are authorized by this documentation update.
