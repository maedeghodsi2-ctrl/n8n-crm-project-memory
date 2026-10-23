# پیش‌نویس نگاشت 49 هدر CRM_Final به مدل منطقی CRM

**وضعیت:** DRAFT — پیشنهاد نگاشت براساس فهرست header ارائه‌شده توسط مالک از گزارش Gemini؛ شیت مستقیماً خوانده نشده است. این سند مجوز تغییر schema یا Sheet نیست.  
**تاریخ:** 2026-10-20  
**مراجع:** 12_DATA_PERSISTENCE_CONTRACT_DRAFT.md، 11_LIVE_WORKFLOW_READONLY_AUDIT_2026-10-20.md، گزارش‌های Gemini ارائه‌شده توسط مالک.

## 1. اصل طراحی

CRM_Final طبق گزارش Gemini یک جدول تخت آزمایشی با 49 ستون است. هر ردیف ظاهراً پیام ورودی/پاسخ را با snapshot وضعیت مشتری ترکیب می‌کند. نگاشت زیر مدل منطقی پیشنهادی است، نه دستور تبدیل مستقیم شیت. وجود یک ستون به‌تنهایی source of truth یا صحت آن را ثابت نمی‌کند.

مدل منطقی سه لایه دارد:
- Conversation_Log: تاریخچهٔ پیام/turn و وضعیت پردازش/تحویل.
- Customer_State: وضعیت جاری، خلاصه‌ها، ترجیحات و حقایق با provenance.
- Reference/Derived Entities: خرید، خدمات، شکایت یا پیگیری؛ در صورت نیاز، هر کدام رکورد و شناسهٔ مستقل دارند.

## 2. نگاشت همهٔ 49 ستون گزارش‌شده

