> **Reconciliation update (2026-11-02):** the existing Library workbook CRM_Test_Data_Pack_V2.xlsx contains a prior synthetic V2 schema with V2_Identity_Map, V2_Customer_State, V2_Conversation_Log, V2_Purchase_History and V2_Field_Crosswalk. Use [Spec 109](109_PHASE1_CANONICAL_FAST_STATE_SCHEMA_V2_RECONCILIATION_2026-11-02.md) as the current canonical Phase 1 candidate. This file remains the detailed sub-schema/physical-gap reference; where its column grouping differs from Spec 109, Spec 109 wins. The V2 workbook is synthetic and is not a production schema or source of real customer data.

# فرهنگ فیلد و نگاشت منطقی وضعیت مشتری — فاز یک

**تاریخ:** 2026-11-02  
**وضعیت:** PROPOSED FIELD REGISTRY — برای تثبیت schema منطقی؛ هنوز نگاشت فیزیکی قابل نوشتن یا تغییر Sheet تصویب نشده است.  
**مرجع:** Spec 107 — Phase 1 Fast Customer State Extraction Contract.

## 1. تصمیم طراحی

- Customer_State یک ردیف جاری برای هر ترکیب Business_ID + Customer_ID است.
- اطلاعات کانال‌های تأییدشده داخل Channel_Identities نگه‌داری می‌شود؛ هویت‌های مشابه فقط با username با هم merge نمی‌شوند.
- CRM_Final تاریخچهٔ event/turn را نگه می‌دارد؛ snapshotهای قدیمی آن به‌صورت legacy باقی می‌مانند تا مهاجرت جداگانه تصویب شود.
- فیلدهای متغیر در JSONهای versioned نگه‌داری می‌شوند؛ ساخت یک ستون برای هر نوع علاقه/محصول/شکایت/دامنه لازم نیست.
- Phase 1 فقط Current Request، facts/needs/preferences ضروری، active cases، open questions، domain interactions مهم، پنج تبادل اخیر و خلاصه‌های compact را نگه می‌دارد.
- Customer_Insights، Buying_Signals، Priority_Signals، Risk_Flags و تحلیل رفتاری گسترده، جز در موارد hard constraint و صریحاً ضروری برای پاسخ بعدی، در استخراج سریع نیستند.

## 2. Customer_State — ستون‌های canonical پیشنهادی

