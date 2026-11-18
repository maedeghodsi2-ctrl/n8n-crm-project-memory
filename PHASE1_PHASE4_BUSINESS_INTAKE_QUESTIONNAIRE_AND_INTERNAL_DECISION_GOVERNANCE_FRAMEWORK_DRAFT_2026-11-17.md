# Business Intake Questionnaire and Internal Decision Governance Framework

**Date:** 2026-11-17  
**Status:** PLATFORM DESIGN DRAFT — QUESTIONNAIRE-ONLY CUSTOMER INTERACTION — NO EXTERNAL ACCESS  
**Scope:** Onboarding and customization for each dedicated business-specific workflow bundle across Phase 1 and Phase 4.  
**Purpose:** Replace the assumption that a business owner needs direct access to a control panel, Google Sheets, PostgreSQL, n8n or internal approval APIs. The business owner is an information respondent only. The platform operator retains all configuration, security, source, deployment and release control.

## 1. Adopted interaction model

### 1.1 Business owner is a respondent, not a platform user

For the initial product model:

- The platform sends a versioned questionnaire to the business owner or an authorized business contact.
- The respondent returns answers through the communication method selected by the platform operator. The delivery medium is not fixed by this document.
- The respondent receives **no platform login, no admin account, no internal panel, no n8n access, no database access, no Google Sheet access, no API credential, no role and no permission grant**.
- The respondent cannot create a Business_ID, connect a source, upload credentials, edit Crosswalk permissions, approve a provider line/template, activate a workflow, change system security, or release production sending.
- The respondent's answers are business facts and preferences. They are not executable instructions and never grant technical authority.
- All customization is prepared within the platform's own bounded framework by the platform operator. The operator controls creation/connection of sheets, schema mapping, rules, credentials, workflow deployment, tests and release.
- A future internal operator panel may be evaluated later. It is not a prerequisite and is not part of this onboarding scope. An external business-owner panel is not planned.

The terms must not be conflated:
- **Platform owner/operator:** the person controlling the platform architecture, source connections, security, policies and release. This is the platform-side authority.
- **Business owner/respondent:** the customer who answers operational questions about their own business. This person receives no platform authority.

### 1.2 No direct execution from an answer

Questionnaire answers follow this path:

`Questionnaire → Intake Record → Validation and Clarification → Normalized Business Facts → Proposed Configuration → Operator Review → Source Setup and Mapping → Rules → Synthetic Tests → Controlled Release`

No questionnaire response directly:
- creates or mutates a live database row;
- grants Read/Write/External-AI permissions;
- creates or selects a credential;
- enables an SMS line, provider template or sender;
- creates/activates a workflow;
- changes contact consent or opt-out;
- changes system-wide retention, security or role policy.

## 2. Three classes of incoming information and decisions

Every response or requested change must be classified before it enters a business configuration.

| Class | Examples | Who provides/controls it | Treatment |
|---|---|---|---|
| **A — Business facts and preferences** | Business type, services, hours, timezone, language, tone, prices' source of truth, customer-service goals, escalation rules | Business respondent supplies facts/preferences; operator checks completeness and conflicts | May be mapped to a business-specific Config draft within approved schemas and platform limits |
| **B — Operator setup and verified technical facts** | Which Sheet/workbook is connected, exact tab/header mapping, credential binding, provider account verification, SMS line/template entitlement, deployment revision | Platform operator establishes and verifies after setup | Never accepted from questionnaire as authority; evidence is read from the actual connected resource/provider/setup |
| **C — Platform governance and security controls** | Business_ID issuance, roles/grants, source Read/Write/External-AI permissions, consent enforcement, opt-out precedence, security, retention framework, cross-tenant isolation, production release gates | Platform owner/operator under internal rules | Not delegated to business respondent; questionnaire answers cannot weaken or override these controls |

A business respondent may describe a contractual, regulatory or industry-specific requirement. That statement is retained as a **requirement to assess**, not automatically converted to a retention duration, permission, legal conclusion or security exception.