| # | هدر فنی فعلی | برچسب فارسی پیشنهادی برای نمایش | مقصد منطقی پیشنهادی | طبقه‌بندی و قید |
|---:|---|---|---|
| 1 | User_ID | شناسهٔ کاربر در کانال | Channel_Identity_Map → Customer_ID mapping | هویت کانال/کاربر؛ بدون Business_ID/Channel/Account ممکن است کلید globally unique نباشد. |
| 2 | Turn_ID | شناسهٔ تبادل | Conversation_Log.Turn_ID | شناسهٔ turn؛ دامنه و قاعدهٔ یکتایی باید مشخص شود. |
| 3 | Inbound_Message_ID | شناسهٔ پیام ورودی | Conversation_Log.Inbound_Message_ID | بخشی از idempotency key؛ با Business_ID/Channel/Channel_Account_ID ترکیب شود. |
| 4 | Created_At | زمان ثبت (معنای دقیق نیازمند تأیید) | Conversation_Log.Received_At یا Record_Created_At | ابهام: زمان دریافت پیام است یا زمان ساخت snapshot/ردیف؟ |
| 5 | Customer_Message | پیام مشتری | Conversation_Log.Customer_Message | متن history؛ با summary جایگزین نشود. |
| 6 | Assistant_Response | پاسخ دستیار | Conversation_Log.Assistant_Response | متن پاسخ تولیدشده؛ به‌تنهایی اثبات تحویل نیست. |
| 7 | Username | نام کاربری نمایشی | Customer_State profile / channel display | اختیاری و قابل تغییر؛ کلید هویت نیست. |
| 8 | User_Profile | نمایهٔ کاربر | Customer_State profile label | معنای دقیق/منبع باید تأیید شود؛ ممکن است snapshot یا inference باشد. |
| 9 | Age | سن (اختیاری) | Customer_State optional demographic | فقط با ضرورت واقعی؛ در صورت بی‌نیازی از prompt حذف شود. |
| 10 | Gender | جنسیت (اختیاری) | Customer_State optional demographic | صرف وجود در شیت دلیل ضرورت نیست؛ دادهٔ تست مصنوعی کافی است. |
| 11 | City | شهر | Customer_State optional profile/location | در صورت تغییر، زمان و منبع نیاز دارد. |
| 12 | Intent | قصد یا موضوع پیام | Conversation_Log turn-level classification + optional current projection | طبقه‌بندی هر turn از وضعیت جاری جدا شود. |
| 13 | Customer_Stage | مرحلهٔ مشتری | Customer_State stage projection + versioned analysis history | تغییر مرحله با زمان/منبع؛ Phase 2 نباید snapshot قبلی را بی‌ردپا overwrite کند. |
| 14 | Interest_Level | سطح علاقه | turn-level assessment / Customer_State projection | اگر استنباطی است، inference و منبع/زمان نگه داشته شود. |
| 15 | Objection | اعتراض یا مانع تصمیم | Conversation_Log objection event + active-objection projection | اعتراض‌های چندگانه در یک متن قابل‌overwrite مخلوط نشوند. |
| 16 | Satisfaction_Level | سطح رضایت | feedback/satisfaction observation | رضایت صریح از sentiment استنباطی جدا باشد. |
| 17 | Needs | نیازها | structured customer needs | منشأ، صراحت، وضعیت حل‌شده/باز و زمان لازم است. |
| 18 | Pain_Points | مشکلات و نقاط درد | Customer_State observations / linked events | استنباط از fact صریح جدا شود. |
| 19 | Complaints | شکایت‌ها | Complaint/Issue entity or linked event | برای چند شکایت، رکورد مستقل و شناسه لازم است. |
| 20 | Complaint_Status | وضعیت شکایت | status of a specific complaint/issue | بدون Complaint_ID ممکن است وضعیت شکایت اشتباه تغییر کند. |
| 21 | Preferences | ترجیحات | structured preference history | key/value، explicit-vs-inferred، source Turn_ID، observed_at و current/superseded/stale لازم است. |
| 22 | Likes | موارد موردپسند | structured explicit preference or observation | واقعیت صریح از برداشت مدل جدا باشد. |
| 23 | Dislikes | موارد نامطلوب | structured explicit preference or observation | منبع، زمان و امکان supersede حفظ شود. |
| 24 | Open_Questions | پرسش‌های باز | Conversation_Summary pending questions + source turn | سؤال حل‌شده از pending خارج شود؛ history باقی بماند. |
| 25 | Priority_Signals | نشانه‌های اولویت | analysis/inference signal | با source, confidence/status, timestamp/expiry؛ signal fact قطعی نیست. |
| 26 | Buying_Signals | نشانه‌های قصد خرید | analysis/inference signal | منشأ و زمان تحلیل و تازگی ثبت شود. |
| 27 | Purchase_Count | تعداد خریدها (مشتق‌شده) | derived from authoritative Transactions/Purchase events | اگر event مرجع نداریم، مقدار فعلی فقط snapshot گزارش‌شده است. |
| 28 | Last_Purchase_Date | تاریخ آخرین خرید | derived date-only from transaction history | طبق گزارش Gemini date-only؛ timezone به آن اضافه نشود. |
| 29 | Last_Purchase | آخرین خرید (خلاصه) | linked purchase/order reference or legacy summary | جای transaction و اقلام خرید را نمی‌گیرد. |
| 30 | Favorite_Products | محصولات محبوب | derived aggregate / explicit product preference | روشن شود از خرید استنباط شده یا مشتری صریحاً گفته است. |
| 31 | Favorite_Categories | دسته‌بندی‌های محبوب | derived aggregate / explicit category preference | aggregate باید از منبع قابل بازسازی باشد. |
| 32 | Service_Count | تعداد خدمات/مراجعات | derived from authoritative service events | به history مرجع نیاز دارد. |
| 33 | Last_Service_Date | تاریخ آخرین خدمت | derived date-only from service history | طبق گزارش Gemini date-only؛ timezone به آن اضافه نشود. |
| 34 | Last_Service | آخرین خدمت (خلاصه) | linked Service_History event or legacy summary | service event مرجع بهتر است شناسهٔ مستقل داشته باشد. |
| 35 | Frequent_Services | خدمات پرتکرار | derived aggregate of service history | مشخص شود مشتق‌شده است. |
| 36 | Risk_Flags | نشانه‌های ریسک | structured, time-bounded state flags | reason/source/created_at/expiry/resolved_at؛ flag قدیمی بی‌صدا فعال نماند. |
| 37 | Conversation_Summary | خلاصهٔ مکالمهٔ جاری | rolling Conversation_Summary / Current_State | موضوع، گزینه‌ها، قیود، تصمیم و سؤال باز؛ نه transcript؛ roll forward پس از delivery معتبر. |
| 38 | Memory_Summary | خلاصهٔ حافظهٔ پایدار | compact durable memory projection | خلاصه/کش، نه منبع facts؛ provenance و نسخه نیاز است. |
| 39 | Customer_Insights | برداشت‌ها و تحلیل‌های مشتری | Phase 2 analysis/insight history | inference با source event/version و زمان تحلیل جدا نگه داشته شود. |
| 40 | Last_Message_At | زمان آخرین پیام | Customer_State operational projection | بر اساس inbound دریافت/ثبت‌شده به‌روز شود؛ تعریف ثبت موفق لازم است. |
| 41 | Last_Response_At | زمان آخرین پاسخِ تحویل‌تأییدشده | projection of confirmed delivery | فقط با acknowledgment تحویل؛ prepared/failed/unknown کافی نیست. |
| 42 | Memory_Version | نسخهٔ وضعیت/حافظه | state/summary version | معنای version و قواعد concurrency باید مشخص باشد. |
| 43 | Processing_Status | وضعیت پردازش | Conversation_Log processing lifecycle | از Response_Status و Delivery_Status جدا باشد. |
| 44 | Response_Status | وضعیت پاسخ | Conversation_Log response lifecycle | با Delivery_Status مجزا شود تا آماده‌سازی و تحویل مبهم نشوند. |
| 45 | Followup_State | وضعیت پیگیری | Followup_Tasks/Phase 4 queue status projection | شناسهٔ task لازم است؛ یک state کلی جای صف را نمی‌گیرد. |
| 46 | Next_Followup_At | زمان پیگیری بعدی | per-task due_at / optional next-action projection | وابسته به task و timezone صریح. |
| 47 | Last_Followup_At | زمان آخرین پیگیری | follow-up event timestamp | معنای آخرین attempt یا آخرین تحویل موفق باید تعریف شود. |
| 48 | Contact_Preference | ترجیح راه تماس | contact policy/preference | منبع/زمان؛ preference کانال از هویت مشتری جدا باشد. |
| 49 | Opt_Out | منع تماس / لغو رضایت | hard contact suppression / consent record | source/time؛ inference یا مدل حق override آن را ندارد. |



