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

## 2. Exact Pilot_Business_Config field inventory and questionnaire mapping

The 20 existing target fields are mapped as follows:

| # | Exact target field | Questionnaire source / mapping | Authority and current treatment |
|---:|---|---|---|
| 1 | `Business_ID` | No question. Issued/resolved by the internal canonical Business Registry | Platform-controlled immutable tenant reference. Never accept respondent/caller/LLM value as authority. |
| 2 | `Config_Version` | No question | Config Engine generated. A new immutable revision is created for each accepted change. |
| 3 | `Status` | No direct question | Config revision lifecycle only; exact enum remains unresolved. Must not represent Business lifecycle or deployment status. |
| 4 | `Locale` | Q04 (primary response language/locale) | Candidate mapping only. If the business supports multiple languages, do not place a list into a singular Locale field; define a supported-language list in an approved schema or keep it in Intake until then. |
| 5 | `Timezone` | Q05 (business-operating timezone) | Business-local timezone candidate, currently OPEN. Require explicit respondent answer and IANA validation. Never infer from phone/address/server. Keep distinct from contact-local timezone. |
| 6 | `Price_Currency_Unit` | Q11 (explicit customer-facing price currency and unit) | Required field with no direct legacy source mapping. Q11 now asks explicitly; do not seed the example IRR unless respondent/evidence confirms it. Unknown currency/unit blocks price answers. |
| 7 | `Response_Style_JSON` | Q24–Q25 | Candidate input for greeting/emoji/offer-help preferences only under the reviewed limited v1 schema. Broader tone or brand-language controls remain Intake-only until an approved schema extension exists. |
| 8 | `Enabled_Domains_JSON` | Q10 and Q17 only as candidate business topic/domain selections | Candidate list of supported business content domains (for example, product or service topics) from an internal allowlisted catalogue. Q08 goals, Q16 requested communication channels and Q26–Q27 post-purchase trigger/timing are not Enabled_Domains values. A selected domain does not grant source access, channel entitlement or workflow activation. |
| 9 | `Domain_Configs_JSON` | Q10, Q13–Q14, Q17, Q35 | Candidate validated domain-specific business rules/settings. Keep only after a versioned per-domain schema exists. Do not put arbitrary text, executable rules, credentials or model prompts here. |
| 10 | `Data_Sources_JSON` | Q22 and Q31 as logical source/domain aliases | Alias list only (e.g. product catalogue, appointments, purchase history). No spreadsheet IDs, tab names, URLs, OAuth principals, credential IDs, field grants or access modes. |
| 11 | `Business_Policies_JSON` | Q28–Q29 (preferred contact windows, quiet hours and business frequency preference) | Parent field is defined, but nested schema is not approved. Map only within the narrow contact-window/frequency contract. Platform/legal/consent caps may be stricter. |
| 12 | `Field_Mappings_JSON` | Q32–Q34 as business-level intent; actual map produced by operator after source inspection | Not set from respondent-provided column guesses. Map only observed source headers/types to approved target keys after the actual workbook/tab is selected. |
| 13 | `Relation_Rules_JSON` | Q33 and Q35 as requirements; exact relationships verified by operator | Do not create relationship rules from a respondent's unsupported assumptions. Must reference observed keys, data types and versioned deterministic rules. |
| 14 | `Source_System` | Not directly sourced from respondent answer | Operator-generated provenance for the actual source used for a revision/import. Must not be used as credential or tenant resolver. |
| 15 | `Source_Record_ID` | Not respondent supplied | Operator/system-generated source record reference after verified import. Not Business_ID and not a physical source locator. |
| 16 | `Source_Verified` | Not respondent asserted | Existing field semantics OPEN. Never set true because the respondent says a source is correct or because a cell is populated. |
| 17 | `Verification_Status` | Not respondent asserted | Set only by an approved internal verifier after evidence and freshness checks. Enum/actor/evidence/time contract remains OPEN. |
| 18 | `Effective_At` | No question | System-generated UTC validity start. |
| 19 | `Expires_At` | No question | System-generated UTC expiry instant; not derived from a guessed business preference. |
| 20 | `Updated_At` | No question | System-generated timestamp. Do not copy legacy `config_updated_at` without an approved one-time provenance transform. |

## 3. Business_Profile mapping boundary

Business_Profile is the business-facing profile plane, while Pilot_Business_Config is the behavior/configuration plane. The workbook tab currently has 29 headers. This pass does **not** invent their exact names or types.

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


## 9. V2 bounded answer controls

Use `BUSINESS_INTAKE_QUESTIONNAIRE_FA_V2_BOUNDED_2026-11-17.md` for the respondent-facing questionnaire and `PHASE1_PHASE4_BOUNDED_BUSINESS_INTAKE_SCHEMA_AND_VALIDATION_RULES_DRAFT_2026-11-17.md` for the authoritative input constraints. Question IDs Q01–Q38 are retained, but answer controls are now constrained: each field has fixed options or explicit limits. The Business_Profile and Pilot_Business_Config mapping in this document remains unchanged semantically; the new range limits govern what the respondent can submit, not what the platform is authorized to read or write.

Specifically, no requested channel becomes a permission; no "Other" item is auto-added to Enabled_Domains or any source/provider catalogue; no business-selected contact window/frequency can exceed the stricter internal cap; and missing currency/timezone/source facts block only dependent capabilities.


