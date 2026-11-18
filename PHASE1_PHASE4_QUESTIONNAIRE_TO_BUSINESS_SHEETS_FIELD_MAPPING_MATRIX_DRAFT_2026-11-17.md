# Questionnaire-to-Sheets Field Mapping Matrix — Business Profile and Pilot Business Config

**Date:** 2026-11-17  
**Status:** MAPPING DESIGN DRAFT — NO SHEET WRITE / NO PERMISSION GRANT  
**Evidence boundary:** Uses the verified 20-field `Pilot_Business_Config` lineage matrix and the questionnaire v1. The actual `Business_Profile` tab was previously confirmed to have 29 headers, but exact header names must be re-read from the actual workbook resource picker at setup time before field-level mapping. No business profile/config data rows are read or assumed here.

## 1. Mapping rules

1. A questionnaire answer is a business statement/preference, not technical authority.
2. The respondent does not choose Business_ID, Config_Version, configuration status, verification status, timestamps, source credentials, actual workbook/tab IDs or permissions.
3. A question may map to an existing field, remain as an Intake-only fact, require a newly approved schema, or be blocked. Do not force every answer into an available column.
4. `Data_Sources_JSON` stores only logical aliases. Actual workbook/tab/resource identifiers, credentials, read/write mode and field allowlists belong in a separate operator-controlled resource authorization record.
5. `Business_Policies_JSON` remains narrow: contact windows, quiet hours and frequency caps only. It does not contain consent, legal permission, marketing authority, provider eligibility, message purpose approval, sender-line/template grants or outbound authorization.
6. The seven JSON field schemas remain unapproved until separately versioned, validated and owner-approved internally. A field's parent dictionary status does not approve its nested JSON schema.
7. The 148 existing Crosswalk rows retain Read_Allowed=FALSE and Write_Allowed=FALSE. Mapping correspondence is not access permission. No External_AI_Allowed field is assumed or fabricated.
8. Exact live headers, data types, required flags and dropdown/validation values must be read from the selected workbook and actual tabs when the platform operator connects/creates the workbook. This document does not create tabs or mutate metadata.

## 2. Exact Pilot_Business_Config field inventory

The following is the exact 20-field inventory. Question references in this historical table are not the current V3 mapping; use sections 10 and 11 for V3. V3 does not ask for language, time zone, currency/unit, source choice or technical setup.