**نکتهٔ زبان/سازگاری:** ستون «برچسب فارسی پیشنهادی» فقط برچسب نمایشی برای راهنمای مالک است؛ header فعلی در شیت تغییر نکرده و نباید دو ستون فیزیکی برای یک مفهوم ساخته شود. تا وقتی adapter/قرارداد سازگاری تأیید نشده، این نگاشت مجوز ترجمه یا تغییر header در Google Sheets نیست.

## 3. فیلدهای حیاتی که در فهرست 49 هدر گزارش‌شده دیده نمی‌شوند

این‌ها کاندیدای قرارداد منطقی‌اند، نه الزام به افزودن ستون فیزیکی. بعضی ممکن است در envelope یا JSON ساخت‌یافته نگه داشته شوند.

| فیلد کاندیدا | دلیل |
|---|---|
| Business_ID | جلوگیری از نشت state/داده بین کسب‌وکارها. |
| Channel, Channel_Account_ID, Platform_User_ID | نگاشت هویت و جداسازی چندکاناله. |
| Conversation_ID | اتصال turnها به thread/conversation، اگر کانال پشتیبانی کند. |
| Idempotency_Key | جلوگیری از ثبت مجدد inbound هنگام retry. |
| Delivery_Status, Delivery_Confirmed_At, delivery receipt reference | تمایز پاسخ تولیدشده از تحویل واقعی و reconciliation. |
| Response_Prepared_At, Error_Code, Retry_Count | ردیابی failure/retry بدون فرض موفقیت. |
| Record_Version, Updated_At | کنترل state stale و update هم‌زمان. |
| Source_Refs, Source_Turn_ID, evidence IDs | provenance برای facts/preferences و پاسخ grounded. |
| Complaint_ID, Followup_Task_ID, Purchase_ID, Service_Event_ID | پیوند بدون ابهام به چند مورد شکایت/پیگیری/خرید/خدمت. |

