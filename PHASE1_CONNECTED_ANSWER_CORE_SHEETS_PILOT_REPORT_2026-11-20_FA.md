# گزارش پایلوت تعاملی Answer Core با Google Sheets — 2026-11-20

**وضعیت:** پایلوت تعاملی Form-based و Connected Read-only در n8n با اجرای موفق تست‌های Product، Service و سناریوهای ساختگی Customer State بررسی شده است؛ ورکفلو اصلی دست‌نخورده و غیرفعال باقی مانده است.

## 1. تصمیم معماری ثبت‌شده از طرف مالک پروژه

- هر کسب‌وکار Google Account و فضای اطلاعاتی مستقل خودش را دارد؛ منبع مشترک بین کسب‌وکارها در مدل راه‌اندازی عادی فرض نمی‌شود.
- در راه‌اندازی اولیه، اپراتور/تیم ما فایل و تب‌های دقیق را انتخاب و به ورکفلو همان کسب‌وکار متصل می‌کند؛ runtime قرار نیست فایل یا Credential را حدس بزند.
- نام‌های نمایشی فایل‌ها و منابع می‌توانند از مشخصات کسب‌وکار تولید شوند؛ شناسهٔ داخلی Business_ID ثابت و مستقل از نام شرکت باقی می‌ماند.
- Credential به‌صورت ثابت به ورکفلو/adapter همان کسب‌وکار متصل می‌شود؛ انتخاب پویا و arbitrary Credential ID از داده، caller یا LLM ممنوع است.
- این تصمیم، کارهای فنی متعارف را به engineering واگذار می‌کند و نیاز به پرسش تکراری دربارهٔ همان انتخاب‌های قبلی را حذف می‌کند.

## 2. اجرای انجام‌شده

ورکفلو آزمایشی مستقل:

- Name: `TEMP - Answer Core Interactive Pilot (Read-only / No Send)`
- Workflow ID: `SOCV6GS0ZXJKUJTj`
- Current version at checkpoint: `11405eea-ec61-4bba-95d4-a5a9e13325d2`
- 27 nodes; one Manual Trigger plus one Form Trigger; inactive and unpublished. The Form Trigger accepts a free-text customer message and a synthetic customer-scenario choice.
- URL: https://desktop-60tp8ff.tail10f800.ts.net/workflow/SOCV6GS0ZXJKUJTj

دو نود Google Sheets به شکل read-only و با Credential ثابتِ متصل به این پایلوت اضافه شد:
- Product tab: خواندن 20 ردیف در اجرای موفق نهایی.
- Services tab: خواندن 50 ردیف در اجرای موفق نهایی.

مسیر متصل داده‌های غیرضروری را به Answer Core نمی‌فرستد:
- Product: فقط Product_ID، Name، Category، Brand، Car و Description.
- Service: فقط Service_ID، Name، Category، Car، Related_Product، Specification، Duration و Description.
- Price، Inventory و Availability از context مدل حذف شده‌اند.
- ردیف‌های Customer_State و CRM_Final در این پایلوت خوانده نشده‌اند.
- داده‌های منتخب کاتالوگ برای تحلیل به Groq فرستاده می‌شوند؛ دادهٔ مشتری یا قیمت/موجودی در این تست ارسال نشده است.

## 3. اصلاحات ناشی از اجرای واقعی

- اجرای 5206 نشان داد نود Services به‌ازای هر ردیف Product دوباره اجرا می‌شد؛ با `executeOnce=true` اصلاح شد تا تب خدمات فقط یک بار خوانده شود.
- اجرای 5208 تکرار ناشی از اجرای چندباره و فیلتر بیش‌ازحد گسترده را آشکار کرد؛ خواندن و فیلترها محدود شدند.
- فیلتر نهایی فقط رکوردهای منطبق با پژو 206 و 5W-30 را برای Product و سرویس تعویض روغن موتور همان خودرو/مشخصات را برای Service انتخاب می‌کند.
- اجرای 5212 نشان داد تفاوت دو نام/برند در دو رکورد مستقل نباید به‌عنوان تناقض همان رکورد تعبیر شود؛ ورودی تست صریحاً درخواست فهرست گزینه‌های مستقل می‌کند.
- اجرای 5214 پس از افزودن قاعدهٔ زبانی Writer و اصلاح deterministic Guard، پاسخ را با عبارت خنثی «گزینه‌های ثبت‌شده» تولید کرد؛ عبارت ambiguous «موجود برای ...» دیگر استفاده نمی‌شود، مگر آنکه Inventory صریح و cite شده باشد.

