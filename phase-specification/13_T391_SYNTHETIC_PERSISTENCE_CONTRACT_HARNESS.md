# T-391 — Synthetic persistence contract matrix (prepared, not executed)

Status: PASS_SCOPED_IN_MEMORY_CONTRACT_SIMULATION — executed and verified  
Test ID: T-391 (canonical next test after T-390)  
Workflow: CRM — Persistence Contract Harness (Synthetic, No I/O)  
Workflow ID: 1Qlh7sSD3eaBrbNv  
Draft version: 2d0911d6-dd94-48ca-9f48-ed702d41c9b7  
Read-only graph verification: LIVE_VERIFIED — active=false, activeVersionId=null, 3 nodes / 2 connection sources, one Manual Trigger and two Code nodes. No Google Sheets, DataTable, HTTP Request, Qdrant, CRM, channel sender or credential node exists in this harness.  
External I/O / real delivery: none by design. Execution ID: 3017; run completed 2026-10-20T20:04:11.972Z.

## Objective

Exercise the proposed persistence contract as a pure in-memory model before any attempt to alter bale_crm 2, Google Sheets, Phase 2 or Phase 4. This is a synthetic contract test, not a live integration test.

## Fixture matrix — 12 cases, 48 intended assertions

| Case | Expected behavior |
|---|---|
| PERSIST-01_NEW_CONFIRMED | Confirmed delivery appends one turn, updates Last_Message_At/Last_Response_At, rolls Conversation_Summary, removes a resolved open question, keeps unrelated open questions and records a sourced fact. |
| PERSIST-02_DUPLICATE_REPLAY | Replaying the same idempotency key reuses one log row; one simulated delivery attempt and one fact/commit only. |
| PERSIST-03_SAME_TEXT_DISTINCT_IDS | Identical message text with different provider message IDs is retained as two distinct inbound events. |
| PERSIST-04_EXPLICIT_PREFERENCE | An explicit preference includes source Turn_ID and observed timestamp. |
| PERSIST-05_INFERENCE_NOT_FACT | An inferred style preference cannot overwrite or supersede the customer’s explicit preference. |
| PERSIST-06_EXPLICIT_CONFLICT | A new explicit value supersedes the prior current explicit value while retaining both records and provenance. |
| PERSIST-07_DELIVERY_FAILED | Inbound receipt and Last_Message_At may be retained, but an undelivered response does not update response time/summary or add its facts as committed memory. |
| PERSIST-08_DELIVERY_UNKNOWN | Unknown delivery is not marked delivered; replay requests reconciliation and does not make another simulated attempt. |
| PERSIST-09_DELIVERED_PERSISTENCE_FAIL_RETRY | A confirmed delivery whose state persistence initially fails is recovered by a persistence-only retry; it must not send again or commit twice. |
| PERSIST-10_BUSINESS_ISOLATION | Same channel/platform identity/message ID under two businesses produces separate scoped rows/state, with no cross-business fact leakage. |
| PERSIST-11_FIELD_SEMANTICS | Missing, null, empty string, literal unknown, numeric zero and boolean false remain distinguishable. |
| PERSIST-12_NO_DELIVERY_ACK | A prepared answer with no delivery acknowledgement remains pending, is not marked sent, and does not commit the current summary or Last_Response_At. |

## Run method

1. Read current workflow definition/version/activity and recent execution history immediately before test; stop if the graph/version differs from this recorded baseline.
2. Run prepare_test_pin_data on the harness. Use synthetic empty JSON only for its Manual Trigger if requested; Code nodes must execute normally and must not be pinned.
3. Execute via test_workflow only, with trigger name Run Synthetic Persistence Contract Matrix. Do not use ordinary production execution.
4. Retrieve only that harness’s returned Execution ID and node output for Verify Contract Assertions. Record actual counts and every failed assertion; do not assume success from execution status.
5. Re-read workflow metadata after the run; confirm it remains inactive, unpublished, at the same draft version and 3-node shape. Confirm no non-Code nodes or external operations ran.
6. Append actual evidence to SESSION_LOG.md, update TEST_INDEX.md / CURRENT_STATE.md / NEXT_ACTION.md by the recording protocol, then read-back the documents.
7. If any assertion fails, classify the fixture/model defect and make no changes to main workflow or physical storage. The test model can be amended only with a versioned rerun and transparent preservation of the failed result.

## Acceptance and limitations

**Actual result: PASS_SCOPED_IN_MEMORY_CONTRACT_SIMULATION — 12/12 cases passed and 48/48 assertions passed, with zero failed assertions.** Compact evidence: backups/crm_persistence_contract_harness_t391_execution3017_2026-10-20.json. A passing result validates only the code-based, in-memory contract emulator. It does not establish that Google Sheets supports the planned write/idempotency/concurrency semantics, that the current main workflow implements persistence, or that real delivery acknowledgements exist.