## 3. Questionnaire design rules

Each question definition must be versioned and carry:
- stable Question_ID;
- category and canonical target field(s);
- required level: REQUIRED, CONDITIONAL or OPTIONAL;
- input type and allowed values/validation;
- whether a free-text explanation is permitted;
- allowed evidence/source (respondent statement, uploaded non-sensitive document, operator verification);
- default behavior or explicit NO_DEFAULT;
- missing/ambiguous/conflicting answer behavior;
- dependent features blocked by an unresolved answer;
- current question-bank version and change reason.

Questionnaire versions are immutable after being sent. A wording, answer-option or meaning change creates a new questionnaire version. Existing responses remain linked to the exact version answered.

The respondent may leave optional questions blank. A required or feature-critical blank answer becomes OPEN/NEEDS_CLARIFICATION; it must not be filled by guesswork. A feature that depends on the answer stays disabled while unrelated, safe features may proceed.

## 4. Initial business questionnaire — ready-to-send question bank v1

The platform operator can send this list without exposing any internal systems. Questions marked **[R]** are required for a basic configuration. **[C]** are required only if the associated feature is requested. **[O]** are optional and can be completed later.

### A. Business identity and operating scope

**Q01 [R] — What is the business or brand name customers should see?**  
Please provide the public-facing name. If it differs from the legal/company name, provide both separately.

**Q02 [R] — What does the business do?**  
Describe the main products or services in 2–5 sentences. Industry and specialist area are useful.

**Q03 [R] — Which locations or service areas does the business cover?**  
List branches, cities, delivery zones or service areas. State whether all branches follow the same rules.

**Q04 [R] — Which language(s) should customer responses use?**  
Identify the primary language and any supported alternatives. State how the system should choose when a customer writes in another language.

**Q05 [R] — What is the business's local time zone?**  
Provide the city/region or a known IANA time-zone identifier if available. Do not use a server or operator time zone as a substitute.

**Q06 [R] — What are the normal opening hours?**  
For each day, list opening/closing times and closed days. Include holiday or seasonal exceptions if known.

**Q07 [O] — Are there different hours, rules or services for different branches or departments?**  
Describe the differences. Do not combine locations that have different operational behavior.

### B. Goals, offerings and commercial boundaries

**Q08 [R] — What are the three most important outcomes you want this system to achieve?**  
Examples: answer repetitive questions, qualify inquiries, help customers choose, prepare bookings, follow up after purchase, reduce missed appointments, route issues to staff.

**Q09 [O] — How will you judge whether the system is useful?**  
Provide practical success indicators if known. Do not include targets that cannot be measured from approved sources.

**Q10 [R] — What products, services or service categories may the system discuss?**  
List the names/categories and a short explanation. Identify unavailable, discontinued or restricted offerings.

**Q11 [R] — Where is the authoritative source for prices, availability, product details and booking status, and what currency/unit should customers see?**  
For each item, state whether the source is a current price list, inventory/booking system, staff confirmation or another source. Explicitly name the price currency and unit (and whether different branches/services use different units). If no reliable source exists or the currency/unit is unknown, say so; do not assume IRR or any other example value.

**Q12 [C] — How often do prices, stock, availability or service terms change?**  
State the expected update frequency and who is responsible for keeping the source current.

**Q13 [O] — Which promotions, discounts, bundles or commercial offers may the system mention?**  
Provide eligibility, validity dates and exclusions. If the offer is not recorded in an authoritative source, the system should not invent or promise it.

**Q14 [R] — What must the system never promise or decide on behalf of the business?**  
Examples: guaranteed delivery dates, final refunds, medical/legal/financial advice, unverified stock, discounts outside policy, appointment confirmation without a successful booking record.

### C. Customers, channels and human handoff

**Q15 [R] — Who are the main customer groups the business serves?**  
Describe groups by service need or buying context. Do not provide real customer names, phone numbers, health data or other sensitive personal data.