## 4. شواهد تست

### Connected baseline — execution 5214

- Status: SUCCESS.
- Product rows read: 20; Service rows read: 50.
- Matching Product records: 2 — IDs 1001 and 1006.
- Matching Service record: 1 — ID 2001.
- Product Evidence coverage: 2/2; Service Evidence coverage: 1/1.
- Response Strategy: complete; unresolved requests: none.
- Response Writer: complete.
- Final Guard: passed.
- CRM Delta node produced a candidate-only result; no persistence or CRM write took place.

نمونهٔ پاسخ نهایی:

> گزینه‌های ثبت‌شده برای روغن 5W-30 مناسب پژو 206 عبارتند از: روغن سنتتیک مخصوص پژو 5W30 206 (برند توتال) و روغن موتور 206 5W30 (برند الف). مدت زمان سرویس تعویض روغن موتور برای پژو 206 30 دقیقه است.

### Negative missing-attribute regression — execution 5210

در این تست، سؤال دربارهٔ قیمت، موجودی و Availability بود، اما این فیلدها عمداً از context مدل حذف شده بودند:

- Answer status: `unable_to_verify`.
- Guard: `review_required`.
- درخواست‌های unresolved: price، stock و service_availability.
- هیچ قیمت، موجودی یا وضعیت خدمت حدس زده نشد.

## 5. مرزهای عدم‌تغییر

- `bale_crm 2` (ID `5JoiNHqrA5YFLnYS`) پس از بررسی مجدد همچنان 79 node، version `29891f5a-6702-43e5-a485-e6567da7a465`، inactive و unpublished است؛ هیچ تغییری در آن انجام نشد.
- پایلوت مستقل نیز inactive و unpublished باقی مانده است.
- هیچ Google Sheets write، CRM write، Customer_State/CRM_Final read، PostgreSQL/DDL/role/grant، Qdrant operation، Provider/Bale call، webhook receive/send یا deployment انجام نشد.
- مسیر قدیمی Product/Service Indexer و Qdrant تغییر نکرده است.
- مسیر synthetic regression قبلی در همین پایلوت حفظ شده و با mode selector قابل انتخاب است.
- هشدار canvas با 8 top-level boxes بعد از collapse، از قبل موجود و غیرمسدودکننده است؛ اجرای workflow با موفقیت پایان یافت.

## 6. ادامهٔ امن بعد از Stage 2

1. گسترش تست‌های چندنوبتی Customer State با پروفایل‌های ساختگی و بررسی حفظ اطلاعات شناخته‌شده، اصلاح تعارض‌ها، شکایت و اولویت‌بندی سؤال‌ها.
2. اضافه‌کردن سناریوهای بیشتر برای دامنه‌های عمومی، پرسش‌های ترکیبی و ویژگی‌های فاقد منبع؛ هر ادعای قیمت/موجودی/Availability باید همان‌طور که اکنون هست به evidence صریح وابسته بماند.
3. طراحی جداگانهٔ مسیر تراکنشی Customer State (نسخه، idempotency، conflict handling و receipt) قبل از هرگونه ذخیرهٔ واقعی؛ Candidate فعلی هرگز معادل persistence نیست.
4. بررسی مجدد C1/منبع فقط در محدودهٔ دقیق مالکیت و مجوزهای مصوب؛ این پایلوت مجوز عمومی Source Reader یا تغییر Crosswalk ایجاد نمی‌کند.

هیچ activation، انتشار عمومی فرم، ارسال پیام یا ذخیرهٔ CRM بخشی از این مرحله نیست.

## 7. Interactive Form + Synthetic Customer Context — Stage 2

**Current workflow**
- Name: `TEMP - Answer Core Interactive Pilot (Read-only / No Send)`
- ID: `SOCV6GS0ZXJKUJTj`
- Current draft: `f4d4997b-094c-4a3d-a380-225330767d9b`
- 27 nodes; Manual Synthetic trigger and Form Trigger; inactive/unpublished.
- Test form fields: `message` (required textarea), `customer_scenario` (required dropdown).
- Form output projection returns only answer, answer status, Guard status, unresolved requests, synthetic customer-context marker, CRM candidate status and explicit `crm_state_saved=false` / `message_sent=false`.

