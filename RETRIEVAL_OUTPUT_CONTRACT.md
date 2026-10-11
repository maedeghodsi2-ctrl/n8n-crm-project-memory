# Retrieval Output Contract — v1.0.0

## Purpose and boundary
The main workflow's `Knowledge Builder` is the single aggregation boundary between retrieval and any future downstream processing. It emits exactly one item in a stable envelope. It does **not** generate customer-facing answers, send messages, or write business data. A CRM-aware multi-agent Answer System scaffold has since been added to the inactive draft workflow. Runtime behavior is not yet tested because Groq credentials are pending; no send path is connected and the workflow remains unpublished.

Workflow: `bale_crm 2` (`5JoiNHqrA5YFLnYS`). Contract field: `contract_version = "retrieval-aggregation/1.0.0"`.

## Root shape
- `request`: `user_id`, `message`, `user_profile`, `action`, `reason`, normalized `tasks[]`, and `requested_domains[]`.
- `business`: stable business identity, summary, areas/goals, response preferences, and supported domains. The full raw `business_config` is not copied into the output.
- `customer`: customer identity/existence/status/flow, reported/retrieved CRM counts, and the preserved `context` object.
- `retrieval`: overall retrieval status, required-task completeness, requested/required domains, per-domain metadata, issues, and diagnostics.
- `knowledge`: canonical domain data arrays: `product[]`, `service[]`, `crm[]`, `general[]`, `technical_specs[]`, plus `found_domains[]` and diagnostics.

Read actual records from `knowledge.<domain>`; don't duplicate them from `retrieval.domains`. The latter holds status/metadata only.

## Per-domain status vocabulary
- `not_requested`: no task for this domain and no lookup attempt.
- `success`: at least one successful lookup returned records, with no mixed/incomplete attempts.
- `empty`: lookup returned a valid result envelope with zero records (e.g. explicit `count: 0` or an empty result array). This is a completed query, not an error.
- `error`: lookup emitted an error and there was no usable completed attempt for that domain.
- `missing_result`: a planned lookup had no observed output, or returned neither a known result array nor an explicit zero count.
- `partial`: mixed successful/empty/error/missing attempts or incomplete task coverage. Inspect `searches[]` and `errors[]` for the detail.
- `unexpected_result`: result arrived for a domain not listed in the planned tasks; preserve and inspect rather than silently discarding it.

Each `retrieval.domains.<domain>` record includes:
`status`, `requested`, `required`, `task_count`, role counts, `attempt_count`, `coverage_complete`, `has_failures`, `result_count`, `raw_result_count`, `duplicate_rows_removed`, `tasks[]`, `searches[]`, `errors[]`.
Each search has `source_node`, `status`, `query`, `reported_count`, `returned_count`, `result_field`, `record_ids[]`, and `error`.

`result_count` is the final deduplicated usable record count (after the configured product-to-service relation filter). `raw_result_count` totals records returned across unique lookup attempts before aggregation de-duplication; repeats returned by separate attempts can therefore make it greater than `result_count`. Mirrored copies of the same attempt appearing again via Merge are not counted again.

## Overall status
`retrieval.status` is:
- `complete`: all requested lookups produced interpretable results (including explicit empty results), with no missing/error attempts.
- `partial`: at least one domain has useful/explicit results but some requested work errored or went missing.
- `failed`: requested retrieval failed without any usable completed lookup result.
- `not_requested`: there were no planned domain tasks.

`retrieval.required_retrieval_complete` is a separate boolean. Empty-but-valid results count as completed retrieval. A downstream response system must still decide what an empty result means for the user; this contract itself makes no answer policy.

## Error propagation
The six Execute Workflow lookup-call nodes are configured to continue on regular output after an error and to emit data when a child returns no item. This lets the aggregator distinguish a known lookup error from an empty result and from a missing/malformed result. A controlled missing-workflow test on `Call 'Product Lookup'` produced a top-level execution success with domain status `error`, overall retrieval status `failed`, and an explicit `lookup_error` issue. The original child-workflow ID was restored after this test.

## De-duplication and relationship filtering
Records are deduplicated by configured stable IDs; rows without an ID use a stable serialized-content key. Configured product-to-service relation rules are applied only when matching products/services and rules exist. Existing safety behavior is retained: a failed relation match does not erase all service candidates.

## Test evidence (2026-10-11)
- T-082 / Execution 2223 — PASS after correction: requested product + service; Product_IDs 1004/1005 and Service_IDs 2001/2002; both statuses `success`; overall `complete`; `raw_result_count` correctly 2 for each domain.
- T-082 / Execution 2218 — initial implementation exposed a diagnostics-only issue: mirrored Merge items doubled `raw_result_count`. It was corrected and the same logical test was rerun as Execution 2223. Keep both IDs for history; 2223 is the accepted rerun.
- T-083 / Execution 2228 — PASS: explicit non-existent brand filter returned zero products; domain `empty`, count 0, no errors, overall `complete`.
- T-084 / Execution 2231 — PASS: controlled child-workflow-not-found error was emitted by the lookup node; aggregator labeled product `error`, overall `failed`, `required_retrieval_complete=false`, and added `lookup_error`. The workflow run itself completed so diagnostics were available. The invalid child ID was temporary and restored.
- Workflow remains inactive/unpublished; both TEMP caller nodes are disabled and the input is restored to the baseline oil-change test string.

## Next boundary
The Answer System scaffold now exists in the inactive draft workflow; see `ANSWER_SYSTEM_DESIGN.md` and `CURRENT_STATE.md`. This retrieval contract remains unchanged. Before runtime execution, assign Groq credentials to the six named model nodes and run controlled draft-only tests. Do not connect outbound Bale, write to business data, activate, or publish without a separate user instruction.