**Q16 [R] — Through which channels do you want customers to contact the business?**  
List requested channels (for example, website chat, Instagram, SMS, messaging apps, email or phone). This is a business preference only; actual provider support and authorization are verified later by the platform operator.

**Q17 [R] — What types of conversations should the system handle on each channel?**  
Examples: general questions, product/service discovery, appointment requests, order status, post-purchase reminders, support issues. State what should remain human-only.

**Q18 [R] — When should a conversation be handed to a human?**  
List triggers such as complaint, refund dispute, uncertain price, safety issue, repeated misunderstanding, customer request or missing source data.

**Q19 [R] — Who or which team should receive a handoff, and during what hours?**  
Provide a role/team or business-controlled contact route. Do not send passwords, API keys or provider tokens in the questionnaire.

**Q20 [C] — What should happen when no staff member is available?**  
Choose the desired customer-facing behavior: acknowledge and queue, request a callback window, provide business hours, or another operator-reviewed option. Do not promise a response time unless the business can meet it.

### D. Knowledge and response behavior

**Q21 [R] — Which questions should the system be able to answer confidently?**  
List the most common FAQs and include approved answers or references where possible.

**Q22 [R] — Which documents or information sources are authoritative?**  
List source names/types (price list, service catalog, policy document, FAQ, booking tool). Do not send access credentials. Actual source connection is a separate operator task.

**Q23 [R] — What should happen when sources disagree or information is missing?**  
The platform default is to avoid guessing and either ask a clarifying question or route to a human. Note any business-specific escalation preference.

**Q24 [O] — What tone should customer responses use?**  
Examples: formal, warm, concise, expert, friendly or luxury/premium. Add examples of phrases to use or avoid.

**Q25 [O] — Are there wording, greeting, terminology or formatting preferences?**  
Specify preferred names for products/services, forms of address, emoji use and any brand-language restrictions.

### E. Contact preferences and post-purchase lifecycle

**Q26 [C] — Which post-purchase events should trigger a follow-up?**  
Examples: setup guidance, replenishment reminder, maintenance due, inspection due, subscription renewal, feedback request or service follow-up.

**Q27 [C] — For each follow-up, when is the useful time to contact the customer?**  
Specify the event anchor and time offset (for example, a fixed number of days after purchase or before a known due date). Avoid vague phrases such as “later” or “when appropriate.”

**Q28 [C] — During which local hours should business-initiated messages normally be sent?**  
State preferred contact windows and any days to avoid. These are preferences within the platform's legal, consent and provider restrictions; they do not grant permission to send.

**Q29 [C] — What is the preferred maximum contact frequency for each message category?**  
State the business preference. Platform frequency caps and opt-out controls remain independently enforced and may be stricter.

**Q30 [C] — What business purpose should each outbound message serve?**  
Examples: transactional update, service reminder, appointment reminder, requested support follow-up or marketing. Classify purposes accurately. Customer-specific consent/permission is checked separately and is never inferred from this answer.

### F. Data and source readiness

**Q31 [R] — What business records already exist, and where are they maintained?**  
Examples: customers, purchases, purchase items, products, appointments, service history, inventory or support cases. State whether records are in spreadsheets, a CRM, a booking tool or another system.

**Q32 [C] — Which records must be created or updated by the system?**  
Describe the business outcome and the fields at a business level. Actual Read/Write permission and exact field mapping are granted only after operator review.

**Q33 [R] — How are records uniquely identified and linked?**  
For example: order number, customer reference, booking ID or product code. If identifiers are inconsistent or unknown, state that clearly.

**Q34 [O] — Are there known data-quality or update problems?**  
Examples: duplicate customers, missing prices, stale stock, manual edits, inconsistent date formats or multiple sheets with conflicting values.

### G. Rules, exceptions and acceptance

