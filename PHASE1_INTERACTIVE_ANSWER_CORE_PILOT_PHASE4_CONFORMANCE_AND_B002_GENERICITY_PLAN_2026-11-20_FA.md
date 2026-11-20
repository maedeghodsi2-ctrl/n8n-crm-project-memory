# تطبیق پایلوت Answer Core با قرارداد مشترک Phase 1 + Phase 4 و برنامه آزمون کسب‌وکار دوم

**تاریخ:** 2026-11-20  
**نوع سند:** بازبینی ایستا + برنامه اجرایی محدود؛ بدون تغییر ورکفلو، منبع، schema یا مجوز  
**مرجع معماری:** `PHASE1_PHASE4_CANONICAL_SHARED_RUNTIME_CONTRACT_V1_FINAL_2026-11-18.md`  
**مرجع تطبیق ورکفلو اصلی:** `PHASE1_PHASE4_MAIN_WORKFLOW_SHARED_CONTRACT_STATIC_RECONCILIATION_2026-11-17.md`  
**مرجع داده آزمایشی:** `CRM_Test_Data_Pack_V2.xlsx` — بسته داده ساختگی، نه schema فیزیکی یا منبع عملیاتی

## 1. جمع‌بندی اجرایی

پایلوت فعلی از نظر اثبات بخش اصلی پاسخ‌سازی پیشرفت کرده است: شش نقش Answer Core، context محدود، انتخاب شواهد، Guard قطعی، پیشنهادهای Candidate-only برای CRM و خروجی تعاملی تست وجود دارند. اما این پایلوت هنوز **نسخه عمومی و چندکسب‌وکاری Answer Core نیست**؛ یک harness آزمایشی متصل به منبع A001 خودرو است.

قرارداد مشترک مصوب Phase 1 + Phase 4 همچنان همان معماری مبناست: یک bundle مستقل برای هر Business_ID از templateهای مشترک، شش نقش Answer Core مشترک، adapterهای versioned برای هر کسب‌وکار/دامنه، و جدا بودن Business Config از Source Binding/Authorization، Customer State و Provider/Outbox. این سند معماری تازه‌ای تعریف نمی‌کند و schemaهای باز Phase 4 را نهایی فرض نمی‌کند.

مهم‌ترین گام بعدی برای اثبات genericity، ساخت یک adapter آزمایشی مستقل بر پایه داده ساختگی کسب‌وکار دوم B002 (کافه، de-DE، EUR) است؛ نه افزودن استثناهای بیشتر به parser خودرویی A001. این adapter باید قبل از اتصال به مدل بتواند فیلدهای متفاوت A001 و B002 را به شواهد canonical تبدیل کند.

## 2. وضعیت زنده‌ای که این تطبیق بر آن انجام شده

### پایلوت جداشده
- Workflow: `TEMP - Answer Core Interactive Pilot (Read-only / No Send)`
- ID: `SOCV6GS0ZXJKUJTj`
- Draft: `9265bd32-6dc1-491d-aed9-637f0aa455e5`
- 27 nodes؛ `active=false`؛ `activeVersionId=null`
- Triggerها: Manual Synthetic Pilot Trigger و Pilot Message Form
- منابع متصل: فقط تب ثابت Product با 20 ردیف و تب ثابت Services با 50 ردیف از A001؛ read-only
- داده مشتری: فقط سناریوهای ساختگی درون workflow؛ بدون خواندن ردیف واقعی Customer_State یا CRM_Final
- خروجی: `crm_state_saved=false` و `message_sent=false`
- 9 نود Code بعد از آخرین تغییر Guard از نظر syntax بررسی شده‌اند. تست مستقیم بلوک Guard برای وعدهٔ حافظهٔ آینده پاس شده، اما اجرای end-to-end جدید به‌دلیل محدودیت TPD در Groq هنوز تکمیل نشده است.