| ترتیب | نام منطقی | نوع | اولویت | کاربرد/قاعده |
|---:|---|---|---|---|
| 1 | Business_ID | string | REQUIRED | از scope مورداعتماد workflow/config؛ هرگز از متن مشتری دریافت نشود |
| 2 | Customer_ID | string | REQUIRED | شناسهٔ canonical حاصل از identity binding یکتا |
| 3 | Channel_Identities | JSON array | REQUIRED | هویت‌های کانالِ صریحاً متصل‌شده به Customer_ID |
| 4 | State_Version | integer | REQUIRED | برای optimistic concurrency و جلوگیری از overwrite state جدید |
| 5 | Profile | JSON object | CONDITIONAL | فقط display/profile ضروری؛ demographic enrichment پیش‌فرض نیست |
| 6 | Current_Request | JSON object | REQUIRED | درخواست جاری و request parts |
| 7 | Facts | JSON array | REQUIRED | واقعیت‌های sourced با evidence/provenance |
| 8 | Needs | JSON array | REQUIRED | نیازهای ضروری/فعال مشتری |
| 9 | Preferences | JSON array | REQUIRED | ترجیحات explicit و inferred با وضعیت جدا |
| 10 | Active_Cases | JSON array | REQUIRED | شکایت‌ها و پرونده‌های پشتیبانی با شناسه و lifecycle مستقل |
| 11 | Open_Questions | JSON array | REQUIRED | سؤال/اطلاعات لازم برای ادامهٔ درخواست |
| 12 | Domain_Interactions | JSON array | REQUIRED | رویدادهای مهم خرید/خدمت/پشتیبانی؛ customer_reported از source_verified جدا |
| 13 | Feedback_Events | JSON array | CONDITIONAL | تعریف/نارضایتی/اصلاح صریح و مؤثر بر پاسخ بعدی؛ بدون sentiment score |
| 14 | Conversation_Summary | string | REQUIRED | موضوع/قیود/تصمیم‌های جاری و pendingها؛ نه transcript |
| 15 | Memory_Summary | string | REQUIRED | نکات ماندگار و sourced برای گفتگوهای بعدی |
| 16 | Recent_Turns | JSON object | REQUIRED | دقیقاً پنج تبادل کامل قبلی؛ current inbound جدا |
| 17 | Last_Inbound_Message_ID | string/null | REQUIRED | شناسهٔ پیام ورودی اخیر |
| 18 | Last_Turn_ID | string/null | REQUIRED | turn داخلی اخیر |
| 19 | Last_Message_At | timestamp/null | REQUIRED | زمان دریافت inbound |
| 20 | Last_Delivered_Turn_ID | string/null | REQUIRED | آخرین turn با delivery confirmation |
| 21 | Last_Response_At | timestamp/null | REQUIRED | زمان delivery-confirmed؛ نه صرفاً زمان تولید پاسخ |
| 22 | Extraction_Status | enum | REQUIRED | no_change / extracted / partial / review_required / failed |
| 23 | State_Update_Status | enum | REQUIRED | not_started / pending / committed / conflict / retry_pending / failed |
| 24 | Updated_At | timestamp | REQUIRED | زمان commit/read-back معتبر آخرین state |
| 25 | Opt_Out | boolean/unknown | DEFERRED UNTIL SEMANTICS | مقدار unknown نباید false شود؛ فیلد فیزیکی فعلی مبهم است |
| 26 | Contact_Preference | typed value/unknown | DEFERRED UNTIL SEMANTICS | از permission/consent جدا باشد؛ معنای فیلد فعلی تأیید نشده |

ستون‌های required به معنی نیاز منطقی schema است، نه اینکه هدر فیزیکی متناظر حتماً در Sheet موجود باشد. ستون‌های missing باید در مرحلهٔ mapping به‌عنوان gap ثبت شوند؛ نه اینکه با مقدار حدسی پر شوند.

## 3. JSON sub-schemaهای لازم

### 3.1 Channel_Identities

هر عنصر:

    channel
    channel_account_id
    platform_user_id
    conversation_id
    identity_binding_id
    binding_status: verified | provisional | rejected
    source_ref
    first_seen_at
    last_seen_at

یک platform_user_id در دو channel/business، دو هویت خام جداست. اتصال آن‌ها به یک Customer_ID تنها با identity binding معتبر مجاز است.

### 3.2 Current_Request

    request_id
    category: product | service | support | complaint | purchase | general | other | unknown
    intent_code
    summary
    entities: [{domain, entity_ref, label, source_ref}]
    request_parts: [{
      part_id,
      field_key,
      request_text,
      status: requested | answered | unresolved | clarification_required | deferred,
      source_turn_id,
      evidence_refs
    }]
    constraints
    next_required_info
    opened_at
    updated_at
    source_turn_id

اگر چند request مستقل باز باشند، Current_Request فقط turn جاری را نشان می‌دهد و Active_Cases/Open_Questions مواردی را که باید بین نوبت‌ها حفظ شوند نگه می‌دارند.

### 3.3 Facts

    fact_id
    fact_key
    value
    value_type
    evidence_class: explicit | source_verified | derived | inferred | unknown
    claim_status: customer_reported | verified | tentative | disputed | stale | superseded
    source_type
    source_ref
    source_turn_id
    observed_at
    last_confirmed_at
    valid_until
    supersedes_fact_id