**Q35 [R] — Which business-specific rules or exceptions must always be respected?**  
Examples: branch-specific pricing, appointment buffers, delivery exclusions, warranty conditions, age/service eligibility or approval requirements.

**Q36 [R] — Which situations require an immediate stop and human review?**  
List safety, legal, payment, privacy, complaint, identity or high-impact cases relevant to this business.

**Q37 [R] — Provide 5–10 example customer questions and the answer or action you would consider correct.**  
Use synthetic examples only. Do not include real customer records or private conversations without a separate approved process.

**Q38 [R] — Review the business summary prepared from your answers.**  
Confirm factual details or identify corrections. This confirmation validates the business description and preferences only; it does not approve platform permissions, source access, security exceptions, provider release or production activation.

### H. Information that must not be requested through this questionnaire

Do not ask the respondent to provide:
- passwords, API keys, access tokens, recovery codes or private keys;
- customer lists, phone numbers, email addresses or real message histories;
- payment-card or bank information;
- sensitive personal data unnecessary for configuration;
- direct Google, n8n, PostgreSQL, Qdrant or provider login access;
- permission to bypass consent, opt-out, security or platform retention controls.

The operator establishes connections using the approved credential flow after the business-specific source plan is prepared.

## 5. Answer processing and decision packet

A respondent's answer is not copied directly into a live config field. Each intake produces an internal Decision Packet with the following separation:

1. **Raw response snapshot:** exact answer, questionnaire version, respondent type, received timestamp and collection channel. Restricted internal record; no secrets or unnecessary personal data.
2. **Normalized business fact:** canonical field, normalized value, unit/time basis, locale/timezone context, source provenance and validation result.
3. **Operator interpretation:** proposed mapping, assumptions, conflicts and any clarification required. Interpretation is not represented as a respondent statement.
4. **Platform guard result:** allowed, constrained, blocked or not applicable. Includes the rule/policy version applied.
5. **Proposed Config revision:** schema-versioned draft only; not active and not runtime-readable until approved and activated internally.
6. **Unresolved items:** explicit OPEN list, affected feature and safe fallback/blocked behavior.
7. **Change history:** prior answer/config reference, exact diff, reason, actor, decision state and effective revision after activation.

Recommended internal states:
- RECEIVED
- NEEDS_CLARIFICATION
- NORMALIZED
- PROPOSED
- RESPONDENT_CONFIRMATION_REQUIRED
- RESPONDENT_CONFIRMED
- OPERATOR_REVIEW
- PLATFORM_BLOCKED
- READY_FOR_SETUP
- READY_FOR_TEST
- APPROVED_FOR_RELEASE
- ACTIVE
- SUPERSEDED
- REJECTED

These are proposed intake/deployment states, not the existing Business_Status or Config_Revision_Status enum. A separate implementation contract must choose and version final values.

## 6. Internal decision and approval matrix

| Decision type | Respondent role | Platform operator role | Final authority |
|---|---|---|---|
| Business facts (name, hours, services, languages, goals) | Supplies and corrects facts | Validates completeness, ambiguity and consistency | Operator accepts into the business Config draft |
| Business preferences (tone, requested channels, follow-up purpose/timing) | Requests preferences | Applies platform constraints and feature gates | Operator determines the permissible configuration |
| Source identity and schema mapping | Describes where information exists | Connects/creates Sheet, inspects actual tabs/headers and maps fields | Platform operator |
| Source access Read/Write/External-AI | May state the desired business use | Reviews data minimization, exact fields and security | Platform operator under fixed deny-by-default policy; respondent cannot grant access |
| Contact consent/STOP/START semantics | May describe the intended messaging use | Applies the platform's independent consent and opt-out logic | Platform rule; no business override |
| Retention requirements | May disclose contractual/regulatory needs | Assesses and maps to approved retention policy framework | Platform policy owner; no arbitrary duration from respondent answer |
| Credentials, provider lines/templates and webhook setup | No credential submission or technical authority | Performs secure connection and provider verification | Platform operator |
| Workflow deployment and production release | May confirm business requirements | Runs tests, reviews gates and prepares release | Platform owner/operator |
| Platform roles, SQL, cross-tenant access, security exceptions | No authority | No ad hoc exception; change through internal governance | Platform owner under documented change control |