**Synthetic Customer State scenarios**
- New synthetic customer.
- Returning synthetic customer with known Peugeot 206 fact and a recent turn.
- Synthetic open complaint; no real order or case lookup is connected.
- Synthetic stored Peugeot 206 with a new Peugeot 207 correction proposal.
- No actual Customer_State or CRM_Final rows are read.

**Verified executions**
- 5216 — returning synthetic customer: prior Peugeot 206 fact recognized as already known; CRM Question Prioritizer returned `ask_now=null`, so the system did not ask for the vehicle again.
- 5218 — complaint follow-up: after a false-promise regression was found, Writer and Guard were tightened. Final answer clearly states order status/follow-up is not connected; `unable_to_verify`, unresolved `order_status_follow_up`, Guard `review_required`. No follow-up was claimed.
- 5220 — service-only query for engine oil change on Peugeot 206: Product domain skipped, gearbox service excluded, service records 2001/2002 retained, 30-minute answer, complete, Guard passed.
- 5221 — form input for 10W40: only Product 1004 (Castrol) selected; final form projection returned the answer and explicit no-save/no-send flags.
- 5222 — price + inventory query for Product 1004: Price and Inventory absent from model context; both preserved as unresolved; answer partial, Guard review_required; no fabricated amount or stock.
- 5224 — existing Peugeot 206 corrected to Peugeot 207: candidate conflict marked `review_required` / `manual_review`; no persisted change. The Writer no longer claims profile update.
- 5226 — combined 5W30 Products + engine oil service: Product IDs 1001/1006 and Service ID 2001; complete answer; Guard passed. Persian-digit evidence quote normalization prevents a false rejection.
- 5227 — explicit statement “my car is Peugeot 206”: extracted `facts.vehicle_model` proposal; `candidate_ready`; Persian-digit quote validated; `persistence.attempted=false`, `persisted=false`.

**Source / capability boundaries**
- Every form execution reads Product and Services once using the fixed static credential; no real customer rows are read.
- Product Price/Inventory and Service Availability remain excluded from the model context.
- Order-status lookup, customer-case follow-up, Customer State read/write, booking and message send capabilities are explicitly disabled in this pilot.
- No Google Sheets writes, CRM persistence, PostgreSQL/DDL/permission changes, Qdrant operation, Provider/Bale call or deployment occurred.
- The test form is not a production URL: the workflow remains inactive/unpublished. Use the Form Trigger's test mode in the n8n editor to manually test.
- A pre-existing non-blocking canvas warning remains: 10 top-level boxes with all groups collapsed. The executions above completed successfully.

This stage verifies editable query input, fixed-source read-only retrieval, synthetic customer-state handling, guarded response generation and candidate-only CRM extraction. It does not verify real customer-row access, transactional persistence, public form deployment or end-to-end messaging.


## 8. Multi-turn prior purchase and explicit override — Stage 3
- Final post-test workflow readback: draft version `da04138f-ef63-45e0-ae79-67a0c40acd48`, 27 nodes, inactive/unpublished. Main `bale_crm 2` readback remains 79 nodes, version `29891f5a-6702-43e5-a485-e6567da7a465`, inactive/unpublished.


**New synthetic scenario**
- Form option: `مشتری بازگشتی با خرید قبلی روغن 10W40 (ساختگی)`.
- Synthetic Customer State has two prior turns and one prior purchase: Product 1004, Castrol 10W40, Peugeot 206.
- The source matcher normalizes English/Persian vehicle aliases and uses an exact Product_ID filter for a genuine same-as-before request.
- No actual customer rows are read.

**Verified executions**
- 5231 — “همون روغن قبلی رو دوباره برای ماشینم معرفی کن”: Product 1004 only; known vehicle/grade/brand/purchase ID reused; `ask_now=null`; complete answer; Guard passed; a repeat-purchase signal is candidate-only; no persistence.
- 5232 — red regression before the fix: explicit new 5W30 was wrongly intersected with previous 10W40/Product 1004 and returned zero rows. This exposed that historic state must not override a current explicit choice.
- 5235 and 5236 — transient Google Sheets DNS failures (`EAI_AGAIN sheets.googleapis.com`) at the Product source node. These runs stopped before fixture/filter logic and are classified as infrastructure failures, not answer regressions.
- 5239 — after the fix: explicit new 5W30 with prior 10W40 history returned Product IDs 1001 and 1006; previous Product ID was not applied; answer complete; Guard passed; Delta no_change; no persistence.
- 5241 — same-as-before repeat after the fix: Product 1004 only; `ask_now=null`; complete; Guard passed; Delta no_change; no persistence.