| # | Exact target field | Questionnaire source / mapping | Authority and current treatment |
|---:|---|---|---|
| 1 | `Business_ID` | No question. Issued/resolved by the internal canonical Business Registry | Platform-controlled immutable tenant reference. Never accept respondent/caller/LLM value as authority. |
| 2 | `Config_Version` | No question | Config Engine generated. A new immutable revision is created for each accepted change. |
| 3 | `Status` | No direct question | Config revision lifecycle only; exact enum remains unresolved. Must not represent Business lifecycle or deployment status. |
| 4 | `Locale` | No respondent question in V3; Persian is fixed by platform | Current value is not inferred from the respondent. Locale enum/schema is OPEN; do not write a code until internally approved. |
| 5 | `Timezone` | No respondent question in V3; city/address only is collected | OPEN. City/address is not enough to silently set a timezone. Operator must verify it from an authoritative source only when the feature needs it. |
| 6 | `Price_Currency_Unit` | No V3 question; source-derived from the internally selected and verified inventory/price master | Keep Required=True / Nullable=False. The respondent's statement is not authoritative. The operator maps the actual source currency + denomination + scale/version. If missing or conflicting, stop price use and block Config finalization until reconciled; never infer IRR, Rial or Toman from address or examples. |
| 7 | `Response_Style_JSON` | Q07–Q08 (tone and response length) | OPEN nested JSON contract. Preserve as Intake preferences; do not write until a small versioned enum schema is internally approved. Do not copy choices into free-text `Brand_Tone` as prompts. |
| 8 | `Enabled_Domains_JSON` | No direct V3 mapping; Q06 is only a broad desired outcome | OPEN. Do not turn the four broad expectations into industry/domain categories. Operator may propose only existing implemented features; no automatic enablement. |
| 9 | `Domain_Configs_JSON` | No direct respondent mapping in V3 | OPEN; operator/platform only after a feature-specific contract exists. Do not create per-industry configuration branches. |
| 10 | `Data_Sources_JSON` | Q10 only indicates whether basic information is ready | No direct mapping. Readiness answers do not select a source or grant access. Actual source bindings are operator-only. |
| 11 | `Business_Policies_JSON` | Q09 provides a business preference only | Do not write the respondent's preferred frequency directly into the operational policy field. Its Data_Dictionary source is Policy Admin and update method UPSERT. Preserve the preference separately until an approved proposal-to-policy flow exists; platform/recipient/provider limits always dominate. |
| 12 | `Field_Mappings_JSON` | Q32–Q34 as business-level intent; actual map produced by operator after source inspection | Not set from respondent-provided column guesses. Map only observed source headers/types to approved target keys after the actual workbook/tab is selected. |
| 13 | `Relation_Rules_JSON` | Q33 and Q35 as requirements; exact relationships verified by operator | Do not create relationship rules from a respondent's unsupported assumptions. Must reference observed keys, data types and versioned deterministic rules. |
| 14 | `Source_System` | Not directly sourced from respondent answer | Operator-generated provenance for the actual source used for a revision/import. Must not be used as credential or tenant resolver. |
| 15 | `Source_Record_ID` | Not respondent supplied | Operator/system-generated source record reference after verified import. Not Business_ID and not a physical source locator. |
| 16 | `Source_Verified` | Not respondent asserted | Existing field semantics OPEN. Never set true because the respondent says a source is correct or because a cell is populated. |
| 17 | `Verification_Status` | Not respondent asserted | Set only by an approved internal verifier after evidence and freshness checks. Enum/actor/evidence/time contract remains OPEN. |
| 18 | `Effective_At` | No question | System-generated UTC validity start. |
| 19 | `Expires_At` | No question | System-generated UTC expiry instant; not derived from a guessed business preference. |
| 20 | `Updated_At` | No question | System-generated timestamp. Do not copy legacy `config_updated_at` without an approved one-time provenance transform. |

## 3. Historical V1 mapping boundary — superseded by V3

The earlier Business_Profile mapping below is historical only. Use section 11 for the exact V3 field-by-field result. Business_Profile is the descriptive profile plane; Pilot_Business_Config is the behavior/configuration plane. Exact current headers were retrieved from the actual Google Sheets header-option resource lookup on 2026-11-17.

Candidate questionnaire concepts for Business_Profile mapping:
- Q01: public-facing brand/business name and, if separately present, legal name;
- Q02: business description/category/industry;
- Q03 and Q07: locations, service areas, branch differences;
- Q04: primary language and any explicitly supported language metadata, if matching fields exist;
- Q06: business opening hours/closures if the current Profile schema owns these facts;
- Q08–Q09: business goals and success criteria if exact Profile fields support them;
- Q10: high-level products/services/offerings if fields exist.

At workbook setup, the operator must use the real Google Sheets resource picker, select the correct workbook and actual `Business_Profile` tab, read the 29 header names, inspect corresponding Data_Dictionary definitions and only then produce exact field mapping. If there is no matching field, keep the answer in the Intake Decision Packet or design a separately approved extension. Do not add duplicate/guessed columns.

## 4. Questionnaire answers that must remain Intake-only or require a separate schema

The following must not be forced into the existing 20 Pilot fields without a reviewed target contract:

| Questions | Content | Why no direct mapping is granted |
|---|---|---|
| Q07, Q18–Q20 | Branch-specific operation, human handoff, staff routing and unavailable-staff behavior | Business_Profile may capture static facts, but routing/escalation behavior needs a validated operator-owned schema and actual recipients; not a source permission. |
| Q15 | Customer-group descriptions | Keep as non-sensitive business context; no customer/person records or sensitive traits. Use only if an approved business profile field exists. |
| Q16 | Requested channels | Request only. Actual channel availability, verification, sender line, credential and provider entitlement are operator-controlled separate registries/gates. |
| Q18–Q20 | Escalation routes and responsible roles | Do not put personal contact details into generic config without a controlled directory and access model. Keep role/team-level intent until a verified route is configured. |
| Q21–Q23 | FAQs, authoritative information, conflict behavior | Knowledge content/source registry and response guard need separate contracts. Do not embed a large knowledge base or arbitrary instructions in Business_Policies_JSON. |
| Q24–Q25 | Detailed tone, phrase lists, response length, brand-language restrictions | Current proposed Response_Style_JSON covers only a narrow set of booleans. Any richer style contract needs a versioned schema and bounded values. |
| Q26–Q27 | Post-purchase event types and trigger/timing logic | Not covered by the narrow contact-window/frequency Business_Policies_JSON. Requires a separate Phase 4 lifecycle-rule schema after the relevant event/data source is verified. |
| Q30 | Message purpose categories | Store as declared business intent for operator review. Purpose is not customer consent, lawful basis, template approval or send permission. |
| Q32 | Desired create/update operations | Desired outcome only. Actual Read/Write permission remains separate, exact-field, operator-reviewed and default-deny. |
| Q34 | Data quality limitations | Intake/validation requirements; do not convert into permissions or assumptions. |
| Q36 | Stop/escalation conditions | Requires safety/domain rule classification and may be platform-locked. Respondent preference cannot weaken mandatory controls. |
| Q37 | Example customer scenarios | Use only synthetic examples; store in test/scenario design, not business profile/config payload. |
| Q38 | Respondent factual confirmation | Intake workflow state/audit only; not Business_Status, Config revision approval or production authorization. |

## 5. Critical distinction — requested use vs enabled capability

A respondent may say “we want SMS reminders”, “the system should read purchases”, or “update customer records”. Translate those into a **requested capability** with a separate gate:

1. Business purpose and desired outcome captured in Intake.
2. Required source/channel is identified and connected by the platform operator.
3. Actual resource identity, data schema and provider/line/template are inspected and verified.
4. Exact field-level Read/Write authority is reviewed internally; default remains denied.
5. Consent and STOP/START logic is independent and enforced per contact.
6. Retention class and approved policy exist for every durable data class.
7. Synthetic tests verify success, denial, ambiguity, stale data, retries and no-send conditions.
8. Only the platform owner/operator can release the feature.

No answer to Q16, Q22, Q28–Q32 is a substitute for any of these gates.

## 6. Feature-blocking behavior when answers are absent

| Missing/ambiguous input | Blocked behavior | Permitted fallback |
|---|---|---|
| Q04 primary language/locale | Locale-specific message formatting and any language-specific promises | Use only a separately verified channel/contact language, or request clarification; do not guess |
| Q05 business timezone | Scheduled business-local messages and due-date calculation | Non-scheduled features may proceed; do not use server/operator timezone |
| Q11 currency/unit or authoritative price source | Quoted prices, price comparison and currency-formatted offers | State that price needs confirmation or hand off |
| Q10 service/product catalogue | Product/service claims and recommendations | Generic greeting or handoff only |
| Q18–Q20 escalation route | Automatic routing to a human recipient | Inform customer that staff follow-up is needed without inventing a destination/time |
| Q22 authoritative source | Any answer requiring source-grounded detail | Ask for clarification or human check; no unsupported fact |
| Q26–Q27 trigger/offset | Corresponding scheduled post-purchase automation | Keep that lifecycle scenario disabled |
| Q28–Q29 contact windows/frequency | Automated outbound schedule for affected category | Do not schedule; no default window/cap invented |
| Q31–Q33 source/key/relationship facts | Automated source read/write for affected entities | Keep mapping and permission deny-by-default |
| Q32 write intent without field-level review | Any update to external source | Read-only or disabled until operator approves exact fields |

The platform does not need to block every unrelated workflow because one optional feature is incomplete. Block only dependent behavior, while preserving global safety/consent restrictions.

## 7. Setup sequence using this mapping

1. Send questionnaire v1 and receive answers (no account/panel).
2. Create the versioned Intake Decision Packet; resolve required gaps.
3. Build the Business_Profile semantic map using the actual 29 selected headers and Data_Dictionary. The exact names are verified at setup, not guessed here.
4. Build the Pilot_Business_Config map using the exact 20 target fields in §2; resolve all OPEN schemas before writing.
5. Platform operator creates/connects the real workbook and tabs using the resource picker. No tab names are assumed and no client-owned credential is collected.
6. Inspect source fields/keys and build separate Source Binding/Resource Authorization entries; Crosswalk mapping does not enable Read/Write.
7. Add only approved business rules; keep missing/unsupported rules disabled.
8. Run synthetic/no-send tests for the actual mapped tabs, exact fields, consent, timing, permissions, event triggers and error paths.
9. Activate only after internal release authorization.