## 10. نقشه نگاشت نسخه ساده‌شده V3

پرسش‌نامه فعال پاسخ‌دهنده از این پس BUSINESS_INTAKE_QUESTIONNAIRE_FA_V3_SIMPLE_2026-11-17.md است. V2 سی‌وهشت‌سؤالی در سابقه نگهداری می‌شود. نگاشت زیر عمداً محافظه‌کار است و هیچ ستون یا مجوزی را ایجاد نمی‌کند.

| پرسش | داده/ترجیح دریافتی | نگاشت و رفتار |
|---|---|---|
| Q01 | نام عمومی کسب‌وکار | نامزد Business_Profile.Public_Business_Name؛ نام دقیق ستون و سازگاری نوع باید با Data_Dictionary و سرستون واقعی تأیید شود. Business_ID هرگز از پاسخ‌دهنده دریافت نمی‌شود. |
| Q02 | معرفی کوتاه و توضیح فعالیت | ابتدا Intake fact؛ دسته‌بندی تجاری را اپراتور از روی متن تعیین می‌کند. متن آزاد به مقدار enum یا قابلیت تبدیل نمی‌شود. |
| Q03 | شهر و نشانی اصلی/شعب | تا زمان تأیید فیلدهای موجود Business_Profile به‌صورت Intake fact باقی می‌ماند. هیچ محدوده پوشش، شعاع یا polygon تولید نمی‌شود و ستون جدید فرض نمی‌شود. |
| Q04 | ساعات اعلام‌شده فعالیت | نیازمند نگاشت/ساختار معتبر برای ساعات است؛ تا تصویب schema مناسب در Intake باقی می‌ماند. با پنجره قانونی/مجاز ارسال یکسان نیست. |
| Q05 | نام و توضیح محصولات/خدمات اصلی | اطلاعات پایه کسب‌وکار است؛ تا زمان تأیید مدل کاتالوگ و منبع معتبر در Intake/پیشنهاد باقی می‌ماند. قیمت یا موجودی از این پاسخ ساخته نمی‌شود. |
| Q06 | انتظار کلی از قابلیت‌ها | ورودی برای پیشنهاد اپراتور است؛ به‌صورت مستقیم به Enabled_Domains_JSON، مجوز کانال یا workflow فعال تبدیل نمی‌شود. |
| Q07–Q08 | لحن و طول پاسخ | نامزد Response_Style_JSON فقط پس از تصویب schema نسخه‌دار آن؛ هیچ متن دلخواه یا prompt اجرایی مستقیماً وارد Config نمی‌شود. |
| Q09 | سقف ترجیحی پیام آغازشده از طرف کسب‌وکار | نامزد محدود Business_Policies_JSON فقط در صورت تأیید schema داخلی. سقف نهایی همیشه کمترین مقدار بین ترجیح کسب‌وکار، سیاست پلتفرم، رضایت مخاطب و محدودیت کشور/provider است. |
| Q10 | آمادگی فهرست خدمات، قیمت و FAQ | فقط وضعیت آمادگی اطلاعات؛ نام فایل، لینک، منبع، credential یا دسترسی را تعیین نمی‌کند و به Data_Sources_JSON یا مجوز خواندن تبدیل نمی‌شود. |

### قواعد نگاشت و اختیار

- فارسی تنها زبان فعلی محصول است؛ respondent انتخاب زبان انجام نمی‌دهد. مقدار Locale فقط پس از تأیید دقیق قالب و enum داخلی قابل تولید است؛ از متن فارسی به‌تنهایی کد Locale حدس زده نمی‌شود.
- Timezone از پاسخ‌دهنده پرسیده نمی‌شود. اپراتور باید آن را بر اساس شهر/نشانی و مرجع معتبر بررسی کند؛ آدرس به‌تنهایی مجوز فرض‌کردن timezone یا کشور نیست.
- Business_Policies_JSON همچنان محدود به schema مصوب contact window، quiet hours و frequency cap است. Q04 ساعات فعالیت را ثبت می‌کند؛ Q09 ترجیح سقف پیام را می‌دهد؛ هیچ‌کدام به‌تنهایی مجوز یا پنجره ارسال ایجاد نمی‌کنند.
- role/handoff، channel/provider/template، event/trigger/offset، message purpose، customer segment، record type، identifier، relation, field mapping، source binding، credentials و stop rules فقط توسط اپراتور/پلتفرم ساخته می‌شوند.
- هیچ پاسخ V3 مجوز Read/Write/External-AI ایجاد نمی‌کند. تمام ۱۴۸ ردیف Crosswalk موجود همچنان Read_Allowed=FALSE و Write_Allowed=FALSE باقی می‌مانند تا تصویب مستقل دقیقاً روی همان فیلدها.
- سرستون‌های واقعی Business_Profile باید هنگام انتخاب فایل/تب در Resource Picker و پیش از نگاشت نهایی دوباره بررسی شوند. این سند هیچ تب یا ستونی ایجاد نمی‌کند.

این بخش جایگزین نگاشت پرسش‌های V2 برای پرسش‌نامه جدید است؛ بخش‌های قبلی فقط سابقه طراحی هستند. هیچ Sheet یا Data_Dictionary/Schema_Crosswalk تغییر نکرده است.
