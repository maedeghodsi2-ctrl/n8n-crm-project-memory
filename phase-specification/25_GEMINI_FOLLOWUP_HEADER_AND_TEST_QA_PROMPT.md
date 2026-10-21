# Gemini follow-up — exact header crosswalk and numeric QA for Bale_CRM_Test

**Purpose:** Close only the evidence gaps left by the returned report for DATA-008 and DATA-003.  
**Workbook:** Bale_CRM_Test — https://docs.google.com/spreadsheets/d/13lzf5dHPRnVM2TNbVsdQLMPtvDxtw9zTsNV-TWHYlh4/edit  
**Scope:** Google Sheets only. Do not claim to inspect n8n, GitHub, Qdrant, workflow code or credentials.

## Non-negotiable safety rules

1. Never show, copy, quote or export any old customer message, name, phone, email, address or personal field value. Existing tabs are read-only. Do not edit, delete, rename, reformat or write to any non-TEST_ tab.
2. TEST_ tabs contain synthetic test data and may be inspected. Preserve their current rows unless a concrete structural or synthetic-data defect is verified. If a defect needs a change, edit only the relevant TEST_ tab, avoid destructive bulk rewrites, and state exactly what was changed.
3. Do not claim a header is correct based only on its column count. Return the exact ordered header names for each tab, without any row values.
4. Do not infer or invent n8n configuration. The mapping below is a proposed logical mapping only.
5. Report only what you actually read or checked. Separate counts from samples and distinguish unknown from zero.

## Stage 1 — exact current inventory

Re-read the workbook and report:
- Exact workbook title and URL/ID.
- Every tab in current order, exact spelling and visibility.
- For each tab: total used row count, data row count excluding a single header row, used column count, blank/duplicate header counts, and exact ordered header list.
- For original non-TEST_ tabs, inspect metadata/header row only plus aggregate counts. Do not print any data row content.
- For every existing original tab report blank/empty cell totals per column where feasible, duplicate-key counts and broken-reference counts only if a safe key/reference contract is evident. If no safe key contract exists, say UNKNOWN rather than guessing.
- Compare current original tab inventory to these values returned in the prior report:
  - CRM_Final: 49 columns, 6 data rows
  - Customer_State: 58 columns, 1 data row
  - product: 8 columns, 20 data rows
  - Services: 11 columns, 50 data rows
  - Business_Config_Master: 20 columns, 1 data row
  - Business Profile: 2 columns, 10 data rows
  Report any difference as a metadata-count mismatch only; never reveal old row values.

## Stage 2 — exact schema verification of all TEST_ tabs

Return the exact current ordered header list and data-row count for every one of these tabs. Compare against the expected headers below. Column counts alone do not pass this check.

**TEST_Business_Config_Master** (15):
Business_ID, Business_Name, Industry, Business_Description, Default_Language, Brand_Tone, Default_Reply_Style, Currency_Code, Currency_Unit, Timezone, Business_Hours, Contact_Policy, Supported_Domains, Config_Version, Is_Active

**TEST_Customer_State** (21):
Business_ID, Customer_ID, Preferred_Channel, Channel_Account_ID, Platform_User_ID, Display_Handle, Customer_Stage, Memory_Summary, Conversation_Summary, Current_State, Preferences_JSON, Open_Questions_JSON, Active_Objections_JSON, Contact_Preference, Consent_Status, Opt_Out, Last_Message_At, Last_Response_At, Memory_Version, Source_Refs_JSON, Updated_At

**TEST_Conversation_Log** (21):
Business_ID, Customer_ID, Conversation_ID, Turn_ID, Inbound_Message_ID, Idempotency_Key, Received_At, Customer_Message, Assistant_Response, Intent, Customer_Stage_At_Turn, Processing_Status, Response_Status, Delivery_Status, Delivery_Confirmed_At, Source_Refs_JSON, Covered_Requests_JSON, Unresolved_Requests_JSON, Preference_Changes_JSON, Error_Code, Retry_Count

**TEST_Product_Catalog** (15):
Business_ID, Product_ID, Product_Name, Category, Description, Attributes_JSON, Price, Currency_Code, Currency_Unit, Inventory, Inventory_Unit, Compatibility, Is_Active, Source_Record_ID, Updated_At

**TEST_Services_Catalog** (16):
Business_ID, Service_ID, Service_Name, Category, Description, Duration_Value, Duration_Unit, Price, Currency_Code, Currency_Unit, Availability, Booking_Supported, Requirements_JSON, Is_Active, Source_Record_ID, Updated_At

