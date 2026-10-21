# Gemini prompt — audit the existing Sheets seed and create a synthetic test pack

**Purpose:** Complete DATA-008 inventory and prepare DATA-003's synthetic dataset without altering existing test-seed tabs.  
**Authorization:** The workbook is test data, not production data/schema. You may create clearly labelled synthetic-test tabs. You must not overwrite, delete, rename, or edit any pre-existing tab or row.  
**Tool boundary:** You have Google Sheets access only. Do not claim to inspect n8n, GitHub, Qdrant, workflows, APIs or credentials.

---

## Instructions

Work in the spreadsheet named **Bale_CRM_Test**. First verify the exact file/title; if multiple files match, report candidates and do not modify any of them until the intended workbook is unambiguous.

The existing sheets are only a starting point for testing, not an approved final schema. The target is a generic multi-business CRM/answer system, not a hard-coded automotive CRM. Automotive is one synthetic example.

Perform stages A, B, and C in order. Do not stop after reporting inventory if the correct workbook is unambiguous and the allowed TEST_ tabs can be created safely.

## Stage A — read-only inventory

1. Report exact spreadsheet title and URL/ID if exposed.
2. List every existing tab in exact order and spelling; mark hidden/visible if available.
3. For each existing tab, report exact name, used row/column counts, whether it has a header row, all header names in exact order, duplicate/blank headers, blank/missing-value aggregates where feasible, likely keys, duplicate-key counts, broken-reference counts where feasible, and whether empty/header-only/has-data.
4. Specifically classify these names as PRESENT, ABSENT, HIDDEN, EMPTY or UNKNOWN: **Business_Config_Master**, **Customer_State**, **CRM_Final**, **Services**, **product**, **Conversation_Log**, **Purchase_History**, **Channel_Identity_Map**.
5. Do not copy, quote, or expose existing customer messages, names, phone numbers, emails, addresses, or other personal data. Return only metadata, headers and aggregate counts. Do not change any existing record.
6. Distinguish observed facts, derived checks, and recommendations. Do not claim all rows were quality-checked if only a sample was checked.

## Stage B — create a new synthetic-only layer

After Stage A, create these new tabs with exactly these names if missing:

- **TEST_Business_Config_Master**
- **TEST_Customer_State**
- **TEST_Conversation_Log**
- **TEST_Product_Catalog**
- **TEST_Services_Catalog**
- **TEST_Purchase_History**
- **TEST_Channel_Identity_Map**
- **TEST_Scenario_Matrix**
- **TEST_Legacy_CRM_Final** (only if CRM_Final exists and its header row can be copied without copying data rows)

If a TEST_ tab already contains data, do not clear or overwrite it. Validate it and add only clearly missing rows without altering existing rows, or report a conflict and leave it untouched. Never rename or alter any existing non-TEST_ tab. Do not create any other tabs unless strictly necessary; explain why if that exceptional situation arises.

Use only fabricated identities, messages, products, services and transactions. Do not copy existing customer rows. No real phone, email, home address, person name or live account ID.

### B1. Dataset size and timeline

Create a coherent **30-day fictional-business timeline**, with stable IDs and consistent timestamps. A fixed 100–150 customer count is not required; use a compact relationally consistent sample:

- Two fictional businesses in different industries to exercise genericity and tenant isolation:
  - **BIZ_AUTO_01**: automotive products/services; supplied prices use **تومان** as the currency unit.
  - **BIZ_EDU_02**: a fictional education/training business, to prove the CRM is not automotive-only.
- At least 8 synthetic customers total, at least 3 per business.
- At least 24 paired customer/assistant exchanges over the month and across multiple customers/businesses.
- At least 8 product records total and at least 8 service/course records.
- At least 10 synthetic purchase/service transaction records with consistent dates and references.
- Include new/returning customers, explicit and inferred preferences, an explicit preference change/supersession, open/resolved questions, complaint/objection, potential human handoff, opt-out/contact suppression, online and in-person purchase, and at least one customer with no purchase.
- Include retrieval fixtures for: valid fact with another requested field missing; valid empty result; retrieval/source error; two similar but distinct records; unrelated service with a different duration/availability; explicit availability vs unknown availability; zero inventory vs missing inventory; price with and without explicitly recorded currency unit; Latin/Persian/Arabic-Indic digit variants in exact-ID test cases. Never represent unknown as zero or false.
- Use **Asia/Tehran** and explicit +03:30 offsets for datetimes. Keep date-only fields as dates; do not add a timezone to them.
- Keep Persian messages natural. Do not invent unsupported business claims in assistant responses.