### ورکفلو اصلی
- `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`
- 79 nodes؛ version `29891f5a-6702-43e5-a485-e6567da7a465`
- inactive/unpublished و بدون تغییر

## 3. تطبیق با قرارداد canonical

وضعیت‌ها: **پوشش جزئی** یعنی یک رفتار آزمایشی وجود دارد اما قرارداد کامل/مرجع authoritative هنوز اجرا نشده؛ **موقت** یعنی فقط برای harness مجاز است؛ **باز/پیاده‌نشده** یعنی نباید production-ready تلقی شود.

| قرارداد مشترک | وضعیت پایلوت فعلی | شکاف/قاعده ادامه |
|---|---|---|
| Business Identity + Lifecycle | موقت: یک workflow آزمایشی ثابت برای A001؛ هیچ انتخاب tenant از پیام کاربر وجود ندارد | Business_ID باید در نسخه نهایی از deployment/control-plane binding معتبر بیاید؛ نام workflow و داده ورودی، مجوز tenant نیستند |
| Business Profile + Behavior Config | پوشش جزئی: بخشی از tone و رفتار در fixture/prompt قرار دارد | هنوز snapshot نسخه‌دار و تأییدشده Config مصرف نمی‌شود؛ legacy config نباید بی‌واسطه به schema نهایی تبدیل شود |
| Resource Binding + Authorization | موقت: دو Google Sheets tab ثابت و credential ثابت برای تست read-only | این مسیر فقط استثنای دقیق همین پایلوت است؛ field mapping یا Data_Sources alias مجوز خواندن، tab ID یا credential ایجاد نمی‌کند؛ C1 resolver پیاده نشده |
| Generic domain capability | پوشش جزئی: Product/Service و تفکیک domain در درخواست موجود است | parser `Connected Pilot Fixture` هنوز منطق خودرو، Peugeot و grade روغن را دارد؛ domain selection باید از قرارداد دامنه و field mapping بیاید، نه شاخه‌های صنعت |
| Source Evidence | پوشش جزئی: رکوردهای allowlistشده و کنترل عدم استفاده از قیمت/موجودی/Availability در context | source_binding_ref، snapshot/revision، exact field provenance، freshness و coverage کامل به قرارداد نهایی متصل نیست |
| Money Unit + Verified Price Fact | fail-closed در پایلوت: Price/Inventory و Service Availability وارد context مدل نمی‌شوند | رشته EUR یا تومان در یک ردیف/locale، اثبات denomination نیست؛ قیمت فقط با profile نسخه‌دار، منبع مجاز و verification evidence قابل ارائه است |
| Customer Context Snapshot | موقت: سناریوهای ساختگی، prior item و correction؛ بدون ردیف مشتری | هویت canonical و کلید ترکیبی Business_ID + Channel + Channel_Account_ID + Platform_User_ID → Customer_ID و حداکثر پنج exchange پذیرفته‌شده هنوز adapter نشده‌اند |
| Six-role Answer Core | پوشش خوب در harness: شش نقش و projectionهای جداگانه حاضرند | حفظ شش نقش؛ تغییرات صنعت‌ویژه به adapter/domain contract محدود بماند |
| Guarded Response Result | پوشش جزئی: answer/status/covered/unresolved/evidence و guard status تولید می‌شود | schema نسخه‌دار canonical، eligibility مستقل outbound و linkage به response batch/evidence refs کامل نشده |
| Customer State Delta | پوشش جزئی: Candidate-only، allowlist، provenance/evidence quote، suppression و conflict/review موجود است | هنوز commit نشده؛ schema/state_version و هویت/event معتبر باید طبق قرارداد تکمیل شوند؛ Candidate هرگز state ذخیره‌شده نیست |
| Atomic State + Event + Response + Outbox | باز/پیاده‌نشده | یک API/DB transaction با idempotency، payload hash، state_version CAS و receipt لازم است؛ چند node یا Sheet update جایگزین transaction نیست |
| Outbound Intent + Provider Acceptance | باز/پیاده‌نشده | Answer Core فقط response result می‌سازد؛ ارسال باید در Outbox/dispatcher مجزا با provider evidence انجام شود |