## 8. Current state

This matrix is design only. It does not add Sheet headers, modify Data_Dictionary or Schema_Crosswalk, select a workbook/tab, read business/customer data, enable permissions, create source bindings, update the Business_Profile/Pilot_Business_Config values or activate any workflow. The exact Business_Profile header-level map remains intentionally pending actual workbook selection and header inspection.


## 9. Historical: V2 bounded answer controls (superseded by V3)

This section records the historical V2 validation limits only. Do not use V2 or Q01–Q38 as the current respondent-facing form. The active intake is the 10-question Persian-only V3, with its own mapping in section 10 and its own validation contract. V2 limits do not create data access, permissions or extra owner decisions.

Specifically, no requested channel becomes a permission; no "Other" item is auto-added to Enabled_Domains or any source/provider catalogue; no business-selected contact window/frequency can exceed the stricter internal cap; and missing currency/timezone/source facts block only dependent capabilities.


## 10. نقشه نگاشت نسخه ساده‌شده V3

پرسش‌نامه فعال پاسخ‌دهنده از این پس BUSINESS_INTAKE_QUESTIONNAIRE_FA_V3_SIMPLE_2026-11-17.md است. V2 سی‌وهشت‌سؤالی در سابقه نگهداری می‌شود. نگاشت زیر عمداً محافظه‌کار است و هیچ ستون یا مجوزی را ایجاد نمی‌کند.

| پرسش | داده/ترجیح دریافتی | نگاشت و رفتار |
|---|---|---|
| Q01 | نام عمومی کسب‌وکار | نامزد Business_Profile.Public_Business_Name؛ نام دقیق ستون و سازگاری نوع باید با Data_Dictionary و سرستون واقعی تأیید شود. Business_ID هرگز از پاسخ‌دهنده دریافت نمی‌شود. |
| Q02 | معرفی کوتاه و توضیح فعالیت با بیان خود کسب‌وکار | واقعیت توصیفی با حفظ متن اصلی؛ اپراتور از Q02/Q05 یک عنوان کوتاه و آزاد می‌سازد و پس از بازبینی در Business_Category موجود می‌نویسد. از taxonomy ثابت/enum استفاده نمی‌شود. |
| Q03 | شهر و نشانی اصلی/شعب | تا زمان تأیید فیلدهای موجود Business_Profile به‌صورت Intake fact باقی می‌ماند. هیچ محدوده پوشش، شعاع یا polygon تولید نمی‌شود و ستون جدید فرض نمی‌شود. |
| Q04 | ساعات اعلام‌شده فعالیت | نیازمند نگاشت/ساختار معتبر برای ساعات است؛ تا تصویب schema مناسب در Intake باقی می‌ماند. با پنجره قانونی/مجاز ارسال یکسان نیست. |
| Q05 | نام و توضیح محصولات/خدمات اصلی | اطلاعات پایه کسب‌وکار است؛ تا زمان تأیید مدل کاتالوگ و منبع معتبر در Intake/پیشنهاد باقی می‌ماند. قیمت یا موجودی از این پاسخ ساخته نمی‌شود. |
| Q06 | انتظار کلی از قابلیت‌ها | ورودی برای پیشنهاد اپراتور است؛ به‌صورت مستقیم به Enabled_Domains_JSON، مجوز کانال یا workflow فعال تبدیل نمی‌شود. |
| Q07–Q08 | لحن و طول پاسخ | نامزد Response_Style_JSON فقط پس از تصویب schema نسخه‌دار آن؛ هیچ متن دلخواه یا prompt اجرایی مستقیماً وارد Config نمی‌شود. |
| Q09 | سقف ترجیحی پیام آغازشده از طرف کسب‌وکار | نامزد محدود Business_Policies_JSON فقط در صورت تأیید schema داخلی. سقف نهایی همیشه کمترین مقدار بین ترجیح کسب‌وکار، سیاست پلتفرم، رضایت مخاطب و محدودیت کشور/provider است. |
| Q10 | آمادگی فهرست خدمات، قیمت و FAQ | فقط وضعیت آمادگی اطلاعات؛ نام فایل، لینک، منبع، credential یا دسترسی را تعیین نمی‌کند و به Data_Sources_JSON یا مجوز خواندن تبدیل نمی‌شود. |