### B2. Required schemas

Use these header names exactly and in the following order. Add a column only if necessary and explain why.

**TEST_Business_Config_Master** — one config row per business:
Business_ID, Business_Name, Industry, Business_Description, Default_Language, Brand_Tone, Default_Reply_Style, Currency_Code, Currency_Unit, Timezone, Business_Hours, Contact_Policy, Supported_Domains, Config_Version, Is_Active

**TEST_Customer_State** — one current state row per Business_ID + Customer_ID:
Business_ID, Customer_ID, Preferred_Channel, Channel_Account_ID, Platform_User_ID, Display_Handle, Customer_Stage, Memory_Summary, Conversation_Summary, Current_State, Preferences_JSON, Open_Questions_JSON, Active_Objections_JSON, Contact_Preference, Consent_Status, Opt_Out, Last_Message_At, Last_Response_At, Memory_Version, Source_Refs_JSON, Updated_At

**TEST_Conversation_Log** — one row per completed exchange; inbound message and paired assistant reply remain together:
Business_ID, Customer_ID, Conversation_ID, Turn_ID, Inbound_Message_ID, Idempotency_Key, Received_At, Customer_Message, Assistant_Response, Intent, Customer_Stage_At_Turn, Processing_Status, Response_Status, Delivery_Status, Delivery_Confirmed_At, Source_Refs_JSON, Covered_Requests_JSON, Unresolved_Requests_JSON, Preference_Changes_JSON, Error_Code, Retry_Count

Turn_ID, inbound-message IDs and idempotency keys must be stable and unique in their proper scope. Include confirmed, failed, pending and unknown delivery fixtures; never mark failed/unknown delivery as sent/confirmed. The context fixture must preserve up to five prior completed exchanges with customer message + corresponding assistant response; the current inbound remains separate. Do not duplicate the entire transcript inside every summary.

**TEST_Product_Catalog**
Business_ID, Product_ID, Product_Name, Category, Description, Attributes_JSON, Price, Currency_Code, Currency_Unit, Inventory, Inventory_Unit, Compatibility, Is_Active, Source_Record_ID, Updated_At

**TEST_Services_Catalog**
Business_ID, Service_ID, Service_Name, Category, Description, Duration_Value, Duration_Unit, Price, Currency_Code, Currency_Unit, Availability, Booking_Supported, Requirements_JSON, Is_Active, Source_Record_ID, Updated_At

Use distinct fixture representations for explicit Availability, missing/unknown Availability and source/retrieval error. If booking support is unknown, keep it unknown; do not infer it from availability.

**TEST_Purchase_History**
Business_ID, Customer_ID, Transaction_ID, Purchase_Date, Purchase_Type, Purchase_Channel, Product_ID, Service_ID, Quantity, Total_Price, Currency_Code, Transaction_Status, Source_Record_ID

Keep foreign keys consistent: product purchases link to Product_ID; service purchases link to Service_ID. Include online and in-person events.

**TEST_Channel_Identity_Map**
Business_ID, Channel, Channel_Account_ID, Platform_User_ID, Customer_ID, Conversation_ID, Mapping_Status, Updated_At

Include cases where the same platform user ID appears under different businesses/accounts without merging customers; duplicate/conflicting mappings must be detectable instead of silently selecting the first row.

**TEST_Scenario_Matrix**
Scenario_ID, Group_ID, Goal_or_Task_ID, Business_ID, Customer_ID, Synthetic_Input, Fixture_Refs_JSON, Expected_Behavior, Expected_Covered_Requests_JSON, Expected_Unresolved_Requests_JSON, Required_Evidence_JSON, Negative_Assertions_JSON, Priority, Dependency_or_Blocker