## 4. دلیل انتخاب B002 به‌عنوان آزمون genericity

فایل `CRM_Test_Data_Pack_V2.xlsx` یک بستهٔ ساختگی 13-tab است و صراحتاً می‌گوید داده‌ها synthetic هستند، schema فیزیکی production نیستند و نباید روی تب‌های اصلی overwrite شوند. در آن دو کسب‌وکار با دامنه و واحد متفاوت وجود دارد:

- A001: اتوسرویس، fa-IR، Asia/Tehran، تومان، Bale.
- B002: Kiez Café Demo، نوع cafe، de-DE، Europe/Berlin، EUR، webchat.

B002 یک آزمون معنی‌دارتر از اضافه کردن محصولات خودرویی دیگر است، چون همان قابلیت‌های Product/Service/CRM را در زمینهٔ کافه و زبان دیگر دارد. در عین حال، fixture به‌تنهایی اجازهٔ اتصال منبع یا نقل قیمت واقعی نمی‌دهد.

### فیلدهای B002 که باید map شوند

**Product source**
- شناسه: `Product_ID`
- نام: `Product_Name`
- دسته: `Category`
- variant/spec: `Variant_or_Spec`
- توضیح: `Description`
- قیمت و واحد اعلام‌شده در fixture: `Price`, `Price_Currency_Unit`
- وضعیت موجودی و تعداد: `Stock_Status`, `Stock_Qty`

**Service source**
- شناسه: `Service_ID`
- نام: `Service_Name`
- دسته: `Category`
- مدت: `Duration_Value`, `Duration_Unit`
- وضعیت دسترسی: `Availability_Status`
- قیمت/واحد: `Price`, `Price_Currency_Unit`
- یادداشت/شرط: `Prerequisites_or_Notes`

این تفاوت نام فیلدها باید با یک adapter مبتنی بر field mapping حل شود؛ نه با افزودن نام‌هایی مانند Coffee یا Cake به parser خودرو. به‌خصوص:
- `Availability_Status=unknown` با `unavailable` یکی نیست.
- Duration خالی، صفر نیست.
- برای `Pre-order cake box` مقدار 24 hours در fixture **lead time** است، نه مدت انجام سرویس؛ نباید به `service_duration` map شود.
- مقدار `EUR` در یک ستون به‌تنهایی Money Unit Profile تأییدشده نیست و قیمت نباید صرفاً به‌خاطر وجود آن منتشر شود.
- `Seasonal Cake Box` دارای stock status برابر unknown است؛ نباید به موجود یا ناموجود تبدیل شود.

### هویت و سابقه مشتری B002
- شناسه platform برابر `777001` هم در A001 و هم در B002 استفاده شده است.
- نگاشت صحیح در fixture بر اساس مجموعهٔ `Business_ID + Channel + Channel_Account_ID + Platform_User_ID → Customer_ID` است، نه Platform_User_ID تنها.
- B002 شامل purchase eventهای جداگانه با statusهای completed، refunded و pending است. فقط eventهای معتبر با status متناسب می‌توانند purchase history را اثبات کنند؛ legacy summary مثل Last_Purchase یا Purchase_Count رویداد authoritative نیست.
- بستهٔ داده 24 exchange کامل و یک exchange ناقص دارد؛ نمونهٔ C-A001-001 برای last-five باید turnهای 002 تا 006 را برگرداند و turn ناقص 007 و inbound جاری را وارد recent accepted turns نکند.
- بستهٔ داده 18 مورد در `V2_Adapter_Fixture_Pack` دارد. این‌ها fixtureهای قرارداد/adapter هستند، نه نتیجهٔ پاس شدن اجرای runtime.

## 5. قانون field mapping و منبع

