# T-398 — Mock caller status and thrown-child error propagation (2026-10-23)

**Status:** PASS_SCOPED_N8N_MOCK_CALLER_AND_ERROR_PROPAGATION.  
**Scope:** dedicated, inactive n8n harnesses and synthetic stub workflows only. This is not live Product/Service caller or gateway integration evidence.

## Results

- Parent caller execution **3255: success** — four actual Execute Sub-workflow calls to a dedicated mock child; **4/4 cases PASS, 16/16 assertions PASS**.
- Thrown child error propagation execution **3262: success** — **1/1 case PASS, 3/3 assertions PASS**.
- Child execution **3263: error**, as deliberately expected from the dedicated synthetic Code-node throw. The parent Execute Sub-workflow node configured with `onError=continueRegularOutput` received an error item and the downstream verifier ran.
- Combined: **5/5 cases PASS, 19/19 assertions PASS, 0 assertion failures**.

Evidence JSON: [qa_caller_status_harness_t398_2026-10-23.json](../backups/qa_caller_status_harness_t398_2026-10-23.json).

## Harnesses (all inactive/unpublished)

| Role | Workflow ID | Nodes | State after test |
|---|---|---:|---|
| Caller parent: four mock response states | `3iXxyqsWbEd4IHX4` | 7 | `active=false`, `activeVersionId=null` |
| Mock child: success/empty/error envelopes | `ZpLzPsOaiPZzboab` | 2 | `active=false`, `activeVersionId=null` |
| Thrown child-error parent | `qvwVZClzQMwomBA8` | 3 | `active=false`, `activeVersionId=null` |
| Intentional synthetic throwing child | `476S8CD23ZhRNn9h` | 2 | `active=false`, `activeVersionId=null` |

Workflow links:
- [Caller status harness](https://desktop-60tp8ff.tail10f800.ts.net/workflow/3iXxyqsWbEd4IHX4)
- [Mock child stub](https://desktop-60tp8ff.tail10f800.ts.net/workflow/ZpLzPsOaiPZzboab)
- [Thrown-error parent harness](https://desktop-60tp8ff.tail10f800.ts.net/workflow/qvwVZClzQMwomBA8)
- [Throwing child stub](https://desktop-60tp8ff.tail10f800.ts.net/workflow/476S8CD23ZhRNn9h)

Exact Code-node sources were saved in the repository:
- [Mock child envelope source](../tests/qa_caller_mock_child_stub_node.js)
- [Caller assertions](../tests/qa_caller_status_verifier_node.js)
- [Intentional child throw](../tests/qa_throwing_child_stub_node.js)
- [Thrown-error assertions](../tests/qa_throwing_child_error_verifier_node.js)

## What this proves

1. Execute Sub-workflow nodes can call the dedicated synthetic child workflow and return four independently scoped outcomes through a four-input append Merge.
2. A successful result with one record is distinct from a valid-empty result with zero records inside the result array.
3. Explicit child-error and transport-error envelopes retain separate status and error codes at the caller boundary.
4. A thrown error in a child Code node becomes an error item at a caller configured with `onError=continueRegularOutput`; the downstream verifier continues and does not label it success.

## Limits and still-open risks

- The `child_error` and `transport_error` cases in execution 3255 are **synthetic envelopes**, not thrown exceptions or real network failures.
- Execution 3263 proves a synthetic child execution can fail and the parent can preserve the error. It does not simulate a real HTTP transport outage.
- No live Product Lookup / Service Lookup child, real caller node in `bale_crm 2`, HTTP gateway, Google Sheets, CRM, Qdrant, Product Indexer, sender, or real message was invoked.
- The main `bale_crm 2` workflow was not changed or executed. All four newly created test workflows remain inactive/unpublished.
- The next layer should be a no-I/O canonical-to-legacy compatibility projection harness aligned to DATA-010, followed by a narrowly controlled mocked HTTP transport case only if the n8n test tool can guarantee the real gateway is bypassed.

