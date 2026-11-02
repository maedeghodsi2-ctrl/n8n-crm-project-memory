# schema منطقی نهاییِ کاندید برای حافظهٔ سریع فاز یک — تطبیق با V2

**تاریخ:** 2026-11-02  
**وضعیت:** PROPOSED CANONICAL SCHEMA / S1 CANDIDATE — از مدل V2 قبلی استفاده می‌کند و آن را برای دامنهٔ محدود فاز یک ساده می‌کند. هیچ V2 tab یا original Sheet جایگزین/ویرایش نشده است.  
**مراجع:** Spec 107 (قرارداد استخراج)، Spec 108 (فرهنگ فیلد)، فایل Library با نام CRM_Test_Data_Pack_V2.xlsx (بستهٔ مصنوعی 2026-10-22)، Spec 83 (نگاشت فیزیکی گزارش‌شده).

## 1. چرا V2 را مبنا می‌گیریم؟

در بستهٔ V2 موجود، تفکیک سه‌گانهٔ زیر قبلاً طراحی شده است و نیازی به اختراع دوبارهٔ معماری نداریم:

1. V2_Identity_Map: نگاشت هویت خام کانال به Customer_ID با کلید مرکب.
2. V2_Conversation_Log: هر inbound/turn و پاسخ متناظر را به‌صورت event جدا نگه می‌دارد.
3. V2_Customer_State: وضعیت جاری مشتری با پنجرهٔ پنج تبادل و خلاصه‌های فشرده.

این workbook و تمام رکوردهایش **synthetic-only** هستند؛ متن START_HERE و Field_Crosswalk آن صریحاً می‌گویند V2_* جایگزین schema اصلی نیستند و باید original tabs دست‌نخورده بمانند. بنابراین از shape و acceptance concepts آن‌ها reuse می‌کنیم، نه داده‌ها یا physical tabs آن‌ها را.

## 2. مرزبندی canonical

| موجودیت منطقی | Cardinality | وظیفه | منبع حقیقت |
|---|---|---|---|
| Business_Config | یک یا چند config version برای هر Business_ID؛ دقیقاً یک active | پیکربندی و قابلیت‌های کسب‌وکار | Business_Config_Master با resolver دقیق |
| Customer_Identity_Map | یک رکورد به‌ازای هر channel identity | اتصال Business + Channel + Account + Platform_User به Customer_ID | mapping معتبر و scoped |
| Customer_State | یک ردیف جاری به‌ازای Business_ID + Customer_ID | سریع‌ترین نمای لازم برای پاسخ بعدی | current state projection؛ versioned |
| Conversation_Log | یک رکورد برای هر inbound/turn | تاریخچهٔ پیام/پاسخ و lifecycle/receipt | append-oriented interaction events |
| Domain interaction source | eventهای خرید/خدمت/سفارش که منبع معتبر دارد | اثبات خرید/خدمت واقعی | منبع سفارش/خدمت؛ نه snapshot متنی |

این تفکیک اجازه می‌دهد یک Customer_ID در صورت binding معتبر چند Channel Identity داشته باشد. اگر binding معتبر وجود ندارد، دو channel identity به‌طور خودکار merge نمی‌شوند و Customer_ID جدا می‌گیرند.

## 3. Customer_State — نسخهٔ سریع و عمومی

**کلید یکتا:** Business_ID + Customer_ID.  
**تعداد ستون پیشنهادی:** 22 ستون منطقی؛ JSON برای داده‌های متغیر، ستون مجزا برای هر محصول/نوع کسب‌وکار ساخته نمی‌شود.

