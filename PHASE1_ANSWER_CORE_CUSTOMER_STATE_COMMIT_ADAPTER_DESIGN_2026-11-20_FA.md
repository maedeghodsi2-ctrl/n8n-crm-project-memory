# طراحی اتصال Candidate پاسخ‌ساز به تراکنش Customer State — Phase 1

**تاریخ:** 2026-11-20  
**وضعیت:** طراحی فنی / بدون پیاده‌سازی و بدون مجوز نوشتن  
**دامنه:** فقط مرز پس از Guard برای تبدیل `Customer State Delta Candidate` به یک commit اتمیک PostgreSQL.  
**مراجع مرجع:**  
- `PHASE1_POSTGRES_PERSISTENCE_BOUNDARY_ALIGNMENT_2026-11-08.md`
- `CONVERSATION_COORDINATOR_POSTGRES_CONTRACT_V1_2026-11-06.md`
- `PHASE1_CUSTOMER_STATE_LEGACY_COLUMN_RESOLUTION_2026-11-09.md`
- `PHASE1_RUNTIME_ARCHITECTURE_INTEGRATION_RECONCILIATION_2026-11-10.md`

---

## 1. تصمیم معماری

پاسخ‌ساز فقط **Candidate** تولید می‌کند. هیچ Agent، Writer، Guard یا Code node داخل n8n حق ندارد مستقیماً شیت Customer_State یا CRM_Final را تغییر دهد. منبع عملیاتی آینده باید یک Customer State Projection در PostgreSQL به‌همراه یک Event/Delta Journal باشد.

مرز پیشنهادی:

`Trusted Inbound + Verified Identity`
→ `Read Customer State + state_version`
→ `Answer Core`
→ `Final Guard`
→ `Build CRM State Delta Candidate`
→ `Validate Commit Eligibility`
→ **one PostgreSQL atomic function call**
→ `Commit Receipt / Read-back result`

این طراحی، ادامهٔ قرارداد موجود است؛ جایگزین Inbox/Conversation Coordinator، Identity Map یا Outbox نیست.

## 2. آنچه Candidate فعلی واقعاً تولید می‌کند

نود فعلی `Build CRM State Delta Candidate` این خروجی را می‌سازد:

| فیلد | نقش | وضعیت اعتبار |
|---|---|---|
| `candidate_contract_version` | نسخهٔ شکل Candidate | قابل استفاده برای نسخه‌بندی Adapter |
| `inbound_event_ref` | ارجاع رخداد ورودی | در پایلوت ساختگی است؛ شناسهٔ واقعی DB نیست |
| `inbound_idempotency_key` | کلید replay | در پایلوت از شناسهٔ اجرای n8n ساخته می‌شود؛ برای Production معتبر نیست |
| `expected_customer_state_version` | نسخهٔ مورد انتظار State | در پایلوت از Fixture ساختگی می‌آید؛ باید از DB Read API بیاید |
| `validated_proposals[]` | path، operation، value، provenance، certainty، evidence_quote، source_ref، merge_status | فقط Candidate اعتبارسنجی‌شده؛ هنوز commit نشده |
| `rejected_proposals[]` | پیشنهادهای ردشده و علت | audit/diagnostic |
| `duplicate_noops[]` | مقدار قبلاً موجود | no-op در سطح Candidate |
| `suppressed_candidates[]` | سیگنال‌هایی که به‌دلیل ناکافی‌بودن شواهد/قصد ذخیره نشدند | نباید به Projection منتقل شوند |
| `conflicts[]` | تعارض با مقدار فعلی | ممنوع از overwrite خودکار |
| `analysis_only` | مرحله/قصد/حالت احساسی/لحن و handoff | دادهٔ تحلیلی؛ همهٔ این فیلدها لزوماً حافظهٔ پایدار مشتری نیستند |
| `crm_question_decisions` | سؤال پاسخ‌داده‌شده، سؤال بعدی و پیشنهاد حافظه | تصمیم‌های Agent؛ منبع حقیقت یا مجوز commit نیست |
| `recent_turn_candidate` | پیام جاری + پاسخ Guard شده | **Recent_Turns قابل ذخیره نیست** تا Outbox رسید پذیرش Provider بدهد |
| `persistence` | `attempted=false, persisted=false` | در پایلوت باید همین‌طور باقی بماند |

نمونهٔ Product Preference یا `buying_signals[]` فقط وقتی می‌تواند وارد Commit شود که هم Proposal معتبر باشد و هم قواعد دوام/قصد برای آن فیلد برقرار باشد. مثال‌های تست اخیر نشان دادند درخواست معرفی مجدد محصول به‌تنهایی لزوماً قصد خرید قطعی نیست؛ Candidate Builder سیگنال خرید را سرکوب کرد. همین رفتار fail-closed باید حفظ شود.