Adapter آزمایشی باید فقط **فیلدهای canonical** را به شش نقش بدهد. نمونهٔ نگاشت پیشنهادی برای harness (نه schema production):

| Canonical مفهوم | منبع A001 فعلی | منبع B002 fixture |
|---|---|---|
| product.record_id | `Product_ID` | `Product_ID` |
| product.name | `Name` | `Product_Name` |
| product.category | `Category` | `Category` |
| product.variant | `Specification` | `Variant_or_Spec` |
| product.description | `Description` | `Description` |
| service.record_id | `Service_ID` | `Service_ID` |
| service.name | `Name` | `Service_Name` |
| service.duration.value | `Duration` (فقط اگر معنی آن در منبع روشن باشد) | `Duration_Value` |
| service.duration.unit | نیازمند بررسی معنای داده | `Duration_Unit` |
| service.availability | در پایلوت فعلی به مدل داده نمی‌شود | `Availability_Status` |
| price.amount / price.unit | به‌عمد خارج از context فعلی | `Price` / `Price_Currency_Unit`؛ فقط پس از Money Unit verification |

این table صرفاً نشان می‌دهد adapter کجا لازم است؛ هیچ‌یک از این نام‌ها به‌تنهایی schema یا permission نهایی را تصویب نمی‌کند. `Domain_Configs` و `field_mappings` فقط معنای منطقی/تبدیل فیلد را تعیین می‌کنند؛ Source Binding جداگانه منبع فیزیکی، principal، credential، fields و operations مجاز را کنترل می‌کند.

## 6. آزمون محدود بعدی — بدون گسترش نامحدود

تا قبل از بازگشت سهمیه Groq، کار بعدی فقط ساخت/تست adapter با fixture است و LLM call لازم ندارد. ترتیب:

1. **B002 field normalization:** چهار Product و چهار Service B002 را به شکل canonical map کن؛ نبود/unknown/false/zero/empty را بدون تبدیل معنایی حفظ کن.
2. **Service semantics:** سه کنترل: Catering با duration/availability نامعلوم؛ Workshop با status=unavailable؛ Cake pre-order با lead time=24h که service duration نیست.
3. **Product semantics:** House Blend و Reusable Cup باید به‌عنوان product شناسایی شوند؛ Seasonal Cake Box با stock unknown نباید in_stock یا out_of_stock فرض شود.
4. **Money Unit:** چون B002 صرفاً مقدار EUR را در synthetic source نشان می‌دهد و evidence/profile مستقل متصل نشده، درخواست قیمت در adapter فعلی باید fail-closed باشد. تست موفقیت قیمت فقط پس از افزودن یک money-unit evidence fixture مستقل و معتبر به harness مجاز است.
5. **Tenant identity:** همان Platform_User_ID=777001 در A001 و B002 باید دو Customer_ID و دو context مجزا بدهد؛ هیچ history از tenant دیگر عبور نکند.
6. **Purchase history:** completed، refunded و pending باید متمایز باشند؛ legacy snapshot به transaction تبدیل نشود.
7. **Recent turns:** پنج exchange کامل آخر انتخاب شوند؛ incomplete و current inbound از recent accepted turns حذف شوند.
8. **German response contract:** پس از تکمیل adapter، فقط یک اجرای مدل در صورت موجود بودن quota برای سؤال House Blend و یک سؤال سرویس کافه؛ prompt همان شش نقش باقی بماند و فقط locale/context عوض شود.

این مجموعهٔ اولیه عمداً محدود است. پس از پاس شدن این adapter/regression، سراغ افزودن trigger/channel واقعی یا persistence نمی‌رویم؛ ابتدا نتیجه و شکاف‌های واقعی را ثبت می‌کنیم.

## 7. مواردی که هنوز مجاز یا آماده نیستند