### قواعد نگاشت و اختیار

- هیچ دسته‌بندی یا taxonomy برای صنعت/نوع کسب‌وکار در نسخه فعلی وجود ندارد؛ Q02 همان توصیف خود کسب‌وکار است و بدون طبقه‌بندی حفظ می‌شود.
- فارسی تنها زبان فعلی محصول است؛ respondent انتخاب زبان انجام نمی‌دهد. مقدار Locale فقط پس از تأیید دقیق قالب و enum داخلی قابل تولید است؛ از متن فارسی به‌تنهایی کد Locale حدس زده نمی‌شود.
- Timezone از پاسخ‌دهنده پرسیده نمی‌شود. اپراتور باید آن را بر اساس شهر/نشانی و مرجع معتبر بررسی کند؛ آدرس به‌تنهایی مجوز فرض‌کردن timezone یا کشور نیست.
- Business_Policies_JSON همچنان محدود به schema مصوب contact window، quiet hours و frequency cap است. Q04 ساعات فعالیت را ثبت می‌کند؛ Q09 ترجیح سقف پیام را می‌دهد؛ هیچ‌کدام به‌تنهایی مجوز یا پنجره ارسال ایجاد نمی‌کنند.
- role/handoff، channel/provider/template، event/trigger/offset، message purpose، customer segment، record type، identifier، relation, field mapping، source binding، credentials و stop rules فقط توسط اپراتور/پلتفرم ساخته می‌شوند.
- هیچ پاسخ V3 مجوز Read/Write/External-AI ایجاد نمی‌کند. تمام ۱۴۸ ردیف Crosswalk موجود همچنان Read_Allowed=FALSE و Write_Allowed=FALSE باقی می‌مانند تا تصویب مستقل دقیقاً روی همان فیلدها.
- سرستون‌های واقعی Business_Profile باید هنگام انتخاب فایل/تب در Resource Picker و پیش از نگاشت نهایی دوباره بررسی شوند. این سند هیچ تب یا ستونی ایجاد نمی‌کند.

این بخش جایگزین نگاشت پرسش‌های V2 برای پرسش‌نامه جدید است؛ بخش‌های قبلی فقط سابقه طراحی هستند. هیچ Sheet یا Data_Dictionary/Schema_Crosswalk تغییر نکرده است.


## 11. V3 exact header-level mapping and schema compatibility review (2026-11-17)

### 11.1 Verified resource selection and header sets

The operator-side Google Sheets resource picker was queried using the existing Google Sheets credential and selected workbook Phase4_Synthetic_Test_Data_Pack — Native Google Sheets. Actual selected tab resources:

| Workbook tab | Resource ID (gid) | Header count | Header result |
|---|---:|---:|---|
| Business_Profile | 1413121223 | 29 | Retrieved from the actual Google Sheets header-option lookup |
| Pilot_Business_Config | 749750251 | 20 | Retrieved from the actual Google Sheets header-option lookup |
| Data_Dictionary | 1565046222 | 16 | Retrieved from the actual Google Sheets header-option lookup |
| Schema_Crosswalk | 2053463723 | 15 | Tab resource verified; metadata row values not freshly executed in this pass |

The exact 29 Business_Profile headers are:
Business_ID, Public_Business_Name, Legal_Business_Name, Business_Category, Business_Description, Products_And_Services, Service_Area, Website_URL, Public_Contact_Channel, Public_Contact_Details, Brand_Tone, Supported_Languages, Timezone, Business_Hours_JSON, Approved_Facts_JSON, Approved_Claims_JSON, Prohibited_Claims_JSON, Return_Policy, Warranty_Policy, Service_Policy, Privacy_Policy_URL, Source_System, Source_Record_ID, Verified, Verification_Status, Verified_By, Verified_At, Profile_Version, Notes.