**Rule established**
- If the customer asks for the same previous item and supplies no new explicit grade, resolve the previous purchase by exact Product_ID.
- If the current message supplies a new explicit grade, ignore the old Product_ID filter and use the explicit current request.
- Historical preferences remain context; they do not silently veto a new explicit request.

**Persistence / safety**
- Form results still report `crm_state_saved=false` and `message_sent=false`.
- No Sheet/CRM/PostgreSQL writes, DDL, Qdrant operations, Provider/Bale calls, activation, publication or deployment occurred.
- The PostgreSQL state-write contract remains design-only, with identity mapping, least-privilege runtime capability and isolated write authorization still unresolved.



## 10. Customer State transactional commit adapter design — design only

- Design: [PHASE1_ANSWER_CORE_CUSTOMER_STATE_COMMIT_ADAPTER_DESIGN_2026-11-20_FA.md](PHASE1_ANSWER_CORE_CUSTOMER_STATE_COMMIT_ADAPTER_DESIGN_2026-11-20_FA.md).
- Maps the current Candidate output to the PostgreSQL atomic commit boundary; defines trusted identity, idempotency/payload-hash replay, expected `state_version` CAS, event/delta journal, conflict outcomes and commit receipt.
- The design is intentionally not an implementation: no DDL, tables, functions, role/grants, runtime Postgres node or write rehearsal was created or executed.
- Blocking gates remain: trusted provider/account identity, canonical Customer_ID mapping, approved retention/event contract, least-privilege runtime role and explicit isolated-target write authorization.
- Final n8n readback at this checkpoint: interactive pilot draft `9265bd32-6dc1-491d-aed9-637f0aa455e5`, 27 nodes, inactive/unpublished. Main `bale_crm 2` remains unchanged, 79 nodes, inactive/unpublished.


## 11. Stale prior-purchase source mismatch — Stage 5

- Added form scenario `مشتری بازگشتی با خرید قبلی خارج از فهرست فعلی (ساختگی)` with a synthetic prior purchase ID 9999, absent from the current Product tab.
- Execution 5256 failed in `Connected Pilot Fixture` with `SyntaxError: Unexpected token 'else'`; root cause was a missing assignment terminator at the end of the new synthetic customer branch. The exact syntax issue was fixed.
- Execution 5258 completed successfully after the fix: Product=20 rows, Services=50 rows, previous Product_ID=9999 produced zero current Product matches. Final Guard returned `unable_to_verify` / `review_required`, unresolved `previous_oil_reference`; no other product was suggested as a substitute.
- Final form output reported `crm_state_saved=false` and `message_sent=false`.
- Latest draft readback: `9265bd32-6dc1-491d-aed9-637f0aa455e5`, 27 nodes, inactive/unpublished. Main `bale_crm 2` remains 79 nodes, `29891f5a-6702-43e5-a485-e6567da7a465`, inactive/unpublished.
- No Sheet/CRM/PostgreSQL writes, DDL, credentials/roles/grants, Qdrant, Provider/Bale, activation, publication or deployment occurred.


## 8. Customer-State Durability, Previous-Item Resolution and Final Memory Guard

**Live draft**
- Workflow: `TEMP - Answer Core Interactive Pilot (Read-only / No Send)` (`SOCV6GS0ZXJKUJTj`).
- Draft version at this checkpoint: `9265bd32-6dc1-491d-aed9-637f0aa455e5`; 27 nodes; inactive and unpublished.
- Main `bale_crm 2` remains `29891f5a-6702-43e5-a485-e6567da7a465`, 79 nodes, inactive/unpublished and untouched.

**CRM memory candidate controls**
- Extractor version: `customer-state-delta-proposal/0.1.3`.
- A one-off product lookup or requested grade is not stored as a durable preference.
- A clearly stated long-term positive or negative preference may become a candidate; a mere mention or temporary request is suppressed.
- A clear, non-negated purchase/booking intention can produce a candidate-only `buying_signals[]` entry. Negative purchase intent does not. Neither state represents a completed transaction.
- Memory-only preference messages no longer trigger an unsolicited catalog lookup unless the customer also requests product options, comparison, recommendation or details.
- All candidates remain proposals only. No persistence node or receipt is connected.

