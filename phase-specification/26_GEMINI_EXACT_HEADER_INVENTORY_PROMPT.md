# Gemini follow-up — return exact ordered headers and itemized QA evidence only

**Workbook:** Bale_CRM_Test  
**URL:** https://docs.google.com/spreadsheets/d/13lzf5dHPRnVM2TNbVsdQLMPtvDxtw9zTsNV-TWHYlh4/edit  
**Purpose:** Close the remaining header-level evidence for DATA-008/DATA-003 after the reported PASS 47/47 QA scoreboard.

## Safety requirements

- You have access to Google Sheets only. Do not claim to inspect n8n, workflows, APIs, Qdrant or GitHub.
- Never output any data-row values from the six original non-TEST_ tabs. Do not show customer text, names, contact data, profile details or other personal values.
- Do not edit, delete, rename, reformat or write to any original non-TEST_ tab.
- Do not alter TEST_ rows in this task. This is a read-only evidence task.
- Return the literal ordered header names, not only column counts or the phrase “exact match”.
- Do not invent missing header names. If access does not expose a header exactly, mark it UNKNOWN.

## A. Exact header inventory

For every tab below, return:
1. Exact tab name and visibility.
2. Exact ordered header strings, numbered 1..N.
3. Header count; blank header count; duplicate header count.
4. Used row count and data-row count (exclude header).

### Six original tabs
- CRM_Final
- Customer_State
- product
- Services
- Business_Config_Master
- Business Profile

Read only row 1 / header metadata from these tabs plus aggregate counts. Never return old data-row values.

### Nine TEST_ tabs
- TEST_Business_Config_Master
- TEST_Customer_State
- TEST_Conversation_Log
- TEST_Product_Catalog
- TEST_Services_Catalog
- TEST_Purchase_History
- TEST_Channel_Identity_Map
- TEST_Scenario_Matrix
- TEST_Legacy_CRM_Final

Return exact ordered headers for every TEST_ tab. The first eight TEST_ tabs must be compared to the schema specification in this prompt's previous context only if visible to you; if not, use the expected schema supplied here by the user or report UNKNOWN rather than guessing. TEST_Legacy_CRM_Final must be compared header-by-header to CRM_Final, in identical order.

## B. Itemize the reported QA scoreboard without touching data

The prior owner-returned report states 47 checks PASS, 0 FAIL, 0 not-checkable:
- ID integrity: 7/7 PASS
- foreign keys / tenant isolation: 4/4 PASS
- conversation / context / provenance: 6/6 PASS
- delivery semantics: 4/4 PASS
- business/catalog semantics: 7/7 PASS
- scenario matrix coverage: 19/19 PASS

For each category, report the actual names of the checks or concise assertions counted. For scenario coverage, list the 19 categories/assertions checked and distinguish those assertions from the 18 scenario rows. Do not merely restate the scoreboard. If an assertion was not actually executed, reclassify it as NOT CHECKABLE and explain why. Use synthetic IDs only when identifying a TEST_ data issue.

## C. Current inventory confirmation

Confirm there are currently 15 tabs total (six original + nine TEST_), or report any difference using names/counts only.

## Required final format (Persian)

1. Six original tabs: exact ordered header lists and counts.
2. Nine TEST_ tabs: exact ordered header lists and counts.
3. TEST_Legacy_CRM_Final vs CRM_Final: header-by-header match with mismatch positions, if any.
4. A 47-check itemized QA ledger: category, check/assertion, PASS/FAIL/NOT CHECKABLE, synthetic IDs for failures only.
5. Current tab inventory and data-row counts.
6. A clear confirmation that no original non-TEST_ tab or row was modified.

No data-row values from original tabs. No edits to any tab. Do not claim the n8n physical mappings are verified.
