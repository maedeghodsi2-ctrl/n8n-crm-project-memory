# T-398 — Product/Service parent retrieval contract diagnostic (2026-10-23)

**Status:** `PARTIAL_KNOWN_CONTRACT_GAPS` — in-memory replica of the inspected Knowledge Builder classifier; no real parent or child workflow execution.

## Execution result

- Execution **3250: success**
- Harness: [CRM — Product Service Parent Caller Contract Diagnostic (Synthetic, No I/O)](https://desktop-60tp8ff.tail10f800.ts.net/workflow/WcBCiZQWWrssoK95)
- Workflow ID: `WcBCiZQWWrssoK95`; version `8a9a412f-2ff5-4f2b-8f3f-347b5d59738f`; 3 nodes, no external-I/O nodes or credentials.
- Post-run read-back: `active=false`, `activeVersionId=null`; version unchanged.
- **7/9 checks match desired contract; 2 contract gaps reproduced.**
- Full report: [backups/qa_parent_caller_contract_diagnostic_execution3250_2026-10-23.json](../backups/qa_parent_caller_contract_diagnostic_execution3250_2026-10-23.json)
- Source: [tests/qa_parent_caller_contract_diagnostic_source_3250.js](../tests/qa_parent_caller_contract_diagnostic_source_3250.js)

## Results

| Case | Result | Interpretation |
|---|---|---|
| Product records | PASS | Array-valued result recorded as success |
| Valid empty product array | PASS | `products: []` recognized as empty |
| Service records | PASS | Array-valued service result recognized as success |
| Application error envelope | PASS | Explicit error recognized |
| Transport-like failure | **GAP** | Classified as generic `error`, same state as application error |
| `count=0` but missing required result array | **GAP** | Classified as `empty` though schema is missing |
| No result array and no count | PASS | Classified as `missing_result` |
| Error alongside rows | PASS | Error takes precedence over payload |
| Duplicate returned rows | PASS | Duplicate Product_ID is removed in the reference logic |

## Verified static facts from saved n8n graph

- Both live child lookup workflows, [Product Lookup](https://desktop-60tp8ff.tail10f800.ts.net/workflow/Sos2bwKzNFh1Bnoq) and [Service Lookup](https://desktop-60tp8ff.tail10f800.ts.net/workflow/gONgzHHGqdCHDDge), use a Code parser requiring `products[]` or `services[]`; if missing, the parser throws an error.
- All four main caller nodes (two product, two service) have `waitForSubWorkflow=true`, but no explicit `onError`, `continueOnFail`, or `retryOnFail` configuration was found on the saved node objects.
- The inspected Knowledge Builder's `extractError()` reduces an error payload to a string; `recordAttempt()` sets generic status `error` for all recognized failures. It also sets status `empty` whenever `count===0`, even without an array under the expected field.
- These are static source/config observations; actual Execute Workflow failure propagation has **not** been tested.

## Safety / limitations

The harness generated nine synthetic outcomes in memory and executed no external service, Google Sheet, CRM, Qdrant or HTTP request. It did not execute Product/Service child workflows, their HTTP gateways or any real caller. This means the failure propagation boundary remains unproven.

## Required next step

Create a separate no-I/O caller integration harness that calls only dedicated synthetic child-stub workflows. Test valid success, valid empty, structured child error, and throw/transport-like error with actual Execute Workflow nodes in the isolated parent. Preserve the two diagnosed gaps as regression assertions. Do not update the existing caller nodes or main Knowledge Builder until that candidate harness has isolated, read-back-verified evidence.