**Previous-item resolution**
- Explicit new 5W30 request with synthetic prior 10W40 history returned Product IDs 1001 and 1006 (executions 5239 and 5252); the historical Product 1004 did not override the explicitly requested new grade.
- “Same as previous” with synthetic purchase history returned only Product 1004 (executions 5241 and 5250).
- “Same as previous” without a prior purchase row asked for name/brand instead of listing the catalog (execution 5251).
- A synthetic historical Product_ID 9999 not present in the current catalog returned `unable_to_verify` and asked for an identifiable name/brand (execution 5258).

**Verified memory regressions**
- 5243: transient requested grade suppressed; no change.
- 5247: explicit positive buying intent created a candidate-only `buying_signals[]`; no purchase completion claim.
- 5248: explicit negative purchase intent created no buying signal.
- 5253: memory-only positive preference did not trigger catalog retrieval; preference candidate_ready; response referred only to the current conversation.
- 5255: explicit negative durable preference created candidate `preferences.oil_preference=avoid_5W30`, but the Writer still promised that the preference would be remembered in future conversations. This exposed the need for a stronger final Guard.

**Latest guard change and verification boundary**
The Response Guard has since been broadened to detect Persian future-memory promises such as `در مکالمات بعدی ... در نظر گرفته خواهد شد` and require an explicit successful customer-state persistence receipt. Current live parsing confirms all 9 Code nodes compile; the isolated guard regex matches the future-memory promise and does not match a current-conversation-only statement. End-to-end verification remains pending: execution 5257 failed in an intermediate draft with a syntax error, and execution 5259 stopped at Response Strategy because Groq returned a daily token-per-day rate limit before the final Guard executed. This change must not be described as end-to-end passed until rerun succeeds.

**Safety boundary**
All current pilot tests continue to report `crm_state_saved=false` and `message_sent=false`. No real Customer_State/CRM_Final rows were read, no Sheets/CRM writes, DDL, Qdrant operations, Provider/Bale calls, activation or publication occurred. Price/Inventory/Availability remain excluded from model context. The C1 and real-customer authorization boundaries are unchanged.

**Next**
After the model quota is available, rerun the exact execution-5255 input on the latest draft and inspect the final Response Guard output for a no-persistence disclosure. Then continue the synthetic prior-item, durable-preference and CRM-question regressions. Keep both workflows inactive and do not enable customer-state writes.

**Additional isolated verification of the final persistence guard**
- All 9 current Code nodes were syntax-checked after the latest draft update.
- The exact persistence-guard block was executed in a local unit harness using a synthetic CRM memory proposal and the 5255 future-memory wording. It rewrote the claim to state that customer changes are not saved in this pilot, set `answer_status=partial`, added unresolved `customer_state_update`, and changed Guard to `review_required`.
- A contrasting sentence that only said the preference would be considered in the current conversation remained unchanged with `answer_status=complete` and Guard `passed`.
- This validates the isolated code block only. A complete Form execution still must be rerun after Groq's TPD allowance is available; execution 5259 stopped before Response Guard.
## 9. B002 Genericity Contract Harness — execution 5261

- A separate inactive 2-node workflow was created: TEMP - B002 Genericity Contract Test (Synthetic / No I-O), ID t96SgIGIbTQutYC1, draft dde5b720-bf07-414b-bc6d-627c3eaa052e, no credentials.
- Execution 5261 completed successfully; 12/12 deterministic assertions passed.
- Covered: B002 German café context; canonical Product/Service field mapping; tenant source filtering with A001 decoy rows; unknown stock; unknown vs unavailable; duration vs pre-order lead time; price blocked without verified money-unit evidence; composite A001/B002 identity; completed/refunded/pending purchase states; last five complete turns; and omission of unverified money/stock fields from model projection.
- Harness uses embedded synthetic data only: no live Sheets/CRM/customer reads, no credentials, network, LLM calls, writes, Qdrant or provider/send operations.
- The source workbook defines 18 adapter fixtures; this run covers a focused deterministic subset, not all 18.
- The A001 Answer Core pilot was restored to 27 nodes at c2e6a2af-c0f6-4f98-b77c-634817b46d84; the main bale_crm 2 remains unchanged/inactive at 29891f5a-6702-43e5-a485-e6567da7a465.
- Groq TPD still blocks fresh end-to-end LLM verification of the final memory-promise Guard and German-language Answer Core smoke tests. The isolated guard unit test remains the only fresh verification for that final change.
## 10. Config-driven canonical field mapper — execution 5263

