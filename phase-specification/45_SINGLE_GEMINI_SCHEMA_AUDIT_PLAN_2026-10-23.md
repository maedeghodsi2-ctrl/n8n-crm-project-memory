# Gemini One-Pass Google Sheets Schema Audit — 2026-10-23

**Status:** Prepared as one consolidated owner action; waiting for the owner's single Gemini result. This is not an audit result and does not claim anything has been verified.

## Why there is one Gemini request

Gemini can inspect the Google Sheets workbook, but cannot verify n8n graphs, GitHub contracts, Qdrant ingestion, API behaviour, or runtime execution. To avoid repeated waits, ask for one pass only, then bring back one final report. Do not ask Gemini to return fixtures FX-009…FX-018 individually; the existing V2 pack already reports 18 fixtures and 18 scenarios.

## Single request coverage

1. Inventory the actual tab names and aggregate dimensions; distinguish original, TEST, Adapter V1, and V2 tabs.
2. Read exact physical header text, positions, blank headers, and duplicates for the six original tabs and all V2 tabs.
3. Resolve the physical facts—not the intended meanings—around the reported duplicate headers in Customer_State (Memory_Version, Conversation_Summary, Memory_Summary, Customer_Insights, Last_Message_At, Last_Response_At, Processing_Status, Response_Status, Updated_At). Compare duplicate columns only with aggregate counts/equality results; do not reveal row-level values.
4. Compare CRM_Final headers and order directly against V2_Legacy_CRM_Final; verify whether the 49-header/row-count report matches.
5. Profile columns using aggregate completeness/type/uniqueness counts only. Do not copy customer messages, names, identifiers, summaries, or other row values into the report.
6. Inspect candidate schemas for Business_Config_Master vs Business Profile, product and Services, without declaring any one to be the live source of truth based only on the workbook.
7. Produce Persian display labels and plain-language meanings for physical fields without changing any existing header or adding duplicate bilingual columns.
8. Record findings, confidence, risk, source evidence class, proposed entity role, unresolved owner decisions, and items that cannot be proven with Google Sheets access.

## Output allowed

Gemini may add only these two new tabs to Bale_CRM_Test:
- `V2_SCHEMA_AUDIT_FA` — findings, discrepancy table, map of which entity belongs where, and unresolved decisions.
- `V2_FIELD_DICTIONARY_FA` — one row per physical column from the six original tabs and all V2 tabs, with exact technical header + Persian display label, definition, type, logical role, confidence and ambiguity marker.

If either name already exists, do not overwrite it; use suffix `_20261023`. All other tabs stay read-only. No values from CRM_Final or Customer_State rows may be exposed. Do not claim n8n, Qdrant, API, freshness, or runtime behaviour has been verified.

## Evidence meaning

A Gemini read-back can establish the physical workbook structure it has inspected and report aggregate sheet contents. It cannot by itself establish the runtime source of truth, current n8n wiring, API tenant enforcement, successful indexing, or adapter runtime PASS. Record these as external/unproven until independently checked through the appropriate project tools.

## Safety and completion

The original six tabs, all existing TEST_* tabs, Adapter V1 tabs, and the 13 existing V2 tabs remain unchanged. No sorting, moving, renaming, overwriting, or deleting. If Gemini cannot create the two reporting tabs, it must report that and not substitute changes elsewhere.

**Authoritative execution instruction:** use the complete companion text prompt `Gemini_One_Pass_Schema_Audit_FA.txt` supplied to the owner in the current conversation. After the owner returns Gemini's single final result, reconcile all findings once, update the contracts/next action, and only ask Gemini again if a material required fact remains genuinely unavailable.