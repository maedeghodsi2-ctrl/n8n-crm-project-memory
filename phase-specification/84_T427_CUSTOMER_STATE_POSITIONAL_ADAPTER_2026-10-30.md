# T-427 — Customer_State positional adapter and identity fail-closed contract (2026-10-30)

**Status:** PASS_SCOPED_SYNTHETIC_NO_IO_POSITIONAL_ADAPTER  
**Accepted n8n execution:** 3446  
**Excluded execution:** 3445 (test fixture had an off-by-one placement in CRM_Final lifecycle sample; output inspection exposed it, and the fixture/assertions were corrected before accepted execution).  
**Workflow:** CRM T-427 Customer State Positional Adapter - Synthetic No I/O  
**ID:** RL7VQ8TB6ewSoQAs  
**Accepted version:** 07d2ae58-61e5-4c54-9b72-5c5bda13051f  
**Project:** Eren work (personal)  
**Topology:** 4 nodes: Manual Trigger → Build Synthetic Row Fixtures → Apply Physical Position Adapter → Verify Acceptance Assertions.  
**State after accepted run:** inactive, activeVersionId=null; no credentials, no external I/O nodes.

## 1. Test result

- **10/10 cases PASS**
- **31/31 assertions PASS**
- Execution 3446 completed successfully.
- Candidate remains inactive/unpublished.

## 2. Covered behaviors

| Case | Coverage | Result |
|---|---|---|
| T427-01 | 58-position Customer_State positional mapping; duplicate summary/version/timestamp/status/update fields remain separate; AD is never read as Memory_Version | PASS |
| T427-02 | Shared Platform_User_ID resolves to the correct different Customer_ID under the exact Business_ID + Channel + Channel_Account_ID scope | PASS |
| T427-03 | Missing Business_ID fails closed | PASS |
| T427-04 | Missing Platform_User_ID/customer identity fails closed | PASS |
| T427-05 | Multiple exact identity matches fail closed as REJECTED_AMBIGUOUS | PASS |
| T427-06 | Missing Channel_Account_ID fails closed as REJECTED_INVALID_IDENTITY | PASS |
| T427-07 | Exactly five previous completed exchanges retained; incomplete exchange excluded; current inbound remains separate | PASS |
| T427-08 | All 49 CRM_Final positions mapped; event fields separated from purchase/service snapshot fields; lifecycle positions checked | PASS |
| T427-09 | 57-cell row rejected instead of silently position-shifting | PASS |
| T427-10 | BD boolean-like value and BE timestamp-like value preserved raw; no coercion | PASS |

## 3. Important contract decisions

- Use fixed zero-based positions in the adapter corresponding to physical columns A:BF. A row must contain exactly 58 cells before mapping.
- Map every duplicate header occurrence to a unique logical key. Do not build the row object by duplicate header text.
- Keep AC and AX as separate version fields until a writer/read consumer contract confirms precedence.
- Keep Q/R/S and AG/AH/AI as distinct summary/insight values; keep Y/Z and AV/AW as distinct timestamps; keep AA/AB and AY/AZ as distinct statuses; keep E and BF separate.
- Preserve AD raw under an explicit mismatch key. Its value suggests a service label, but the physical header says Memory_Version; semantic approval was not inferred.
- Preserve BD and BE raw. A boolean-like Contact_Preference and timestamp-like Opt_Out sample do not establish final consent semantics.
- Keep five previous completed exchanges plus current inbound separate. Legacy Recent_Turns.max_turns=20 is not allowed to override the project context window.
- CRM_Final is mixed event + snapshot data. Purchase/Service fields remain snapshots, not transaction-ledger proof.
- Identity resolution uses an exact four-part tuple and exactly one active matching Customer_ID. No first-match fallback.

## 4. What this test does NOT prove

- No Google Sheets API read or write occurred. All rows and identity mappings were synthetic fixture inputs.
- No live identity-map source exists or was queried. TEST/V2 identity map tabs remain fixtures/proposals.
- No duplicate-column write precedence has been selected for the main workflow.
- AD's actual semantic field, BD/BE consent semantics and all-row consistency remain unresolved.
- Business_Config_Master physical header mapping and unique active row selection remain open.
- Business Profile is protected but its use by the inspected main workflow is not established.
- Product/Services source freshness and ownership remain open; Qdrant remains a derived index.
- No main bale_crm 2 workflow, child caller, real source, sender, CRM/Google Sheet write, Product Indexer or Qdrant operation was executed.

## 5. P4/P5 decision

This closes the **isolated positional adapter behavior** for the supplied 58/49 CSV shapes. It is not a live schema migration or end-to-end persistence PASS.

P4 may count the ordered header inventory and safe positional adapter contract as scoped evidence. Full P4 source/identity approval remains PARTIAL until the unresolved physical semantics, Business_Config_Master key selection, and approved identity source/owner are settled.

P5 Caller parent/child behavior remains separate: R-276 is still PARTIAL/BLOCKED on the safe child-stub caller boundary. Reuse this result; do not rerun these 10 cases unchanged.

## 6. Next action

Proceed to R-276 with a separate isolated parent-caller + child-stub contract covering success, valid empty, child error, missing/malformed response, and transport failure. No live HTTP gateway or main workflow. Reuse this result and the existing T-387/T-398/T-400/T-401/T-402 evidence; add only uncovered caller boundary assertions.