The standalone B002 test workflow now uses a reusable mapSourceRecord(row, mapping) function rather than direct source-column reads in the mapping logic. Synthetic A001 mappings use columns such as Name/Specification/Inventory/Duration/Availability; synthetic B002 mappings use Product_Name/Variant_or_Spec/Stock_Status/Duration_Value/Availability_Status. Both map to the same canonical Product/Service keys.

The adapter also uses filterByBusinessId(rows, businessId), which throws when Business_ID is missing before any source filtering. Mixed input includes explicit A001 decoy rows, and they are excluded from B002.

Execution 5263 succeeded with 14/14 assertions PASS, including: different header mapping across A001/B002; missing mapping rejection; missing Business_ID rejection; tenant row isolation; unknown stock; unknown vs unavailable; 45-minute service duration; 24h preorder lead time not duration; blocked price absent verified money-unit evidence; composite customer identity; completed/refunded/pending transaction distinctions; last five complete exchanges; and omission of unverified price/stock/currency from the model-facing projection.

Important boundary: field_mappings are embedded synthetic configuration for this harness. This is not yet an actual Config Engine or Source Binding/Resource Resolver integration, not a live B002 data-source connection, and not a runtime pass of all 18 adapter fixtures. No live customer/source reads, writes, LLM or provider actions occurred.
## 11. CRM Customer Context → Answer Core `Build Answer Context` integration (execution 5287)

A third node was added to the standalone synthetic adapter harness. It executes the exact `Build Answer Context` Code from the isolated A001 Answer Core pilot after converting each accepted Customer Context into the input contract `retrieval-aggregation/1.0.0`. No AI/model node or live retrieval was added.

Execution 5287 succeeded. Adapter stage: 18/18 CRM fixtures, 523/523 assertions. Four rejected/blocked cases (missing Business_ID, missing Customer_ID, mixed scope, ambiguous header) are not passed downstream. The remaining 14 accepted/accepted-with-warning contexts each enter the projection.

The actual `Build Answer Context` Code produced `answer-context/0.1.0` for 14/14 accepted contexts with 266/266 projection assertions PASS. Tests cover business identity and locale, current inbound, customer exists, profile/facts/preferences/current state, purchase/service history, active cases, recent turns, summaries, metadata, opt-out and contact preference, empty catalog retrieval, and execution of the same response-context budget guard. Final context sizes were 3,214–4,556 serialized characters.

Canonical identity is preserved separately from the provider user ID: `customer.user_id` stays Platform_User_ID for the existing Answer Core contract; `customer.context.metadata.identity_scope` retains Business_ID, Customer_ID, Channel, Channel_Account_ID, Platform_User_ID and Identity_Binding_ID together, protecting it against the 12-key top-level metadata compaction limit.

The integration is synthetic-only and no-I/O. It does not read real Customer_State/CRM_Final rows, perform Sheet/CRM/Postgres/Qdrant operations, call Groq/LLM, or send messages. Main `bale_crm 2` remains untouched and all workflows remain inactive/unpublished.
## 12. Final B002 Product/Service → Answer Context smoke test — execution 5290

Execution 5290 is the latest complete run of the isolated 3-node synthetic harness. Adapter stage passed 18/18 fixtures and 523/523 assertions. Answer Core projection passed 16 contexts and 310/310 assertions.

The 16 projected inputs are the 14 accepted/accepted-with-warning CRM customer-context fixtures plus two explicit B002 smoke contexts. `B002-PRODUCT-SMOKE-001` requests only product and carries House Blend Coffee / 250g. `B002-SERVICE-SMOKE-001` requests only service and carries Coffee Workshop / unavailable / 90 minutes. Both are in locale de-DE. Price, currency, stock and inventory are excluded from the model-facing projection.

The bridge executes the exact `Build Answer Context` Code from the isolated A001 pilot. It passed the existing `answer-context/0.1.0` contract and `response-context-budget/1.0.0` guard for all 16 inputs. Canonical tenant identity remains separately stored under `customer.context.metadata.identity_scope` and is not conflated with provider Platform_User_ID.

All operations remain synthetic/no-I-O: no live source, real customer rows, credentials, network, LLM/Groq, writes, Qdrant or provider/send calls. This is context-contract verification, not a six-role model run. Groq TPD previously blocked end-to-end verification of the newest final memory-promise Guard; that remains open.
## 11. Adapter → Answer Core → Planning → Writer Context integration — execution 5296