- اجرای C1 Resource Reader/Source Binding عمومی، ساخت Registry یا تغییر Crosswalk.
- اتصال مستقیم `V2_Adapter_Fixture_Pack` به Google Sheets تولیدی یا جایگزینی تب‌های اصلی.
- خواندن ردیف‌های واقعی Customer_State یا CRM_Final.
- فعال‌سازی یا نوشتن Google Sheets/CRM/PostgreSQL/Qdrant.
- استفاده از EUR/تومان از locale، profile ناقص یا فیلد منبع بدون money-unit evidence برای پاسخ قیمت.
- اتصال Guard به send provider، انتشار workflow یا فعال‌سازی main.
- فرض اینکه Candidate به معنی persisted state، خرید قطعی، سفارش، رزرو، پرداخت یا تحویل است.

## 8. ترتیب ادامه

1. ساخت adapter canonical field mapping در یک harness ایزوله با دادهٔ V2 B002؛ بدون منبع زنده و بدون LLM.
2. اجرای assertionهای ثابت بخش 6 و ثبت نتیجهٔ هر مورد.
3. پس از quota مناسب، اجرای دو سؤال آلمانی با همان شش نقش؛ در صورت خطای quota، مدل/credential را بدون سیاست مصوب تعویض نکن.
4. بررسی نتیجه و تصمیم فنی درباره اتصال adapter به پایلوت؛ نه بازنویسی شش نقش.
5. ادامهٔ مسیر Customer State / Outbox فقط پس از عبور از identity، authorization و transaction gates canonical.

**نتیجه:** پایلوت فعلی برای اثبات منطق پاسخ در سناریوهای A001 مفید است، اما هنوز generic نیست. مسیر کم‌ریسک و سریع برای اثبات عمومی‌بودن، adapter مشترک و آزمون B002 است؛ نه branchهای صنعتی بیشتر در همان parser.

## 9. First B002 adapter run — execution 5261

The standalone B002 adapter harness has been created and run as a two-node manual workflow. Execution 5261 succeeded with 12/12 assertions PASS. It uses a fixed embedded synthetic fixture and no credentials or external access.

The run verified tenant-scoped source filtering even with A001 decoy rows in mixed input, B002 product field normalization, preservation of unknown stock, distinction between unknown/unavailable service status, separation of duration from pre-order lead time, fail-closed price display without verified Money Unit evidence, composite identity isolation for a repeated platform user ID, purchase status distinctions and selection of the last five complete historical exchanges. Unverified price/stock/currency fields are absent from the model-facing projection.

This is a focused deterministic adapter test, not a full run of all 18 adapter fixtures and not a live B002 Google Sheets connection. The A001 pilot remains a separate 27-node inactive workflow; main bale_crm 2 remains untouched and inactive. No customer reads/writes, DDL, Qdrant, Groq or provider/send calls occurred.
## 10. Config-driven mapper follow-up — execution 5263

The B002 harness has moved from direct column mapping to a generic reusable mapping function. A synthetic per-business field_mappings object supplies different input-column names for A001 and B002; one function maps both to a canonical Product/Service projection. The explicit missing-mapping test is fail-closed, and the Business_ID filter rejects missing tenant binding before filtering.

Execution 5263 succeeded with 14/14 assertions. A001 decoy catalog rows were included in the mixed input and did not cross into B002. Existing checks still prove that unknown inventory is not converted to zero, unknown service access differs from unavailable, 24-hour preorder time is not service duration, EUR alone does not authorize price display, completed/refunded/pending events stay distinct, and only the last five complete exchanges are selected.

Scope remains synthetic: the mappings are embedded examples, not live Config Engine/registry lookup or Source Binding authorization. The test does not claim all 18 adapter fixtures have passed. Both test workflow and A001 Answer Core pilot are inactive; main bale_crm 2 remains untouched.
## 11. Customer Context Adapter → Answer Core Context integration — execution 5287

The standalone test workflow now has 3 nodes: Manual CRM Customer Context Test Trigger, CRM Customer Context Adapter + 18 Fixture Assertions, and Answer Core Build Answer Context + Projection Assertions. The final Code node contains the exact Build Answer Context code copied from the A001 Answer Core pilot and wraps it for all accepted synthetic fixtures.

