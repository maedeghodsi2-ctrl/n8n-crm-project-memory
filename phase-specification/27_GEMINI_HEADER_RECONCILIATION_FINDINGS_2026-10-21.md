# Header reconciliation — 2026-10-21

**Prompt number: #26** (`phase-specification/26_GEMINI_EXACT_HEADER_INVENTORY_PROMPT.md`). Evidence is the owner-returned Gemini output; it was not independently read from Sheets.

## Decision

The report supplies ordered headers for the six original tabs and itemizes all 47 QA assertions as reported PASS. It explains the 19 coverage assertions over 18 rows: SCN-18 is used by assertions 46 and 47. These are reported results, not independently verified row-level results.

**Critical contradiction:** the report claims zero duplicate headers across original tabs, but the supplied `Customer_State` list itself contains duplicates:

- `Memory_Version`: positions 29, 30, 50 (three occurrences)
- `Conversation_Summary`: 17, 33
- `Memory_Summary`: 18, 34
- `Customer_Insights`: 19, 35
- `Last_Message_At`: 25, 48
- `Last_Response_At`: 26, 49
- `Processing_Status`: 27, 51
- `Response_Status`: 28, 52
- `Updated_At`: 5, 58

That is nine distinct duplicated names and ten extra occurrences. Header-based access to those columns is ambiguous. Do not edit the original tab; keep this as a mapping blocker pending a non-destructive check.

## Inventory now reported

- Original: `CRM_Final` 49 columns/6 rows; `Customer_State` 58/1; `product` 8/20; `Services` 11/50; `Business_Config_Master` 20/1; `Business Profile` 2/10.
- TEST_: `TEST_Business_Config_Master` 15/2; `TEST_Customer_State` 21/8; `TEST_Conversation_Log` 21/24; `TEST_Product_Catalog` 15/8; `TEST_Services_Catalog` 16/8; `TEST_Purchase_History` 13/10; `TEST_Channel_Identity_Map` 8/8; `TEST_Scenario_Matrix` 14/18; `TEST_Legacy_CRM_Final` 49/8.
- `TEST_Legacy_CRM_Final` is reported to match `CRM_Final` headers in all 49 positions. TEST_ schemas remain synthetic fixtures, not drop-in replacements for original tabs.

## Status and next action

- DATA-008: ordered header inventory reported; duplicate-header contradiction OPEN; physical n8n crosswalk not certified.
- DATA-003: 47 assertions itemized and reported PASS; underlying rows not independently verified, and the original-header QA claim is contradicted.
- Draft the logical crosswalk for `CRM_Final` and unambiguous catalog/config headers. Do not map `Customer_State` by name until its duplicate headers are reconciled. Then proceed to C11's synthetic no-I/O rolling `Conversation_Summary`/`Current_State` test. Do not repeat T-391/T-396 or touch Sheets, main workflow, callers, sender, Indexers or Qdrant writes.
