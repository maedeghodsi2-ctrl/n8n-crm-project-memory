# Gemini read-only workbook audit prompt — 2026-10-29

## Purpose
Run one fresh inventory of the currently accessible Google spreadsheet files and tabs before any further CRM schema design. The earlier Gemini round created many candidate/test tabs and did not settle physical-source ownership. This is an inventory/reconciliation pass only.

## Strict no-change mode
- READ ONLY. Do not create, duplicate, import, export into a new Sheet, rename, move, hide, delete, clear, format or edit any spreadsheet/tab/cell/formula.
- Do not create a report tab or write results into Google Sheets. Return the complete audit in this Gemini conversation only.
- Do not run Apps Script or automation and do not change permissions/sharing.
- If a tool or suggested action requires write access, do not use it. Report the limitation.
- Do not reproduce raw customer rows or private content. Use counts, header names, duplicate positions and synthetic/operational classification only.

## Historical facts to reconcile, not blindly assume
Repository records contain multiple dated inventories:
- An older 2026-10-20 snapshot reported 15 tabs: six original tabs + nine `TEST_` tabs.
- A first 2026-10-23 Gemini inventory reported 33 tabs: six original + thirteen `V2` + ten `TEST` + four `Adapter V1`.
- A later 2026-10-23 correction reported 35 tabs: six original + thirteen V2 + nine scenario TEST + five Adapter V1 + two report tabs. The same report said 362 physical columns covered 19 original/V2 tabs only (148 originals + 214 V2); TEST and Adapter tabs were not part of that field-dictionary total.
- These are historical Gemini/user-reported inventories, not a fresh live read. Please report what exists now and explain any difference. Do not create tabs to make old counts match.

## Source tabs that must be protected unless the owner explicitly decides otherwise
The original workbook was reported to contain these six original tabs:
`CRM_Final`, `Customer_State`, `product`, `Services`, `Business_Config_Master`, `Business Profile`.

Read-only n8n graph inspection recorded `Bale_CRM_Test / Business_Config_Master`, `Customer_State`, and `CRM_Final` as referenced by the current draft path. `product` and `Services` are catalog/source tabs with separate retrieval/indexer context. `Business Profile` is an original/legacy tab; its role was not fully reconciled. Treat all six above as `KEEP_PROTECTED` for this audit. Do not infer that a tab is safe to delete because Gemini alone does not use it.

Other historically reported groups include `V2_*` candidate schema tabs, `TEST_*` synthetic fixtures, `Adapter V1` tabs and report tabs. Example known names include `V2_Legacy_CRM_Final`, `V2_Customer_State`, `V2_Scenario_Matrix`, `V2_Adapter_Fixture_Pack`, `TEST_Business_Config_Master`, `TEST_Customer_State`, `TEST_Conversation_Log`, `TEST_Product_Catalog`, `TEST_Services_Catalog`, `TEST_Purchase_History`, `TEST_Channel_Identity_Map`, `TEST_Scenario_Matrix`, and `TEST_Legacy_CRM_Final`. These examples are not an exhaustive/current inventory.

## Required work — do one pass, do not create files/tabs

### 1. File inventory
For every spreadsheet file currently accessible in the relevant Drive/workspace, report its exact title, file ID, URL, owner (if visible), modified timestamp (if visible), and its total tab count. Distinguish spreadsheet files from tabs within a workbook.

### 2. Tab inventory
For every workbook, list every tab's exact name and classify it as one of:
- `KEEP_PROTECTED` — original source/operational tab or role not yet cleared.
- `KEEP_TEST_FIXTURE` — synthetic fixture still useful for the current tests.
- `ARCHIVE_CANDIDATE_REVIEW_ONLY` — likely obsolete/duplicate candidate; not authorization to delete.
- `UNKNOWN_OWNER_REVIEW` — evidence insufficient.

For each tab, report only metadata: used row count, used column count, non-empty row count, exact header row (preserve order and duplicate names with column letters/positions), count of formulas, whether it appears empty, and whether content is clearly labelled synthetic/test/candidate. Do not print raw customer rows.

### 3. Duplicates and unsafe ambiguities
- Compare tabs/files that look like duplicates. State whether only headers match or whether values also match; do not equate matching headers with matching data.
- For duplicate headers in `Customer_State`, report each duplicate's exact column position and aggregate comparison only (non-empty/null counts, value equality or difference). The historical report listed: `Updated_At` E/BF; `Conversation_Summary` Q/AG; `Memory_Summary` R/AH; `Customer_Insights` S/AI; `Last_Message_At` Y/AV; `Last_Response_At` Z/AW; `Processing_Status` AA/AY; `Response_Status` AB/AZ; `Memory_Version` AC/AD/AX. Verify the present sheet rather than assuming these positions have not changed.
- Do not rename or delete duplicate headers/columns, even if the values look identical. Report the ambiguity for later owner review.
- Distinguish data rows, field-dictionary rows, scenario fixtures, schema examples, adapter fixtures and audit/report tabs.

### 4. Deletion question — recommendations only
- Do not delete or change anything.
- For each `ARCHIVE_CANDIDATE_REVIEW_ONLY`, explain the evidence and uncertainty: duplicate of which file/tab, what useful test/contract it contains, whether the rows are synthetic, and whether it is referenced by any formulas/links visible in the workbook.
- You cannot establish n8n workflow references from Google Sheets alone. For any item whose n8n usage is unknown, say `NEEDS_N8N_REFERENCE_CHECK`; never mark it `safe_to_delete` on that basis.
- If a candidate is a synthetic test asset with useful acceptance data, prefer `KEEP_TEST_FIXTURE` or review-only archive rather than deletion.

### 5. Required result format
Return the answer in this chat only, with:
1. `CURRENT INVENTORY` — file and tab totals verified now.
2. `DIFFERENCES FROM HISTORICAL COUNTS` — reconcile 15 vs 33 vs 35 historical tab reports.
3. `PROTECTED SOURCE TABS` — exact six originals and any evidence they are actively referenced.
4. `CANDIDATE CLEANUP TABLE` — tab/file, classification, evidence, likely purpose, n8n reference status (`known referenced / not established / needs check`), recommended next action (`keep / retain for testing / archive after owner approval / unknown`); no deletion.
5. `DUPLICATE HEADER REPORT` — especially `Customer_State`, metadata/aggregate only.
6. `OWNER DECISIONS REQUIRED` — only decisions that cannot be reached from current evidence.

Do not create additional schemas, V2 tabs, test fixtures, Adapter tabs, report tabs or any new spreadsheet. Do not ask for another generic all-purpose audit if a fact is unavailable; mark it `UNKNOWN` and finish the inventory in this pass.

## Return-control condition
End by confirming explicitly: `NO SHEETS/TABS/CELLS WERE CREATED, MODIFIED, RENAMED OR DELETED.`