Execution 5287 passed 18 CRM fixtures / 523 assertions and 14 accepted Answer Core contexts / 266 assertions. The 4 rejected/blocked contexts are intentionally not projected. All 14 accepted contexts produced `answer-context/0.1.0`; the context budget policy passed with serialized sizes from 3,214 through 4,556 characters.

Verified projection includes A001 fa-IR and B002 de-DE config, Customer Context field mapping, recent turns, summaries, opt-out/contact preference, delivery lifecycle, no implicit product/service retrieval, and context budget enforcement. Canonical identity stays in `customer.context.metadata.identity_scope` (Business_ID, Customer_ID, Channel, Channel_Account_ID, Platform_User_ID, Identity_Binding_ID), while the existing Answer Core `customer.user_id` continues to carry Platform_User_ID.

No LLM, live data, credential, Sheets/CRM/Postgres/Qdrant write, provider send, activation or publication was involved. This establishes compatibility of the synthetic adapter projection with the current Build Answer Context interface; it does not authorize C1/Source Binding or real customer-row access.
## 12. B002 catalog domain smoke tests through Answer Context — execution 5290

Latest execution 5290 passed 18/18 CRM adapter fixtures (523/523 assertions) and 16/16 downstream Answer Context inputs (310/310 assertions). The 16 inputs include 14 accepted Customer Context fixtures and two additional source-backed synthetic catalog requests for B002.

The product smoke requests only `product`: House Blend Coffee is mapped from `Product_Name` to canonical Name and `Variant_or_Spec` to Specification (`250g`). The service smoke requests only `service`: Coffee Workshop has Availability=`unavailable` and Duration=`90 minutes`. Unverified price/currency/stock/inventory data is intentionally absent from the model-facing context.

The exact A001 pilot Build Answer Context Code runs on both B002 requests under locale de-DE and passes its context budget guard. Customer identity remains split correctly between provider Platform_User_ID and canonical identity_scope (Business_ID, Customer_ID, Channel, Channel_Account_ID, Identity_Binding_ID).

This verifies adapter-to-Answer-Context contract compatibility only. No six-role Groq model execution, B002 live Google Sheets binding, real customer access, persistence, Qdrant, provider send, activation or publication occurred. The newest future-memory Guard still lacks fresh end-to-end LLM verification due Groq TPD.
## 11. Final context-chain contract test — execution 5296

The isolated four-node CRM Adapter harness now executes three code stages from the live A001 Answer Core pilot: Build Answer Context, Build Response Planning Context, and Build Response Writer Context.

Execution 5296 passed:
- 18 Customer Context fixtures / 523 assertions.
- 17 accepted input projections through Build Answer Context / 334 assertions.
- 3 B002 German product, service and combined-domain scenarios through Planning + Writer Context / 46 assertions, using mocked agent JSON rather than actual LLM calls.

The combined B002 scenario carries P-B-001 and S-B-003 in their own domains; the product retains its 250g variant and the service retains `unavailable` and `90 minutes`. No price/currency amount, stock or inventory reaches the Writer Context. Both one-domain cases omit the other domain rather than adding unrelated rows. Planning/Writer context budgets passed.

This is a structural integration test only. It does not validate actual six-role LLM reasoning or German final-answer quality, does not connect B002 live Sheets or Customer_State, and does not test final Guard or send. No real customer reads/writes, persistence, Qdrant or provider calls. The isolated test workflow remains inactive; A001 pilot and main `bale_crm 2` remain inactive/unpublished.
## 13. Planning + Writer Context integration (mocked role outputs) — execution 5298

The final standalone 4-node harness now runs: CRM Customer Context Adapter → exact A001 Build Answer Context code → exact current Build Response Planning Context and Build Response Writer Context code using deterministic synthetic role-output mocks.

