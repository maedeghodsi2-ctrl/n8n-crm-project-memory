# T-396 — Legacy CRM_Final to Customer Context adapter contract

**Status:** PASS_SCOPED_LEGACY_CUSTOMER_CONTEXT_ADAPTER_CONTRACT_SIMULATION — Execution 3021 verified  
**Test ID:** T-396  
**Harness:** CRM — Legacy Customer Context Adapter Contract (Synthetic, No I/O)  
**Workflow ID:** 5yJEHqrfwJHHlVwK  
**Version after preflight patch:** 067ef00a-661b-460c-b85d-da006d056211  
**Preflight:** LIVE_VERIFIED before the test attempt — active=false, activeVersionId=null, 3 nodes (Manual Trigger + 2 Code), no external I/O nodes, no prior executions. A subsequent test_workflow call and immediate read-back returned internal errors; execution existence/result is unknown. Main workflow and all sheets remain untouched.

## Purpose
The reported CRM_Final schema is flat and turn-oriented, while Build Customer Context expects normalized structured fields such as Profile, Facts, Current_State, Purchase_History, Service_History, Active_Cases, Recent_Turns, and Automation_State. DATA-008 still has to confirm actual current tab inventory; this test models the adapter contract using synthetic rows only. It does not claim that any named live tab exists or change physical schema.

## Adapter safeguards
- Business identity must be explicit. If rows contain Business_ID, filter exactly by Business_ID + User_ID; mixed presence of the business key is rejected. If legacy rows have no business field, only an explicitly confirmed single-business source binding is accepted. A shared unscoped source is rejected.
- Current inbound remains separate from the last five completed exchanges. Recent exchanges require both a non-empty customer message and non-empty assistant response.
- Missing Facts is not inferred from Customer_Insights. Preference explicit/inferred status stays unknown unless source provenance exists.
- Response_Status and Last_Response_At do not establish delivery. Legacy delivery remains unknown_legacy.
- Purchase/service counts and latest-item fields remain non-authoritative legacy snapshots.
- Missing, null, empty string, literal none/unknown, JSON empty array, numeric zero and boolean false retain distinct meanings.
- Turn_ID and Inbound_Message_ID remain separate identifiers.
- All fixtures are synthetic literals inside Code nodes. No Sheets, DataTable, CRM, Qdrant, HTTP, credentials, caller or sender node exists.

## Cases — expected 15 cases / 41 assertions
1. ADAPTER-01_BASIC_LEGACY_MAPPING — normalize a flat sample using an explicitly confirmed single-business binding; preserve current inbound separately and do not claim delivery.
2. ADAPTER-02_MISSING_BUSINESS_ID — reject missing target business ID.
3. ADAPTER-03_SHARED_SOURCE_WITHOUT_BUSINESS_COLUMN — reject an unscoped shared source.
4. ADAPTER-04_BUSINESS_COLUMN_SCOPING — return only the requested business when two businesses share the same User_ID.
5. ADAPTER-05_MISSING_USER_ID — reject missing customer identity.
6. ADAPTER-06_FIVE_COMPLETED_EXCHANGES — retain the latest five complete exchanges, chronologically ordered, and exclude current inbound.
7. ADAPTER-07_NO_ASSISTANT_RESPONSE — do not classify an inbound without response as a completed exchange or delivered response.
8. ADAPTER-08_FACTS_NOT_INFERRED_FROM_INSIGHTS — keep absent facts empty and preserve insights separately.
9. ADAPTER-09_PREFERENCE_PROVENANCE_UNKNOWN — preserve preference value while explicitness remains unknown.
10. ADAPTER-10_NULL_EMPTY_SENTINEL_ZERO_FALSE — distinguish missing/null/empty/sentinels/empty JSON array/zero/false.
11. ADAPTER-11_ZERO_AND_FALSE_PRESERVED — keep zero and false without default-value loss; do not infer delivery from Response_Status.
12. ADAPTER-12_HISTORIES_ARE_LEGACY_SNAPSHOTS — keep purchase and service snapshots non-authoritative.
13. ADAPTER-13_TURN_AND_INBOUND_IDS_SEPARATE — do not substitute Turn_ID for Inbound_Message_ID.
14. ADAPTER-14_MIXED_BUSINESS_SCOPE_COLUMN — reject a row set where only some rows contain Business_ID.
15. ADAPTER-15_SINGLE_BUSINESS_BINDING_BOUNDARY — accept a matching confirmed single-business binding and reject a binding for another business.

## Run procedure
1. Re-read workflow version/activity/graph and prior execution history immediately before the run; stop if it differs from this plan.
2. Reconfirm only Manual Trigger needs empty JSON pin data.
3. Run only this harness using test_workflow, trigger Run Synthetic Legacy Context Adapter Matrix, pin data {"Run Synthetic Legacy Context Adapter Matrix":[{"json":{}}]}. Do not pin Code nodes.
4. Inspect Verify Legacy Adapter Assertions output; record actual case/assertion counts and every failed assertion. Execution status alone is not acceptance.
5. Re-read workflow metadata and recent execution history; confirm it remains inactive/unpublished, same version, 3 nodes and no I/O.
6. Store evidence in backups/legacy_customer_context_adapter_t396_execution<actual-id>_2026-10-21.json, update TEST_INDEX, SESSION_LOG, CURRENT_STATE, NEXT_ACTION and SESSION_COORDINATION, and read back all updated files.

## Interpretation
A pass validates only this in-memory adapter proposal with synthetic examples. It does not certify the current Build Customer Context node, confirm that any live tab exists, or implement persistence. DATA-008 remains open and physical schema/write-path work is blocked until the actual tab inventory is reconciled.


## Tool-error note (2026-10-21)

The call to test_workflow and immediate attempts to read workflow details, execution history, and pin plan all returned internal tool errors. No execution ID or output was available at recording time. Do not mark this test PASS or confirmed NOT_STARTED. Recover read-only execution history first; inspect any execution that exists, or rerun once only after confirming no execution occurred.


## Actual result — Execution 3021 (2026-10-21)
- Execution status: success; last node Verify Legacy Adapter Assertions.
- 15/15 cases passed, 41/41 assertions passed, zero failures.
- Output flags: externalIO=false, liveStorageReads=false, liveStorageWrites=false, realDelivery=false.
- Case-level assertion results: backups/legacy_customer_context_adapter_t396_execution3021_2026-10-21.json.
- Post-run read-back: workflow remains inactive, activeVersionId=null, same version 067ef00a-661b-460c-b85d-da006d056211, 3 Manual Trigger/Code nodes and no external I/O. Execution history contains 3021.
- Limitation: synthetic adapter contract only; no current Sheet read, physical mapping or main workflow modification. DATA-008 remains open.