The exact 20 Pilot_Business_Config headers are:
Business_ID, Config_Version, Status, Locale, Timezone, Price_Currency_Unit, Response_Style_JSON, Enabled_Domains_JSON, Domain_Configs_JSON, Data_Sources_JSON, Business_Policies_JSON, Field_Mappings_JSON, Relation_Rules_JSON, Source_System, Source_Record_ID, Source_Verified, Verification_Status, Effective_At, Expires_At, Updated_At.

The exact 16 Data_Dictionary headers are:
Table_Name, Field_Name, Persian_Label, Description, Data_Type, Required, Nullable, Uniqueness_Rule, Scope_Rule, Source_Of_Truth, Update_Method, Privacy_Class, Used_By_Phase, Example_Value, Schema_Version, Status.

No business profile/config rows or customer records were read to obtain these header lists. The Google Sheets option lookup returned header names only. The read-only audit workflows were updated to use the actual resource-picker list values for the selected workbook and tabs; both workflows remain inactive and were not executed in this pass. Ranges and node logic were not changed.

### 11.2 Current V3 mapping

| V3 question | Exact available field(s) | Latest known metadata / outcome |
|---|---|---|
| Q01 business name | Business_Profile.Public_Business_Name | ACTIVE, PUBLIC, Required=True, Nullable=False. Direct candidate. Business_ID remains platform-issued and never respondent supplied. |
| Q02 business self-description | Business_Profile.Business_Category (operator-derived open text) and Business_Profile.Business_Description (optional, OPEN) | Business_Category is ACTIVE, PUBLIC, Required=True, Nullable=False: operator creates a short neutral open-vocabulary descriptor from Q02/Q05, reviews it and uses the existing field. No fixed list or respondent-selected category. Business_Description remains OPEN and is not written until its contract is approved. Preserve the original text in Intake. |
| Q03 city and address | No dedicated City/Address/Branch header | Keep in intake pending a minimal location representation. Do not misuse Service_Area (coverage area), Notes, or unversioned free-form JSON. |
| Q04 business operating hours | Business_Profile.Business_Hours_JSON | OPEN, nullable. Candidate only after a small JSON schema is approved. It is not an outbound contact window. |
| Q05 principal products/services | Business_Profile.Products_And_Services | OPEN, INTERNAL, nullable. Candidate only after the field data contract is approved; no prices/stock/status inferred. |
| Q06 broad expected help | No direct target field; Enabled_Domains_JSON is not a direct mapping | Retain as Intake preference. Match only to existing, implemented platform features during operator review; do not create business categories or per-industry branches. |
| Q07 tone | Pilot_Business_Config.Response_Style_JSON; Business_Profile.Brand_Tone exists | Response_Style_JSON is OPEN. Brand_Tone is free-text prompt-like content and must not be populated directly from respondent input. Retain in intake until the bounded response-style contract is approved. |
| Q08 response length | Pilot_Business_Config.Response_Style_JSON | OPEN nested schema. Retain in intake until approved; use only fixed values. |
| Q09 weekly follow-up preference | Pilot_Business_Config.Business_Policies_JSON | Field currently ACTIVE, source Policy Admin, update method UPSERT; it is not a direct owner-edit target. Preserve the preference as a proposed input only. Internal policy resolver must decide the effective cap. |
| Q10 information readiness | No dedicated target header | Intake/decision packet only. It indicates readiness, not a source, access path or permission. |

### 11.3 V3 platform fields and operator-owned fields in Pilot_Business_Config