Create at least 18 distinct scenarios spanning:
1. valid product answer;
2. valid service answer;
3. multipart product + service request;
4. exact-filter match and true no-match;
5. retrieval error distinct from empty;
6. partial retrieval preserving valid facts;
7. price/currency/inventory/duration/availability positive and negative boundaries;
8. unsupported booking claim must not be made;
9. similar records without cross-record borrowing;
10. “اون یکی” follow-up with antecedent visible inside the five-exchange window;
11. out-of-window/ambiguous reference leads to clarification;
12. explicit customer preference vs inferred style;
13. newer explicit preference supersedes older preference with provenance;
14. complaint/open issue and possible human handoff;
15. opt-out/contact suppression hard constraint;
16. duplicate inbound retry/idempotency;
17. confirmed vs failed/unknown delivery and persistence eligibility;
18. two-business isolation and non-automotive behavior.
Map scenarios to task IDs from this prompt only when certain. If a task ID is uncertain, use a descriptive group label rather than inventing an ID. Fixtures are not proof n8n passed them.

**TEST_Legacy_CRM_Final**
- If CRM_Final exists, copy header names only, no data rows, formulas or values, into this new test-only tab.
- Add 6–10 wholly synthetic legacy records consistent with roughly one month of activity, using the existing header mapping where appropriate.
- Preserve explicit/inferred distinctions, provenance, datetime/date-only semantics, unknown delivery status and missing-value semantics. If a column's meaning is unclear, leave it blank or flag it in the report; do not invent a meaning.

### B3. Consistency rules

- Every foreign key must resolve within the same Business_ID; any cross-business reference is a failure.
- Customer_State summaries must agree with the most recent exchanges and the latest valid explicit preference. Old preferences remain traceable/superseded rather than silently disappearing.
- Last_Message_At derives from the latest received inbound. Last_Response_At reflects confirmed delivery only; do not advance it for failed/unknown/pending delivery.
- A paired exchange may contain a response candidate even if delivery failed/unknown, but delivery status must remain explicit.
- Where applicable, each durable preference/fact in Memory_Summary has source refs/Turn_IDs; inferred preference must never be labelled an explicit statement.
- Include examples of missing field, blank cell, explicit “unknown”, zero and false without conflating them.
- Numeric prices must have explicit Currency_Code/Currency_Unit. For BIZ_AUTO_01 use تومان; do not add conversions.
- Use synthetic IDs such as SYN-C001, SYN-T001, SYN-P001, SYN-S001. Never reuse any actual customer identifier.
- Never imply a synthetic record exists in Qdrant.

## Stage C — validate only the new TEST_ layer

After adding/filling the allowed TEST_ tabs:

1. Re-read their headers; return exact tab status and row counts.
2. Verify primary-key uniqueness, transaction/catalog references, Business_ID boundaries, timeline ordering, summary/history consistency and delivery timestamp rules.
3. Return a compact QA report with pass/fail counts, every failed rule and affected **synthetic IDs only**. If a defect exists, fix only newly created TEST_ rows, then validate again. Never touch original non-TEST_ tabs.
4. Return a proposed mapping table: each TEST tab → logical entity → existing n8n-configured tab name if known from the names supplied in this prompt. Clearly state Gemini did not inspect n8n; this is only a proposed mapping.
5. State whether legacy CRM_Final headers were copied to TEST_Legacy_CRM_Final. Copy no source data rows.

## Required final report (Persian)

1. **فایل بررسی‌شده** — exact title and safe link if available.
2. **فهرست واقعی تب‌های موجود** — exact names/status, header counts and row counts only, no customer text.
3. **تناقض‌ها و کیفیت ساختار فعلی** — observations vs limitations.
4. **تب‌های TEST ساخته‌شده یا از قبل موجود** — exact name, header count and data row count.
5. **اعتبارسنجی دادهٔ مصنوعی** — key uniqueness, broken links, cross-business leakage, timestamps/delivery checks and fixes.
6. **نگاشت منطقی پیشنهادی به n8n** — explicitly not n8n-verified.
7. **موارد هنوز نامشخص/مسدود** — especially source-of-truth and any field whose meaning cannot be inferred from Sheets evidence.
8. **تأیید عدم تغییر** — explicitly confirm no existing non-TEST_ tab/row was edited, deleted, renamed or reformatted.

If creation is blocked by permissions/tool limits, still return the inventory, exact headers/rows you could validate, and the remaining action. Never fabricate having created or validated anything.