| # | ستون canonical | نوع | وضعیت | توضیح |
|---:|---|---|---|---|
| 1 | Business_ID | string | REQUIRED | trusted business scope |
| 2 | Customer_ID | string | REQUIRED | canonical key؛ از Identity_Map |
| 3 | Profile_JSON | JSON object | CONDITIONAL | display name/locale و پروفایل حداقلی |
| 4 | Facts_JSON | JSON object/array | REQUIRED | فقط factهای دارای provenance |
| 5 | Preferences_JSON | JSON object/array | REQUIRED | explicit و inferred با evidence/status مجزا |
| 6 | Needs_JSON | JSON array | REQUIRED | نیازهای فعلی/حل‌نشده |
| 7 | Cases_JSON | JSON array | REQUIRED | complaint/support/order/service issue با status و next action |
| 8 | Current_State_JSON | JSON object | REQUIRED | Current_Request، request_parts، active_entities، constraints، decision، next_action |
| 9 | Domain_Interactions_JSON | JSON array | REQUIRED | خلاصهٔ تعامل مهم خرید/خدمت/درخواست با reported-vs-verified status |
| 10 | Open_Questions_JSON | JSON array | REQUIRED | سؤال‌ها و اطلاعات لازم برای ادامه |
| 11 | Recent_Turns_JSON | JSON object | REQUIRED | پنج تبادل کامل و تأییدشده؛ current inbound جدا |
| 12 | Conversation_Summary | string | REQUIRED | حالت جاری گفتگو و pendingها |
| 13 | Memory_Summary | string | REQUIRED | اطلاعات ماندگار لازم برای پاسخ‌های آینده |
| 14 | Last_Message_At | timestamp | REQUIRED | زمان آخرین inbound دریافت‌شده |
| 15 | Last_Inbound_Message_ID | string/null | REQUIRED | آخرین inbound event شناخته‌شده |
| 16 | Last_Turn_ID | string/null | REQUIRED | شناسهٔ turn |
| 17 | Last_Response_At | timestamp/null | REQUIRED | فقط زمان پاسخ با delivery confirmation |
| 18 | Last_Delivered_Turn_ID | string/null | REQUIRED | آخرین exchange تأییدشده |
| 19 | State_Version | integer | REQUIRED | version برای کنترل concurrency؛ از Memory_Version معنایی‌تر است |
| 20 | State_Update_Status | enum | REQUIRED | not_started / pending / committed / conflict / retry_pending / failed |
| 21 | Opt_Out | boolean/unknown | CONDITIONAL | hard constraint؛ تا رفع ابهام BE فقط raw/unknown |
| 22 | Source_Refs_JSON / Updated_At | JSON + timestamp | REQUIRED | audit/provenance و commit time؛ در صورت نیاز دو ستون فیزیکی |

**عمداً از مسیر سریع حذف می‌شوند:** Customer_Insights، Priority_Signals، Buying_Signals، Risk_Flags، demographic enrichment، امتیاز خرید و تحلیل عمیق sentiment. این‌ها Phase 2 هستند مگر hard constraint صریح و فوری باشند.

### Sub-schemaهای اصلی

- Facts_JSON: هر item شامل fact_key، value، value_type، evidence_class، claim_status، source_ref، source_turn_id، observed_at و optional supersedes_ref.
- Preferences_JSON: هر item شامل preference_key/value، scope، evidence_class (explicit/inferred)، status (active/tentative/stale/superseded)، source_turn_id و observed_at.
- Needs_JSON: هر item شامل need_key، domain، description، status (active/fulfilled/declined/expired) و source_ref.
- Cases_JSON: هر item شامل case_id، type (complaint/support/order_issue/service_issue/other)، subject، status (open/in_progress/waiting_customer/waiting_business/resolved/closed)، next_action، source_ref و timestamps.
- Current_State_JSON: request_id، category، intent، request_parts[] و وضعیت هر بخش، entities، constraints، open_questions و next_required_info.
- Domain_Interactions_JSON: interaction_id، domain/event_type، entity_ref، event_at، lifecycle_status، verification_status (customer_reported/source_verified/unknown)، source_ref و source_turn_id.
- Recent_Turns_JSON: {max_turns:5, items:[{turn_id,inbound_message_id,customer_message,assistant_response,created_at,delivery_status,source_ref}]}. فقط exchange کامل و confirmed؛ inbound جاری جدا.
- Conversation_Summary/Memory_Summary دو فیلد مجزا باقی می‌مانند؛ متن summary منبع جایگزین Facts و provenance نیست.

## 4. Customer_Identity_Map — هویت کانال

این جدول/موجودیت از Customer_State جداست و lookup را deterministic می‌کند.

| ستون | نوع | قاعده |
|---|---|---|
| Business_ID | string | required و trusted |
| Channel | string | bale / telegram / instagram / webchat / ... |
| Channel_Account_ID | string | شناسهٔ حساب/ربات/کانال کسب‌وکار |
| Platform_User_ID | string | شناسهٔ خام مخاطب در آن کانال |
| Customer_ID | string | canonical customer |
| Mapping_Status | enum | active / provisional / rejected / superseded |
| Source_Type / Source_Ref | string | منشأ اتصال identity |
| Created_At / Updated_At | timestamp | audit/version |

Unique key روی Business_ID + Channel + Channel_Account_ID + Platform_User_ID. Same Platform_User_ID در دو کسب‌وکار یا دو channel account به‌تنهایی duplicate محسوب نمی‌شود.

اگر کاربر بین کانال‌ها با مدرک کافی لینک نشده باشد، نباید اطلاعات دو هویت merge شود. این رفتار fail-closed است، نه fallback به username یا اولین ردیف.

## 5. Conversation_Log — رویدادهای پیام و پاسخ

