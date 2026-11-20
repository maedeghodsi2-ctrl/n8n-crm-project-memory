# گزارش پایلوت استخراج تغییرات CRM — هسته پاسخ‌ساز مصنوعی

**تاریخ:** 2026-11-20  
**وضعیت:** پایلوت Synthetic / Manual / No Send؛ خروجی CRM فقط پیشنهاد اعتبارسنجی‌شده است و هیچ تغییری ذخیره نشده است.

## 1. هدف و مرز اجرا

در ادامهٔ پایلوت Answer Core، یک مرحلهٔ مستقل بعد از Response Guard اضافه شد تا پیشنهادهای تغییر وضعیت مشتری را از تصمیم‌های پاسخ‌گویی جدا کند. هدف این است که پیام، پاسخ نهایی، واقعیت‌های پایدار مشتری، سیگنال خرید و پرونده‌های شکایت با هم مخلوط نشوند.

- Workflow: `TEMP - Answer Core Pilot (Synthetic / No Send)`
- ID: `SOCV6GS0ZXJKUJTj`
- آخرین نسخهٔ ثبت‌شده در n8n پس از تغییرات و بازبینی: `ac210e08-175a-4305-a2a7-9bee28187b08`
- تعداد: 20 نود، 5 گروه Canvas
- تنها Trigger: Manual Synthetic Pilot Trigger
- وضعیت: `active=false` و `activeVersionId=null`؛ منتشر نشده است.
- Fixture پیش‌فرض در پایان کار به سناریوی ساختگی Product + Service بازگردانده شد.
- گزارش پایلوت اولیهٔ شش نقش: `PHASE1_ANSWER_CORE_SYNTHETIC_PILOT_REPORT_2026-11-20_FA.md`

**ارتباط بیرونی:** شش نقش مدل Groq در هر اجرای مربوطه صدا زده شده‌اند؛ بنابراین درخواست مدل به Groq ارسال شده است. تمام ورودی‌ها و رکوردهای این گزارش ساختگی هستند. هیچ دادهٔ واقعی مشتری، کسب‌وکار، Sheet، قیمت، موجودی یا سفارش به Groq ارسال نشده است.

## 2. تغییر فنی انجام‌شده

یک نود Code با نام `Build CRM State Delta Candidate` بعد از `Response Guard` اضافه شد. نقش جدید LLM ساخته نشد؛ از خروجی موجود `CRM Question Prioritizer` و تحلیل وضعیت مشتری استفاده شده است.

نسخهٔ قرارداد پیشنهادی:

- `candidate_contract_version = customer-state-delta-candidate/0.1.0`
- `extractor_version = customer-state-delta-proposal/0.1.0`

خروجی شامل این اجزاست:

- ارجاع رویداد ورودی ساختگی و نسخهٔ مورد انتظار وضعیت مشتری؛
- پیشنهادهای اعتبارسنجی‌شده، ردشده، تکراری و متعارض؛
- منشأ، قطعیت، نقل‌قول دقیق از پیام و زمان مشاهده؛
- تفکیک تحلیل وضعیت مشتری از تصمیم‌های CRM؛
- `recent_turn_candidate` شامل پیام مشتری، پاسخ نهایی Guard‌شده و وضعیت پاسخ؛
- وضعیت persistence به‌صورت صریح: `attempted=false`, `persisted=false`.

اعتبارسنج فقط مسیرهای محدودشدهٔ profile/facts/preferences/current_state/complaints و آرایه‌های نیاز، pain point، active case، buying signal و open question را می‌پذیرد؛ نقل‌قول باید در متن همان پیام پیدا شود. مسیرهای هویت، اطلاعات تماس، داده حساس، رضایت/مجوز تماس، Business/Config/Deployment، مرجع منبع، موجودی تراکنش، خرید/پرداخت/سفارش/تحویل و تاریخچه خرید/سرویس از این Delta عادی خارج‌اند.

تعارض با مقدار قبلی باعث `review_required` می‌شود؛ مقدار قبلی خودکار بازنویسی نمی‌شود. `candidate_ready` فقط یعنی پیشنهاد از اعتبارسنج Synthetic عبور کرده؛ به معنی تأیید مالک، commit یا اجازهٔ ذخیره‌سازی نیست.

## 3. ماتریس آزمون‌های این مرحله

