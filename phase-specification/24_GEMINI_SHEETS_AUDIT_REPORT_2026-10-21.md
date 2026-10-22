# Gemini Sheets Audit Report — 2026-10-21

**Evidence class:** owner-returned Gemini report, recorded in substance; not independently read from Google Sheets by this assistant.  
**Workbook reported:** [Bale_CRM_Test](https://docs.google.com/spreadsheets/d/13lzf5dHPRnVM2TNbVsdQLMPtvDxtw9zTsNV-TWHYlh4/edit)  
**Safety boundary:** This records what Gemini reported; it is not independent verification of the workbook or n8n mapping.

## 1. Reported original workbook inventory

Gemini reported six existing tabs before it created the TEST_ layer:

| Exact tab | Visibility | Reported column count | Header row | Reported data rows | Reported status |
|---|---|---:|---:|---:|---|
| CRM_Final | Visible | 49 | 1 | 6 | Has data; flat chat log/customer snapshot |
| Customer_State | Visible | 58 | 1 | 1 | Has data; profile/summary |
| product | Visible | 8 | 1 | 20 | Has data; automotive product catalog |
| Services | Visible | 11 | 1 | 50 | Has data; automotive service catalog |
| Business_Config_Master | Visible | 20 | 1 | 1 | Has data; business settings |
| Business Profile | Visible | 2 | 1 | 10 | Has data; key/value |

Reported classification of requested names:
- PRESENT: Business_Config_Master, Customer_State, CRM_Final, Services, product.
- ABSENT before the new TEST_ layer: Conversation_Log, Purchase_History, Channel_Identity_Map. The report says corresponding TEST_ tabs were created.

## 2. Reported TEST_ layer

| TEST_ tab | Reported columns | Reported data rows | Intended purpose |
|---|---:|---:|---|
| TEST_Business_Config_Master | 15 | 2 | Two synthetic tenants: BIZ_AUTO_01 and BIZ_EDU_02 |
| TEST_Customer_State | 21 | 8 | Eight synthetic customer states |
| TEST_Conversation_Log | 21 | 24 | Twenty-four paired exchanges over a 30-day timeline |
| TEST_Product_Catalog | 15 | 8 | Four automotive and four education-related products |
| TEST_Services_Catalog | 16 | 8 | Eight service/course fixtures, including availability variants |
| TEST_Purchase_History | 13 | 10 | Ten synthetic online/in-person purchase/service transactions |
| TEST_Channel_Identity_Map | 8 | 8 | Synthetic identity mappings across Bale, Telegram, Instagram and website |
| TEST_Scenario_Matrix | 14 | 18 | Eighteen testing scenarios with expected evidence/negative assertions |
| TEST_Legacy_CRM_Final | 49 | 8 | CRM_Final header copy plus eight synthetic legacy-shaped rows |

## 3. Reported validation claims

Gemini reported:
- Primary IDs for business, customers, products, services and turns were unique within the described fixtures.
- Foreign keys resolved within the correct Business_ID; no cross-business references were detected.
- Datetimes used ISO 8601 with Asia/Tehran +03:30; date-only fields remained date-only.
- Last_Response_At moved only for confirmed delivery; failed/unknown delivery did not advance it.
- Preference change was represented with current value and prior history retained in the interaction log.
- CRM_Final headers were copied without copying original data rows; eight synthetic rows were added to TEST_Legacy_CRM_Final.
- No existing non-TEST_ tab, row, cell, formula or formatting was changed, deleted, rewritten or renamed.

**Limit:** the submitted report does not include the exact ordered header names for each of the six original tabs, or the exact ordered header names for all nine TEST_ tabs. It also does not provide a numeric QA summary (for example total rules checked, pass/fail counts), explicit blank/duplicate-header results for each original tab, or per-table duplicate-key/broken-reference counts. Thus the broad validation assertions are owner-returned claims, not independently reproducible evidence yet.

## 3A. Schema boundary warning

The original tabs and TEST_ tabs have different reported schemas: Customer_State 58 vs TEST_Customer_State 21 columns; Business_Config_Master 20 vs TEST_Business_Config_Master 15; product 8 vs TEST_Product_Catalog 15; Services 11 vs TEST_Services_Catalog 16. This is expected for a normalized synthetic fixture design but means the TEST_ schemas are **not direct replacements** for original tabs. Never repoint a live n8n node to a TEST_ tab or overwrite an original tab solely because the logical entity name matches.

## 4. Current task interpretation

- **DATA-008:** INVENTORY_COUNTS_REPORTED; HEADER_ENUMERATION_PENDING. Six original tab names/counts and zero blank/duplicate headers are reported; nine TEST_ header counts/order are reported as PASS. The exact ordered header strings for the six original tabs are still not printed, so the physical field crosswalk remains open.
- **DATA-003:** SYNTHETIC_LAYER_AND_QA_REPORTED_PASS_47_OF_47; EVIDENCE_ITEMIZATION_PENDING. Nine TEST_ tabs and 47/47 QA checks PASS are reported, with no failures or not-checkable items. The exact original header lists and per-check assertions remain unenumerated, so this is owner-returned evidence rather than an independent audit.
- **DATA-001:** remains PARTIAL; this inventory does not prove every old customer row was exhaustively quality-checked.
- **DATA-002 / DATA-006 / DATA-007:** remain open or draft where source-of-truth, physical field meanings, product source ownership, freshness or n8n mapping are not proven.
- No n8n workflow, Qdrant index, production storage or sender was exercised by this report.

## 5. Required next step

Run the follow-up prompt named 26_GEMINI_EXACT_HEADER_INVENTORY_PROMPT.md in the Gemini connection to:
1. Return literal, numbered ordered header names for all six original tabs and all nine TEST_ tabs, without returning any original data-row value.
2. Keep the reported 47/47 scoreboard, but itemize the actual name/assertion counted in each QA category and distinguish the 19 coverage assertions from the 18 scenario rows.
3. Do not edit any tab; this follow-up is read-only.
4. Confirm current tab names and counts again.

No n8n physical mapping or workflow edit should happen until the exact header-level crosswalk is complete.


## 6. Follow-up report — header QA scoreboard (owner-returned, 2026-10-21)

A subsequent report from the owner/Gemini confirms the same workbook and reports:
- Total 15 tabs: six original non-TEST_ tabs plus nine TEST_ tabs.
- Original tab metadata unchanged from the earlier report: CRM_Final 49 columns/6 data rows; Customer_State 58/1; product 8/20; Services 11/50; Business_Config_Master 20/1; Business Profile 2/10. Each original tab is reported as having zero blank/duplicate headers.
- All nine TEST_ header checks are reported PASS for exact expected count/order; TEST_Legacy_CRM_Final is reported as matching CRM_Final's 49 headers.
- QA scoreboard: 47 checks PASS, zero FAIL and zero not-checkable across six categories: ID integrity 7/7, foreign keys/tenant isolation 4/4, context/provenance 6/6, delivery semantics 4/4, business/catalog semantics 7/7, scenario matrix coverage 19/19.
- No correction was needed, and the owner-returned report says no original non-TEST_ tab/row was changed.

**Evidence limits still present:** the report does not print the literal ordered header lists, nor itemize the names/assertions counted in the 47 QA checks. Thus the counts and exact-match outcomes are now reported PASS, but the field-level mapping cannot be independently reconstructed from the report text. The 19 coverage checks are also not itemized, so they cannot yet be mapped one-by-one to the 18 scenario rows. Do not infer that the n8n field mappings have been verified.

## 7. Task status after the follow-up

- **DATA-008:** INVENTORY_COUNTS_REPORTED; HEADER_ENUMERATION_PENDING — tab names, counts, and the reported header QA are received; the literal ordered headers of all six original tabs are still needed to finish the physical field crosswalk.
- **DATA-003:** SYNTHETIC_LAYER_AND_QA_REPORTED_PASS_47_OF_47; EVIDENCE_ITEMIZATION_PENDING — dataset and counts are reported created, TEST_ schemas are reported exact-match, and 47/47 QA checks are reported PASS. The underlying header lists and per-check assertions remain unenumerated, so preserve the evidence class as owner-returned rather than independently verified.
- **DATA-001:** remains PARTIAL because this does not prove an exhaustive quality scan of every original data row.
- **DATA-002/DATA-006/DATA-007:** remain open/draft pending literal physical headers, semantic mapping and authoritative source/freshness decisions.

Next step: run 26_GEMINI_EXACT_HEADER_INVENTORY_PROMPT.md read-only. It asks for literal ordered headers and the itemized 47-check ledger, with no row values from any original tab and no edits to any tab.


## 7. Reconciliation of prompt #26 report — 2026-10-21

The exact header list and 47 QA assertions are now present in the owner-returned report. See [27_GEMINI_HEADER_RECONCILIATION_FINDINGS_2026-10-21.md](27_GEMINI_HEADER_RECONCILIATION_FINDINGS_2026-10-21.md).

**Correction to earlier status:** the exact `Customer_State` list contradicts the report's earlier global claim of zero duplicate headers. Nine distinct header names repeat; `Memory_Version` appears at positions 29, 30 and 50. DATA-008 remains open for this conflict and physical mapping; no correction to the original Sheet is authorized.

The report itemizes assertions 1–47 as PASS and explains that assertions 46–47 both use SCN-18. Record this as 47 reported assertions over 18 scenario rows, not as 47 independently verified outcomes. The submitted report did not include original cell values and was not independently inspected from Sheets. The “run prompt 26” instruction in section 5 is superseded: no fresh Gemini prompt is required for this immediate step; continue with the logical crosswalk and C11 no-I/O work.