این فهرست مستقیماً به افزودن ستون/تب منجر نمی‌شود؛ ابتدا باید نیاز و source of truth و contract validation مشخص شوند.

## 4. قواعد پیشنهادی update

1. Conversation_Log تاریخچه را نگه می‌دارد؛ Customer_State و summaries views قابل update هستند. تغییر state نباید پیام قدیمی را بازنویسی کند.
2. خریدها و خدمات از eventهای مرجع شمارش/تاریخ/آخرین مورد را تولید کنند؛ اگر eventهای مرجع موجود نیستند، ستون‌های legacy نباید authoritative فرض شوند.
3. Conversation_Summary موضوع جاری و pending state را پس از delivery موفق به‌روزرسانی کند؛ Memory_Summary اطلاعات ماندگار را با provenance نگه دارد.
4. Intent/Interest/Buying_Signals/Customer_Insights ممکن است inference باشند؛ نوع شواهد و زمان آن مشخص باشد.
5. Opt_Out و Contact_Preference قاعدهٔ سخت تماس هستند؛ مدل زبانی حق تغییرشان را ندارد.
6. Business_ID و Channel boundary باید در کلیدها و lookupها enforce شوند، نه فقط در prompt.
7. SQL می‌تواند بعداً برای search ساختاریافته سنجیده شود؛ این تصمیم مستقل از منبع مرجع state/history است.

## 5. ابهام‌های باقی‌مانده

- آیا Created_At زمان دریافت پیام است یا زمان ایجاد snapshot؟
- آیا User_ID در هر کسب‌وکار/کانال یکتا است؟ چنین فرضی نکنیم.
- آیا Customer_Stage/Interest_Level/Satisfaction_Level turn-level هستند یا snapshot وضعیت مشتری؟
- مرجع purchase/service history کجاست؟ گزارش فقط می‌گوید کاتالوگ/تراکنش مستقلی در فایل گزارش‌شده دیده نشده؛ نبود آن در کل سامانه ثابت نیست.
- Complaint_Status و Followup fields بدون شناسهٔ issue/task ممکن است چند مورد را ترکیب کنند.
- کدام فیلدهای profile واقعاً برای پاسخ لازم‌اند؟ Age/Gender/City صرفاً به خاطر موجودبودن حفظ نشوند.

## 6. معیار پذیرش DATA-006

- همهٔ 49 هدر، هرکدام دقیقاً یک بار به event, state, linked entity, derived, optional یا ambiguous مپ شوند.
- مشاهده‌های Gemini از مواردی که از n8n/source مستقیماً verified شده‌اند جدا علامت‌گذاری شوند.
- کلید business/channel/customer و تفاوت Turn_ID / Inbound_Message_ID / Idempotency_Key صریح شود.
- delivery lifecycle و provenance از Response_Status و free-text summaries جدا تعریف شوند.
- physical tabs/schema و write path قبل از owner review و آزمون synthetic تغییر نکنند.


## 7. Live source-path crosswalk from n8n (read-only; 2026-10-20)

**Evidence class:** LIVE_VERIFIED graph metadata and node connections. No workflow was executed. This verifies the configured paths, not the content or quality of live rows.