فقط explicit/source_verified/derived معتبر و دارای منبع می‌توانند در Memory_Summary به‌عنوان fact قطعی استفاده شوند. Inferred با برچسب tentative باقی می‌ماند.

### 3.4 Needs

    need_id
    domain
    need_key
    description
    status: active | fulfilled | declined | expired | stale
    evidence_class
    source_ref
    source_turn_id
    observed_at
    resolved_at

### 3.5 Preferences

    preference_id
    category
    preference_key
    value
    scope
    evidence_class: explicit | inferred | unknown
    status: active | tentative | stale | superseded
    source_ref
    source_turn_id
    observed_at
    valid_until
    supersedes_preference_id

Preference inferred نباید یک preference explicit را overwrite کند؛ اگر conflicting است، هر دو source نگه داشته شوند و current value بی‌صدا تغییر نکند.

### 3.6 Active_Cases

    case_id
    case_type: complaint | support | order_issue | service_issue | other
    subject
    summary
    status: open | in_progress | waiting_customer | waiting_business | resolved | closed | unknown
    opened_at
    updated_at
    source_ref
    source_turn_id
    next_action
    resolved_at
    resolution_source_ref

پاسخ دستیار یا وعدهٔ پیگیری، به‌تنهایی resolution_source_ref نیست.

### 3.7 Open_Questions

    question_id
    request_id
    field_key
    question
    status: pending | asked | answered | deferred | expired
    source_turn_id
    created_at
    answered_by_turn_id
    resolved_at

سؤال حل‌شده از فهرست فعال خارج می‌شود؛ ولی event و provenance آن در CRM_Final باقی می‌ماند.

### 3.8 Domain_Interactions

    interaction_id
    domain
    event_type: purchase | service | support | booking_request | other
    entity_type
    entity_ref
    label
    event_at
    lifecycle_status: requested | customer_reported | source_verified | completed | cancelled | unknown
    verification_status: customer_reported | source_verified | unknown
    source_ref
    source_turn_id

مقادیر quantity/price/unit فقط وقتی اضافه شوند که source معتبر و معنای فیلد مشخص باشد. Quantity خرید تاریخی هرگز به‌عنوان Inventory فعلی محصول استفاده نمی‌شود. booking_request به معنی رزرو واقعی نیست و action انجام‌شده را ثبت نمی‌کند.

### 3.9 Feedback_Events

    feedback_id
    feedback_type: praise | complaint | correction | dissatisfaction | neutral
    subject
    content_summary
    effect_on_next_response
    source_ref
    source_turn_id
    observed_at

فقط feedback صریح و کاربردی نگه‌داری شود. امتیاز sentiment یا تحلیل روان‌شناختی در این لایه نیست.

### 3.10 Recent_Turns

    max_turns: 5
    items: [{
      turn_id,
      inbound_message_id,
      customer_message,
      assistant_response,
      created_at,
      delivery_status,
      source_refs
    }]

ترتیب قدیمی‌ترین تا جدیدترین. فقط تبادلات کاملِ واجد شرایط بر اساس delivery lifecycle وارد می‌شوند. Current_Inbound خارج از این پنجره باقی می‌ماند.

## 4. CRM_Final — canonical event fields برای رویدادهای جدید

