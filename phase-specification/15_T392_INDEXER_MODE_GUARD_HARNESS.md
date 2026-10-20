# T-392 — Proposed Product Indexer fail-closed mode guard contract

**Status:** PASS_SCOPED_SYNTHETIC_FAIL_CLOSED_GUARD_CONTRACT — executed and verified  
**Test ID:** T-392  
**Harness:** CRM — Indexer Mode Guard Contract (Synthetic, No I/O)  
**Workflow ID:** M8YKSt2ULoJvviq6  
**Version:** d6d9c900-760a-4127-8e51-54ac67208017  
**Live preflight:** LIVE_VERIFIED 2026-10-20 — active=false, activeVersionId=null, three nodes (Manual Trigger + two Code nodes), no external I/O or sender nodes, and no executions recorded for this harness before this test.  
**Actual acceptance:** 14/14 scenarios passed; 51/51 assertions passed; zero failures. Actual output is in backups/product_indexer_mode_guard_t392_execution3018_2026-10-20.json.

## Safety boundary

This test does not call the currently active Product Indexer or any webhook. Mode values, including the index negative controls, are literal in-memory fixtures processed by a Code node. Nothing is sent to HTTP, Qdrant, Google Sheets, DataTable, CRM, or a message channel.

Do not call workflow HWl3w4iMas70Owsq or invoke its Webhook, Product Search Webhook, or Service Search Webhook. Do not call mode=index on any live route, do not execute HTTP Qdrant1 PUT/upsert, and do not edit, activate/deactivate, or publish Product Indexer.

## Pre-run snapshot

- Workflow ID: M8YKSt2ULoJvviq6
- Name: CRM — Indexer Mode Guard Contract (Synthetic, No I/O)
- Version ID: d6d9c900-760a-4127-8e51-54ac67208017
- Active: false
- Active version: null
- Nodes: Run Synthetic Indexer Mode Guard Matrix (Manual Trigger); Evaluate Proposed Guard Cases (Code); Verify Fail-Closed Contract (Code)
- Connections: Trigger → Evaluate Proposed Guard Cases → Verify Fail-Closed Contract
- External I/O nodes: none
- Recent executions before run: none
- prepare_test_pin_data reports only the Manual Trigger needs empty JSON pin data; both Code nodes execute normally and are not pinned.

## Scenarios and assertions

| Case | Input behavior | Expected contract |
|---|---|---|
| MODE-01_PRODUCT_SEARCH_VALID | Valid product search | Allow; server-derived product/products; search-only route |
| MODE-02_SERVICE_SEARCH_VALID | Valid service search | Allow; server-derived service/services; search-only route |
| MODE-03_PRODUCT_MODE_MISSING | product-search without mode | Reject: mode_required |
| MODE-04_SERVICE_MODE_MISSING | service-search without mode | Reject: mode_required |
| MODE-05_UNSUPPORTED_MODE | mode=lookup | Reject: mode_not_search |
| MODE-06_INDEX_ON_PRODUCT_SEARCH | mode=index sent to product-search | Reject: mode_not_search |
| MODE-07_INDEX_ON_SERVICE_SEARCH | mode=index sent to service-search | Reject: mode_not_search |
| MODE-08_SEARCH_QUERY_EMPTY | Blank query with search mode | Reject: query_required |
| MODE-09_SERVICE_DOMAIN_MISMATCH | Product domain sent to service endpoint | Reject: domain_mismatch |
| MODE-10_CLIENT_COLLECTION_OVERRIDE | Client tries collection=products on service endpoint | Reject: collection_override |
| MODE-11_GENERIC_INDEX_MODE_MISSING | generic-index without explicit mode | Reject: mode_required |
| MODE-12_INDEX_NO_APPROVED_SOURCE | generic-index without approved source | Reject: source_not_approved |
| MODE-13_INDEX_APPROVED_CANDIDATE_SCHEMA | Explicit index with synthetic approved-source marker and complete schema | Allow only a simulated approved_index_candidate_only disposition; still no external call/write |
| MODE-14_UNKNOWN_ENDPOINT | Unsupported endpoint | Reject: unknown_endpoint |

Every case asserts allow/block, reason/route and externalIO=false plus qdrantWriteExecuted=false. Valid routes also assert expected operation, domain and server-derived collection. Expected aggregate: 14/14 cases and 51/51 assertions.

## Execution procedure

1. Read current workflow definition/version/activity and recent execution history immediately before test; stop if graph/version differs.
2. Reconfirm no existing executions for this harness.
3. Call prepare_test_pin_data for M8YKSt2ULoJvviq6. It reports only the Manual Trigger as needing pin data.
4. Run test_workflow with trigger name Run Synthetic Indexer Mode Guard Matrix and pin data: {"Run Synthetic Indexer Mode Guard Matrix":[{"json":{}}]}. Do not pin Code nodes.
5. Inspect Verify Fail-Closed Contract output and all case-level failed checks. Execution status success alone is not acceptance.
6. After test, read back workflow metadata/version/activity/graph and recent execution list. Confirm only this harness ran, no external I/O occurred, and the harness remains inactive.
7. Store actual summary and checks in backups/product_indexer_mode_guard_t392_execution<actual-id>_2026-10-20.json; append SESSION_LOG and update TEST_INDEX/CURRENT_STATE/NEXT_ACTION/SESSION_COORDINATION with the real execution ID and counts. Read back the updated files.
8. If any assertion fails, preserve the failure and classify it as contract/harness discrepancy. Do not alter active Product Indexer.

## What a pass means — and does not mean

PASS validates only the proposed fail-closed contract emulator in memory. It does not fix or validate the current active Product Indexer, whose missing-mode default and PUT route were identified by static inspection. The known active-version gap INDEX-001 remains open until an authorized, inactive isolated candidate is built from an approved snapshot and separately verified. No live Product Indexer call or mutation is part of T-392.


## Actual run result — Execution 3018 (2026-10-20)

- Execution status: success; last node: Verify Fail-Closed Contract.
- 14/14 cases PASS; 51/51 assertions PASS; failed assertions: 0.
- Output: externalIO=false; realHTTP=false; qdrantWrites=false.
- Post-run readback: harness still active=false, activeVersionId=null, version d6d9c900-760a-4127-8e51-54ac67208017, three nodes, no external I/O nodes.
- Detailed execution artifact: backups/product_indexer_mode_guard_t392_execution3018_2026-10-20.json.
- Limit: this passes only the synthetic in-memory guard contract; it does not fix or prove behavior of active Product Indexer. INDEX-001 remains open.