## 3. فیلدهایی که هرگز از LLM یا Form پذیرفته نمی‌شوند

این داده‌ها باید از مرجع تراکنشی و هویت تأییدشده استخراج شوند، نه از متن مشتری، خروجی Agent، Form یا Code node:

- `Business_ID`
- `Channel`
- `Channel_Account_ID / provider_account_id`
- `Platform_User_ID`
- `provider_conversation_id`
- `inbound_message_id` و شناسهٔ Provider Event/Message
- `identity_id` و `canonical Customer_ID`
- `payload_hash` و scope کلید idempotency
- `expected state_version` جاری
- `committed state_version` و Commit Receipt

پایلوت فعلی عمداً از مقادیر ساختگی مانند `A001`، `SYNTH-...`، `PILOT-EVENT-<execution>` و `PILOT-IDEMPOTENCY-<execution>` استفاده می‌کند. اینها شناسه‌های Production نیستند و نباید به API واقعی Persistence ارسال شوند.

همچنین `conversation_state.row_version` و `lease_generation` جایگزین `customer_state.state_version` نیستند. چهارمین ترتیب مستقل، `received_sequence` پیام است.

## 4. قرارداد ورودی Commit Adapter — پیشنهاد برای تطبیق با M002

نام منطقی API در قرارداد موجود `crm_runtime.commit_customer_state_delta` است. امضای نهایی باید با Migration/Function واقعی M002 و طرح Identity/Events تطبیق داده شود؛ این سند امضای دیتابیس را به‌عنوان DDL قطعی تعریف نمی‌کند.

Envelope مفهومی به این شکل است:

```text
TrustedDatabaseContext
  inbound_message_id
  identity_id
  canonical_customer_id
  business_id
  channel
  channel_account_id
  provider_event_key
  trusted_payload_hash
  current_state_version

ValidatedCandidate
  candidate_contract_version
  extractor_version
  validated_proposals[]
  rejected_proposals[]
  conflicts[]
  warnings[]
  diagnostics[]

GuardReceipt
  response_result_id (or trusted batch/result reference)
  guard_status
  answer_status
  guard_version
```

قواعد:
1. Function باید مشتری/Business/Identity را از inbound پذیرفته‌شده و mapping فعلی DB حل کند؛ نباید Customer_ID را صرفاً از پارامتر LLM بپذیرد.
2. `validated_proposals` تنها منبع Delta است. `rejected` و `suppressed` هرگز merge نمی‌شوند.
3. `conflicts` یا Proposal با `merge_status=manual_review` commit خودکار را متوقف می‌کند و به review result تبدیل می‌شود.
4. هر Proposal باید path در allowlist نسخه‌دار، operation مجاز، typed value، provenance معتبر و quote موجود در پیام همان inbound داشته باشد.
5. مقدار `evidence_quote` باید با نرمال‌سازی توافق‌شده (از جمله ارقام فارسی/عربی و لاتین) در متن همان پیام یافت شود.
6. پاسخ Guard‌شده، مجوز تغییر همهٔ فیلدهای Candidate نیست؛ مرز Guard و allowlist فیلدها جداگانه بررسی می‌شوند.
7. عدم وجود Proposal معتبر باید به `no_change` برسد؛ اما در صورت نیاز، Event ورودی و نتیجهٔ بدون تغییر همچنان باید طبق قرارداد Event Journal قابل ردیابی باشند.
8. قیمت/موجودی/Consent/Opt-out/Order status/External action receipt مسیرهای خاص خود را دارند؛ این طراحی عمومی مجوز تغییر آن‌ها نیست.

## 5. منطق اتمیک مورد انتظار

هر Commit باید در یک PostgreSQL Function یا یک Statement اتمیک انجام شود و از **یک Postgres node** صدا زده شود. BEGIN در یک نود و COMMIT در نود دیگر ممنوع است.

ترتیب منطقی:

1. احراز نقش/مجوز Database و scope ورودی بر اساس `session_user` و identity binding جاری.
2. پیدا کردن Event با کلید idempotency در scope کامل Business + Channel + Account + Provider Event.
3. مقایسهٔ `trusted_payload_hash`:
   - همان کلید + همان hash: بازگرداندن نتیجهٔ قبلی با `duplicate_noop`.
   - همان کلید + hash متفاوت: ثبت/بازگرداندن یک Conflict تشخیصی، حفظ Event اصلی، عدم تغییر State و `state_version`.