There is no external business-owner approval API. A respondent confirmation can confirm facts/preferences; it cannot activate technical capabilities.

## 7. Decision retention, versioning and change control

### 7.1 Keep the questionnaire, answers, platform decision and active config distinct

Do not store all of these as one mutable row:
- questionnaire definition/version;
- received response snapshot;
- normalized business fact set;
- operator decision and interpretation;
- platform rule/policy version;
- proposed and active Config revision;
- source connection/mapping evidence;
- workflow deployment revision.

### 7.2 Immutable history

- Every questionnaire send references an immutable questionnaire version.
- A respondent correction creates a new response revision or a linked correction event; it does not overwrite the old answer.
- A platform rule/questionnaire change creates a new version with a reason, author, approval record, test impact and effective date.
- A Config change creates a new immutable Config revision and current-pointer transition; never mutate the active snapshot in place.
- A rollback creates a new revision from an intact prior snapshot.
- The system records both the **respondent-provided fact** and the **operator's normalized interpretation**. Do not rewrite one as the other.

### 7.3 Change request procedure

1. Capture the requested change and its source (respondent correction, operator finding, source change, provider change or platform rule update).
2. Classify it as a business fact/preference, source/deployment setup, or platform governance/security change.
3. Create a new intake/change record with exact prior and requested values.
4. Validate the answer and all affected dependent fields/rules.
5. Generate a before/after impact summary: changed fields, affected workflows, message categories, source mappings, acceptance cases and possible customer impact.
6. Obtain respondent confirmation only when a material business fact/preference needs confirmation.
7. Obtain internal operator/platform approval for Config activation, source permissions, security, retention, provider or deployment changes as appropriate.
8. Apply as a new version at the approved safe boundary.
9. Run only affected targeted synthetic tests plus mandatory release gates; never rerun unrelated accepted suites without an invalidating change.
10. Preserve the previous revision and record the final outcome/effective time.

An answer change may update a Config draft; it never directly changes a live sheet, source permission, provider credential, workflow or database row.

## 8. Storage and retention prerequisites

If questionnaire responses and decision packets are stored durably, they are governed business records. Before retaining real response snapshots in a production store:
- add a candidate Business-scoped M005 class `business_intake_answer_snapshot` for the retained answer/provenance snapshot;
- add a candidate Business-scoped M005 class `business_intake_decision_audit` for normalized/approved decision and change evidence;
- define the approved clock start, duration, expiry/disposition, minimum metadata, access boundary and legal-hold behavior for each class;
- enforce the same full Business_ID + record_class policy assignment, including composite FK/resolver controls;
- fail closed if the exact policy is missing or inactive.

These names are proposals and are not yet part of the frozen class catalog. Do not invent a TTL, store raw secrets or let a Platform governance policy stand in for a Business policy. A temporary manual collection process may be used only with the platform operator's approved data-handling/retention procedure; this document does not authorize collecting real customer data.

## 9. Operator-led setup path after intake

The intended sequence, matching the operator-led business model, is:

1. **Send questionnaire v1.** No account or panel is created for the business respondent.
2. **Collect and clarify answers.** Mark uncertain, missing and conflicting items explicitly.
3. **Prepare the Decision Packet.** Normalize facts, apply platform guardrails and draft a business-specific Config.
4. **Present a plain-language summary to the respondent.** Ask only for factual correction/confirmation where needed. No system access is granted.
5. **Platform operator creates or connects the business Sheets.** Select the actual spreadsheet/workbook and tabs using the authorized resource picker; do not type a guessed tab name as a substitute. If the source is new, create the operator-approved workbook and exact tabs/headers.
6. **Inspect actual headers and data dictionary.** Build the per-business schema mapping. Existing Crosswalk Read/Write/External-AI permissions remain deny-by-default; mapping does not itself grant permission.
7. **Bind credentials and provider resources through secure operator-controlled setup.** Never collect secrets in questionnaire answers or ordinary Sheets.
8. **Apply approved business rules and workflow-specific configuration.** Keep each business on its own dedicated workflow bundle built from shared templates.
9. **Run synthetic tests and no-send checks.** Test the exact source mapping, business rules, failure/ambiguity behavior, consent/opt-out gates, scheduled-contact constraints and operator handoff.
10. **Platform owner reviews release gates and activates the approved deployment.** Provider production release and outbound send remain separately authorized; a respondent confirmation is not a send authorization.

## 10. Question bank and rules governance

A future internal operator panel is optional. The same framework can initially be maintained as versioned repository documents and controlled templates.

The question bank itself is a governed product artifact:
- stable Question_IDs; semantic meaning cannot be silently reused;
- versioned wording, options, validation and dependency rules;
- approved field/schema mapping;
- explicit defaults or NO_DEFAULT;
- explicit feature blocked when missing;
- tests for answer parsing, ambiguity, contradiction, invalid options and downstream mapping;
- migration notes when a question changes or splits.

Platform-wide rule changes require an internal change record, impact analysis, tests against representative synthetic business profiles, an internal approval and a new policy/config version. Business respondents do not approve platform-wide policy changes.

## 11. Reclassification of the existing open decisions

Earlier documents used the broad label "owner decisions." For onboarding, this was ambiguous. Reclassify those items as:

- **Business Intake Inputs:** business-specific facts/preferences that should be asked in the questionnaire and mapped within fixed schemas. Examples: business hours/timezone/language, services, goals, commercial source of truth, customer interaction preferences, follow-up purposes/timing, escalation and data inventory.
- **Platform Governance Decisions:** Business_ID issuance, security roles/grants, tenant isolation, source access, consent precedence, platform retention architecture, migration sequence, provider technical gates and production release. These are controlled internally; they are not delegated to a business owner or requested as open-ended questionnaire decisions.
- **Operator Setup Tasks:** actual Sheet/workbook selection, schema mapping, credentials, channel/provider verification, templates/lines, workflow deployment and tests. These are performed by the platform operator after intake.
- **Internal Architecture Decisions:** physical store/schema, API signatures, migration IDs, state models, technical roles, cursor coordination and implementation strategy. These are settled by the platform owner/engineering process, not by customer preference.

A respondent's answer may expose a new requirement, but it does not automatically reopen or override a Platform Governance Decision. The operator either maps it to an existing supported option, proposes a bounded enhancement through internal change control, or marks the requested feature unsupported/blocked.

## 12. Current implementation boundary

This framework does not authorize:
- creating a respondent login, external owner panel or external API;
- exposing n8n, PostgreSQL, Sheets, Qdrant or credentials;
- changing M001–M004, writing M005/M006 SQL or changing migration manifests;
- changing role/grant design or enabling source Read/Write/External-AI;
- storing real customer data or sending live SMS/provider messages;
- activating a business workflow.

It defines the intended questionnaire-led business onboarding model and the prerequisites for building the operator-led setup path. All technical changes remain subject to the existing internal gates.

**Evidence boundary:** Architecture and questionnaire design only. No external respondent was contacted, no real answers/customer data were collected, no form/panel was created, no Sheet/DB/workflow/credential/provider/Docker/runtime mutation occurred, and no tests were executed.


## 13. Sheet mapping follow-up

The v1 question bank is historical and superseded by the simplified Persian-only V3. Its old Q11 asking the respondent for price currency/unit must not be used. Under DEC-24, V3 does not collect currency or denomination: the operator verifies the internal inventory/price authority, and the Config Engine projects the verified versioned profile into `Pilot_Business_Config.Price_Currency_Unit`. Q10 in V3 only records price-list readiness. Q16 in the historical V1 questionnaire was a requested channel only and is not an Enabled_Domains value.