- Business_ID: trusted platform registry only.
- Business_Category: mandatory public string supplied by an operator-reviewed, open-vocabulary descriptive phrase based on Q02/Q05. It is not a respondent choice, closed enum, taxonomy code or automatic feature selector.
- Config_Version and Status: Config Engine lifecycle only.
- Locale: OPEN; Persian is fixed by the product, but do not invent a locale code or write a value before its enum/contract is approved.
- Timezone: OPEN; do not infer from city, address, server or IP. Resolve internally only when a feature needs it.
- Price_Currency_Unit: Required=True, Nullable=False, ACTIVE in the last verified Data_Dictionary snapshot. V3 deliberately does not ask for it. DEC-24 supplies it from a verified internal inventory/price source, not from the respondent. Keep the field required and block Config finalization until the internal unit profile is verified. Never default to example IRR.
- Response_Style_JSON: OPEN; only the narrow V3 Q07/Q08 choices may be mapped after schema approval.
- Enabled_Domains_JSON, Domain_Configs_JSON, Data_Sources_JSON, Field_Mappings_JSON, Relation_Rules_JSON: no respondent writes. Operator-owned, schema-gated.
- Business_Policies_JSON: Policy Admin / UPSERT; not directly overwritten with a respondent preference.
- Source_System, Source_Record_ID, Source_Verified, Verification_Status: operator/verifier provenance only.
- Effective_At, Expires_At, Updated_At: system-generated only.

### 11.4 Explicit schema blockers requiring internal disposition

**No schema blocker for Business_Category after DEC-23 — operator-owned open text**

The last saved metadata audit records Business_Profile.Business_Category as Required=True, Nullable=False, ACTIVE, PUBLIC. The respondent does not select it. The operator derives a concise, neutral open-text descriptor from Q02/Q05, reviews it, and writes it to this existing string field. There is no closed enum, fixed industry list, OTHER or UNCLASSIFIED default. If the answers are insufficient, ask one focused clarification rather than guessing. Keep the richer internal interpretation separate. No Required/Nullable metadata change is needed for this field under DEC-23.

**Resolution under DEC-24 — Price_Currency_Unit is mandatory and sourced internally**

The saved metadata audit records Pilot_Business_Config.Price_Currency_Unit as Required=True, Nullable=False, Status=ACTIVE. V3 deliberately does not collect currency/denomination from the respondent. DEC-24 keeps the field required and sets it only from the operator-approved inventory/price source contract. If the source does not provide an unambiguous denomination/scale, or if inventory and price master conflict, do not guess; block price-dependent use and Config finalization until resolved. DEC-24 supersedes the earlier optional/nullable recommendation in DEC-21. No live metadata or Sheet change is made here.

**Blocker C — no dedicated City/Address column; use the existing approved-facts array only after permission review**

There is no exact City or Address column in the 29 Business_Profile headers. Service_Area refers to coverage area and is not equivalent to a physical business address. The last saved metadata snapshot describes Approved_Facts_JSON as an array of approved facts including branch/location information, with an example that is an array of strings. The minimal candidate is one owner-confirmed text fact for the primary city/address in that existing array; do not create a new column, add multiple branch locations or treat it as externally readable. Refresh the JSON contract and field-level permissions before any write.

**Blocker D — OPEN profile fields**

Business_Description, Products_And_Services, Business_Hours_JSON, Timezone and Supported_Languages are present as headers but have OPEN metadata definitions. V3 uses Persian only and does not ask for language or time zone. Do not write OPEN fields until the exact type/meaning/validation/provenance contract is approved. The three useful candidate fields for Q02/Q04/Q05 are not yet write-authorized.

### 11.5 Exact metadata snapshot and permission boundary

The field status/privacy/required values above are from saved read-only metadata execution 5104 (2026-11-15); header names and tab IDs were independently reloaded through the real resource picker on 2026-11-17. Refresh Data_Dictionary metadata before any future source write or schema mutation.

The 148 existing Crosswalk rows remain Read_Allowed=False and Write_Allowed=False in the latest saved audit. No permission grant or external-AI permission is implied by the mapping. No business/customer data rows were read in this mapping pass. No Sheets values, Data_Dictionary rows, Crosswalk rows or database records were changed.


## 12. Currency and denomination are sourced from the inventory/price master (DEC-24)