| Execution | سناریو | نتیجهٔ مشاهده‌شده |
|---:|---|---|
| 5159 | سؤال factual محصول + سرویس؛ اجرای اولیهٔ سازنده Delta | موفق؛ Guard=passed؛ Delta=no_change؛ فقط recent-turn candidate |
| 5162 | خوداظهاری خودرو و ترجیح کیفیت نسبت به قیمت | دو پیشنهاد `facts.car_model` و `preferences.oil_quality_over_price`؛ هر دو نقل‌قول و customer_reported معتبر؛ candidate_ready |
| 5163 | شکایت از تأخیر سفارش و درخواست پیگیری | `complaints.delivery_delay` candidate؛ سؤال شماره سفارش؛ هیچ وضعیت واقعی سفارش/تحویل تأیید نشد؛ sales_intensity=none |
| 5164 | قصد خرید مشروط به موجودی | فقط `buying_signals[]`؛ موجودی unable_to_verify؛ هیچ purchase/order/payment ساخته نشد |
| 5165 | اصلاح خودرو از Peugeot 206 به Peugeot 207 در حالی که مقدار قبلی موجود است | `review_required`؛ تعارض حفظ شد؛ مقدار قدیمی بازنویسی نشد |
| 5166 | درخواست توقف پیام تبلیغاتی — آزمون کشف نقص | **FAIL اولیه:** مدل مسیر preferences.receive_marketing را پیشنهاد داد و Guard قدیمی به‌اشتباه ثبت موفق را ادعا کرد. این اجرا PASS نیست و اصلاح شد. |
| 5167 | تکرار همان آزمون پس از اصلاح | **PASS اصلاحی:** هیچ Delta مجوز تماس تولید نشد؛ پاسخ صادقانه unable_to_verify؛ درخواست unresolved؛ Guard=review_required؛ بدون ادعای ثبت/اجرا |
| 5168 | سلام ساده | Guard=passed؛ Delta=no_change؛ پاسخ کوتاه؛ بدون ثبت fact جدید |
| 5169 | اجرای نهایی Fixture پایهٔ محصول + سرویس پس از تمام اصلاحات | Guard=passed؛ پاسخ complete؛ Delta=no_change؛ Fixture به baseline برگشت |

Execution IDهای بالا شناسهٔ اجرای n8n هستند، نه Acceptance ID یا T-series ثبت‌شده در TEST_INDEX.

## 4. قواعد و اصلاحات مهم

1. پیام factual عادی به‌خودی‌خود fact ماندگار مشتری نیست؛ baseline Delta=no_change دارد.
2. خودرو یا ترجیحی که مشتری صریحاً دربارهٔ خودش گفته باشد، فقط به‌عنوان customer-reported candidate با نقل‌قول پیام مطرح می‌شود؛ به‌تنهایی سازگاری محصول را ثابت نمی‌کند.
3. شکایت مشتری از سفارش/تحویل، گزارش مشتری است و نباید به وضعیت تأییدشده سفارش یا تحویل تبدیل شود.
4. قصد خرید فقط buying signal است، نه خرید انجام‌شده، سفارش یا پرداخت.
5. اصلاح مقدار موجود با مقدار متفاوت، بازبینی می‌خواهد و silent overwrite ممنوع است.
6. مسیر Opt-out/رضایت/مجوز تماس یک authority مستقل است. چون چنین سرویسی متصل نیست، پایلوت نه آن را در preferences عادی ثبت می‌کند و نه ادعای ثبت موفق دارد. پاسخ صریحاً می‌گوید از این مسیر امکان ثبت/تأیید وجود ندارد و Guard=review_required می‌ماند.
7. سلام، اطلاعات پایدار جدید تولید نمی‌کند؛ فقط می‌تواند در تاریخچهٔ مکالمه قرار گیرد.

در یک اجرای آزمایشی، تلاش اولیه برای گسترش system prompt نقش Customer State باعث خروجی خالی آن مدل شد؛ آن گسترش برگشت داده شد و همان نقش شش‌گانه حفظ شد. استخراج candidateهای پایدار از قرارداد CRM Question Prioritizer تکمیل شد.

## 5. محدودیت‌ها و آماده نبودن برای اتصال واقعی

- این قرارداد 0.1.0 فقط candidate و آزمایشی است؛ JSON Schema، فهرست نهایی pathها، semantics ادغام و مالکیت هر فیلد هنوز نیازمند پذیرش قراردادی/مالکیتی‌اند.
- expected state version، event ref و response ref فعلی از Fixture ساختگی می‌آیند؛ هنوز از Inbox/Customer State معتبر و trusted صادر نمی‌شوند.
- هنوز Customer State API، atomic State + Event + Response + Outbox transaction یا کنترل concurrency/CAS واقعی وجود ندارد.
- هیچ Sheet، PostgreSQL، CRM table یا Qdrant خوانده/نوشته نشده است.
- مجوز تماس و opt-out در سرویس مستقل پیاده نشده است؛ پاسخ به آن درخواست عمداً unable_to_verify است.
- هیچ پاسخ یا وضعیت ارسال‌شده/تحویل‌شده/دیده‌شده‌ای ساخته نمی‌شود. هیچ Provider/Bale receive/send وجود ندارد.

## 6. مرزهای نهایی و گام بعدی

- Workflow آزمایشی: 20 نود، 5 گروه، فقط Manual Trigger، inactive/unpublished.
- بازبینی node typeها هیچ Google Sheets، PostgreSQL، Qdrant، HTTP Request، Webhook، Execute Workflow، Data Table، Provider/Bale یا Send node نشان نداد.
- شش credential نقش‌محور Groq قبلی حفظ شده‌اند؛ credential تازه یا secret تغییر نکرده است.
- Workflow اصلی `bale_crm 2` (ID `5JoiNHqrA5YFLnYS`) در بازخوانی پایانی: 79 نود، همان draft `29891f5a-6702-43e5-a485-e6567da7a465`، `active=false` و `activeVersionId=null`. هیچ نود، اتصال، credential یا setting آن تغییر نکرد و اجرا نشد.
- Phase 4 همچنان paused است.
- هیچ owner gate، Package A/B/C/D، source binding، migration، permission یا integration حقیقی با این کار تصویب/اجرا نشده است.