## 14. Persian respondent-facing rendering

A Persian, respondent-facing copy of the v1 questionnaire is available in `BUSINESS_INTAKE_QUESTIONNAIRE_FA_V1_2026-11-17.md`. It preserves the same stable Q01–Q38 identifiers, required/conditional/optional markers and the security boundary. It is a questionnaire document only; no form, external account or submission endpoint is provisioned.


## 15. Historical: Bounded intake controls — V2 (superseded by V3)

This section records the historical design transition from open-ended V1 to bounded V2. V2 and its validation contract are archived and must not be used for new business intake. The current respondent-facing questionnaire is the simplified Persian-only V3 defined in section 16.

The V2 contract uses closed catalogues, explicit multi-select maxima, numeric/time ranges, structured repeat groups and short review-only text. Examples include: at most 3 goals/languages, 20 branches in the form, 30 initial catalogue items, 5 offers, 15 FAQs, 5 requested channels, 5 post-purchase event types, 1–3 triggers per event (max 3), up to 2 contact windows/day, per-category contact preference 0–3 per rolling 7 days, total business-initiated preference 0/1/3/5/7 per rolling 7 days, and message purpose selected from a fixed catalogue.

The number/time options above are proposed intake limits, not legal maxima. The effective behavior is bounded again by internal platform policy, provider/country rules, per-contact permission and the implemented feature set. No unlimited option exists. Business respondents can add a short Other note only as a review request; they cannot extend a shared enum, create a capability or grant a permission.

Before V2 is sent to a real business, internally approve the actual language/channel/domain/interaction/event catalogues, timezone and currency pickers, country/provider contact windows and final system frequency caps. Run the new synthetic intake-validation cases first. No live form has been created and no real answer has been collected.


## 16. نسخه ساده‌شده V3 — پرسش‌نامه پاسخ‌دهنده و تأیید پس از پیشنهاد (2026-11-17)

نسخه فعال پرسش‌نامه پاسخ‌دهنده اکنون BUSINESS_INTAKE_QUESTIONNAIRE_FA_V3_SIMPLE_2026-11-17.md است و قرارداد اعتبارسنجی و مرحله تأیید آن در PHASE1_PHASE4_SIMPLE_BUSINESS_INTAKE_SCHEMA_AND_OWNER_CONFIRMATION_FLOW_DRAFT_2026-11-17.md قرار دارد. نسخه V2 سی‌وهشت‌سؤالی و قرارداد اعتبارسنجی آن برای سابقه نگهداری می‌شوند و دیگر برای ارسال به صاحب کسب‌وکار استفاده نمی‌شوند.

اصول تغییر:
- پرسش‌نامه از ۳۸ مورد تخصصی به ۱۰ سؤال پایه کاهش یافته است.
- زبان فعلی فقط فارسی است؛ انتخاب زبان از فرم حذف شده و یک تنظیم ثابت پلتفرم است.
- دریافت مکان به شهر و نشانی اصلی/نشانی شعب محدود است. محدوده پوشش، شعاع خدمت، محله، کدپستی و مرزبندی جغرافیایی پرسیده نمی‌شود.
- صاحب کسب‌وکار فقط نام، معرفی کوتاه، شهر/نشانی، ساعات فعالیت، محصولات/خدمات اصلی، انتظار کلی از سیستم، لحن، طول پاسخ، سقف ترجیحی پیام خودکار و وضعیت آماده‌بودن اطلاعات را اعلام می‌کند.
- صاحب کسب‌وکار نقش انسانی، مقصد ارجاع، کانال، خط ارسال، provider، قالب پیام، رویداد دقیق پس از خرید، زمان‌بندی تخصصی، نوع پیام، دسته‌بندی مشتری، شناسه، مدل داده، منبع، دسترسی، قاعده اجرایی یا شرط توقف را انتخاب نمی‌کند.
- این موارد از الگوها و کاتالوگ‌های داخلی پلتفرم و بررسی اپراتور ساخته می‌شوند؛ در صورت نیاز، اپراتور فقط یک سؤال تکمیلی مشخص و مرتبط مطرح می‌کند.
- صاحب کسب‌وکار پس از آماده‌شدن پیشنهاد پیکربندی، خلاصه‌ای شامل اطلاعات و ترجیحات ثبت‌شده، قابلیت‌های پیشنهادی، سقف مؤثر پیام و موارد مسدود/نیازمند بررسی را می‌بیند و فقط صحت اطلاعات/ترجیحات را تأیید یا اصلاح می‌کند.
- این تأیید، مجوز فنی، رضایت مخاطبان، دسترسی منبع، مجوز provider، اجازه ارسال یا تأیید انتشار نیست.