| گروه | ستون منطقی | نوع | ضرورت |
|---|---|---|---|
| Scope | Business_ID | string | REQUIRED |
| Scope | Customer_ID | string | REQUIRED |
| Scope | Channel | string | REQUIRED |
| Scope | Channel_Account_ID | string | REQUIRED |
| Scope | Platform_User_ID | string | REQUIRED |
| Event | Conversation_ID | string/null | CONDITIONAL |
| Event | Turn_ID | string | REQUIRED |
| Event | Inbound_Message_ID | string/null | REQUIRED if provider supplies it |
| Event | Idempotency_Key | string | REQUIRED |
| Inbound | Received_At | timestamp | REQUIRED |
| Inbound | Customer_Message | string | REQUIRED |
| Response | Assistant_Response | string/null | REQUIRED after response prepared |
| Response | Response_Prepared_At | timestamp/null | REQUIRED after response prepared |
| Response | Response_Status | enum | REQUIRED |
| Delivery | Delivery_Status | enum | REQUIRED |
| Delivery | Delivery_Confirmed_At | timestamp/null | CONDITIONAL on receipt |
| Delivery | Provider_Message_ID | string/null | CONDITIONAL |
| Processing | Processing_Status | enum | REQUIRED |
| Extraction | Extraction_Status | enum | REQUIRED |
| Extraction | Extraction_Delta | JSON object/null | REQUIRED after extraction |
| State | State_Version_Before | integer/null | REQUIRED on state update |
| State | State_Version_After | integer/null | REQUIRED on commit |
| Error | Error_Code | string/null | CONDITIONAL |
| Audit | Created_At / Updated_At | timestamp | REQUIRED |

در CRM_Final فعلی، A:F نزدیک‌ترین فیلدهای event هستند؛ G:AW در گزارش موجود عمدتاً snapshot/profile/analysis است. تا زمان تصویب migration، ستون‌های فعلی حذف/rename/reorder نمی‌شوند و مشخصات جدید فقط به‌صورت logical gap ثبت می‌شوند.

## 5. Business_Config_Master — مصرف منطقی

| Physical header | مصرف منطقی | وضعیت |
|---|---|---|
| business_id | trusted tenant/config key | موجود در export |
| config_status | active/inactive lifecycle | T-430 synthetic contract مقدار active را پذیرفته؛ value واقعی ردیف live در گزارش header-only دیده نشده |
| business_type / business_category | انتخاب template و capability | موجود؛ semantics مقدار واقعی هنوز نیازمند read-back مجاز |
| supported_domains | allow-list دامنه‌ها | موجود؛ shape/value باید validate شود |
| response_tone / greeting_enabled / emoji_enabled / offer_help | رفتار پاسخ | موجود؛ false باید حفظ شود |
| domain_configs / field_mappings / relation_rules / indexer_configs / data_sources | nested config | structure/type باید validate شود |
| config_version / config_updated_at | version/freshness | موجود |

T-430 قبلاً exact-one active-config resolver را در synthetic no-I/O گذرانده است (14/14 cases، 26/26 assertions، execution 3479). آن تست فقط قرارداد logical را می‌بندد؛ یک ردیف exportشده به‌تنهایی active-row uniqueness و مقدار status در live Sheet را ثابت نمی‌کند.

## 6. Gap map به Customer_State فعلی (58 ستون A:BF)