**TEST_Purchase_History** (13):
Business_ID, Customer_ID, Transaction_ID, Purchase_Date, Purchase_Type, Purchase_Channel, Product_ID, Service_ID, Quantity, Total_Price, Currency_Code, Transaction_Status, Source_Record_ID

**TEST_Channel_Identity_Map** (8):
Business_ID, Channel, Channel_Account_ID, Platform_User_ID, Customer_ID, Conversation_ID, Mapping_Status, Updated_At

**TEST_Scenario_Matrix** (14):
Scenario_ID, Group_ID, Goal_or_Task_ID, Business_ID, Customer_ID, Synthetic_Input, Fixture_Refs_JSON, Expected_Behavior, Expected_Covered_Requests_JSON, Expected_Unresolved_Requests_JSON, Required_Evidence_JSON, Negative_Assertions_JSON, Priority, Dependency_or_Blocker

**TEST_Legacy_CRM_Final**:
Must have exactly 49 headers matching the current CRM_Final header names in identical order. Report whether every header matches, using only header names; no CRM_Final data rows may be copied or displayed.

If any TEST_ header order/name differs:
- First report the exact mismatch position, expected header, actual header, and any missing/extra headers.
- Only correct that TEST_ tab if you can preserve row-to-field alignment with confidence. Do not clear rows or regenerate the entire dataset merely to fix headers.
- If a safe correction is not possible, stop before editing and give exact remediation steps.
- After a correction, rerun the header comparison and affected consistency checks.

## Stage 3 — numeric QA on TEST_ data only

Check and report numerical totals plus failures/affected synthetic IDs only:

1. Row/ID integrity:
   - row counts excluding headers;
   - duplicate counts for Business_ID in config; composite Business_ID + Customer_ID in state; Turn_ID, Inbound_Message_ID and Idempotency_Key in their defined scopes; Product_ID and Service_ID within business; Transaction_ID; channel identity composite keys; Scenario_ID;
   - blank primary/composite-key counts.
2. Foreign keys and tenant isolation:
   - broken customer/business/product/service/transaction/channel references;
   - cross-Business_ID reference count;
   - ambiguous duplicate configuration or identity mapping count.
3. Conversation and context:
   - exactly 24 reported exchange rows, if that remains true;
   - each paired exchange contains a customer message and paired assistant response candidate;
   - all timestamps in order and within the intended 30-day timeline;
   - current inbound is not counted as one of the five prior completed exchanges;
   - every prior exchange in the Recent_Turns fixture includes both customer message and assistant response;
   - explicit preferences retain provenance; inferred preferences are not labelled explicit; a later explicit preference does not delete prior history.
4. Delivery semantics:
   - Last_Response_At matches the latest confirmed delivery only;
   - failed/unknown/pending deliveries do not advance Last_Response_At;
   - Delivery_Confirmed_At is populated only when Delivery_Status=confirmed;
   - report inconsistent records as synthetic IDs only.
5. Business/catalog semantics:
   - product/service IDs and references remain inside Business_ID;
   - automotive prices, if numeric, explicitly use تومان as the currency unit;
   - distinguish Inventory=0 from missing/unknown inventory;
   - distinguish explicit Availability, unknown/missing Availability and source error;
   - do not infer Booking_Supported from Availability;
   - missing, blank, explicit unknown, zero and false remain distinct;
   - online and in-person purchase fixtures both exist.
6. Scenario coverage:
   - number of rows in TEST_Scenario_Matrix;
   - count and list of scenario categories represented among: product, service, mixed-domain, exact no-match, retrieval error, partial retrieval, price/currency/inventory/duration/availability boundary, booking claim, unrelated-record exclusion, recent reference, out-of-window clarification, preference/provenance, preference supersession, complaint/human handoff, opt-out, idempotency, delivery/persistence, multi-business isolation and non-automotive behavior.
   - report any missing categories; do not claim coverage merely because the scenario title mentions an outcome without supporting fixture data.

If a consistency defect is discovered, correct only the minimum necessary cells in TEST_ tabs, preserve existing synthetic rows and IDs, document every change, then rerun relevant checks. Do not change the original workbook layer.

## Required response (Persian)

A. Exact current workbook/tab inventory (headers only; no old row values).  
B. Header matching table for all nine TEST_ tabs: expected count, actual count, exact order-match PASS/FAIL.  
C. Numeric QA scoreboard with checks run, pass count, fail count, not-checkable count.  
D. Every failed check with synthetic IDs only and whether corrected.  
E. Current TEST_ row counts after any permitted correction.  
F. Proposed TEST_ logical-entity mapping, clearly labelled not verified against n8n.  
G. Clear confirmation that no original non-TEST_ tab or row was changed.

Do not return a generic “all passed” response: every QA claim must have a count or a clear not-checkable reason.
