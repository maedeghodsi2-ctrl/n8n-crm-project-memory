# T-402 — T-398 Caller Envelope → T-400 Retrieval Result Contract Bridge (2026-10-26)

**Status:** `PASS_SCOPED_SYNTHETIC_RESULT_BRIDGE_CONTRACT`. This is in-memory contract evidence, not a production parent/caller integration pass.

## Final accepted run

- **Execution 3271 — success**
- **13/13 cases PASS; 24/24 assertions PASS; 0 failures**
- Workflow: `CRM T-402 Caller Retrieval Result Bridge Contract - Synthetic No I/O`
- ID: `FZ619RDl6C3oZmQx`; versionId: `6e1acbd9-71cb-4e28-a902-59dfb5d0adc4`
- Post-run read-back: inactive, `activeVersionId=null`, two nodes (Manual Trigger + Code), no credentials and no external-I/O node.
- Exact source: [t402_caller_retrieval_result_bridge_node.js](../tests/t402_caller_retrieval_result_bridge_node.js)
- Result JSON: [t402_result_bridge_execution3271_2026-10-26.json](../backups/t402_result_bridge_execution3271_2026-10-26.json)
- [Open isolated harness](https://desktop-60tp8ff.tail10f800.ts.net/workflow/FZ619RDl6C3oZmQx)

## Contract gap discovered

The two existing candidates are individually tested but do not share the same payload shape:

- T-398 mock child envelopes use `status` and `data[]`; valid empty is `status="success", data=[]`.
- T-400 expects a raw gateway-shaped payload with `products[]` or `services[]`.
- Passing a T-398 envelope directly to T-400 returns `missing_result` for both success and valid-empty, because `data[]` is not the required domain array.
- Passing `status="transport_error"` plus an error object directly to T-400 returns `application_error`; the raw transport marker must be mapped to `failureKind="transport"` or `transportError=true` before normalization.
- A structured `child_error` envelope maps cleanly to T-400 `application_error`.

## Tested bridge behavior

The tested candidate bridge:
1. Maps `data[]` to `products[]` or `services[]` according to an explicit domain.
2. Preserves a valid empty array as `empty` after normalization.
3. Maps child application errors to `application_error` with the code preserved.
4. Maps synthetic transport errors using an explicit transport marker and yields T-400's stable `LOOKUP_TRANSPORT_FAILURE`.
5. Sends missing data to `missing_result`, wrong array type to `invalid_result_schema`, unsupported domain to `invalid_request`, and allows duplicate-row deduplication with a warning.

## Results

| Layer/case group | Count | Result |
|---|---:|---|
| Direct, unbridged compatibility probes | 4 | All behaviors classified; three mismatches documented |
| Bridged success/empty/errors/schema/domain/dedup | 9 | All expected normalized statuses PASS |
| **Overall** | **13 cases / 24 assertions** | **PASS** |

The three mismatches found by the direct probes are expected diagnostic outcomes, not failed assertions: success shape, empty shape, and transport classification. The bridge makes them compatible in this candidate model.

## Draft-run correction

Execution 3270 returned a workflow success but the result report had two failed assertions due to an incorrect test expectation, not a bridge defect. Specifically, the positive application-error control was mistakenly expected to differ from its desired state, and the duplicate-row test expected two output records instead of one. The isolated harness was corrected and accepted only after Execution 3271 passed. The earlier attempt is not counted as a PASS.

## Limitations

- This harness runs a copy of T-400's `normalise` function and a proposed adapter in one Code node. It does **not** invoke T-398's child workflow or the T-400 workflow.
- No production Product/Service child, original parent/caller, Knowledge Builder, Google Sheets, CRM, Qdrant, HTTP, sender or Product Indexer was executed.
- Actual transport outages, original child parser errors and real gateway field semantics remain untested.
- Therefore the bridge contract is PASS_SCOPED; integration into any real caller remains blocked until an isolated and explicitly approved caller boundary is verified. Do not mutate `bale_crm 2`.

## Next safe step

Perform a read-only mapping between the existing Knowledge Builder's `extractError/recordAttempt` logic and the T-400 normalized statuses to identify exactly how `success`, `empty`, `application_error`, `transport_error`, `missing_result`, and `invalid_result_schema` should map into `covered_requests` versus `unresolved_requests`. Keep the current workflow unchanged and do not execute any real caller or gateway. Then update the candidate contract/report; defer integration if the boundary cannot be safely isolated.