**Current test workflow**: `TEMP - CRM Customer Context Adapter Contract Test (Synthetic / No I-O)`, ID `t96SgIGIbTQutYC1`, draft `af8643e1-0b24-488b-b77a-8d302535217b`, 4 nodes, inactive/unpublished, no credentials.

**Execution 5296: PASS**
- CRM Customer Context Adapter: 18/18 fixtures; 523/523 assertions PASS.
- Answer Core Build Answer Context: 17 accepted synthetic inputs; 334/334 assertions PASS. Four rejected/blocked fixtures did not enter this projection. The 17 consist of 14 accepted fixture cases plus B002 product-only, service-only and multi-domain catalog smoke cases.
- Answer Core Planning Context + Writer Context: 3 B002 scenarios; 46/46 assertions PASS using deterministic mocked agent outputs.

**B002 Writer Context assertions**
- Product-only: P-B-001 `House Blend Coffee` retained with variant `250g`; no service row; no price, currency amount, stock or inventory.
- Service-only: S-B-003 `Coffee workshop` retained with `Availability=unavailable` and `Duration=90 minutes`; no product row and no price.
- Multi-domain: both P-B-001 and S-B-003 retained exactly in their requested domains; non-requested data omitted; no unverified money/stock fields.
- Current Writer Context sizes were 6,780 chars (product), 6,877 chars (service) and 8,397 chars (combined), each within its 12,000-char budget. Planning Context sizes were 6,012, 6,081 and 7,565 chars.

**Limitations**: Build Answer Context, Planning Context and Writer Context code were copied from the current A001 pilot and executed in the isolated synthetic harness. Planning and Writer agent outputs were mocked; no LLM calls were made. Thus this proves structural contracts, field retention/filtering and budget controls, not LLM reasoning, German phrasing, final Response Writer output, Guard correctness or a live B002 integration.

**Safety**: no network, credentials, live source access, real Customer_State/CRM_Final reads, Sheets/CRM/Postgres writes, Qdrant, provider/send or LLM calls. A001 pilot remains 27 nodes/inactive; main `bale_crm 2` remains 79 nodes/inactive and untouched.

**Next**: after Groq TPD allowance is available, rerun the final memory-promise Guard through a successful end-to-end call, then perform real B002 German product/service Answer Core tests. No live customer rows, persistence, live source binding, activation, publication or sending until the relevant canonical gates are completed.
## 13. Four-stage CRM → Answer Core → Planning → Writer Context integration — execution 5298

Final clean execution 5298 passed all four nodes in the standalone inactive harness (manual trigger + three Code nodes).

- CRM Customer Context Adapter: 18 fixtures, 523/523 assertions PASS.
- Exact A001 `Build Answer Context` integration: 17 contexts (14 accepted customer-context fixtures + 3 B002 catalog smoke requests), 334/334 assertions PASS.
- Exact current `Build Response Planning Context` and `Build Response Writer Context` code, with deterministic synthetic agent-role mock outputs and no LLM: 3 B002 scenarios, 46/46 assertions PASS.

The three B002 scenarios verify product-only, service-only and combined product+service requests. The product case retains House Blend Coffee `P-B-001`, Specification `250g`, and source ref. The service case retains Coffee workshop `S-B-003`, `unavailable`, `90 minutes`, and source ref. The combined case selects both Product `P-B-001` and Service `S-B-003` in the same Planning/Writer context. All three reject price/currency/amount and stock/inventory fields in source evidence.

Planning and Writer context budgets passed: 6,012 / 6,081 / 7,565 and 6,780 / 6,877 / 8,397 serialized characters for the product, service and combined scenarios respectively. Answer Context serialized lengths range from 3,214 to 5,225 characters.

Scope remains deterministic/synthetic: role outputs were mocks, not Groq/LLM. This proves current context and evidence-filtering interfaces, not LLM answer quality or outbound Guard behavior. No live data, credentials, network, customer rows, persistence, Qdrant or provider/send calls occurred.
## 12. Full synthetic pipeline including Guard and CRM Delta Candidate — execution 5307

**Workflow**: `TEMP - CRM Customer Context Adapter Contract Test (Synthetic / No I-O)`, ID `t96SgIGIbTQutYC1`, draft `0bde79fd-5f5f-4a11-b8ea-4fef143d949b`, 7 nodes, inactive/unpublished, no credentials.