تغییر V3 محدوده اختیارات داخلی اپراتور/حاکمیت پلتفرم را کاهش نمی‌دهد و هیچ‌یک از کنترل‌های امنیت، رضایت، نگهداری داده، مجوز provider، حداقل‌دسترسی و release را به صاحب کسب‌وکار منتقل نمی‌کند. هیچ فرم زنده، پنل، API، اتصال شیت، تغییر DB، مجوز، workflow یا تست اجرایی در این تغییر ایجاد نشده است.


## 17. عدم استفاده از taxonomy ثابت در نسخه فعلی (2026-11-17)

در نسخه ساده V3 هیچ فهرست ثابت دسته‌بندی صنعت/نوع کسب‌وکار به پاسخ‌دهنده ارائه نمی‌شود و او هیچ دسته‌ای انتخاب نمی‌کند. متن اصلی Q02 با همان بیان صاحب کسب‌وکار حفظ می‌شود. در صورت نیاز، پلتفرم/اپراتور می‌تواند برداشت داخلیِ توصیفی و شواهد‌محور بسازد؛ این برداشت برچسب ثابت، taxonomy بسته یا تک‌دسته اجباری نیست. قرارداد کامل آن در `PHASE1_PHASE4_INTERNAL_BUSINESS_INTERPRETATION_AND_BIAS_CONTROL_CONTRACT_DRAFT_2026-11-17.md` ثبت شده است.


## 18. برداشت داخلی منعطف به‌جای دسته‌بندی ثابت (2026-11-17)

پاسخ‌دهنده دسته‌بندی نمی‌کند و پلتفرم نیز به taxonomy ثابت صنعت/شغل وابسته نمی‌شود. در صورت نیاز، اپراتور از روی Q02/Q05/Q06 یک برداشت توصیفی داخلی آماده می‌کند. این برداشت باید شواهد‌محور، چندوجهی، قابل اصلاح، قابل رد و در صورت کمبود اطلاعات نامشخص بماند. از نام برند یا شهر برای حدس‌زدن نوع فعالیت، مشتری، قیمت یا رفتار استفاده نمی‌شود. برداشت داخلی به‌تنهایی قابلیت، مجوز، منبع، workflow یا سیاست را فعال نمی‌کند.



## 16.7 DEC-24 — Currency and price-unit authority for V3

The old V1 Q11 is historical only. Do not ask the business respondent to identify or choose currency, denomination, amount scale, price master, inventory resource or technical source.

The current V3 Q10 asks only whether a price list is ready. It is not evidence of price source, amount, currency, denomination or permission. The authoritative source is:
1. the internally verified inventory price field when it contains the price and explicit unit/scale metadata; or
2. a formally designated price master reconciled to the exact inventory item/SKU/variant/location/effective period when inventory stores quantity only.

The business profile/configuration plane stores the approved projection; it is not the amount authority. A respondent can report a discrepancy but cannot override the verified source. Missing, stale, ambiguous or conflicting unit evidence blocks price-dependent behavior.