مبنای V2_Conversation_Log حفظ می‌شود و فیلدهای extraction/state commit به آن افزوده می‌شود:

| ستون canonical | نوع | کاربرد |
|---|---|---|
| Business_ID / Customer_ID | string | tenant/customer scope |
| Channel / Channel_Account_ID / Platform_User_ID | string | مسیر و هویت مبدأ |
| Conversation_ID | string/null | thread/conversation |
| Turn_ID | string | internal turn ID |
| Inbound_Message_ID | string/null | provider inbound message id |
| Idempotency_Key | string | dedupe key scoped |
| Received_At | timestamp | inbound timestamp |
| Customer_Message | text | متن خام inbound |
| Assistant_Response | text/null | final Guard-approved response |
| Processing_Status | enum | received / processing / completed / failed |
| Response_Status | enum | not_prepared / prepared / rejected |
| Delivery_Status | enum | not_attempted / pending / confirmed / failed / unknown / unknown_legacy |
| Delivery_Receipt_ID | string/null | receipt از channel |
| Is_Complete_Exchange | boolean | فقط paired + delivery-confirmed |
| Extraction_Status | enum | no_change / extracted / partial / review_required / failed |
| Extraction_Delta_JSON | JSON/null | delta قابل replay |
| State_Version_Before / After | integer/null | merge audit |
| Source_Refs_JSON | JSON | evidence/provenance |
| Record_Version / Created_At / Updated_At | version/timestamps | idempotency/audit |
| Error_Code | string/null | fail/retry/reconciliation |

Inbound_Message_ID و Turn_ID دو شناسهٔ مستقل هستند؛ جایگزین هم نمی‌شوند. Response_Status=sent در legacy CRM_Final به‌تنهایی Delivery_Status=confirmed نیست.

## 6. خرید و خدمات: event در برابر snapshot

بستهٔ V2 علاوه بر Customer_State، V2_Purchase_History جداگانه دارد. این برای **eventهای واقعی خرید** مفید است، اما در شیت فعلی منبع سفارش قطعی تأیید نشده است.

- در Customer_State فقط آخرین interactionهای مهم/مرتبط برای پاسخ بعدی نگه داشته می‌شوند.
- ادعای مشتری «خریدم» با verification_status=customer_reported ذخیره می‌شود.
- event از منبع سفارش معتبر با source_verified ثبت می‌شود.
- cancelled/refunded/pending/completed از هم جدا هستند.
- legacy Purchase_Count/Last_Purchase صرفاً snapshot است، نه event ledger.
- Quantity خرید هرگز Inventory فعلی catalog تلقی نمی‌شود.
- برای عمومیت، Domain_Interactions_JSON در fast state می‌تواند purchase/service/support/other را پوشش دهد. ساخت purchase/service table مجزا فقط با وجود source معتبر و نیاز عملیاتی تصویب می‌شود.

## 7. نگاشت به فیزیکی فعلی — تصمیم‌های فعلی

### Customer_State فعلی

- F Profile → Profile_JSON candidate
- G Facts → Facts_JSON candidate
- H Preferences → Preferences_JSON candidate
- I Needs → Needs_JSON candidate
- K Complaints + O Active_Cases → Cases_JSON candidate؛ ادغام آن‌ها تا بررسی consumerها مجاز نیست
- L Current_State → Current_State_JSON candidate
- M Purchase_History و N Service_History → legacy snapshot؛ نه eventهای authoritative
- P Recent_Turns → Recent_Turns_JSON candidate؛ شکل واقعی و writer باید بررسی شود
- T Open_Questions → Open_Questions_JSON candidate
- Q/AG Conversation_Summary، R/AH Memory_Summary، S/AI Customer_Insights، Y/AV Last_Message_At، Z/AW Last_Response_At، AA/AY Processing_Status، AB/AZ Response_Status و AC/AX Memory_Version تکراری/مبهم‌اند؛ physical position و precedence باید ثابت شود.
- AD با header Memory_Version در نمونه مقدار service-label دارد؛ ممنوع برای version mapping.
- BD/BE contact/opt-out ambiguous؛ boolean/date coercion ممنوع.
- A User_ID فقط Platform_User_ID legacy است؛ Customer_ID نیست. Business_ID و channel scope در Original Customer_State headerهای گزارش‌شده نیستند.

### CRM_Final فعلی

A:F شامل User_ID، Turn_ID، Inbound_Message_ID، Created_At، Customer_Message و Assistant_Response پایهٔ event هستند. G:AW عمدتاً snapshotهای profile/analysis/history هستند. Business_ID، Customer_ID، Channel، Channel_Account_ID، Idempotency_Key، Delivery_Status/Receipt و Extraction_Delta در 49 هدر گزارش‌شده نیستند. هیچ ستون/ردیف legacy حذف یا overwrite نمی‌شود تا migration contract تصویب شود.