| Logical field | Existing physical candidate | تصمیم |
|---|---|---|
| Platform_User_ID | A User_ID | legacy channel ID؛ Customer_ID محسوب نمی‌شود |
| Profile | F Profile، B Username، C User_Profile | استفادهٔ حداقلی؛ source/type validation لازم |
| Facts | G Facts | candidate direct mapping |
| Preferences | H Preferences | candidate؛ provenance/status sub-schema لازم |
| Needs | I Needs | candidate direct mapping |
| Active_Cases | K Complaints و O Active_Cases | دو concept/column مختلف؛ ادغام/precedence نیازمند تصمیم |
| Current_Request | L Current_State | candidate projection؛ subtype باید validate شود |
| Domain_Interactions | M Purchase_History، N Service_History، AE Frequent_Services | snapshot فقط؛ authoritative transaction/service source نیست |
| Recent_Turns | P Recent_Turns و AJ:AS fixed slots | P candidate JSON; consumer/write precedence برای slots نیازمند read-path validation |
| Conversation_Summary | Q و AG | duplicate; preserve both physical positions تا precedence اثبات شود |
| Memory_Summary | R و AH | duplicate; preserve both physical positions |
| Customer_Insights | S و AI | analysis/Phase 2 candidate؛ در fast extractor استفاده نشود مگر مورد ضروری/explicit |
| Open_Questions | T Open_Questions | candidate direct mapping |
| Priority/Buying/Risk | U:W | خارج از fast extractor، جز hard constraint معتبر |
| Last_Message_At | Y و AV | duplicate; precedence نامشخص |
| Last_Response_At | Z و AW | duplicate; precedence نامشخص؛ delivery receipt لازم است |
| Processing_Status | AA و AY | duplicate; precedence نامشخص |
| Response_Status | AB و AZ | duplicate; sent قدیمی معادل delivery confirmation نیست |
| State_Version | AC و AX | duplicate values؛ version source/precedence نامشخص |
| Last_Turn_ID | AT | candidate direct mapping |
| Last_Message_ID | AU | candidate direct mapping؛ معنای legacy را با Inbound_Message_ID تطبیق بده |
| Updated_At | E و BF | E populated in sample، BF blank؛ precedence نیازمند writer/read path |
| Business_ID / Customer_ID / Channel_Identities | no direct original columns | schema gap؛ identity bridge واقعی هنوز موجود/تأییدشده نیست |
| Extraction_Status / State_Update_Status | no direct safe column | ممکن است Automation_State X یا ساختار دیگری candidate باشد؛ mapping بدون consumer contract ممنوع |
| Opt_Out / Contact_Preference | BE / BD | raw semantics ambiguous; do not coerce or write yet |

قاعدهٔ کلیدی: ردیف را با header name به object تبدیل نکن؛ duplicate headers ممکن است روی هم overwrite شوند. Adapter باید ordered A:BF matrix را بخواند و physical position را نگه دارد. هیچ duplicate را تا اثبات writer/read-path precedence merge نکن.

## 7. Gap map به CRM_Final فعلی (49 ستون)

- A User_ID: فقط Platform_User_ID legacy.
- B Turn_ID، C Inbound_Message_ID، D Created_At، E Customer_Message، F Assistant_Response: پایهٔ event موجود است؛ معنی دقیق Created_At در مقابل Received_At باید از writer/consumer تأیید شود.
- L:AM و دیگر snapshotهای profile/analysis/purchase/service: برای event log جدید نباید بدون policy هر بار با inference بازنویسی شوند. تاریخچهٔ legacy حفظ شود.
- AN Last_Message_At و AO Last_Response_At: snapshot/lifecycle candidate؛ AO به‌تنهایی receipt اثبات نمی‌کند.
- AP Memory_Version، AQ Processing_Status و AR Response_Status: lifecycle candidates؛ Response_Status sent را delivery confirmed نکن.
- Business_ID، Customer_ID، Channel، Channel_Account_ID، Idempotency_Key، Delivery_Status، Extraction_Status و Extraction_Delta در headerهای گزارش‌شده وجود ندارند؛ این‌ها gapهای فیزیکی هستند، نه ستون‌هایی که بتوان آن‌ها را به‌صورت ضمنی در headerهای قدیمی جا داد.

## 8. وضعیت S1 schema freeze

برای فاز یک این registry، logical field set را مشخص می‌کند؛ اما physical mapping هنوز freeze-to-write نیست. پیش از implementation باید:
1. نوع و shape واقعی JSONهای F/G/H/I/K/L/M/N/O/P/T را با نمونه‌های بی‌حساسیت بررسی کرد؛
2. reader/writerهای فعلی و ترتیب duplicate columns را پیدا کرد؛
3. canonical identity source و mapping Business/Channel/Account/Platform user را تعیین کرد؛
4. semantics واقعی BD/BE و lifecycle timestamp/status را تأیید کرد؛
5. تشخیص داد Google Sheets با concurrency/atomicity موردنیاز سازگار است یا به queue/store اتمیک‌تر نیاز داریم.

این سند فقط field registry و gap map است؛ هیچ Sheet، column یا workflow تغییر نکرده است.