**نتیجه:** پاسخ‌ساز اکنون در یک پایلوت مستقل، علاوه بر پاسخ Guard‌شده، یک Customer State Delta پیشنهاد می‌دهد که با نقل‌قول و منشأ و allowlist اعتبارسنجی می‌شود. این خروجی برای طراحی/آزمون مرحلهٔ بعد مفید است، اما هیچ داده‌ای را ذخیره نمی‌کند و هنوز مجاز به اتصال به Customer State واقعی نیست.


## 7. بازبینی تکمیلی و نسخهٔ نهایی — 2026-11-20

پس از ثبت اولیهٔ این گزارش، دو کنترل تکمیلی و یک شناسهٔ هم‌بستگی رویداد اضافه شد:

- سناریوی «مشتری بازگشتی، مقدار همان خودرو قبلاً در CRM موجود است» در Execution `5171` واقعاً با Fixture انتخاب‌شده اجرا شد. Prioritizer مقدار موجود `Peugeot 206` را در `already_known_fields` تشخیص داد و هیچ memory update جدیدی تولید نکرد؛ Candidate=`no_change`.
- یک اجرای قبلی با ID `5170` به‌علت انتخابگر باقی‌مانده روی `baseline` عملاً سناریوی same-value را اجرا نکرد؛ آن اجرا صریحاً از شواهد آزمون same-value حذف می‌شود.
- خروجی Delta اکنون `inbound_idempotency_key` را از رویداد ورودی (در اینجا ساختگی) کنار `inbound_event_ref` حفظ می‌کند تا هم‌بستگی و idempotency در قرارداد تراکنش آینده از دست نرود. این تغییر ذخیره‌سازی ایجاد نمی‌کند.
- اجرای نهایی پس از این تغییر، Execution `5172`: Fixture پایهٔ Product + Service، پاسخ `complete`، Guard=`passed`، Candidate=`no_change`؛ خروجی شامل `SYNTH-EVENT-BASELINE` و `SYNTH-IDEMPOTENCY-BASELINE` بود.
- نسخهٔ نهایی بازخوانی‌شدهٔ پایلوت در n8n: `5dc9e8fd-79af-49d8-8f3d-c6377fc12455`؛ 20 نود، 5 گروه، فقط Manual Trigger، `active=false` و `activeVersionId=null`، Fixture روی `baseline`.
- بازخوانی پایانی نودها هیچ نود Google Sheets، PostgreSQL، Qdrant، HTTP Request، Webhook، Execute Workflow، Data Table، Provider/Bale یا Send نشان نداد.
- بازخوانی نهایی `bale_crm 2`: 79 نود، نسخهٔ `29891f5a-6702-43e5-a485-e6567da7a465`، غیرفعال/منتشرنشده؛ بدون تغییر.



## 8. Final validator-boundary regressions — 2026-11-20

| Execution | Synthetic validator input | Observed result |
|---:|---|---|
| 5173 | Prohibited path `permissions.is_admin` with otherwise valid provenance and an exact quote | Rejected with `prohibited_or_sensitive_path`; no validated proposal; `review_required` |
| 5174 | Allowlisted path `facts.vehicle_model` but a quote absent from the current message | Rejected with `evidence_quote_not_found_in_current_message`; no validated proposal; `review_required` |
| 5175 | Two identical valid proposals for `facts.test_marker` | One candidate retained; second recorded as `duplicate_proposal` in `duplicate_noops`; no second update |
| 5176 | Restored baseline Product + Service fixture after all validator tests | Execution success; response complete; Guard=passed; Delta=no_change; default fixture restored |

The synthetic test injection is a local property of the manual-only fixture and is consumed only by the candidate builder; it is not sent into the Answer Core context and creates no external write. The test selector is saved as `baseline` in the final draft. These executions are n8n execution IDs, not official TEST_INDEX/T-series acceptance IDs.

## 9. Final workflow re-read after validator tests — 2026-11-20

- Pilot latest draft: `60dc2283-3060-4215-bad3-f8fa330b52da`; 20 nodes / 5 groups; exactly one Manual Trigger; `active=false`, `activeVersionId=null`; fixture selector = `baseline`.
- No nodes matching Google Sheets, PostgreSQL, Qdrant, HTTP Request, Webhook, Execute Workflow, Data Table, Provider/Bale or Send were found in the final graph.
- Main `bale_crm 2`: `29891f5a-6702-43e5-a485-e6567da7a465`; 79 nodes; `active=false`, `activeVersionId=null`; unchanged.
- The separate mandatory response status protocol is documented in `CHAT_RESPONSE_STATUS_PROTOCOL.md` and linked from the repository README and session/current/next pointers. See its separate protocol commit / README/pointer commits.