## 8. V2 reuse و تفاوت با اجرای production

فایل Library CRM_Test_Data_Pack_V2.xlsx شامل 13 تب و دادهٔ synthetic است؛ به‌ویژه V2_Customers، V2_Identity_Map، V2_Customer_State، V2_Conversation_Log، V2_Purchase_History و V2_Field_Crosswalk. بسته مواردی مثل same Platform_User_ID across tenants/accounts، پنج تبادل کامل، یک exchange ناقص، Opt_Out، legacy sent بدون receipt، duplicate-header ambiguity و missing provenance را پوشش می‌دهد.

این موارد به‌عنوان fixture و الگوی contract reuse می‌شوند؛ هیچ‌کدام نشان‌دهندهٔ schema واقعی یا source of truth در Google Sheets نیستند. V2_Adapter_Fixture_Pack نیز دارای 18 fixture است؛ تا وقتی assertion mapping انجام نشده، PASS فعلی ادعا نمی‌شود.

## 9. تصمیم S1 و گام بعد

- V2، baseline مناسب‌تری از طراحی کاملاً جدید است؛ اما برای fast path فاز یک با حذف fieldهای تحلیلی و افزودن Extraction_Delta/Idempotency/State_Version اصلاح می‌شود.
- Customer_State یک ردیف جاری per Business_ID + Customer_ID؛ Conversation_Log تاریخچهٔ هر turn؛ Identity_Map اتصال کانال‌ها.
- قبل از physical write باید shape واقعی JSONهای Original Customer_State، precedence duplicate columns، semantics BD/BE، زمان/status نویسنده و trusted identity source خوانده/تأیید شوند.
- فعلاً فقط contract و synthetic harness؛ هیچ tab/column در Google Sheets تغییر نمی‌کند و هیچ n8n main workflow اجرا نمی‌شود.


## Addendum — conversation scope and Recent_Turns proof requirements (2026-11-02)

- Event Idempotency_Key is scoped by Business_ID + Channel + Channel_Account_ID + Conversation_ID + Inbound_Message_ID. For Bale, Conversation_ID is Chat.id because Message.message_id is unique within that chat.
- Platform_User_ID remains the customer-identity lookup input; it is not a substitute for Conversation_ID in event deduplication.
- Canonical Recent_Turns item now explicitly includes conversation_id, turn_id, inbound_message_id, customer_message, assistant_response, created_at, delivery_status, delivery_receipt_ref, delivery_confirmed_at and delivery_confirmation_source_ref.
- Legacy Recent_Turns items missing scoped inbound identity or authoritative delivery metadata remain read-only legacy context and cannot be promoted into the five confirmed items.
- Public Bale Bot API sendMessage success returns a sent Message object; this is provider acceptance/send acknowledgement, not recipient-read or client-delivery evidence. The reviewed Bot API docs do not document a separate outgoing delivery/read receipt. Keep delivery unknown unless an authoritative supported source is established.


## Superseding lifecycle addendum — canonical send / delivery / read separation (2026-11-02)

This addendum supersedes the v1.0 draft fields Recent_Turns.Delivery_Status and Last_Response_At as the sole completion gate.

Canonical conversation lifecycle:
- Response_Status: not_prepared | prepared | guard_rejected
- Send_Status: not_attempted | pending | accepted | failed | unknown
- Recipient_Delivery_Status: unknown | delivered | failed
- Recipient_Read_Status: unknown | read
- State_Update_Status remains independent of send lifecycle.

Recent_Turns includes the five most recent complete inbound/response pairs with successful provider acceptance. Required item fields: turn_id, conversation_id, inbound_message_id, customer_message, assistant_response, received_at, send_status=accepted, provider_message_id, send_accepted_at, send_acceptance_source_ref. Recipient delivery/read fields are independent optional metadata and default to unknown.

Customer_State canonical timestamps:
- Last_Message_At
- Last_Response_Accepted_At
- Last_Recipient_Delivered_At (optional)
- Updated_At

Do not write these to ambiguous legacy duplicate columns until owner-approved physical mapping exists. The old Customer_State BE and duplicated Last_Response_At positions remain excluded from mapping; BE is known to equal the newer Last_Response_At value in the supplied fixture, not an Opt_Out boolean.

Candidate v0.5 / execution 3837 passed 46 cases / 102 assertions PASS_CANDIDATE for provider-accepted Recent_Turns semantics. This is still synthetic contract evidence, not live channel or persistence verification.
