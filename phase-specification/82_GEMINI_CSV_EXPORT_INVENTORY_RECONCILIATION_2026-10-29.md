# Reconciliation of the supplied CRM CSV export inventory — 2026-10-29

Status: the supplied export-count reconciliation is complete. Live Google Spreadsheet identity and exact physical schema remain unverified. This document does not authorize deletion or migration.

## Evidence boundary

The provided script reads local CSVs matching Bale_CRM_Test_*.csv. It lists 35 such CSVs, plus CRM_Test_Data_Pack_V2.xlsx and input_file_0.png. It does not query Google Sheets, expose a Spreadsheet File ID/URL or modification timestamp, or inspect the XLSX workbook's sheets. Thus 35 is established for the supplied CSV export set, not independently for the live workbook.

## Export composition

| Group | Count | Decision |
|---|---:|---|
| Original tabs: Business_Config_Master, Business Profile (export filename uses Business_Profile), CRM_Final, Customer_State, Services, product | 6 | KEEP_PROTECTED |
| TEST scenario/data fixtures | 9 | KEEP_TEST_FIXTURE |
| TEST Adapter V1 fixtures/contracts | 5 | KEEP_TEST_FIXTURE |
| V2 candidate fixtures/schema/support tabs other than reports | 13 | KEEP_TEST_FIXTURE / review-only |
| V2_FIELD_DICTIONARY_FA and V2_SCHEMA_AUDIT_FA | 2 | KEEP_TEST_FIXTURE / reference material |
| Total | 35 | No deletion candidate established |

This reconciles the prior 15/33/35 counts for the export snapshot: 15 was an older snapshot; 33 matches the 35-grouping without the two report tabs; 35 includes those two tabs. It does not prove the live tab count today.

## Reported dimensions

Rows below are the supplied pandas parsed-row count; the script adds one presumed header row and uses on_bad_lines='skip', so these are not independently verified physical dimensions.

| Export label | Data rows | Columns |
|---|---:|---:|
| Business_Config_Master | 1 | 20 |
| Business_Profile | 10 | 2 |
| CRM_Final | 6 | 49 |
| Customer_State | 1 | 58 |
| Services | 50 | 11 |
| product | 20 | 8 |
| TEST_Adapter_V1_Context_Output | 4 | 40 |
| TEST_Adapter_V1_Field_Map | 49 | 11 |
| TEST_Adapter_V1_Fixture_Pack | 18 | 17 |
| TEST_Adapter_V1_Source_Scope | 8 | 13 |
| TEST_Adapter_V1_Validation | 17 | 13 |
| TEST_Business_Config_Master | 2 | 15 |
| TEST_Channel_Identity_Map | 8 | 8 |
| TEST_Conversation_Log | 24 | 21 |
| TEST_Customer_State | 8 | 21 |
| TEST_Legacy_CRM_Final | 8 | 49 |
| TEST_Product_Catalog | 8 | 15 |
| TEST_Purchase_History | 10 | 13 |
| TEST_Scenario_Matrix | 18 | 14 |
| TEST_Services_Catalog | 8 | 16 |
| V2_Adapter_Fixture_Pack | 18 | 17 |
| V2_Business_Config | 2 | 19 |
| V2_Conversation_Log | 24 | 21 |
| V2_Customer_State | 8 | 21 |
| V2_Customers | 8 | 11 |
| V2_FIELD_DICTIONARY_FA | 362 | 15 |
| V2_Field_Crosswalk | 11 | 5 |
| V2_Identity_Map | 8 | 12 |
| V2_Legacy_CRM_Final | 8 | 49 |
| V2_Product_Catalog | 8 | 13 |
| V2_Purchase_History | 10 | 13 |
| V2_SCHEMA_AUDIT_FA | 39 | 7 |
| V2_START_HERE | 9 | 4 |
| V2_Scenario_Matrix | 18 | 14 |
| V2_Services_Catalog | 8 | 15 |

## Duplicate headers: what the output does and does not establish

The supplied comparison script uses hard-coded positions and displays only the first data row. It does not validate the actual header text at each position in the comparison loop, compare every row, calculate aggregate equality/null counts, print the full ordered header lists, or verify live Sheets metadata.

| Previously reported header group | Position(s) | Single-row evidence shown | Decision |
|---|---|---|---|
| Updated_At | E, BF | E has a timestamp; BF is blank | Preserve; unresolved |
| Conversation_Summary | Q, AG | Texts differ | Preserve; unresolved |
| Memory_Summary | R, AH | Texts differ slightly | Preserve; unresolved |
| Customer_Insights | S, AI | Texts differ slightly | Preserve; unresolved |
| Last_Message_At | Y, AV | Timestamps differ | Preserve; unresolved |
| Last_Response_At | Z, AW | Timestamps differ | Preserve; unresolved |
| Processing_Status | AA, AY | Both show completed | One row is not a schema contract |
| Response_Status | AB, AZ | Both show sent | One row is not a schema contract |
| Memory_Version | AC, AD, AX | Values shown are 1, service text, and 6 | Strong warning: validate exact header/alignment; do not map by name |

Customer_State has one reported data row. That cannot establish stable semantics or precedence. AD containing service text makes it especially important to verify the actual ordered header before treating AD as a Memory_Version column. The code's first_line.split(',') is also not a CSV-aware way to count headers, and on_bad_lines='skip' may silently omit malformed rows.

## Source crosswalk and cleanup decision

The read-only n8n/source notes remain the authority for known consumers: inspected drafts reference Business_Config_Master, Customer_State and CRM_Final; product and Services are catalog/source candidates. Business Profile is original but its precise role remains unresolved. The inspected graph showed first-row configuration selection and User_ID-only/first-match reads for customer state/history; multi-business scope is not established.

V2, TEST and Adapter V1 materials are synthetic candidates/fixtures, not an operational source of truth. Header parity between CRM_Final and V2_Legacy_CRM_Final does not prove row parity.

**Decision: delete, rename, move, hide, clear or archive nothing now.** Protect the six originals and retain all test/schema/reference assets. No tab is evidenced safe to remove. This does not mean test tabs must remain forever; archive review can wait until source/identity contracts are approved and n8n dependencies cross-checked. No more broad Gemini inventory pass is needed.

## Remaining blockers

1. The live workbook File ID/URL, current physical tab list and modification time are not proven by these local CSVs.
2. Ordered Customer_State headers and the meaning of repeated columns remain unresolved.
3. Business_ID + channel/platform identity to canonical Customer_ID, unique-match behavior and provenance/freshness are not approved.
4. CRM_Final is a legacy mixed history/snapshot candidate; Customer_State is a current-state candidate; purchase transaction history and a physical authoritative Conversation_Log are not proven. product/Services are catalog candidates; Qdrant is a derived index.

Result: CSV export count reconciliation PASS; live workbook identity NOT PROVEN; physical duplicate-header mapping PARTIAL/BLOCKED; cleanup decision KEEP ALL, NO ARCHIVE/DELETE. No Google Sheet, n8n workflow/node, CRM row, Qdrant record or message path was modified by this reconciliation.