- Currency is not a respondent-facing question.
- The platform operator designates the authoritative internal inventory/price master and verifies its actual source fields and source metadata.
- If inventory contains the sale price and its unit, that exact source is authoritative. If inventory contains quantities only, the operator must use the designated authoritative price master and confirm that it is reconciled with inventory. A business owner's verbal statement is not a data source of record.
- The internal money contract must distinguish: ISO currency code, source denomination/unit, amount scale/decimal precision, unit-profile version, source system/field, effective-from timestamp and verification evidence.
- Do not assume that a bare IRR string identifies whether a stored amount is Rial or Toman. The existing Price_Currency_Unit string needs an approved serialization that preserves both currency and denomination; do not write a new value format until its contract is approved.
- If the source uses Toman, preserve Toman as the source denomination. If it uses Rial, preserve Rial. Conversion, if needed for a specific downstream interface, must be explicit and reversible; do not silently rewrite historical amounts.
- If two source systems disagree, the operator must resolve ownership and reconciliation before price responses or transactions are enabled. Do not use the respondent's statement as the tie-breaker.
- Historical prices retain their source unit/profile version. A later unit change creates a new effective-dated configuration; it must not reinterpret prior amounts.
- City, address, language, market convention, example values or LLM inference are never currency evidence.
- Respondent answer Q10 about price-list readiness only describes whether information exists. It does not establish a source, unit, currency, permission or price correctness.

### Iran-specific unit safety note

The ISO currency identity and the denomination used by an inventory source must remain separate. Deutsche Bundesbank identifies Iran's currency as the Iranian rial (ISO code IRR) and notes that Toman is used to denote 10 Iranian rials: https://www.bundesbank.de/resource/blob/710190/bdb65d76a0d2f93425fdb54224dc87ef/472B63F073F071307366337C94F8C870/metadaten-en-data.pdf. The Iranian currency redenomination plan approved in 2025 provides for removing four zeros and a preparation/transition period rather than an instant replacement; therefore source-unit metadata must be versioned and effective-dated, not hardcoded permanently: https://www.reuters.com/world/middle-east/iranian-parliament-approves-currency-redenomination-2025-10-05/. The source system's current denomination/version remains the authority for any given business.

## 13. DEC-24 — inventory-owned currency and denomination (implementation cross-reference)

The current V3 intake deliberately contains no currency or denomination question. Q10 only records whether the price list is ready. It must never populate `Pilot_Business_Config.Price_Currency_Unit`.

The required value is derived by the platform operator from the verified inventory/price master:
1. Use the inventory's actual price field and explicit unit metadata where present.
2. Where the inventory holds stock quantities only, use the operator-designated price master only after exact item/variant/location/effective-period reconciliation.
3. Resolve ISO currency identity, source denomination (for example Rial or Toman), amount scale/precision and profile version separately.
4. Keep source system/field, exact item scope, effective period and verification evidence in the operator-controlled source/profile record.
5. Do not use the respondent's claim, locale, city, country, language, sample values or LLM inference as currency evidence.

The money denomination is separate from stock UOM. A valid money-unit profile does not prove stock availability and does not authorize a transaction. If sources disagree or the stored denomination cannot be proved, price-dependent use is blocked.

See `PHASE1_PHASE4_AUTHORITATIVE_INVENTORY_MONEY_UNIT_AND_PRICE_VALIDATION_CONTRACT_DRAFT_2026-11-17.md` for the full model, fail-closed rules and 28 synthetic cases. The 28 cases received a local, isolated synthetic reference-rule check: 28/28 expected outcomes passed; this is not a live integration test. This addendum changes no live Sheet, Data_Dictionary, Crosswalk, permission or source binding.

## 14. DEC-25 — downstream price guard compatibility

The `Price_Currency_Unit` profile must not be sent directly to the legacy scalar Response Guard. A static audit of T-434/T-436/T-437 found that the current guard expects a simple string and has no strict money-unit profile parser or source-verification check. T-437's hardcoded synthetic `"تومان"` value does not establish source provenance.

The future path is: verified inventory/price source → strict versioned profile resolver + verification evidence → exact scoped price fact → deterministic source-preserving formatter → profile-aware answer guard. The LLM receives a locked display value and source references; it does not calculate or convert amounts. Until that path is approved and implemented, DEC-24 price use must remain blocked for legacy scalar-only values.

See `PHASE1_PHASE4_PRICE_UNIT_PROFILE_TO_EXISTING_RESPONSE_GUARDS_COMPATIBILITY_AUDIT_DRAFT_2026-11-17.md`. Synthetic adapter reference cases CG-01…CG-12 passed 12/12 locally, including strict versioned-unit-identifier checks; no n8n integration was run and no current workflow changed.