**Execution 5307: SUCCESS**
- CRM Customer Context Adapter: 18 fixtures; 523/523 assertions PASS.
- Build Answer Context: 17 accepted inputs; 334/334 assertions PASS.
- Planning + Writer Context: 3 B002 product/service/multi-domain scenarios; 46/46 assertions PASS with mocked agent outputs.
- Response Guard synthetic integration: 3/3 checks PASS.
- Response Guard persistence-claim contract node: 6 cases; 8/8 checks PASS. It distinguishes current-turn wording from future-memory promises and requires a successful customer-state persistence receipt before a save claim is allowed.
- Exact Build CRM State Delta Candidate code: 3 scenarios; 8/8 checks PASS. Durable negative preference yields a candidate-only proposal; a transient product request suppresses the preference proposal; explicit purchase intent yields a `buying_signals` candidate, not a completed transaction. All three retain `persistence.attempted=false` and `persisted=false`.

**Important limitations**
- Customer State/CRM agent outputs and Response Strategy output are deterministic mock fixtures, not LLM responses. This does not yet test six-role reasoning, actual Writer quality, a live Form end-to-end execution, or German final-response quality.
- The exact Guard and Delta code paths are tested synthetically, but no actual state persistence receipt or write exists.
- No network, credentials, live source/customer reads, Sheets/CRM/Postgres writes, Qdrant, provider/send, LLM call or persistence attempt occurred.
- Groq TPD remains the blocker for a fresh actual six-role Form run. Keep all workflows inactive/unpublished and do not attach real Customer_State/CRM_Final.
## 14. Final Response Guard + CRM Delta deterministic pipeline — execution 5308

Execution 5308 is the latest complete run of the 7-node inactive synthetic harness. All six processing stages passed:

- Customer Context Adapter: 18 fixtures / 523 assertions PASS.
- Answer Context: 17 inputs / 334 assertions PASS.
- Planning + Writer Context (mocked agent roles): 3 B002 scenarios / 46 assertions PASS.
- Full current Response Guard synthetic integration: 4/4 scenarios PASS.
- Exact persistence-claim Guard block: 6 cases / 8 assertions PASS.
- CRM State Delta Candidate builder: 3 scenarios / 8 assertions PASS.

The Guard now blocks future-memory or saved/updated customer-state claims without a successful customer-state persistence receipt even when CRM Question Prioritizer supplies no memory_update_candidate. It does not block wording limited to the current conversation. A success receipt is only simulated in the unit case; no persistence operation took place.

CRM State Delta candidate tests confirm explicit durable negative preference => candidate_only, transient preference => suppressed/no_change, and explicit buying intent => buying_signals candidate. Every candidate remains uncommitted (`attempted=false`, `persisted=false`, `not_attempted_no_write_node`).

The last attempted LLM/Form run (execution 5259) failed at Response Strategy before Guard due Groq organization-level GPT-OSS-120B TPD rate limit (200,000 daily limit, 197,054 used, 2,984 requested). Five additional named role credentials exist in the same personal n8n project, but provider model discovery returns `verified=false`; they were not assigned or treated as validated. No credential changes were made. The mock pipeline is not a replacement for an actual six-role E2E model run.
## 13. Current-draft revalidation — execution 5320

The final 7-node no-I/O harness draft was re-read and rerun after the earlier checkpoint: draft `f379f47e-3b47-448b-90ce-b36c65b33218`, execution 5320, SUCCESS, workflow still inactive/unpublished and no node credentials.

Results: CRM Adapter 18 fixtures / 523 assertions PASS; Answer Context 17 contexts / 334 PASS; Planning + Writer Context 3 B002 scenarios / 46 PASS (mocked agents); Response Guard synthetic integration 4/4 PASS; persistence-receipt contract 6 cases / 8 PASS; CRM Delta Candidate 3 cases / 8 PASS. The candidate cases retain `candidate_only` and `persistence=false` for durable preference and purchase-intent proposals, while transient product requests are suppressed.

Safety remains no network/credentials/live-source/customer-row reads, no Sheets/CRM/Postgres writes, Qdrant, provider/send, LLM call or persistence attempt. This is still deterministic structural verification with mocked LLM outputs; actual six-role Form execution remains gated by Groq TPD. A001 pilot and main `bale_crm 2` remain inactive/unpublished and untouched.