4. ثبت append-only Delta، provenance، warning و diagnostics برای Event جدید.
5. قفل کردن Customer State Projection و مقایسهٔ `expected_state_version`.
6. در تطبیق نسخه: merge قطعی، به‌روزرسانی Projection و افزایش `state_version` دقیقاً یک بار؛ ثبت `committed_state_version` و Receipt.
7. در عدم تطبیق نسخه: حفظ Event/Delta، عدم overwrite و بازگرداندن `version_conflict / replay_pending`. هر rebase باید همان Delta ذخیره‌شده را روی State تازه re-apply کند؛ نباید یک Event جدید برای همان inbound ساخته شود.
8. Retry پس از commit موفق باید `duplicate_noop` برگرداند و State_Version را دوباره افزایش ندهد.

### خروجی‌های مفهومی

| Status | اثر روی Projection | رفتار workflow |
|---|---|---|
| `committed` | State_Version یک بار افزایش یافته | Receipt ذخیره شود؛ read-back انجام شود |
| `no_change` | بدون تغییر | نتیجهٔ بدون تغییر ثبت شود؛ Projection بازنویسی نشود |
| `duplicate_noop` | بدون تغییر اضافی | نتیجهٔ قبلی بازگردانده شود |
| `version_conflict` / `replay_pending` | بدون overwrite | همان Event/Delta حفظ شود؛ مسیر replay کنترل‌شده |
| `review_required` | بدون تغییر | تعارض/هویت/مدرک برای بررسی نگه داشته شود |
| `idempotency_payload_conflict` | بدون تغییر | Hash conflict و Event اصلی حفظ شود |
| `rejected` | بدون تغییر | خطای قرارداد/allowlist ثبت شود |

## 6. جای دقیق در n8n و مرزهای workflow

- نود `Build CRM State Delta Candidate` می‌ماند یک Node تحلیلی/اعتبارسنج؛ هیچ Credential نوشتن به آن داده نمی‌شود.
- بعداً یک `Validate Commit Eligibility` deterministic node می‌تواند statusهای Guard، Proposalها، allowlist version و conflictها را بررسی کند.
- فقط پس از آماده‌شدن Identity و Read API، یک PostgreSQL node واحد تابع Commit را صدا می‌زند.
- دادهٔ Trusted Context باید از مسیر مورد اعتماد و با paired-item/context reattachment حفظ شود؛ LLM هیچ‌وقت مرجع join یا tenant ID نیست.
- خروجی Function باید به یک `Commit Receipt` node/contract برسد و با read-back نسخه و Event ID مطابقت داده شود.
- `recent_turn_candidate` به‌عنوان Recent_Turns ذخیره نمی‌شود. Recent Turns آینده باید از Inbound + Response Result + Outbox با `provider_accepted_at` ساخته شود؛ پاسخ تولیدشده بدون پذیرش Provider، Turn تأییدشده نیست.
- Legacy `Customer_State` و `CRM_Final` فقط read-only/historical می‌مانند؛ هیچ write-back یا append عملیاتی به آن‌ها انجام نمی‌شود.

## 7. Fail-closed gates پیش از هر DDL یا write rehearsal

در اسناد مرجع، موارد زیر هنوز gate هستند:

1. Provider caller/account و envelope واقعی؛ Business + Channel + Account + Platform User + Conversation ID.
2. نگاشت تأییدشده به canonical Customer_ID؛ User_ID تنها و first-match کافی نیست.
3. semantics و نقشهٔ legacy columns؛ قرارداد resolution موجود می‌گوید هر دو Sheet قدیمی read-only هستند و CRM_Final Event Journal نیست.
4. ترتیب M005 retention و M006 coordinator و duration/legal hold/disposition مجاز.
5. Schema Owner/Migrator و least-privilege runtime role/credential؛ `crm_app` bootstrap superuser است و برای runtime مجاز نیست.
6. مجوز صریح برای هدف PostgreSQL آزمایشی ایزوله و synthetic write rehearsal؛ G01–G03 بدون این مجوز اجرا نمی‌شوند.
7. تست‌های موجود D01/D06/D07 برای lost-update، uncertain-ack و read-back؛ G01–G03 برای persistence/idempotency. این طرح Test ID جدید نمی‌سازد و وضعیت Frozen Register را تغییر نمی‌دهد.

تا عبور از gateها: **هیچ Migration/DDL، Role/Grant، Postgres node write، Google Sheet write، Qdrant operation یا Customer_State real-row read در این پایلوت ایجاد/اجرا نمی‌شود.**

## 8. نتیجهٔ فعلی

- n8n پایلوت فعلی فقط `candidate_ready / review_required / no_change` را گزارش می‌کند؛ `persistence.attempted=false` و `persisted=false`.
- اجرای موفق Candidate، به معنی مجازبودن یا انجام‌شدن ذخیره نیست.
- این سند آمادهٔ Design Review فنی است؛ نه دستور ساخت DDL و نه مجوز اتصال واقعی.