### CRM history
The current CRM Lookup draft is inactive (version 3c6909b5-dba0-4b9f-989d-1d3c23d31f9c, no active version, four nodes). Its graph connects When Executed by Another Workflow → Prepare CRM Lookup → Load CRM Records → Parse CRM Results. Load CRM Records points to the Google Sheets file named Bale_CRM_Test and tab CRM_Final.

**Mapping impact:** the current configured CRM lookup source is the CRM_Final sheet. This does not prove that every field is correct or that the whole table is consistent. The per-turn write/update gap in bale_crm 2 remains open.

### Product and service lookup
The Product Lookup draft (version 9e6bb409-6817-4dc2-808e-57a23374ea17, inactive) posts search payloads to the product-search webhook. The Service Lookup draft (version fbeba63d-bd10-4be1-8fd1-b7c3d2f6c17d, inactive) posts to service-search with domain=service. Neither child graph itself exposes a product/service master catalog; they are search gateways, not evidence of the underlying authoritative catalog.

### Product Indexer active/draft discrepancy and safety boundary
The Product Indexer workflow reports active=true, activeVersionId=38f32a65-5c5e-456c-b565-893d197fc7e6 (13 nodes) and current draft versionId=409272f2-39c5-4dca-a3a8-154cd040533f (15 nodes). The active graph includes:
- A disabled Google Sheets node named Get row(s) in sheet targeting Bale_CRM_Test / product. Because it is disabled, it is not evidence that this sheet node currently supplies indexing inputs.
- An active HTTP Gemini embedding node.
- Qdrant search through HTTP Qdrant Product Search.
- A connected HTTP Qdrant1 PUT endpoint to the products collection/points route through Product Operation Switch. This means an indexing/write route exists in the active graph; it was **not invoked** during this inspection.

**Critical limitation:** Qdrant is currently the retrieval/index path, but the authoritative master source for product/service fields is not established by these graph reads. The disabled sheet node is not sufficient to declare the product tab the source of truth; the active ingestion path appears payload-driven. Do not call mode=index, do not invoke HTTP Qdrant1 PUT/upsert, and do not activate/deactivate/edit/publish Product Indexer as part of this audit.

### Current mapping decisions
- Customer history/state: map to the configured CRM_Final source, while separating current state from immutable turn history in the logical contract.
- Product/service facts: source of truth remains OPEN. Qdrant points are searchable indexed copies, not proven master records. Find the authorised authoritative source and field contract before declaring product/service ingestion complete.
- SQL: remains a conditional candidate for structured search after Qdrant benchmarks, not a substitute source-of-truth decision by default.


### Safety caveat — active Product Indexer mode input (read-only finding)
The active version's Default Data Loader1 code defaults a missing mode/operation to index and, based on the inspected code, sends every non-search mode through the indexing branch. The active graph connects both search webhooks directly to this loader; its validator nodes exist only in the draft graph. Since HTTP Qdrant1 PUT is connected to the index branch, an invalid/missing mode could plausibly reach a Qdrant write. Normal Product Lookup and Service Lookup child definitions send mode=search, but direct malformed webhook calls are not proven safe.

No endpoint was invoked and no write occurred. Product Indexer is currently active=true; it was not changed. This should be treated as a HIGH-priority fail-closed validation gap until a separately approved, isolated candidate demonstrates that missing/invalid modes cannot reach the PUT branch.


### Source-of-truth update from Service Indexer read-back (2026-10-21)
- Service: the inactive Service Indexer draft reads Bale_CRM_Test / Services, builds embedding text from service fields, and has a Qdrant PUT to services/points. This identifies its configured draft input, but not verified active freshness or successful ingestion.
- Product: the active Product Indexer has its Google Sheets / product node disabled. The current source that provides payloads to its generic webhook remains unknown. Do not promote the existing product tab to source of truth without confirming ownership and ingestion mechanism.
- Qdrant is the indexed retrieval store in the inspected graphs; it is not automatically the authoritative master for source field values or transaction freshness.


