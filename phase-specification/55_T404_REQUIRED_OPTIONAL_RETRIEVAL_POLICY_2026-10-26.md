# T-404 — Required retrieval readiness vs global retrieval status (2026-10-26)

**Status:** `PASS_SCOPED_SYNTHETIC_RETRIEVAL_POLICY_MATRIX`. This models the current Knowledge Builder aggregate semantics and a separate proposed answer-readiness interpretation. It does not execute or alter the main workflow.

## Final accepted execution

- **Execution 3274 — success**
- **11/11 cases PASS; 30/30 assertions PASS; 0 failures**
- Harness: [CRM T-404 Required vs Optional Retrieval Status Matrix — Synthetic No I/O](https://desktop-60tp8ff.tail10f800.ts.net/workflow/gXko90T42ifHoHB5)
- Workflow ID: `gXko90T42ifHoHB5`; version ID: `8c8c2504-aee4-44e4-b5e1-3621eb9fd19c`; post-run inactive/unpublished, 2 nodes, no credentials/external I/O.
- Source: [t404_retrieval_policy_matrix_node.js](../tests/t404_retrieval_policy_matrix_node.js)
- Report: [t404_retrieval_policy_matrix_execution3274_2026-10-26.json](../backups/t404_retrieval_policy_matrix_execution3274_2026-10-26.json)

Execution 3273 is excluded: it revealed a faulty expectation that a failed required product lookup plus successful optional service lookup should produce readiness `partial`. Because the required product requirement has no usable result, the correct synthetic readiness is `blocked`; the harness expectation was corrected and execution 3274 then passed.

## Results

| Scenario | Overall retrieval status | Required-complete flag | Readiness interpretation | Consequence |
|---|---|---|---|---|
| Required product success + optional service transport error | `partial` | `true` | `ready` | Optional failure stays diagnostic; no required unresolved item |
| Required valid-empty + optional transport error | `partial` | `true` | `ready` | Valid-empty remains a resolved search outcome, distinct from error |
| Required product success + optional missing result | `partial` | `true` | `ready` | Required result may still answer user's required question |
| Required product error + optional service success | `partial` | `false` | `blocked` | An optional service result cannot substitute for failed required product evidence |
| Required error with no usable results | `failed` | `false` | `blocked` | Required query remains unresolved |
| Same required domain has success + error attempts | `partial` | `false` | `blocked` | Error/coverage status is not hidden by a successful sibling task |
| One planned required task output missing | `partial` | `false` | `blocked` | Coverage gap is explicit |
| All required tasks success/valid-empty | `complete` | `true` | `ready` | Normal resolved path |
| No required domains, only optional error | `failed` | `true` | `no_required_domains` (test-only) | Avoid treating JavaScript `every([])` as proof that work was required and completed |
| Same required domain has success + valid-empty, no errors, all outputs present | `partial` | `true` | `ready` | Status `partial` alone is not equivalent to `has_failures=true` |
| Optional error while required product succeeds and user asks for price | `partial` | `true` | `ready` | No optional-only unresolved request should be added by the required-failure guard |

## Recommended interpretation

Keep two dimensions distinct:

1. **Global retrieval status** remains a diagnostic aggregate of all requested attempts. If an optional domain failed, `retrieval.status=partial` can truthfully expose that not every planned retrieval completed.
2. **Required retrieval readiness** is calculated only from required tasks/domains and controls whether the requested answer can be grounded. A required-domain failure/missing result blocks or partially resolves that requirement; a failed optional query must not manufacture an unresolved requirement if the required evidence is already sufficient.

This does not require changing the existing overall status semantics. The current graph already has `required_retrieval_complete` separately, and the Guard recovery loop inspects only domains flagged `required` with status `error` or `missing_result`. The next candidate should preserve this separation and avoid consumers that treat the top-level `partial` label alone as proof that the user’s required answer is incomplete.

## Important edge case and candidate safeguard

The main Knowledge Builder uses `requiredDomainNames.every(...)`; when there are zero required domains, the result is `true` by the semantics of `every([])`. T-404 shows this can coexist with top-level `retrieval.status=failed` if the only task is optional and it fails. The test-only readiness label `no_required_domains` prevents that vacuous truth from being mistaken for evidence that a required lookup ran. For a later candidate, prefer an explicit `required_task_count`/ `has_required_tasks` indicator and make readiness a separate, documented value instead of silently reinterpreting the existing boolean.

## Failure metadata preservation

T-404 also confirms that typed cause metadata such as `failure_kind` and `error_code` can stay attached to an error attempt while using legacy `status=error` for current consumers. Distinguish at least application error, transport/execution failure, invalid result schema, and invalid request/domain. Missing result stays `missing_result`; `count=0` without a valid typed result array is never empty.

## Limits

- This executes a synthetic semantic model derived from the saved Knowledge Builder code and the T-403 proposed bridge. It does not execute the original Knowledge Builder, Build Answer Context, Response Guard or real callers.
- `required_readiness` / `no_required_domains` are test-only interpretation fields, not existing production output.
- No main workflow, Product/Service child, caller, Sheets, CRM, Qdrant, HTTP, Product Indexer or sender ran.
- No workflow node was changed except this separate inactive harness during test authoring.

## Next gate

Perform a read-only consumer crosswalk of the top-level `retrieval.status` and `required_retrieval_complete` in the agent prompts and Response Guard, then propose one additive field contract for downstream consumers. Keep main `bale_crm 2` untouched until the crosswalk and isolated regression pass.