Execution 5298 succeeded. Adapter: 18 fixtures / 523 assertions PASS. Answer Context: 17 inputs / 334 assertions PASS. Planning + Writer: 3 B002 scenarios / 46 assertions PASS.

The B002 cases are product-only, service-only and combined product+service. The combined request retains exactly product and service, selecting Product P-B-001 and Service S-B-003. Product Name/Specification and service Availability/Duration/Source_Ref survive into Writer Context. Price/currency/amount and stock/inventory stay out of the source evidence. Writer context sizes are 6,780 / 6,877 / 8,397 characters.

Important: the role outputs are synthetic deterministic mocks. This validates the current Planning/Writer context code and source filtering, but does not verify real LLM reasoning or generated-answer quality. No credentials, network, live customer/source reads, writes or provider actions occurred.
## 12. Full synthetic no-I/O pipeline — execution 5307

The isolated contract harness now runs the CRM adapter, the exact A001 Answer Context/Planning Context/Writer Context code, the exact Response Guard code, and the exact CRM State Delta Candidate code with controlled synthetic inputs.

Execution 5307 passed all stages: Adapter 523/523; Answer Context 334/334; Planning/Writer Context 46/46; Guard integration 3/3; Guard persistence-claim contract 8/8 across 6 cases; Delta Candidate 8/8 across 3 scenarios.

The Delta Candidate tests show: an explicit durable negative preference may produce a customer-reported `candidate_only` proposal; a transient product request is suppressed and produces no durable preference change; and explicit purchase intent produces a `buying_signals` candidate only. Every case keeps persistence attempted/persisted false. The Guard blocks future-memory promises without a successful receipt and allows current-conversation-only wording.

All of this is synthetic and no-I/O; agent outputs are deterministic mock inputs. It does not replace a real six-role LLM/Form execution. Groq TPD is still the remaining execution blocker for model-level verification. The 7-node test workflow and 27-node A001 pilot remain inactive; main `bale_crm 2` remains unchanged and inactive.
## 14. Guard and CRM State Delta Candidate gate — execution 5308

The standalone inactive synthetic harness now contains seven nodes and executes the complete deterministic chain. Execution 5308 passed: Adapter 523/523, Answer Context 334/334, Planning/Writer mocks 46/46, full Response Guard 4/4, receipt-claim block 8/8, and CRM Delta Candidate builder 8/8.

The full Guard test confirms future-memory claims are blocked without a success receipt even if the CRM Question Prioritizer emits no candidate. Current-conversation-only statements stay unchanged. A synthetic success receipt lets the claim pass in that unit case, but no real persistence action occurs.

The CRM Delta builder accepts an explicit durable negative preference as candidate_only, suppresses a one-off/transient preference, and records an explicit purchase intent as a buying_signals candidate. All are non-persistent proposals: attempted=false and persisted=false.

Groq E2E remains blocked by the organization-level GPT-OSS-120B TPD limit documented in execution 5259 (200,000 daily limit, 197,054 used, 2,984 requested). Role-named alternative credentials are present, but model discovery returned verified=false; no credential mapping was changed. The synthetic run does not verify LLM reasoning or generated answer quality.
## 13. Revalidation of latest 7-node harness draft — execution 5320

Latest draft `f379f47e-3b47-448b-90ce-b36c65b33218` of workflow `t96SgIGIbTQutYC1` was re-executed as 5320 and succeeded. Final checks: Adapter 523/523, Answer Context 334/334, Planning/Writer 46/46 (three mocked B002 scenarios), Guard 4/4, Guard receipt contract 8/8 across six cases, and Delta Candidate 8/8 across three cases.

This is the current verified draft, replacing earlier execution 5307 as the newest checkpoint. It remains inactive with no credentials. No actual LLM calls or source/customer read/write occurred; real six-role testing is still pending Groq quota. A001 Answer Core pilot and main `bale_crm 2` remain inactive/unpublished and unchanged.