## 8. Header coverage self-check (2026-10-21)

A local structural check of this draft's mapping table found exactly 49 numbered rows, the sequence 1–49 with no gaps, and 49 unique header names with no duplicates. This is a verified completeness check against the *reported 49-header list*, not evidence that the live Sheet currently has exactly those headers or that the proposed target semantics are approved.

DATA-006 status: the 49-header logical mapping table is complete as a draft against the ordered header list reported by Gemini. That inventory is owner-returned evidence and has not been independently read from every live cell. DATA-008's next blocker is no longer another header-inventory prompt: it is the contradiction that the supplied Customer_State list repeats nine header names (ten extra occurrences) while the report claims zero duplicates, plus exact physical node-to-column semantics. Do not rerun prompts #25/#26 by default, do not edit the original tab, and do not map those duplicate names by guess. Crosswalk references: `43_DATA_002_006_007_SOURCE_OF_TRUTH_CROSSWALK_DRAFT_2026-10-22.md` and `42_GATE1_READONLY_WORKFLOW_SOURCE_FINDINGS_2026-10-22.md`.


## 10. T-396 adapter contract result (2026-10-21)

The normalized legacy-to-context adapter was tested in a Code-only synthetic harness: T-396 / Execution 3021, 15/15 cases and 41/41 assertions passed. It preserves separate current inbound, up to five completed exchanges, known/missing distinctions, source provenance uncertainty, legacy delivery uncertainty, and non-authoritative purchase/service snapshots. This does not confirm physical CRM_Final header order or live storage/write-path correctness; DATA-008 remains partial until the exact header crosswalk/quality aggregates arrive, and no implementation or Sheet write-path changes are approved yet.


## 4. Prompt #26 header finding — 2026-10-21

Ordered headers have now been returned by Gemini, but this is owner-provided evidence, not direct Sheet read-back. Continue the draft crosswalk for `CRM_Final` (49 ordered headers), `product`, `Services`, `Business_Config_Master` and `Business Profile`; keep physical n8n mapping and source-of-truth decisions OPEN.

**Blocker:** the listed `Customer_State` headers repeat nine names: `Memory_Version` at positions 29/30/50; `Conversation_Summary` at 17/33; `Memory_Summary` at 18/34; `Customer_Insights` at 19/35; `Last_Message_At` at 25/48; `Last_Response_At` at 26/49; `Processing_Status` at 27/51; `Response_Status` at 28/52; `Updated_At` at 5/58. Keep that tab read-only; header-name-based mapping is ambiguous until non-destructive verification. TEST_ schemas are synthetic and are not replacements for the original tabs. No operational data or workflow change follows from this inventory.


## Latest crosswalk/status update — 2026-10-22

- The 49 reported CRM_Final fields have a logical draft map above. The consolidated source-of-truth crosswalk is now in [43_DATA_002_006_007_SOURCE_OF_TRUTH_CROSSWALK_DRAFT_2026-10-22.md](43_DATA_002_006_007_SOURCE_OF_TRUTH_CROSSWALK_DRAFT_2026-10-22.md). Exact physical mapping/semantics remain unverified and do not authorize a live Sheet or node update.
- Directly inspected saved workflow parameters revealed the current CRM Lookup child filters `CRM_Final` on `User_ID` only; the main Customer_State reader also filters User_ID only and returns the first match. The main business config loader reads the config tab without a filter and its Code node uses the first row; Identify Business hard-codes A001. Exact evidence: [42_GATE1_READONLY_WORKFLOW_SOURCE_FINDINGS_2026-10-22.md](42_GATE1_READONLY_WORKFLOW_SOURCE_FINDINGS_2026-10-22.md).
- Do **not** continue serial Gemini prompts just to harvest more duplicate fixture rows. The next useful work is to reconcile header ambiguity, source ownership, identity scope and canonical schema. No Sheets, Qdrant, Product Indexer, caller, sender or workflow execution was used for these findings.
